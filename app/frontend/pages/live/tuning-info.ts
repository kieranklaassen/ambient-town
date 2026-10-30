import { KEY_TUNING_SCALES, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { infoText } from '@kieranklaassen/live-mix/react'

import { SCALES } from '@/audio/play-tools'

/** What each tuning is and what it suits, as the info view of both tuning pickers says it of the one picked. */
export const TUNING_SUITS: Readonly<Record<KeyTuningId, string>> = {
  equal: 'Every key is the same step from the next, with A at 440 hertz: the tuning most music is played in today, and the one every piece starts in. It suits anything.',
  'by-ear':
    'Tunes each new note pure against the chord that is sounding, the way a cellist or a singer does. Held notes stay where they are and the root never moves. It suits drones and held chords.',
  just: 'Pure triads on I, IV and V of the key. It suits drones and held chords.',
  pythagorean: 'Pure fifths, stacked up from the root. It suits open fifths and melody.',
  meantone: 'Pure major thirds. It suits moving chords.',
  slendro: 'A gamelan tuning of five tones. It suits its own scale.',
  pelog: 'A gamelan tuning of seven tones. It suits its own scale.',
  rast: 'A maqam tuning: the third and the seventh are a quarter tone flat. It suits its own scale.',
  bayati: 'A maqam tuning: the second is a quarter tone flat. It suits its own scale.',
}

/** What the tuning picker's info entry says, for the tuning picked. */
export function tuningInfo(tuning: KeyTuningId): string {
  const scale = KEY_TUNING_SCALES[tuning]
  const label = scale && SCALES.find(({ id }) => id === scale)?.label
  return infoText(
    TUNING_SUITS[tuning],
    label
      ? `Picking it sets the scale to ${label} and keeps the root.`
      : 'Slendro, Pelog, Rast and Bayati each set the scale they are laid on when picked, and keep the root.',
    'On every tuning, hosted plug-ins and the Felt piano play the nearest key. Changing the tuning is an undo step.',
  )
}
