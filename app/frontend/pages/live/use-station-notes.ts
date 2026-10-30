// What the page shows of its station, decided in one place.
//
// The station (`use-station.ts`) says what is so: its role, the stations, the
// line, how the follower stands. This turns that into what a person sees:
// the one note that holds (a line that passes for its few seconds, and
// otherwise the lasting line whose condition holds), whether the station cell
// is there, and what a pane or a control that is switched off on a remote
// says. The words are all from `station-words.ts`; `station-offer.tsx` and
// `station-cell.tsx` draw what is decided here.
//
// A deploy cuts every station's line for under a second about once an hour,
// and a main station that reloads is gone for about as long. A note that
// flashed for that would be read as a fault. So a line that is down, and a
// main station that is gone, are said only once they have lasted
// (`LINE_DOWN_WAIT_MS`, `MAIN_GONE_WAIT_MS`), and no longer from the render
// in which they stop.

import { createContext, use, useCallback, useEffect, useMemo, useRef, useState } from 'react'

import type { Routed } from '@/agent/station-routes'
import { inControlMode, otherMain, type ChooseResult, type RosterStation, type StationRole } from '@/station/roster'
import type { StationSnapshot } from '@/station/station'
import type { StationChoice } from '@/station/station-storage'
import type { AudioPart, SessionPart } from '@/station/status'
import type { SketchBlank } from './sketch-stroke'
import {
  PASSING_NOTE,
  PLAYING_LINE_DOWN_NOTE,
  SIGNED_OUT_NOTE,
  controlRefusedLine,
  editRefusedLine,
  followerNote,
  mainAudioNote,
  movedLine,
  olderBuildNote,
  remoteLineDownNote,
  roleNote,
  switchedOffLine,
  switchedOffNote,
  type OlderBuild,
  type StationNote,
  type SwitchedOff,
} from './station-words'
import type { PassingLine } from './use-passing-line'
import type { PageStation } from './use-station'
import { NO_VALUE, useValue } from './value-store'

/**
 * How long this station's line is down before a note says so. The line opens
 * again by itself within a second of a deploy (a first try after a quarter to
 * three quarters of a second, and a second one after twice that): the wait is
 * longer than both, and short enough that a person who pressed something and
 * saw nothing happen is told why.
 */
export const LINE_DOWN_WAIT_MS = 3000

/**
 * How long a remote's main station is gone before a note says so, and before
 * the station cell reads "Waiting". A main station that reloads, or whose
 * line a deploy cut, is back within it.
 */
export const MAIN_GONE_WAIT_MS = LINE_DOWN_WAIT_MS

/** True once `holds` has held for `ms` without a break, and false again in the render in which it stops. */
function useLasted(holds: boolean, ms: number): boolean {
  const [lasted, setLasted] = useState(false)
  useEffect(() => {
    if (!holds) return
    const timer = setTimeout(() => setLasted(true), ms)
    return () => {
      clearTimeout(timer)
      setLasted(false)
    }
  }, [holds, ms])
  return holds && lasted
}

// What is switched off on a remote ------------------------------------------------------

/** What a pane needs to say that it is switched off: the main station's name, where it is known. Null on a station that plays. */
export interface SwitchedOffHere {
  main: string | null
}

/**
 * Whether this page is a remote, for every pane and control that is switched
 * off on one. The page gives it once, around everything it draws; null where
 * nothing gives it, which is a station that plays.
 */
export const SwitchedOffContext = createContext<SwitchedOffHere | null>(null)

/**
 * The line and the info text of a pane or a control that is switched off on
 * a remote, or null on a station that plays, where it works as it always
 * has. Where a control says "works once audio has started" before audio, it
 * says this instead on a remote, which never has audio of its own.
 */
export function useSwitchedOff(what: SwitchedOff): StationNote | null {
  const off = use(SwitchedOffContext)
  return useMemo(() => (off ? switchedOffNote(what, off.main) : null), [off, what])
}

// The notes ---------------------------------------------------------------------------

/** The note that holds: a line that passes, or one that stays while its condition does. */
export type ShownNote = StationNote & { passing: boolean }

export interface StationNotes {
  snapshot: StationSnapshot | null
  /** The one note to show, or null. */
  note: ShownNote | null
  /**
   * What this station is, as it is shown. A remote whose main station has
   * only just gone still reads as a remote: see `MAIN_GONE_WAIT_MS`. Null
   * where the page has no station.
   */
  role: StationRole | null
  /** The main station's name, where that is another station than this one. */
  main: string | null
  /** On a remote: the main station's audio as its status says it. Null until it has said, and on a station that plays. */
  audio: AudioPart | null
  /** Whether the station cell, and in focus mode the mark on the field's corner, is there: more than one station is open, or this one does not play. */
  cell: boolean
  /** For `SwitchedOffContext`: set on a remote, null on a station that plays. */
  off: SwitchedOffHere | null
  /** This station is a copy of the app that updates itself: the line that names it the older of two builds says where. */
  updater?: boolean
  /** On a remote: the main station's session as its status says it, for the session's name cell. Null on a station that plays. */
  session: { main: string | null; session: SessionPart | null } | null
  /**
   * Control mode or Play here, from the offer, the switch and Find. The
   * answer is remembered for the browser, as far as the roster keeps one.
   * Control mode that is refused says why in passing.
   */
  choose: (choice: StationChoice) => void
  /**
   * What a key or a command of Find does on a remote when its route is
   * `refuse`: it says its line in passing, and this returns true, so that the
   * caller does nothing else. False for every other route, and on a station
   * that plays.
   */
  refused: (routed: Routed | null) => boolean
  /**
   * A sketch is about to be filled by making a new sound for it, which a
   * remote does not do: the line to say in place of making it, in the words
   * of the focus bar where the sketch was drawn in focus mode. Null on a
   * station that plays, where the sound is made.
   */
  sketchRefused: (focus: boolean) => string | null
  /**
   * What a sketch's question says in focus mode while it has no words
   * (`SketchBlank`): on a remote, its own answer with the line of a sketch
   * with words in place of the invitation to write some.
   */
  sketchBlank: (blank: SketchBlank) => SketchBlank
}

