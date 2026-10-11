import { useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import type { ZonePlan } from '@kieranklaassen/live-mix/dsp'

import type { LiveEngine, ZoneInstrument } from '@/audio/live-engine'
import {
  ZONE_BUDGET_BYTES,
  ZONE_INSTRUMENT,
  budgetLine,
  instrumentBytes,
  instrumentMap,
  instrumentSamples,
  megabytes,
  playedInstrument,
  soundsThatDiffer,
  type MadeInstrument,
  type MadeInstrumentRef,
} from '@/audio/made-instruments'

// The made instrument under the keys: the piece names one (`INSTRUMENT_META`),
// this finds it in the library, reads its take and hands its zones and sounds
// to the engine, which gives them to the Zone Sampler. Where the piece keeps
// edits of its own for the instrument's sounds, the sounds are cut and faded
// by those and not by the library's (`playedInstrument`).
//
//   piece: { id, name, edits? } ──→ library: recipe ──→ take: audio ──→ engine ──→ Zone Sampler
//
// Any link of that can be missing: the instrument was made on another
// machine and the piece came without it, it was deleted here, its take is
// gone. The piece opens all the same. The keys then play the Zone Sampler's
// own tones, and `missing` says which instrument is not here and why.

/** What the page shows of the made instrument a piece plays. */
export interface MadeInstrumentState {
  /** The instrument the piece names; null where it plays none. */
  named: MadeInstrumentRef | null
  /** It is in the library here (its sounds may still be missing): the instrument as this piece plays it. */
  instrument: MadeInstrument | null
  /** The piece keeps edits of its own for the instrument's sounds, in place of the library's. */
  own: boolean
  /** How many of its sounds play otherwise in this piece than the library's instrument has them. */
  differs: number
  /** Why it does not play here, in a sentence; null while it plays, or none is named. */
  missing: string | null
  /** Sample memory it uses in the device, and the device's budget, in bytes. */
  usedBytes: number
  budgetBytes: number
  /** What was left out to make it fit the budget, in a sentence; null when it loaded whole. */
  thinned: string | null
}

export const NO_MADE_INSTRUMENT: MadeInstrumentState = {
  named: null,
  instrument: null,
  own: false,
  differs: 0,
  missing: null,
  usedBytes: 0,
  budgetBytes: ZONE_BUDGET_BYTES,
  thinned: null,
}

/** What the keys play in its place, said the same everywhere. */
export const STAND_IN_TONES = 'The keys play the Zone Sampler\'s own three tones in its place.'

export function notInLibrary(name: string): string {
  return `“${name}” is not in this library: it was made on another machine and this piece came without it, or it was deleted here. ${STAND_IN_TONES}`
}

export function recordingGone(name: string): string {
  return `The recording that holds the sounds of “${name}” is not in this browser. ${STAND_IN_TONES}`
}

const THINNED: Record<string, string> = {
  mono: 'stereo was folded to mono',
  'round-robin': 'one take of each round robin was kept',
  velocity: 'one velocity layer was kept',
  keys: 'every other sampled key was left out',
}

/** What a load left out to fit the memory budget, in plain words; null when nothing was. */
export function thinnedLine(plan: ZonePlan | null): string | null {
  if (!plan || !plan.ok || plan.thinned.length === 0) return null
  const steps = plan.thinned.map((step) => THINNED[step.step] ?? step.step)
  return `To fit ${megabytes(plan.budgetBytes)} of sample memory, ${steps.join(', ')}.`
}

/** Two readings of an instrument that the device would play alike: all but when it was last edited. */
function playsTheSame(one: MadeInstrument, other: MadeInstrument): boolean {
  const { editedAt: _one, ...first } = one
  const { editedAt: _other, ...second } = other
  return JSON.stringify(first) === JSON.stringify(second)
}

interface UseMadeInstrumentOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  /** Changes whenever the engine's graph has caught up with the arrangement. */
  rendered: unknown
  /** What the keys play, by registry id. */
  instrumentId: string
  /** The made instrument the piece names. */
  named: MadeInstrumentRef | null
  /** The library's made instruments. */
  instruments: readonly MadeInstrument[]
  /** The audio of a take; null when this browser does not have it. */
  takeAudio: (sampleId: number) => Promise<PlanarAudio | null>
}

