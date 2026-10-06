// What is pressed on a remote and is no edit of the piece, done where the
// sound is: play and stop, a place for the playhead, a key held down, an
// audition, a perform move, undo.
//
// A remote sends the name of an agent tool and its arguments, and the main
// station runs that tool as it runs one for an agent (`agent/run.ts`), under
// the remote's name. It says `ack` as soon as it has taken a call and
// `answer` when the tool has ended, so a remote can tell a main station that
// is not there from a tool that takes its time.
//
// A press has a short life. It is not sent at all while the line is down, and
// the main station refuses one that took longer than a second and a half to
// arrive: Play pressed on a phone must not start the sound a while later.
// Letting go is the other way round, safe late and unsafe lost: a key
// released, an audition stopped, the tape let back to its own speed. That is
// kept while the line is down, sent when it is back, and never too late.
//
// The line keeps nothing, so a letting go can still be lost. The main station
// therefore notes what each remote holds on it, and a remote says what it
// still holds (`held`) when its line is back and whenever a letting go was
// not acknowledged, again and again until the main station has heard it. The
// main station lets go of the rest, and of everything when it loses the
// remote.
//
// A remote's numbered messages reach the main station in the order they were
// sent (`wire.ts`): two calls are begun in that order, and a `retract` is
// read after the edit it names. A call does not wait for the one before it to
// end: a tool that takes twelve seconds does not hold up the key pressed
// after it.

import type { AgentHost } from '@/agent/host'
import { runStationTool } from '@/agent/run'
import { field } from '@/agent/station-routes'
import type { ToolOutcome } from '@/agent/tool'
import type { Answer, Arrival, Call, Held, Retract, Wire } from './wire'

/** How old a press may be when it reaches the main station. Older, it does not happen. */
export const PRESS_LIFE_MS = 1500

/** How long a remote waits for the main station to say it has taken a call. */
export const ACK_WAIT_MS = 8000

/**
 * How long a letting go may stay unacknowledged before the remote says what
 * it still holds, and how long after saying so it says it again.
 */
export const HELD_AGAIN_MS = 2000

/**
 * What a call came to: what the tool answered on the main station, or a
 * sentence that says why it never ran there. `steps` are the undo steps it
 * left in the main station's history, by their numbers there.
 */
export type CallOutcome = ToolOutcome & { steps?: readonly number[] }

/** The ride a tape speed away from the tape's own is: held for as long as the hand stays on it. */
const TAPE_RIDE = 'tape'

// What a call holds ---------------------------------------------------------------

/** What one remote holds down on the main station. */
interface Holding {
  notes: Set<number>
  audition: boolean
  rides: Set<string>
}

function nothingHeld(): Holding {
  return { notes: new Set(), audition: false, rides: new Set() }
}

/** The notes a call names; null when it names none. */
function notesOf(args: unknown): number[] | null {
  const notes = field(args, 'notes')
  return Array.isArray(notes) ? notes.filter((note): note is number => typeof note === 'number') : null
}

/**
 * Whether a call only lets go of something held: a key released, an audition
 * stopped, the tape back at its own speed. Such a call waits for a line that
 * is down and is run however late it arrives.
 */
function letsGo(tool: string, args: unknown): boolean {
  return tool === 'note_off' || tool === 'stop_audition' || (tool === 'set_tape_speed' && field(args, 'speed') === 1)
}

/**
 * Whether a call carries part of a file (a catch a remote recorded, Walk):
 * it starts nothing sounding, so it is run however late it arrives, where a
 * press that old would be refused.
 */
function carries(tool: string): boolean {
  return tool === 'take_catch'
}

