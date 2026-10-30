// The same tools for an agent that is not in the agent window: one driving
// the page from outside, such as Codex or a browser assistant.
//
// Two doors, one set of tools. WebMCP (`navigator.modelContext`) is the
// browser's own: a browser that has it shows the tools to its agent with no
// set-up. `window.ambientLive` is for an agent that drives the page by script
// (Playwright, a devtools console, a browser without WebMCP yet): it lists
// the tools, calls one, and reads the guide and the session.
//
// Both go through `runTool`, so a call from outside is checked, shown in the
// agent window and undone like any other.

import type { AgentHost } from './host'
import { agentGuide } from './guide'
import { runTool, toolDefinitions, type ToolDefinition } from './run'
import type { ToolOutcome } from './tool'
import { AGENT_TOOLS } from './tools'
import { describeState } from './tools/session'

// WebMCP as browsers ship it: the draft has moved, so both shapes are spoken.

interface ModelContextTool {
  name: string
  title?: string
  description: string
  inputSchema: unknown
  annotations?: { readOnlyHint?: boolean; destructiveHint?: boolean }
  execute: (input: unknown) => Promise<unknown>
}

interface ModelContext {
  registerTool?: (tool: ModelContextTool, options?: { signal?: AbortSignal }) => unknown
  unregisterTool?: (name: string) => void
}

/** What a script-driving agent finds on `window.ambientLive`. */
export interface AmbientLiveApi {
  /** How to use this object, for an agent that has just found it. */
  readonly about: string
  /** Every tool with its description and the JSON Schema of its arguments. */
  tools(): ToolDefinition[]
  /** Runs one tool. Never rejects: a refusal comes back as `{ ok: false, error }`. */
  call(name: string, args?: unknown): Promise<ToolOutcome>
  /** What the app is and how to work in it: read this first. */
  guide(): string
  /** The session as it stands: what `get_state` returns. */
  state(): unknown
}

declare global {
  interface Window {
    ambientLive?: AmbientLiveApi
  }
}

const ABOUT =
  'Ambient Town for agents. guide() says what the app is and how to work in it; tools() lists every tool with the JSON Schema of its arguments; await call(name, args) runs one and resolves to { ok: true, result } or { ok: false, error }; state() is the session now. Everything a person can do in the app is a tool. The same tools are registered with WebMCP (navigator.modelContext) where the browser has it.'

function modelContext(): ModelContext | null {
  const holder = (typeof document !== 'undefined' ? document : undefined) as { modelContext?: ModelContext } | undefined
  const fromNavigator = (typeof navigator !== 'undefined' ? navigator : undefined) as { modelContext?: ModelContext } | undefined
  return holder?.modelContext ?? fromNavigator?.modelContext ?? null
}

/** Registers every tool with the browser's WebMCP, if it has one. Returns how to take them back. */
function registerWithBrowser(host: () => AgentHost | null): () => void {
  const context = modelContext()
  if (!context?.registerTool) return () => {}
  const abort = new AbortController()
  const handles: unknown[] = []
  const registered: string[] = []
  for (const tool of AGENT_TOOLS) {
    try {
      handles.push(
        context.registerTool(
          {
            name: tool.name,
            title: tool.title,
            description: tool.description,
            inputSchema: tool.input,
            annotations: { readOnlyHint: tool.readOnly === true, destructiveHint: tool.consequential === true },
            execute: async (input) => {
              const outcome = await runTool(host(), tool.name, input, 'webmcp')
              // WebMCP's failure is a rejection; the message is what the agent reads.
              if (!outcome.ok) throw new Error(outcome.error)
              return outcome.result
            },
          },
          { signal: abort.signal },
        ),
      )
      registered.push(tool.name)
    } catch (error) {
      // One tool a browser will not take must not cost the rest.
      console.warn(`Ambient Town: WebMCP did not take ${tool.name}`, error)
    }
  }
  return () => {
    abort.abort()
    for (const handle of handles) {
      const unregister = (handle as { unregister?: () => void } | undefined)?.unregister
      if (typeof unregister !== 'function') continue
      try {
        unregister.call(handle)
      } catch {
        // Gone with the signal: the rest are still taken back, and the window left.
      }
    }
    // A browser that honoured the signal or the handle has dropped them already.
    for (const name of registered) {
      try {
        context.unregisterTool?.(name)
      } catch {
        // Already gone.
      }
    }
  }
}

/**
 * Opens both doors for as long as the page is up. `host` is read at call
 * time, so a tool always acts on the page as it is now.
 */
export function exposeTools(host: () => AgentHost | null): () => void {
  const unregister = registerWithBrowser(host)
  const api: AmbientLiveApi = {
    about: ABOUT,
    tools: toolDefinitions,
    call: (name, args) => runTool(host(), name, args, 'script'),
    guide: agentGuide,
    state: () => {
      const current = host()
      return current ? describeState(current) : null
    },
  }
  window.ambientLive = api
  return () => {
    unregister()
    if (window.ambientLive === api) delete window.ambientLive
  }
}