export function useMadeInstrument({ engineRef, started, rendered, instrumentId, named, instruments, takeAudio }: UseMadeInstrumentOptions): MadeInstrumentState {
  const [state, setState] = useState<MadeInstrumentState>(NO_MADE_INSTRUMENT)
  const takeAudioRef = useRef(takeAudio)
  takeAudioRef.current = takeAudio
  const kept = named ? (instruments.find((one) => one.id === named.id) ?? null) : null
  // As the piece plays it. The same object while it plays the same, though the library's instrument was
  // written again under a piece that keeps its own edits (a save to the instrument is one): a load fades
  // what is sounding, so the same sounds are not read and handed over again.
  const played = useRef<MadeInstrument | null>(null)
  const instrument = useMemo(() => {
    const next = kept && named ? playedInstrument(kept, named) : null
    const before = played.current
    if (next && before && next !== before && playsTheSame(next, before)) return before
    played.current = next
    return next
  }, [kept, named])
  // What was last handed to each engine, so the same instrument is not read and loaded again for nothing.
  const handed = useRef<{ engine: LiveEngine; instrument: MadeInstrument; zones: ZoneInstrument } | null>(null)

  useEffect(() => {
    const engine = started ? engineRef.current : null
    if (!engine) return
    if (!named || instrumentId !== ZONE_INSTRUMENT) {
      handed.current = null
      if (engine.zoneInstrument) engine.setZoneInstrument(null)
      setState(NO_MADE_INSTRUMENT)
      return
    }
    const own = named.edits !== undefined
    const base = { named, instrument, own, differs: kept && instrument ? soundsThatDiffer(instrument, kept) : 0, usedBytes: 0, budgetBytes: ZONE_BUDGET_BYTES, thinned: null }
    if (!instrument) {
      handed.current = null
      engine.setZoneInstrument({ id: named.id, load: null })
      setState({ ...base, missing: notInLibrary(named.name) })
      return
    }
    const landed = (plan: ZonePlan | null) => {
      if (plan && !plan.ok) {
        setState({ ...base, usedBytes: plan.bytes, budgetBytes: plan.budgetBytes, missing: `“${instrument.name}” does not fit: ${plan.reason}. ${STAND_IN_TONES}` })
        return
      }
      setState({
        ...base,
        missing: null,
        usedBytes: plan?.bytes ?? instrumentBytes(instrument.sounds),
        budgetBytes: plan?.budgetBytes ?? ZONE_BUDGET_BYTES,
        thinned: thinnedLine(plan),
      })
    }
    // The same instrument on the same engine: a Zone Sampler that has just come onto the track is handed it again.
    const before = handed.current
    if (before && before.engine === engine && before.instrument === instrument) {
      landed(engine.setZoneInstrument(before.zones))
      return
    }
    let stale = false
    void takeAudioRef
      .current(instrument.take)
      .catch(() => null)
      .then((audio) => {
        if (stale || engineRef.current !== engine) return
        if (!audio) {
          handed.current = null
          engine.setZoneInstrument({ id: instrument.id, load: null })
          setState({ ...base, missing: recordingGone(instrument.name) })
          return
        }
        const zones: ZoneInstrument = { id: instrument.id, load: { map: instrumentMap(instrument), samples: instrumentSamples(instrument, audio) } }
        handed.current = { engine, instrument, zones }
        landed(engine.setZoneInstrument(zones))
      })
    return () => {
      stale = true
    }
  }, [engineRef, started, rendered, instrumentId, named, kept, instrument])

  return state
}

/** The line under the instrument: its name and how much of the memory budget it uses, or why it is not here. */
export function madeInstrumentLine(state: MadeInstrumentState): string | null {
  if (!state.named) return null
  if (state.missing) return state.missing
  return `${state.named.name}: ${budgetLine(state.usedBytes, state.budgetBytes)} of sample memory.${state.thinned ? ` ${state.thinned}` : ''}${state.own ? ` ${ownEditsLine(state.differs)}` : ''}`
}

/** What is said of a piece that keeps its own edits of its instrument's sounds, and how far they are from the library's. */
export function ownEditsLine(differs: number): string {
  if (differs === 0) return 'This piece keeps its own edits of its sounds; they are the same as the instrument\'s in your library.'
  return `This piece keeps its own edits of its sounds: ${differs} ${differs === 1 ? 'plays' : 'play'} otherwise here than in your library.`
}
