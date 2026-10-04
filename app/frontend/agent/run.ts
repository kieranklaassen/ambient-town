// Running a tool, whoever asked: the agent window's model, an outside agent
// through WebMCP or the local bridge, a script through
// `window.ambientLive`, or another station of the account that is in control
// mode. One path checks
// the arguments, runs the tool against the page, and tells the listeners, so
// nothing an agent does is silent: every call shows in the agent window.
// What a person pressed on a remote takes the same path and is not listed:
// it is no agent's doing.

import { validateSchema } from '@kieranklaassen/live-mix'

import { loadPacks } from '@/audio/factory-packs'
import { loadSoundPacks, soundPacksArrived } from '@/audio/factory-sounds'

import type { AgentHost } from './host'
import { ToolError, type AgentTool, type ToolCaller, type ToolContext, type ToolOutcome } from './tool'
import { AGENT_TOOLS, agentTool } from './tools'
import { searchTools } from './tools/finding'
import { AUDIO_OFF } from './tools/shared'

export type { ToolCaller } from './tool'

export interface ToolActivity {
  id: number
  caller: ToolCaller
  /** The outside agent's own name, when it gave one: over the bridge. For a call from a station, that station's name. */
  agent?: string
  tool: string
  title: string
  arguments: unknown
  outcome: ToolOutcome
  at: number
  /**
   * The undo steps the call left in the arrangement's history, as
   * `Arrangement.undoSteps` numbers them: what the agent pane's Undo on this
   * call takes back. Empty or absent for a call that put nothing there
   * (reading, the instrument, a made sound).
   */
  steps?: readonly number[]
}

type ActivityListener = (activity: ToolActivity) => void

const listeners = new Set<ActivityListener>()
let nextActivity = 1

/** Called after every tool call, from any caller. */
export function onToolActivity(listener: ActivityListener): () => void {
  listeners.add(listener)
  return () => {
    listeners.delete(listener)
  }
}

/** Results are plain JSON: what a model reads and what crosses to an outside agent. */
function plain(value: unknown): unknown {
  if (value === undefined) return null
  return JSON.parse(
    JSON.stringify(value, (_key, entry: unknown) =>
      typeof entry === 'number' && !Number.isFinite(entry) ? null : entry,
    ),
  )
}

/** A name that is no tool's, answered with the tools it may have meant and how to find one. */
function noSuchTool(name: string): string {
  if (!name) {
    return 'A call takes the name of a tool, as text: "get_state". find_tools finds one by what it does, and with no arguments lists them all.'
  }
  const near = searchTools(name.replace(/[_.-]+/g, ' '), AGENT_TOOLS)
    .slice(0, 5)
    .map((tool) => tool.name)
  return `There is no tool "${name}".${near.length > 0 ? ` Close to that: ${near.join(', ')}.` : ''} find_tools finds one by what it does, and with no arguments lists them all.`
}

async function attempt(
  host: AgentHost | null,
  tool: AgentTool | undefined,
  name: string,
  args: unknown,
  context: ToolContext,
): Promise<ToolOutcome> {
  if (!tool) return { ok: false, error: noSuchTool(name) }
  if (!host) return { ok: false, error: 'Ambient Town is still opening. Try again in a moment.' }
  const input = args ?? {}
  const issues = validateSchema(tool.input, input)
  if (issues.length > 0) {
    const detail = issues
      .slice(0, 6)
      .map((issue) => `${issue.path || 'arguments'} ${issue.message}`)
      .join('; ')
    return { ok: false, error: `Those arguments do not fit ${name}: ${detail}.` }
  }
  if (tool.needsAudio && !host.engine()) return { ok: false, error: AUDIO_OFF }
  // A call may name a preset or a sound of a pack, and those are fetched after the page is up: they are here before a tool runs. Offline they are not, and the tools go by the factory presets and the factory bank alone.
  // Once the sounds are here only the presets are asked after, as before there were sounds in packs: nothing more is waited for.
  if (!soundPacksArrived()) {
    await loadSoundPacks().catch(() => undefined)
    // The presets are read from their own script, but the sounds reach the tools through the page's lists: it has to render them first.
    if (soundPacksArrived()) await host.settle()
  }
  await loadPacks().catch(() => undefined)
  try {
    return { ok: true, result: plain(await tool.run(input, host, context)) }
  } catch (error) {
    if (error instanceof ToolError) return { ok: false, error: error.message }
    // Not a refusal but a fault: say what broke, and keep it in the console for whoever debugs it.
    console.error(`Ambient Town: tool ${name} failed`, error)
    return { ok: false, error: `${name} failed: ${error instanceof Error ? error.message : String(error)}` }
  }
}

