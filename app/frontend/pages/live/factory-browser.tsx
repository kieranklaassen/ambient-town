import { useMemo } from 'react'

import {
  FACTORY_CHAIN_CATEGORIES,
  FACTORY_PRESET_CATEGORIES,
} from '@kieranklaassen/live-mix/dsp'

import {
  CHAINS,
  PRESETS,
  instrumentName,
  type ChainPatch,
  type PresetPatch,
} from '@/audio/factory'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { DEVICE_CHANNELS, type ActiveSound, type DeviceChannel } from './device-strip'
import PatchBrowser, { type PatchRow } from './patch-browser'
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

function presetRow(patch: PresetPatch): PatchRow<PresetPatch> {
  return { patch, detail: instrumentName(patch.instrument.deviceId) }
}

const PRESET_ROWS: PatchRow<PresetPatch>[] = PRESETS.map(presetRow)

const CHAIN_ROWS: PatchRow<ChainPatch>[] = CHAINS.map((patch) => ({ patch }))

const NONE_MADE: readonly never[] = []

interface PresetBrowserProps {
  enabled: boolean
  /** False while an instrument is loading: a preset waits its turn. */
  canLoad?: boolean
  /** The preset on the instrument channel, until the instrument is changed by hand. */
  loadedId: string | null
  loadingId: string | null
  preview: FactoryPreview
  error: string | null
  onLoad: (preset: PresetPatch) => void
  onPreview: (preset: PresetPatch) => void
  /** Presets made in the app, listed first; `onDelete` is the × on their rows. */
  made?: readonly PresetPatch[]
  onDelete?: (preset: PresetPatch) => void
}

/** Instrument presets: a click puts the instrument and its effects on the Instrument channel. */
export function PresetBrowser({
  enabled,
  canLoad,
  loadedId,
  loadingId,
  preview,
  error,
  onLoad,
  onPreview,
  made = NONE_MADE,
  onDelete,
}: PresetBrowserProps) {
  const madeRows = useMemo(() => made.map(presetRow), [made])
  return (
    <PatchBrowser
      noun="preset"
      rows={PRESET_ROWS}
      made={madeRows}
      onDelete={onDelete}
      categories={FACTORY_PRESET_CATEGORIES}
      enabled={enabled}
      canLoad={canLoad}
      loadedId={loadedId}
      loadingId={loadingId}
      previewingId={preview.previewingId}
      renderingId={preview.renderingId}
      onLoad={onLoad}
      onPreview={onPreview}
      onStopPreview={preview.stop}
      loadHint="Click to load the instrument with its effects"
      error={error ?? preview.error}
    />
  )
}

interface ChainBrowserProps {
  enabled: boolean
  /** The channel shown in the device strip: where a chain goes. */
  channel: DeviceChannel
  onChannelChange: (channel: DeviceChannel) => void
  /** The sound the Sound channel edits, if there is one. */
  sound: ActiveSound | null
  /** The chain last loaded onto the channel shown. */
  loadedId: string | null
  loadingId: string | null
  preview: FactoryPreview
  error: string | null
  onLoad: (chain: ChainPatch) => void
  onPreview: (chain: ChainPatch) => void
  /** Chains made in the app, listed first; `onDelete` is the × on their rows. */
  made?: readonly ChainPatch[]
  onDelete?: (chain: ChainPatch) => void
}

/** Effect chains: a click replaces the effects of the channel named in the bar. */
export function ChainBrowser({
  enabled,
  channel,
  onChannelChange,
  sound,
  loadedId,
  loadingId,
  preview,
  error,
  onLoad,
  onPreview,
  made = NONE_MADE,
  onDelete,
}: ChainBrowserProps) {
  const needsSound = channel === 'sound' && !sound
  const madeRows = useMemo(() => made.map((patch) => ({ patch })), [made])
  return (
    <PatchBrowser
      noun="chain"
      rows={CHAIN_ROWS}
      made={madeRows}
      onDelete={onDelete}
      categories={FACTORY_CHAIN_CATEGORIES}
      enabled={enabled}
      canLoad={!needsSound}
      loadedId={loadedId}
      loadingId={loadingId}
      previewingId={preview.previewingId}
      renderingId={preview.renderingId}
      onLoad={onLoad}
      onPreview={onPreview}
      onStopPreview={preview.stop}
      loadHint="Click to replace the channel's effects with this chain"
      error={error ?? preview.error}
    >
      <div className="shrink-0 border-b border-al-border">
        <label className="al-bar flex h-5 items-stretch text-[11px]">
          <span className="flex w-10 shrink-0 items-center border-r border-al-border px-1.5 text-al-muted">
            Onto
          </span>
          <select
            value={channel}
            onChange={(event) => onChannelChange(event.target.value as DeviceChannel)}
            title="The channel a chain goes on: the one shown in the device strip"
            className="al-field min-w-0 flex-1"
            data-testid="chain-target"
          >
            {DEVICE_CHANNELS.map(({ id, label }) => (
              <option key={id} value={id}>
                {id === 'sound' && sound ? `${label}: ${sound.name}` : label}
              </option>
            ))}
          </select>
        </label>
        {needsSound && (
          <p className="px-1.5 text-[10px] leading-5 text-al-dim" data-testid="chain-needs-sound">
            Pick a sound first, then load a chain onto it.
          </p>
        )}
      </div>
    </PatchBrowser>
  )
}
