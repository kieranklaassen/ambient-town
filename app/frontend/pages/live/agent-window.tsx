import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type CSSProperties,
  type KeyboardEvent,
  type PointerEvent,
  type ReactNode,
} from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { ToolActivity, ToolCaller } from '@/agent/run'
import { AGENT_TOOLS, TOOL_AREAS } from '@/agent/tools'

import type { AgentProgress, AgentWindowModel, TranscriptEntry } from './use-agent'
import { WORKSTATION_CELL } from './workstation-layout'

interface AgentWindowProps {
  model: AgentWindowModel
  storage: StorageLike | null
  /** A pane of the shell at the right of the field, placed by `style`; otherwise a window over the page. */
  docked?: boolean
  /** False where the shell is too narrow for the pane: the window stays a window. */
  canDock?: boolean
  onDockedChange?: (docked: boolean) => void
  style?: CSSProperties
  /** The docked pane's divider. */
  children?: ReactNode
}

export const AGENT_WINDOW_PLACE_KEY = 'ambient-live.agent-window.place'

/** The floating window's size in cells of the shell's module. */
const WIDTH = 19 * WORKSTATION_CELL
const HEIGHT = 24 * WORKSTATION_CELL

/** Each fits one row of the pane at the width it opens at. */
const SUGGESTIONS = [
  'Make a slow glassy pad in D minor and paint it across the first half',
  'Make three sounds for a rainy night and lay them out',
  'Put a tape echo into a long reverb on the selected sound',
  'What is on the timeline right now?',
]

