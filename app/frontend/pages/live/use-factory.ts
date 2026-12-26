import { useCallback, useRef, useState, useSyncExternalStore, type RefObject } from 'react'

import type { Author, PatchDevice, PlanarAudio } from '@kieranklaassen/live-mix'
import { CHAIN_PREVIEW_INPUT_SECONDS, SAMPLE_DEVICE_IDS } from '@kieranklaassen/live-mix/dsp'

import { MASTER_LIMITER, MASTER_REVERB_DEVICE } from '@/audio/arrangement-score'
import { patchStamp, planarFromSample, type ChainPatch, type PresetPatch } from '@/audio/factory'
import type { EffectChannel, LiveEngine } from '@/audio/live-engine'
import { renderJobKey, runRenderJob, type JobAudio, type RenderJob } from '@/audio/render-jobs'
import type { Renders } from '@/audio/renders'
import type { TuningPhraseAsk } from '@/audio/tuning-phrase'
import type { Urgency } from '@/audio/warmer'
import type { ActiveSound, DeviceChannel } from './device-strip'
import { useFactoryPreview, type FactoryPreview, type PreviewRequest } from './use-factory-preview'
import { useRenderCount } from './use-render-count'

interface UseFactoryOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started: the ref holds an engine. */
  started: boolean
  /** The channel shown in the device strip: where a chain goes. */
  channel: DeviceChannel
  onChannelChange: (channel: DeviceChannel) => void
  /** The sound the Sound channel edits. */
  sound: ActiveSound | null
  /** A chain is going onto a sound: give it its track in the arrangement if it has none. */
  onSoundNeeded: (sound: ActiveSound) => void
  /** The brush: what a sample instrument plays, in a preview as in the session. */
  brushSampleId: number | null
  /** An instrument is loading: a preset waits its turn, as a pick in the instrument list does. */
  instrumentBusy: boolean
  /** The instrument a preset is loading. What it returns is called once that load has landed or failed. */
  onInstrumentLoading: (deviceId: string) => () => void
  /** A preset landed. */
  onPresetLoaded: () => void
  /** A preview is about to sound: the sample audition stops. */
  onPreviewStart: () => void
  /** Where previews are rendered and kept (workers, and what earlier visits rendered); left out, they render on the page. */
  renders?: () => Renders | null
  /** What tells a sound's audio from any other, when its recipe can: a preview on it is then kept between visits. */
  audioKey?: (sampleId: number) => string | null
}

export interface Factory {
  preview: FactoryPreview
  /** The preset last loaded, while its instrument and effects are still the ones on the channel. */
  presetId: string | null
  presetLoadingId: string | null
  /** The chain last loaded onto the channel shown, while its effects are still the ones there. */
  chainId: string | null
  /** The chain on each channel now (on Sound, that of the sound in hand), where one was loaded and is still there. */
  chainsOn: Readonly<Partial<Record<DeviceChannel, string>>>
  chainLoadingId: string | null
  error: string | null
  /** `author` is who loads it when that is not the person at the screen (an agent). */
  loadPreset: (preset: PresetPatch, author?: Author) => Promise<void>
  /**
   * Onto the channel shown, unless `target` names another (an agent loads onto a channel without showing it).
   * False when the load did not start: another chain is still loading, or there is no engine or no sound to load onto.
   */
  loadChain: (chain: ChainPatch, target?: ChainTarget, author?: Author) => Promise<boolean>
  /**
   * Adds one effect after the effects of the channel shown, unless `target`
   * names another: Return or a double-click on a row of the Effects tab. On
   * the master it goes in front of the limiter. True once it is there.
   */
  addEffect: (effect: PatchDevice, target?: ChainTarget) => Promise<boolean>
  /** The effects on each channel now (on Sound, that of the sound in hand), by registry id in signal order. */
  effectsOn: Readonly<Record<DeviceChannel, readonly string[]>>
  previewPreset: (preset: PresetPatch) => void
  previewChain: (chain: ChainPatch) => void
  /** Has a preset's or a chain's preview ready before Play is pressed (see `FactoryPreview.warm`). */
  warmPreset: (preset: PresetPatch, urgency: Exclude<Urgency, 'now'>) => void
  warmChain: (chain: ChainPatch, urgency: Exclude<Urgency, 'now'>) => void
  /** Plays a chord or a scale in a tuning beside the piece, on an instrument or, with none, on the plain tone. */
  previewTuning: (id: string, ask: TuningPhraseAsk, instrument: PatchDevice | null) => void
  /** Has one ready before it is asked for. */
  warmTuning: (id: string, ask: TuningPhraseAsk, instrument: PatchDevice | null) => void
  /** The instrument was picked by hand: no preset is the loaded one any more. */
  clearPreset: () => void
}

