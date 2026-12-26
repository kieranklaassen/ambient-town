// A tuning as a picture: the twelve keys from the root up, each a stem from
// the line of Equal to where the tuning puts it. The small one is the shape
// alone, for a row or a cell; the large one has the keys by name and how many
// cents each lies off, and lights what sounds.

import type { KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { useMemo } from 'react'

import { centsText, tunedSteps, type TunedStep } from './tuning-info'

/** The furthest a key of any tuning lies from Equal, in cents, with a little room. */
const FURTHEST_CENTS = 145
/** A quarter tone: where the two fine lines of the large picture lie. */
const QUARTER_TONE = 50

/**
 * How far from the line of Equal a key is drawn, from -1 to 1. A root of the
 * distance: most tunings move a key by less than 20 cents, and that is what
 * one hears of them, while a few move some by a whole key.
 */
export function drawnAt(cents: number): number {
  return Math.sign(cents) * Math.sqrt(Math.min(1, Math.abs(cents) / FURTHEST_CENTS))
}

const MINI = { width: 58, height: 16, pitch: 5 }

/** The shape of a tuning in a row's height. It says nothing the row does not, so a reader passes it over. */
export function TuningMark({ tuning, className = '' }: { tuning: KeyTuningId; className?: string }) {
  const steps = useMemo(() => tunedSteps(tuning, 0), [tuning])
  const middle = MINI.height / 2
  return (
    <svg
      viewBox={`0 0 ${MINI.width} ${MINI.height}`}
      width={MINI.width}
      height={MINI.height}
      aria-hidden="true"
      className={`al-tuning-mark ${className}`}
      data-testid="tuning-mark"
    >
      <path className="al-tuning-mark__line" d={`M0 ${middle}H${MINI.width}`} />
      {steps.map(({ step, cents, laid }) => {
        const x = 1.5 + step * MINI.pitch
        const reach = drawnAt(cents) * (middle - 0.5)
        const near = Math.abs(cents) < 1
        return (
          <path
            key={step}
            className="al-tuning-mark__step"
            data-off={laid ? undefined : ''}
            // A key that lies as in Equal is a dot on the line.
            d={near ? `M${x} ${middle - 1}V${middle + 1}` : `M${x} ${middle}V${(middle - reach).toFixed(2)}`}
          />
        )
      })}
    </svg>
  )
}

const LARGE = { width: 290, height: 130, left: 26, pitch: 22, middle: 43, reach: 38, cents: 95, keys: 103, keyHeight: 26 }
/** The keys above the root that are black where the root is C: which of them are depends on the root. */
const BLACK = new Set([1, 3, 6, 8, 10])

/** What the large picture says to a reader that cannot see it. */
export function pictureWords(steps: readonly TunedStep[]): string {
  return `Cents from Equal: ${steps
    .filter(({ laid }) => laid)
    .map(({ name, cents }) => `${name} ${centsText(cents)}`)
    .join(', ')}`
}

interface TuningPictureProps {
  tuning: KeyTuningId
  /** The pitch class the picture starts on. */
  root: number
  /** The keys above the root that sound now. */
  lit?: ReadonlySet<number>
  /** The key the pointer or a finger is on; null as it leaves. */
  onPoint?: (step: number | null) => void
}

/** The large picture: the keys from the root up, how far each lies from Equal, and which of them sound. */
export function TuningPicture({ tuning, root, lit, onPoint }: TuningPictureProps) {
  const steps = useMemo(() => tunedSteps(tuning, root), [tuning, root])
  const { width, height, left, pitch, middle, reach } = LARGE
  const quarter = drawnAt(QUARTER_TONE) * reach
  return (
    <svg
      viewBox={`0 0 ${width} ${height}`}
      role="img"
      aria-label={pictureWords(steps)}
      className="al-tuning-picture"
      data-testid="tuning-picture"
      onPointerLeave={() => onPoint?.(null)}
    >
      <g className="al-tuning-picture__scale">
        <path d={`M${left} ${middle - quarter}H${width}M${left} ${middle + quarter}H${width}`} data-fine="" />
        <path d={`M${left} ${middle}H${width}`} />
        <text x={left - 5} y={middle - quarter + 3}>+50</text>
        <text x={left - 5} y={middle + 3}>0</text>
        <text x={left - 5} y={middle + quarter + 3}>−50</text>
      </g>
      {steps.map(({ step, name, cents, laid }) => {
        const x = left + pitch * (step + 0.5)
        const y = middle - drawnAt(cents) * reach
        const sounds = lit?.has(step) ?? false
        return (
          <g
            key={step}
            className="al-tuning-picture__key"
            data-off={laid ? undefined : ''}
            data-root={step === 0 ? '' : undefined}
            data-lit={sounds ? '' : undefined}
            data-black={BLACK.has((root + step) % 12) ? '' : undefined}
            data-testid={`tuning-key-${step}`}
            onPointerEnter={() => onPoint?.(step)}
            onPointerDown={() => onPoint?.(step)}
          >
            {/* The whole column answers the pointer. */}
            <rect className="al-tuning-picture__column" x={left + pitch * step} y={0} width={pitch} height={height} />
            <path className="al-tuning-picture__stem" d={`M${x} ${middle}V${y.toFixed(2)}`} />
            <circle className="al-tuning-picture__dot" cx={x} cy={y.toFixed(2)} r={sounds ? 4.6 : 3.2} />
            {laid && (
              <text className="al-tuning-picture__cents" x={x} y={LARGE.cents}>
                {centsText(cents)}
              </text>
            )}
            <rect className="al-tuning-picture__cap" x={x - pitch / 2 + 0.75} y={LARGE.keys} width={pitch - 1.5} height={LARGE.keyHeight} rx={2.5} />
            <text className="al-tuning-picture__name" x={x} y={LARGE.keys + LARGE.keyHeight / 2 + 3.8}>
              {name}
            </text>
          </g>
        )
      })}
    </svg>
  )
}
