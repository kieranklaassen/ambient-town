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
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import type { AgentKeyStatus, KeyPassed } from '@/agent/desktop'
import type { ToolActivity, ToolCaller } from '@/agent/run'
import { AGENT_TOOLS, TOOL_AREAS } from '@/agent/tools'

import AccountKeyField from './account-key-field'
import { keysLine } from './info-keys'
import type { AccountKey } from './use-account-key'
import type { AgentProgress, AgentWindowModel, TranscriptEntry } from './use-agent'
import { HEADER_ROWS, WORKSTATION_CELL } from './workstation-layout'

interface AgentWindowProps {
  model: AgentWindowModel
  storage: StorageLike | null
  /** A pane of the shell at the right of the field, placed by `style`; otherwise a window over the page. */
  docked?: boolean
  /**
   * Put away while focus mode has the shell: nothing of the pane shows, and
   * it keeps its transcript and what is being typed for when it is back.
   */
  away?: boolean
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
  // A call from a station goes by that station's name.
  station: 'station',
}

interface Place {
  left: number
  top: number
}

/** The window is never over the top bar, which is this tall. */
const UNDER_BAR_PX = HEADER_ROWS * WORKSTATION_CELL

/** Kept on the grid and on screen. */
function placeWithin(place: Place): Place {
  const snap = (px: number) => Math.round(px / WORKSTATION_CELL) * WORKSTATION_CELL
  // The last grid line the whole window still fits before.
  const within = (px: number) => Math.floor(px / WORKSTATION_CELL) * WORKSTATION_CELL
  const maxLeft = Math.max(0, within(window.innerWidth - WIDTH))
  const maxTop = Math.max(UNDER_BAR_PX, within(window.innerHeight - 2 * WORKSTATION_CELL))
  return {
    left: Math.min(maxLeft, Math.max(0, snap(place.left))),
    top: Math.min(maxTop, Math.max(UNDER_BAR_PX, snap(place.top))),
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
  return placeWithin({ left: window.innerWidth - WIDTH - WORKSTATION_CELL, top: UNDER_BAR_PX + WORKSTATION_CELL })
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

/**
 * The square before a step: filled when it is done, red when it failed, hollow while it runs. It keeps to the
 * middle of its row, whose words, in two sizes and two faces, stand on one baseline.
 */
function StepMark({ state }: { state: 'done' | 'failed' | 'running' }) {
  const look = { done: 'bg-al-accent', failed: 'bg-al-danger', running: 'ring-1 ring-inset ring-al-accent' }[state]
  return <span aria-hidden="true" className={`size-1.5 shrink-0 self-center ${look}`} />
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
          className={`flex min-w-0 flex-1 cursor-pointer select-none items-baseline gap-1.5 pr-1.5 text-left leading-[19px] text-al-muted hover:bg-al-raised hover:text-al-text ${stepInset(flush)}`}
          {...infoProps(
            'Step',
            outcome.ok
              ? `A step an agent carried out: the control it used and what it gave it. ${
                  open
                    ? 'Under it is exactly what was asked and what came back; a press shuts it again.'
                    : 'A press opens it onto exactly what was asked and what came back.'
                }`
              : `A step that failed: the control an agent tried and what it gave it. ${
                  open
                    ? 'Under it is why it failed and what was asked; a press shuts it again.'
                    : 'A press opens it onto why it failed and what was asked.'
                }`,
          )}
        >
          <StepMark state={outcome.ok ? 'done' : 'failed'} />
          <span className="shrink-0 text-al-text">{activity.title}</span>
          <span className="min-w-0 flex-1 truncate font-mono text-[9px] text-al-dim">{summary}</span>
          {caller && (
            <span
              className="shrink-0 text-[9px] uppercase tracking-wide text-al-dim"
              title="Called by an agent outside this window"
              {...infoProps(
                'Outside agent',
                activity.caller === 'webmcp'
                  ? 'Asked for by an agent outside this window, through WebMCP: an assistant built into the browser, for instance.'
                  : activity.caller === 'bridge'
                    ? 'Asked for by an agent outside the app, such as Claude Code or Codex, over the bridge on this machine. It goes by the name it gave. The switch is Outside agent in Settings.'
                    : activity.caller === 'station'
                      ? 'Asked for by an agent on another station of this account, one in control mode: what it asks for is done here, where the sound is. It goes by that station\'s name.'
                      : 'Asked for from outside this window, by a script that drives the page through window.ambientLive.',
              )}
            >
              {caller}
            </span>
          )}
        </button>
        {undo === 'undone' && (
          <span
            className="flex shrink-0 items-center px-1.5 text-al-dim"
            data-testid="agent-undone"
            {...infoProps(
              'Undone',
              'Taken back, here or with Undo in the top bar: what the step changed is no longer in the arrangement.',
            )}
          >
            Undone
          </span>
        )}
        {undo === 'gone' && (
          <span
            className="flex shrink-0 items-center px-1.5 text-al-dim"
            data-testid="agent-gone"
            {...infoProps(
              'Earlier piece',
              'This step was made in the piece that was here before: a new session, or one that was opened, took its place. It was not taken back, and nothing in this piece undoes it.',
            )}
          >
            Earlier piece
          </span>
        )}
        {undo !== null && undo !== 'undone' && undo !== 'gone' && (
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
            {...infoProps(
              'Undo step',
              undo.changes === 1
                ? 'Takes this step back. It is the last change to the arrangement, so nothing else goes with it.'
                : `Takes this step back, and with it the ${
                    undo.changes === 2 ? 'change' : `${undo.changes - 1} changes`
                  } made after it, your own included: undo walks back through the arrangement in order.`,
            )}
          >
            Undo
          </button>
        )}
      </div>
      {open && (
        <>
          {!outcome.ok && (
            <p
              className={`pr-1.5 pb-1 leading-4 text-al-danger ${stepInset(flush)}`}
              {...infoProps('Why it failed', 'What the control reported when the step failed. The agent is given the same line.')}
            >
              {outcome.error}
            </p>
          )}
          <pre
            className="max-h-40 overflow-auto whitespace-pre-wrap break-words bg-al-sunken px-1.5 py-1 font-mono text-[9px] leading-4 text-al-muted"
            {...infoProps(
              'Step detail',
              outcome.ok
                ? 'The name of the tool with exactly what it was given, and under that what came back.'
                : 'The name of the tool with exactly what it was given. A failed step has nothing that came back.',
            )}
          >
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
    <p
      className="flex gap-2 border-b border-al-line px-1.5 pt-0.5 pb-px text-[11px] leading-4"
      data-testid={testId}
      {...(who === 'You'
        ? infoProps('Your message', 'Something you asked the agent for, as you wrote it.')
        : infoProps('Answer', 'What the agent said back. The steps it took are the rows above it.'))}
    >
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
          {...infoProps(
            'Note',
            entry.tone === 'error'
              ? 'Something went wrong and the agent could not answer; the line says what. Try again, when it shows below, picks the message up.'
              : 'A remark from the page and not from the agent, for instance that it was stopped.',
          )}
        >
          {entry.text}
        </p>
      )
  }
}

/** A list under a one-row head that folds it away: its name, and how many it holds. `info` says what the list is. */
function Group({ title, count, info, children }: { title: string; count: number; info: string; children: ReactNode }) {
  const [open, setOpen] = useState(true)
  return (
    <>
      <button
        type="button"
        onClick={() => setOpen(!open)}
        aria-expanded={open}
        className="flex h-5 w-full shrink-0 cursor-pointer select-none items-center gap-1.5 border-b border-al-border bg-al-raised px-1.5 text-left text-al-muted hover:text-al-text"
        data-testid="agent-group"
        {...infoProps(
          title,
          `${info} The number is how many there are. ${
            open ? 'A press on this head folds the list away.' : 'The list is folded away: a press on this head shows it.'
          }`,
        )}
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

/** What the desktop app saw where a key could be and left alone, each in a sentence. */
const PASSED_OVER: Record<KeyPassed, string> = {
  login: 'A Claude Code login was found and left alone.',
  gateway: 'A key that is for a gateway, not for Anthropic, was found and left alone.',
  admin: 'An admin key was found and left alone: it cannot ask a model anything.',
}

/** Why the desktop app has no key to ask its model with, and the one thing to do about it. */
export function missingKeyWords(key: AgentKeyStatus | 'looking'): string[] {
  if (key === 'looking') return ['Looking for an API key on this computer…']
  const give =
    'Create an API key in the Claude Console (platform.claude.com), copy it, and press Use key on clipboard under Agent key in Settings.'
  if (!key.automatic) {
    return [`The app is not looking for an API key: Agent key in Settings is off, and it was given none. ${give}`]
  }
  return [
    `No API key was found on this computer. ${give}`,
    ...key.passed.filter((passed) => passed !== 'login').map((passed) => PASSED_OVER[passed]),
    `${key.passed.includes('login') ? PASSED_OVER.login : 'Being signed in to Claude Code does not count.'} Anthropic keeps that login for Claude Code itself, so another app may not run on it.`,
  ]
}

/** What stands over the field a key is pasted into: that there is none yet, or that the one kept is lost. */
export function ownKeyWords(key: Pick<AccountKey, 'status'>): string {
  const kept = 'It is kept encrypted with your account and is not shown again.'
  return key.status.unreadable
    ? `The API key kept with your account can no longer be read. Paste it again below and press Keep. ${kept}`
    : `The agent has no API key yet. Paste an Anthropic API key of your own below and press Keep. ${kept} A key is made in the Claude Console (platform.claude.com).`
}

/** Why the chat cannot run here, and what works all the same. */
function Unavailable({ model }: { model: AgentWindowModel }) {
  const outside =
    'An agent outside this page (Codex, a browser assistant) can still work every control: through WebMCP, and through window.ambientLive.'
  // Signed in to the Rails app with no key anywhere: the account can be given one of its own, here.
  const ownKey = model.server?.signedOut ? undefined : model.server?.ownKey
  const note = 'border-b border-al-border px-1.5 py-1.5 text-[10px] leading-[15px] text-al-muted'
  const onTheServer = model.server && (
    <>
      Set <span className="font-mono text-al-text">ANTHROPIC_API_KEY</span> in the server’s environment and restart it
      (the model is {model.server.model}).
    </>
  )
  return (
    <>
      <div
        className={note}
        data-testid="agent-unavailable"
        {...infoProps(
          'Chat not available',
          model.server?.signedOut
            ? 'The chat needs you signed in: its model is reached through your account. An agent outside the page can use every control all the same.'
            : model.server?.key
              ? 'The chat asks its model with an API key from this computer, and the app has none. Agent key in Settings shows where it looked and takes a key from the clipboard. An agent outside the app can use every control all the same.'
              : ownKey
                ? 'The chat asks its model with an API key, and neither your account nor the server has one. Paste a key of your own in the row below, or under Agent key in Settings. An agent outside the page can use every control all the same.'
                : 'Why the chat cannot run here, and what works all the same: an agent outside the page can use every control.',
        )}
      >
        {model.server?.signedOut ? (
          <p data-testid="agent-signed-out">Sign in to talk to the agent: its model is reached through your account.</p>
        ) : model.server?.key ? (
          missingKeyWords(model.server.key).map((words, index) => (
            <p key={words} className={index > 0 ? 'mt-1' : undefined} data-testid="agent-no-key">
              {words}
            </p>
          ))
        ) : ownKey ? (
          <p data-testid="agent-own-key-ask">{ownKeyWords(ownKey)}</p>
        ) : model.server ? (
          <p>The agent has no API key yet. {onTheServer}</p>
        ) : (
          <p>The chat needs the full app and a model key, and this build runs without them.</p>
        )}
        {!ownKey && <p className="mt-1">{outside}</p>}
      </div>
      {ownKey && (
        <>
          <AccountKeyField accountKey={ownKey} testId="agent-own-key" />
          {ownKey.note && (
            <p
              className="border-b border-al-border px-1.5 pt-0.5 pb-px text-[10px] leading-4 text-al-danger"
              role="alert"
              data-testid="agent-own-key-note"
              {...infoProps('Key not kept', 'Why the server did not keep what was pasted. Nothing was changed: paste an API key and press Keep again.')}
            >
              {ownKey.note}
            </p>
          )}
          <div
            className={note}
            {...infoProps(
              'Other ways',
              'Whoever runs the server can give it a key of its own, which every account without one then uses. And an agent outside the page needs no key here at all.',
            )}
          >
            <p>
              Whoever runs the server can give it a key instead: <span className="font-mono text-al-text">ANTHROPIC_API_KEY</span>{' '}
              in its environment, and a restart (the model is {model.server?.model}).
            </p>
            <p className="mt-1">{outside}</p>
          </div>
        </>
      )}
      <Group
        title="Works from outside"
        count={AGENT_TOOLS.length}
        info="Every tool an agent outside the page can call, grouped by the part of the page it works."
      >
        {TOOLS_BY_AREA.map((area) => (
          <p
            key={area.id}
            className="flex h-5 items-baseline gap-1.5 border-b border-al-line px-1.5 text-[10px] leading-[19px]"
            title={area.tools.join(', ')}
            data-testid="agent-outside-area"
            {...infoProps(
              'Tool area',
              'The tools an agent outside the page can call for this part of the page: their names, and at the right how many. Rest the pointer on the row to read the names in full.',
            )}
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
  away = false,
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

  // Whether the list stood at its end when it was last scrolled, by a row coming or by hand.
  const atEnd = useRef(true)
  // The newest row stays in view.
  useLayoutEffect(() => {
    const list = transcript.current
    if (list) list.scrollTop = list.scrollHeight
    // Also while it is away and has no height to scroll: the rows that came are what it comes back to.
    atEnd.current = true
  }, [model.entries, model.busy, model.progress, model.open])
  // A pane that focus mode had put away has no height to scroll while it is away, and comes back where it stood
  // before the rows that came meanwhile; a pane popped out as a window is shorter than it was docked. Neither
  // brings a row with it. So back from focus mode, or popped out or docked, the list is at its end again if that
  // is where it stood, and left where it is read if the person had scrolled up.
  useLayoutEffect(() => {
    const list = transcript.current
    if (list && atEnd.current) list.scrollTop = list.scrollHeight
  }, [away, docked])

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
  // What the square and the word after the pane's name say in the info view.
  const statusInfo = infoProps(
    'Agent status',
    !canTalk
      ? 'Not available: the chat cannot run here, and the square is dim. The list below says why.'
      : model.busy
        ? 'Working: the agent is thinking or carrying out a step. Stop, under the steps, halts it.'
        : `Ready for a message.${model.server ? ` The model behind the agent is ${model.server.model}.` : ''}`,
  )
  const started = model.entries.length > 0
  const running = model.busy ? (model.progress?.running ?? null) : null

  return (
    <section
      role={docked ? undefined : 'dialog'}
      aria-label="Agent"
      className={
        docked
          ? `workstation-region lm-pane relative sg-col-1 sg-span-edge sg-row-1 sg-rows-1 flex-col border-l border-al-rule bg-al-panel text-[11px] ${away ? 'hidden' : 'flex'}`
          : 'fixed z-40 flex flex-col border border-al-rule bg-al-panel text-[11px]'
      }
      style={
        docked
          ? style
          : {
              left: place.left,
              top: place.top,
              width: WIDTH,
              // No wider than the screen: on a phone the window is the screen's width, title bar and all.
              maxWidth: '100vw',
              height: `min(${HEIGHT}px, calc(100dvh - ${place.top}px))`,
            }
      }
      data-testid="agent-window"
      data-pane={docked ? 'docked' : 'floating'}
      data-away={away ? '' : undefined}
      {...infoProps(
        'Agent',
        'Say in words what you want, a sound, a layout or a change, and the agent does it with the same controls you use. Each thing it does shows as a step.',
      )}
    >
      <div
        className={`al-bar flex h-5 shrink-0 select-none items-stretch border-b border-al-border bg-al-raised ${docked ? '' : 'cursor-move touch-none'}`}
        onPointerDown={startDrag}
        onPointerMove={moveDrag}
        onPointerUp={endDrag}
        onPointerCancel={endDrag}
        title={docked ? undefined : 'Drag to move'}
        {...infoProps(
          'Agent',
          docked
            ? 'The agent pane, docked at the right of the field. Drag its left edge to resize it; Float pops it out as a window.'
            : 'Drag this bar to move the window. It stays on screen and opens where it was left.',
        )}
      >
        <h2 className="flex min-w-0 flex-1 items-center gap-1.5 pl-1.5 text-[11px] font-normal text-al-text">
          <span
            aria-hidden="true"
            className={`size-1.5 shrink-0 ${canTalk ? 'bg-al-accent' : 'bg-al-dim'}`}
            {...statusInfo}
          />
          Agent
          <span
            className="truncate text-[10px] text-al-muted"
            title={model.server?.model ? `The model is ${model.server.model}` : undefined}
            data-testid="agent-status"
            {...statusInfo}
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
          {...infoProps(
            'New conversation',
            started
              ? 'Starts a new conversation: the list is emptied, work in hand is stopped and the agent no longer has what was said. What was made and painted stays.'
              : 'The conversation is empty, so there is nothing to start over.',
          )}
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
            {...infoProps(
              'Float',
              'Pops the agent out of the page as a window you can move by its title bar. The field gets its room back.',
            )}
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
            {...infoProps(
              'Dock',
              canDock
                ? 'Docks the agent as a pane at the right of the field, where it stays beside your work and its left edge resizes it.'
                : 'The page is too narrow to dock the agent beside the browser and the field. Make the window wider and it can dock.',
            )}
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
          {...infoProps(
            'Close',
            'Hides the agent. The conversation is kept and work in hand carries on; Agent in the top bar shows it again.',
          )}
        >
          ×
        </button>
      </div>
      <div
        ref={transcript}
        onScroll={(event) => {
          const list = event.currentTarget
          // Put away it has no height, and says nothing of where it stood.
          if (list.clientHeight > 0) atEnd.current = list.scrollHeight - list.scrollTop - list.clientHeight < 2
        }}
        className="min-h-0 flex-1 overflow-y-auto"
        aria-live="polite"
        data-testid="agent-transcript"
        {...infoProps(
          'Conversation',
          canTalk
            ? 'What you asked, what the agent answered and every step it took, in order. The newest row is kept in view.'
            : 'Why the chat cannot run here, what agents outside the page can use, and the steps they have taken.',
        )}
      >
        {!canTalk && <Unavailable model={model} />}
        {!canTalk && started && (
          <Group
            title="From outside"
            count={model.entries.length}
            info="The steps that agents outside the page have taken, in order."
          >
            {model.entries.map((entry) => (
              <Entry key={entry.id} entry={entry} model={model} flush />
            ))}
          </Group>
        )}
        {canTalk && !started && (
          <div data-testid="agent-suggestions">
            <p className="border-b border-al-border px-1.5 py-1.5 text-[10px] leading-[15px] text-al-muted">
              Ask for a sound, a layout or a change. It uses the same controls you do, and what it puts on
              the timeline can be undone step by step.
            </p>
            <Group title="Try" count={SUGGESTIONS.length} info="Things to ask for. A press on one sends it.">
              {SUGGESTIONS.map((suggestion) => (
                <button
                  key={suggestion}
                  type="button"
                  onClick={() => model.send(suggestion)}
                  className="flex h-5 w-full cursor-pointer items-center justify-between gap-1.5 border-b border-al-line px-1.5 text-left text-[10px] text-al-text hover:bg-al-raised"
                  data-testid="agent-suggestion"
                  {...infoProps('Suggestion', 'Sends this request to the agent as if you had typed it.')}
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
            className="flex h-5 items-baseline gap-1.5 border-b border-al-line pr-1.5 pl-12 text-[10px] leading-[19px]"
            data-testid="agent-tool-running"
            data-tool={running.tool}
            {...infoProps(
              'Step in progress',
              'The step the agent is carrying out now: the control it is using and what it gave it. It joins the list when it is done.',
            )}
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
            <span
              className="flex min-w-0 flex-1 items-center text-al-dim"
              role="status"
              data-testid="agent-busy"
              {...infoProps(
                'Progress',
                'How far the agent is: thinking, or which step it is on. No total is shown, because the model does not say how many steps are to come.',
              )}
            >
              {progressWords(model.progress)}
            </span>
            <button
              type="button"
              onClick={model.stop}
              title="Stop the agent where it is. What it has done stays."
              className="shrink-0 cursor-pointer px-1.5 text-al-text hover:bg-al-raised"
              data-testid="agent-stop"
              {...infoProps(
                'Stop',
                'Stops the agent where it is. What it has done so far stays, and Try again lets it pick the message up.',
              )}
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
            {...infoProps(
              'Try again',
              'Lets the agent pick up the last message, which got no answer because of an error or a Stop. Nothing has to be typed again.',
            )}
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
          {...infoProps(
            'Message',
            !canTalk
              ? 'The chat is not available here, so there is nothing to write to. The list above says why.'
              : model.busy
                ? infoText(
                    'Write the next thing while the agent works: it is kept here until the agent has finished or been stopped.',
                    'Shift+Enter starts a new line.',
                  )
                : infoText(
                    'Write what the agent should make or change, in plain words.',
                    'Enter sends it. Shift+Enter starts a new line.',
                  ),
          )}
        />
        <button
          type="submit"
          disabled={!canTalk || model.busy}
          className={`al-cell w-[60px] border-l border-r-0 ${canTalk && !model.busy ? 'al-cell--on' : ''}`}
          data-testid="agent-send"
          {...infoProps(
            'Send',
            !canTalk
              ? 'The chat is not available here, so there is nothing to send.'
              : model.busy
                ? 'The agent is working. Sending waits until it has finished or been stopped.'
                : infoText(
                    'Sends what is written to the agent. With nothing written, it puts the cursor in the message box.',
                    keysLine('Enter'),
                  ),
          )}
        >
          Send
        </button>
      </form>
      {model.usage.input + model.usage.output > 0 && (
        <p
          className="h-5 shrink-0 truncate border-t border-al-border px-1.5 font-mono text-[9px] leading-5 text-al-dim"
          title="Tokens this conversation has used: sent to the model, and written by it"
          data-testid="agent-usage"
          {...infoProps(
            'Tokens used',
            'Tokens this conversation has used so far: in were sent to the model, out were written by it. New starts the count again.',
          )}
        >
          {model.usage.input.toLocaleString()} in · {model.usage.output.toLocaleString()} out
        </p>
      )}
      {docked && children}
    </section>
  )
}