/** Where a chain goes: a channel, and for the Sound channel the sound. */
export interface ChainTarget {
  channel: DeviceChannel
  sound: ActiveSound | null
}

/** A patch that was loaded, with the effects it put there: what a row's mark is checked against. */
interface Loaded {
  id: string
  effects: string
  /** A preset's instrument. */
  instrument?: string
  /**
   * The devices its load left on the channel, each by the id the piece knows
   * it by. Most of the packs' chains are made of the same effects as some
   * other chain, and many presets of one instrument are too: the effects
   * alone would take one for the other.
   */
  devices?: string
}

/** The channel a chain was loaded onto, for remembering which one it has. */
export function chainTargetKey(channel: DeviceChannel, sound: ActiveSound | null): string {
  return channel === 'sound' ? `sound:${sound?.sampleId ?? 'none'}` : channel
}

/**
 * What stands between the ids in one string of them. A plug-in's id has its
 * name in it, and a name has spaces ("Far Room"): no id has a line break.
 */
const BETWEEN_IDS = '\n'

/**
 * The effects on a channel as one string of registry ids, re-read when the
 * chain changes: by hand in the device strip, by a load, or by an undo. With
 * `own`, of the ids the piece knows each device by (`effectDeviceIds`).
 */
function useEffectIds(
  live: LiveEngine | null,
  channel: EffectChannel,
  sampleId: number | null,
  own = false,
): string {
  // A sound's track comes and goes with the arrangement; listen to the one there now.
  const rendered = useRenderCount(live)
  const subscribe = useCallback(
    (listener: () => void) => live?.effectHost(channel, sampleId)?.host.onChange(listener) ?? (() => {}),
    // `rendered` stands for the engine's graph, which the ref does not show React.
    [live, channel, sampleId, rendered],
  )
  const read = useCallback(
    () => (own ? live?.effectDeviceIds(channel, sampleId) : live?.effectIds(channel, sampleId))?.join(BETWEEN_IDS) ?? '',
    [live, channel, sampleId, own],
  )
  return useSyncExternalStore(subscribe, read, read)
}

/** The ids such a string holds; none for a channel with no effects. */
function idsOf(effects: string): readonly string[] {
  return effects === '' ? [] : effects.split(BETWEEN_IDS)
}

function effectIdsOf(patch: { effects: readonly { deviceId: string }[] }): string {
  return patch.effects.map((effect) => effect.deviceId).join(BETWEEN_IDS)
}

/**
 * Whether a channel's effects are the ones a chain put there. On the Master
 * the piece's plate stays in front of a chain while it is the first effect
 * there (`masterChainPinned`), and its limiter stays, last, after a chain
 * that brings none of its own (`chainOps`): there the chain is what stands
 * between them. Which devices those are is told apart by their own ids
 * (`Loaded.devices`).
 */
function chainIsOn(channel: DeviceChannel, chain: Loaded, effects: string): boolean {
  if (chain.effects === effects) return true
  if (channel !== 'master') return false
  const own = idsOf(chain.effects)
  const after = own.includes(MASTER_LIMITER) ? own : [...own, MASTER_LIMITER]
  return [after, [MASTER_REVERB_DEVICE, ...own], [MASTER_REVERB_DEVICE, ...after]].some(
    (stands) => effects === stands.join(BETWEEN_IDS),
  )
}

/**
 * The presets and chains (the factory bank's, and the ones made here) against
 * the running engine: load a preset onto the instrument channel or a chain
 * onto the channel shown, and hear either first without loading it.
 */
