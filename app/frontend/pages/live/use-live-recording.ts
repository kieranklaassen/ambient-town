import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio, WaveformPeaks } from '@kieranklaassen/live-mix'

import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import { loopToSec, pieceSecOf } from '@/audio/loop-brace'
import type {
  LoopRecorder,
  RecordedLayer,
  RecordingProgress,
  StandInPlace,
} from '@/audio/loop-recorder'
import { compactTake, type TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeName, takeUrl } from '@/audio/takes'
import type { Arrangement } from './arrangement'
import { layerFadeOps } from './layer-fade'
import { regionToClip } from './regions-to-clips'
import { TAKE_ROWS, takeRow } from './take-rows'
import { createSampleRegion, type SampleRegion } from './timeline-model'
import type { TransportState } from './transport'

/**
 * Where a recording stands: `arming` while the input is opened and the
 * recorder made, `finishing` while the last of a take arrives.
 */
export type RecordingState = 'idle' | 'arming' | 'recording' | 'finishing'

/**
 * What a press on Record ran into: `input` is no live input to record from,
 * the one thing the Input tab can do something about; `start` is a take that
 * never got going; `take` is one that started and was cut short.
 */
export type RecordFault = 'input' | 'start' | 'take'

/** A take as the field draws it before it is a stroke: still growing, or about to land. */
export interface RecordingStroke {
  /** Which pass of the loop it belongs to; one stroke per pass. */
  pass: number
  sampleId: number
  name: string
  colour: number
  row: number
  rows: number
  startSec: number
  durationSec: number
  peaks: WaveformPeaks | null
  /** Recorded and on its way onto the field; false while it is still being played. */
  landing: boolean
}

/**
 * How long Record waits for a loop that Play has asked for and that has not
 * started: in a Link session Play asks the session for its place in the bar
 * first, which takes the plug-in host a moment to answer.
 */
export const LOOP_START_WAIT_MS = 3000
const LOOP_START_POLL_MS = 10

/** A layer shorter than this is a slip of the record button, not a take. */
export const MIN_TAKE_SEC = 0.05
/** A layer that never gets louder than this (−60 dB) had nothing played into it. */
export const SILENT_TAKE_PEAK = 0.001

/**
 * How a take's stroke sounds where it lies: the level and place its clip
 * names at this depth of the field. Its stand-in is played with the same.
 */
export function takePlace(stroke: SampleRegion, depth: number): StandInPlace {
  const { gainDb, pan, lowpassHz, spaceDb } = regionToClip(stroke, stroke, depth)
  return { gainDb, pan, lowpassHz, spaceDb }
}

/** The loudest sample of a take, either side. */
export function takePeak(audio: PlanarAudio): number {
  let peak = 0
  for (const channel of audio.channels) {
    for (let index = 0; index < channel.length; index += 1) {
      const value = Math.abs(channel[index]!)
      if (value > peak) peak = value
    }
  }
  return peak
}

/** Whether a recorded layer is kept: long enough to be meant, and with something in it. */
export function worthKeeping(durationSec: number, audio: PlanarAudio): boolean {
  return durationSec >= MIN_TAKE_SEC && takePeak(audio) >= SILENT_TAKE_PEAK
}

interface UseLiveRecordingOptions {
  engineRef: RefObject<LiveEngine | null>
  arrangement: Arrangement
  /** Makes sure there is a live input to record; false when there is none to be had. */
  ensureInput: () => Promise<boolean>
  /** What to say when there is none: why, and what to do about it. Left out, the Input tab is pointed at. */
  inputRefusal?: () => string
  /** How far takes are moved earlier, read when a recording starts. */
  latencySec: () => number
  /** How many dB the layers already laid down by a recording drop when its next one lands; 0 leaves them. */
  layerFadeDb: () => number
  transportRef: RefObject<TransportState>
  changeTransport: (next: TransportState) => void
  /**
   * Play was pressed and the loop is still to start: a Link session is being
   * asked where in its bar it is. Record waits for that. Left out, Play
   * starts the loop at once.
   */
  loopStarting?: () => boolean
  /** Every take id in use, and a promise that the stored ones are among them. */
  takeIds: RefObject<Set<number>>
  takesReady: () => Promise<void>
  colourSample: (sampleId: number) => number
  ensureSound: (sampleId: number, name: string, url: string) => void
  /** A take has been recorded and decoded: list it, keep it, show its waveform. */
  onTake: (summary: TakeSummary, audio: PlanarAudio, loaded: LoadedSample) => void
  /**
   * Whether this station is a remote, read as a layer lands. The piece on a remote's field is the
   * main station's, which cannot play a take of this browser: the take is kept and no stroke is laid.
   */
  remote?: () => boolean
}