/**
 * Runs one call, tells the listeners of it when `listed`, and answers with
 * what `answer` makes of the outcome and of the undo steps the call left in
 * the arrangement's history (`ToolActivity.steps`). Never throws.
 */
async function run<Answer>(
  host: AgentHost | null,
  name: string,
  args: unknown,
  context: ToolContext,
  listed: boolean,
  answer: (outcome: ToolOutcome, steps: readonly number[]) => Answer,
): Promise<Answer> {
  // A script may hand over anything for the name. What is not text names no tool.
  if (typeof name !== 'string') name = ''
  const tool = agentTool(name)
  const before = new Set(host?.arrangement.undoSteps)
  const outcome = await attempt(host, tool, name, args, context)
  const steps = (host?.arrangement.undoSteps ?? []).filter((step) => !before.has(step))
  if (listed) {
    const { caller, agent } = context
    const activity: ToolActivity = {
      id: nextActivity++,
      caller,
      ...(agent ? { agent } : {}),
      tool: name,
      title: tool?.title ?? name,
      arguments: args ?? {},
      outcome,
      at: Date.now(),
      ...(steps.length > 0 ? { steps } : {}),
    }
    for (const listener of [...listeners]) listener(activity)
  }
  return answer(outcome, steps)
}

/**
 * Runs one tool call against the page and reports it to the listeners. Never
 * throws. `agent` is the caller's own name, when it has given one.
 */
export function runTool(
  host: AgentHost | null,
  name: string,
  args: unknown,
  caller: ToolCaller,
  agent: string | null = null,
): Promise<ToolOutcome> {
  return run(host, name, args, { caller, agent }, true, (outcome) => outcome)
}

/** The station a call came from, as the main station knows it. */
export interface StationCaller {
  /** The station's name, as the stations list it ("iPhone"). */
  name: string
  /** Whether a person pressed something there or an agent there asked for it. */
  by: 'person' | 'agent'
}

/** What a call from a station came to here, and the undo steps it left in the arrangement's history. */
export interface StationToolRun {
  outcome: ToolOutcome
  steps: readonly number[]
}

/**
 * Runs a call another station sent, on this one: the main station's side of
 * control mode. An agent's call is reported to the listeners under the
 * station's name, as an outside agent's is under its own; what a person
 * pressed there is run and not reported. Answers with the undo steps the call
 * left here as well, which the station that asked cannot count for itself.
 * Never throws.
 */
export function runStationTool(
  host: AgentHost | null,
  name: string,
  args: unknown,
  from: StationCaller,
): Promise<StationToolRun> {
  const context: ToolContext = { caller: 'station', agent: from.name }
  return run(host, name, args, context, from.by === 'agent', (outcome, steps) => ({ outcome, steps }))
}

/** A tool as a model's tool-use API takes it. */
export interface ToolDefinition {
  name: string
  description: string
  input_schema: AgentTool['input']
}

export function toolDefinitions(): ToolDefinition[] {
  return AGENT_TOOLS.map((tool) => ({
    name: tool.name,
    description: tool.description,
    input_schema: tool.input,
  }))
}
