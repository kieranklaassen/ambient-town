// The tunings (docs/tuning.md): which there are and what each does, what the
// piece and everything in it are tuned in now, and setting that for the piece
// or for one instrument alone, as the list of tunings on the page does.

import type { JsonSchema } from '@kieranklaassen/live-mix'
import { KEY_TUNINGS, KEY_TUNING_LABELS, KEY_TUNING_NOTES, KEY_TUNING_SCALES, isKeyTuningId, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { isNativeDeviceId } from '@kieranklaassen/live-mix/native'

import { KEYS_TUNED, soundTuned, tunesInstrument, tunesSound, tuningsOf, type OwnTuning, type Tunes } from '@/audio/own-tuning'
import { NOTE_NAMES } from '@/audio/play-tools'
import type { TuningHeard } from '@/audio/tuning-phrase'
import { tunedSteps, tunesNote, tuningKind } from '@/pages/live/tuning-info'

import type { AgentHost } from '../host'
import { choice, fail, object, round, type AgentTool } from '../tool'
import { SOUND_ID, findSound, needEngine } from './shared'

/** What is written in place of a tuning to have none of one's own. */
const AS_PIECE = 'as-piece'
const PLACES = ['piece', 'keys', 'sound'] as const
type Place = (typeof PLACES)[number]

const ROOT: JsonSchema = { type: ['integer', 'null'], minimum: 0, maximum: 11 }

const described = (tuning: KeyTuningId, root: number) => ({
  tuning,
  tuningName: KEY_TUNING_LABELS[tuning],
  // Equal is the same from every note.
  ...(tuning === 'equal' ? {} : { root, rootName: NOTE_NAMES[root] }),
})

/** What a tuning does to something, where that is not to move each of its notes. */
function reach(tunes: Tunes, name: string) {
  const note = tunesNote(tunes, name)
  return note ? { tunes, note } : {}
}

const tunesKeys = (instrumentId: string) => tunesInstrument(instrumentId, isNativeDeviceId(instrumentId))

const scoreOf = (host: AgentHost) => tuningsOf(host.arrangement.document.score)

function describePiece(host: AgentHost) {
  const { piece } = scoreOf(host)
  const key = host.state().scale.root
  return { ...described(piece.tuning, piece.root), ...(piece.tuning === 'equal' ? {} : { rootFollowsTheKey: host.arrangement.snapshot.tuningRoot === null, key: NOTE_NAMES[key] }) }
}

/** What one instrument is in: its own tuning, or none. */
function describeOwn(host: AgentHost, own: OwnTuning | undefined) {
  const { piece } = scoreOf(host)
  if (!own) return { own: false }
  return {
    own: true,
    ...described(own.tuning, own.root ?? piece.root),
    ...(own.root === undefined && own.tuning !== 'equal' ? { rootFollowsThePiece: true } : {}),
    ...(own.preset ? { cameWithThePreset: true } : {}),
  }
}

function describeKeys(host: AgentHost) {
  const { instrumentId } = host.state()
  return { instrument: instrumentId, ...describeOwn(host, scoreOf(host).own[KEYS_TUNED]), ...reach(tunesKeys(instrumentId), 'The instrument') }
}

function describeSound(host: AgentHost, soundId: number) {
  const sound = findSound(host, soundId)
  const recipe = host.made.sound(soundId)
  const own = scoreOf(host).own[soundTuned(soundId)]
  const madeIn = recipe?.patch.tuning
  return {
    soundId,
    name: sound.name,
    ...describeOwn(host, own),
    // A recipe that names a tuning is played in that one until the sound is given its own here.
    ...(!own && isKeyTuningId(madeIn) ? { madeIn } : {}),
    ...reach(tunesSound(soundId, recipe), sound.name),
  }
}

/** The painted sounds that have a tuning of their own. */
function ownSounds(host: AgentHost) {
  const { own } = scoreOf(host)
  return host.arrangement.snapshot.sounds.filter(({ sampleId }) => own[soundTuned(sampleId)]).map(({ sampleId }) => describeSound(host, sampleId))
}

/** How a tuning is laid: every key by its distance from Equal, and which of them are its own. */
function describeTuning(tuning: KeyTuningId) {
  const steps = tunedSteps(tuning, 0)
  const all = steps.every(({ laid }) => laid)
  return {
    tuning,
    name: KEY_TUNING_LABELS[tuning],
    kind: tuningKind(tuning).label,
    about: KEY_TUNING_NOTES[tuning].about,
    ...(KEY_TUNING_SCALES[tuning] ? { setsScale: KEY_TUNING_SCALES[tuning] } : {}),
    centsFromEqual: steps.map(({ cents }) => round(cents, 1)),
    ...(all ? {} : { itsKeys: steps.filter(({ laid }) => laid).map(({ step }) => step) }),
  }
}

export const tuningTools: AgentTool[] = [
  {
    name: 'list_tunings',
    title: 'List the tunings, and what is in which',
    description:
      'All the tunings with their kind, what one hears in each and how far each of the twelve keys from the root up lies from Equal, in cents (itsKeys: the keys above the root it is laid on, where that is not all twelve; setsScale: the scale the piece goes to with it). First what is tuned in what now: the piece and its root, the instrument on Keys, and every painted sound that has a tuning of its own. What has none of its own follows the piece.',
    area: 'playing',
    input: object({ soundId: { ...SOUND_ID, description: 'Also say what this sound is in.' } }),
    readOnly: true,
    run: (args: { soundId?: number }, host) => ({
      piece: describePiece(host),
      keys: describeKeys(host),
      soundsWithTheirOwn: ownSounds(host),
      ...(args.soundId === undefined ? {} : { sound: describeSound(host, args.soundId) }),
      tunings: KEY_TUNINGS.map(describeTuning),
    }),
  },
  {
    name: 'set_tuning',
    title: 'Tune the piece, or one instrument alone',
    description: `Sets a tuning and the note it is built on. of: "piece" (the keys, the chords and every sound that plays notes and has no tuning of its own), "keys" (the instrument on Keys alone) or "sound" (one painted sound alone, with soundId). tuning is an id from list_tunings; "${AS_PIECE}" gives up the one an instrument or a sound has of its own. root is 0 (C) to 11 (B), or null to follow: the piece's follows the key, an instrument's own follows the piece's root. Left out, the root stays as it is. A tuning laid on a scale moves the piece to that scale when the piece takes it, and never when one instrument does. Kits and sounds without notes are not tuned; the Felt piano, Thesis and hosted plug-ins play the nearest whole key. A painted sound is rendered again a moment after. One undo step.`,
    area: 'playing',
    input: object(
      {
        of: choice('What is tuned.', PLACES),
        soundId: SOUND_ID,
        tuning: choice('A tuning, or as-piece for none of its own. Left out, only the root changes.', [...KEY_TUNINGS, AS_PIECE]),
        root: { ...ROOT, description: 'The note it is built on, 0 (C) to 11 (B); null follows.' },
      },
      ['of'],
    ),
    run: async (args: { of: Place; soundId?: number; tuning?: KeyTuningId | typeof AS_PIECE; root?: number | null }, host) => {
      if (args.tuning === undefined && args.root === undefined) fail('Give tuning, root or both.')
      if (args.of === 'sound' && args.soundId === undefined) fail('Give soundId: the sound to tune.')
      if (args.of !== 'sound' && args.soundId !== undefined) fail(`soundId goes with of "sound", and this is of the ${args.of}.`)

      if (args.of === 'piece') {
        if (args.tuning === AS_PIECE) fail('The piece follows nothing: give it a tuning, equal for the usual one.')
        const tuning = args.tuning ?? host.arrangement.snapshot.tuning
        if (tuning === 'equal' && args.root != null) fail('Equal is the same from every note and has no root.')
        host.setTuning(tuning, undefined, args.root)
        await host.settle()
        return { piece: describePiece(host), scale: host.state().scale.scale }
      }

      const holder = args.of === 'keys' ? KEYS_TUNED : soundTuned(args.soundId!)
      const name = args.of === 'keys' ? 'The instrument on Keys' : findSound(host, args.soundId!).name
      const tunes = args.of === 'keys' ? tunesKeys(host.state().instrumentId) : tunesSound(args.soundId!, host.made.sound(args.soundId!))
      const was = scoreOf(host).own[holder]
      if (args.tuning === AS_PIECE) {
        if (args.root != null) fail(`${name} is to follow the piece, and has no root of its own then.`)
        host.setOwnTuning(holder, null)
      } else {
        // Giving one up is always allowed; giving one to what no tuning moves would be kept and never heard.
        if (tunes === 'drums' || tunes === 'none') fail(tunesNote(tunes, name)!)
        const tuning = args.tuning ?? was?.tuning
        if (tuning === undefined) fail(`${name} has no tuning of its own whose root could change. Give tuning too.`)
        if (tuning === 'equal' && args.root != null) fail('Equal is the same from every note and has no root.')
        const root = tuning === 'equal' ? null : args.root === undefined ? (was?.root ?? null) : args.root
        host.setOwnTuning(holder, { tuning, ...(root === null ? {} : { root }) })
      }
      await host.settle()
      return { ...(args.of === 'keys' ? { keys: describeKeys(host) } : { sound: describeSound(host, args.soundId!) }), piece: describePiece(host) }
    },
  },
  {
    name: 'audition_tuning',
    title: 'Play a chord or a scale in a tuning',
    description:
      'Plays a chord, or the keys up and down over a low root, in a tuning beside the piece, for the person to hear before it is taken: what the play cells of the list of tunings do. Nothing is set. on is what it is heard on: the instrument on Keys, one painted sound\'s instrument (with soundId), or a plain held tone, where a wide third beats and a pure one stands still. Where a tuning does not show on the instrument (a kit, whole keys, a plug-in) it is the plain tone, and the answer says so. It is as loud as the browser\'s previews. stop_audition stops it. You cannot hear it: list_tunings gives the cents.',
    area: 'playing',
    input: object(
      {
        tuning: choice('A tuning.', KEY_TUNINGS),
        heard: choice('A chord (the usual), or the scale.', ['chord', 'scale']),
        root: { ...ROOT, description: 'The note it is built on; left out or null, the piece\'s root.' },
        on: choice('What it is heard on. Left out, the instrument on Keys.', ['keys', 'sound', 'plain']),
        soundId: SOUND_ID,
      },
      ['tuning'],
    ),
    needsAudio: true,
    run: async (args: { tuning: KeyTuningId; heard?: TuningHeard; root?: number | null; on?: 'keys' | 'sound' | 'plain'; soundId?: number }, host) => {
      needEngine(host)
      const on = args.on ?? (args.soundId === undefined ? 'keys' : 'sound')
      if (on === 'sound' && args.soundId === undefined) fail('Give soundId: the sound whose instrument it is heard on.')
      if (on !== 'sound' && args.soundId !== undefined) fail('soundId goes with on "sound".')
      const root = args.root ?? scoreOf(host).piece.root
      const heard = args.heard ?? 'chord'
      const where = on === 'sound' ? findSound(host, args.soundId!).id : on
      const heardOn = host.previewTuning({ heard, tuning: args.tuning, root, scale: host.state().scale.scale }, where)
      await host.settle()
      return {
        playing: heard,
        ...described(args.tuning, root),
        heardOn: heardOn === 'plain' ? 'a plain tone' : on === 'sound' ? findSound(host, args.soundId!).name : 'the instrument on Keys',
        ...(heardOn === 'plain' && on !== 'plain' ? { note: 'A tuning does not show on that instrument, so it is heard on a plain tone.' } : {}),
      }
    },
  },
]