/**
 * Recording the live input onto the field. Record starts the loop if it is
 * not running; what is played is drawn where the playhead is and lands as a
 * stroke of its own sound, a take. Each time the loop comes round the take is
 * laid down and the next one starts on the rows below, played over the last:
 * a looper, painted. With a layer fade set, each layer that lands turns down
 * the ones the same recording laid down before it, as a tape loop wears.
 */
export function useLiveRecording(options: UseLiveRecordingOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const [state, setState] = useState<RecordingState>('idle')
  const stateRef = useRef(state)
  const [strokes, setStrokes] = useState<readonly RecordingStroke[]>([])
  const [error, setError] = useState<string | null>(null)
  const [fault, setFault] = useState<RecordFault | null>(null)
  const faultRef = useRef<RecordFault | null>(null)
  const looperRef = useRef<LoopRecorder | null>(null)
  // The take each pass is recorded into, from its first sound to its landing.
  const passesRef = useRef(new Map<number, RecordingStroke>())
  // The takes this recording has laid down so far: the layers a fade lowers.
  const layersRef = useRef(new Set<number>())
  // Counts the sessions this page has held: a layer recorded in one does not land in the next.
  const sessionRef = useRef(0)

  const move = useCallback((next: RecordingState) => {
    stateRef.current = next
    setState(next)
  }, [])

  const clearError = useCallback(() => {
    faultRef.current = null
    setError(null)
    setFault(null)
  }, [])

  /** Lets go of an input that would not open and of nothing else: the input coming on does not unsay a take that went wrong. */
  const clearInputFault = useCallback(() => {
    if (faultRef.current === 'input') clearError()
  }, [clearError])

  /** Says why a press on Record did not record, and what it ran into. */
  const fail = useCallback((message: string, from: RecordFault) => {
    faultRef.current = from
    setError(message)
    setFault(from)
  }, [])

  const show = useCallback(() => {
    setStrokes([...passesRef.current.values()])
  }, [])

  /** Gives a pass its take: the next number, a colour, and the first free rows for the rest of the loop. */
  const begin = useCallback((pass: number, startSec: number): RecordingStroke => {
    const { arrangement, takeIds, colourSample } = optionsRef.current
    const sampleId = nextTakeSampleId(takeIds.current)
    takeIds.current.add(sampleId)
    // Layers on their way to the field hold their rows too.
    const taken = [...arrangement.strokes, ...passesRef.current.values()]
    const stroke: RecordingStroke = {
      pass,
      sampleId,
      name: takeName(sampleId),
      colour: colourSample(sampleId),
      row: takeRow(taken, startSec, loopToSec() - startSec),
      rows: TAKE_ROWS,
      startSec,
      durationSec: 0,
      peaks: null,
      landing: false,
    }
    passesRef.current.set(pass, stroke)
    return stroke
  }, [])

  const onProgress = useCallback(
    (progress: RecordingProgress | null) => {
      if (!progress) {
        // The recording is over: what is left is landing, or was dropped.
        for (const [pass, stroke] of passesRef.current) {
          if (stroke.landing) continue
          passesRef.current.delete(pass)
          // No layer came of it: its number goes back, as a dropped layer's does.
          optionsRef.current.takeIds.current.delete(stroke.sampleId)
        }
        show()
        return
      }
      const known = passesRef.current.get(progress.pass)
      const stroke = known && !known.landing ? known : begin(progress.pass, progress.startSec)
      passesRef.current.set(progress.pass, {
        ...stroke,
        startSec: progress.startSec,
        durationSec: progress.durationSec,
        peaks: progress.peaks,
      })
      show()
    },
    [begin, show],
  )

  /** Makes a recorded layer a sound and lays its stroke on the field, behind its stand-in when it has one. */
  const land = useCallback(
    async ({ layer, audio, bridge }: RecordedLayer) => {
      const { engineRef, arrangement, ensureSound, onTake } = optionsRef.current
      const engine = engineRef.current
      const known = passesRef.current.get(layer.pass)
      const stroke = known && !known.landing ? known : begin(layer.pass, layer.startSec)
      const drop = () => {
        bridge?.stop()
        if (passesRef.current.get(layer.pass)?.sampleId === stroke.sampleId) {
          passesRef.current.delete(layer.pass)
        }
        // Its number goes back, so the takes that are kept count up without gaps.
        optionsRef.current.takeIds.current.delete(stroke.sampleId)
        show()
      }
      // A layer that starts past the end has nowhere to go: the piece was made shorter under it.
      // (The end is the loop's that plays: under a loop brace a take runs to the brace's end, where it comes round.)
      const room = loopToSec() - layer.startSec
      if (!engine || room < MIN_TAKE_SEC || !worthKeeping(layer.durationSec, audio)) {
        drop()
        return
      }
      const { sampleId, name } = stroke
      // The recording is over while its last layer is still on its way here, so New and Open go through then.
      const session = sessionRef.current
      const left = () => sessionRef.current !== session
      // A layer a tempo change moved lands on another stretch of the loop than
      // the one its stroke was drawn on: its line is found again there, so it
      // does not share one with a stroke it now overlaps.
      const row =
        layer.startSec === stroke.startSec
          ? stroke.row
          : takeRow(
              [...arrangement.strokes, ...passesRef.current.values()].filter((laid) => laid !== stroke),
              layer.startSec,
              Math.min(layer.durationSec, room),
            )
      passesRef.current.set(layer.pass, {
        ...stroke,
        row,
        startSec: layer.startSec,
        durationSec: layer.durationSec,
        landing: true,
      })
      show()
      // Whether there is a take of this number yet: one that was made keeps it, laid down or not.
      let made = false
      try {
        // The engine holds the take as it is stored: see Keep, which says why.
        const kept = compactTake(audio)
        const loaded = await engine.adoptSample(sampleId, kept)
        if (left()) {
          // No take is made for the session that left, as Keep makes none, and nothing is laid on the one that came.
          bridge?.stop()
          optionsRef.current.takeIds.current.delete(sampleId)
          return
        }
        made = true
        onTake(
          {
            id: sampleId,
            name,
            durationSec: loaded.durationSec,
            channelCount: kept.channels.length,
            sampleRate: kept.sampleRate,
            createdAt: Date.now(),
          },
          kept,
          loaded,
        )
        // Control mode was chosen while the layer was on its way: the take is on the list, and the field is not this station's to lay it on.
        if (optionsRef.current.remote?.()) {
          bridge?.stop()
          return
        }
        ensureSound(sampleId, name, takeUrl(sampleId))
        const region = createSampleRegion({
          sampleId,
          name,
          url: takeUrl(sampleId),
          startSec: layer.startSec,
          durationSec: Math.min(layer.durationSec, room),
          sourceDurationSec: loaded.durationSec,
          row,
          rows: stroke.rows,
          fixedLength: true,
        })
        if (bridge) {
          // A stroke laid down after its start has passed is silent until the
          // loop next brings it round: the stand-in plays this repetition,
          // through the take's own track and from the stroke's place.
          await engine.whenRendered()
          // The take's track was in the piece that left: the stand-in has nowhere to play in the one that came.
          if (!left()) {
            await engine.standInFor(
              sampleId,
              bridge,
              layer.durationSec,
              takePlace(region, arrangement.snapshot.depth),
            )
          }
        }
        if (left()) {
          // The take is made, and listed: its stroke was for the session that left.
          bridge?.stop()
          return
        }
        // The stand-in took a moment, and Control mode may have been chosen in it.
        if (optionsRef.current.remote?.()) {
          bridge?.stop()
          return
        }
        // One step: the new layer on the field, and the ones under it a little further off.
        const fade = layerFadeOps(arrangement, layersRef.current, optionsRef.current.layerFadeDb())
        arrangement.commit([...arrangement.strokes, region], 'Record take', fade)
        layersRef.current.add(sampleId)
        if (bridge) {
          await engine.whenRendered()
          engine.takeLaid(sampleId, region.id)
        }
      } catch (failure) {
        bridge?.stop()
        // Nothing was made of it: its number goes back, as a dropped layer's does.
        if (!made) optionsRef.current.takeIds.current.delete(sampleId)
        // What went wrong with a layer of the session that left is not said on the one that came: the layer is dropped either way.
        if (!left()) fail(failure instanceof Error ? failure.message : String(failure), 'take')
      } finally {
        if (passesRef.current.get(layer.pass)?.sampleId === sampleId) {
          passesRef.current.delete(layer.pass)
        }
        show()
      }
    },
    [begin, fail, show],
  )

  /**
   * Where the layer a pass is recording will sound: on the rows its stroke is
   * being drawn on, which it is given here if it has none yet.
   */
  const placeOf = useCallback((pass: number, startSec: number): StandInPlace => {
    const { arrangement } = optionsRef.current
    const known = passesRef.current.get(pass)
    const stroke = known && !known.landing ? known : begin(pass, startSec)
    const region = createSampleRegion({
      sampleId: stroke.sampleId,
      name: stroke.name,
      url: takeUrl(stroke.sampleId),
      startSec: stroke.startSec,
      durationSec: Math.max(0, loopToSec() - stroke.startSec),
      sourceDurationSec: Math.max(0, loopToSec() - stroke.startSec),
      row: stroke.row,
      rows: stroke.rows,
      fixedLength: true,
    })
    return takePlace(region, arrangement.snapshot.depth)
  }, [begin])

  // The recorder is made once and keeps the handlers it was given, so they
  // reach the current ones through refs.
  const handlersRef = useRef({ onProgress, land, placeOf })
  handlersRef.current = { onProgress, land, placeOf }

  const start = useCallback(async () => {
    const { engineRef, ensureInput, takesReady, transportRef, changeTransport } = optionsRef.current
    if (stateRef.current !== 'idle') return
    if (!engineRef.current) {
      fail('Audio has not started yet.', 'start')
      return
    }
    move('arming')
    clearError()
    // Until the input is open, whatever goes wrong is the input's, and the
    // Input tab is where to go about it; after that it is a take that did
    // not get going.
    let from: RecordFault = 'input'
    try {
      if (!(await ensureInput())) {
        fail(
          optionsRef.current.inputRefusal?.() ?? 'The live input could not be opened. The Input tab says why.',
          'input',
        )
        move('idle')
        return
      }
      from = 'start'
      await takesReady()
      const engine = engineRef.current
      if (!engine) {
        move('idle')
        return
      }
      // The recorder counts with the transport, from the start of the loop that plays. Under a loop brace that is
      // the brace's start (`audio/loop-brace.ts`): every time it says is put on the piece's timeline here, where
      // it comes onto the field, and everything this hook does with one is a time of the timeline.
      const looper = await engine.loopRecorder({
        latencySec: () => optionsRef.current.latencySec(),
        onLayer: (recorded) => void handlersRef.current.land({ ...recorded, layer: { ...recorded.layer, startSec: pieceSecOf(recorded.layer.startSec) } }),
        onProgress: (progress) => handlersRef.current.onProgress(progress && { ...progress, startSec: pieceSecOf(progress.startSec) }),
        placeOf: (pass, startSec) => handlersRef.current.placeOf(pass, pieceSecOf(startSec)),
        onEnd: (failure) => {
          // The capture ended of itself: the take it was recording was cut short.
          if (failure) fail(failure.message, 'take')
          stateRef.current = 'idle'
          setState('idle')
        },
      })
      looperRef.current = looper
      layersRef.current = new Set()
      // Record runs the loop: from where it is paused, or from the top.
      if (transportRef.current !== 'playing') changeTransport('playing')
      // At the end of a piece that does not loop the transport ends as it is
      // started. Nobody stopped it, so Record says why nothing is recorded.
      if (transportRef.current !== 'playing') {
        throw new Error('Recording could not start: the loop is not running.')
      }
      // In a Link session the loop starts a moment after Play: the take starts with it.
      const giveUpAt = performance.now() + LOOP_START_WAIT_MS
      while (!looper.start()) {
        // Stopped again while it waited: that was the person's doing, and is no failure.
        if (transportRef.current !== 'playing') {
          move('idle')
          return
        }
        if (!optionsRef.current.loopStarting?.() || performance.now() >= giveUpAt) {
          throw new Error('Recording could not start: the loop is not running.')
        }
        await new Promise((resolve) => setTimeout(resolve, LOOP_START_POLL_MS))
      }
      move('recording')
    } catch (failure) {
      fail(failure instanceof Error ? failure.message : String(failure), from)
      move('idle')
    }
  }, [clearError, fail, move])

  /**
   * The session was replaced (New, or a saved one opened): a layer still on
   * its way to the field belonged to the one that left, and is not laid. Its
   * stroke goes at once, so the piece that came is not drawn with it.
   */
  const clear = useCallback(() => {
    sessionRef.current += 1
    passesRef.current.clear()
    setStrokes([])
  }, [])

  /** Ends the take here. The loop plays on, with the take in it. */
  const stop = useCallback(async () => {
    if (stateRef.current !== 'recording') return
    move('finishing')
    await looperRef.current?.stop()
  }, [move])

  const toggle = useCallback(() => {
    if (stateRef.current === 'recording') void stop()
    else void start()
  }, [start, stop])

  /**
   * The engine is going and the page stays (it was switched off): the recorder goes down with it and
   * never says it ended, so Record is let go of here. The layer in hand is lost with its recorder; one
   * already landing fails where it stands and says so. An engine built later records with its own.
   */
  const engineGone = useCallback(() => {
    looperRef.current = null
    for (const [pass, stroke] of passesRef.current) {
      if (stroke.landing) continue
      passesRef.current.delete(pass)
      // No layer came of it: its number goes back, as a dropped layer's does.
      optionsRef.current.takeIds.current.delete(stroke.sampleId)
    }
    show()
    if (stateRef.current !== 'idle') move('idle')
  }, [move, show])

  // The recorder goes down with the engine; nothing here outlives the page.
  useEffect(
    () => () => {
      looperRef.current = null
      passesRef.current.clear()
    },
    [],
  )

  return { state, strokes, error, fault, toggle, start, stop, clear, engineGone, clearError, clearInputFault }
}

export type LiveRecording = ReturnType<typeof useLiveRecording>
