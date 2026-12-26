// Playing the instrument: notes through the same router the keys and MIDI
// use (so the scale lock and the latch apply to the agent too), and the
// chord loop, which is the arrangement's: a chord swapped here is saved and
// undone like a stroke moved.

import { FINGER_AXES, FINGER_BEND_MAX, type FingerAxis, type JsonSchema } from '@kieranklaassen/live-mix'
import { KEY_TUNINGS, KEY_TUNING_SCALES, isKitInstrument, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'

import {
  CHORD_FEELS,
  CHORD_LENGTHS,
  CHORD_OCTAVES,
  CHORD_RHYTHMS,
  CHORD_SLOTS,
  chordColours,
  chordKeyName,
  chordNames,
  chordPalette,
  generateChords,
  nudgeChord,
  withChord,
  withColour,
  withFeel,
  type ChordSetup,
} from '@/audio/chords'
import { NOTE_NAMES, SCALES, type NoteRouter, type ScaleId } from '@/audio/play-tools'

import type { AgentHost } from '../host'
import {
  boolean,
  choice,
  fail,
  integer,
  list,
  number,
  object,
  type AgentTool,
} from '../tool'
import { FINGERS, FINGERS_BRIEF, pressAlong, withFingers } from './finger-notes'
import { needEngine } from './shared'

/** The router keeps each input's presses apart by this name, as it does for the keys and MIDI. */
const AGENT_INPUT = 'agent'
const PHRASE_MAX_SEC = 120

/** The tunings that bring a scale of their own, as the description says them: "slendro (major-pentatonic), ...". */
const TUNED_SCALES = Object.entries(KEY_TUNING_SCALES)
  .map(([tuning, scale]) => `${tuning} (${scale})`)
  .join(', ')

const MIDI_NOTE = integer('MIDI note number: 60 is middle C.', { minimum: 0, maximum: 127 })

/**
 * What the agent has down on one router, and the phrase it still has to play. A note is down for
 * as long as any press of it lasts: a phrase can repeat a note before its last one has ended, or
 * play one the agent is holding, and the earlier press ending must not cut the later one short.
 */
interface Hands {
  down: Map<number, Set<symbol>>
  /** The note that sounds for each that is down, as the router names it: the scale lock and the latch may make it another. */
  sounds: Map<number, number>
  /** The notes of a phrase with a finger on them: how to let go of each. */
  bent: Set<() => void>
  timers: Set<ReturnType<typeof setTimeout>>
}

const hands = new WeakMap<NoteRouter, Hands>()

function handsOn(router: NoteRouter): Hands {
  let own = hands.get(router)
  if (!own) {
    own = { down: new Map(), sounds: new Map(), bent: new Set(), timers: new Set() }
    hands.set(router, own)
  }
  // An instrument that was swapped let go of the keys that were down, the agent's too: those are held no longer.
  for (const note of [...own.down.keys()]) if (!router.holds(AGENT_INPUT, note)) own.down.delete(note)
  return own
}

/** Strikes the note, again if it is already down, and answers with this press of it. */
function press(router: NoteRouter, note: number, gain: number | null): symbol {
  const own = handsOn(router)
  const presses = own.down.get(note) ?? new Set()
  if (presses.size > 0) router.release(AGENT_INPUT, note)
  const pressed = Symbol(note)
  own.down.set(note, presses.add(pressed))
  const sounds = router.press(AGENT_INPUT, note, gain)
  if (sounds === null) own.sounds.delete(note)
  else own.sounds.set(note, sounds)
  return pressed
}

/** Ends one press of the note, which sounds on while another lasts; with no press named, ends them all. */
function release(router: NoteRouter, note: number, pressed?: symbol): void {
  const own = handsOn(router)
  const presses = own.down.get(note)
  if (!presses) return
  if (pressed && (!presses.delete(pressed) || presses.size > 0)) return
  own.down.delete(note)
  router.release(AGENT_INPUT, note)
}

/** Lets go of everything the agent holds and forgets the rest of its phrase. */
export function releaseAgentNotes(router: NoteRouter): number {
  const own = handsOn(router)
  for (const timer of own.timers) clearTimeout(timer)
  own.timers.clear()
  const held = own.down.size + own.bent.size
  for (const letGo of own.bent) letGo()
  own.bent.clear()
  for (const note of [...own.down.keys()]) release(router, note)
  return held
}

/** One note of a phrase the agent plays: when it starts, from now, and how long it is held. */
export interface PhraseNote {
  note: number
  atSec?: number
  durSec: number
  gain?: number
  /** What the finger on it does, as it was given (`fingersFrom`). */
  fingers?: unknown
}

/** What a phrase is given as: play_notes takes it, and so does whatever plays one to listen to it. */
const phraseNotes = (fingers: JsonSchema) =>
  list(
    'The phrase.',
    object(
      {
        note: MIDI_NOTE,
        atSec: number('Seconds from now (default 0).', { minimum: 0, maximum: PHRASE_MAX_SEC }),
        durSec: number('How long the note is held.', { exclusiveMinimum: 0, maximum: PHRASE_MAX_SEC }),
        gain: number('Velocity, 0 to 1.', { minimum: 0, maximum: 1 }),
        fingers,
      },
      ['note', 'durSec'],
    ),
    { minItems: 1, maxItems: 256 },
  )

export const PHRASE_NOTES = phraseNotes(FINGERS)
/** The same, for a tool the model is sent with every message. */
export const PHRASE_NOTES_BRIEF = phraseNotes(FINGERS_BRIEF)

/**
 * Plays a phrase on the instrument in real time, and answers at once with
 * how long it is: each note is pressed and let go by a timer of its own.
 */
export function playPhrase(router: NoteRouter, notes: readonly PhraseNote[]): number {
  const own = handsOn(router)
  let lengthSec = 0
  for (const { note, atSec = 0, durSec, gain, fingers } of withFingers(notes)) {
    const endSec = Math.min(PHRASE_MAX_SEC, atSec + durSec)
    lengthSec = Math.max(lengthSec, endSec)
    const at = (seconds: number, act: () => void) => {
      const timer = setTimeout(() => {
        own.timers.delete(timer)
        act()
      }, seconds * 1000)
      own.timers.add(timer)
    }
    let letGo = () => {}
    const start = () => {
      if (!fingers) {
        const pressed = press(router, note, gain ?? null)
        letGo = () => release(router, note, pressed)
        return
      }
      const lift = pressAlong(router, AGENT_INPUT, note, gain ?? null, fingers)
      own.bent.add(lift)
      letGo = () => {
        if (own.bent.delete(lift)) lift()
      }
    }
    if (atSec === 0) start()
    else at(atSec, start)
    at(endSec, () => letGo())
  }
  return lengthSec
}

function describePlayTools(host: AgentHost) {
  const state = host.state()
  return {
    latch: state.latch,
    heldNotes: state.latched,
    scaleLock: {
      on: state.scaleOn,
      // A kit's keys are drums, not pitches: the lock leaves them alone, or the drums on the keys outside the scale could not be played.
      ...(state.scaleOn && isKitInstrument(state.instrumentId) ? { skippedFor: 'a kit: its keys are drums' } : {}),
      root: state.scale.root,
      rootName: NOTE_NAMES[state.scale.root],
      scale: state.scale.scale,
      tuning: host.arrangement.snapshot.tuning,
    },
    computerKeys: state.computerKeys,
  }
}

const SLOT = integer('A place in the loop: 0 is the first chord, 3 the fourth.', { minimum: 0, maximum: 3 })
const DEGREE = integer('A chord of the key as a scale degree: 0 is the home chord, 6 the seventh.', {
  minimum: 0,
  maximum: 6,
})

function describeChords(host: AgentHost) {
  const state = host.state()
  const { chords, scale } = state
  const names = chordNames(chords, scale, state.chordHold)
  return {
    playing: state.chordsPlaying,
    key: chordKeyName(scale),
    feel: chords.feel,
    rhythm: chords.rhythm,
    length: chords.length,
    octave: chords.octave,
    chords: CHORD_SLOTS.map((slot) => ({
      slot,
      degree: chords.degrees[slot],
      name: names[slot].detail,
      colour: chords.colours[slot],
    })),
    /** The place that sounds now; null while the chords do not play. */
    sounding: state.chordStep >= 0 ? state.chordStep : null,
    hold: state.chordHold,
    target: state.chordTarget,
    drift: state.chordDrift,
    colours: chordColours(chords.feel).map((colour) => ({ id: colour.value, label: colour.label })),
  }
}

/** The seven chords a place could take, nearest relatives side by side, as the panel's row of swaps lays them out. */
function describePalette(host: AgentHost, slot: number) {
  const state = host.state()
  const after = state.chordHold === slot ? slot : undefined
  return chordPalette(state.chords, state.scale, slot, after).map((choice) => ({
    degree: choice.degree,
    name: choice.label,
    numeral: choice.numeral,
    notes: choice.notes,
    ...(choice.shared !== null ? { sharedNotes: choice.shared } : {}),
    ...(choice.current ? { current: true } : {}),
    ...(choice.used ? { usedElsewhere: true } : {}),
  }))
}

export const playingTools: AgentTool[] = [
  {
    name: 'note_on',
    title: 'Hold notes',
    description:
      'Presses notes on the instrument and holds them until note_off: what keys held down do. With the scale lock on a note outside the scale plays its neighbour; with the latch on, notes keep sounding after note_off until the latch is turned off. Good for a drone under the timeline. Swapping the instrument lets go of them, as it does of keys held down: "holding" in the answer is what is still down.',
    area: 'playing',
    input: object(
      {
        notes: list('The notes to hold.', MIDI_NOTE, { minItems: 1, maxItems: 16 }),
        gain: number('Velocity, 0 to 1 (default: the instrument\'s own key level).', { minimum: 0, maximum: 1 }),
      },
      ['notes'],
    ),
    needsAudio: true,
    run: async (args: { notes: number[]; gain?: number }, host) => {
      needEngine(host)
      for (const note of args.notes) press(host.noteRouter, note, args.gain ?? null)
      await host.settle()
      return { holding: [...handsOn(host.noteRouter).down.keys()].sort((a, b) => a - b), ...describePlayTools(host) }
    },
  },
  {
    name: 'note_off',
    title: 'Release notes',
    description:
      'Lets go of notes held with note_on, or with no notes of everything you hold, and stops a phrase play_notes is still playing. Notes the latch holds stay until set_play_tools turns the latch off.',
    area: 'playing',
    input: object({ notes: list('The notes to release (default: all of yours).', MIDI_NOTE, { maxItems: 128 }) }),
    run: async (args: { notes?: number[] }, host) => {
      const released = args.notes
        ? new Set(args.notes.filter((note) => handsOn(host.noteRouter).down.has(note))).size
        : releaseAgentNotes(host.noteRouter)
      if (args.notes) for (const note of args.notes) release(host.noteRouter, note)
      await host.settle()
      return { released, holding: [...handsOn(host.noteRouter).down.keys()].sort((a, b) => a - b), ...describePlayTools(host) }
    },
  },
  {
    name: 'bend_note',
    title: 'Bend, press or slide a held note',
    description:
      'Moves a note you hold with note_on, as a finger that stays on its key does: bend in semitones off the note, press how hard it lies on it, slide where on the key it is. It stays so until it is moved again or let go. Give what changes. An instrument without fingers plays on as it was (heard false): Sine has them. To play a phrase whose notes bend as they sound, give play_notes fingers instead.',
    area: 'playing',
    input: object(
      {
        note: MIDI_NOTE,
        bend: number('Semitones off the note; 0 is the note itself.', { minimum: -FINGER_BEND_MAX, maximum: FINGER_BEND_MAX }),
        press: number('How hard the finger lies on it, 0 to 1.', { minimum: 0, maximum: 1 }),
        slide: number('Where on the key it is, 0 to 1; 0.5 is where it rests.', { minimum: 0, maximum: 1 }),
      },
      ['note'],
    ),
    needsAudio: true,
    run: (args: { note: number } & Partial<Record<FingerAxis, number>>, host) => {
      const engine = needEngine(host)
      const own = handsOn(host.noteRouter)
      if (!own.down.has(args.note)) fail(`You do not hold note ${args.note}: hold it with note_on first.`)
      if (FINGER_AXES.every((axis) => args[axis] === undefined)) fail('Give bend, press or slide.')
      const sounds = own.sounds.get(args.note)
      if (sounds !== undefined) for (const axis of FINGER_AXES) if (args[axis] !== undefined) host.noteRouter.finger(sounds, axis, args[axis])
      return { note: args.note, heard: engine.fingers }
    },
  },
  {
    name: 'play_notes',
    title: 'Play a phrase',
    description: `Plays a phrase on the instrument in real time: each note starts atSec seconds from now and is held for durSec. Returns at once, while the phrase plays; note_off stops it. Up to ${PHRASE_MAX_SEC} seconds. It is a live performance: heard now, in an export only if still held, and not on the timeline until it is kept. keep_played, called once the phrase has ended, lays what was just played on the timeline as audio; create_sound makes a phrase a sound from its notes instead.`,
    area: 'playing',
    input: object({ notes: PHRASE_NOTES }, ['notes']),
    needsAudio: true,
    run: (args: { notes: PhraseNote[] }, host) => {
      needEngine(host)
      return { playing: args.notes.length, lengthSec: playPhrase(host.noteRouter, args.notes) }
    },
  },
  {
    name: 'set_play_tools',
    title: 'Latch, scale lock, the key and tuning',
    description: `The switches above the keyboard, and the key. latch: notes keep sounding after their key is let go, until the latch is turned off. scaleLock: keys, MIDI and your notes are snapped to the key. root and scale set the key itself, the key of the piece (root 0 = C to 11 = B; scales: ${SCALES.map((scale) => scale.id).join(', ')}): the chords are always in it, generated sounds are made again in it and the factory sounds are rendered and named there a moment after (list_sounds then gives their new names; uploads and takes stay as they are), it is saved with the arrangement, and changing it is an undo step. tuning is what the keys are tuned in, above the root (${KEY_TUNINGS.join(', ')}); ${TUNED_SCALES} set that scale too. It is saved and undone like the key, and given with root or scale the three are one undo step. A kit is never tuned, and hosted plug-ins and the Felt piano play the nearest key. computerKeys is the person's own switch (the N key; the usual key for it is M, which is the mixer here): on, the letters of their computer keyboard play notes; off, those letters are shortcuts (A the automate tool, S solo, W the whole loop). It changes nothing about your notes.`,
    area: 'playing',
    input: object({
      latch: boolean('Hold notes after release.'),
      scaleLock: boolean('Snap played notes to the scale.'),
      computerKeys: boolean('The person\'s computer keyboard plays notes (true) or its letters are shortcuts (false).'),
      root: integer('The key: 0 (C) to 11 (B).', { minimum: 0, maximum: 11 }),
      scale: choice('The scale.', SCALES.map((scale) => scale.id)),
      tuning: choice('The tuning of the keys, above the root.', KEY_TUNINGS),
    }),
    run: async (
      args: { latch?: boolean; scaleLock?: boolean; computerKeys?: boolean; root?: number; scale?: ScaleId; tuning?: KeyTuningId },
      host,
    ) => {
      if (Object.keys(args).length === 0) fail('Give latch, scaleLock, computerKeys, root, scale or tuning.')
      const state = host.state()
      const keyed = args.root !== undefined || args.scale !== undefined
      // A gamelan or maqam tuning brings its own scale: a root given beside it keeps that scale, and a scale given wins.
      const tuned = args.tuning !== undefined ? KEY_TUNING_SCALES[args.tuning] : undefined
      const key = keyed ? { root: args.root ?? state.scale.root, scale: args.scale ?? tuned ?? state.scale.scale } : undefined
      // A tuning and a key given together are one undo step.
      if (args.tuning !== undefined) host.setTuning(args.tuning, key)
      else if (key) host.setScale(key)
      if (args.scaleLock !== undefined) host.setScaleOn(args.scaleLock)
      if (args.latch !== undefined) host.setLatch(args.latch)
      if (args.computerKeys !== undefined) host.setComputerKeys(args.computerKeys)
      await host.settle()
      return describePlayTools(host)
    },
  },
  {
    name: 'get_chords',
    title: 'Read the chords',
    description:
      'The Chords panel as it stands: the four chords of the loop with their names and notes, the feel, rhythm, length and octave, which chord sounds, whether the loop is held on one chord or drifting (with drift on these are the chords as they sound now, drifted from the ones the piece keeps by its seed), and the place edits go to (target). With slot, also the seven chords of the key that place could take, in the order of the panel\'s row of swaps: a ring of thirds, so neighbours share two notes and a step sideways is the gentlest change; sharedNotes counts the notes a choice shares with the chord heard before it.',
    area: 'playing',
    input: object({ slot: { ...SLOT, description: 'Also list what this place could take.' } }),
    readOnly: true,
    run: (args: { slot?: number }, host) => ({
      ...describeChords(host),
      ...(args.slot !== undefined ? { choices: describePalette(host, args.slot) } : {}),
    }),
  },
  {
    name: 'set_chords',
    title: 'Set up the chords',
    description: `The Chords panel: a loop of four chords that plays the instrument in the scale bar's key, in time with the timeline. It is saved with the arrangement and each change is an undo step. feel: ${CHORD_FEELS.map((feel) => `${feel.id} ${feel.label}`).join(', ')} (choosing one brings its own rhythm, and colours the feel lacks move to its first). rhythm: ${CHORD_RHYTHMS.map((rhythm) => `${rhythm.value} ${rhythm.label}`).join(', ')}. length: ${CHORD_LENGTHS.map((length) => `${length.value} = ${length.bars} ${length.bars === 1 ? 'bar' : 'bars'} per chord`).join(', ')} (a bar is four beats at the field's tempo: 2 s at 120 bpm). octave: ${CHORD_OCTAVES.join(', ')}. degrees: the four chords as scale degrees 0 to 6 (0 is the home chord). colour puts one colour on all four chords, colours one on each; the result lists the colours the feel offers. playing starts or stops the loop. hold keeps the loop on the chord in that place (null lets it run again). drift lets one chord move on by itself each time the four come round: the second, third and fourth take turns and the first stays home. How they drift is drawn from the piece's seed (set_seed) and the round, so the same pass has the same chords every time it is played or exported; the piece keeps the chords the drift starts from, the panel and these tools show them as they sound now, and an edit is made to those. Turning drift off keeps the chords where they have drifted to.`,
    area: 'playing',
    input: object({
      feel: integer('A feel id.', { minimum: 0 }),
      colour: integer('A colour id of the feel, for all four chords.', { minimum: 0 }),
      colours: list('A colour id of the feel for each of the four chords.', integer('A colour id.', { minimum: 0 }), {
        minItems: 4,
        maxItems: 4,
      }),
      rhythm: integer('A rhythm id.', { minimum: 0 }),
      length: integer('A length id.', { minimum: 0 }),
      octave: integer('The octave the chords sit in.'),
      degrees: list('Four scale degrees, 0 to 6.', DEGREE, { minItems: 4, maxItems: 4 }),
      playing: boolean('Play the chords (needs audio running), or stop them.'),
      hold: {
        type: ['integer', 'null'],
        minimum: 0,
        maximum: 3,
        description: 'Keep the loop on the chord in this place, 0 to 3; null lets it run again.',
      },
      drift: boolean('One chord moves on by itself each time the four chords come round, drawn from the seed.'),
    }),
    run: async (
      args: {
        feel?: number
        colour?: number
        colours?: number[]
        rhythm?: number
        length?: number
        octave?: number
        degrees?: number[]
        playing?: boolean
        hold?: number | null
        drift?: boolean
      },
      host,
    ) => {
      if (Object.keys(args).length === 0) fail('Give something to change.')
      if (args.colour !== undefined && args.colours !== undefined) fail('Give colour or colours, not both.')
      const current = host.state().chords
      if (args.feel !== undefined && !CHORD_FEELS.some((feel) => feel.id === args.feel)) {
        fail(`There is no feel ${args.feel}. The feels are ${CHORD_FEELS.map((feel) => `${feel.id} (${feel.label})`).join(', ')}.`)
      }
      // One step at a time, each named as the panel names it, so undo walks back the same way.
      const steps: [ChordSetup, string][] = []
      let next = current
      const step = (changed: ChordSetup, label: string) => {
        if (changed === next) return
        next = changed
        steps.push([changed, label])
      }
      if (args.feel !== undefined && args.feel !== next.feel) step(withFeel(next, args.feel), 'Chord feel')
      const offered = chordColours(next.feel)
      const wanted = args.colours ?? (args.colour !== undefined ? CHORD_SLOTS.map(() => args.colour as number) : null)
      if (wanted) {
        const missing = wanted.find((colour) => !offered.some((entry) => entry.value === colour))
        if (missing !== undefined) {
          fail(`That feel has no colour ${missing}. It has ${offered.map((colour) => `${colour.value} (${colour.label})`).join(', ')}.`)
        }
        if (wanted.some((colour, slot) => colour !== next.colours[slot])) {
          step(
            wanted.reduce((setup, colour, slot) => withColour(setup, slot, colour), next),
            'Chord colour',
          )
        }
      }
      if (args.rhythm !== undefined && !CHORD_RHYTHMS.some((rhythm) => rhythm.value === args.rhythm)) {
        fail(`There is no rhythm ${args.rhythm}.`)
      }
      if (args.length !== undefined && !CHORD_LENGTHS.some((length) => length.value === args.length)) {
        fail(`There is no length ${args.length}.`)
      }
      if (args.octave !== undefined && !CHORD_OCTAVES.some((octave) => octave === args.octave)) {
        fail(`The chords sit in octave ${CHORD_OCTAVES.join(', ')}; ${args.octave} is not one of them.`)
      }
      const settings = {
        ...(args.rhythm !== undefined && args.rhythm !== next.rhythm ? { rhythm: args.rhythm } : {}),
        ...(args.length !== undefined && args.length !== next.length ? { length: args.length } : {}),
        ...(args.octave !== undefined && args.octave !== next.octave ? { octave: args.octave } : {}),
      }
      if (Object.keys(settings).length > 0) step({ ...next, ...settings }, 'Chord settings')
      if (args.degrees && args.degrees.some((degree, slot) => degree !== next.degrees[slot])) {
        step(
          args.degrees.reduce((setup, degree, slot) => withChord(setup, slot, degree), next),
          'Swap chord',
        )
      }
      // Drift is kept with the chords: the last step, so the settings above are what it drifts from.
      if (args.drift !== undefined && args.drift !== (next.drift === true)) {
        const { drift: _was, ...kept } = next
        step(args.drift ? { ...kept, drift: true } : kept, args.drift ? 'Drift on' : 'Drift off')
      }
      // Asked before anything is changed: a call that cannot play the chords does not set them up either.
      if (args.playing) needEngine(host)

      for (const [setup, label] of steps) host.setChords(setup, label)
      // The loop strikes its first chord as it starts, from the chords the page has drawn: it draws these first.
      if (args.playing && steps.length > 0) await host.settle()
      if (args.playing !== undefined) host.setChordsPlaying(args.playing)
      if (args.hold !== undefined) {
        await host.settle()
        const state = host.state()
        if (args.hold === null) {
          if (state.chordHold !== null) host.setChordHold(false)
        } else if (state.chordHold !== null) {
          // While the loop stays on a chord the four places are pads: a pick moves it there.
          if (state.chordHold !== args.hold) host.pickChord(args.hold)
        } else {
          // Hold takes the place edits go to, so that place is picked first.
          if (state.chordTarget !== args.hold) {
            host.pickChord(args.hold)
            await host.settle()
          }
          host.setChordHold(true)
        }
      }
      await host.settle()
      return describeChords(host)
    },
  },
  {
    name: 'swap_chord',
    title: 'Swap one chord',
    description:
      'Puts another chord of the key in one place of the loop while the other three stay: a press in the block\'s row of swaps, the arrows at its two ends, the [ and ] keys, or Shift+1 to Shift+7. Give degree (0 to 6) to name the chord, or step (-1 or 1) to move it one place round the ring to its nearest relative. Without slot it changes the target: the chord the loop is held on, else the one that sounds. get_chords with slot lists the choices and how many notes each shares with the chord before it. One undo step.',
    area: 'playing',
    input: object({
      slot: SLOT,
      degree: DEGREE,
      step: choice('Move one step round the ring instead: -1 or 1.', [-1, 1]),
    }),
    run: async (args: { slot?: number; degree?: number; step?: -1 | 1 }, host) => {
      if ((args.degree === undefined) === (args.step === undefined)) fail('Give degree or step, one of them.')
      const state = host.state()
      const slot = args.slot ?? state.chordTarget
      const next =
        args.degree !== undefined
          ? withChord(state.chords, slot, args.degree)
          : nudgeChord(state.chords, slot, args.step as number)
      if (next !== state.chords) host.setChords(next, 'Swap chord')
      await host.settle()
      return { slot, ...describeChords(host) }
    },
  },
  {
    name: 'generate_chords',
    title: 'Generate new chords',
    description:
      'Rolls four new chords in the current feel and key (the block\'s New four button), or with replace only the chord in that place, 0 to 3 (Any, at the end of the row of swaps). Returns their names. One undo step.',
    area: 'playing',
    input: object({ replace: { ...SLOT, description: 'Replace only the chord in this place.' } }),
    run: async (args: { replace?: number }, host) => {
      const state = host.state()
      const replace = args.replace ?? null
      host.setChords(
        { ...state.chords, degrees: generateChords(state.chords, state.scale, replace) },
        replace === null ? 'New chords' : 'Another chord',
      )
      await host.settle()
      return describeChords(host)
    },
  },
]
