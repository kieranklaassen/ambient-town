import { useMemo } from 'react'

import type { DeviceDescriptor } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { DeviceChainView, DeviceFrame, DevicePanel } from '@kieranklaassen/live-mix/react'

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

/** The sine core first, then every instrument the library ships, by name. */
export function instrumentChoices(
  descriptors: readonly DeviceDescriptor[] = STOCK_WASM_DEVICES,
): InstrumentChoice[] {
  const shipped = descriptors
    .filter((descriptor) => descriptor.category === 'instrument')
    .map(({ id, name, description }) => ({ id, name, description: description ?? name }))
    .sort((a, b) => a.name.localeCompare(b.name))
  return [SINE, ...shipped]
}

/** Knob size every generated panel in the strip uses: two rows of knobs in the default height. */
export const STRIP_KNOB_SIZE = 28

interface InstrumentRackProps {
  /** Null until audio has started. */
  live: LiveEngine | null
  instrumentId: string
  /** The instrument being loaded, while its module compiles. */
  loadingId: string | null
  error: string | null
  onInstrumentChange: (id: string) => void
}

/** What the keys play and what it runs through: the instrument list, its panel, then its effects. */
export default function InstrumentRack({
  live,
  instrumentId,
  loadingId,
  error,
  onInstrumentChange,
}: InstrumentRackProps) {
  const choices = useMemo(() => instrumentChoices(), [])
  const current = choices.find((choice) => choice.id === instrumentId) ?? SINE
  // Read on every render: the page re-renders with the new id once a swap lands.
  const device = live?.synth.device ?? null

  return (
    <>
      <DeviceFrame title="Instrument" className="w-[120px] shrink-0" data-testid="device-instrument">
        <ul
          role="listbox"
          aria-label="Instrument"
          className="h-full overflow-y-auto bg-al-sunken"
          data-testid="instrument-list"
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
        <p className="w-40 shrink-0 p-1.5 text-[10px] leading-4 text-al-danger" data-testid="instrument-error">
          {error}
        </p>
      )}
    </>
  )
}
