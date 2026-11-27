// The page's visuals: the desk the picture is worked out on, fed with the piece and with what is heard, and what
// of the visuals the page shows.
//
// The piece's own visuals are the arrangement's (`meta.visuals`): saved, undone and carried by a session with the
// strokes. What is shown of them (the section in the timeline, the picture filling the window or shown in a window
// of its own, the visual that is picked) is this visit's, and the section's switch is kept in the browser. So is
// whether the picture follows the performance (`perform-picture.ts`).

import { useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'
import { themes, type LiveMixThemeName } from '@kieranklaassen/live-mix/react'
import {
  createEar,
  type DeskReading,
  type FollowedStroke,
  followedStrokes,
  outputLatencySec,
  type Rgb,
  rgbOfHex,
  strokeShape,
  visualById,
  visualPresetNow,
  VisualDesk,
  type VisualEar,
  type VisualFrame,
  type VisualSet,
  visualsMayDraw,
  watchVisuals,
} from '@kieranklaassen/live-mix/visuals'

import type { LiveEngine } from '@/audio/live-engine'
import { BEAT_SEC, BEATS_PER_BAR, LOOP_LENGTH_SEC } from '@/audio/tempo'

import type { Arrangement } from './arrangement'
import { ENERGY_DIAL, SPACE_DIAL, TONE_DIAL, type PerformRig } from './perform'
import { PERFORM_PICTURE_STORAGE_KEY, PerformWatch, performPicture, pictureFollows, pictureWords } from './perform-picture'
import { clipPhaseSec, isClipLooping, passSourceStartSec, soundingPassSec, strokeGainDb } from './timeline-clips'
import { ROOM_ROWS, type SampleRegion } from './timeline-model'
import { steadily } from './steady-timer'
import { useRenderCount } from './use-render-count'
import { useVisualScreen, type VisualScreen } from './use-visual-screen'
import { behindStrength, readBehind, storeBehind, type BehindSettings } from './visual-behind'
import { VisualLive } from './visual-live'
import { laidPedals, pedalDevices, type PedalSound } from './visual-pedals'
import { presetToCome } from './visual-presets'
import { PICTURE_SEC, VisualSync } from './visual-sync'
import { visualEdits, type TriedVisual, type VisualsControl } from './visuals-control'
import { readStoredSwitch, storeSwitch } from './workstation-layout'

/** Whether the timeline shows its Visuals section: kept in this browser. */
export const VISUALS_SECTION_STORAGE_KEY = 'ambient-live.visuals-section'

/** Whether the Visuals tab lists the styles as tiles: kept in this browser. */
export const VISUALS_TILES_STORAGE_KEY = 'ambient-live.visuals-tiles'

const BRUSHES = ['brush-1', 'brush-2', 'brush-3', 'brush-4', 'brush-5', 'brush-6'] as const

export interface UseVisualsOptions {
  arrangement: Arrangement
  /** The piece's visuals, as the arrangement's snapshot has them. */
  set: VisualSet
  strokes: readonly SampleRegion[]
  engineRef: RefObject<LiveEngine | null>
  started: boolean
  /**
   * Where the playhead is this moment, read off the clock itself, or that many seconds later (`use-clip-transport.ts`).
   * Not the playhead the page draws: that one is moved by the page's own frames, and a page that is covered gets
   * none, while its picture on a second screen still has to keep its place.
   */
  playheadNow(aheadSec?: number): number
  transportRef: RefObject<string>
  perform: PerformRig
  /** What kind of sound it is, as its analysis says. */
  kindOf(sampleId: number): string | null
  /** Where the sound's hits fall, in seconds from its start. */
  onsetsOf(sampleId: number): readonly number[] | undefined
  /** The brush colour of each sound, 1 to 6. */
  brushColours: ReadonlyMap<number, number>
  scheme: LiveMixThemeName
  /** The sounds nothing is heard of in the performance. */
  silentSounds: ReadonlySet<number>
  /** Whether a live input is open: only then is its level read. */
  inputOpen: boolean
  storage: StorageLike | null
  /** Where the screen's page stands, as seen from this one (`visual-screen.ts`). */
  screenPage: string
  /** The sounds of the piece: each has a channel whose effects can lie on the picture. */
  sounds: readonly PedalSound[]
  /** The tracks the Energy dial climbs through (`ladderOf`): the sounds a performance can take out of the picture. */
  ladder: readonly string[]
}

export interface Visuals {
  control: VisualsControl
  /** The frame the picture shows now: the piece's own, or the style being looked at in the browser alone. */
  frameAt(nowMs: number): VisualFrame
  /** The frame of the piece's own visuals, whatever is being looked at. */
  pieceFrameAt(nowMs: number): VisualFrame
  /** A note was played on the keys, this loud (0 to 1). */
  note(gain: number): void
  /** The window the picture shows in, as far as the page draws into it: where its pedals go (`use-visual-screen.ts`). */
  screen: Pick<VisualScreen, 'layer' | 'frame'>
  /** How far the picture is behind the sound, measured while the Sync view is on (`visual-sync.ts`). */
  sync: VisualSync
}

/** How often the sound is read for the Sync view, in milliseconds. */
const SYNC_LISTEN_MS = 50
/** How long what the browser says of the output's latency is taken to hold, in milliseconds. */
const LATENCY_HOLDS_MS = 1000

export function useVisuals(options: UseVisualsOptions): Visuals {
  const { arrangement, set, strokes, engineRef, started, playheadNow, transportRef, perform, storage } = options
  const { kindOf, onsetsOf, brushColours, scheme, silentSounds, inputOpen, screenPage, sounds, ladder } = options

  // The strokes as the visuals follow them: made again only when the piece or its colours change.
  const followed = useMemo((): FollowedStroke[] => {
    const theme = themes[scheme]
    const colours = BRUSHES.map((brush) => rgbOfHex(theme[brush]))
    // A colour is a whole number from 1, but it is whatever the file says: anything else takes the first.
    const colourOf = (sampleId: number): Rgb => {
      const colour = brushColours.get(sampleId) ?? 1
      return colours[Number.isInteger(colour) && colour >= 1 ? (colour - 1) % colours.length : 0]
    }
    return followedStrokes(strokes, {
      roomRows: ROOM_ROWS,
      kindOf,
      colourOf,
      onsetsOf,
      passOf: (stroke) => {
        const fromSec = passSourceStartSec(stroke)
        const lengthSec = soundingPassSec(stroke)
        if (fromSec === null || lengthSec === null) return undefined
        const repeats = isClipLooping(stroke)
        return { fromSec, lengthSec, repeats, phaseSec: repeats ? clipPhaseSec(stroke) : 0, reversed: stroke.reversed === true }
      },
      levelDbOf: (stroke) => strokeGainDb(stroke.rows) + stroke.gainDb,
      silent: (sampleId) => silentSounds.has(sampleId),
    })
  }, [strokes, scheme, brushColours, kindOf, onsetsOf, silentSounds])

  // Whether the picture follows the performance: on until it is switched off, and kept in this browser.
  const [performOn, setPerformState] = useState(() => pictureFollows(storage))
  const setPerform = useCallback(
    (on: boolean) => {
      setPerformState(on)
      storeSwitch(storage, PERFORM_PICTURE_STORAGE_KEY, on)
    },
    [storage],
  )
  // What the performance is doing to the picture, in a sentence: the page renders again only when the sentence
  // changes, not with every turn of a dial.
  const performSays = useSyncExternalStore(perform.subscribe, () =>
    pictureWords(performPicture(perform.snapshot, ladder, set, performOn)),
  )

  // What the desk reads each frame, kept where the frame can reach it without the page rendering.
  const now = useRef({ set, followed, inputOpen, ladder, performOn })
  now.current = { set, followed, inputOpen, ladder, performOn }
  const ear = useRef<VisualEar | null>(null)
  const playheadNowRef = useRef(playheadNow)
  playheadNowRef.current = playheadNow
  // How long the sound takes to the speakers, as the browser last said it.
  const latency = useRef({ sec: 0, at: -Infinity })
  const [watch] = useState(() => new PerformWatch())
  const [desk] = useState(
    () =>
      new VisualDesk((): DeskReading => {
        const { set: visuals, followed: strokesNow, inputOpen: open, ladder: tracks, performOn: follows } = now.current
        const state = perform.snapshot
        const dials = state.dials
        const playing = transportRef.current === 'playing'
        const live = engineRef.current
        if (live && performance.now() - latency.current.at > LATENCY_HOLDS_MS) {
          latency.current = { sec: outputLatencySec(live.context), at: performance.now() }
        }
        // The clock runs ahead of what is heard by what the speakers take, and a frame is seen a little after it
        // is worked out. The picture is worked out for the moment it will be seen at: a little ahead of the clock
        // on speakers, behind it on an output that takes long, where what was heard is read from as long ago.
        const aheadSec = PICTURE_SEC - (live ? latency.current.sec : 0)
        return {
          set: visuals,
          playheadSec: playheadNowRef.current(aheadSec),
          pieceSec: LOOP_LENGTH_SEC,
          beatSec: BEAT_SEC,
          playing,
          strokes: strokesNow,
          heard: playing ? (ear.current?.read(Math.max(0, -aheadSec)) ?? null) : null,
          energy: dials[ENERGY_DIAL] ?? 0.6,
          space: dials[SPACE_DIAL] ?? 0.5,
          tone: dials[TONE_DIAL] ?? 0.5,
          input: open ? (engineRef.current?.liveInputLevel() ?? 0) : 0,
          // Where the performance stands, for the whole picture to follow; none while the link is off.
          perform: follows ? watch.read(state, tracks, BEAT_SEC * BEATS_PER_BAR) : null,
        }
      }),
  )

  // The ear is on the master only while the piece has visuals or a picture is being looked at.
  const [tried, setTried] = useState<TriedVisual | null>(null)
  const listening = started && (set.list.length > 0 || tried !== null)
  useEffect(() => {
    const live = listening ? engineRef.current : null
    if (!live) return
    let made: VisualEar | null = null
    try {
      made = createEar(live.context, live.engine.master)
    } catch (error) {
      // Without it the picture follows the piece as it is painted, which it does anyway while stopped.
      console.error('Ambient Town: the visuals cannot hear the master', error)
    }
    ear.current = made
    return () => {
      ear.current = null
      made?.close()
    }
  }, [listening, engineRef])

  // A cue fired on the perform deck shows in every style. A scene, a ride and a dial each say how long the sound
  // takes over the move, and the picture takes as long.
  useEffect(
    () =>
      perform.onEvent((event) => {
        if (event.type === 'cue') desk.cue()
        else if (event.type === 'scene' || event.type === 'ride' || event.type === 'dial') watch.moved(event.seconds)
      }),
    [perform, desk, watch],
  )

  const [selectedId, setSelectedId] = useState<string | null>(null)
  // A visual that is gone (removed, undone, another piece opened) is no longer picked.
  const selected = visualById(set, selectedId)?.id ?? null
  const [sectionShown, setSectionShownState] = useState(() => readStoredSwitch(storage, VISUALS_SECTION_STORAGE_KEY) ?? false)
  const setSectionShown = useCallback(
    (shown: boolean) => {
      setSectionShownState(shown)
      storeSwitch(storage, VISUALS_SECTION_STORAGE_KEY, shown)
    },
    [storage],
  )
  const [full, setFull] = useState(false)
  // The picture behind the strokes, as the browser keeps it.
  const [behind, setBehindState] = useState(() => readBehind(storage))
  const behindNow = useRef(behind)
  const setBehind = useCallback(
    (next: Partial<BehindSettings>) => {
      const made = { ...behindNow.current, ...next }
      made.strength = behindStrength(made.strength)
      behindNow.current = made
      setBehindState(made)
      storeBehind(storage, made)
    },
    [storage],
  )
  const [tiles, setTilesState] = useState(() => readStoredSwitch(storage, VISUALS_TILES_STORAGE_KEY) ?? true)
  const setTiles = useCallback(
    (on: boolean) => {
      setTilesState(on)
      storeSwitch(storage, VISUALS_TILES_STORAGE_KEY, on)
    },
    [storage],
  )
  // Asked without making the rig, which makes a WebGL context: that waits until a picture is first shown.
  const [drawn, setDrawn] = useState(true)
  useEffect(() => {
    const ask = () => setDrawn(visualsMayDraw())
    ask()
    return watchVisuals(ask)
  }, [])

  const edits = useMemo(
    () =>
      visualEdits({
        get visuals() {
          return arrangement.snapshot.visuals
        },
        setVisuals: (next, label) => arrangement.setVisuals(next, label),
        beginGesture: () => arrangement.beginGesture(),
        endGesture: () => arrangement.endGesture(),
      }),
    [arrangement],
  )

  // The Sync view: while it is on, the sound is put down as it leaves the speakers, each frame as it is worked
  // out and each picture as it is painted, and how far apart they move is read from that (`visual-sync.ts`).
  const [sync] = useState(() => new VisualSync())
  const [syncShown, setSyncShownState] = useState(false)
  const setSyncShown = useCallback(
    (shown: boolean) => {
      sync.want(shown)
      setSyncShownState(shown)
    },
    [sync],
  )
  useEffect(() => {
    const live = syncShown && started ? engineRef.current : null
    if (!live) return
    sync.hear(live.context, live.engine.master)
    const stop = steadily(() => sync.listen(), SYNC_LISTEN_MS)
    return () => {
      stop()
      sync.unhear()
    }
  }, [syncShown, started, engineRef, sync])

  // What moves the picture now, for the meters and the knobs that show it: the frame a picture was last painted from.
  const [liveNow] = useState(
    () =>
      new VisualLive(
        (nowMs) => desk.frame(nowMs).signals,
        () => {
          const playheadSec = playheadNowRef.current(0)
          const space = perform.snapshot.dials[SPACE_DIAL] ?? 0.5
          return {
            beat: playheadSec / BEAT_SEC,
            strokeLevel: (id) => {
              const stroke = now.current.followed.find((entry) => entry.id === id)
              return stroke ? Math.min(1, stroke.gain * strokeShape(stroke, playheadSec, LOOP_LENGTH_SEC, space)) : 0
            },
          }
        },
      ),
  )

  const pieceFrameAt = useCallback(
    (nowMs: number) => {
      const frame = desk.frame(nowMs)
      sync.told(frame.signals)
      liveNow.told(frame.signals)
      return frame
    },
    [desk, sync, liveNow],
  )

  // The pedals on the picture: the piece says which effect lies where, and the graph has the effect. The effects
  // are found again each time the graph has caught up with the piece, since it makes them anew.
  const live = started ? engineRef.current : null
  const rendered = useRenderCount(live)
  const effects = useMemo(
    () => (live ? pedalDevices(live, sounds) : []),
    // `rendered` stands for the graph: its effects are other objects after a render.
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [live, sounds, rendered],
  )
  const laid = useMemo(() => laidPedals(set, effects), [set, effects])
  const [pickedPedal, pickPedal] = useState<string | null>(null)
  // A pedal that no longer lies there (taken off, undone, its effect gone) is no longer picked.
  const picked = laid.some(({ pedal }) => pedal.device === pickedPedal) ? pickedPedal : null

  // The picture in a window of its own: the piece's own, never a style that is only being looked at here.
  const screen = useVisualScreen({ frameAt: pieceFrameAt, page: screenPage })

  const control = useMemo(
    (): VisualsControl => ({
      ...edits,
      set,
      selectedId: selected,
      select: setSelectedId,
      tried,
      setTried,
      sectionShown,
      setSectionShown,
      full,
      setFull,
      screen: screen.shown,
      screenRefused: screen.refused,
      openScreen: screen.open,
      closeScreen: screen.close,
      syncShown,
      setSyncShown,
      perform: performOn,
      setPerform,
      performSays,
      behind,
      setBehind,
      tiles,
      setTiles,
      live: liveNow,
      effects,
      laid,
      pickedPedal: picked,
      pickPedal,
      drawn,
    }),
    [edits, set, selected, tried, sectionShown, setSectionShown, full, screen.shown, screen.refused, screen.open, screen.close, syncShown, setSyncShown, performOn, setPerform, performSays, behind, setBehind, tiles, setTiles, liveNow, effects, laid, picked, drawn],
  )

  const triedRef = useRef(tried)
  triedRef.current = tried
  const frameAt = useCallback(
    (nowMs: number) => {
      const looked = triedRef.current
      // The piece's own frame is worked out either way: a style that is tried is shown with its signals.
      const frame = desk.frame(nowMs)
      sync.told(frame.signals)
      liveNow.told(frame.signals)
      if (!looked) return frame
      // A preset that is still being fetched is drawn once it has come, and the style is not drawn without it meanwhile.
      const now = looked.preset === undefined ? null : visualPresetNow(looked.kind, looked.preset)
      const preset = looked.look ?? (now === undefined && looked.preset !== undefined ? presetToCome(looked.preset, looked.variation) : (now ?? null))
      return desk.sample(looked.kind, looked.variation, nowMs, preset)
    },
    [desk, sync, liveNow],
  )
  const note = useCallback((gain: number) => desk.note(gain), [desk])
  return { control, frameAt, pieceFrameAt, note, screen, sync }
}