/** Notes what a call takes hold of on the main station, or lets go of there. Both sides keep the same account. */
function note(holding: Holding, tool: string, args: unknown): void {
  switch (tool) {
    case 'note_on':
      for (const each of notesOf(args) ?? []) holding.notes.add(each)
      return
    case 'note_off': {
      const notes = notesOf(args)
      // With no notes named it lets go of them all.
      if (notes) for (const each of notes) holding.notes.delete(each)
      else holding.notes.clear()
      return
    }
    case 'audition_sound':
    case 'audition_patch':
      holding.audition = true
      return
    case 'stop_audition':
      holding.audition = false
      return
    case 'set_tape_speed':
      if (field(args, 'speed') === 1) holding.rides.delete(TAPE_RIDE)
      else holding.rides.add(TAPE_RIDE)
      return
    default:
  }
}

/** The calls that let go of everything in `holding`. */
function releases(holding: Holding): { tool: string; args: unknown }[] {
  const calls: { tool: string; args: unknown }[] = []
  if (holding.notes.size > 0) calls.push({ tool: 'note_off', args: { notes: [...holding.notes] } })
  if (holding.audition) calls.push({ tool: 'stop_audition', args: {} })
  if (holding.rides.has(TAPE_RIDE)) calls.push({ tool: 'set_tape_speed', args: { speed: 1 } })
  return calls
}

function refused(error: string): CallOutcome {
  return { ok: false, error }
}

// The main station's side -----------------------------------------------------------

export interface MainCommandsOptions {
  wire: Wire
  /** This station's id. */
  station: string
  /** The page as the agent's tools have it; null while it is still opening. */
  host: () => AgentHost | null
  /**
   * A station's name while the stations list it as on the line; null for one
   * that has left, whose calls are neither run nor answered.
   */
  name: (station: string) => string | null
  /** Calls `listener` with a station that is this one's remote no longer: what it held here is let go of (the roster's `onRemoteLost`). */
  onRemoteLost: (listener: (station: string) => void) => () => void
  /**
   * Whether a tool may be run here for another station: null when it may, or
   * the sentence the call is refused with. Every tool may when left out.
   */
  check?: (tool: string) => string | null
  /**
   * Takes back the edit a remote sent under `n` in its `run`, when it is
   * still the last step of the history, and says whether it did (the
   * publisher's `retract`). Every `retract` is refused when left out.
   */
  retract?: (station: string, run: string, n: number) => boolean
  /** This station's clock, in milliseconds. */
  now?: () => number
}

/** The main station's side: runs what its remotes send, and keeps what each holds here. */
export class MainCommands {
  private readonly options: MainCommandsOptions
  private readonly now: () => number
  private readonly holding = new Map<string, Holding>()
  /** The ids of the calls each remote has sent, under the run it sent them in. */
  private readonly seen = new Map<string, { run: string; ids: Set<string> }>()
  private closed = false
  private readonly stops: (() => void)[]

  constructor(options: MainCommandsOptions) {
    this.options = options
    this.now = options.now ?? (() => Date.now())
    this.stops = [
      options.wire.onMessage((arrival) => this.read(arrival)),
      options.onRemoteLost((station) => this.lost(station)),
    ]
  }

  /** Lets go of the wire. Calls still running end unanswered; what the remotes hold stays as it is. */
  close(): void {
    this.closed = true
    for (const stop of this.stops) stop()
  }

  private read({ from, body }: Arrival): void {
    if (this.closed || from === this.options.station) return
    if (body.kind !== 'call' && body.kind !== 'held' && body.kind !== 'retract') return
    if (body.to !== this.options.station || typeof body.id !== 'string') return
    // A station that has left is not there to hear an answer, and what it pressed does not happen after it.
    const name = this.options.name(from)
    if (name === null) return
    if (body.kind === 'call') this.take(from, name, body)
    else if (body.kind === 'held') this.heard(from, name, body)
    else this.takeBack(from, body)
  }

