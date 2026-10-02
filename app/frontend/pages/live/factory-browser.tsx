import { useMemo } from 'react'

import {
  FACTORY_CHAIN_CATEGORIES,
  FACTORY_PRESET_CATEGORIES,
} from '@kieranklaassen/live-mix/dsp'

import {
  CHAINS,
  PRESETS,
  describeFactoryDevice,
  instrumentName,
  type ChainPatch,
  type PresetPatch,
} from '@/audio/factory'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { DEVICE_CHANNELS, type ActiveSound, type DeviceChannel } from './device-strip'
import type { PreviewModeProps } from './browser-list'
import PatchBrowser, { type PatchContext, type PatchRow } from './patch-browser'
import { chainKey, soundKey } from './pick-prefs'
import type { FactorySampleItem } from './sample-browser'
import type { FactoryPreview } from './use-factory-preview'

/** The factory sounds as the Samples tab lists them: kind and length are known before one is rendered. */
export const FACTORY_SAMPLE_ITEMS: readonly FactorySampleItem[] = FACTORY_SAMPLES.map(
  ({ id, name, url, sound }) => ({
    id,
    name,
    url,
    kind: sound.kind,
    durationSec: sound.durationSec,
    description: sound.description,
  }),
)

const CATEGORY_LABELS = new Map(
  [...FACTORY_PRESET_CATEGORIES, ...FACTORY_CHAIN_CATEGORIES].map(({ id, label }) => [id, label]),
)

function presetRow(patch: PresetPatch): PatchRow<PresetPatch> {
  const instrument = instrumentName(patch.instrument.deviceId)
  const category = CATEGORY_LABELS.get(patch.category) ?? patch.category
  return { patch, detail: instrument, meta: `${instrument} · ${category}` }
}

/** A chain's effects by name, in the order the signal runs through them. */
export function chainSteps(patch: ChainPatch): string[] {
  return patch.effects.map((effect) => describeFactoryDevice(effect.deviceId)?.name ?? effect.deviceId)
}

/** A chain with its devices by name in order: its row draws them as chips, and a search finds it by them. */
function chainRow(patch: ChainPatch): PatchRow<ChainPatch> {
  const steps = chainSteps(patch)
  return {
    patch,
    meta: `${steps.length} ${steps.length === 1 ? 'effect' : 'effects'}`,
    steps,
  }
}

const PRESET_ROWS: PatchRow<PresetPatch>[] = PRESETS.map(presetRow)

const CHAIN_ROWS: PatchRow<ChainPatch>[] = CHAINS.map(chainRow)

const channelLabel = (id: DeviceChannel) => DEVICE_CHANNELS.find((channel) => channel.id === id)!.label

const NOTHING_LOADED: ReadonlyMap<string, string> = new Map()

const NONE_MADE: readonly never[] = []

/**
 * The chain groups that suit each channel, first one first: what "For Keys",
 * "For Strokes", "For Mic" and "For Master" put at the head of the list. The
 * rule is small on purpose. Notes played on Keys are dry and short, so they
 * get a room, repeats and movement. Strokes are finished sounds laid on the
 * field, so they get what changes their grain: tape, texture and pitch. A
 * voice or an instrument at the Mic wants repeats to play against and a room.
 * The Master group was made for the whole mix and nothing else is.
 */
export const CHAIN_GROUPS_FOR: Readonly<Record<DeviceChannel, readonly string[]>> = {
  instrument: ['space', 'echo', 'motion'],
  sound: ['tape', 'texture', 'pitch'],
  input: ['echo', 'space'],
  master: ['master'],
}

interface PresetBrowserProps extends PreviewModeProps {
  enabled: boolean
  /** False while an instrument is loading: a preset waits its turn. */
  canLoad?: boolean
  /** The preset on the instrument channel, until the instrument is changed by hand. */
  loadedId: string | null
  /** The instrument on Keys now: its sounds are the first chip. Left out, the chips start at All. */
  instrumentId?: string
  loadingId: string | null
  preview: FactoryPreview
  error: string | null
  onLoad: (preset: PresetPatch) => void
  onPreview: (preset: PresetPatch) => void
  /** Presets made in the app, listed first; `onDelete` is the × on their rows. */
  made?: readonly PresetPatch[]
  onDelete?: (preset: PresetPatch) => void
}

/** Instrument presets: the picked one loads, instrument and effects, onto the Keys channel. */
export function PresetBrowser({
  enabled,
  canLoad,
  loadedId,
  instrumentId,
  loadingId,
  preview,
  error,
  onLoad,
  onPreview,
  made = NONE_MADE,
  onDelete,
  previewMode,
  onPreviewModeChange,
}: PresetBrowserProps) {
  const madeRows = useMemo(() => made.map(presetRow), [made])
  const keys = channelLabel('instrument')
  // The sounds made for the instrument that is loaded: the chip is on until another is picked.
  const context = useMemo((): PatchContext<PresetPatch> | undefined => {
    if (instrumentId === undefined) return undefined
    const name = instrumentName(instrumentId)
    return {
      label: name,
      title: `The sounds made for ${name}, the instrument on ${keys} now`,
      has: (row) => row.patch.instrument.deviceId === instrumentId,
      rest: 'in other instruments',
    }
  }, [instrumentId, keys])
  const loadedOn = useMemo(
    () => (loadedId ? new Map([[loadedId, keys]]) : NOTHING_LOADED),
    [loadedId, keys],
  )
  return (
    <PatchBrowser
      noun="preset"
      thing="sound"
      pickKey={soundKey}
      context={context}
      rows={PRESET_ROWS}
      made={madeRows}
      onDelete={onDelete}
      categories={FACTORY_PRESET_CATEGORIES}
      enabled={enabled}
      canLoad={canLoad}
      loadedOn={loadedOn}
      loadingId={loadingId}
      previewingId={preview.previewingId}
      renderingId={preview.renderingId}
      previewSec={preview.durationSec}
      onLoad={onLoad}
      onPreview={onPreview}
      onStopPreview={preview.stop}
      loadLabel={`Load onto ${keys}`}
      loadHint={`Puts this instrument and its effects on ${keys}, in place of what is there`}
      error={error ?? preview.error}
      previewMode={previewMode}
      onPreviewModeChange={onPreviewModeChange}
    />
  )
}

