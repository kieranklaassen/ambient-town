// What is pressed on a remote and is no edit of the piece.
//
// A station in control mode makes no sound. Play, a place for the playhead,
// a key held down, an audition, a move of the performance are done where the
// sound is, on the main station, and so each of the page's handlers asks
// here first. `send` answers true when the press was the main station's: it
// went there as the call of an agent tool (`station/commands.ts`), or it
// could not, and a line said so in passing. It answers false where this
// station plays, and the handler does what it always did.
//
// What a press came to is shown from what the main station then says of
// itself (`station/status.ts`), never from the press: a remote whose press
// was lost shows nothing that did not happen.
//
// The page's station is made late in the page, after most of what presses
// (`useStation` needs the recorder and the agent's host). So this is made
// early and shown the station after every render (`seen`), and whether the
// station is a remote right now is read off the switch the station turns
// (`follows`), which is there from the start.

import { useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react'

import type { FingerAxis } from '@kieranklaassen/live-mix'

import type { SoundEntry } from '@/agent/host'
import type { RoutedTool } from '@/agent/station-routes'
import { LOOP_LENGTH_SEC } from '@/audio/live-engine'
import type { SoundLook } from '@/audio/sound-look'
import { PRESS_LIFE_MS, type CallOutcome } from '@/station/commands'
import { otherMain, type RosterStation } from '@/station/roster'
import type { Station, StationRemote, StationSnapshot } from '@/station/station'

import type { Arrangement } from './arrangement'
import { HAND_STORAGE_KEY, Hand, type HandSound } from './focus-hand'
import type { RigMain } from './perform'
import {
  dealtAgain,
  remoteHandSounds,
  remoteLists,
  remoteMayPaint,
  remoteOffer,
  remoteSoundEntries,
  slotsToDealAgain,
  type RemoteLists,
  type RemoteOffer,
} from './remote-sounds'
import type { FactorySampleItem } from './sample-browser'
import type { SampleItem } from './sample-library'
import {
  keyRefusedLine,
  lineDownPressLine,
  mainAudioNote,
  mainGoneNote,
  pressRefusedLine,
  soundRefusedLine,
  takeBackRefusedLine,
} from './station-words'
import type { TransportState } from './transport'
import type { ChordsMain } from './use-chords'
import { createValueStore, useValue, type ReadableValue } from './value-store'

// Presses -----------------------------------------------------------------------------

export interface RemotePressesOptions {
  /** True while the field holds a main station's piece: the switch the page's station turns (`stationSwitches.arrangement.follows`). */
  follows: ReadableValue<boolean>
  /** Shows a line that passes (`usePassingLine`). */
  say: (line: string) => void
  arrangement: Arrangement
}

/** How one press is sent. */
export interface PressOptions {
  /** A key of the instrument: a refusal says so of a key. */
  key?: boolean
  /** Pressed to be heard at once (Play, a key, an audition): while the main station's audio does not run, the line that passes says that. */
  heard?: boolean
  /**
   * One of a run on the same control, named for the control (a dial turned,
   * the tape held): while one of the run is on its way the newest waits for
   * its answer, and takes the place of any that waited before it.
   */
  latest?: string
  /** It only lets go of something held (a key, an audition, the tape): sent at once and said nothing of, since `commands.ts` keeps it for a line that is down. */
  letGo?: boolean
  /** Nothing is said of it when it does not happen: a finger that moves on a key, whose press has said so. */
  quiet?: boolean
}

/** How a step just made is taken back. */
export interface TakeBackOptions {
  /** Says a line in passing when the main station does not take it back. */
  tell?: boolean
  /** Whether the step has gone from the field: with it, the answer waits for the main station's word to have arrived here. */
  gone?: () => boolean
}

export interface RemotePresses {
  /** What this station has of its main station while it is a remote; null where it plays, and until that station's piece is on the field. */
  remote: StationRemote | null
  /** The main station by name; null where this station is it, or there is none. */
  mainName: string | null
  /** What the main station says it can play, for `remoteOffer`; null with no other station as main. */
  main: Pick<RosterStation, 'packs' | 'library'> | null
  /** The main station's performance, for the rig (`usePerform`); null where the station plays. */
  rig: RigMain | null
  /** The main station's chord player, for `useChords`; null where the station plays. */
  chords: ChordsMain | null
  /** The page shows its station as it stands, after every render. */
  seen: (station: Station | null, snapshot: StationSnapshot | null) => void
  /** Whether what is pressed now is the main station's to do. False inside `here`. */
  remotely: () => boolean
  /**
   * From here until what it returns is called, what is pressed is this
   * station's own to do, remote or not: for the page as another piece takes
   * its field, when it stops what it sounds itself.
   */
  here: () => () => void
  /** Sends a press to the main station as the call of a tool. False where this station plays: the caller does it here. */
  send: (tool: RoutedTool, args: Record<string, unknown>, options?: PressOptions) => boolean
  /**
   * Sends a press as `send` does and waits for the main station's answer: what the tool answered there, or
   * undefined where it did not happen (a line said so in passing). For a press whose answer says something the
   * piece does not (which strokes were left as they were, and why). One of a run (`latest`) is sent once the one on
   * its way is answered, and resolves undefined when a newer one took its place while it waited. Null where this
   * station plays.
   */
  answer: (tool: RoutedTool, args: Record<string, unknown>, options?: PressOptions) => Promise<unknown> | null
  /** A key goes down, for the note router's sink. `gain` null is the instrument's own key level. False where this station plays. */
  noteOn: (note: number, gain: number | null) => boolean
  /** The key comes up. True for a key that went to the main station, whatever this station is by now. */
  noteOff: (note: number) => boolean
  /** A finger moves on a key that is down on the main station. Of a run of them the newest is sent. */
  noteFinger: (note: number, axis: FingerAxis, value: number) => void
  /** A sound is auditioned on the main station: resolves whether that station took it, which it says once the sound plays. Null where this station plays. */
  audition: (soundId: number) => Promise<boolean> | null
  /**
   * What a stroke plays on a pass is heard on the main station, as an audition
   * is, and `stopAudition` stops it. `pass` is as the screen numbers it. False
   * where this station plays.
   */
  auditionPass: (strokeId: string, pass: number) => boolean
  /** Stops the audition this station started on the main station. False when it started none. */
  stopAudition: () => boolean
  /**
   * Takes back the one step made here since `before` (what `undoSteps` was
   * then), as `undoSince` does where the station plays: the main station
   * takes it out of its history while it is still the last step there
   * (`retract`), and refuses once anything else was done. Resolves whether
   * it was taken back. Null where this station plays: the caller's own
   * `undoSince` is the way then.
   */
  takeBack: (before: readonly number[], options?: TakeBackOptions) => Promise<boolean> | null
}

interface Press {
  tool: RoutedTool
  args: Record<string, unknown>
  options: PressOptions
  /** Told what the main station answered; null where nothing was sent, also for a press a newer one of its run took the place of. */
  answered?: (outcome: CallOutcome | null) => void
}

const fingerRun = (note: number) => `finger ${note}`

/** The presses of one page, outside React: read where something is pressed, not where it is drawn. */
class Presses {
  /** The page's station, as it was last shown. Its snapshot is read live. */
  station: Station | null = null
  private depth = 0
  /** The keys that went to the main station and have not come up. */
  private readonly notes = new Set<number>()
  /** How the finger lies on each of them: a move that waits its turn may be left out for a newer one, so each says all of it. */
  private readonly hands = new Map<number, Partial<Record<FingerAxis, number>>>()
  private auditioning = false
  /** The runs that have a press on its way, each with the one that waits behind it. */
  private readonly runs = new Map<string, { next: Press | null }>()

  constructor(private readonly options: () => RemotePressesOptions) {}

  readonly remotely = (): boolean => this.depth === 0 && this.options().follows.get()

  readonly here = (): (() => void) => {
    this.depth += 1
    let open = true
    return () => {
      if (open) this.depth -= 1
      open = false
    }
  }

  readonly send = (tool: RoutedTool, args: Record<string, unknown>, options: PressOptions = {}): boolean => {
    if (!this.remotely()) return false
    const { latest } = options
    if (latest === undefined) {
      void this.fire(tool, args, options)
    } else if (options.letGo) {
      // The hand is off: nothing of the run that still waited is sent after this.
      const run = this.runs.get(latest)
      if (run) run.next = null
      void this.fire(tool, args, options)
    } else {
      this.inTurn(latest, { tool, args, options })
    }
    return true
  }

  readonly answer = (tool: RoutedTool, args: Record<string, unknown>, options: PressOptions = {}): Promise<unknown> | null => {
    if (!this.remotely()) return null
    const result = (outcome: CallOutcome | null): unknown => (outcome?.ok ? outcome.result : undefined)
    const { latest } = options
    if (latest === undefined) return this.sent(tool, args, options).then(result)
    // One of a run: it waits for the answer to the one on its way, so the main station does them one after the other.
    return new Promise((resolve) => this.inTurn(latest, { tool, args, options, answered: (outcome) => resolve(result(outcome)) }))
  }

  readonly noteOn = (note: number, gain: number | null): boolean => {
    if (!this.remotely()) return false
    this.notes.add(note)
    const level = gain === null ? {} : { gain: Math.min(1, Math.max(0, gain)) }
    void this.fire('note_on', { notes: [note], ...level }, { key: true, heard: true })
    return true
  }

  readonly noteOff = (note: number): boolean => {
    if (!this.notes.delete(note)) return false
    this.hands.delete(note)
    const run = this.runs.get(fingerRun(note))
    if (run) run.next = null
    void this.fire('note_off', { notes: [note] }, { letGo: true })
    return true
  }

  readonly noteFinger = (note: number, axis: FingerAxis, value: number): void => {
    if (!this.notes.has(note)) return
    const hand = { ...this.hands.get(note), [axis]: value }
    this.hands.set(note, hand)
    this.send('bend_note', { note, ...hand }, { latest: fingerRun(note), quiet: true })
  }

  readonly audition = (soundId: number): Promise<boolean> | null => {
    if (!this.remotely()) return null
    this.auditioning = true
    return this.fire('audition_sound', { soundId }, { heard: true })
  }

  readonly auditionPass = (strokeId: string, pass: number): boolean => {
    if (!this.remotely()) return false
    this.auditioning = true
    void this.fire('play_stroke_pass', { strokeId, pass }, { heard: true })
    return true
  }

  readonly stopAudition = (): boolean => {
    if (!this.auditioning) return false
    this.auditioning = false
    void this.fire('stop_audition', {}, { letGo: true })
    return true
  }

  readonly takeBack = (before: readonly number[], { tell = false, gone }: TakeBackOptions = {}): Promise<boolean> | null => {
    if (!this.remotely()) return null
    const steps = this.options().arrangement.undoSteps
    const since = steps.filter((step) => !before.includes(step))
    // As `undoSince` has it: one step was made since, and nothing was made here after it.
    if (since.length !== 1 || since[0] !== steps[steps.length - 1]) return Promise.resolve(false)
    const snapshot = this.station?.snapshot ?? null
    const remote = snapshot?.remote ?? null
    // The number that step went to the main station under: none while it has not left yet.
    const sent = remote?.follower.lastStep() ?? null
    if (!snapshot || !remote || sent === null) return Promise.resolve(false)
    const why = this.standing(snapshot)
    return remote.commands.retract(sent).then((outcome) => {
      if (outcome.ok) return gone ? this.arrived(gone) : true
      if (tell) this.say(why ?? takeBackRefusedLine(otherMain(snapshot)?.name ?? null))
      return false
    })
  }

  private say(line: string): void {
    this.options().say(line)
  }

  /** Why nothing sent now can arrive, as a line: the main station is gone, or this station's line is down. Null when it can. */
  private standing(snapshot: StationSnapshot): string | null {
    const name = otherMain(snapshot)?.name ?? null
    if (snapshot.role !== 'remote' || !snapshot.main) return mainGoneNote(name).text
    return snapshot.line === 'on' ? null : lineDownPressLine(name)
  }

  /**
   * Sends one press, and says a line when it did not happen. Which line is
   * read off how things stand as it is pressed: the sentence a call is
   * refused in is written for an agent and names the tool. Resolves whether
   * the main station did it.
   */
  private fire(tool: RoutedTool, args: Record<string, unknown>, options: PressOptions): Promise<boolean> {
    return this.sent(tool, args, options).then((outcome) => outcome?.ok === true)
  }

  /** The same press, resolved with what the main station answered: null where there was nothing to send with. */
  private sent(tool: RoutedTool, args: Record<string, unknown>, options: PressOptions): Promise<CallOutcome | null> {
    const snapshot = this.station?.snapshot ?? null
    const remote = snapshot?.remote ?? null
    const name = otherMain(snapshot)?.name ?? null
    if (!snapshot || !remote) {
      // The field holds the main station's piece and there is nothing to send with: the station is on its way in, or out.
      if (!options.letGo && !options.quiet) this.say(pressRefusedLine(name))
      return Promise.resolve(null)
    }
    const why = this.standing(snapshot)
    const audio = remote.status.audio.get()
    const waits = options.heard === true && why === null && audio !== null && audio.status !== 'live'
    // Sent all the same: the main station answers it once its audio runs, or refuses it.
    if (waits) this.say(mainAudioNote(audio.status, name, audio.error).text)
    return remote.commands.call(tool, args).then((outcome) => {
      if (!outcome.ok && !options.letGo && !options.quiet && !waits) this.say(why ?? (options.key ? keyRefusedLine(name) : pressRefusedLine(name)))
      return outcome
    })
  }

  /** One press of a run: sent now when none of the run is on its way, and else when that one has been answered. */
  private inTurn(run: string, press: Press): void {
    const waiting = this.runs.get(run)
    if (waiting) {
      // The one that waited is never sent: whoever waits for its answer hears there is none.
      waiting.next?.answered?.(null)
      waiting.next = press
      return
    }
    const mine: { next: Press | null } = { next: null }
    this.runs.set(run, mine)
    const go = ({ tool, args, options, answered }: Press): void => {
      void this.sent(tool, args, options).then((outcome) => {
        answered?.(outcome)
        const next = mine.next
        mine.next = null
        if (next) go(next)
        else this.runs.delete(run)
      })
    }
    go(press)
  }

  /** Resolves true once `gone` holds, as the main station's word arrives; false when it has not within a press's life. */
  private arrived(gone: () => boolean): Promise<boolean> {
    if (gone()) return Promise.resolve(true)
    const { arrangement } = this.options()
    return new Promise((resolve) => {
      const end = (came: boolean) => {
        stop()
        clearTimeout(timer)
        resolve(came)
      }
      const stop = arrangement.onChange(() => {
        if (gone()) end(true)
      })
      const timer = setTimeout(() => end(false), PRESS_LIFE_MS)
    })
  }
}

/**
 * The page's presses on a remote. The functions are the same ones for the
 * page's life, so a handler made once (the note router's sink) can keep
 * them; `remote`, `mainName`, `main`, `rig` and `chords` are as the station
 * was last shown, and change with a render.
 */
export function useRemotePresses(options: RemotePressesOptions): RemotePresses {
  const latest = useRef(options)
  latest.current = options
  const [presses] = useState(() => new Presses(() => latest.current))
  const [shown, setShown] = useState<StationSnapshot | null>(null)
  const seen = useCallback(
    (station: Station | null, snapshot: StationSnapshot | null) => {
      presses.station = station
      setShown(snapshot)
    },
    [presses],
  )

  const remote = shown?.follows ? shown.remote : null
  const other = otherMain(shown)
  // The same object for as long as the main station says the same of itself: the lists made from it are not made again.
  const packs = other ? other.packs.join('\n') : null
  const library = other?.library ?? false
  const main = useMemo(
    () => (packs === null ? null : { packs: packs === '' ? [] : packs.split('\n'), library }),
    [packs, library],
  )
  // The status is the same one from the main station to the next: only the follower is another.
  const status = remote?.status ?? null
  const { send } = presses
  const rig = useMemo<RigMain | null>(
    () => status && { part: status.perform, send: (tool, args, run) => send(tool, args, run === undefined ? {} : { latest: run }) },
    [status, send],
  )
  const chords = useMemo<ChordsMain | null>(
    () => status && { part: status.chords, send: (change) => send('set_chords', change) },
    [status, send],
  )

  return {
    remote,
    mainName: other?.name ?? null,
    main,
    rig,
    chords,
    seen,
    remotely: presses.remotely,
    here: presses.here,
    send,
    answer: presses.answer,
    noteOn: presses.noteOn,
    noteOff: presses.noteOff,
    noteFinger: presses.noteFinger,
    audition: presses.audition,
    auditionPass: presses.auditionPass,
    stopAudition: presses.stopAudition,
    takeBack: presses.takeBack,
  }
}

/** Shows the presses the page's station as it stands, after every render that changed it: called where the station is made. */
export function useSeenStation(
  { seen }: Pick<RemotePresses, 'seen'>,
  { station, snapshot }: { station: Station | null; snapshot: StationSnapshot | null },
): void {
  useLayoutEffect(() => seen(station, snapshot), [seen, station, snapshot])
}

// The timeline ---------------------------------------------------------------------------

/** What the page presses on its timeline: the functions of `useClipTransport`. */
export interface TimelinePresses {
  changeTransport: (next: TransportState) => void
  locate: (timeSec: number) => void
  setPass: (next: number) => void
  playFromStart: () => void
  setTapeSpeed: (speed: number) => boolean
}

/**
 * The timeline's presses as the page makes them: on a remote each goes to
 * the main station, whose timeline it is, and `here` (this station's own
 * clock) is left stopped; where the station plays they are `here`'s. The
 * playhead moves when the main station says where its timeline is, not when
 * it is pressed.
 */
export function useRemoteTransport({ send }: Pick<RemotePresses, 'send'>, here: TimelinePresses): TimelinePresses {
  const own = useRef(here)
  own.current = here
  return useMemo(
    () => ({
      changeTransport: (next) => {
        if (!send('set_transport', { state: next }, { heard: next === 'playing' })) own.current.changeTransport(next)
      },
      locate: (timeSec) => {
        // A drag along the ruler is a run of places: the newest is the one that counts.
        const positionSec = Math.min(LOOP_LENGTH_SEC, Math.max(0, timeSec))
        if (!send('seek', { positionSec }, { latest: 'seek' })) own.current.locate(timeSec)
      },
      // The tool counts the passes from 1.
      setPass: (next) => {
        if (!send('set_pass', { pass: Math.max(0, Math.floor(next)) + 1 })) own.current.setPass(next)
      },
      playFromStart: () => {
        if (!send('set_transport', { state: 'playing', from: 'placed' }, { heard: true })) own.current.playFromStart()
      },
      setTapeSpeed: (speed) =>
        send('set_tape_speed', { speed }, { latest: 'tape', letGo: speed === 1 }) || own.current.setTapeSpeed(speed),
    }),
    [send],
  )
}

/**
 * The tempo of the piece as it arrives on a remote. Where the station plays,
 * whoever changes the tempo moves what the page holds in seconds with it
 * (`changeTempo`); on a remote the change is the main station's and comes as
 * an edit of the piece, so it is seen here, and `moved` is called with the
 * tempo before and after. What it returns says a tempo has been dealt with
 * already: the page calls it as another piece takes the field, which is no
 * change of tempo.
 */
export function useTempoArrived({
  remote,
  bpm,
  moved,
}: {
  remote: boolean
  bpm: number
  moved: (before: number, after: number) => void
}): (bpm: number) => void {
  const dealtWith = useRef(bpm)
  const onMoved = useRef(moved)
  onMoved.current = moved
  useLayoutEffect(() => {
    const before = dealtWith.current
    dealtWith.current = bpm
    if (remote && before !== bpm) onMoved.current(before, bpm)
  }, [remote, bpm])
  return useCallback((seen: number) => {
    dealtWith.current = seen
  }, [])
}

// The sounds ----------------------------------------------------------------------------

/** The sounds of a remote: what it offers to paint with, its lists, and what the main station said each sound of the piece looks like. */
export interface RemoteSounds {
  offer: RemoteOffer
  /** What each tab of the browser lists. */
  lists: RemoteLists
  /** Every sound the lists hold, in the order of the tabs. */
  listed: readonly SampleItem[]
  /** What the hand is dealt from. */
  hand: readonly HandSound[]
  /** What Find and the agent's tools list. */
  entries: readonly SoundEntry[]
  /** What is drawn of each sound of the piece, in place of what this page decoded itself: on a remote it decodes nothing. */
  looks: ReadonlyMap<number, SoundLook>
  /** Whether a stroke of this sound may be laid. When it may not, a line that passes says why. */
  mayPaint: (soundId: number) => boolean
}

const NO_LOOKS = createValueStore<ReadonlyMap<number, SoundLook>>(new Map())

/**
 * The sounds of the page while it is a remote (`remote-sounds.ts`): from the
 * piece on the field, what the main station says it can play, and this
 * page's own factory and Library lists. Null where the station plays, and
 * the page's own lists are what there is.
 */
export function useRemoteSounds({
  presses,
  say,
  arrangement,
  factory,
  library,
}: {
  presses: Pick<RemotePresses, 'remote' | 'main' | 'mainName'>
  /** Shows a line that passes. */
  say: (line: string) => void
  arrangement: Arrangement
  factory: readonly FactorySampleItem[]
  library: readonly SampleItem[]
}): RemoteSounds | null {
  const { remote, main, mainName } = presses
  const looks = useValue(remote?.looks ?? NO_LOOKS)
  // Read as the page is drawn, which every change of the piece brings about: the same list until a sound comes or goes.
  const sources = remote ? arrangement.score.sources : null
  return useMemo(() => {
    if (!sources) return null
    const offer = remoteOffer({ sources, main, factory, library })
    const lists = remoteLists(offer, looks)
    return {
      offer,
      lists,
      listed: [...lists.factory, ...lists.made, ...lists.library, ...lists.local, ...lists.takes],
      hand: remoteHandSounds(lists),
      entries: remoteSoundEntries(lists),
      looks,
      mayPaint: (soundId) => {
        const may = remoteMayPaint(offer, soundId)
        if (!may.ok) say(soundRefusedLine(may.why, mainName))
        return may.ok
      },
    }
  }, [sources, main, mainName, factory, library, looks, say])
}

/**
 * The brush across the two sides. A made sound, a take and a local file go
 * by a number of the browser they are in: one that is the brush as the
 * station enters control mode is not the main station's, and one picked from
 * the piece there is not this station's as it plays again. `putDown` is
 * called at each crossing with what says whether a brush may stay.
 */
export function useRemoteBrush(sounds: RemoteSounds | null, putDown: (stays: (soundId: number) => boolean) => void): void {
  const put = useRef(putDown)
  put.current = putDown
  // The offer of the stay that is ending is what its brush is held against.
  const last = useRef<RemoteOffer | null>(null)
  if (sounds) last.current = sounds.offer
  const remote = sounds !== null
  useEffect(() => {
    const offer = last.current
    if (offer) put.current((soundId) => remoteMayPaint(offer, soundId, 'own').ok)
    if (!remote) last.current = null
  }, [remote])
}

/**
 * The hand on a remote. The station's own hand may hold what the main
 * station cannot play, and is kept in the browser: so while the station is a
 * remote it has another hand, which starts as its own with those slots dealt
 * again from what a remote offers, and keeps what is dealt into it for that
 * stay alone. The station's own is left as it is, in the browser too, and is
 * the hand again when the station plays.
 */
export function useRemoteHand(own: Hand, sounds: RemoteSounds | null): Hand {
  const held = useRef<Hand | null>(null)
  if (!sounds) {
    held.current = null
  } else if (!held.current) {
    const dealtFrom = sounds.hand
    const first = dealtAgain(own.snapshot, slotsToDealAgain(own.snapshot.ids, sounds.offer, 'own'), dealtFrom)
    // A place to keep it that is no storage: read once as the hand is made, and written for nobody.
    const hand = new Hand({
      getItem: (key) => (key === HAND_STORAGE_KEY ? JSON.stringify(first) : null),
      setItem() {},
      removeItem() {},
    })
    hand.setSounds(dealtFrom)
    held.current = hand
  }
  return held.current ?? own
}
