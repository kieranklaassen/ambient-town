import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { AgentChat, ChatError, type AskOutcome, type ChatEvent, type SendTurn } from '@/agent/chat'
import type { AgentHost } from '@/agent/host'
import { onToolActivity, type ToolActivity } from '@/agent/run'
import { exposeTools } from '@/agent/webmcp'

/** What the Rails app says about the model behind the agent window; absent in the static build. */
export interface AgentServer {
  /** The provider has a key: the window can talk. */
  available: boolean
  model: string
}

type EntryContent =
  | { kind: 'person'; text: string }
  | { kind: 'agent'; text: string }
  /** A tool call, whoever made it: the window's model, WebMCP, or a script. */
  | { kind: 'tool'; activity: ToolActivity }
  | { kind: 'note'; text: string; tone: 'plain' | 'error' }

export type TranscriptEntry = EntryContent & { id: number }

export interface AgentWindowModel {
  open: boolean
  setOpen: (open: boolean) => void
  /** Null in the static build: there is no server to reach a model through. */
  server: AgentServer | null
  entries: readonly TranscriptEntry[]
  /** The model is thinking or its tools are running. */
  busy: boolean
  /** The last message got no answer (an error, or Stop): Try again picks it up. */
  canResume: boolean
  /** Tokens this conversation has cost so far. */
  usage: { input: number; output: number }
  send: (text: string) => void
  stop: () => void
  resume: () => void
  /** Starts a new conversation; what was made and painted stays. */
  clear: () => void
}

export interface Agent {
  /**
   * The page sets this on every render: the state on screen and the functions
   * its controls call, as they are now.
   */
  pageRef: RefObject<AgentHost | null>
  /** Resolves once the page shows what was just changed. */
  settle: () => Promise<void>
  window: AgentWindowModel
}

interface UseAgentOptions {
  server: AgentServer | null
  storage: StorageLike | null
  /** Replaces the request to the Rails app in tests. */
  send?: SendTurn
}

export const AGENT_WINDOW_KEY = 'ambient-live.agent-window'

/** How long `settle` waits for a render that may never come (nothing changed). */
const SETTLE_FALLBACK_MS = 80

/** The transcript keeps this many rows; a long session of outside tool calls would otherwise grow without end. */
const MAX_ENTRIES = 400

function readOpen(storage: StorageLike | null): boolean {
  try {
    return storage?.getItem(AGENT_WINDOW_KEY) === 'open'
  } catch {
    return false
  }
}

const OUTCOME_NOTES: Partial<Record<AskOutcome, string>> = {
  stopped: 'Stopped.',
  'out-of-steps': 'The agent was still working after many steps and was paused. Say “carry on” to let it continue.',
  'cut-short': 'The answer was cut off at the model’s length limit.',
}

/**
 * What a tool holds for as long as it runs. A tool changes something, waits
 * for the page to render, and reads the result back, so each call has to
 * reach the page as it is by then, not as it was when the tool started:
 * every function and `state()` is looked up in `page` at the moment of the call.
 */
function hostThrough(page: RefObject<AgentHost | null>): AgentHost {
  return new Proxy({} as AgentHost, {
    get(_target, key) {
      const current = page.current as unknown as Record<PropertyKey, unknown>
      const value = current[key]
      if (typeof value !== 'function') return value
      return (...args: unknown[]) =>
        (page.current as unknown as Record<PropertyKey, (...rest: unknown[]) => unknown>)[key](...args)
    },
  })
}

/**
 * The agent's side of the page: the host its tools act on, the two doors for
 * outside agents (WebMCP and `window.ambientLive`), and the agent window's
 * conversation. Every tool call from any of the three shows in the window.
 */