interface ChainBrowserProps extends PreviewModeProps {
  enabled: boolean
  /** The channel shown in the device strip: where a chain goes. */
  channel: DeviceChannel
  onChannelChange: (channel: DeviceChannel) => void
  /** The sound the Sound channel edits, if there is one. */
  sound: ActiveSound | null
  /** The chain on each channel now, where one was loaded and is still there. */
  loadedOn: Readonly<Partial<Record<DeviceChannel, string>>>
  loadingId: string | null
  preview: FactoryPreview
  error: string | null
  onLoad: (chain: ChainPatch) => void
  onPreview: (chain: ChainPatch) => void
  /** Chains made in the app, listed first; `onDelete` is the × on their rows. */
  made?: readonly ChainPatch[]
  onDelete?: (chain: ChainPatch) => void
}

/** Effect chains: the picked one replaces the effects of the channel lit in the Onto bar. */
export function ChainBrowser({
  enabled,
  channel,
  onChannelChange,
  sound,
  loadedOn,
  loadingId,
  preview,
  error,
  onLoad,
  onPreview,
  made = NONE_MADE,
  onDelete,
  previewMode,
  onPreviewModeChange,
}: ChainBrowserProps) {
  const needsSound = channel === 'sound' && !sound
  const madeRows = useMemo(() => made.map(chainRow), [made])
  // A chain on two channels says both: "on Keys, Master".
  const where = useMemo(() => {
    const places = new Map<string, string>()
    for (const { id, label } of DEVICE_CHANNELS) {
      const chainId = loadedOn[id]
      if (!chainId) continue
      const before = places.get(chainId)
      places.set(chainId, before ? `${before}, ${label}` : label)
    }
    return places
  }, [loadedOn])
  const target = channelLabel(channel)
  // The groups that suit the channel lit in Onto lead the list; the others follow, none is hidden.
  const context = useMemo((): PatchContext<ChainPatch> => {
    const lead = CHAIN_GROUPS_FOR[channel]
    return {
      label: `For ${target}`,
      title: `Puts the chains that suit ${target} first: ${lead.map((id) => CATEGORY_LABELS.get(id) ?? id).join(', ')}`,
      has: (row) => lead.includes(row.patch.category),
      lead,
    }
  }, [channel, target])
  return (
    <PatchBrowser
      noun="chain"
      pickKey={chainKey}
      context={context}
      rows={CHAIN_ROWS}
      made={madeRows}
      onDelete={onDelete}
      categories={FACTORY_CHAIN_CATEGORIES}
      enabled={enabled}
      canLoad={!needsSound}
      loadedOn={where}
      loadingId={loadingId}
      previewingId={preview.previewingId}
      renderingId={preview.renderingId}
      previewSec={preview.durationSec}
      onLoad={onLoad}
      onPreview={onPreview}
      onStopPreview={preview.stop}
      loadLabel={`Load onto ${target}`}
      loadHint={`Replaces the effects on ${channel === 'sound' && sound ? `${target} (${sound.name})` : target} with this chain`}
      error={error ?? preview.error}
      previewMode={previewMode}
      onPreviewModeChange={onPreviewModeChange}
    >
      <div className="shrink-0 border-b border-al-border">
        <div
          className="al-bar flex h-5 items-stretch text-[10px]"
          role="radiogroup"
          aria-label="Onto"
          title="The channel a chain goes on: the one shown in the device strip"
          data-testid="chain-target"
          data-channel={channel}
        >
          <span className="flex w-10 shrink-0 items-center border-r border-al-border px-1.5 text-al-muted">
            Onto
          </span>
          {DEVICE_CHANNELS.map(({ id, label }, index) => (
            <button
              key={id}
              type="button"
              role="radio"
              aria-checked={channel === id}
              onClick={() => onChannelChange(id)}
              className={`al-cell min-w-0 flex-1 text-[10px] ${channel === id ? 'al-cell--on' : ''} ${
                index === DEVICE_CHANNELS.length - 1 ? 'border-r-0' : ''
              }`}
              data-testid={`chain-target-${id}`}
            >
              <span className="truncate">{label}</span>
            </button>
          ))}
        </div>
        {channel === 'sound' && sound && (
          <p
            className="flex h-5 items-center gap-1.5 border-t border-al-line px-1.5 text-[10px] text-al-muted"
            data-testid="chain-onto-sound"
          >
            <span
              aria-hidden="true"
              className="size-2 shrink-0 rounded-full border border-al-hairline"
              style={
                sound.colour ? { background: `var(--lm-brush-${sound.colour})`, borderColor: 'transparent' } : undefined
              }
            />
            <span className="truncate">{sound.name}</span>
          </p>
        )}
        {needsSound && (
          <p className="px-1.5 text-[10px] leading-5 text-al-dim" data-testid="chain-needs-sound">
            Pick a sound first, then load a chain onto it.
          </p>
        )}
      </div>
    </PatchBrowser>
  )
}
