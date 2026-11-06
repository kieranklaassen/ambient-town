// Running a tool, whoever asked: the agent window's model, an outside agent
// through WebMCP or the local bridge, a script through
// `window.ambientLive`, or another station of the account that is in control
// mode. One path checks
// the arguments, runs the tool against the page, and tells the listeners, so
// nothing an agent does is silent: every call shows in the agent window.
// What a person pressed on a remote takes the same path and is not listed:
// it is no agent's doing.
//
// On a station in control mode, a remote, a call does not all run here. The
// routes table (`station-routes.ts`) is asked first, before anything is asked
// of an audio engine the remote does not have: the call is refused in a
// sentence that names the main station, sent there and answered with what the
// main station answered, or run here against the piece this station follows.
//
// Two things follow from the stations for an agent that works over many
// calls. One that comes from outside the window is told, once, when another
// piece has taken the field since its last call (`fieldSurprise`), unless it
// has read where the station stands since. And what
// any agent changed counts as something done on this station, as a press of
// the person's does.

import { validateSchema } from '@kieranklaassen/live-mix'

import { loadPackChains, loadPacks, packChainsArrived } from '@/audio/factory-packs'
import { loadSoundPacks, soundPacksArrived } from '@/audio/factory-sounds'
import type { PressedBy } from '@/station/wire'

import type { AgentHost } from './host'
import { mainStationNamed, refusalSentence, toolRoute } from './station-routes'
import { ToolError, withoutAudioBytes, type AgentTool, type ToolCaller, type ToolContext, type ToolOutcome } from './tool'
import { AGENT_TOOLS, agentTool } from './tools'
import { searchTools } from './tools/finding'
import { AUDIO_OFF, FOR_ANOTHER_STATION, remoteOf, type Remote } from './tools/shared'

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
   * (reading, the instrument, a made sound). On a remote they are the main
   * station's numbers, for a call it ran, and none for a call run here.
   */
  steps?: readonly number[]
  /**
   * Set where the steps are the main station's: it counted them in its own
   * history, and they are never looked for in this station's, whose numbers
   * are its own.
   */
  stepsOf?: 'main'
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

/** What a call came to, and the undo steps it left where they are not the ones this station's own history counts. */
interface Attempt {
  outcome: ToolOutcome
  /** The main station's steps, for a call it ran; none for one a remote ran itself, whose history is not its own. */
  steps?: readonly number[]
}

function refused(error: string): Attempt {
  return { outcome: { ok: false, error } }
}

/** How long a remote's call that lets go of something waits for a line that is down before it answers that it is kept. */
const KEPT_WAIT_MS = 3000

/**
 * Has the main station run a call, and answers with what it answered. The
 * commands answer by themselves when there is no main station, when a press
 * finds the line down and when the main station does not take the call up
 * (`station/commands.ts`). A letting go is kept while the line is down and
 * sent when it is back, which may be long after: that one is answered here,
 * and still sent.
 */
async function sendToMain(host: AgentHost, remote: Remote, name: string, input: unknown): Promise<Attempt> {
  const sent = remote.commands.call(name, input, 'agent')
  if (host.station?.snapshot().line === 'on') {
    const { steps, ...outcome } = await sent
    return { outcome, steps: steps ?? [] }
  }
  let waited: ReturnType<typeof setTimeout> | undefined
  const kept = new Promise<null>((resolve) => {
    waited = setTimeout(() => resolve(null), KEPT_WAIT_MS)
  })
  const answered = await Promise.race([sent, kept])
  clearTimeout(waited)
  if (answered === null) {
    return refused(
      `This station's line to ${mainStationNamed(remote.main)} is down. ${name} lets go of something held there, so it is kept and sent when the line is back: it has not run yet. get_stations says when the line is on.`,
    )
  }
  const { steps, ...outcome } = answered
  return { outcome, steps: steps ?? [] }
}

/** Every text in `value` with the sentences of `table` said the other way. */
function reworded(value: unknown, table: readonly (readonly [string, string])[]): unknown {
  if (typeof value === 'string') return table.reduce((text, [from, to]) => text.split(from).join(to), value)
  if (Array.isArray(value)) return value.map((entry) => reworded(entry, table))
  if (typeof value === 'object' && value !== null) {
    return Object.fromEntries(Object.entries(value).map(([key, entry]) => [key, reworded(entry, table)]))
  }
  return value
}

/** An answer as the station that asked is to read it: the audio it speaks of is the main station's, and not the asker's to start. */
function forAnotherStation(outcome: ToolOutcome): ToolOutcome {
  return outcome.ok
    ? { ok: true, result: reworded(outcome.result, FOR_ANOTHER_STATION) }
    : { ok: false, error: reworded(outcome.error, FOR_ANOTHER_STATION) as string }
}

/** A key pressed or let go on another station: it sounds now, with the presets and sounds there are. */
function isKey(name: string, context: ToolContext): boolean {
  return context.caller === 'station' && (name === 'note_on' || name === 'note_off')
}

