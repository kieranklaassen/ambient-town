// Performing: what the perform deck does, done by an agent. Go to a scene,
// bring a sound in or take it out, turn Energy, Space and Tone, play a cue,
// and keep the set the piece is performed with: its scenes, its cues and how
// moves land (`pages/live/perform.ts`, `perform-view.ts`, `perform-deck.tsx`).
//
// A performance rides on top of the piece and never writes to it. Only the
// set is the piece's, and an edit of it is one undo step, made through the
// function the deck's own cells call (`arrangement.setPerform`). What is
// being performed (the scene in play, a sound that is out, a dial where it
// was left) is not saved and is no undo step. Showing the deck is the
// view's: set_layout.

import {
  MAX_MORPH_BARS,
  MAX_RIDE,
  moveScene,
  normalisePerformSet,
  sameQuantize,
  withCue,
  withScene,
  withoutCue,
  withoutScene,
  type JsonSchema,
  type LaunchQuantize,
  type PerformCue,
  type PerformFollow,
  type PerformFollowTarget,
  type PerformScene,
  type PerformSet,
} from '@kieranklaassen/live-mix'

import { PERFORM_DIALS, isIn, storableSet, type PerformDialId } from '@/pages/live/perform'
import {
  DEFAULT_FOLLOW,
  FOLLOW_TARGETS,
  KEYS_SOUND,
  cueIdFor,
  cueSampleId,
  deckSounds,
  followBars,
  followWords,
  freeName,
  lineWords,
  morphOf,
  morphWords,
  nextSceneName,
  sceneIdFor,
  soundCells,
  standingLine,
  type DeckSound,
  type SoundStand,
} from '@/pages/live/perform-view'
import { startOf } from '@/pages/live/soundcloud/track-text'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, integer, list, number, object, round, string, type AgentTool } from '../tool'
import { AUDIO_HELD, CUE_WAITS_FOR_AUDIO, MOVES_UNHEARD, MOVES_UNHEARD_THERE, SOUND_ID, findSound, paintSound, remoteOf, samePiece } from './shared'

/** The longest name a scene or a cue takes: what the deck's own field holds. */
const NAME_LENGTH = 40
/** The most bars a follow rule waits: what the deck's own field holds. */
const MAX_FOLLOW_BARS = 256

export const percent = (value: number) => Math.round(value * 100)

// How moves land ------------------------------------------------------------------

/** The grids a move can wait for, as a tool names them and as the set keeps them. */
const GRIDS: readonly { word: string; grid: LaunchQuantize }[] = [
  { word: 'now', grid: 'none' },
  { word: 'beat', grid: 'beat' },
  { word: 'bar', grid: 'bar' },
  { word: '4bars', grid: 4 },
]

const GO_ON_WORDS = GRIDS.map((entry) => entry.word)
const CUES_ON_WORDS = ['now', 'beat', 'bar']

type GridWord = 'now' | 'beat' | 'bar' | '4bars'

function gridOf(word: string): LaunchQuantize {
  return GRIDS.find((entry) => entry.word === word)?.grid ?? 'bar'
}

/** A grid as a tool says it: one of the four the deck offers, or what a set from elsewhere holds. */
function gridWord(grid: LaunchQuantize): string {
  const known = GRIDS.find((entry) => sameQuantize(entry.grid, grid))
  if (known) return known.word
  if (typeof grid === 'number') return `${grid}bars`
  return typeof grid === 'object' ? `${grid.seconds}s` : String(grid)
}

// Sounds --------------------------------------------------------------------------

/** The sounds a scene brings in and out, as the deck lists them: every painted sound with a stroke, then the keys. */
function pieceSounds(host: AgentHost): DeckSound[] {
  return deckSounds(host.arrangement.snapshot.sounds, host.state().brushColours)
}

/** A sound as a tool names it: its soundId, or `keys` for the keys' channel. */
function named(sound: DeckSound) {
  return sound.sampleId === null ? { keys: true, name: sound.name } : { soundId: sound.sampleId, name: sound.name }
}

function soundsLine(sounds: readonly DeckSound[]): string {
  const painted = sounds.filter((sound) => sound.sampleId !== null)
  return painted.length === 0
    ? 'The piece has no painted sounds yet (add_strokes lays one); keys true is the keys.'
    : `The sounds of the piece are ${painted.map((sound) => `${sound.sampleId} (${sound.name})`).join(', ')}; keys true is the keys.`
}

interface SoundArguments {
  soundId?: number
  keys?: boolean
}

const PIECE_SOUND = {
  soundId: { ...SOUND_ID, description: 'A painted sound of the piece, by its id (list_sounds): one with a stroke on the field.' },
  keys: boolean('The keys\' channel instead of a painted sound: the chords and what is played on the instrument.'),
}

/** The sound of the piece a call names: a painted sound with a stroke on the field, or the keys. */
function pieceSound(host: AgentHost, args: SoundArguments): DeckSound {
  if ((args.soundId !== undefined) === (args.keys === true)) {
    fail('Name one sound: soundId for a painted sound, or keys true for the keys. Nothing was changed.')
  }
  if (args.keys === true) return KEYS_SOUND
  const sounds = pieceSounds(host)
  return (
    sounds.find((sound) => sound.sampleId === args.soundId) ??
    fail(
      `Sound ${args.soundId} has no stroke on the field, so the piece has nothing of it to bring in or take out. ${soundsLine(sounds)} Nothing was changed.`,
    )
  )
}

