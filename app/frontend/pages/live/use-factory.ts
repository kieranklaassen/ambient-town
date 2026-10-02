import { useCallback, useRef, useState, useSyncExternalStore, type RefObject } from 'react'

import type { Author } from '@kieranklaassen/live-mix'
import { CHAIN_PREVIEW_INPUT_SECONDS, SAMPLE_DEVICE_IDS } from '@kieranklaassen/live-mix/dsp'

import {
  patchStamp,
  planarFromSample,
  renderChain,
  renderPreset,
  type ChainPatch,
  type PresetPatch,
} from '@/audio/factory'
import type { EffectChannel, LiveEngine } from '@/audio/live-engine'
import type { ActiveSound, DeviceChannel } from './device-strip'
import { useFactoryPreview, type FactoryPreview } from './use-factory-preview'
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
}

export interface Factory {
  preview: FactoryPreview
  /** The preset last loaded, while its instrument and effects are still the ones on the channel. */
  presetId: string | null
  presetLoadingId: string | null
  /** The chain last loaded onto the channel shown, while its effects are still the ones there. */
  chainId: string | null
  /** The chain on each channel now (on Strokes, the sound's), where one was loaded and is still there. */
  chainsOn: Readonly<Partial<Record<DeviceChannel, string>>>
  chainLoadingId: string | null
  error: string | null
  /** `author` is who loads it when that is not the person at the screen (an agent). */
  loadPreset: (preset: PresetPatch, author?: Author) => Promise<void>
  /** Onto the channel shown, unless `target` names another (an agent loads onto a channel without showing it). */
  loadChain: (chain: ChainPatch, target?: ChainTarget, author?: Author) => Promise<void>
  previewPreset: (preset: PresetPatch) => void
  previewChain: (chain: ChainPatch) => void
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
}

/** The channel a chain was loaded onto, for remembering which one it has. */
export function chainTargetKey(channel: DeviceChannel, sound: ActiveSound | null): string {
  return channel === 'sound' ? `sound:${sound?.sampleId ?? 'none'}` : channel
}

/**
 * The effects on a channel as one string of registry ids, re-read when the
 * chain changes: by hand in the device strip, by a load, or by an undo.
 */
function useEffectIds(
  live: LiveEngine | null,
  channel: EffectChannel,
  sampleId: number | null,
): string {
  // A sound's track comes and goes with the arrangement; listen to the one there now.
  const rendered = useRenderCount(live)
  const subscribe = useCallback(
    (listener: () => void) => live?.effectHost(channel, sampleId)?.host.onChange(listener) ?? (() => {}),
    // `rendered` stands for the engine's graph, which the ref does not show React.
    [live, channel, sampleId, rendered],
  )
  const read = useCallback(
    () => live?.effectIds(channel, sampleId).join(' ') ?? '',
    [live, channel, sampleId],
  )
  return useSyncExternalStore(subscribe, read, read)
}

function effectIdsOf(patch: { effects: readonly { deviceId: string }[] }): string {
  return patch.effects.map((effect) => effect.deviceId).join(' ')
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
  ) {
    const engine = engineRef.current
    if (!engine || chainBusy.current || (target.channel === 'sound' && !target.sound)) return
    chainBusy.current = true
    preview.stop()
    setError(null)
    setChainLoadingId(chain.id)
    try {
      // A brush not painted with yet has no track for its effects to sit on.
      if (target.channel === 'sound' && target.sound) onSoundNeeded(target.sound)
      if (await engine.loadChain(target.channel, chain, target.sound?.sampleId ?? null, author)) {
        const loaded = { id: chain.id, effects: effectIdsOf(chain) }
        setChains((previous) =>
          new Map(previous).set(chainTargetKey(target.channel, target.sound), loaded),
        )
      }
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : String(failure))
    } finally {
      chainBusy.current = false
      setChainLoadingId(null)
    }
  }

  function previewPreset(preset: PresetPatch) {
    const engine = engineRef.current
    if (!engine) return
    setError(null)
    // A granular synth or a sampler is heard on the brush, as it will play once loaded.
    const loaded =
      brushSampleId !== null && SAMPLE_DEVICE_IDS.has(preset.instrument.deviceId)
        ? engine.sample(brushSampleId)
        : undefined
    const sample = loaded ? planarFromSample(loaded.buffer) : undefined
    void preview.play({
      id: preset.id,
      cacheKey: `preset:${patchStamp(preset)}:${loaded ? brushSampleId : 'none'}`,
      render: (context) => renderPreset(preset, context, sample),
    })
  }

  function previewChain(chain: ChainPatch) {
    const engine = engineRef.current
    if (!engine) return
    setError(null)
    // On the Sound channel the chain is heard on that sound; elsewhere on a dry electric piano.
    const loaded = channel === 'sound' && sound ? engine.sample(sound.sampleId) : undefined
    const input = loaded
      ? planarFromSample(loaded.buffer, CHAIN_PREVIEW_INPUT_SECONDS)
      : undefined
    void preview.play({
      id: chain.id,
      cacheKey: `chain:${patchStamp(chain)}:${loaded && sound ? sound.sampleId : 'piano'}`,
      render: (context) => renderChain(chain, context, input),
    })
  }

  const clearPreset = useCallback(() => setPreset(null), [])

  // A row stays marked only while what it loaded is still there: taking an
  // effect out by hand, picking another instrument, or undoing the load,
  // unmarks it.
  const chainsOn: Partial<Record<DeviceChannel, string>> = {}
  for (const id of Object.keys(effectsOn) as DeviceChannel[]) {
    const chain = chains.get(chainTargetKey(id, sound))
    if (chain && chain.effects === effectsOn[id]) chainsOn[id] = chain.id
  }

  return {
    preview,
    presetId:
      preset && preset.effects === effectsOn.instrument && preset.instrument === playing
        ? preset.id
        : null,
    presetLoadingId,
    chainId: chainsOn[channel] ?? null,
    chainsOn,
    chainLoadingId,
    error,
    loadPreset,
    loadChain,
    previewPreset,
    previewChain,
    clearPreset,
  }
}
