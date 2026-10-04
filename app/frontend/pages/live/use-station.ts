// The page's station (`station/station.ts`) as its hooks have it.
//
// A station exists where the page has an account's server and someone is
// signed in: the Rails page opens the cable of its own server, the desktop
// app the one its shell names, and the static build has neither and opens
// nothing. So the page is handed a way to the line or null (`pageLine`,
// `desktopLine`), and makes its station with it.
//
// Two of the page's hooks are made before anything the station needs exists
// (the arrangement, the saved sessions) and have to hold still the moment the
// station says so, in the middle of a turn and not a render later. So what
// the station turns for them is kept in stores outside React
// (`useStationSwitches`, at the top of the page): `follows`, which the
// autosave and the saved sessions read where they act, and `engine`, which is
// the switch of `useAudioStart`. The station itself is made further down
// (`useStation`), where the page can give it what it asks for.
//
// The engine is taken down before the main station's piece is on the field
// (`flushSync`): an engine that saw that piece would bring it up to date as it
// does its own, and those edits would go to the main station.

import { useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react'
import { flushSync } from 'react-dom'

import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import type { AgentHost } from '@/agent/host'
import { LIVE_MIX_REF } from '@/audio/render-stamp'
import type { SoundLook } from '@/audio/sound-look'
import { describeStation, stationSurroundings } from '@/station/names'
import {
  Station,
  cableLine,
  forgetOwnPiece,
  readOwnPiece,
  type OwnPiece,
  type StationLine,
  type StationOptions,
  type StationSnapshot,
} from '@/station/station'
import { readStationPage, readStoredChoice } from '@/station/station-storage'
import type { Arrangement } from './arrangement'
import type { DesktopAccount } from './session-account'
import { SIGNED_OUT_NOTE, followerNote, type StationNote } from './station-words'
import type { ArrangementStation } from './use-arrangement'
import { usePackSamples } from './use-pack-sounds'
import type { SessionsForStation, SessionsStation } from './use-saved-sessions'
import { createValueStore, type ReadableValue, type ValueStore } from './value-store'

// The way to the line ---------------------------------------------------------------

/** Opens the account's line for the page: the line, or null when nobody is signed in to open it for. */
export type LineOpener = () => Promise<StationLine | null>

/** The line of a page the Rails app served: the cable of the page's own server, which admits the page by its sign-in. */
export function pageLine(): LineOpener {
  return async () => {
    const { protocol, host } = window.location
    return cableLine(`${protocol === 'https:' ? 'wss:' : 'ws:'}//${host}/cable`)
  }
}

/** The line of the desktop app: its shell says where the cable is, and adds the sign-in to the handshake as it leaves. */
export function desktopLine(shell: DesktopAccount): LineOpener {
  return async () => {
    const url = await shell.cable()
    return url ? cableLine(url) : null
  }
}

// The switches ----------------------------------------------------------------------

function storageOf(which: 'localStorage' | 'sessionStorage'): StorageLike | null {
  try {
    return typeof window !== 'undefined' ? window[which] : null
  } catch {
    // Storage access can throw in a sandboxed frame: the station then works for this visit only.
    return null
  }
}

/** What the page's station turns for the hooks made before it, and what the tab kept of an earlier visit as a remote. */
export interface StationSwitches {
  /** For `useArrangement`. */
  arrangement: ArrangementStation
  /** For `useSavedSessions`. */
  sessions: SessionsStation
  /** Whether the page is to have an audio engine: the `on` of `useAudioStart`, read with `useValue`. */
  engine: ReadableValue<boolean>
  /** The same stores, for `useStation` to set. */
  set: { follows: ValueStore<boolean>; engine: ValueStore<boolean>; main: ValueStore<string | null> }
  local: StorageLike | null
  session: StorageLike | null
}

export interface StationSwitchesOptions {
  /** Whether a station may come: there is an account's server, and someone is signed in or may yet be found to be. */
  account: boolean
  /** The browser's storage and the tab's; the page's own unless a test says. */
  local?: StorageLike | null
  session?: StorageLike | null
}

/**
 * The switches, for the page's life. A browser remembered as a remote, on a
 * page that may get a station, starts with the engine switched off: it would
 * close it a moment later. `useStation` switches it on when the station
 * decides to play, and when no station comes after all.
 */
export function useStationSwitches({ account, local, session }: StationSwitchesOptions): StationSwitches {
  const [switches] = useState((): StationSwitches => {
    const browser = local === undefined ? storageOf('localStorage') : local
    const tab = session === undefined ? storageOf('sessionStorage') : session
    // The choice in force on this page, as the roster reads it: its own, or else the one the browser remembers.
    const choice = readStationPage(tab).choice ?? readStoredChoice(browser)
    const own: OwnPiece | null = readOwnPiece(tab)
    const follows = createValueStore(false)
    const engine = createValueStore(!(account && choice === 'control'))
    const main = createValueStore<string | null>(null)
    return {
      arrangement: { follows, own: own ? own.piece : null, onStored: () => forgetOwnPiece(tab) },
      sessions: { follows, main: main.get, own: own && { link: own.link, saved: own.saved } },
      engine,
      set: { follows, engine, main },
      local: browser,
      session: tab,
    }
  })
  return switches
}

// The station -----------------------------------------------------------------------

export interface UseStationOptions {
  /** The way to the account's line; null where the page has no account's server, or nobody is signed in to it. */
  line: LineOpener | null
  arrangement: Arrangement
  /** The page as the agent's tools have it; null while it is still opening. */
  host: () => AgentHost | null
  /** What each sound this page has decoded looks like, by the sound's id: the page's own `sampleInfo`. */
  looks: ReadonlyMap<number, SoundLook>
  sessions: SessionsForStation
  /** Writes the autosave now, when a save is owed. */
  saveNow: () => void
  /** Stops a take that is being recorded, and resolves once it has ended. */
  stopRecording: () => Promise<unknown>
  /**
   * Another piece takes the field: stops what sounds, runs `place`, and
   * clears what the page kept of the piece before. What `swapArrangement`
   * does around the piece it puts there.
   */
  changeField: (place: () => void) => void
  /** Puts a piece on the field in place of the one there, as opening a session does (`swapArrangement`). */
  restore: (score: Score) => void
  /** Audio has started on this page. */
  started: boolean
  /** Whether this page can play the Library. */
  library: boolean
  /** The timeline as it stands, read off the transport itself. */
  transport: NonNullable<StationOptions['transport']>
  /**
   * The server turned the page's socket away as not signed in: the page looks
   * at the account again (the Rails page asks its server, the desktop app its
   * shell), so that it shows who is signed in, and the line is asked for once
   * more after it.
   */
  onRefused: () => Promise<unknown>
}

export interface PageStation {
  /** The station; null where the page has none, and until its line has been asked for. */
  station: Station | null
  snapshot: StationSnapshot | null
  /**
   * What the top bar says of entering and leaving: the main station's piece
   * is being taken, or the station was signed out and left control mode.
   * Null otherwise.
   */
  note: StationNote | null
  /**
   * Runs a sign-out with the station closed first, so a remote has left
   * control mode and the page's own piece is what stays. A sign-out that
   * fails opens the station again.
   */
  signOut: (out: () => Promise<void>) => Promise<void>
}

/** The page's station: made when there is a line to open, closed when there is none any more. */
export function useStation(switches: StationSwitches, options: UseStationOptions): PageStation {
  const { line, arrangement } = options
  const latest = useRef(options)
  latest.current = options
  const [held, setHeld] = useState<{ station: Station; snapshot: StationSnapshot } | null>(null)
  // Closes the station there is, and leaves the page as one that has none.
  const closeRef = useRef<() => void>(() => {})
  // A remote that was signed out says so until the page has a line again.
  const [signedOut, setSignedOut] = useState(false)
  // Raised to ask for the line again: after a sign-out that failed, and once after the server refused the socket.
  const [again, setAgain] = useState(0)
  const askedAgainRef = useRef(false)
  // The looks of the sounds decoded here, readable outside React: a station that plays says them to its remotes.
  const [looks] = useState(() => createValueStore<ReadonlyMap<number, SoundLook>>(latest.current.looks))
  useLayoutEffect(() => looks.set(options.looks), [looks, options.looks])
  const packSamples = usePackSamples()
  // The packs whose sounds have arrived here, by id: what a remote of this station may paint with.
  const packs = useMemo(
    () => [...new Set(packSamples.flatMap(({ sound }) => (sound.pack === undefined ? [] : [sound.pack])))].sort(),
    [packSamples],
  )
  const packsRef = useRef(packs)
  packsRef.current = packs

  useEffect(() => {
    const { set } = switches
    if (!line) {
      // No station comes: the page plays on its own, as it does with no account.
      set.engine.set(true)
      return
    }
    let gone = false
    let station: Station | null = null
    const show = () => {
      if (!station) return
      const snapshot = station.snapshot
      set.main.set(snapshot.main && !snapshot.main.self ? snapshot.main.name : null)
      set.follows.set(snapshot.follows)
      // Off, the engine is gone before this returns: the piece that comes next is not one it may touch.
      if (!snapshot.engine && set.engine.get()) flushSync(() => set.engine.set(false))
      else set.engine.set(snapshot.engine)
      if (snapshot.line === 'on') {
        askedAgainRef.current = false
        setSignedOut(false)
      }
      if (snapshot.role === 'signed-out') setSignedOut(true)
      if (snapshot.line === 'refused' && !askedAgainRef.current) {
        askedAgainRef.current = true
        const ask = () => {
          if (!gone) setAgain((count) => count + 1)
        }
        void latest.current.onRefused().then(ask, ask)
      }
      setHeld({ station, snapshot })
    }
    const none = () => {
      if (!gone) set.engine.set(true)
    }
    void line().then((opened) => {
      if (gone) return void opened?.close?.()
      if (!opened) return none()
      station = new Station({
        line: opened,
        arrangement,
        host: () => latest.current.host(),
        looks,
        about: {
          ...describeStation(stationSurroundings()),
          build: LIVE_MIX_REF,
          engineReady: latest.current.started,
          packs: packsRef.current,
          library: latest.current.library,
        },
        local: switches.local,
        session: switches.session,
        transport: () => latest.current.transport(),
        page: {
          ready: async () => {
            // Neither may fail the going in: a take that would not stop is lost with the engine.
            await latest.current.stopRecording().catch(() => {})
            await latest.current.sessions.settled()
          },
          own: () => {
            latest.current.saveNow()
            return { piece: arrangement.serialize(), ...latest.current.sessions.marks() }
          },
          swap: (place) => latest.current.changeField(place),
          restore: (own) => latest.current.restore(parseScore(own.piece)),
        },
      })
      station.onChange(show)
      station.start()
      show()
    }, none)
    const close = () => {
      gone = true
      // Closing leaves control mode first, and the switches are turned back as it does (`show`). A station
      // closed before it knew what it was leaves the engine switch where it is: whatever comes next turns
      // it, another station or none.
      station?.close()
      station = null
      set.main.set(null)
      setHeld(null)
    }
    closeRef.current = close
    return close
    // What the station says of itself as it opens is read then, and told again as it changes (below).
  }, [arrangement, line, looks, switches, again])

  const station = held?.station ?? null
  const snapshot = held?.snapshot ?? null

  // What it said of itself as it opened, kept up to date.
  const { started, library } = options
  useEffect(() => {
    station?.tell({ engineReady: started, packs, library })
  }, [station, started, packs, library])

  // After every render the page's status may be another: a main station says what changed to its remotes.
  useEffect(() => {
    station?.changed()
  })

  // A browser remembered as a remote is asked before its piece is put aside, once anything was pressed on it.
  useEffect(() => {
    if (!station) return
    const pressed = () => station.pressed()
    window.addEventListener('pointerdown', pressed, true)
    window.addEventListener('keydown', pressed, true)
    return () => {
      window.removeEventListener('pointerdown', pressed, true)
      window.removeEventListener('keydown', pressed, true)
    }
  }, [station])

  const signOut = useCallback(async (out: () => Promise<void>) => {
    closeRef.current()
    try {
      await out()
    } catch (error) {
      // Still signed in: the station comes back.
      setAgain((count) => count + 1)
      throw error
    }
  }, [])

  const main = snapshot?.main && !snapshot.main.self ? snapshot.main.name : null
  const note =
    snapshot && snapshot.role === 'remote' && !snapshot.follows
      ? followerNote('waiting', main)
      : signedOut || snapshot?.role === 'signed-out'
        ? SIGNED_OUT_NOTE
        : null

  return { station, snapshot, note, signOut }
}
