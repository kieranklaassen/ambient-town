import type { SoundKind } from '@kieranklaassen/live-mix'
import { SOUND_KIND_LABELS } from '@kieranklaassen/live-mix/react'

import { endsInTime } from '@/audio/factory-sounds'
import { soundFamily } from '@/audio/families'

/**
 * The class a sound's glyph wears where the sound is of a family that has a
 * group of its own in the Samples list (a factory bass, drum loop or glitch
 * loop): the stylesheet gives it that family's colour, the one on the
 * family's chip, in place of its kind's. Nothing for any other sound, nor
 * for what has no sample (the keys, a cue whose sound is not a sample's).
 */
export function familyHueClass(sampleId: number | null): string {
  const family = sampleId === null ? undefined : soundFamily(sampleId)
  return family ? `al-family--${family}` : ''
}

/** The colour a sound is known by before it is on the field: its family's where it has one, else its kind's, as its glyph and its chip have. */
export function kindHue(kind: SoundKind, sampleId: number | null): string {
  return `var(--al-kind-${(sampleId === null ? undefined : soundFamily(sampleId)) ?? kind})`
}

/**
 * What a sound's kind is called where one sound is named: the bank's word for
 * the kind, but for a beat that keeps time and ends, a drum fill. The bank
 * files a fill with the beat loops, and it is no loop: a stroke plays it once.
 */
export function soundKindLabel(kind: SoundKind, sampleId: number | null): string {
  return kind === 'beat' && sampleId !== null && endsInTime(sampleId) ? 'Fill' : SOUND_KIND_LABELS[kind]
}