  /** A call: refused, or acknowledged and run. */
  private take(from: string, name: string, call: Call): void {
    const { id, tool, args } = call
    if (typeof tool !== 'string' || this.before(from, call.run, id)) return
    // A press that old is not what the person at the remote is waiting for any more. A letting go is, and
    // so is what an agent called: it waits for its answer and has pressed nothing else since.
    const late = typeof call.pressedAt === 'number' && this.now() - call.pressedAt > PRESS_LIFE_MS
    if (late && call.by !== 'agent' && !letsGo(tool, args) && !carries(tool)) {
      this.answer(from, id, refused(`${tool} reached the main station more than ${PRESS_LIFE_MS / 1000} seconds after it was pressed, too late for a press: it was not run. Press again.`))
      return
    }
    const no = this.options.check?.(tool) ?? null
    if (no !== null) {
      this.answer(from, id, refused(no))
      return
    }
    this.options.wire.send({ kind: 'ack', id }, from)
    note(this.heldBy(from), tool, args)
    const by = call.by === 'agent' ? 'agent' : 'person'
    void runStationTool(this.options.host(), tool, args, { name, by }).then(({ outcome, steps }) => {
      // Its station has left meanwhile.
      if (this.closed || this.options.name(from) === null) return
      this.answer(from, id, outcome, steps)
    })
  }

  /** Whether a call with this id came from this remote before. */
  private before(station: string, run: string, id: string): boolean {
    let seen = this.seen.get(station)
    if (!seen || seen.run !== run) this.seen.set(station, (seen = { run, ids: new Set() }))
    if (seen.ids.has(id)) return true
    seen.ids.add(id)
    return false
  }

  private answer(to: string, id: string, outcome: ToolOutcome, steps: readonly number[] = []): void {
    this.options.wire.send({ kind: 'answer', id, outcome, ...(steps.length > 0 ? { steps: [...steps] } : {}) }, to)
  }

  private heldBy(station: string): Holding {
    let holding = this.holding.get(station)
    if (!holding) this.holding.set(station, (holding = nothingHeld()))
    return holding
  }

  /** A remote says what it still holds: the rest of what is held here for it is let go of. */
  private heard(from: string, name: string, held: Held): void {
    const mine = this.holding.get(from)
    if (mine) {
      const notes = new Set(Array.isArray(held.notes) ? held.notes : [])
      const rides = new Set(Array.isArray(held.rides) ? held.rides : [])
      const beyond: Holding = {
        notes: new Set([...mine.notes].filter((each) => !notes.has(each))),
        audition: mine.audition && held.audition !== true,
        rides: new Set([...mine.rides].filter((each) => !rides.has(each))),
      }
      for (const each of beyond.notes) mine.notes.delete(each)
      for (const each of beyond.rides) mine.rides.delete(each)
      if (beyond.audition) mine.audition = false
      this.letGo(name, beyond)
    }
    this.options.wire.send({ kind: 'ack', id: held.id }, from)
  }

  /** A remote is gone, or plays again: everything held here for it is let go of. */
  private lost(station: string): void {
    const holding = this.holding.get(station)
    this.holding.delete(station)
    this.seen.delete(station)
    if (holding && !this.closed) this.letGo(this.options.name(station) ?? station, holding)
  }

  /** Runs the calls that let go of what a remote held, as that remote's own would have. */
  private letGo(name: string, holding: Holding): void {
    for (const { tool, args } of releases(holding)) {
      void runStationTool(this.options.host(), tool, args, { name, by: 'person' })
    }
  }

  private takeBack(from: string, retract: Retract): void {
    const taken = Number.isInteger(retract.op) && this.options.retract?.(from, retract.run, retract.op) === true
    this.answer(
      from,
      retract.id,
      taken
        ? { ok: true, result: null }
        : refused('That edit is no longer the last thing done on the main station, so it was not taken back.'),
    )
  }
}

// A remote's side -------------------------------------------------------------------

/** The main station as a remote knows it: where its calls go, and what the sentences call it. */
export interface MainStationName {
  id: string
  name: string
}