// Scenes and cues by name, number or id ----------------------------------------------

type Ref = string | number

const refSchema = (description: string): JsonSchema => ({ type: ['string', 'integer'], description })

const SCENE = refSchema('The scene: its name, its number in the row counted from 1, or its id (get_perform lists them).')
const CUE = refSchema('The cue: its name, its number in the row counted from 1, or its id (get_perform lists them).')

const NO_SCENES =
  'The set has no scenes yet. To make one, set the sounds as the scene should have them (set_sound_in) and the dials (set_dial), then capture_scene keeps what is sounding as a scene.'
const NO_CUES = 'The set has no cues yet. add_cue makes a sound a cue.'

function rowLine(items: readonly { id: string; name: string }[]): string {
  return items.map((item, index) => `${index + 1} ${item.name} (id ${item.id})`).join(', ')
}

/** Where in its row the thing a call names is: by id, then by name, then by number. -1 when it is not there. */
function placeOf(items: readonly { id: string; name: string }[], ref: Ref): number {
  if (typeof ref === 'number') return ref >= 1 && ref <= items.length ? ref - 1 : -1
  const text = ref.trim()
  const byId = items.findIndex((item) => item.id === text)
  if (byId !== -1) return byId
  const byName = items.findIndex((item) => item.name.trim().toLowerCase() === text.toLowerCase())
  if (byName !== -1) return byName
  return /^\d+$/.test(text) && Number(text) >= 1 && Number(text) <= items.length ? Number(text) - 1 : -1
}

function findScene(set: PerformSet, ref: Ref): { scene: PerformScene; index: number } {
  const index = placeOf(set.scenes, ref)
  if (index !== -1) return { scene: set.scenes[index], index }
  if (set.scenes.length === 0) fail(`${NO_SCENES} Nothing was changed.`)
  return fail(
    `There is no scene "${ref}". The scenes are ${rowLine(set.scenes)}. Name one by its name, its number or its id. Nothing was changed.`,
  )
}

function findCue(set: PerformSet, ref: Ref): { cue: PerformCue; index: number } {
  const index = placeOf(set.cues, ref)
  if (index !== -1) return { cue: set.cues[index], index }
  if (set.cues.length === 0) fail(`${NO_CUES} Nothing was changed.`)
  return fail(
    `There is no cue "${ref}". The cues are ${rowLine(set.cues)}. Name one by its name, its number or its id. Nothing was changed.`,
  )
}

/** A name as it is kept: without the space around it. Refused when nothing is left, or when another has it. */
function nameFor(
  text: string,
  what: 'scene' | 'cue',
  taken: readonly { id: string; name: string }[],
  self: string | null = null,
): string {
  const name = text.trim()
  if (name === '') fail(`A ${what} needs a name of at least one letter. Nothing was changed.`)
  if (name.length > NAME_LENGTH) fail(`A ${what}'s name is at most ${NAME_LENGTH} characters. Nothing was changed.`)
  const other = taken.find((item) => item.id !== self && item.name.trim().toLowerCase() === name.toLowerCase())
  if (other) {
    fail(`There is already a ${what} called "${other.name}", and a ${what} is gone to by its name: give this one another. Nothing was changed.`)
  }
  return name
}

// Reading it ----------------------------------------------------------------------

const STAND_WORDS: Readonly<Record<SoundStand, string>> = {
  in: 'in',
  out: 'out',
  coming: 'coming in',
  going: 'going out',
  low: 'held down by Energy',
}

function followTargetWord(target: PerformFollowTarget, set: PerformSet): string {
  if (typeof target === 'string') return target
  // A rule that names a scene which has gone reads as stay, as it is drawn.
  return set.scenes.find((scene) => scene.id === target.scene)?.name ?? 'stay'
}

/** A follow rule in the shape edit_scene takes it. */
function describeFollow(rule: PerformFollow, set: PerformSet) {
  return {
    afterBars: followBars(rule),
    goTo: followTargetWord(rule.a, set),
    chance: percent(rule.chance),
    orElse: followTargetWord(rule.b, set),
  }
}

function describeScene(scene: PerformScene, index: number, set: PerformSet, sounds: readonly DeckSound[]) {
  return {
    number: index + 1,
    id: scene.id,
    name: scene.name,
    // Its own morph in bars, or the set's.
    morphBars: scene.morphBars ?? 'as the set',
    comesIn: morphWords(morphOf(scene, set)),
    // Each sound of the piece: the scene brings it in, takes it out, or leaves it as it is.
    sounds: sounds.map((sound) => {
      const ride = scene.rides[sound.track]
      const state = ride === undefined ? 'leaves' : isIn(ride) ? 'in' : 'out'
      return { ...named(sound), state, ...(ride !== undefined && isIn(ride) && ride !== 1 ? { level: percent(ride) } : {}) }
    }),
    // Where it puts each dial, 0 to 100; null for one it leaves where it is.
    dials: Object.fromEntries(
      PERFORM_DIALS.map((dial) => {
        const value = scene.dials[dial.id]
        return [dial.id, value === undefined ? null : percent(value)]
      }),
    ),
    follow: scene.follow ? describeFollow(scene.follow, set) : null,
    then: followWords(scene, set) || 'stays until another scene is gone to',
  }
}

