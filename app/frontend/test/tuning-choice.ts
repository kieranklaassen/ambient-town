// The tuning of a piece as the page hands it to the cells that choose one,
// for the tests of what those cells stand in.

import type { KeyTuningId } from '@kieranklaassen/live-mix/dsp'

import type { ScaleLock } from '@/audio/play-tools'
import type { TuningChoice, TuningPick } from '@/pages/live/tuning-picker'

export function pieceTuningChoice(
  tuning: KeyTuningId = 'equal',
  { root = null, scale = { root: 0, scale: 'major' }, onPick = () => {} }: { root?: number | null; scale?: ScaleLock; onPick?: (next: TuningPick) => void } = {},
): TuningChoice {
  return {
    of: null,
    picked: { tuning, root },
    piece: { tuning, root: root ?? scale.root },
    scale,
    onPick: (next) => next && onPick(next),
    hearing: null,
  }
}