export interface RemoteCommandsOptions {
  wire: Wire
  /** This page load's id: what its calls' ids begin with. */
  run: string
  /** The main station this remote is with; null while there is none, or it is gone. */
  main: () => MainStationName | null
  /** Calls `listener` when what `main` answers may have changed (the roster's `onChange`). */
  watch: (listener: () => void) => () => void
  /**
   * How far the main station's clock is ahead of this station's, in
   * milliseconds; null while it is not known (the roster's `clockOffset`).
   * The last one known is held meanwhile.
   */
  clockOffset: () => number | null
  /** This station's clock, in milliseconds. */
  now?: () => number
}

/** A call or a `retract` that has been sent and not answered. */
interface Waiting {
  /** What the sentences call it. */
  what: string
  main: MainStationName
  settle: (outcome: CallOutcome) => void
  /** Runs until the main station has acknowledged it. */
  ack: ReturnType<typeof setTimeout> | null
  /** On a letting go: runs until it is acknowledged, and then has what is still held said. */
  doubt: ReturnType<typeof setTimeout> | null
}

/** A letting go pressed while the line was down. */
interface Kept {
  tool: string
  args: unknown
  by: Call['by']
  main: MainStationName
  /** When it was pressed, by this station's clock. */
  at: number
  settle: (outcome: CallOutcome) => void
}

const TAKE_BACK = 'the taking back of that edit'

/** How a call came out, read off the line: nothing that is not of that shape. */
function outcomeOf(what: string, answer: Answer): CallOutcome {
  const { outcome, steps } = answer
  if (typeof outcome !== 'object' || outcome === null) return refused(`The main station's answer to ${what} could not be read.`)
  const { ok, result, error } = outcome as { ok?: unknown; result?: unknown; error?: unknown }
  if (ok !== true) return refused(typeof error === 'string' ? error : `The main station refused ${what} and gave no reason.`)
  const left = Array.isArray(steps) ? steps.filter((step): step is number => typeof step === 'number') : []
  return { ok: true, result, ...(left.length > 0 ? { steps: left } : {}) }
}

/** A remote's side: sends what is pressed here to the main station, and keeps what this station holds there. */
export class RemoteCommands {
  private readonly options: RemoteCommandsOptions
  private readonly now: () => number
  private count = 0
  private readonly waiting = new Map<string, Waiting>()
  private kept: Kept[] = []
  /** What this station holds down, and the main station it holds it on. */
  private holding = nothingHeld()
  private heldOn: string | null = null
  /** The main station has not acknowledged a `held` since a letting go may have been lost. */
  private owed = false
  private heldId: string | null = null
  private heldTimer: ReturnType<typeof setTimeout> | null = null
  /** The last offset of the main station's clock that was known, and whose it is. */
  private offset: { main: string; ms: number } | null = null
  private wasDown: boolean
  private closed = false
  private readonly stops: (() => void)[]

  constructor(options: RemoteCommandsOptions) {
    this.options = options
    this.now = options.now ?? (() => Date.now())
    this.wasDown = options.wire.line.status !== 'on'
    this.stops = [
      options.wire.onMessage((arrival) => this.read(arrival)),
      options.wire.line.onChange(() => this.lineChanged()),
      options.watch(() => this.mainChanged()),
    ]
  }

  /**
   * Has the main station run a tool, and answers with what the tool answered
   * there. Where it could not be run there the answer is a refusal whose
   * sentence says what happened: there is no main station, the line is down
   * (a press is not kept for later), the main station did not take the call
   * up in eight seconds, or it went, or the line dropped, before the answer.
   * A call that only lets go is kept while the line is down and sent when it
   * is back. Never rejects.
   */
  call(tool: string, args: unknown, by: Call['by'] = 'person'): Promise<CallOutcome> {
    if (this.closed) return Promise.resolve(refused(`This station has left control mode, so ${tool} was not sent.`))
    const main = this.options.main()
    const release = letsGo(tool, args)
    // What is let go of is let go of here, whatever becomes of the call.
    if (release) note(this.heldOnMain(main), tool, args)
    if (!main) return Promise.resolve(refused(this.noMain(tool)))
    return new Promise((settle) => {
      if (this.options.wire.line.status === 'on') {
        if (!release) note(this.heldOnMain(main), tool, args)
        this.send(main, { kind: 'call', tool, args, pressedAt: this.mainClock(main, this.now()), by }, tool, settle, release)
      } else if (release) {
        this.kept.push({ tool, args, by, main, at: this.now(), settle })
      } else {
        settle(refused(this.lineDown(tool, main)))
      }
    })
  }

