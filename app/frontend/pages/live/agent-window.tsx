import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent,
  type PointerEvent,
} from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { ToolActivity, ToolCaller } from '@/agent/run'

import type { AgentWindowModel, TranscriptEntry } from './use-agent'
import { WORKSTATION_CELL } from './workstation-layout'

interface AgentWindowProps {
  model: AgentWindowModel
  storage: StorageLike | null
}

export const AGENT_WINDOW_PLACE_KEY = 'ambient-live.agent-window.place'

/** The window's size in cells of the shell's module. */
const WIDTH = 19 * WORKSTATION_CELL
const HEIGHT = 24 * WORKSTATION_CELL

const SUGGESTIONS = [
  'Make a slow glassy pad in D minor and paint it across the first half',
  'Make three sounds for a rainy night and lay them out on the timeline',
  'Put a tape echo into a long reverb on the sound I have selected',
  'What is on the timeline right now?',
]

const CALLER_LABELS: Record<ToolCaller, string | null> = {
  window: null,
  webmcp: 'WebMCP',
  script: 'script',
}

interface Place {
  left: number
  top: number
}

/** Kept on the grid and on screen. */
function placeWithin(place: Place): Place {
  const snap = (px: number) => Math.round(px / WORKSTATION_CELL) * WORKSTATION_CELL
  // The last grid line the whole window still fits before.
  const within = (px: number) => Math.floor(px / WORKSTATION_CELL) * WORKSTATION_CELL
  const maxLeft = Math.max(0, within(window.innerWidth - WIDTH))
  const maxTop = Math.max(WORKSTATION_CELL, within(window.innerHeight - 2 * WORKSTATION_CELL))
  return {
    left: Math.min(maxLeft, Math.max(0, snap(place.left))),
    top: Math.min(maxTop, Math.max(WORKSTATION_CELL, snap(place.top))),
  }
}

/** Where the window was left, else the top right corner under the header. */
function readPlace(storage: StorageLike | null): Place {
  try {
    const saved = JSON.parse(storage?.getItem(AGENT_WINDOW_PLACE_KEY) ?? 'null') as Partial<Place> | null
    if (saved && Number.isFinite(saved.left) && Number.isFinite(saved.top)) {
      return placeWithin({ left: saved.left!, top: saved.top! })
    }
  } catch {
    // Unreadable: the default place.
  }
  return placeWithin({ left: window.innerWidth - WIDTH - WORKSTATION_CELL, top: 2 * WORKSTATION_CELL })
}

/** A call's arguments in a few words: what a row shows beside the tool's name. */
export function summarizeArguments(value: unknown): string {
  if (typeof value !== 'object' || value === null) return ''
  const parts = Object.entries(value as Record<string, unknown>).map(([key, entry]) => {
    if (Array.isArray(entry)) return `${key}: ${entry.length}`
    if (typeof entry === 'object' && entry !== null) return key
    const text = String(entry)
    return `${key}: ${text.length > 24 ? `${text.slice(0, 23)}…` : text}`
  })
  return parts.join(' · ')
}

function ToolRow({ activity }: { activity: ToolActivity }) {
  const { outcome } = activity
  const caller = CALLER_LABELS[activity.caller]
  const summary = summarizeArguments(activity.arguments)
  return (
    <details
      className="border-b border-al-line text-[10px] leading-5"
      data-testid="agent-tool-row"
      data-tool={activity.tool}
      data-ok={outcome.ok}
    >
      <summary className="flex h-5 cursor-pointer select-none items-center gap-1.5 px-1.5 text-al-muted hover:bg-al-raised hover:text-al-text">
        <span
          aria-hidden="true"
          className={`size-1.5 shrink-0 ${outcome.ok ? 'bg-al-accent' : 'bg-al-danger'}`}
        />
        <span className="shrink-0 text-al-text">{activity.title}</span>
        <span className="min-w-0 flex-1 truncate font-mono text-[9px] text-al-dim">{summary}</span>
        {caller && (
          <span className="shrink-0 text-[9px] uppercase tracking-wide text-al-dim" title="Called by an agent outside this window">
            {caller}
          </span>
        )}
      </summary>
      {!outcome.ok && <p className="px-1.5 pb-1 leading-4 text-al-danger">{outcome.error}</p>}
      <pre className="max-h-40 overflow-auto whitespace-pre-wrap break-words bg-al-sunken px-1.5 py-1 font-mono text-[9px] leading-4 text-al-muted">
        {`${activity.tool} ${JSON.stringify(activity.arguments, null, 1)}`}
        {outcome.ok ? `\n\n${JSON.stringify(outcome.result, null, 1)}` : ''}
      </pre>
    </details>
  )
}

