/**
 * The effects a visitor can hear: one phrase rendered by the instrument with nothing on it,
 * and again through each of a few effects, and each of those effects' plates photographed.
 * A plate keeps its own colours whatever the theme, so there is one picture of each.
 */

import type { Picture } from './pictures'
import made from './effects/effects.json'

const sounds = import.meta.glob<string>('./effects/*.mp3', { eager: true, import: 'default' })
const plates = import.meta.glob<string>('./effects/*.avif', { eager: true, import: 'default' })

export interface Heard {
  id: string
  /** The effect, by the name the instrument gives it. */
  name: string
  kind: string
  /** What it does to the sound, in a sentence. */
  says: string
  sound: string
  seconds: number
}

function sound(file: string): string {
  const found = sounds[`./effects/${file}`]
  if (!found) throw new Error(`there is no sound ${file}`)
  return found
}

/** The phrase with nothing on it. */
export const DRY = { sound: sound(made.dry.file), seconds: made.dry.seconds, phrase: made.phrase.sound }

export const HEARD: Heard[] = made.effects.map((effect) => ({
  id: effect.id,
  name: effect.name,
  kind: effect.kind,
  says: effect.says,
  sound: sound(effect.file),
  seconds: effect.seconds,
}))

/** An effect's plate as the instrument draws it. They were photographed at twice their size. */
export function plate(id: string): Picture {
  const effect = made.effects.find((entry) => entry.id === id)
  const src = plates[`./effects/plate-${id}.avif`]
  if (!effect || !src) throw new Error(`there is no plate of ${id}`)
  return {
    src,
    width: effect.plate.width / 2,
    height: effect.plate.height / 2,
    alt: `The ${effect.name} plate: its knobs, and a display of what it does to the sound.`,
  }
}
