// An effect with a Listen switch plays, while it is on, only what the effect
// takes away: a way to tune it by ear. The switch is kept with the piece like
// any other knob, so an export made with it on holds that and not the sound.
// This says so in a line, for the Export panel and for whoever asked for the
// export without looking at the plate.

import { MASTER_OWNER, allDevices, type Score } from '@kieranklaassen/live-mix'

import { INPUT_TRACK, SYNTH_TRACK, soundStripOwner } from '@/audio/arrangement-score'
import { soundsOf } from './arrangement'

/** The effects that have such a switch: the parameter it is, and the name on the plate. */
const LISTENERS: Readonly<Record<string, { param: string; name: string }>> = {
  tamer: { param: 'listen', name: 'Tamer' },
}

const MASTER = 'the Master'

function listed(words: readonly string[]): string {
  if (words.length <= 2) return words.join(' and ')
  return `${words.slice(0, -1).join(', ')} and ${words[words.length - 1]}`
}

/**
 * Where an export of `score` holds only what an effect takes away, because
 * its Listen is on, in one line; null when it does nowhere.
 *
 * A bypassed effect is out of the path, switch and all. The mic is never in
 * a file, and the keys are only when something plays them without a hand
 * (`keysInFile`). A sound no stroke plays through changes nothing either.
 */
export function listenNote(score: Score, { keysInFile = false }: { keysInFile?: boolean } = {}): string | null {
  const sounds = soundsOf(score).filter((sound) => sound.strokes > 0)
  const places = new Map<string, Set<string>>()
  for (const { owner, slot, device } of allDevices(score)) {
    const listener = LISTENERS[device.deviceId]
    if (!listener || slot !== 'insert' || device.bypass) continue
    if (!((device.params[listener.param] ?? 0) >= 0.5)) continue
    let where: string[]
    if (owner === MASTER_OWNER) where = [MASTER]
    else if (owner === SYNTH_TRACK) where = keysInFile ? ['Keys'] : []
    else if (owner === INPUT_TRACK) where = []
    else {
      where = sounds
        .filter((sound) => soundStripOwner(score, sound.sampleId) === owner)
        .map((sound) => `“${sound.name}”`)
    }
    if (where.length === 0) continue
    const named = places.get(listener.name) ?? new Set<string>()
    for (const place of where) named.add(place)
    places.set(listener.name, named)
  }
  if (places.size === 0) return null
  // In the order the sound goes: the channels, then the Master they all arrive at.
  const inOrder = (where: ReadonlySet<string>) => [
    ...[...where].filter((place) => place !== MASTER),
    ...(where.has(MASTER) ? [MASTER] : []),
  ]
  const said = [...places].map(
    ([name, where]) =>
      `Listen is on in the ${name} on ${listed(inOrder(where))}: this export holds only what the ${name} takes away there.`,
  )
  return `${said.join(' ')} For the sound itself, turn Listen off and export again.`
}