function Entry({ entry }: { entry: TranscriptEntry }) {
  switch (entry.kind) {
    case 'person':
      return (
        <p
          className="whitespace-pre-wrap break-words border-b border-al-line bg-al-raised px-1.5 py-1 text-[11px] leading-4 text-al-text"
          data-testid="agent-said-person"
        >
          {entry.text}
        </p>
      )
    case 'agent':
      return (
        <p
          className="whitespace-pre-wrap break-words border-b border-al-line px-1.5 py-1 text-[11px] leading-4 text-al-text"
          data-testid="agent-said-agent"
        >
          {entry.text}
        </p>
      )
    case 'tool':
      return <ToolRow activity={entry.activity} />
    case 'note':
      return (
        <p
          className={`border-b border-al-line px-1.5 py-1 text-[10px] leading-4 ${entry.tone === 'error' ? 'text-al-danger' : 'text-al-dim'}`}
          role={entry.tone === 'error' ? 'alert' : 'status'}
          data-testid="agent-note"
        >
          {entry.text}
        </p>
      )
  }
}

/** Why the window cannot talk here, and what still works. */
function Unavailable({ model }: { model: AgentWindowModel }) {
  const outside =
    'An agent that drives this page from outside (Codex, a browser assistant) has every tool all the same: through WebMCP, and through window.ambientLive.'
  return (
    <div className="border-b border-al-line px-1.5 py-1 text-[10px] leading-4 text-al-muted" data-testid="agent-unavailable">
      {model.server ? (
        <p>
          The agent has no API key yet. Set <span className="font-mono text-al-text">ANTHROPIC_API_KEY</span> in the
          server’s environment and restart it (the model is {model.server.model}).
        </p>
      ) : (
        <p>The agent window talks to a language model through the Rails app, and this build runs without it.</p>
      )}
      <p className="mt-1 text-al-dim">{outside}</p>
    </div>
  )
}

/**
 * The agent window: say what you want and watch it done. The agent works
 * with the same tools whether it is the model behind this window or one
 * driving the page from outside, and every tool call is a row here.
 */
