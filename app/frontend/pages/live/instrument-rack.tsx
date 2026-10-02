import { useMemo, type ReactNode } from 'react'

import type { DeviceDescriptor } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import {
  DeviceChainView,
  DeviceFrame,
  DevicePanel,
  infoProps,
  infoText,
} from '@kieranklaassen/live-mix/react'

import { BUILT_IN_INSTRUMENT, type LiveEngine } from '@/audio/live-engine'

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

/** Knob size every generated panel in the strip uses: two rows of knobs in the default height. */
export const STRIP_KNOB_SIZE = 28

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
  onInstrumentChange: (id: string) => void
  /** How many plug-ins the host has found: when it changes, the list is read again. */
  pluginCount?: number
  /** Drawn between the instrument and its effects: the strip's audio connector. */
  between?: ReactNode
}

/** What the keys play and what it runs through: the instrument list, its panel, then its effects. */
export default function InstrumentRack({
  live,
  instrumentId,
  loadingId,
  error,
  onInstrumentChange,
  pluginCount = 0,
  between = null,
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
  // Read on every render: the page re-renders with the new id once a swap lands.
  const device = live?.synth.device ?? null

  return (
    <>
      <DeviceFrame
        title="Instrument"
        info="Where notes become audio: the instrument that the keys, MIDI, a Push and the chords play. The one picked in this list has its panel to the right, and its effects after that."
        className={`w-[120px] shrink-0 ${LIST_FRAME}`}
        data-testid="device-instrument"
      >
        <ul
          role="listbox"
          aria-label="Instrument"
          className="h-full overflow-y-auto bg-al-sunken"
          data-testid="instrument-list"
          {...infoProps(
            'Instrument list',
            'Every instrument there is to play: the built-in sine first, then the others by name, and in the desktop app the plug-in instruments it found.',
          )}
        >
          {choices.map((choice) => {
            const selected = choice.id === instrumentId
            const loading = choice.id === loadingId
            return (
              <li key={choice.id} role="presentation">
                <button
                  type="button"
                  role="option"
                  aria-selected={selected}
                  disabled={!live || loadingId !== null}
                  title={choice.description}
                  onClick={() => onInstrumentChange(choice.id)}
                  className={`flex h-5 w-full items-center border-b border-al-line px-1.5 text-left text-[11px] disabled:cursor-default ${
                    selected
                      ? 'bg-al-accent-soft text-al-text'
                      : 'text-al-text hover:bg-al-raised disabled:text-al-dim disabled:hover:bg-transparent'
                  }`}
                  data-testid={`instrument-${choice.id}`}
                  {...infoProps(
                    'Instrument',
                    infoText(
                      loading
                        ? `${choice.name} is loading. The keys play it as soon as it is in.`
                        : !live
                          ? selected
                            ? `${choice.name} is what the keys play once the audio engine runs.`
                            : `${choice.name} can be picked once the audio engine runs.`
                          : loadingId !== null
                            ? `${choice.name} can be picked once the instrument that is loading is in.`
                            : selected
                              ? `${choice.name} is what the keys play now. Its panel is to the right.`
                              : `Puts ${choice.name} under the keys in place of the instrument there is. Level, pan and effects stay, and the change is one undo step.`,
                      // An instrument without a description of its own has its name there.
                      choice.description !== choice.name && choice.description,
                    ),
                  )}
                >
                  <span className="min-w-0 flex-1 truncate">{choice.name}</span>
                  {loading && <span className="shrink-0 text-[9px] text-al-dim">…</span>}
                </button>
              </li>
            )
          })}
        </ul>
      </DeviceFrame>
      {live && device ? (
        <>
          <DevicePanel
            key={instrumentId}
            device={device}
            title={current.name}
            showBypass={false}
            knobSize={STRIP_KNOB_SIZE}
            className="lm-device--rack shrink-0"
            data-testid="instrument-panel"
          />
          {between}
          <DeviceChainView
            strip={live.synth}
            panelProps={{ knobSize: STRIP_KNOB_SIZE }}
            addLabel="Add effect…"
            className="shrink-0"
            data-testid="instrument-chain"
          />
        </>
      ) : null}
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
