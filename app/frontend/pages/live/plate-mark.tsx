import type { CSSProperties } from 'react'

import { DEVICE_SKINS, type DeviceSkin } from '@kieranklaassen/live-mix/react'

// A device drawn as small as a letter, in the colours of its own plate: a
// panel with keys for an instrument, a pedal with its switch for an effect.
// A row of the browser is then told by the plate the bottom bar shows once it
// is loaded. The name is always said beside it, so the picture says none. A
// chain has the pedals of its effects one behind the other.

type Plate = Pick<DeviceSkin, 'plate' | 'ink' | 'accent'>

/** What a device with no plate of its own is drawn in: a plug-in, a node of the browser. */
const NO_PLATE = {
  plate: 'color-mix(in srgb, var(--lm-text) 34%, var(--lm-panel))',
  ink: 'var(--lm-panel)',
  accent: 'var(--lm-panel)',
}

interface PlateMarkProps {
  /** The device by its id; or, of one that is in the piece, its colours. */
  deviceId?: string
  skin?: Plate | null
  shape: 'instrument' | 'effect'
  className?: string
}

const plateOf = (deviceId: string | undefined): Plate => (deviceId === undefined ? undefined : DEVICE_SKINS[deviceId]) ?? NO_PLATE
// The edge is the stylesheet's to draw, so a plate as dark as the pane, or as light, is still seen on it.
const bodyOf = (plate: string) => ({ '--al-plate': plate }) as CSSProperties

function Pedal({ ink, accent }: Plate) {
  return (
    <>
      <rect x="0.5" y="0.5" width="9" height="13" rx="2" />
      <path d="M2.8 3.9H7.2" fill="none" stroke={ink} strokeWidth="1.4" />
      <circle cx="5" cy="9.8" r="1.6" fill={accent} />
    </>
  )
}

/** The most the pedals behind the first stick out from under it, together: the names beside them stay on one line. */
const STACK = 7

/** A chain's effects as one mark: the first pedal in front, and an edge of each one after it in the order the signal runs through them. */
export function PlateStack({ deviceIds, className = '' }: { deviceIds: readonly string[]; className?: string }) {
  const step = deviceIds.length > 2 ? STACK / (deviceIds.length - 1) : STACK / 2
  // One alone stands where an effect's pedal does in its own list.
  const from = deviceIds.length > 1 ? 0 : 2
  return (
    <svg viewBox="0 0 17 14" width="17" height="14" aria-hidden="true" className={`al-plate-mark al-plate-mark--stack ${className}`}>
      {[...deviceIds.entries()].reverse().map(([at, deviceId]) => {
        const plate = plateOf(deviceId)
        return (
          <g key={at} transform={`translate(${from + at * step} 0)`} style={bodyOf(plate.plate)} data-plate={deviceId}>
            <Pedal {...plate} />
          </g>
        )
      })}
    </svg>
  )
}

export function PlateMark({ deviceId, skin, shape, className = '' }: PlateMarkProps) {
  const device = skin ?? plateOf(deviceId)
  const { plate, ink, accent } = device
  const style = bodyOf(plate)
  return shape === 'instrument' ? (
    <svg viewBox="0 0 14 12" width="14" height="12" aria-hidden="true" className={`al-plate-mark ${className}`} style={style} data-plate={deviceId}>
      <rect x="0.5" y="0.5" width="13" height="11" rx="2" />
      <path d="M4.2 6V11M7 6V11M9.8 6V11" fill="none" stroke={ink} strokeWidth="1" />
      <circle cx="3.6" cy="3.3" r="1.2" fill={accent} />
    </svg>
  ) : (
    <svg viewBox="0 0 10 14" width="10" height="14" aria-hidden="true" className={`al-plate-mark ${className}`} style={style} data-plate={deviceId}>
      <Pedal {...device} />
    </svg>
  )
}