export function useAgent({ server, storage, send }: UseAgentOptions): Agent {
  const pageRef = useRef<AgentHost | null>(null)
  const [host] = useState(() => hostThrough(pageRef))
  // Null until the page has rendered once and set `pageRef`.
  const currentHost = useCallback(() => (pageRef.current ? host : null), [host])

  // A tool changes state and then reads it back: `settle` is the commit in between.
  const waiting = useRef<(() => void)[]>([])
  useEffect(() => {
    for (const done of waiting.current.splice(0)) done()
  })
  const settle = useCallback(
    () =>
      new Promise<void>((resolve) => {
        waiting.current.push(resolve)
        // Resolving twice is harmless; nothing may have changed, and then no render comes.
        setTimeout(resolve, SETTLE_FALLBACK_MS)
      }),
    [],
  )

  useEffect(() => exposeTools(currentHost), [currentHost])

  const [open, setOpenState] = useState(() => readOpen(storage))
  const setOpen = useCallback(
    (next: boolean) => {
      setOpenState(next)
      try {
        storage?.setItem(AGENT_WINDOW_KEY, next ? 'open' : 'closed')
      } catch {
        // Storage is full or blocked: the window opens closed next time.
      }
    },
    [storage],
  )

  const [entries, setEntries] = useState<readonly TranscriptEntry[]>([])
  const [busy, setBusy] = useState(false)
  const [canResume, setCanResume] = useState(false)
  const [usage, setUsage] = useState({ input: 0, output: 0 })
  const nextEntry = useRef(1)
  const running = useRef<AbortController | null>(null)
  // Counts the conversations: work that outlives New has nothing to say in the next one.
  const conversation = useRef(0)
  const [chat] = useState(() => new AgentChat({ host: currentHost, send }))

  const add = useCallback((entry: EntryContent) => {
    const id = nextEntry.current++
    setEntries((previous) => [...previous, { ...entry, id }].slice(-MAX_ENTRIES))
  }, [])

  // Nothing an agent does is silent: its calls are rows in the window, whoever it is.
  useEffect(() => onToolActivity((activity) => add({ kind: 'tool', activity })), [add])

  const work = useCallback(
    async (start: (signal: AbortSignal, onEvent: (event: ChatEvent) => void) => Promise<AskOutcome>) => {
      const controller = new AbortController()
      const started = conversation.current
      const current = () => conversation.current === started
      running.current = controller
      setBusy(true)
      setCanResume(false)
      try {
        const outcome = await start(controller.signal, (event) => {
          if (event.type === 'text') add({ kind: 'agent', text: event.text })
          if (event.type === 'usage') {
            setUsage((previous) => ({
              input: previous.input + event.input,
              output: previous.output + event.output,
            }))
          }
        })
        if (!current()) return
        const note = OUTCOME_NOTES[outcome]
        if (note) add({ kind: 'note', text: note, tone: 'plain' })
        setCanResume(outcome === 'stopped' && chat.unanswered)
      } catch (error) {
        if (!current()) return
        const text =
          error instanceof ChatError
            ? error.message
            : `Something went wrong: ${error instanceof Error ? error.message : String(error)}`
        add({ kind: 'note', text, tone: 'error' })
        setCanResume(chat.unanswered)
      } finally {
        if (running.current === controller) {
          running.current = null
          setBusy(false)
        }
      }
    },
    [add, chat],
  )

  const sendText = useCallback(
    (text: string) => {
      const said = text.trim()
      if (!said || running.current) return
      add({ kind: 'person', text: said })
      void work((signal, onEvent) => chat.ask(said, signal, onEvent))
    },
    [add, chat, work],
  )

  const resume = useCallback(() => {
    if (running.current || !chat.unanswered) return
    void work((signal, onEvent) => chat.resume(signal, onEvent))
  }, [chat, work])

  const stop = useCallback(() => running.current?.abort(), [])

  const clear = useCallback(() => {
    conversation.current += 1
    running.current?.abort()
    running.current = null
    setBusy(false)
    chat.reset()
    setEntries([])
    setCanResume(false)
    setUsage({ input: 0, output: 0 })
  }, [chat])

  useEffect(() => () => running.current?.abort(), [])

  return {
    pageRef,
    settle,
    window: {
      open,
      setOpen,
      server,
      entries,
      busy,
      canResume,
      usage,
      send: sendText,
      stop,
      resume,
      clear,
    },
  }
}
