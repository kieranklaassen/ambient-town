// What the cells that choose a tuning are given: the piece's, that of the
// Keys' instrument alone, and that of the painted sound whose chain shows
// (docs/tuning.md). Each hears a tuning on what it would tune.

import { capturePatchDevice, type PatchDevice } from '@kieranklaassen/live-mix'
import { isKeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { isNativeDeviceId } from '@kieranklaassen/live-mix/native'

import type { LiveEngine } from '@/audio/live-engine'
import type { MadeSound } from '@/audio/made-sounds'
import { KEYS_TUNED, instrumentOfSound, soundTuned, tunesInstrument, tunesSound, type OwnTuning, type OwnTunings } from '@/audio/own-tuning'
import type { ScaleLock } from '@/audio/play-tools'
import { hearsTunings, tuningHeardId, type TuningPhraseAsk } from '@/audio/tuning-phrase'

import type { ActiveSound } from './device-strip'
import type { TuningChoice, TuningHearing, TuningPick } from './tuning-picker'
import type { Factory } from './use-factory'

interface TuningChoicesInput {
  /** The piece's tuning, the root it was given (null: its key's), and what has one of its own. */
  tuning: TuningPick['tuning']
  tuningRoot: number | null
  own: OwnTunings
  scale: ScaleLock
  /** Null until audio has started: nothing can be heard then. */
  live: LiveEngine | null
  instrumentId: string
  instrumentName: string
  sound: ActiveSound | null
  /** The recipe of a sound made in the app. */
  made: (sampleId: number) => MadeSound | undefined
  factory: Pick<Factory, 'preview' | 'previewTuning' | 'warmTuning'>
  setTuning: (next: TuningPick) => void
  setOwnTuning: (holder: string, own: OwnTuning | null) => void
}

export interface TuningChoices {
  piece: TuningChoice
  keys: TuningChoice
  /** Null while no sound's chain can show. */
  sound: TuningChoice | null
  /** Plays a phrase beside the piece on what is named, as the pickers do, and says what it is heard on: the plain tone where that is asked for, or where a tuning does not show on the instrument. */
  hear: (ask: TuningPhraseAsk, on: 'plain' | 'keys' | number) => 'plain' | 'instrument'
}

const pickOf = (own: OwnTuning | undefined): TuningPick | null => (own ? { tuning: own.tuning, root: own.root ?? null } : null)
const ownOf = (pick: TuningPick | null): OwnTuning | null => pick && { tuning: pick.tuning, ...(pick.root === null ? {} : { root: pick.root }) }

export function tuningChoices({
  tuning,
  tuningRoot,
  own,
  scale,
  live,
  instrumentId,
  instrumentName,
  sound,
  made,
  factory,
  setTuning,
  setOwnTuning,
}: TuningChoicesInput): TuningChoices {
  const piece = { tuning, root: tuningRoot ?? scale.root }
  /** Hearing on `device`, which is read as a phrase is asked for: its knobs may have been turned since. */
  const hearingOn = (name: string, device: (() => PatchDevice | undefined) | null): TuningHearing | null =>
    live && {
      on: device ? name : null,
      playingId: factory.preview.previewingId,
      renderingId: factory.preview.renderingId,
      play: (ask, plain) => factory.previewTuning(tuningHeardId(ask, plain), ask, plain ? null : (device?.() ?? null)),
      warm: (ask, plain) => factory.warmTuning(tuningHeardId(ask, plain), ask, plain ? null : (device?.() ?? null)),
      stop: factory.preview.stop,
    }
  const hosted = isNativeDeviceId(instrumentId)
  const keysDevice = live && hearsTunings(instrumentId, hosted) ? () => capturePatchDevice(live.synth.device) : null

  /** The instrument of a painted sound, where a tuning can be heard on it. */
  const soundDevice = (sampleId: number): (() => PatchDevice) | null => {
    const instrument = instrumentOfSound(sampleId, made(sampleId))
    return instrument && hearsTunings(instrument.deviceId, false) ? () => instrument : null
  }

  const soundChoice = (): TuningChoice | null => {
    if (!sound) return null
    const recipe = made(sound.sampleId)
    const device = soundDevice(sound.sampleId)
    const holder = soundTuned(sound.sampleId)
    const madeIn = recipe?.patch.tuning
    return {
      of: sound.name,
      picked: pickOf(own[holder]),
      piece,
      scale,
      tunes: tunesSound(sound.sampleId, recipe),
      madeIn: isKeyTuningId(madeIn) ? madeIn : undefined,
      onPick: (next) => setOwnTuning(holder, ownOf(next)),
      hearing: hearingOn(sound.name, device),
    }
  }

  return {
    piece: {
      of: null,
      picked: { tuning, root: tuningRoot },
      piece,
      scale,
      onPick: (next) => next && setTuning(next),
      hearing: hearingOn(instrumentName, keysDevice),
    },
    keys: {
      of: instrumentName,
      picked: pickOf(own[KEYS_TUNED]),
      piece,
      scale,
      tunes: tunesInstrument(instrumentId, hosted),
      fromPreset: own[KEYS_TUNED]?.preset === true,
      onPick: (next) => setOwnTuning(KEYS_TUNED, ownOf(next)),
      hearing: hearingOn(instrumentName, keysDevice),
    },
    sound: soundChoice(),
    hear: (ask, on) => {
      const device = on === 'plain' ? null : on === 'keys' ? keysDevice : soundDevice(on)
      hearingOn('', device)?.play(ask, device === null)
      return device ? 'instrument' : 'plain'
    },
  }
}