/** The station Control mode would make this one a remote of: the main station where that is another, or else another one that plays. */
export function controlTarget(snapshot: Pick<StationSnapshot, 'main' | 'stations'>): RosterStation | null {
  return otherMain(snapshot) ?? snapshot.stations.find((station) => !station.self && station.plays) ?? null
}

/** The two that do not pair, where the roster lists the other: this station and the one it would control. */
function between(snapshot: StationSnapshot, updater: boolean): OlderBuild | undefined {
  const other = controlTarget(snapshot)
  return other && !other.pairs && other.older ? { older: other.older, self: snapshot.self, other, updater } : undefined
}

export interface StationNotesOptions {
  station: PageStation
  /** The page's passing line: what a press that was not taken says, here and in the press handlers. */
  passing: PassingLine
  /** This page is in a copy of the app that updates itself (`useAppUpdate`); left out anywhere else. */
  updater?: boolean
}

export function useStationNotes({ station: page, passing, updater = false }: StationNotesOptions): StationNotes {
  const { station, snapshot } = page
  const { say } = passing
  const role = snapshot?.role ?? null
  const main = otherMain(snapshot)?.name ?? null
  const follows = snapshot?.follows === true
  const inControl = role !== null && inControlMode(role)

  const audio = useValue(snapshot?.remote?.status.audio ?? NO_VALUE)
  const session = useValue(snapshot?.remote?.status.session ?? NO_VALUE)

  // `none` is a server that keeps no line and `refused` a station that was signed out: neither is a line that dropped.
  const lineDown = useLasted(snapshot?.line === 'connecting' || snapshot?.line === 'off', LINE_DOWN_WAIT_MS)
  const mainGone = useLasted(role === 'waiting', MAIN_GONE_WAIT_MS)

  // A remote that now follows another station says so once.
  useEffect(() => station?.onMoved(({ from, to }) => say(movedLine(from?.name ?? null, to.name))), [station, say])

  // Edits made here that the main station did not take: said as they are counted, with how many since the last time.
  const refusedEdits = follows ? (snapshot?.piece?.refused ?? 0) : 0
  const saidEdits = useRef(0)
  useEffect(() => {
    const more = refusedEdits - saidEdits.current
    saidEdits.current = refusedEdits
    if (more > 0) say(editRefusedLine(main, more))
  }, [refusedEdits, main, say])

  const lasting = ((): StationNote | null => {
    if (!snapshot) return page.note
    if (role === 'signed-out') return SIGNED_OUT_NOTE
    if (lineDown) return inControl ? remoteLineDownNote(main) : PLAYING_LINE_DOWN_NOTE
    const other = otherMain(snapshot)
    if (other && !other.pairs && other.older) return olderBuildNote({ older: other.older, self: snapshot.self, other, updater })
    // A main station that has only just gone is not said yet: see `MAIN_GONE_WAIT_MS`.
    if (role === 'waiting' && !mainGone) return null
    const ofRole = role ? roleNote(role, main) : null
    if (ofRole) return ofRole
    if (role === 'remote') {
      if (!follows) return followerNote('waiting', main)
      const state = snapshot.piece?.state
      if (state === 'differs' || state === 'stopped') return followerNote(state, main, snapshot.self.kind)
      if (audio?.status === 'held') return mainAudioNote('held', main)
    }
    return page.note
  })()

  const note = useMemo(
    (): ShownNote | null =>
      passing.line !== null
        ? { text: passing.line, ...PASSING_NOTE, passing: true }
        : lasting && { text: lasting.text, heading: lasting.heading, info: lasting.info, passing: false },
    [passing.line, lasting?.text, lasting?.heading, lasting?.info],
  )

  const latest = useRef({ snapshot, main, follows, updater })
  latest.current = { snapshot, main, follows, updater }

  const choose = useCallback(
    (choice: StationChoice) => {
      const result: ChooseResult | undefined = station?.choose(choice, { remember: true })
      const now = latest.current.snapshot
      if (result && !result.ok) say(controlRefusedLine(result.why, now ? between(now, latest.current.updater) : undefined))
    },
    [station, say],
  )

  const refused = useCallback(
    (routed: Routed | null) => {
      if (!latest.current.follows || routed?.route !== 'refuse') return false
      say(switchedOffLine(routed.reason, latest.current.main))
      return true
    },
    [say],
  )

  const sketchRefused = useCallback(
    (focus: boolean) => (latest.current.follows ? switchedOffLine(focus ? 'sketch' : 'sounds', latest.current.main) : null),
    [],
  )

  const sketchBlank = useCallback(
    (blank: SketchBlank): SketchBlank => {
      if (!follows) return blank
      const off = switchedOffNote('sketch', main)
      return { ...blank, placeholder: off.text, says: off.info }
    },
    [follows, main],
  )

  const off = useMemo(() => (follows ? { main } : null), [follows, main])
  const sessionCell = useMemo(() => (follows ? { main, session } : null), [follows, main, session])

  return {
    snapshot,
    note,
    // A blip is not shown: neither as the note nor as the cell's word.
    role: role === 'waiting' && !mainGone ? 'remote' : role,
    main,
    audio,
    cell: snapshot !== null && (snapshot.stations.length > 1 || inControl || role === 'alone-unclaimed'),
    off,
    updater,
    session: sessionCell,
    choose,
    refused,
    sketchRefused,
    sketchBlank,
  }
}
