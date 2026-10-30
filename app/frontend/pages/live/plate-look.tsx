import type { StorageLike } from '@kieranklaassen/live-mix'
import { infoProps, type PlateLook } from '@kieranklaassen/live-mix/react'

/**
 * The two ways an effect and an instrument are drawn (the kit's plate looks): Studio, a box photographed from
 * above, and Flat, the plate in its three colours.
 */
export const PLATE_LOOKS = [
  { look: 'studio', label: 'Studio' },
  { look: 'flat', label: 'Flat' },
] as const satisfies readonly { look: PlateLook; label: string }[]

export const DEFAULT_PLATE_LOOK: PlateLook = 'studio'

/** What the info view says each look is. */
const PLATE_LOOK_INFO: Record<PlateLook, string> = {
  studio:
    'Draws every effect and instrument as a box photographed from above: real knobs, a screen under glass, a lamp. Every knob and screen is the one it is in Flat. Where the browser cannot draw it, they stay flat.',
  flat: 'Draws every effect and instrument flat, in its own three colours: the plainest look, and the lightest to draw.',
}

export const PLATE_LOOK_STORAGE_KEY = 'ambient-live.plate-look'

export function isPlateLook(value: unknown): value is PlateLook {
  return PLATE_LOOKS.some((entry) => entry.look === value)
}

export function readStoredPlateLook(storage: StorageLike | null): PlateLook {
  try {
    const stored = storage?.getItem(PLATE_LOOK_STORAGE_KEY)
    return isPlateLook(stored) ? stored : DEFAULT_PLATE_LOOK
  } catch {
    return DEFAULT_PLATE_LOOK
  }
}

export function storePlateLook(storage: StorageLike | null, look: PlateLook): void {
  try {
    storage?.setItem(PLATE_LOOK_STORAGE_KEY, look)
  } catch {
    // Storage full or blocked: the look holds for this visit only.
  }
}

/** What the row says where Studio is picked and the browser cannot draw it. */
export const STUDIO_NOT_DRAWN_NOTE = 'This browser has no WebGL, so Studio cannot be drawn here. Everything is flat.'

/** The look the plates are really drawn in: flat where Studio is picked and this browser cannot draw it. */
export function plateLookDrawn(look: PlateLook, studioDrawn: boolean): PlateLook {
  return look === 'studio' && !studioDrawn ? 'flat' : look
}

interface PlateLookSwitchProps {
  look: PlateLook
  onLookChange: (look: PlateLook) => void
  /**
   * What the plates are drawn in when that is not `look`: flat, where Studio is picked and this browser cannot
   * draw it (no WebGL). The row then lights Flat, switches Studio off and says why. Left out, it is `look`.
   */
  drawn?: PlateLook
  className?: string
}

/** The two looks as one row of two cells; it sits in the Look section of the settings, under the colour schemes. */
export default function PlateLookSwitch({ look, onLookChange, drawn = look, className = '' }: PlateLookSwitchProps) {
  // Studio is picked and cannot be drawn here: what is in use is Flat, and Studio has nothing to switch.
  const notDrawn = look === 'studio' && drawn === 'flat'
  return (
    <>
      <div
        className={`flex h-5 border-b border-al-border ${className}`}
        role="radiogroup"
        aria-label="Effects and instruments"
        {...infoProps(
          'Effects and instruments',
          'Two ways to draw the effects and the instruments. The lit one is in use.',
        )}
      >
        {PLATE_LOOKS.map((entry) => {
          const inUse = drawn === entry.look
          const off = notDrawn && entry.look === 'studio'
          return (
            <button
              key={entry.look}
              type="button"
              role="radio"
              aria-checked={inUse}
              disabled={off}
              onClick={() => onLookChange(entry.look)}
              className={`al-cell flex-1 last:border-r-0 ${inUse ? 'al-cell--on' : ''}`}
              data-testid={`plate-look-${entry.look}`}
              {...infoProps(
                entry.label,
                `${PLATE_LOOK_INFO[entry.look]}${
                  off
                    ? ' Picked, and not in use: this browser has no WebGL to draw it with.'
                    : inUse
                      ? notDrawn
                        ? ' In use now, because this browser cannot draw Studio.'
                        : ' In use now.'
                      : ''
                }`,
              )}
            >
              {entry.label}
            </button>
          )
        })}
      </div>
      {notDrawn && (
        <p
          className="flex min-h-5 items-center border-b border-al-border px-1.5 py-0.5 text-[10px] text-al-muted"
          role="status"
          data-testid="plate-look-note"
          {...infoProps(
            'Studio cannot be drawn here',
            'Studio is drawn with WebGL, the browser\'s 3D drawing, and this browser gives the page none: it is switched off, or the graphics driver is not supported. Studio stays picked, so a browser that has WebGL draws it.',
          )}
        >
          {STUDIO_NOT_DRAWN_NOTE}
        </p>
      )}
    </>
  )
}