export function useFactory({
  engineRef,
  started,
  channel,
  onChannelChange,
  sound,
  onSoundNeeded,
  brushSampleId,
  instrumentBusy,
  onInstrumentLoading,
  onPresetLoaded,
  onPreviewStart,
  renders,
  audioKey,
}: UseFactoryOptions): Factory {
  const preview = useFactoryPreview({ engineRef, onStart: onPreviewStart })
  const [preset, setPreset] = useState<Loaded | null>(null)
  const [presetLoadingId, setPresetLoadingId] = useState<string | null>(null)
  const [chains, setChains] = useState<ReadonlyMap<string, Loaded>>(new Map())
  const [chainLoadingId, setChainLoadingId] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)
  const chainBusy = useRef(false)
  // The ref does not re-render; `started` flips once the engine exists.
  const live = started ? engineRef.current : null
  // Every channel is read, not only the one shown: a row says each place its chain is on.
  const effectsOn: Record<DeviceChannel, string> = {
    instrument: useEffectIds(live, 'instrument', null),
    sound: useEffectIds(live, 'sound', sound?.sampleId ?? null),
    input: useEffectIds(live, 'input', null),
    master: useEffectIds(live, 'master', null),
  }
  const devicesOn: Record<DeviceChannel, string> = {
    instrument: useEffectIds(live, 'instrument', null, true),
    sound: useEffectIds(live, 'sound', sound?.sampleId ?? null, true),
    input: useEffectIds(live, 'input', null, true),
    master: useEffectIds(live, 'master', null, true),
  }
  // Read again each time the graph catches up: an undo puts the instrument back too.
  useRenderCount(live)
  const playing = live?.instrumentId ?? null

  async function loadPreset(preset: PresetPatch, author?: Author) {
    const engine = engineRef.current
    if (!engine || instrumentBusy) return
    preview.stop()
    setError(null)
    setPresetLoadingId(preset.id)
    const instrumentLoaded = onInstrumentLoading(preset.instrument.deviceId)
    try {
      const landed = await engine.loadPreset(preset, author)
      if (landed === 'superseded') return
      setPreset({
        id: preset.id,
        effects: effectIdsOf(preset),
        instrument: preset.instrument.deviceId,
        devices: engine.effectDeviceIds('instrument').join(BETWEEN_IDS),
      })
      onPresetLoaded()
      // Show what just loaded.
      onChannelChange('instrument')
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : String(failure))
    } finally {
      // A preset asked for since is the one loading now: its own end clears it.
      setPresetLoadingId((loading) => (loading === preset.id ? null : loading))
      instrumentLoaded()
    }
  }

  async function loadChain(
    chain: ChainPatch,
    target: ChainTarget = { channel, sound },
    author?: Author,
  ): Promise<boolean> {
    const engine = engineRef.current
    if (!engine || chainBusy.current || (target.channel === 'sound' && !target.sound)) return false
    chainBusy.current = true
    preview.stop()
    setError(null)
    setChainLoadingId(chain.id)
    try {
      // A brush not painted with yet has no track for its effects to sit on.
      if (target.channel === 'sound' && target.sound) onSoundNeeded(target.sound)
      const sampleId = target.sound?.sampleId ?? null
      const before = engine.effectDeviceIds(target.channel, sampleId).join(BETWEEN_IDS)
      if (await engine.loadChain(target.channel, chain, sampleId, author)) {
        const devices = engine.effectDeviceIds(target.channel, sampleId).join(BETWEEN_IDS)
        // Undone while the graph caught up with it: the channel is as it was, and the chain is on nothing.
        if (devices !== before) {
          const loaded = { id: chain.id, effects: effectIdsOf(chain), devices }
          setChains((previous) =>
            new Map(previous).set(chainTargetKey(target.channel, target.sound), loaded),
          )
        }
      }
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : String(failure))
    } finally {
      chainBusy.current = false
      setChainLoadingId(null)
    }
    return true
  }

  async function addEffect(effect: PatchDevice, target: ChainTarget = { channel, sound }): Promise<boolean> {
    const engine = engineRef.current
    if (!engine || (target.channel === 'sound' && !target.sound)) return false
    preview.stop()
    setError(null)
    try {
      // A brush not painted with yet has no track for its effects to sit on.
      if (target.channel === 'sound' && target.sound) onSoundNeeded(target.sound)
      return await engine.addEffect(target.channel, effect, target.sound?.sampleId ?? null)
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : String(failure))
      return false
    }
  }

  /**
   * A preview as a job: rendered by a worker and kept between visits where
   * there are renders, on the page otherwise. It is held under the name of
   * its render, which names the audio it plays or processes as that is now:
   * a sound made again (in another key, from a changed recipe) under the
   * same id is another preview. `unnamed` is for a job with no name, one on
   * a file from the person's own disk.
   */
  function request(id: string, unnamed: string, job: RenderJob): PreviewRequest {
    return {
      id,
      cacheKey: renderJobKey(job) ?? unnamed,
      render: ({ urgency, signal, sampleRate }) =>
        renders?.()?.audio(job, urgency, signal) ?? runRenderJob(job, { sampleRate, signal }),
      keep: async (urgency) => {
        await renders?.()?.keep(job, urgency)
      },
    }
  }

  /** A sound as a job plays or processes it, with the name its audio goes by. */
  function jobAudio(sampleId: number, audio: PlanarAudio): JobAudio {
    return { key: audioKey?.(sampleId) ?? null, audio }
  }

  function presetRequest(preset: PresetPatch): PreviewRequest | null {
    const engine = engineRef.current
    if (!engine) return null
    // A granular synth or a sampler is heard on the brush, as it will play once loaded.
    const loaded =
      brushSampleId !== null && SAMPLE_DEVICE_IDS.has(preset.instrument.deviceId)
        ? engine.sample(brushSampleId)
        : undefined
    const sample =
      loaded && brushSampleId !== null
        ? jobAudio(brushSampleId, planarFromSample(loaded.buffer))
        : undefined
    return request(preset.id, `preset:${patchStamp(preset)}:${loaded ? brushSampleId : 'none'}`, {
      kind: 'preset',
      patch: preset,
      ...(sample ? { sample } : {}),
    })
  }

  function chainRequest(chain: ChainPatch): PreviewRequest | null {
    const engine = engineRef.current
    if (!engine) return null
    // On the Sound channel the chain is heard on that sound; elsewhere on a dry electric piano.
    const loaded = channel === 'sound' && sound ? engine.sample(sound.sampleId) : undefined
    const input =
      loaded && sound
        ? jobAudio(sound.sampleId, planarFromSample(loaded.buffer, CHAIN_PREVIEW_INPUT_SECONDS))
        : undefined
    return request(chain.id, `chain:${patchStamp(chain)}:${loaded && sound ? sound.sampleId : 'piano'}`, {
      kind: 'chain',
      patch: chain,
      ...(input ? { input } : {}),
    })
  }

  /** A chord or a scale in a tuning, on `instrument` or on the plain tone. */
  function tuningRequest(id: string, ask: TuningPhraseAsk, instrument: PatchDevice | null): PreviewRequest {
    return request(id, id, { kind: 'tuning', ask, ...(instrument ? { instrument } : {}) })
  }

  function previewTuning(id: string, ask: TuningPhraseAsk, instrument: PatchDevice | null) {
    setError(null)
    void preview.play(tuningRequest(id, ask, instrument))
  }

  function warmTuning(id: string, ask: TuningPhraseAsk, instrument: PatchDevice | null) {
    preview.warm?.(tuningRequest(id, ask, instrument), 'near')
  }

  function previewPreset(preset: PresetPatch) {
    const asked = presetRequest(preset)
    if (!asked) return
    setError(null)
    void preview.play(asked)
  }

  function previewChain(chain: ChainPatch) {
    const asked = chainRequest(chain)
    if (!asked) return
    setError(null)
    void preview.play(asked)
  }

  function warmPreset(preset: PresetPatch, urgency: Exclude<Urgency, 'now'>) {
    const likely = presetRequest(preset)
    if (likely) preview.warm?.(likely, urgency)
  }

  function warmChain(chain: ChainPatch, urgency: Exclude<Urgency, 'now'>) {
    const likely = chainRequest(chain)
    if (likely) preview.warm?.(likely, urgency)
  }

  const clearPreset = useCallback(() => setPreset(null), [])

  // A row stays marked only while what it loaded is still there: taking an
  // effect out by hand, picking another instrument, or undoing the load,
  // unmarks it.
  const chainsOn: Partial<Record<DeviceChannel, string>> = {}
  for (const id of Object.keys(effectsOn) as DeviceChannel[]) {
    const chain = chains.get(chainTargetKey(id, sound))
    if (chain && chainIsOn(id, chain, effectsOn[id]) && chain.devices === devicesOn[id]) chainsOn[id] = chain.id
  }

  return {
    preview,
    presetId:
      preset &&
      preset.effects === effectsOn.instrument &&
      preset.devices === devicesOn.instrument &&
      preset.instrument === playing
        ? preset.id
        : null,
    presetLoadingId,
    chainId: chainsOn[channel] ?? null,
    chainsOn,
    chainLoadingId,
    error,
    loadPreset,
    loadChain,
    addEffect,
    effectsOn: {
      instrument: idsOf(effectsOn.instrument),
      sound: idsOf(effectsOn.sound),
      input: idsOf(effectsOn.input),
      master: idsOf(effectsOn.master),
    },
    previewPreset,
    previewChain,
    warmPreset,
    warmChain,
    previewTuning,
    warmTuning,
    clearPreset,
  }
}
