// Playing the instrument: notes through the same router the keys and MIDI
// use (so the scale lock and the latch apply to the agent too), and the
// generated chords.

import {
  CHORD_FEELS,
  CHORD_LENGTHS,
  CHORD_OCTAVES,
  CHORD_RHYTHMS,
  chordColours,
  chordNames,
  generateChords,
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
import { needEngine } from './shared'

/** The router keeps each input's presses apart by this name, as it does for the keys and MIDI. */
const AGENT_INPUT = 'agent'
const PHRASE_MAX_SEC = 120

const MIDI_NOTE = integer('MIDI note number: 60 is middle C.', { minimum: 0, maximum: 127 })

/** What the agent has down on one router, and the phrase it still has to play. */
interface Hands {
  down: Set<number>
  timers: Set<ReturnType<typeof setTimeout>>
}

const hands = new WeakMap<NoteRouter, Hands>()

function handsOn(router: NoteRouter): Hands {
  let own = hands.get(router)
  if (!own) {
    own = { down: new Set(), timers: new Set() }
    hands.set(router, own)
  }
  return own
}

function press(router: NoteRouter, note: number, gain: number | null): void {
  const own = handsOn(router)
  if (own.down.has(note)) router.release(AGENT_INPUT, note)
  own.down.add(note)
  router.press(AGENT_INPUT, note, gain)
}

function release(router: NoteRouter, note: number): void {
  if (handsOn(router).down.delete(note)) router.release(AGENT_INPUT, note)
}

/** Lets go of everything the agent holds and forgets the rest of its phrase. */
export function releaseAgentNotes(router: NoteRouter): number {
  const own = handsOn(router)
  for (const timer of own.timers) clearTimeout(timer)
  own.timers.clear()
  const held = own.down.size
  for (const note of [...own.down]) release(router, note)
  return held
}

function describePlayTools(host: AgentHost) {
  const state = host.state()
  return {
    latch: state.latch,
    heldNotes: state.latched,
    scaleLock: {
      on: state.scaleOn,
      root: state.scale.root,
      rootName: NOTE_NAMES[state.scale.root],
      scale: state.scale.scale,
    },
  }
}

function describeChords(host: AgentHost) {
  const state = host.state()
  return {
    playing: state.chordsPlaying,
    ...state.chords,
    names: chordNames(state.chords, state.scale).map((name) => name.detail),
    key: `${NOTE_NAMES[state.scale.root]} ${state.scale.scale}`,
  }
}

export const playingTools: AgentTool[] = [
  {
    name: 'note_on',
    title: 'Hold notes',
    description:
      'Presses notes on the instrument and holds them until note_off: what keys held down do. With the scale lock on a note outside the scale plays its neighbour; with the latch on, notes keep sounding after note_off until the latch is turned off. Good for a drone under the timeline.',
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
      return { holding: [...handsOn(host.noteRouter).down].sort((a, b) => a - b), ...describePlayTools(host) }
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
      return { released, holding: [...handsOn(host.noteRouter).down].sort((a, b) => a - b), ...describePlayTools(host) }
    },
  },
  {
    name: 'play_notes',
    title: 'Play a phrase',
    description: `Plays a phrase on the instrument in real time: each note starts atSec seconds from now and is held for durSec. Returns at once, while the phrase plays; note_off stops it. Up to ${PHRASE_MAX_SEC} seconds. It is a live performance: heard now, in an export only if still held, and not on the timeline. To keep a phrase, make it a sound with create_sound and paint it.`,
    area: 'playing',
    input: object(
      {
        notes: list(
          'The phrase.',
          object(
            {
              note: MIDI_NOTE,
              atSec: number('Seconds from now (default 0).', { minimum: 0, maximum: PHRASE_MAX_SEC }),
              durSec: number('How long the note is held.', { exclusiveMinimum: 0, maximum: PHRASE_MAX_SEC }),
              gain: number('Velocity, 0 to 1.', { minimum: 0, maximum: 1 }),
            },
            ['note', 'durSec'],
          ),
          { minItems: 1, maxItems: 256 },
        ),
      },
      ['notes'],
    ),
    needsAudio: true,
    run: (args: { notes: { note: number; atSec?: number; durSec: number; gain?: number }[] }, host) => {
      needEngine(host)
      const router = host.noteRouter
      const own = handsOn(router)
      let lengthSec = 0
      for (const { note, atSec = 0, durSec, gain } of args.notes) {
        const endSec = Math.min(PHRASE_MAX_SEC, atSec + durSec)
        lengthSec = Math.max(lengthSec, endSec)
        const at = (seconds: number, act: () => void) => {
          const timer = setTimeout(() => {
            own.timers.delete(timer)
            act()
          }, seconds * 1000)
          own.timers.add(timer)
        }
        if (atSec === 0) press(router, note, gain ?? null)
        else at(atSec, () => press(router, note, gain ?? null))
        at(endSec, () => release(router, note))
      }
      return { playing: args.notes.length, lengthSec }
    },
  },
  {
    name: 'set_play_tools',
    title: 'Latch and scale lock',
    description: `The two switches above the keyboard. latch: notes keep sounding after their key is let go, until the latch is turned off. scaleLock: keys, MIDI, your notes and the generated chords are held to a key and scale (root 0 = C to 11 = B; scales: ${SCALES.map((scale) => scale.id).join(', ')}).`,
    area: 'playing',
    input: object({
      latch: boolean('Hold notes after release.'),
      scaleLock: boolean('Snap played notes to the scale.'),
      root: integer('The key: 0 (C) to 11 (B).', { minimum: 0, maximum: 11 }),
      scale: choice('The scale.', SCALES.map((scale) => scale.id)),
    }),
    run: async (args: { latch?: boolean; scaleLock?: boolean; root?: number; scale?: ScaleId }, host) => {
      if (Object.keys(args).length === 0) fail('Give latch, scaleLock, root or scale.')
      const state = host.state()
      if (args.root !== undefined || args.scale !== undefined) {
        host.setScale({ root: args.root ?? state.scale.root, scale: args.scale ?? state.scale.scale })
      }
      if (args.scaleLock !== undefined) host.setScaleOn(args.scaleLock)
      if (args.latch !== undefined) host.setLatch(args.latch)
      await host.settle()
      return describePlayTools(host)
    },
  },
  {
    name: 'set_chords',
    title: 'Set up the chords',
    description: `The Chords panel: four generated chords that play the instrument in the scale lock's key, in time with the timeline. feel: ${CHORD_FEELS.map((feel) => `${feel.id} ${feel.label}`).join(', ')} (choosing one brings its own rhythm and colour unless you give them). rhythm: ${CHORD_RHYTHMS.map((rhythm) => `${rhythm.value} ${rhythm.label}`).join(', ')}. length: ${CHORD_LENGTHS.map((length) => `${length.value} = ${length.seconds} s per chord`).join(', ')}. octave: ${CHORD_OCTAVES.join(', ')}. degrees: the four chords as scale degrees 0 to 6 (0 is the tonic). colour depends on the feel; the result lists the ones it offers. playing starts or stops them.`,
    area: 'playing',
    input: object({
      feel: integer('A feel id.', { minimum: 0 }),
      colour: integer('A colour id of the feel.', { minimum: 0 }),
      rhythm: integer('A rhythm id.', { minimum: 0 }),
      length: integer('A length id.', { minimum: 0 }),
      octave: integer('The octave the chords sit in.'),
      degrees: list('Four scale degrees, 0 to 6.', integer('A degree.', { minimum: 0, maximum: 6 }), {
        minItems: 4,
        maxItems: 4,
      }),
      playing: boolean('Play the chords (needs audio running), or stop them.'),
    }),
    run: async (args: Partial<ChordSetup> & { playing?: boolean; degrees?: number[] }, host) => {
      const { playing, ...fields } = args
      if (Object.keys(args).length === 0) fail('Give something to change.')
      const current = host.state().chords
      let next: ChordSetup = current
      if (fields.feel !== undefined) {
        if (!CHORD_FEELS.some((feel) => feel.id === fields.feel)) {
          fail(`There is no feel ${fields.feel}. The feels are ${CHORD_FEELS.map((feel) => `${feel.id} (${feel.label})`).join(', ')}.`)
        }
        if (fields.feel !== current.feel) next = withFeel(next, fields.feel)
      }
      next = {
        ...next,
        ...(fields.colour !== undefined ? { colour: fields.colour } : {}),
        ...(fields.rhythm !== undefined ? { rhythm: fields.rhythm } : {}),
        ...(fields.length !== undefined ? { length: fields.length } : {}),
        ...(fields.octave !== undefined ? { octave: fields.octave } : {}),
        ...(fields.degrees !== undefined ? { degrees: fields.degrees } : {}),
      }
      const colours = chordColours(next.feel)
      if (!colours.some((colour) => colour.value === next.colour)) {
        fail(`That feel has no colour ${next.colour}. It has ${colours.map((colour) => `${colour.value} (${colour.label})`).join(', ')}.`)
      }
      if (!CHORD_RHYTHMS.some((rhythm) => rhythm.value === next.rhythm)) fail(`There is no rhythm ${next.rhythm}.`)
      if (!CHORD_LENGTHS.some((length) => length.value === next.length)) fail(`There is no length ${next.length}.`)
      if (!CHORD_OCTAVES.some((octave) => octave === next.octave)) {
        fail(`The chords sit in octave ${CHORD_OCTAVES.join(', ')}; ${next.octave} is not one of them.`)
      }
      // Asked before anything is changed: a call that cannot play the chords does not set them up either.
      if (playing) needEngine(host)
      if (next !== current) host.setChords(next)
      if (playing !== undefined) host.setChordsPlaying(playing)
      await host.settle()
      return { ...describeChords(host), colours: colours.map((colour) => ({ id: colour.value, label: colour.label })) }
    },
  },
  {
    name: 'generate_chords',
    title: 'Generate new chords',
    description:
      'Rolls four new chords in the current feel and key (the panel\'s New button), or with replace only the chord in that place, 0 to 3. Returns their names.',
    area: 'playing',
    input: object({ replace: integer('Replace only this chord.', { minimum: 0, maximum: 3 }) }),
    run: async (args: { replace?: number }, host) => {
      const state = host.state()
      host.setChords({
        ...state.chords,
        degrees: generateChords(state.chords, state.scale, args.replace ?? null),
      })
      await host.settle()
      return describeChords(host)
    },
  },
]