const CALLER_LABELS: Record<ToolCaller, string | null> = {
  window: null,
  webmcp: 'WebMCP',
  script: 'script',
  bridge: 'outside',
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

/** How far the agent is, in words. The model never says how many steps are to come, so no total is shown. */
export function progressWords(progress: AgentProgress | null): string {
  if (!progress) return 'Working'
  if (progress.running) return `Step ${progress.done + 1}`
  return progress.done === 0 ? 'Thinking' : `Step ${progress.done} done, thinking`
}

/** The square before a step: filled when it is done, red when it failed, hollow while it runs. */
function StepMark({ state }: { state: 'done' | 'failed' | 'running' }) {
  const look = { done: 'bg-al-accent', failed: 'bg-al-danger', running: 'ring-1 ring-inset ring-al-accent' }[state]
  return <span aria-hidden="true" className={`size-1.5 shrink-0 ${look}`} />
}

/** A step's left edge: under the words of the conversation, or at the pane's edge where there are none. */
const stepInset = (flush: boolean) => (flush ? 'pl-1.5' : 'pl-12')

interface ToolRowProps {
  activity: ToolActivity
  model: AgentWindowModel
  flush: boolean
}

function ToolRow({ activity, model, flush }: ToolRowProps) {
  const [open, setOpen] = useState(false)
  const { outcome } = activity
  // An agent that came over the bridge and said who it is goes by its own name.
  const caller = activity.agent ?? CALLER_LABELS[activity.caller]
  const summary = summarizeArguments(activity.arguments)
  const undo = model.undoFor(activity)
  return (
    <div
      className="border-b border-al-line text-[10px]"
      data-testid="agent-tool-row"
      data-tool={activity.tool}
      data-ok={outcome.ok}
    >
      <div className="flex h-[19px] items-stretch">
        <button
          type="button"
          onClick={() => setOpen(!open)}
          aria-expanded={open}
          title="What was asked and what came back"
          className={`flex min-w-0 flex-1 cursor-pointer select-none items-center gap-1.5 pr-1.5 text-left text-al-muted hover:bg-al-raised hover:text-al-text ${stepInset(flush)}`}
        >
          <StepMark state={outcome.ok ? 'done' : 'failed'} />
          <span className="shrink-0 text-al-text">{activity.title}</span>
          <span className="min-w-0 flex-1 truncate font-mono text-[9px] text-al-dim">{summary}</span>
          {caller && (
            <span className="shrink-0 text-[9px] uppercase tracking-wide text-al-dim" title="Called by an agent outside this window">
              {caller}
            </span>
          )}
        </button>
        {undo === 'undone' && (
          <span className="flex shrink-0 items-center px-1.5 text-al-dim" data-testid="agent-undone">
            Undone
          </span>
        )}
        {undo !== null && undo !== 'undone' && (
          <button
            type="button"
            onClick={() => model.undo(activity)}
            title={
              undo.changes === 1
                ? 'Take this step back'
                : `Take this step back, and the ${undo.changes === 2 ? 'change' : `${undo.changes - 1} changes`} made after it`
            }
            className="shrink-0 cursor-pointer px-1.5 text-al-muted hover:bg-al-raised hover:text-al-text"
            data-testid="agent-undo"
          >
            Undo
          </button>
        )}
      </div>
      {open && (
        <>
          {!outcome.ok && <p className={`pr-1.5 pb-1 leading-4 text-al-danger ${stepInset(flush)}`}>{outcome.error}</p>}
          <pre className="max-h-40 overflow-auto whitespace-pre-wrap break-words bg-al-sunken px-1.5 py-1 font-mono text-[9px] leading-4 text-al-muted">
            {`${activity.tool} ${JSON.stringify(activity.arguments, null, 1)}`}
            {outcome.ok ? `\n\n${JSON.stringify(outcome.result, null, 1)}` : ''}
          </pre>
        </>
      )}
    </div>
  )
}

/** What was said, after who said it. */
function Said({ who, text, testId }: { who: 'You' | 'Agent'; text: string; testId: string }) {
  return (
    <p className="flex gap-2 border-b border-al-line px-1.5 pt-0.5 pb-px text-[11px] leading-4" data-testid={testId}>
      <span className="w-[34px] shrink-0 text-[9px] text-al-dim">{who}</span>
      <span className={`min-w-0 flex-1 whitespace-pre-wrap break-words ${who === 'You' ? 'text-al-text' : 'text-al-muted'}`}>
        {text}
      </span>
    </p>
  )
}

function Entry({ entry, model, flush }: { entry: TranscriptEntry; model: AgentWindowModel; flush: boolean }) {
  switch (entry.kind) {
    case 'person':
      return <Said who="You" text={entry.text} testId="agent-said-person" />
    case 'agent':
      return <Said who="Agent" text={entry.text} testId="agent-said-agent" />
    case 'tool':
      return <ToolRow activity={entry.activity} model={model} flush={flush} />
    case 'note':
      return (
        <p
          className={`border-b border-al-line pt-0.5 pr-1.5 pb-px text-[10px] leading-4 ${stepInset(flush)} ${entry.tone === 'error' ? 'text-al-danger' : 'text-al-dim'}`}
          role={entry.tone === 'error' ? 'alert' : 'status'}
          data-testid="agent-note"
        >
          {entry.text}
        </p>
      )
  }
}

/** A list under a one-row head that folds it away: its name, and how many it holds. */
function Group({ title, count, children }: { title: string; count: number; children: ReactNode }) {
  const [open, setOpen] = useState(true)
  return (
    <>
      <button
        type="button"
        onClick={() => setOpen(!open)}
        aria-expanded={open}
        className="flex h-5 w-full shrink-0 cursor-pointer select-none items-center gap-1.5 border-b border-al-border bg-al-raised px-1.5 text-left text-al-muted hover:text-al-text"
        data-testid="agent-group"
      >
        <svg viewBox="0 0 8 8" className="size-[7px] shrink-0" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.2">
          <path d={open ? 'M1 2.5L4 5.5L7 2.5' : 'M2.5 1L5.5 4L2.5 7'} />
        </svg>
        <span className="text-[10px] uppercase tracking-[0.06em]">{title}</span>
        <span className="ml-auto font-mono text-[10px] text-al-dim">{count}</span>
      </button>
      {open && children}
    </>
  )
}

/** Every tool an outside agent has, by area. */
const TOOLS_BY_AREA = TOOL_AREAS.map((area) => ({
  ...area,
  tools: AGENT_TOOLS.filter((tool) => tool.area === area.id).map((tool) => tool.name),
}))

/** Why the chat cannot run here, and what works all the same. */
function Unavailable({ model }: { model: AgentWindowModel }) {
  const outside =
    'An agent outside this page (Codex, a browser assistant) can still work every control: through WebMCP, and through window.ambientLive.'
  return (
    <>
      <div className="border-b border-al-border px-1.5 py-1.5 text-[10px] leading-[1.45] text-al-muted" data-testid="agent-unavailable">
        {model.server?.signedOut ? (
          <p data-testid="agent-signed-out">Sign in to talk to the agent: its model is reached through your account.</p>
        ) : model.server ? (
          <p>
            The agent has no API key yet. Set <span className="font-mono text-al-text">ANTHROPIC_API_KEY</span> in the
            server’s environment and restart it (the model is {model.server.model}).
          </p>
        ) : (
          <p>The chat needs the full app and a model key, and this build runs without them.</p>
        )}
        <p className="mt-1">{outside}</p>
      </div>
      <Group title="Works from outside" count={AGENT_TOOLS.length}>
        {TOOLS_BY_AREA.map((area) => (
          <p
            key={area.id}
            className="flex h-5 items-center gap-1.5 border-b border-al-line px-1.5 text-[10px]"
            title={area.tools.join(', ')}
            data-testid="agent-outside-area"
          >
            <span className="shrink-0 text-al-text">{area.label}</span>
            <span className="min-w-0 flex-1 truncate font-mono text-[9px] text-al-dim">{area.tools.join(' · ')}</span>
            <span className="shrink-0 font-mono text-[9px] text-al-dim">{area.tools.length}</span>
          </p>
        ))}
      </Group>
    </>
  )
}

/**
 * The agent pane: say what you want and watch it done. The agent works with
 * the same tools whether it is the model behind this pane or one driving the
 * page from outside, and every tool call is a step here.
 *
 * It is docked at the right of the field, where the shell places it and its
 * divider sizes it, or it floats over the page as a window that is moved by
 * its title bar.
 */
export default function AgentWindow({
  model,
  storage,
  docked = false,
  canDock = true,
  onDockedChange,
  style,
  children,
}: AgentWindowProps) {
  const [place, setPlace] = useState<Place>(() => readPlace(storage))
  const [draft, setDraft] = useState('')
  const drag = useRef<{ pointerId: number; dx: number; dy: number } | null>(null)
  const transcript = useRef<HTMLDivElement>(null)
  const composer = useRef<HTMLTextAreaElement>(null)
  const canTalk = model.server?.available === true
  // A docked pane that comes back open with the page leaves the keys to the instrument.
  const wasOpen = useRef(docked && model.open)

  // The newest row stays in view.
  useLayoutEffect(() => {
    const list = transcript.current
    if (list) list.scrollTop = list.scrollHeight
  }, [model.entries, model.busy, model.progress, model.open])

  useEffect(() => {
    if (model.open && canTalk && !wasOpen.current) composer.current?.focus()
    wasOpen.current = model.open
  }, [model.open, canTalk])

  useEffect(() => {
    const keep = () => setPlace((current) => placeWithin(current))
    window.addEventListener('resize', keep)
    return () => window.removeEventListener('resize', keep)
  }, [])

  if (!model.open) return null

  function startDrag(event: PointerEvent<HTMLDivElement>) {
    if (docked || (event.target as HTMLElement).closest('button')) return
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
    if (!canTalk || model.busy) return
    // Send with nothing written points at where to write.
    if (!draft.trim()) return void composer.current?.focus()
    model.send(draft)
    setDraft('')
  }
  function onComposerKey(event: KeyboardEvent<HTMLTextAreaElement>) {
    if (event.key === 'Enter' && !event.shiftKey && !event.nativeEvent.isComposing) {
      event.preventDefault()
      submit()
    }
  }

  const status = !canTalk ? 'not available' : model.busy ? 'working' : 'ready'
  const started = model.entries.length > 0
  const running = model.busy ? (model.progress?.running ?? null) : null

  return (
    <section
      role={docked ? undefined : 'dialog'}
      aria-label="Agent"
      className={
        docked
          ? 'workstation-region relative sg-col-1 sg-span-edge sg-row-1 sg-rows-1 flex flex-col border-l border-al-rule bg-al-panel text-[11px]'
          : 'fixed z-40 flex flex-col border border-al-rule bg-al-panel text-[11px]'
      }
      style={
        docked
          ? style
          : {
              left: place.left,
              top: place.top,
              width: WIDTH,
              height: `min(${HEIGHT}px, calc(100dvh - ${place.top}px))`,
            }
      }
      data-testid="agent-window"
      data-pane={docked ? 'docked' : 'floating'}
    >
      <div
        className={`al-bar flex h-5 shrink-0 select-none items-stretch border-b border-al-border bg-al-raised ${docked ? '' : 'cursor-move touch-none'}`}
        onPointerDown={startDrag}
        onPointerMove={moveDrag}
        onPointerUp={endDrag}
        onPointerCancel={endDrag}
        title={docked ? undefined : 'Drag to move'}
      >
        <h2 className="flex min-w-0 flex-1 items-center gap-1.5 pl-1.5 text-[11px] font-normal text-al-text">
          <span aria-hidden="true" className={`size-1.5 shrink-0 ${canTalk ? 'bg-al-accent' : 'bg-al-dim'}`} />
          Agent
          <span
            className="truncate text-[10px] text-al-muted"
            title={model.server ? `The model is ${model.server.model}` : undefined}
            data-testid="agent-status"
          >
            {status}
          </span>
          {model.server && (
            <span className="sr-only" data-testid="agent-model">
              {model.server.model}
            </span>
          )}
        </h2>
        <button
          type="button"
          onClick={model.clear}
          disabled={!started}
          className="al-cell w-10 border-l border-r-0"
          title="Start a new conversation. What was made and painted stays."
          data-testid="agent-new"
        >
          New
        </button>
        {docked ? (
          <button
            type="button"
            onClick={() => onDockedChange?.(false)}
            className="al-cell w-11 border-l border-r-0"
            title="Pop the agent out as a window you can move"
            data-testid="agent-float"
          >
            Float
          </button>
        ) : (
          <button
            type="button"
            onClick={() => onDockedChange?.(true)}
            disabled={!canDock}
            className="al-cell w-11 border-l border-r-0"
            title={canDock ? 'Dock the agent at the right of the field' : 'The page is too narrow to dock the agent'}
            data-testid="agent-dock"
          >
            Dock
          </button>
        )}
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
        className="min-h-0 flex-1 overflow-y-auto"
        aria-live="polite"
        data-testid="agent-transcript"
      >
        {!canTalk && <Unavailable model={model} />}
        {!canTalk && started && (
          <Group title="From outside" count={model.entries.length}>
            {model.entries.map((entry) => (
              <Entry key={entry.id} entry={entry} model={model} flush />
            ))}
          </Group>
        )}
        {canTalk && !started && (
          <div data-testid="agent-suggestions">
            <p className="border-b border-al-border px-1.5 py-1.5 text-[10px] leading-[1.45] text-al-muted">
              Ask for a sound, a layout or a change. It uses the same controls you do, and what it puts on
              the timeline can be undone step by step.
            </p>
            <Group title="Try" count={SUGGESTIONS.length}>
              {SUGGESTIONS.map((suggestion) => (
                <button
                  key={suggestion}
                  type="button"
                  onClick={() => model.send(suggestion)}
                  className="flex h-5 w-full cursor-pointer items-center justify-between gap-1.5 border-b border-al-line px-1.5 text-left text-[10px] text-al-text hover:bg-al-raised"
                  data-testid="agent-suggestion"
                >
                  <span className="truncate">{suggestion}</span>
                  <svg
                    viewBox="0 0 14 19"
                    className="h-[19px] w-3.5 shrink-0 text-al-muted"
                    aria-hidden="true"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="1.2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  >
                    <path d="M3 9.5H9" strokeDasharray="1.5 3" />
                    <path d="M6 6.5L9.5 9.5L6 12.5" />
                  </svg>
                </button>
              ))}
            </Group>
          </div>
        )}
        {canTalk && model.entries.map((entry) => <Entry key={entry.id} entry={entry} model={model} flush={false} />)}
        {running && (
          <p
            className="flex h-5 items-center gap-1.5 border-b border-al-line pr-1.5 pl-12 text-[10px]"
            data-testid="agent-tool-running"
            data-tool={running.tool}
          >
            <StepMark state="running" />
            <span className="shrink-0 text-al-text">{running.title}</span>
            <span className="min-w-0 flex-1 truncate font-mono text-[9px] text-al-dim">
              {summarizeArguments(running.arguments)}
            </span>
          </p>
        )}
        {model.busy && (
          <div className="flex h-5 items-stretch pl-12 text-[10px]">
            <span className="flex min-w-0 flex-1 items-center text-al-dim" role="status" data-testid="agent-busy">
              {progressWords(model.progress)}
            </span>
            <button
              type="button"
              onClick={model.stop}
              title="Stop the agent where it is. What it has done stays."
              className="shrink-0 cursor-pointer px-1.5 text-al-text hover:bg-al-raised"
              data-testid="agent-stop"
            >
              Stop
            </button>
          </div>
        )}
        {!model.busy && model.canResume && (
          <button
            type="button"
            onClick={model.resume}
            className="block h-5 w-full cursor-pointer border-b border-al-line pr-1.5 pl-12 text-left text-[10px] text-al-accent hover:bg-al-raised"
            data-testid="agent-resume"
          >
            Try again
          </button>
        )}
      </div>
      <form
        className="al-bar flex h-[60px] shrink-0 items-stretch border-t border-al-rule"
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
          placeholder={
            !canTalk ? 'Not available here' : started ? 'Add to this, or ask for a change' : 'Ask for a sound or a change'
          }
          aria-label="Message to the agent"
          rows={3}
          className="al-field min-w-0 flex-1 resize-none py-[5px] leading-4"
          data-testid="agent-input"
        />
        <button
          type="submit"
          disabled={!canTalk || model.busy}
          className={`al-cell w-[60px] border-l border-r-0 ${canTalk && !model.busy ? 'al-cell--on' : ''}`}
          data-testid="agent-send"
        >
          Send
        </button>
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
      {docked && children}
    </section>
  )
}