export default function AgentWindow({ model, storage }: AgentWindowProps) {
  const [place, setPlace] = useState<Place>(() => readPlace(storage))
  const [draft, setDraft] = useState('')
  const drag = useRef<{ pointerId: number; dx: number; dy: number } | null>(null)
  const transcript = useRef<HTMLDivElement>(null)
  const composer = useRef<HTMLTextAreaElement>(null)
  const canTalk = model.server?.available === true

  // The newest row stays in view.
  useLayoutEffect(() => {
    const list = transcript.current
    if (list) list.scrollTop = list.scrollHeight
  }, [model.entries, model.busy, model.open])

  useEffect(() => {
    if (model.open && canTalk) composer.current?.focus()
  }, [model.open, canTalk])

  useEffect(() => {
    const keep = () => setPlace((current) => placeWithin(current))
    window.addEventListener('resize', keep)
    return () => window.removeEventListener('resize', keep)
  }, [])

  if (!model.open) return null

  function startDrag(event: PointerEvent<HTMLDivElement>) {
    if ((event.target as HTMLElement).closest('button')) return
    event.preventDefault()
    event.currentTarget.setPointerCapture(event.pointerId)
    drag.current = { pointerId: event.pointerId, dx: event.clientX - place.left, dy: event.clientY - place.top }
  }
  function moveDrag(event: PointerEvent<HTMLDivElement>) {
    const held = drag.current
    if (!held || held.pointerId !== event.pointerId) return
    setPlace(placeWithin({ left: event.clientX - held.dx, top: event.clientY - held.dy }))
  }
  function endDrag(event: PointerEvent<HTMLDivElement>) {
    if (drag.current?.pointerId !== event.pointerId) return
    drag.current = null
    try {
      storage?.setItem(AGENT_WINDOW_PLACE_KEY, JSON.stringify(place))
    } catch {
      // Storage is full or blocked: the window opens in its default place next time.
    }
  }

  function submit() {
    if (!canTalk || model.busy || !draft.trim()) return
    model.send(draft)
    setDraft('')
  }
  function onComposerKey(event: KeyboardEvent<HTMLTextAreaElement>) {
    if (event.key === 'Enter' && !event.shiftKey && !event.nativeEvent.isComposing) {
      event.preventDefault()
      submit()
    }
  }

  return (
    <section
      role="dialog"
      aria-label="Agent"
      className="fixed z-40 flex flex-col border border-al-rule bg-al-panel text-[11px]"
      style={{
        left: place.left,
        top: place.top,
        width: WIDTH,
        height: `min(${HEIGHT}px, calc(100dvh - ${place.top}px))`,
      }}
      data-testid="agent-window"
    >
      <div
        className="al-bar flex h-5 shrink-0 cursor-move touch-none select-none items-stretch border-b border-al-border bg-al-raised"
        onPointerDown={startDrag}
        onPointerMove={moveDrag}
        onPointerUp={endDrag}
        onPointerCancel={endDrag}
        title="Drag to move"
      >
        <h2 className="flex min-w-0 flex-1 items-center gap-1.5 px-1.5 text-[11px] font-normal text-al-text">
          Agent
          {model.server && (
            <span className="truncate font-mono text-[9px] text-al-dim" data-testid="agent-model">
              {model.server.model}
            </span>
          )}
        </h2>
        <button
          type="button"
          onClick={model.clear}
          disabled={model.entries.length === 0}
          className="al-cell w-10 border-l border-r-0"
          title="Start a new conversation. What was made and painted stays."
          data-testid="agent-new"
        >
          New
        </button>
        <button
          type="button"
          onClick={() => model.setOpen(false)}
          aria-label="Close the agent window"
          className="al-cell w-5 border-l border-r-0"
          data-testid="agent-close"
        >
          ×
        </button>
      </div>
      <div
        ref={transcript}
        className="min-h-0 flex-1 overflow-y-auto bg-al-sunken"
        aria-live="polite"
        data-testid="agent-transcript"
      >
        {!canTalk && <Unavailable model={model} />}
        {canTalk && model.entries.length === 0 && (
          <div className="border-b border-al-line" data-testid="agent-suggestions">
            <p className="px-1.5 py-1 text-[10px] leading-4 text-al-muted">
              Say what you want to hear or change. The agent uses the same controls you do, you see each
              step here, and undo takes back what it painted.
            </p>
            {SUGGESTIONS.map((suggestion) => (
              <button
                key={suggestion}
                type="button"
                onClick={() => model.send(suggestion)}
                className="block w-full border-t border-al-line px-1.5 py-1 text-left text-[11px] leading-4 text-al-text hover:bg-al-raised"
              >
                {suggestion}
              </button>
            ))}
          </div>
        )}
        {model.entries.map((entry) => (
          <Entry key={entry.id} entry={entry} />
        ))}
        {model.busy && (
          <p className="px-1.5 py-1 text-[10px] leading-4 text-al-dim" role="status" data-testid="agent-busy">
            Working…
          </p>
        )}
        {!model.busy && model.canResume && (
          <button
            type="button"
            onClick={model.resume}
            className="block w-full border-b border-al-line px-1.5 py-1 text-left text-[10px] leading-4 text-al-accent hover:bg-al-raised"
            data-testid="agent-resume"
          >
            Try again
          </button>
        )}
      </div>
      <form
        className="al-bar flex h-[60px] shrink-0 items-stretch border-t border-al-border"
        onSubmit={(event) => {
          event.preventDefault()
          submit()
        }}
      >
        <textarea
          ref={composer}
          value={draft}
          onChange={(event) => setDraft(event.target.value)}
          onKeyDown={onComposerKey}
          disabled={!canTalk}
          placeholder={canTalk ? 'Ask for a sound, a change, anything in the app' : 'Not available here'}
          aria-label="Message to the agent"
          rows={3}
          className="al-field min-w-0 flex-1 resize-none py-1 leading-4"
          data-testid="agent-input"
        />
        {model.busy ? (
          <button
            type="button"
            onClick={model.stop}
            className="al-cell al-cell--on w-10 border-l border-r-0"
            data-testid="agent-stop"
          >
            Stop
          </button>
        ) : (
          <button
            type="submit"
            disabled={!canTalk || !draft.trim()}
            className={`al-cell w-10 border-l border-r-0 ${draft.trim() ? 'al-cell--on' : ''}`}
            data-testid="agent-send"
          >
            Send
          </button>
        )}
      </form>
      {model.usage.input + model.usage.output > 0 && (
        <p
          className="h-5 shrink-0 truncate border-t border-al-border px-1.5 font-mono text-[9px] leading-5 text-al-dim"
          title="Tokens this conversation has used: sent to the model, and written by it"
          data-testid="agent-usage"
        >
          {model.usage.input.toLocaleString()} in · {model.usage.output.toLocaleString()} out
        </p>
      )}
    </section>
  )
}