function describeCue(host: AgentHost, cue: PerformCue, index: number, set: PerformSet) {
  const soundId = cueSampleId(cue)
  const listed = soundId !== null && host.state().sounds.some((sound) => sound.id === soundId)
  return {
    number: index + 1,
    id: cue.id,
    name: cue.name,
    soundId,
    plays: lineWords(cue.quantize ?? set.cueQuantize),
    ...(listed ? {} : { note: 'Its sound is not among the ones the page lists now, so it cannot be played here.' }),
  }
}

/**
 * Where the performance stands, and the beats until what waits lands. On a
 * remote they are the main station's, as its status last said them, with the
 * set of the piece this station follows: nothing is performed here.
 */
export function standingOf(host: AgentHost) {
  const own = host.perform.snapshot
  const said = remoteOf(host)?.status.perform.get()
  if (!said) return { state: own, clock: host.perform.clock.get() }
  const { clock, ...there } = said
  return { state: { ...there, set: own.set }, clock }
}

/** The set and where the performance stands, as every perform tool hands it over. */
export function describePerform(host: AgentHost) {
  const { state, clock } = standingOf(host)
  const page = host.state()
  const { set } = state
  const sounds = pieceSounds(host)
  const placed = (id: string | null) => {
    const index = set.scenes.findIndex((scene) => scene.id === id)
    return index === -1 ? null : { number: index + 1, id: set.scenes[index].id, name: set.scenes[index].name }
  }
  const waiting = placed(state.queued)
  // The deck in the bottom bar, or in focus mode the perform bar under the field.
  const shown = page.focus.on ? page.focus.bar === 'perform' : page.stripView === 'perform'
  const notes: string[] = []
  if (set.scenes.length === 0) notes.push(NO_SCENES)
  if (!state.performing) notes.push('Nothing is being performed: the piece sounds as it was composed.')
  if (!state.following && set.scenes.some((scene) => scene.follow)) {
    notes.push('Follow rules is off, so no scene hands over by its rule: set_perform_options with followRules true lets the set play itself.')
  }
  if (!state.live) {
    // A remote has no sound of its own to wait for: what is off is the main station's.
    notes.push(remoteOf(host) ? MOVES_UNHEARD_THERE : MOVES_UNHEARD)
  }
  if (!shown) {
    notes.push(
      page.focus.on
        ? 'The person is in focus mode with the hand under the field, not the perform bar: set_layout with focusBar "perform" shows it. The performance can be read and played meanwhile.'
        : 'The person does not see the perform deck: set_layout with stripView "perform" shows it. The performance can be read and played meanwhile.',
    )
  }
  return {
    // The person sees it: the perform deck in the bottom bar, or the perform bar of focus mode.
    shown,
    // In a few words, as the deck's head says it: the scene in play and the one that waits.
    standing: standingLine(state, page.transport === 'playing' ? clock.queuedInBeats : null),
    scene: placed(state.scene),
    waiting:
      waiting === null
        ? null
        : { ...waiting, ...(clock.queuedInBeats === null ? {} : { inBeats: clock.queuedInBeats }) },
    // Something is not as the piece has it: a sound ridden, a dial off its rest, a scene in play.
    performing: state.performing,
    // The sound is on: moves land on the grid and are heard.
    live: state.live,
    transport: page.transport,
    // How moves land: what a scene or a sound waits for, what a cue waits for, and the bars a scene takes to come in.
    goOn: gridWord(set.quantize),
    cuesOn: gridWord(set.cueQuantize),
    morphBars: set.morphBars,
    followRules: state.following,
    // Every sound of the piece. level is where a scene or a hand put it, in percent of the mix as composed.
    sounds: soundCells(state, sounds).map((cell) => {
      const waitingFor = state.queuedRides[cell.track]
      const level = percent(state.rides[cell.track] ?? 1)
      const heard = percent(cell.level)
      return {
        ...named(cell),
        stand: STAND_WORDS[cell.stand],
        level,
        // What the Energy dial leaves of it, where that is less.
        ...(heard === level ? {} : { heard }),
        ...(waitingFor === undefined ? {} : { waitingLevel: percent(waitingFor) }),
      }
    }),
    dials: PERFORM_DIALS.map((dial) => ({
      dial: dial.id,
      name: dial.name,
      value: percent(state.dials[dial.id] ?? dial.rest),
      rest: percent(dial.rest),
    })),
    scenes: set.scenes.map((scene, index) => describeScene(scene, index, set, sounds)),
    cues: set.cues.map((cue, index) => describeCue(host, cue, index, set)),
    ...(notes.length > 0 ? { note: notes.join(' ') } : {}),
  }
}

/** The performance in a line of get_state: how much there is to perform with, and whether anything is. */
export function describePerformBriefly(host: AgentHost) {
  const { state } = standingOf(host)
  return {
    scenes: state.set.scenes.length,
    cues: state.set.cues.length,
    scene: state.set.scenes.find((scene) => scene.id === state.scene)?.name ?? null,
    performing: state.performing,
  }
}

// Writing the set -----------------------------------------------------------------

const sameSet = (a: PerformSet, b: PerformSet) =>
  JSON.stringify(normalisePerformSet(a)) === JSON.stringify(normalisePerformSet(b))

/**
 * Writes the set into the piece as the deck's cells do: one undo step, and
 * the three dials every piece has are not kept. False when the set is as it
 * was, and nothing was written.
 */
function writeSet(host: AgentHost, next: PerformSet, label: string): boolean {
  const kept = storableSet(next)
  if (sameSet(kept, host.arrangement.snapshot.perform)) return false
  host.arrangement.setPerform(kept, label)
  return true
}

