import {
  Fragment,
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
const HEIGHT = 28 * WORKSTATION_CELL

/** Things to ask for, each the kind of thing it does well. */
const SUGGESTIONS = [
  'Make a slow glassy pad in D minor and paint it across the first half',
  'Make three sounds for a rainy night and lay them out',
  'Put a tape echo into a long reverb on the selected sound',
  'What is on the timeline right now?',
]

const CALLER_LABELS: Record<ToolCaller, string | null> = {
  window: null,
  webmcp: 'an assistant in the browser',
  script: 'a script',
  bridge: 'an agent outside the app',
  // A call from a station goes by that station's name.
  station: 'another station',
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

/** An argument's name as it is said: `stripView` is "strip view", and a unit at its end is said after the number. */
function argumentWords(name: string): { says: string; unit: string } {
  const unit = /Db$/.test(name) ? ' dB' : /Sec$/.test(name) ? ' s' : /Hz$/.test(name) ? ' Hz' : ''
  const bare = unit ? name.replace(/(Db|Sec|Hz)$/, '') : name.replace(/Ids?$/, '')
  return { says: bare.replace(/_/g, ' ').replace(/([a-z\d])([A-Z])/g, (_, end: string, start: string) => `${end} ${start.toLowerCase()}`), unit }
}

/**
 * A call's arguments in a few words: what a row shows beside the tool's name.
 * One word alone says itself ("paper"). Of several each has its name.
 */
export function summarizeArguments(value: unknown): string {
  if (typeof value !== 'object' || value === null) return ''
  const entries = Object.entries(value as Record<string, unknown>)
  const cut = (text: string) => (text.length > 24 ? `${text.slice(0, 23)}…` : text)
  const parts = entries.map(([name, entry]) => {
    const { says, unit } = argumentWords(name)
    if (Array.isArray(entry)) return `${entry.length} ${entry.length === 1 ? says.replace(/s$/, '') : says}`
    if (typeof entry === 'boolean') return `${says} ${entry ? 'on' : 'off'}`
    if (entry === null || entry === undefined) return `no ${says}`
    if (typeof entry === 'object') return says
    if (typeof entry === 'string' && entries.length === 1) return cut(entry)
    return `${says} ${cut(String(entry))}${typeof entry === 'number' ? unit : ''}`
  })
  return parts.join(' · ')
}

/** What each tool is called on the page, by the name an agent calls it by. */
const TOOL_TITLES = new Map(AGENT_TOOLS.map((tool) => [tool.name, tool.title]))

/** A step's name. One that asked for a tool there is not has only the name it asked by, which is said in words. */
function stepName(title: string): string {
  return /^[a-z\d]+(_[a-z\d]+)+$/.test(title) ? title.charAt(0).toUpperCase() + title.slice(1).replace(/_/g, ' ') : title
}

/**
 * Why a step failed, for a person: what was wrong, with the control by the name it has on the page. What it says
 * after that is for the agent, which is given the whole line; the row has it too, once it is opened.
 */
export function failedWords(error: string): string {
  const first = /^.*?[.!?](?=\s|$)/s.exec(error)?.[0] ?? error
  return first
    .replace(/^Those arguments do not fit \w+: /, 'It was asked for in a way that does not fit: ')
    .replace(/\b[a-z\d]+(?:_[a-z\d]+)+\b/g, (name) => {
      const title = TOOL_TITLES.get(name)
      return title === undefined ? name : `“${title}”`
    })
}

/** How far the agent is, in words. The model never says how many steps are to come, so no total is shown. */
export function progressWords(progress: AgentProgress | null): string {
  if (!progress) return 'Working'
  if (progress.running) return `Step ${progress.done + 1}`
  return progress.done === 0 ? 'Thinking' : `Step ${progress.done} done, thinking`
}

/** The mark before a step: a tick when it is done, a sign when it failed, a ring while it runs. */
function StepMark({ state }: { state: 'done' | 'failed' | 'running' }) {
  return (
    <span aria-hidden="true" className="al-agent__mark" data-state={state}>
      {state === 'done' && (
        <svg viewBox="0 0 10 10" width="10" height="10" fill="none" stroke="currentColor" strokeWidth="1.3" strokeLinecap="round" strokeLinejoin="round">
          <path d="M1.8 5.4L4 7.6L8.2 2.6" />
        </svg>
      )}
    </span>
  )
}

/** Who asked for a step: an agent that came over the bridge and said who it is goes by its own name. Null for this window's own. */
const callerOf = (activity: ToolActivity): string | null => activity.agent ?? CALLER_LABELS[activity.caller]

/** Whose the steps under it are, once for all of them. */
function StepsBy({ activity }: { activity: ToolActivity }) {
  const caller = callerOf(activity)
  if (caller === null) {
    return (
      <p className="al-agent__by" {...infoProps('This agent', 'The steps under it are this window’s own again: the ones above were asked for from outside.')}>
        By the agent here
      </p>
    )
  }
  return (
    <p
      className="al-agent__by"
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
      By {caller}
    </p>
  )
}

interface ToolRowProps {
  activity: ToolActivity
  model: AgentWindowModel
}

function ToolRow({ activity, model }: ToolRowProps) {
  const [open, setOpen] = useState(false)
  const { outcome } = activity
  const summary = summarizeArguments(activity.arguments)
  const undo = model.undoFor(activity)
  return (
    <div
      className="al-agent__row"
      data-testid="agent-tool-row"
      data-tool={activity.tool}
      data-ok={outcome.ok}
    >
      <div className="al-agent__line">
        <button
          type="button"
          onClick={() => setOpen(!open)}
          aria-expanded={open}
          title="What was asked and what came back"
          className="al-agent__step"
          data-failed={outcome.ok ? undefined : ''}
          {...infoProps(
            'Step',
            outcome.ok
              ? `A step an agent carried out: the control it used and what it gave it. ${
                  open
                    ? 'Under it is exactly what was asked and what came back; a press shuts it again.'
                    : 'A press opens it onto exactly what was asked and what came back.'
                }`
              : `A step that failed: the control an agent tried, and why it could not. ${
                  open
                    ? 'Under it is why it failed and what was asked; a press shuts it again.'
                    : 'A press opens it onto why it failed and what was asked.'
                }`,
          )}
        >
          <StepMark state={outcome.ok ? 'done' : 'failed'} />
          <span className="al-agent__did">{stepName(activity.title)}</span>
          {/* Of one that failed the reason is what is asked first, and it is read whole, on lines of its own. */}
          <span className="al-agent__with">{outcome.ok ? summary : failedWords(outcome.error)}</span>
        </button>
        {undo === 'undone' && (
          <span
            className="al-agent__fate"
            data-testid="agent-undone"
            {...infoProps(
              'Undone',
              'Taken back, here or with Undo in the status bar: what the step changed is no longer in the arrangement.',
            )}
          >
            Undone
          </span>
        )}
        {undo === 'gone' && (
          <span
            className="al-agent__fate"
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
            className="al-agent__fate al-agent__undo"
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
              className="al-agent__why"
              {...infoProps('Why it failed', 'What the control reported when the step failed. The agent is given the same line.')}
            >
              {outcome.error}
            </p>
          )}
          <pre
            className="al-agent__detail"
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

/** What was said. Yours stands on a ground of its own at the right, the agent's is the page's own text: who said it is there for who hears it read. */
function Said({ who, text, testId }: { who: 'You' | 'Agent'; text: string; testId: string }) {
  return (
    <p
      className={who === 'You' ? 'al-agent__said al-agent__said--you' : 'al-agent__said'}
      data-testid={testId}
      {...(who === 'You'
        ? infoProps('Your message', 'Something you asked the agent for, as you wrote it.')
        : infoProps('Answer', 'What the agent said back. The steps it took are the rows above it.'))}
    >
      <span className="sr-only">{who}</span>
      <span>{text}</span>
    </p>
  )
}

type ToolEntry = Extract<TranscriptEntry, { kind: 'tool' }>

/** How many of the steps that follow one another are shown, and how many it takes before the ones above them are put behind a line. */
const STEPS_SHOWN = 4
const STEPS_FOLD = STEPS_SHOWN + 2

/** Steps that follow one another, with nothing said between. Of many the last few are shown, and the ones before them are behind one line. */
function Steps({ steps, model }: { steps: readonly ToolEntry[]; model: AgentWindowModel }) {
  const [open, setOpen] = useState(false)
  const folds = steps.length >= STEPS_FOLD
  const earlier = folds ? steps.slice(0, -STEPS_SHOWN) : []
  const failed = earlier.filter((step) => !step.activity.outcome.ok).length
  const shown = folds && !open ? steps.slice(-STEPS_SHOWN) : steps
  return (
    <>
      {folds && (
        <button
          type="button"
          onClick={() => setOpen(!open)}
          aria-expanded={open}
          className="al-agent__earlier"
          data-testid="agent-earlier"
          {...infoProps(
            'Earlier steps',
            open
              ? 'Every step of this stretch is shown. A press puts all but the last few away again.'
              : 'The steps before the ones shown here. A press shows them, each with what was asked, what came back and its Undo.',
          )}
        >
          <svg viewBox="0 0 8 8" width="9" height="9" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.1">
            <path d={open ? 'M1 2.5L4 5.5L7 2.5' : 'M2.5 1L5.5 4L2.5 7'} />
          </svg>
          {`${earlier.length} earlier steps${failed > 0 ? `, ${failed} failed` : ''}`}
        </button>
      )}
      {shown.map(({ id, activity }, index) => {
        const before = index > 0 ? callerOf(shown[index - 1].activity) : null
        return (
          <Fragment key={id}>
            {callerOf(activity) !== before && <StepsBy activity={activity} />}
            <ToolRow activity={activity} model={model} />
          </Fragment>
        )
      })}
    </>
  )
}

/** What was said and done, in order, with the steps that follow one another as one stretch. */
function Entries({ entries, model }: { entries: readonly TranscriptEntry[]; model: AgentWindowModel }) {
  const stretches: (Exclude<TranscriptEntry, ToolEntry> | ToolEntry[])[] = []
  for (const entry of entries) {
    const last = stretches[stretches.length - 1]
    if (entry.kind !== 'tool') stretches.push(entry)
    else if (Array.isArray(last)) last.push(entry)
    else stretches.push([entry])
  }
  return stretches.map((stretch) =>
    Array.isArray(stretch) ? (
      <Steps key={`steps-${stretch[0].id}`} steps={stretch} model={model} />
    ) : (
      <Entry key={stretch.id} entry={stretch} />
    ),
  )
}

function Entry({ entry }: { entry: Exclude<TranscriptEntry, ToolEntry> }) {
  switch (entry.kind) {
    case 'person':
      return <Said who="You" text={entry.text} testId="agent-said-person" />
    case 'agent':
      return <Said who="Agent" text={entry.text} testId="agent-said-agent" />
    case 'note':
      return (
        <p
          className={entry.tone === 'error' ? 'al-agent__note al-agent__note--alarm' : 'al-agent__note'}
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
function Group({
  title,
  count,
  info,
  folded = false,
  children,
}: {
  title: string
  count: number
  info: string
  /** It is shut until its head is pressed: a list to look something up in. */
  folded?: boolean
  children: ReactNode
}) {
  const [open, setOpen] = useState(!folded)
  return (
    <>
      <button
        type="button"
        onClick={() => setOpen(!open)}
        aria-expanded={open}
        className="al-agent__group"
        data-testid="agent-group"
        {...infoProps(
          title,
          `${info} The number is how many there are. ${
            open ? 'A press on this head folds the list away.' : 'The list is folded away: a press on this head shows it.'
          }`,
        )}
      >
        <svg viewBox="0 0 8 8" width="9" height="9" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.1">
          <path d={open ? 'M1 2.5L4 5.5L7 2.5' : 'M2.5 1L5.5 4L2.5 7'} />
        </svg>
        <span>{title}</span>
        <span className="al-agent__count">{count}</span>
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
  const outside = 'An agent outside this page can still work every control.'
  // Signed in to the Rails app with no key anywhere: the account can be given one of its own, here.
  const ownKey = model.server?.signedOut ? undefined : model.server?.ownKey
  const onTheServer = model.server && (
    <>
      Set <code>ANTHROPIC_API_KEY</code> in the server’s environment and restart it
      (the model is {model.server.model}).
    </>
  )
  return (
    <>
      <div
        className="al-agent__words"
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
          missingKeyWords(model.server.key).map((words) => (
            <p key={words} data-testid="agent-no-key">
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
        {!ownKey && <p>{outside}</p>}
      </div>
      {ownKey && (
        <>
          <div className="al-agent__key al-parts">
            <AccountKeyField accountKey={ownKey} testId="agent-own-key" />
          </div>
          {ownKey.note && (
            <p
              className="al-agent__note al-agent__note--alarm"
              role="alert"
              data-testid="agent-own-key-note"
              {...infoProps('Key not kept', 'Why the server did not keep what was pasted. Nothing was changed: paste an API key and press Keep again.')}
            >
              {ownKey.note}
            </p>
          )}
          <div
            className="al-agent__words"
            {...infoProps(
              'Other ways',
              'Whoever runs the server can give it a key of its own, which every account without one then uses. And an agent outside the page needs no key here at all.',
            )}
          >
            <p>
              Whoever runs the server can give it a key instead: <code>ANTHROPIC_API_KEY</code>{' '}
              in its environment, and a restart (the model is {model.server?.model}).
            </p>
            <p>{outside}</p>
          </div>
        </>
      )}
      <Group
        title="What it can do"
        count={AGENT_TOOLS.length}
        folded
        info="Every tool an agent outside the page can call, grouped by the part of the page it works."
      >
        {/* How it gets here is for whoever sets one up, who looks at what it can do. */}
        <p
          className="al-agent__words"
          data-testid="agent-outside-way"
          {...infoProps(
            'From outside',
            'An assistant built into the browser finds these tools by itself, through WebMCP. A script calls them through window.ambientLive on this page: window.ambientLive.call with the name of a tool and what it is given.',
          )}
        >
          A browser’s own assistant reaches them through WebMCP, and a script through <code>window.ambientLive</code>.
        </p>
        {TOOLS_BY_AREA.map((area) => (
          <p
            key={area.id}
            className="al-agent__area"
            title={area.tools.join(', ')}
            data-testid="agent-outside-area"
            {...infoProps(
              'Tool area',
              'The tools an agent outside the page can call for this part of the page: their names, and at the right how many. Rest the pointer on the row to read the names in full.',
            )}
          >
            <span className="al-agent__did">{area.label}</span>
            <span className="al-agent__with">{area.tools.join(' · ')}</span>
            <span className="al-agent__count">{area.tools.length}</span>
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
  // The newest row stays in view. With none there yet, what there is to say first is read from its top.
  useLayoutEffect(() => {
    const list = transcript.current
    const rows = model.entries.length > 0
    if (list) list.scrollTop = rows ? list.scrollHeight : 0
    // Also while it is away and has no height to scroll: the rows that came are what it comes back to.
    atEnd.current = rows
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
          ? `al-agent workstation-region lm-pane relative sg-col-1 sg-span-edge sg-row-1 sg-rows-1 flex-col ${away ? 'hidden' : 'flex'}`
          : 'al-agent al-agent--over fixed z-40 flex flex-col'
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
        className={`al-agent__head ${docked ? '' : 'cursor-move touch-none'}`}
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
        <h2 className="al-agent__name">
          <span aria-hidden="true" className="al-agent__lamp" data-state={status} {...statusInfo} />
          <span>Agent</span>
          <span
            className="al-agent__status"
            title={model.server?.model ? `The model is ${model.server.model}` : undefined}
            data-testid="agent-status"
            {...statusInfo}
          >
            {status}
          </span>
          {model.server && (
            <span className="al-agent__model" title={`The model is ${model.server.model}`} data-testid="agent-model">
              {model.server.model}
            </span>
          )}
        </h2>
        <button
          type="button"
          onClick={model.clear}
          disabled={!started}
          className="al-cell"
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
            className="al-cell"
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
            className="al-cell"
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
          className="al-cell al-agent__close"
          data-testid="agent-close"
          {...infoProps(
            'Close',
            'Hides the agent. The conversation is kept and work in hand carries on; Agent in the top bar shows it again.',
          )}
        >
          <svg viewBox="0 0 10 10" width="12" height="12" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.1" strokeLinecap="round">
            <path d="M2 2L8 8M8 2L2 8" />
          </svg>
        </button>
      </div>
      <div
        ref={transcript}
        onScroll={(event) => {
          const list = event.currentTarget
          // Put away it has no height, and says nothing of where it stood.
          if (list.clientHeight > 0) atEnd.current = list.scrollHeight - list.scrollTop - list.clientHeight < 2
        }}
        className="al-agent__talk"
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
            title="Done from outside"
            count={model.entries.length}
            info="The steps that agents outside the page have taken, in order."
          >
            <Entries entries={model.entries} model={model} />
          </Group>
        )}
        {canTalk && !started && (
          <div data-testid="agent-suggestions">
            <p className="al-agent__words">
              Ask for a sound, a layout or a change. It uses the same controls you do, and what it puts on
              the timeline can be undone step by step.
            </p>
            <Group title="Try" count={SUGGESTIONS.length} info="Things to ask for. A press on one sends it.">
              {SUGGESTIONS.map((suggestion) => (
                <button
                  key={suggestion}
                  type="button"
                  onClick={() => model.send(suggestion)}
                  className="al-agent__try"
                  data-testid="agent-suggestion"
                  {...infoProps('Suggestion', 'Sends this request to the agent as if you had typed it.')}
                >
                  <span>{suggestion}</span>
                  <svg viewBox="0 0 10 10" width="12" height="12" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.1" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M1.5 5H8M5.5 2.5L8 5L5.5 7.5" />
                  </svg>
                </button>
              ))}
            </Group>
          </div>
        )}
        {canTalk && <Entries entries={model.entries} model={model} />}
        {running && (
          <p
            className="al-agent__step al-agent__step--now"
            data-testid="agent-tool-running"
            data-tool={running.tool}
            {...infoProps(
              'Step in progress',
              'The step the agent is carrying out now: the control it is using and what it gave it. It joins the list when it is done.',
            )}
          >
            <StepMark state="running" />
            <span className="al-agent__did">{running.title}</span>
            <span className="al-agent__with">{summarizeArguments(running.arguments)}</span>
          </p>
        )}
        {model.busy && (
          <div className="al-agent__busy">
            <span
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
              className="al-agent__press"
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
            className="al-agent__press"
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
        className="al-agent__write"
        data-off={canTalk ? undefined : ''}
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
          rows={2}
          className="al-field"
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
          className={`al-agent__send ${canTalk && !model.busy && draft.trim() !== '' ? 'al-agent__send--ready' : ''}`}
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
          className="al-agent__usage"
          title="Tokens this conversation has used: sent to the model, and written by it"
          data-testid="agent-usage"
          {...infoProps(
            'Tokens used',
            'What this conversation has used so far, in tokens, which are pieces of words: the first figure is what the model was sent to read, the second what it wrote. New starts the count again.',
          )}
        >
          {model.usage.input.toLocaleString()} tokens read, {model.usage.output.toLocaleString()} written
        </p>
      )}
      {docked && children}
    </section>
  )
}
