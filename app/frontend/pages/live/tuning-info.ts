import { KEY_TUNING_NOTES, KEY_TUNING_SCALES, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { infoText } from '@kieranklaassen/live-mix/react'

import { SCALES } from '@/audio/play-tools'

/** The name of the scale a tuning is laid on, where picking it for the piece sets one. */
export function tuningScaleName(tuning: KeyTuningId): string | null {
  const scale = KEY_TUNING_SCALES[tuning]
  return SCALES.find(({ id }) => id === scale)?.label ?? null
}

/** What the tuning picker's info entry says, for the tuning picked. */
export function tuningInfo(tuning: KeyTuningId): string {
  return infoText(KEY_TUNING_NOTES[tuning].about)
}