async function attempt(
  host: AgentHost | null,
  tool: AgentTool | undefined,
  name: string,
  args: unknown,
  context: ToolContext,
): Promise<Attempt> {
  if (!tool) return refused(noSuchTool(name))
  if (!host) return refused('Ambient Town is still opening. Try again in a moment.')
  const input = args ?? {}
  // Asked before the arguments are: a tool that is the main station's alone says so whatever it was handed.
  const remote = remoteOf(host)
  const routed = remote ? toolRoute(name, input) : null
  if (remote && !routed) {
    return refused(`${name} has no place on a station in control mode yet, so it was not run. set_station with mode "alone" plays here again, where every tool runs.`)
  }
  if (routed?.route === 'refuse') return refused(refusalSentence(routed.reason, remote?.main ?? null))
  const issues = validateSchema(tool.input, input)
  if (issues.length > 0) {
    const detail = issues
      .slice(0, 6)
      .map((issue) => `${issue.path || 'arguments'} ${issue.message}`)
      .join('; ')
    return refused(`Those arguments do not fit ${name}: ${detail}.`)
  }
  if (remote && routed?.route === 'main') return sendToMain(host, remote, name, input)
  // No tool that needs audio runs on a remote: the table sends each one to the main station.
  if (tool.needsAudio && !host.engine()) return refused(AUDIO_OFF)
  // A call may name a preset, a chain or a sound of a pack, and those are fetched after the page is up: they are here before a tool runs. Offline they are not, and the tools go by the factory presets, the factory chains and the factory bank alone.
  // Once the sounds and the chains are here only the presets are asked after, as before there were sounds or chains in packs: nothing more is waited for.
  if (!isKey(name, context)) {
    if (!soundPacksArrived()) {
      await loadSoundPacks().catch(() => undefined)
      // The presets are read from their own script, but the sounds reach the tools through the page's lists: it has to render them first.
      if (soundPacksArrived()) await host.settle()
    }
    // The chains are read from their own script, as the presets are: nothing of the page has to be drawn for them.
    if (!packChainsArrived()) await loadPackChains().catch(() => undefined)
    await loadPacks().catch(() => undefined)
  }
  if (remote) return runOnRemote(host, remote, tool, input, context)
  try {
    return { outcome: { ok: true, result: plain(await tool.run(input, host, context)) } }
  } catch (error) {
    return { outcome: failed(name, error) }
  }
}

function failed(name: string, error: unknown): ToolOutcome {
  if (error instanceof ToolError) return { ok: false, error: error.message }
  // Not a refusal but a fault: say what broke, and keep it in the console for whoever debugs it.
  console.error(`Ambient Town: tool ${name} failed`, error)
  return { ok: false, error: `${name} failed: ${error instanceof Error ? error.message : String(error)}` }
}

/**
 * Runs a tool on a remote, against the piece it follows. An edit made here is
 * the main station's to take: the answer waits until it has (`host.settle`),
 * and says so when it did not, or when there is no main station to take it.
 * The steps of this station's own history are not reported: the history is
 * the main station's.
 */
async function runOnRemote(
  host: AgentHost,
  remote: Remote,
  tool: AgentTool,
  input: unknown,
  context: ToolContext,
): Promise<Attempt> {
  const { follower } = remote
  const refusedBefore = follower.status.refused
  // The piece changed while the tool ran. A tool that only reads did not change it: the person did, or the main station.
  let changed = false
  const stop = host.arrangement.onChange(() => {
    changed = true
  })
  let outcome: ToolOutcome
  try {
    outcome = { ok: true, result: plain(await tool.run(input, host, context)) }
    if (changed) await host.settle()
  } catch (error) {
    outcome = failed(tool.name, error)
  } finally {
    stop()
  }
  if (!changed || tool.readOnly) return { outcome, steps: [] }
  if (remoteOf(host)?.waiting) {
    return {
      outcome: {
        ok: false,
        error: `The main station is not there, so what ${tool.name} changed in the piece was not kept: a station in control mode takes no edits while its main station is away. Wait for it to come back, which get_stations says, or call set_station with mode "alone" to work on this station's own piece.`,
      },
      steps: [],
    }
  }
  if (follower.status.refused > refusedBefore) {
    return {
      outcome: {
        ok: false,
        error: `The main station${remote.main === null ? '' : `, ${remote.main},`} did not take an edit made here while ${tool.name} ran, so what it changed may not be in the piece: something else was done there at the same moment, or another piece took the field. Read the state before trying again.`,
      },
      steps: [],
    }
  }
  return { outcome, steps: [] }
}

// The piece on the field -------------------------------------------------------------

/**
 * Whose piece is on the field, as far as the stations go: this station's own
 * (`main` null), or that of the main station it follows in control mode, by
 * that station's id, with its name for a sentence. `main` is empty while a
 * remote has no main station to name: the one it followed is gone for good,
 * and its piece is still what the field holds.
 */
export interface FieldPiece {
  main: string | null
  name: string | null
}

/** The piece on the field of a page now; this station's own where the page has no station, or is still opening. */
export function fieldOf(host: AgentHost | null): FieldPiece {
  const snapshot = host?.station?.snapshot()
  return snapshot?.follows ? { main: snapshot.main?.id ?? '', name: snapshot.main?.name ?? null } : { main: null, name: null }
}

