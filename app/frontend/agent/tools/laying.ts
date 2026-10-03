// Laying an instrument on the field: a preset rendered playing the chords of
// the piece and put down as one stroke across the whole of it. Return on a
// preset in the browser and the agent's tool both come through here, so the
// stroke a person gets with a key an agent gets the same way.

import { chordRound } from '@/audio/chord-round'
import { chordNames, chordParameters } from '@/audio/chords'
import { freeName } from '@/audio/generated-sounds'
import { MADE_DEFAULT_PEAK_DB, playsSample } from '@/audio/made-render'
import { MADE_SOUND_MAX_NOTES, MADE_SOUND_MAX_SEC, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { LOOP_LENGTH_SEC } from '@/audio/tempo'
import { strokeAcross } from '@/pages/live/sample-drag'

import type { AgentHost } from '../host'
import { boolean, fail, object, string, type AgentTool } from '../tool'
import { renderAndKeep } from './making'
import { findPatch, findSound } from './shared'
import { describeSound } from './sounds'
import { describeIn } from './strokes'

/** The crossfade over the seam where the chords come round: short, the lead-in already carries the tail across. */
const SEAM_SEC = 0.1

/** What of a recipe is heard: two that agree here render the same sound, whatever they are called. */
function whatSounds(sound: MadeSound): string {
  const { patch, notes, source, durationSec, skipSec, loopCrossfadeSec, fadeOutSec, peakDb } = sound
  return JSON.stringify([patch.instrument, patch.effects, notes, source, durationSec, skipSec, loopCrossfadeSec, fadeOutSec, peakDb])
}

/**
 * Renders a preset playing the chords of the piece once round, keeps the
 * sound under Made and lays it as one stroke across the whole piece, on the
 * first rows free from the start to the end. One undo step for the stroke;
 * the sound stays under Made, like any that is made, and a preset laid again
 * while the chords are the same lays that sound again.
 */
export async function layPreset(host: AgentHost, patchId: string) {
  const { patch, type } = findPatch(host, patchId)
  if (type !== 'preset') {
    fail(`"${patchId}" is an effect chain: it has no instrument to lay. Name an instrument preset (list_patches).`)
  }
  const state = host.state()
  const lock = host.arrangement.snapshot.key
  // A sample instrument (granular synth, sampler) plays the brush, as it does on Keys.
  const sampled = playsSample(patch)
  if (sampled && !state.brush) {
    fail(`"${patch.name}" plays a sample: pick one as the brush first (set_brush), and it plays that.`)
  }
  const round = chordRound(chordParameters(state.chords, lock, state.chordHold), {
    bpm: host.arrangement.bpm,
    // No more chords than the piece has room for, and no longer than a made sound may be.
    maxSec: Math.min(MADE_SOUND_MAX_SEC, LOOP_LENGTH_SEC),
    maxNotes: MADE_SOUND_MAX_NOTES,
  })
  const names = chordNames(state.chords, lock).map((chord) => chord.label)
  const played = state.chordHold === null ? names.slice(0, round.chords) : [names[state.chordHold]]
  const recipe = (sampleId: number, name: string): MadeSound => ({
    sampleId,
    name,
    kind: 'pad',
    description: `${patch.name} playing the chords of the piece: ${played.join(', ')}.`,
    patch: { id: 'sound', name, category: 'made', description: '', instrument: patch.instrument, effects: patch.effects },
    notes: round.notes,
    source: sampled ? state.brush!.id : null,
    durationSec: round.durationSec,
    skipSec: round.leadSec,
    loopCrossfadeSec: SEAM_SEC,
    fadeOutSec: 0,
    peakDb: MADE_DEFAULT_PEAK_DB,
  })
  // Laid before with the chords as they are now: that sound again, not a second render of it under a new name.
  const wanted = whatSounds(recipe(0, ''))
  const before = host.made.snapshot.sounds.find((sound) => whatSounds(sound) === wanted)
  const sampleId = before?.sampleId ?? host.made.nextSampleId()
  const kept = before ?? recipe(sampleId, freeName(patch.name, sampleId, host.made.snapshot.sounds))
  const made = before ? { again: true } : await renderAndKeep(host, kept, false)
  const entry = findSound(host, sampleId)
  // Read now: the render took a while, and the field may have changed under it.
  const stroke = strokeAcross(
    { sampleId, name: entry.name, url: madeSoundUrl(sampleId) },
    host.arrangement.strokes,
    host.state().brushRows,
    kept.durationSec,
  )
  host.ensureSound(sampleId, entry.name, madeSoundUrl(sampleId))
  host.arrangement.commit([...host.arrangement.strokes, stroke], 'Lay across the piece')
  // The brush is what a sample instrument plays: it stays the sample this one was made from.
  if (!sampled) host.pickBrush(entry)
  host.select(stroke.id)
  await host.settle()
  const held = host.arrangement.strokes.find((other) => other.id === stroke.id) ?? stroke
  return {
    ...made,
    // As the sound is now, with its stroke on the field.
    ...describeSound(host, findSound(host, sampleId)),
    url: madeSoundUrl(sampleId),
    where: 'Browser, Samples, Made tab',
    chords: played,
    ...(round.chords < 4 && state.chordHold === null
      ? { note: `Only the first ${round.chords} of the four chords fit: a made sound is at most ${MADE_SOUND_MAX_SEC} s and ${MADE_SOUND_MAX_NOTES} notes, and no longer than the piece.` }
      : {}),
    stroke: describeIn(host)(held),
  }
}

export const layingTools: AgentTool[] = [
  {
    name: 'lay_preset',
    title: 'Lay an instrument across the piece',
    description:
      'Renders an instrument preset playing the chords of the piece (the Chords device\'s loop, in its feel and rhythm, once round), keeps that sound under Made and lays it as one stroke from the start of the piece to its end, on the first free rows: what Return on a preset in the browser does. The sound repeats inside the stroke without a seam, and is the brush afterwards. It is rendered from the chords and the key as they are now and does not follow them later: lay it again after a change. Laid again without one, the same sound gets a second stroke (`again` is true) and nothing is rendered. The stroke is one undo step. A preset of a sample instrument plays the brush.',
    area: 'strokes',
    input: object(
      {
        patchId: string('An instrument preset, from list_patches.'),
        load: boolean('Also load the preset onto Keys, as Return does (needs audio running). Default false.'),
      },
      ['patchId'],
    ),
    run: async (args: { patchId: string; load?: boolean }, host) => {
      if (args.load) {
        const { patch, type } = findPatch(host, args.patchId)
        if (type === 'preset' && host.engine()) await host.loadPreset(patch)
      }
      return layPreset(host, args.patchId)
    },
  },
]