  /**
   * Asks the main station to take back the edit this station sent under `n`
   * (the follower's `lastStep`), as if it had not been made: it does while
   * that edit is still the last step of its history, and refuses in a
   * sentence when something else was done there since. Not kept for later
   * when the line is down. Never rejects.
   */
  retract(n: number): Promise<CallOutcome> {
    if (this.closed) return Promise.resolve(refused(`This station has left control mode, so ${TAKE_BACK} was not sent.`))
    const main = this.options.main()
    if (!main) return Promise.resolve(refused(this.noMain(TAKE_BACK)))
    if (this.options.wire.line.status !== 'on') return Promise.resolve(refused(this.lineDown(TAKE_BACK, main)))
    return new Promise((settle) => this.send(main, { kind: 'retract', op: n }, TAKE_BACK, settle, false))
  }

  /** Lets go of the wire. What is still unanswered ends in a sentence that says so. */
  close(): void {
    if (this.closed) return
    this.closed = true
    for (const stop of this.stops) stop()
    if (this.heldTimer !== null) clearTimeout(this.heldTimer)
    this.heldTimer = null
    for (const [id, { what }] of [...this.waiting]) {
      this.end(id, refused(`This station left control mode before ${what} was answered. It may have run on the main station.`))
    }
    for (const { tool, settle } of this.kept.splice(0)) {
      settle(refused(`This station left control mode before its line was back, so ${tool} was not sent.`))
    }
  }

  // Sentences ---------------------------------------------------------------------

  private noMain(what: string): string {
    return `The main station is not there, so ${what} was not sent. This station is in control mode and makes no sound of its own: wait for the main station to come back, or switch this station to Play here.`
  }

  private lineDown(what: string, main: MainStationName): string {
    return `This station's line to ${main.name}, the main station, is down, so ${what} was not sent. It is not kept for later: try again when the line is back.`
  }

  // Sending -----------------------------------------------------------------------

  private newId(): string {
    return `${this.options.run}:${(this.count += 1)}`
  }

  /** The main station's clock at a moment of this station's; null while its offset has never been known. */
  private mainClock(main: MainStationName, at: number): number | null {
    const ms = this.options.clockOffset()
    if (ms !== null) this.offset = { main: main.id, ms }
    return this.offset?.main === main.id ? at + this.offset.ms : null
  }

  /** What this station holds on `main`. On another main station than the last it holds nothing yet. */
  private heldOnMain(main: MainStationName | null): Holding {
    if (main && main.id !== this.heldOn) {
      this.holding = nothingHeld()
      this.heldOn = main.id
      this.owed = false
    }
    return this.holding
  }

  private send(
    main: MainStationName,
    message: Pick<Call, 'kind' | 'tool' | 'args' | 'pressedAt' | 'by'> | Pick<Retract, 'kind' | 'op'>,
    what: string,
    settle: Waiting['settle'],
    release: boolean,
  ): void {
    const id = this.newId()
    this.options.wire.send({ ...message, id }, main.id)
    this.waiting.set(id, {
      what,
      main,
      settle,
      ack: setTimeout(() => {
        this.end(
          id,
          refused(`${main.name}, the main station, did not take ${what} up within ${ACK_WAIT_MS / 1000} seconds. It may not have run there: read the state before trying again.`),
        )
      }, ACK_WAIT_MS),
      // A letting go that did not arrive leaves the main station holding on: it is told what is still held.
      doubt: release ? setTimeout(() => this.owe(), HELD_AGAIN_MS) : null,
    })
  }