/** Whether another piece has taken the field since `was` was read. A remote left with no main station still has the piece it had. */
export function fieldReplaced(was: FieldPiece, now: FieldPiece): boolean {
  return now.main !== '' && now.main !== was.main
}

/**
 * Why a call is not run once another piece has taken the field under whoever
 * made it: this station entered or left control mode, or follows another main
 * station. Said once: to the agent window's model for each call of its
 * message that was still to run (`chat.ts`), and to an agent outside the
 * window for its next call that changes something.
 */
export function fieldMoved(was: FieldPiece, now: FieldPiece): string {
  const named = now.name === null ? '' : `, ${now.name}`
  const how =
    now.main === null
      ? 'this station left control mode, and its own piece is back on the field'
      : was.main === null
        ? `this station entered control mode, and the field now shows the piece of the main station${named}`
        : `this station follows another main station now${named}, and the field shows the piece of that one`
  return `Not run: the piece on the field was replaced before this call ran: ${how}. The call was meant for the piece before. Read the state again (get_state), then go on from what is there now.`
}

/**
 * An agent that reaches the tools from outside the agent window: over WebMCP,
 * by script or over the bridge. It plans over many calls and is told nothing
 * between them. Not the window's model, which its conversation tells
 * (`chat.ts`); and not a station, whose calls are what was pressed or asked
 * for on a remote, run here because this station plays.
 */
function fromOutside(caller: ToolCaller): boolean {
  return caller !== 'window' && caller !== 'station'
}

/**
 * The field each agent from outside last saw, page by page. A page is known
 * by its arrangement, which is there through every station the page opens
 * and closes; an agent by how it came in and, over the bridge, the name it
 * gave.
 */
const fieldsSeen = new WeakMap<AgentHost['arrangement'], Map<string, FieldPiece>>()

function seenBy(host: AgentHost, context: ToolContext): { was: FieldPiece | undefined; see: (field: FieldPiece) => void } {
  let seen = fieldsSeen.get(host.arrangement)
  if (!seen) fieldsSeen.set(host.arrangement, (seen = new Map()))
  const callers = seen
  const key = `${context.caller}\n${context.agent ?? ''}`
  return { was: callers.get(key), see: (field) => void callers.set(key, field) }
}

/**
 * What an agent from outside is refused with, once, when another piece has
 * taken the field since its last call; null for a call that runs. Without
 * it, a switch the person makes in the middle of the agent's work has its
 * next edit land in a piece it never read.
 */
function fieldSurprise(host: AgentHost, tool: AgentTool, context: ToolContext): string | null {
  if (!fromOutside(context.caller)) return null
  const { was, see } = seenBy(host, context)
  const now = fieldOf(host)
  // Its very first call: it has seen no field, and starts from the one there is.
  if (!was) {
    see(now)
    return null
  }
  // A call that only reads is safe on any piece. It does not count as having been told, but for the ones that say where the station stands (`sawField`).
  if (tool.readOnly || !fieldReplaced(was, now)) return null
  see(now)
  return fieldMoved(was, now)
}

/**
 * The calls whose answer says where this station stands, so that whoever
 * made one knows whose piece is on the field: a switch of its own, and the
 * two that read the stations.
 */
const TELLS_THE_FIELD: ReadonlySet<string> = new Set(['set_station', 'get_state', 'get_stations'])

/** An agent from outside has been answered by one of those calls: the field as it is now is no surprise to it. */
function sawField(host: AgentHost, context: ToolContext): void {
  if (!fromOutside(context.caller)) return
  const { was, see } = seenBy(host, context)
  const now = fieldOf(host)
  if (was && fieldReplaced(was, now)) see(now)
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
  const surprise = host && tool ? fieldSurprise(host, tool, context) : null
  const tried = await (surprise !== null ? refused(surprise) : attempt(host, tool, name, args, context))
  if (host && surprise === null && TELLS_THE_FIELD.has(name) && tried.outcome.ok) sawField(host, context)
  // What an agent changed counts as something done on this station, as a press of the person's does: a browser remembered as a remote then asks before it puts the piece aside. What a station asked for was pressed there, not here.
  if (tried.outcome.ok && tool && !tool.readOnly && context.caller !== 'station') host?.station?.pressed()
  const outcome = context.caller === 'station' ? forAnotherStation(tried.outcome) : tried.outcome
  // On a remote the steps are the ones the main station counted; elsewhere the ones this call left in the history here.
  const steps = tried.steps ?? (host?.arrangement.undoSteps ?? []).filter((step) => !before.has(step))
  if (listed) {
    const { caller, agent } = context
    const activity: ToolActivity = {
      id: nextActivity++,
      caller,
      ...(agent ? { agent } : {}),
      tool: name,
      title: tool?.title ?? name,
      arguments: args ?? {},
      // The pane shows what came back as text: a preview's sound is its byte count there, and goes to the caller whole.
      outcome: withoutAudioBytes(outcome),
      at: Date.now(),
      ...(steps.length > 0 ? { steps, ...(tried.steps ? { stepsOf: 'main' as const } : {}) } : {}),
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
  by: PressedBy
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
