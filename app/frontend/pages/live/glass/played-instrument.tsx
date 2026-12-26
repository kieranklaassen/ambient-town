import { useMemo } from 'react'

import { instrumentOf } from '@/audio/arrangement-score'
import type { LiveEngine } from '@/audio/live-engine'
import { isUnknownDevice } from '@/audio/unknown-devices'

import InstrumentBlock, { type PresetPreview } from '../instrument-picker'
import { instrumentChoices } from '../instrument-rack'
import { useRenderCount } from '../use-render-count'

export interface PlayedInstrumentProps {
  /** Null until audio has started, and on a remote. */
  live: LiveEngine | null
  instrumentId: string
  loadingId: string | null
  onInstrumentChange: (id: string, params?: Readonly<Record<string, number>>) => void
  pluginCount?: number
  preview?: PresetPreview | null
}

/** What an instrument is called, whether audio runs or not. */
export function playedName(live: LiveEngine | null, instrumentId: string): string {
  return (
    live?.engine.devices.get(instrumentId)?.name ??
    instrumentChoices().find((choice) => choice.id === instrumentId)?.name ??
    instrumentId
  )
}

/** The instrument under the glass, by name and preset, with the picker and the two arrows of the Keys chain. */
export function PlayedInstrument({ live, instrumentId, loadingId, onInstrumentChange, pluginCount = 0, preview = null }: PlayedInstrumentProps) {
  const registry = live?.engine.devices ?? null
  const choices = useMemo(() => instrumentChoices(registry ? registry.list() : undefined), [registry, pluginCount])
  // A swap, a load or an undo can put another device there: read again when the graph has caught up.
  useRenderCount(live)
  const named = registry?.get(instrumentId)
  return (
    <InstrumentBlock
      device={live?.synth.device ?? null}
      registry={registry}
      choices={choices}
      name={playedName(live, instrumentId)}
      loadingId={loadingId}
      onInstrumentChange={onInstrumentChange}
      channelLabel="the glass"
      preview={preview}
      notHere={live && isUnknownDevice(named) ? { preset: instrumentOf(live.document.score)?.preset ?? null } : null}
    />
  )
}
