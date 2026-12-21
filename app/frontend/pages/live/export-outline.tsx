import { infoProps } from '@kieranklaassen/live-mix/react'

import { BOUNCE_FADE_SEC } from '@/audio/bounce'

import { exportLengthSec, fadeInFor, fadeInSecFor, type ExportSettings } from './export-settings'

/** The picture's own measures: it is stretched to the width it is given, so a length is a share of the width. */
const WIDTH = 1000
const HEIGHT = 24
/** What a tail that rings out and a loop that starts over take of the width: neither has a length to draw. */
const AFTER = 0.12
/** The three layers of a piece that comes in by layer, as they are painted: the highest at the top. */
const LAYERS = ['Top', 'Middle', 'Bottom']
/** Between two layers that come in one after the other, in the picture's own height. */
const LAYER_GAP = 1.5
const STEPS = 12

/** One turn of a fader that leaves and arrives gently, 0 to 1. */
const eased = (at: number) => (1 - Math.cos(Math.PI * Math.min(1, Math.max(0, at)))) / 2

/** A band about its own middle, from its left end to its right, as high at each place as `level` says. */
function band(from: number, to: number, middle: number, half: number, level: (at: number) => number, turns: readonly number[]): string {
  const places = [...new Set([from, ...turns.filter((at) => at > from && at < to), to])].sort((a, b) => a - b)
  const over = places.map((at) => `${at.toFixed(1)} ${(middle - half * level(at)).toFixed(2)}`)
  const under = places.map((at) => `${at.toFixed(1)} ${(middle + half * level(at)).toFixed(2)}`).reverse()
  return `M${over.join('L')}L${under.join('L')}Z`
}

export interface ExportOutline {
  /** The passes, and a fade-out's end, which are the piece playing. */
  body: string[]
  /** What is not a pass: a tail that rings out, or a loop as it starts over. */
  after: string | null
  /** Where one pass ends and the next starts, in the picture's own width. */
  joins: number[]
}

/** The file an export will write, as an outline of how loud it is from its start to its end. */
export function exportOutline(
  settings: Pick<ExportSettings, 'shape' | 'passes' | 'fadeIn' | 'fadeInSec'> & Partial<Pick<ExportSettings, 'fadeSec'>>,
): ExportOutline {
  const passes = exportLengthSec(settings.passes)
  const fade = settings.shape === 'fade-out' ? (settings.fadeSec ?? BOUNCE_FADE_SEC) : 0
  const wide = fade > 0 ? WIDTH : WIDTH * (1 - AFTER)
  const x = (sec: number) => (sec / (passes + fade)) * wide
  const end = x(passes)

  const fadeIn = fadeInFor(settings)
  const inSec = fadeInSecFor(settings)
  // By layer, each fade starts half-way through the one before: the third ends when all of it is there.
  const layers = fadeIn === 'layers' ? 3 : 1
  const each = fadeIn === 'off' ? 0 : inSec / (fadeIn === 'layers' ? 2 : 1)
  const high = (HEIGHT - LAYER_GAP * (layers - 1)) / layers
  // The lowest comes in first, then the top one, then the middle.
  const turn = layers === 3 ? [1, 2, 0] : [0]

  const body = turn.map((order, row) => {
    const starts = (order * each) / 2
    const level = (at: number) => {
      const up = each > 0 ? eased((at - x(starts)) / x(each)) : 1
      const down = fade > 0 && at > end ? 1 - eased((at - end) / (wide - end)) : 1
      return up * down
    }
    const steps = Array.from({ length: STEPS + 1 }, (_, step) => step / STEPS)
    const turns = [
      ...(each > 0 ? steps.map((step) => x(starts + each * step)) : []),
      ...(fade > 0 ? steps.map((step) => end + (wide - end) * step) : []),
    ]
    return band(x(starts), wide, row * (high + LAYER_GAP) + high / 2, high / 2, level, turns)
  })

  const steps = Array.from({ length: STEPS + 1 }, (_, step) => end + ((WIDTH - end) * step) / STEPS)
  const after =
    fade > 0
      ? null
      : settings.shape === 'loop'
        ? band(end, WIDTH, HEIGHT / 2, HEIGHT / 2, () => 1, [])
        : band(end, WIDTH, HEIGHT / 2, HEIGHT / 2, (at) => (1 - (at - end) / (WIDTH - end)) ** 2, steps)

  return {
    body,
    after,
    joins: Array.from({ length: Math.max(0, settings.passes - 1) }, (_, pass) => x(exportLengthSec(pass + 1))),
  }
}

/**
 * What an export will write, drawn: how it starts, its passes one after
 * another, and how it ends. Where it comes in by layer each has its name
 * before it. The same in words is its name and its entry in the info view.
 */
export default function ExportOutlinePicture({
  settings,
  words,
}: {
  settings: ExportSettings
  words: string
}) {
  const { body, after, joins } = exportOutline(settings)
  return (
    <div role="img" aria-label={words} className="al-outline" data-testid="export-outline" {...infoProps('The file', words)}>
      {body.length === LAYERS.length && (
        <span className="al-outline__layers" aria-hidden="true">
          {LAYERS.map((layer) => (
            <span key={layer}>{layer}</span>
          ))}
        </span>
      )}
      <svg viewBox={`0 0 ${WIDTH} ${HEIGHT}`} preserveAspectRatio="none" aria-hidden="true">
        {body.map((d, row) => (
          <path key={row} d={d} />
        ))}
        {after && <path className="al-outline__after" d={after} />}
        {joins.map((at) => (
          <line key={at} x1={at} x2={at} y1={0} y2={HEIGHT} />
        ))}
      </svg>
    </div>
  )
}
