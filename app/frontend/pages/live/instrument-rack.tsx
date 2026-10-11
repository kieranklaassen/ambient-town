import { useMemo, type ReactNode } from 'react'

import type { DeviceDescriptor } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import {
  DEVICE_SKINS,
  DevicePanel,
  DevicePlate,
  deviceSkin,
  infoProps,
  type DeviceSkin,
} from '@kieranklaassen/live-mix/react'

import { instrumentOf } from '@/audio/arrangement-score'
import { BUILT_IN_INSTRUMENT, type LiveEngine } from '@/audio/live-engine'
import { isUnknownDevice } from '@/audio/unknown-devices'
import EffectChain from './effect-picker'
import type { EffectPreview } from './effect-presets'
import InstrumentBlock, { type PresetPreview } from './instrument-picker'
import { SINE_SKIN } from './sine-display'
import { useUprightPlates } from './upright-plates'
import { useRenderCount } from './use-render-count'

export interface InstrumentChoice {
  id: string
  name: string
  description: string
}

const SINE: InstrumentChoice = {
  id: BUILT_IN_INSTRUMENT,
  name: 'Sine',
  description: 'Pure tones: the built-in sine voices.',
}

/**
 * The sine core first, then every instrument in the list, by name: the ones
 * the library ships, and in the desktop app the plug-in instruments its host
 * found. A plug-in that cannot be loaded here is left out. The engine's own
 * list has the sine core in it too; it is shown once, at the top.
 */
export function instrumentChoices(
  descriptors: readonly DeviceDescriptor[] = STOCK_WASM_DEVICES,
): InstrumentChoice[] {
  const listed = descriptors
    .filter(
      (descriptor) =>
        descriptor.category === 'instrument' &&
        !descriptor.unavailable &&
        descriptor.id !== BUILT_IN_INSTRUMENT,
    )
    .map(({ id, name, description }) => ({ id, name, description: description ?? name }))
    .sort((a, b) => a.name.localeCompare(b.name))
  return [SINE, ...listed]
}

/** The library's skins and the sine core's own (`sine-display.ts`): the first thing a new piece plays is a plate like the rest. */
export const INSTRUMENT_SKINS: Readonly<Record<string, DeviceSkin>> = {
  ...DEVICE_SKINS,
  [BUILT_IN_INSTRUMENT]: SINE_SKIN,
}

/** Knob size every generated panel in the strip uses: two rows of knobs in the default height. */
export const STRIP_KNOB_SIZE = 28

/** What every generated panel of a chain is given. */
export const CHAIN_PANEL = { knobSize: STRIP_KNOB_SIZE } as const

/**
 * A frame around a list longer than the strip is tall: the title keeps its
 * row and the list scrolls inside the frame, instead of the whole strip.
 */
export const LIST_FRAME = '[&>:first-child]:shrink-0 [&>:last-child]:min-h-0'

interface InstrumentRackProps {
  /** Null until audio has started. */
  live: LiveEngine | null
  instrumentId: string
  /** The instrument being loaded, while its module compiles. */
  loadingId: string | null
  error: string | null
  /** The made instrument the piece plays: what to say of it, and whether it is missing here. Null where it plays none. */
  made?: { line: string; missing: boolean } | null
  onInstrumentChange: (id: string, params?: Readonly<Record<string, number>>) => void
  /** How many plug-ins the host has found: when it changes, the list is read again. */
  pluginCount?: number
  /** Drawn between the instrument and its effects: the strip's audio connector. */
  between?: ReactNode
  /** The channel as the person knows it, for the pickers' words. */
  channelLabel?: string
  /** Hearing a preset before it is loaded; left out, the picker's preset rows have no play cell. */
  preview?: PresetPreview | null
  /** The same for an effect's own presets. */
  effectPreview?: EffectPreview | null
}

/**
 * What the keys play and what it runs through: the Instrument block with the
 * instrument's name and its preset's, the instrument's panel, then its effects.
 */
