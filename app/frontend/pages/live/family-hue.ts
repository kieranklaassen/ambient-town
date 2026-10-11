import { soundFamily } from '@/audio/families'

/**
 * The class a sound's glyph wears where the sound is of a family that has a
 * group of its own in the Samples list (a factory bass, drum loop or glitch
 * loop): the stylesheet gives it that family's colour, the one on the
 * family's chip, in place of its kind's. Nothing for any other sound.
 */
export function familyHueClass(sampleId: number): string {
  const family = soundFamily(sampleId)
  return family ? `al-family--${family}` : ''
}
