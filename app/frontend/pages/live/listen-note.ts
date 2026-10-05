// An effect with a Listen switch plays, while it is on, only what the effect
// takes away: a way to tune it by ear. The switch is kept with the piece like
// any other knob, so an export made with it on holds that and not the sound.
// This says so in a line, for the Export panel and for whoever asked for the
// export without looking at the plate.

import { MASTER_OWNER, allDevices, findTrack, type Score, type ScoreStrip } from '@kieranklaassen/live-mix'

import { INPUT_TRACK, SYNTH_TRACK, brushTrackName, soundStripOwner } from '@/audio/arrangement-score'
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
 * Which strips an export has sound through, by owner, as the render gates
 * them: it carries each strip's mute and solo across (`bounce.ts`), and the
 * engine's solo is in place. A muted strip is silent. While any strip is
 * soloed, so is every strip that is not soloed itself and has no soloed strip
 * among the groups it plays through or among what plays through it. And a
 * strip is in the file only when every group it plays through is.
 *
 * The mic's strip is never in a render and the keys' only when something
 * plays them, so a solo left on either silences nothing there.
 */
function heardIn(score: Score, keysInFile: boolean): (owner: string) => boolean {
  const strips = new Map<string, { strip: ScoreStrip; parent: string | null }>()
  for (const host of [...score.tracks, ...score.groups]) {
    if (host.id === INPUT_TRACK || (host.id === SYNTH_TRACK && !keysInFile)) continue
    strips.set(host.id, {
      strip: host.strip,
      parent: host.destination.kind === 'group' ? host.destination.id : null,
    })
  }
  /** The groups a strip plays through, nearest first. */
  const above = (owner: string): string[] => {
    const groups: string[] = []
    for (let at = strips.get(owner)?.parent ?? null; at !== null && !groups.includes(at); ) {
      groups.push(at)
      at = strips.get(at)?.parent ?? null
    }
    return groups
  }
  const soloed = [...strips].filter(([, { strip }]) => strip.solo).map(([owner]) => owner)
  const open = (owner: string): boolean => {
    const strip = strips.get(owner)?.strip
    if (!strip) return true
    if (strip.mute) return false
    if (soloed.length === 0 || strip.soloSafe || strip.solo) return true
    return above(owner).some((group) => soloed.includes(group)) || soloed.some((other) => above(other).includes(owner))
  }
  return (owner) => strips.has(owner) && open(owner) && above(owner).every(open)
}

/**
 * Where an export of `score` holds only what an effect takes away, because
 * its Listen is on, in one line; null when it does nowhere.
 *
 * A bypassed effect is out of the path, switch and all. The mic is never in
 * a file, and the keys are only when something plays them without a hand
 * (`keysInFile`). A channel nothing of which is in the file changes nothing
 * either: a sound with no stroke that plays, and one that a mute or another
 * channel's solo silences.
 */
export function listenNote(score: Score, { keysInFile = false }: { keysInFile?: boolean } = {}): string | null {
  const heard = heardIn(score, keysInFile)
  const sounds = soundsOf(score).filter((sound) => {
    const track = findTrack(score, brushTrackName(sound.sampleId))
    // A muted stroke is left out of a render, as one that aged away is.
    return track?.kind === 'audio' && track.clips.some((clip) => !clip.muted) && heard(track.id)
  })
  const places = new Map<string, Set<string>>()
  for (const { owner, slot, device } of allDevices(score)) {
    const listener = LISTENERS[device.deviceId]
    if (!listener || slot !== 'insert' || device.bypass) continue
    if (!((device.params[listener.param] ?? 0) >= 0.5)) continue
    let where: string[]
    if (owner === MASTER_OWNER) where = [MASTER]
    else if (owner === SYNTH_TRACK) where = keysInFile && heard(SYNTH_TRACK) ? ['Keys'] : []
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