/** What of a scene Update from now keeps: its morph and its rule. */
function keptByUpdate(scene: PerformScene): Partial<PerformScene> {
  return {
    ...(scene.morphBars === undefined ? {} : { morphBars: scene.morphBars }),
    ...(scene.follow ? { follow: scene.follow } : {}),
  }
}

interface FollowArguments {
  afterBars?: number
  goTo?: string
  chance?: number
  orElse?: string
}

const FOLLOW_WORDS = 'next, previous, first, last, any (any scene, itself included), other (any other scene), stay, or a scene by its name'

/** A rule from what a call gives of it, over the rule the scene has or the one a scene is first given. */
function followFrom(args: FollowArguments, scene: PerformScene, set: PerformSet): PerformFollow {
  const base = scene.follow ?? DEFAULT_FOLLOW
  const target = (word: string | undefined, was: PerformFollowTarget): PerformFollowTarget => {
    if (word === undefined) return was
    const kind = FOLLOW_TARGETS.find((entry) => entry.value === word.trim().toLowerCase())
    if (kind) return kind.value
    const index = placeOf(set.scenes, word)
    if (index === -1) {
      fail(
        `"${word}" is nowhere a scene can go. It can be ${FOLLOW_WORDS}: ${set.scenes.map((other) => other.name).join(', ')}. Nothing was changed.`,
      )
    }
    if (set.scenes[index].id === scene.id) {
      fail('A scene does not go to itself: "stay" keeps it, and its rule is drawn again after the same bars. Nothing was changed.')
    }
    return { scene: set.scenes[index].id }
  }
  return {
    a: target(args.goTo, base.a),
    b: target(args.orElse, base.b),
    chance: args.chance === undefined ? base.chance : args.chance / 100,
    after: args.afterBars === undefined ? base.after : { unit: 'bars', value: args.afterBars },
  }
}

const DIAL_WORDS: Readonly<Record<PerformDialId, string>> = {
  energy:
    'Energy is how much of the piece is in: at 100 every sound a scene has in is heard, and turned down the sounds leave one after another, the last one painted first, until only the first is left',
  space:
    'Space is how much of the master reverb the mix is given: at 50 it is as the piece has it, lower dries the mix out and higher takes it further into the room',
  tone:
    'Tone is one filter over the whole mix: at 50 it is out of the way, lower closes it until only the low end is left and higher takes the low end away',
}

const SCENE_DIAL = (dial: (typeof PERFORM_DIALS)[number]): JsonSchema => ({
  type: ['number', 'null'],
  description: `Where the scene puts ${dial.name}, 0 to 100, or null to have it leave ${dial.name} where it is.`,
  minimum: 0,
  maximum: 100,
})

interface EditSceneArguments {
  scene: Ref
  name?: string
  morphBars?: number | string
  sounds?: (SoundArguments & { state: 'in' | 'out' | 'leaves' })[]
  dials?: Partial<Record<PerformDialId, number | null>>
  follow?: FollowArguments | null
  updateFromNow?: boolean
  duplicate?: boolean
  moveTo?: number
}