  private end(id: string, outcome: CallOutcome): void {
    const waiting = this.waiting.get(id)
    if (!waiting) return
    this.waiting.delete(id)
    this.taken(waiting)
    waiting.settle(outcome)
  }

  /** The main station has it: nothing more is waited for but the answer, however long the tool takes. */
  private taken(waiting: Waiting): void {
    if (waiting.ack !== null) clearTimeout(waiting.ack)
    if (waiting.doubt !== null) clearTimeout(waiting.doubt)
    waiting.ack = waiting.doubt = null
  }

  private read({ from, body }: Arrival): void {
    if (this.closed || (body.kind !== 'ack' && body.kind !== 'answer')) return
    const waiting = this.waiting.get(body.id)
    if (waiting) {
      if (from !== waiting.main.id) return
      if (body.kind === 'ack') this.taken(waiting)
      else this.end(body.id, outcomeOf(waiting.what, body))
    } else if (body.kind === 'ack' && body.id === this.heldId && from === this.heldOn) {
      this.owed = false
      this.sayHeld()
    }
  }

  // What is still held --------------------------------------------------------------

  /** A letting go may not have arrived: the main station is told what is still held, until it has heard. */
  private owe(): void {
    // Nothing was ever sent to a main station: nothing is held on one.
    if (this.heldOn === null) return
    this.owed = true
    this.sayHeld()
  }

  private sayHeld(): void {
    if (this.heldTimer !== null) clearTimeout(this.heldTimer)
    this.heldTimer = null
    if (this.closed || !this.owed) return
    const main = this.options.main()
    // With no main station, or no line, it is said when that is back.
    if (!main || this.options.wire.line.status !== 'on') return
    if (main.id !== this.heldOn) {
      // Another main station: nothing of this station's is held there.
      this.owed = false
      return
    }
    this.heldId = this.newId()
    const { notes, audition, rides } = this.holding
    this.options.wire.send(
      { kind: 'held', id: this.heldId, notes: [...notes].sort((a, b) => a - b), audition, rides: [...rides].sort() },
      main.id,
    )
    this.heldTimer = setTimeout(() => {
      this.heldTimer = null
      this.sayHeld()
    }, HELD_AGAIN_MS)
  }

  // The line and the main station ---------------------------------------------------

  private lineChanged(): void {
    if (this.closed) return
    if (this.options.wire.line.status !== 'on') {
      this.wasDown = true
      // What the main station says while this line is down is never said again: what is in flight ends here.
      for (const [id, { what, main }] of [...this.waiting]) {
        this.end(
          id,
          refused(`The line dropped before ${main.name}, the main station, answered ${what}. It may have run there: read the state before trying again.`),
        )
      }
      return
    }
    if (!this.wasDown) return
    this.wasDown = false
    // First what is still held, then the letting go that waited, in the order it was pressed.
    this.owe()
    const main = this.options.main()
    for (const { tool, args, by, main: pressedOn, at, settle } of this.kept.splice(0)) {
      if (main?.id === pressedOn.id) {
        this.send(main, { kind: 'call', tool, args, pressedAt: this.mainClock(main, at), by }, tool, settle, true)
      } else {
        settle(refused(`${pressedOn.name}, the main station, went before this station's line was back, so ${tool} was not sent.`))
      }
    }
  }

  private went(what: string, main: MainStationName): string {
    return `${main.name}, the main station, went before it answered ${what}. It may have run there: read the state once it is back.`
  }

  private mainChanged(): void {
    if (this.closed) return
    const main = this.options.main()
    for (const [id, waiting] of [...this.waiting]) {
      if (waiting.main.id !== main?.id) this.end(id, refused(this.went(waiting.what, waiting.main)))
    }
    // It is back: what could not be said while it was gone is said now.
    if (main && this.owed && this.heldTimer === null) this.sayHeld()
  }
}