export default function InstrumentRack({
  live,
  instrumentId,
  loadingId,
  error,
  made = null,
  onInstrumentChange,
  pluginCount = 0,
  between = null,
  channelLabel = 'Keys',
  preview = null,
  effectPreview = null,
}: InstrumentRackProps) {
  // Once there is an engine its registry is the list: the library's
  // instruments and whatever plug-in instruments were registered with it.
  const registry = live?.engine.devices ?? null
  const choices = useMemo(
    () => instrumentChoices(registry ? registry.list() : undefined),
    [registry, pluginCount],
  )
  // A plug-in that is not here is not in the list, but an arrangement can
  // still name it: its panel keeps its name and says why it is silent.
  const named = registry?.get(instrumentId)
  const current =
    choices.find((choice) => choice.id === instrumentId) ??
    (named ? { id: named.id, name: named.name, description: named.description ?? named.name } : SINE)
  // Read on every render, and again whenever the engine's graph has caught up
  // with the arrangement: a swap, a load or an undo can put another device there.
  useRenderCount(live)
  const device = live?.synth.device ?? null
  // The instrument stands as the effects after it do: upright where the bar has the rows, flat where it has not.
  const upright = useUprightPlates()
  // A plug-in that is not here has no plate: its panel says why it is silent.
  const skin = device ? deviceSkin(device, INSTRUMENT_SKINS) : null
  // An instrument this build does not have, kept in the piece: the block names the preset the piece keeps for it.
  const notHere =
    live && isUnknownDevice(named) ? { preset: instrumentOf(live.document.score)?.preset ?? null } : null

  return (
    <>
      <InstrumentBlock
        device={device}
        registry={registry}
        choices={choices}
        name={current.name}
        loadingId={loadingId}
        onInstrumentChange={onInstrumentChange}
        channelLabel={channelLabel}
        preview={preview}
        notHere={notHere}
      />
      {live && device ? (
        <>
          {skin ? (
            <DevicePlate
              key={instrumentId}
              device={device}
              skin={skin}
              title={current.name}
              upright={upright}
              // An instrument's knobs are all played: every one is on the plate, with no cell to open the rest.
              spread
              showBypass={false}
              // The instrument's presets are picked in the Instrument block, with the instrument.
              showPresets={false}
              className="shrink-0"
              data-testid="instrument-panel"
            />
          ) : (
            <DevicePanel
              key={instrumentId}
              device={device}
              title={current.name}
              showBypass={false}
              showPresets={false}
              knobSize={STRIP_KNOB_SIZE}
              className="lm-device--rack shrink-0"
              data-testid="instrument-panel"
            />
          )}
          {between}
          <EffectChain
            strip={live.synth}
            live={live}
            preview={effectPreview}
            channel="instrument"
            channelLabel={channelLabel}
            after={current.name}
            panelProps={CHAIN_PANEL}
            data-testid="instrument-chain"
          />
        </>
      ) : null}
      {made && (
        <p
          className={`w-40 shrink-0 overflow-y-auto p-1.5 text-[10px] leading-4 ${made.missing ? 'text-al-danger' : 'text-al-muted'}`}
          data-testid="instrument-made"
          data-missing={made.missing ? '' : undefined}
          role={made.missing ? 'status' : undefined}
          {...infoProps(
            'Made instrument',
            made.missing
              ? 'The piece plays an instrument of your own making that is not here. The piece is whole all the same: the keys play the Zone Sampler\'s own tones until the instrument is back, or another is picked.'
              : 'The piece plays an instrument of your own making through the Zone Sampler: its name, and how much of the sampler\'s memory its sounds take. The knobs beside it shape it; the instrument itself is at the head of Presets, under Made, where Edit sounds trims and fades its sounds. An edit made there while this piece plays it stays in this piece until it is saved to the instrument, and the line says when the piece keeps edits of its own.',
          )}
        >
          {made.line}
        </p>
      )}
      {error && (
        <p
          className="w-40 shrink-0 p-1.5 text-[10px] leading-4 text-al-danger"
          data-testid="instrument-error"
          {...infoProps(
            'Instrument not loaded',
            'Why the instrument that was picked could not be loaded. The keys go on playing what they played before. Picking an instrument again clears this note.',
          )}
        >
          {error}
        </p>
      )}
    </>
  )
}