export const performTools: AgentTool[] = [
  {
    name: 'get_perform',
    title: 'Read the performance',
    description:
      'The perform deck: the live set the piece is performed with, and where the performance stands. scenes are the places the music can be, each with its number in the row, its id and name, the bars it takes to come in (morphBars, or "as the set"), every sound of the piece as the scene has it (in, out, or leaves: left as it is), the dials it sets (null for one it leaves) and what follows it (follow, and then in words). cues are sounds played once on the beat. goOn is what a scene or a sound waits for (now, beat, bar, 4bars), morphBars how long a scene takes to come in, followRules whether the set plays itself by the scenes\' rules. Then the state: the scene in play and the one waiting for its line, every sound of the piece with whether it is in, out, coming in, going out or held down by Energy, and the three dials from 0 to 100 with where each rests. performing says that something is not as the piece has it, live that the sound is on. A performance rides on top of the piece and never writes to it: the mix, the strokes and an export stay as composed, and reset_performance gives the piece back. The picture of the visuals follows the performance unless its Follow cell is off: get_visuals says what the performance is doing to it (performed). Only the set itself (scenes, cues, how moves land) is saved with the piece and undone with it.',
    area: 'performing',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: async (_args: Record<string, never>, host) => {
      await host.settle()
      return describePerform(host)
    },
  },
  {
    name: 'go_to_scene',
    title: 'Go to a scene',
    description:
      'Goes to a scene of the set, as a press on its pad does: on the next line (goOn in get_perform: the next bar unless the set says otherwise) its sounds come in and go out and its dials turn, over the scene\'s morph. A piece that stands still starts playing. now goes at once instead of waiting for the line, and morphBars gives this one move a morph of its own (0 is a cut). Until its line comes the scene waits, and another call replaces it; cancel true calls off the scene that waits, as a second press on its pad does. Nothing is written to the piece and it is no undo step. Returns the performance.',
    area: 'performing',
    input: object({
      scene: SCENE,
      now: boolean('At once, instead of on the next line.'),
      morphBars: number('Bars this move takes to come in, in place of the scene\'s own morph. 0 is a cut.', {
        minimum: 0,
        maximum: MAX_MORPH_BARS,
      }),
      cancel: boolean('Call off the scene that waits for its line. Goes alone, without scene.'),
    }),
    run: async (args: { scene?: Ref; now?: boolean; morphBars?: number; cancel?: boolean }, host) => {
      await host.settle()
      const state = host.perform.snapshot
      if (args.cancel) {
        if (args.scene !== undefined) fail('cancel calls off the scene that waits and goes alone: leave scene out. Nothing was changed.')
        if (state.queued === null) fail('No scene is waiting for its line, so there is nothing to call off.')
        host.perform.cancel()
      } else {
        if (args.scene === undefined) fail(`Name the scene to go to, or give cancel true to call off the one that waits.${state.set.scenes.length === 0 ? ` ${NO_SCENES}` : ''}`)
        const { scene } = findScene(state.set, args.scene)
        const went = host.goToScene(scene.id, {
          ...(args.now ? { quantize: 'none' as const } : {}),
          ...(args.morphBars === undefined ? {} : { morphBars: args.morphBars }),
        })
        if (!went) fail(`The scene "${scene.name}" could not be gone to: the set no longer has it. Call get_perform for the scenes there are.`)
      }
      await host.settle()
      return describePerform(host)
    },
  },
  {
    name: 'set_sound_in',
    title: 'Bring a sound in or take it out',
    description:
      'Brings one sound of the piece in, or takes it out, on the next line: a press on its cell under Sounds in on the perform deck. All of its strokes go with it, and the keys are a sound here too (keys true). Its fader in the mix is not touched and nothing is written to the piece: the sound is ridden down after its fader, the field draws its strokes faint, and it stays out until it is brought in, a scene has it in, or reset_performance. level puts it somewhere between instead: 100 is the mix as composed, 0 is out, up to 200 pushes it forward. now does it at once. A sound that is in and held down by the Energy dial is heard only when Energy is turned up (set_dial). No undo step. Returns the performance.',
    area: 'performing',
    input: object({
      ...PIECE_SOUND,
      in: boolean('In (true) or out (false).'),
      level: number('Instead of in: how far it is let through, in percent of the mix as composed. 0 is out, 100 as composed, up to 200.', {
        minimum: 0,
        maximum: MAX_RIDE * 100,
      }),
      now: boolean('At once, instead of on the next line.'),
    }),
    run: async (args: SoundArguments & { in?: boolean; level?: number; now?: boolean }, host) => {
      await host.settle()
      const sound = pieceSound(host, args)
      if (args.in === undefined && args.level === undefined) {
        fail('Say where the sound should go: in true or false, or a level from 0 to 200. Nothing was changed.')
      }
      if (args.in !== undefined && args.level !== undefined && args.in !== args.level > 0) {
        fail('in and level say two things: in false is a level of 0, and any level above 0 is in. Give one of them. Nothing was changed.')
      }
      const ride = args.level !== undefined ? args.level / 100 : args.in ? 1 : 0
      host.perform.ride(sound.track, ride, args.now ? { quantize: 'none' } : {})
      await host.settle()
      return describePerform(host)
    },
  },
  {
    name: 'set_dial',
    title: 'Turn Energy, Space or Tone',
    description:
      `Turns one of the three dials every piece has, from 0 to 100, as its knob on the perform deck does. ${DIAL_WORDS.energy}. ${DIAL_WORDS.space}. ${DIAL_WORDS.tone}. rest true puts the dial back where it rests (Energy 100, Space and Tone 50), as a double click on its knob does. A scene can set a dial too, and the pad on the deck moves Energy and Tone under one finger: two calls here. It happens at once, nothing is written to the piece and it is no undo step. Returns the performance.`,
    area: 'performing',
    input: object(
      {
        dial: choice('Which dial.', PERFORM_DIALS.map((dial) => dial.id)),
        value: number('Where to put it, 0 to 100.', { minimum: 0, maximum: 100 }),
        rest: boolean('Put it back where it rests, instead of a value.'),
      },
      ['dial'],
    ),
    run: async (args: { dial: PerformDialId; value?: number; rest?: boolean }, host) => {
      await host.settle()
      if ((args.value !== undefined) === (args.rest === true)) {
        fail('Give value, from 0 to 100, or rest true to put the dial back: one of the two. Nothing was changed.')
      }
      const dial = PERFORM_DIALS.find((candidate) => candidate.id === args.dial)!
      const value = args.value === undefined ? dial.rest : args.value / 100
      if (!host.perform.dial(dial.id, value)) fail(`The ${dial.name} dial is not there to turn right now. Try again in a moment.`)
      await host.settle()
      return describePerform(host)
    },
  },
  {
    name: 'play_cue',
    title: 'Play a cue',
    description:
      'Plays a cue of the set once, as a press on its pad does: on the next beat (cuesOn in get_perform), through the same effects as the painted sounds, each call a voice of its own. With soundId in place of cue it plays any sound the page lists once in the same way, without making it a cue: what a press on a sound of the hand does while the piece is performed in focus mode. The answer says in how many seconds it starts. It needs the sound to be on: where it is off, or the sound cannot be read, nothing is played and the answer says which. Nor is anything played when another piece takes the field while the sound is read: a cue is played on the piece it was asked of. Nothing is written to the piece. You cannot hear it; the person does.',
    area: 'performing',
    input: object({
      cue: CUE,
      soundId: { ...SOUND_ID, description: 'In place of cue: any sound the page lists (list_sounds), played once.' },
    }),
    run: async (args: { cue?: Ref; soundId?: number }, host) => {
      await host.settle()
      if ((args.cue === undefined) === (args.soundId === undefined)) {
        fail('Give cue, a cue of the set, or soundId, any listed sound to play once: one of the two.')
      }
      const { set } = host.perform.snapshot
      const piece = host.arrangement.piece
      let played: { cue?: string; soundId: number | null; name: string }
      let at: number | null
      let grid: LaunchQuantize = set.cueQuantize
      if (args.cue !== undefined) {
        const { cue } = findCue(set, args.cue)
        played = { cue: cue.id, soundId: cueSampleId(cue), name: cue.name }
        grid = cue.quantize ?? set.cueQuantize
        at = await host.playCue(cue.id)
      } else {
        const sound = findSound(host, args.soundId!)
        played = { soundId: sound.id, name: sound.name }
        at = await host.fireSound(sound.id)
      }
      await host.settle()
      if (at === null) {
        // Its sound is read first, and that is a wait: the page plays nothing on a piece that took the field in it.
        samePiece(host, piece, 'nothing was played')
        fail(
          host.perform.snapshot.live
            ? `"${played.name}" was not played: its sound could not be read. get_sound with its soundId says why.`
            : `The sound is off, so "${played.name}" was not played: ${CUE_WAITS_FOR_AUDIO}`,
        )
      }
      const now = host.engine()?.context.currentTime ?? at
      return {
        played,
        startsInSec: round(Math.max(0, at - now), 3),
        lands: lineWords(grid),
        ...(host.state().audio.status === 'held' ? { audio: AUDIO_HELD } : {}),
        ...describePerform(host),
      }
    },
  },
  {
    name: 'add_cue',
    title: 'Make a sound a cue',
    description:
      'Makes a sound a cue of the set: a pad on the perform deck that plays it once on the next beat. The + pad under Cues does this with the sample the person has in hand; you name the sound outright (soundId from list_sounds: a short hit or a phrase suits a cue best). name is what the pad says, the sound\'s own name when left out; a game plays a cue by its name. The sound itself stays where it was. One undo step. Returns the performance, with the cue it added.',
    area: 'performing',
    input: object(
      {
        soundId: { ...SOUND_ID, description: 'The sound the cue plays (list_sounds).' },
        name: string('What the cue is called on its pad.', { minLength: 1, maxLength: NAME_LENGTH }),
      },
      ['soundId'],
    ),
    run: async (args: { soundId: number; name?: string }, host) => {
      await host.settle()
      const sound = paintSound(host, args.soundId)
      const set = host.arrangement.snapshot.perform
      // A sound's name may be longer than a cue's: its start, with no character cut in two.
      const name = nameFor(args.name ?? startOf(sound.name, NAME_LENGTH), 'cue', set.cues)
      const cue: PerformCue = { id: cueIdFor(set, name), name, sample: String(sound.id) }
      writeSet(host, withCue(set, cue), 'Add cue')
      await host.settle()
      const after = describePerform(host)
      return { added: after.cues.find((entry) => entry.id === cue.id) ?? null, ...after }
    },
  },
  {
    name: 'remove_cue',
    title: 'Take a cue away',
    description:
      'Takes a cue out of the set: the × beside its pad on the perform deck, with Edit on. The sound itself stays where it was, in the browser and on the field. The cues after it move up a place, and a key or a pad mapped to a place then plays the cue that is there now. One undo step brings it back. Returns the performance.',
    area: 'performing',
    input: object({ cue: CUE }, ['cue']),
    run: async (args: { cue: Ref }, host) => {
      await host.settle()
      const set = host.arrangement.snapshot.perform
      const { cue } = findCue(set, args.cue)
      writeSet(host, withoutCue(set, cue.id), 'Remove cue')
      await host.settle()
      return { removed: { id: cue.id, name: cue.name }, ...describePerform(host) }
    },
  },
  {
    name: 'capture_scene',
    title: 'Capture what is sounding as a scene',
    description:
      'Keeps what is sounding now as a new scene at the end of the row: Capture on the perform deck, or the + pad after the scenes. The scene holds which painted sounds are in and how far, and where the three dials stand, so first set the sounds (set_sound_in) and the dials (set_dial) as the scene should be, then capture. The keys are in the scene only when they were brought in or taken out; otherwise it leaves them. The music is in the new scene from that moment. name is what its pad says ("Scene 3" and so on when left out); a game goes to a scene by its name, so one that says where it belongs is worth having. One undo step. Change it afterwards with edit_scene. Returns the performance, with the scene it captured.',
    area: 'performing',
    input: object({
      name: string('What the scene is called on its pad.', { minLength: 1, maxLength: NAME_LENGTH }),
    }),
    run: async (args: { name?: string }, host) => {
      await host.settle()
      const set = host.arrangement.snapshot.perform
      const name = args.name === undefined ? nextSceneName(set) : nameFor(args.name, 'scene', set.scenes)
      const scene = host.perform.capture({ id: sceneIdFor(set, name), name })
      writeSet(host, withScene(set, scene), 'Capture scene')
      // It is what is sounding: the music is in it from now, with nothing to morph.
      host.perform.go(scene.id, { quantize: 'none', morphBars: 0 })
      await host.settle()
      const after = describePerform(host)
      return { captured: after.scenes.find((entry) => entry.id === scene.id) ?? null, ...after }
    },
  },
  {
    name: 'edit_scene',
    title: 'Change a scene',
    description:
      `Changes a scene of the set: what Edit on the perform deck opens in the blocks beside the scenes. Give the scene and any of these. name renames it. morphBars is how many bars it takes to come in, whatever the set says (0 is a cut), or "set" to follow the set's again. sounds says, for each sound named, whether the scene brings it in, takes it out, or leaves it as it is (in if it was in, out if it was out). dials puts a dial somewhere from 0 to 100, or with null has the scene leave that dial alone. follow is what the scene does when its time is up, once Follow rules is on (set_perform_options): after afterBars it goes to goTo, chance times in a hundred, and otherwise to orElse; each is ${FOLLOW_WORDS}. What is left out of follow stays, and a scene with no rule yet starts from "next after 8 bars"; follow null takes the rule away, so the scene stays until another is gone to. updateFromNow makes the scene what is sounding now (the sounds that are in and how far, the dials as they stand) and keeps its name, its morph and its rule. moveTo puts it at another place in the row, counted from 1: next and previous in a follow rule go by that order, as do keys and pads mapped to a place. duplicate true makes a copy after it, to start a variation from; it goes alone, and the copy is changed in a call of its own. One undo step per call. A call that would change nothing is refused. Returns the performance, with the scene as it now is.`,
    area: 'performing',
    input: object(
      {
        scene: SCENE,
        name: string('A new name for it.', { minLength: 1, maxLength: NAME_LENGTH }),
        morphBars: {
          type: ['number', 'string'],
          description: 'Bars the scene takes to come in, 0 to 64, or "set" to follow the set\'s morph again.',
          minimum: 0,
          maximum: MAX_MORPH_BARS,
        },
        sounds: list(
          'What the scene does with each sound named here. A sound not named stays as the scene has it.',
          object(
            {
              ...PIECE_SOUND,
              state: choice('in: the scene brings it in. out: it takes it out. leaves: it leaves the sound as it is.', ['in', 'out', 'leaves']),
            },
            ['state'],
          ),
          { minItems: 1 },
        ),
        dials: object(Object.fromEntries(PERFORM_DIALS.map((dial) => [dial.id, SCENE_DIAL(dial)]))),
        follow: {
          ...object({
            afterBars: integer('Bars the scene plays before its rule is drawn, counted from the line it came in on.', {
              minimum: 1,
              maximum: MAX_FOLLOW_BARS,
            }),
            goTo: string(`Where it goes: ${FOLLOW_WORDS}.`),
            chance: number('How often, in a hundred, it goes where goTo says. The rest of the time it goes where orElse says.', {
              minimum: 0,
              maximum: 100,
            }),
            orElse: string(`Where it goes the rest of the time: ${FOLLOW_WORDS}.`),
          }),
          type: ['object', 'null'],
          description: 'What follows the scene when its time is up, or null for a scene that stays until another is gone to.',
        },
        updateFromNow: boolean('Make the scene what is sounding now. Its name, its morph and its rule stay.'),
        duplicate: boolean('Make a copy of the scene, after it in the row. Goes alone.'),
        moveTo: integer('The place in the row to move it to, counted from 1.', { minimum: 1 }),
      },
      ['scene'],
    ),
    run: async (args: EditSceneArguments, host) => {
      await host.settle()
      const set = host.arrangement.snapshot.perform
      const { scene, index } = findScene(set, args.scene)
      const { scene: _named, duplicate, ...changes } = args
      const asked = Object.values(changes).filter((value) => value !== undefined).length

      if (duplicate) {
        if (asked > 0) {
          fail('duplicate goes alone: it makes a copy after the scene, and the copy is changed in a call of its own, by its name. Nothing was changed.')
        }
        // As Duplicate on the deck names it: "Night 2", or the next number no scene has,
        // whatever its capitals, since a scene is gone to by its name.
        const copyName = freeName(
          set.scenes.map((other) => other.name.trim()),
          scene.name,
        )
        const copy = { ...scene, id: sceneIdFor(set, copyName), name: copyName }
        writeSet(host, moveScene(withScene(set, copy), copy.id, index + 1), 'Duplicate scene')
        await host.settle()
        const after = describePerform(host)
        return { copy: after.scenes.find((entry) => entry.id === copy.id) ?? null, ...after }
      }
      if (asked === 0) {
        fail('Say what to change: name, morphBars, sounds, dials, follow, updateFromNow, moveTo or duplicate. Nothing was changed.')
      }

      let next: PerformScene = scene
      const did: string[] = []
      if (args.updateFromNow) {
        next = { ...host.perform.capture({ id: scene.id, name: scene.name }), ...keptByUpdate(scene) }
        did.push('Update scene')
      }
      if (args.name !== undefined) {
        next = { ...next, name: nameFor(args.name, 'scene', set.scenes, scene.id) }
        did.push('Rename scene')
      }
      if (args.morphBars !== undefined) {
        if (typeof args.morphBars === 'string') {
          if (!['set', 'as the set'].includes(args.morphBars.trim().toLowerCase())) {
            fail(`morphBars is a number of bars from 0 to ${MAX_MORPH_BARS}, or "set" to follow the set's morph. Nothing was changed.`)
          }
          const { morphBars: _own, ...rest } = next
          next = rest
        } else {
          next = { ...next, morphBars: args.morphBars }
        }
        did.push('Scene morph')
      }
      if (args.sounds !== undefined) {
        const rides = { ...next.rides }
        for (const entry of args.sounds) {
          const { track } = pieceSound(host, entry)
          if (entry.state === 'leaves') delete rides[track]
          else if (entry.state === 'out') rides[track] = 0
          // A sound the scene has in already keeps how far it has it in.
          else if (rides[track] === undefined || !isIn(rides[track])) rides[track] = 1
        }
        next = { ...next, rides }
        did.push('Scene sounds')
      }
      if (args.dials !== undefined) {
        const dials = { ...next.dials }
        for (const dial of PERFORM_DIALS) {
          const value = args.dials[dial.id]
          if (value === undefined) continue
          if (value === null) delete dials[dial.id]
          else dials[dial.id] = value / 100
        }
        next = { ...next, dials }
        did.push('Scene dials')
      }
      if (args.follow !== undefined) {
        const { follow: _was, ...rest } = next
        next = args.follow === null ? rest : { ...rest, follow: followFrom(args.follow, scene, set) }
        did.push('Scene follow rule')
      }
      let edited = withScene(set, next)
      if (args.moveTo !== undefined) {
        if (args.moveTo > set.scenes.length) {
          fail(`The row has ${set.scenes.length} ${set.scenes.length === 1 ? 'scene' : 'scenes'}: moveTo is a place from 1 to ${set.scenes.length}. Nothing was changed.`)
        }
        edited = moveScene(edited, scene.id, args.moveTo - 1)
        did.push('Move scene')
      }
      if (!writeSet(host, edited, did.length === 1 ? did[0] : 'Edit scene')) {
        fail(`The scene "${scene.name}" is already like that, so nothing was changed. get_perform says how it is.`)
      }
      await host.settle()
      const after = describePerform(host)
      return { edited: after.scenes.find((entry) => entry.id === scene.id) ?? null, ...after }
    },
  },
  {
    name: 'remove_scene',
    title: 'Delete a scene',
    description:
      'Takes a scene out of the set: Delete in the blocks Edit opens on the perform deck. A follow rule that went to it stays where it is instead. The scenes after it move up a place, and a key or a pad mapped to a place then goes to the scene that is there now. Where the music is does not change: the sounds stay in or out as they were. One undo step brings the scene back. Returns the performance.',
    area: 'performing',
    input: object({ scene: SCENE }, ['scene']),
    run: async (args: { scene: Ref }, host) => {
      await host.settle()
      const set = host.arrangement.snapshot.perform
      const { scene } = findScene(set, args.scene)
      writeSet(host, withoutScene(set, scene.id), 'Delete scene')
      await host.settle()
      return { removed: { id: scene.id, name: scene.name }, ...describePerform(host) }
    },
  },
  {
    name: 'set_perform_options',
    title: 'Set how moves land',
    description:
      'Sets how the set is played, as the head of the perform deck does. goOn is what a scene that is gone to, and a sound brought in or out, waits for, the quantize of a launch: now (at once), beat, bar or 4bars (the next fourth bar). morphBars is how many bars a scene takes to come in, its sounds rising and falling and its dials turning over that time: 0 is a cut, and the deck offers 1, 2, 4 and 8; a scene with a morph of its own keeps it (edit_scene). followRules lets the set play itself: each scene hands over by its own rule when its time is up, the seed of the piece decides the draws, and going to a scene yourself always wins; off, a scene stays until another is gone to. cuesOn is what a cue waits for: now, beat or bar. The piece keeps all of it, so a game that plays the piece goes the same way. One undo step. Returns the performance.',
    area: 'performing',
    input: object({
      goOn: choice('What a scene or a sound waits for before it moves.', GO_ON_WORDS),
      morphBars: number('Bars a scene takes to come in. 0 is a cut.', { minimum: 0, maximum: MAX_MORPH_BARS }),
      followRules: boolean('Scenes hand over by their follow rules (true), or stay until another is gone to (false).'),
      cuesOn: choice('What a cue waits for before it plays.', CUES_ON_WORDS),
    }),
    run: async (
      args: { goOn?: GridWord; morphBars?: number; followRules?: boolean; cuesOn?: 'now' | 'beat' | 'bar' },
      host,
    ) => {
      await host.settle()
      const set = host.arrangement.snapshot.perform
      const did: string[] = []
      let next = set
      if (args.goOn !== undefined) {
        next = { ...next, quantize: gridOf(args.goOn) }
        did.push('Go on')
      }
      if (args.morphBars !== undefined) {
        next = { ...next, morphBars: args.morphBars }
        did.push('Morph over')
      }
      if (args.followRules !== undefined) {
        next = { ...next, follow: args.followRules }
        did.push('Follow rules')
      }
      if (args.cuesOn !== undefined) {
        next = { ...next, cueQuantize: gridOf(args.cuesOn) }
        did.push('Cues on')
      }
      if (did.length === 0) fail('Say what to set: goOn, morphBars, followRules or cuesOn. Nothing was changed.')
      if (!writeSet(host, next, did.length === 1 ? did[0] : 'Perform options')) {
        fail('The set is already played that way, so nothing was changed. get_perform says how it is.')
      }
      await host.settle()
      return describePerform(host)
    },
  },
  {
    name: 'reset_performance',
    title: 'Give the piece back as composed',
    description:
      'Gives the piece back as it was composed: Reset on the perform deck. Every sound is as the mix has it again, the three dials go back to where they rest, no scene is in play and none waits. The scenes and the cues stay, and nothing in the piece changes, so it is no undo step. Use it when a sound is silent although its fader is up, and get_perform says a performance holds it out. Returns the performance.',
    area: 'performing',
    input: NO_ARGUMENTS,
    run: async (_args: Record<string, never>, host) => {
      await host.settle()
      host.perform.reset()
      await host.settle()
      return describePerform(host)
    },
  },
]
