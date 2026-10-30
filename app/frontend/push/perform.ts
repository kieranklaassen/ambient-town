// The performance on a Push (`pages/live/perform.ts`), laid out as a session
// is on Push: the sounds across the pads, the scenes down them with their
// buttons beside the rows, the cues along the near row, and a page of the
// display with the dials or the sounds on its encoders.
//
// Like every page it is built afresh from the app as it stands. What it keeps
// is the device's own: which scenes and sounds are in view, what the encoders
// are, where the jog wheel stands, and the cue pads that flash.
//
// Performing goes through the page's rig and is never written to the piece.
// A change to the set (a scene kept, a cue added, a sound a scene brings in)
// is written the way the deck writes it: one undo step each.

import {
  moveScene,
  sameQuantize,
  withCue,
  withScene,
  withoutCue,
  withoutScene,
  type PerformCue,
  type PerformScene,
  type PerformSet,
} from '@kieranklaassen/live-mix'

import type { AgentHost } from '@/agent/host'
import { barsLabel } from '@/audio/tempo'
import { ENERGY_DIAL, PERFORM_DIALS, isIn, storableSet, type PerformRig } from '@/pages/live/perform'
import {
  MORPH_CHOICES,
  QUANTIZE_CHOICES,
  cueIdFor,
  cueSampleId,
  deckSounds,
  freeName,
  lineWords,
  nextSceneName,
  resetHasWork,
  sceneIdFor,
  soundCells,
  standingLine,
  type DeckSound,
} from '@/pages/live/perform-view'

import { brushLed, brushScreenColor, type PushLedColor } from './colors'
import type { PushParam } from './devices'
import { PUSH_SCREEN_COLUMNS, emptyColumns } from './model'
import type { PagesOwner, Soft, View } from './pages'

/** The rows of pads the scenes have: the far seven. The near row is the cues. */
export const PERFORM_SCENE_ROWS = 7
/** How long a cue's pad flashes after the cue was asked for, as its pad on the deck does. */
export const PERFORM_HIT_MS = 360
/** How near where it rests a dial has to be turned for it to stop there, of its whole travel. */
export const REST_REACH = 0.01

/** A light of the performance: steady, or going between two colours. */
export interface PerformLight {
  color: PushLedColor | 0
  /** The colour it goes to and comes back from. */
  to?: PushLedColor | 0
  /** A pulse for what is in play, a blink for what waits. */
  motion?: 'pulse' | 'blink'
}

/** One of the eight buttons beside the pads, as the performance has it. */
export interface PerformSceneButton {
  /** The sentence Help says for it. */
  does: string
  light: PerformLight
  press(): void
  /** What a press with Delete held does. */
  remove?(): void
  /** What a press with Duplicate held does. */
  copy?(): void
}

const DARK: PerformLight = { color: 0 }

function clamp(value: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, value))
}

function percent(value: number): string {
  return `${Math.round(value * 100)} %`
}

/** Where an encoder puts a dial or a sound: a turn all the way ends on 0 or 1 itself, whatever its steps add up to. */
function turnedTo(unit: number): number {
  const value = clamp(unit, 0, 1)
  return value < 1e-6 ? 0 : value > 1 - 1e-6 ? 1 : value
}

/** A sound's light: its colour on the field, bright or dim. The keys have none, and are white. */
function soundLed(sound: DeckSound, dim: boolean): PushLedColor {
  if (sound.colour === null) return dim ? 'ready' : 'on'
  return brushLed(sound.colour, dim)
}

/** What of a scene Update keeps: its morph and its rule. */
function keptByUpdate(scene: PerformScene): Partial<PerformScene> {
  return {
    ...(scene.morphBars === undefined ? {} : { morphBars: scene.morphBars }),
    ...(scene.follow ? { follow: scene.follow } : {}),
  }
}

/**
 * A parameter that steps through a few values the deck offers. `at` is the
 * place of the value the set holds, or of the nearest where the set holds
 * another (an agent can give it one); `text` reads the value itself.
 */
function steppedParam<T>(
  key: string,
  name: string,
  options: readonly T[],
  at: () => number,
  text: () => string,
  pick: (option: T) => void,
  held: Pick<PushParam, 'touch' | 'release'>,
): PushParam {
  const last = Math.max(1, options.length - 1)
  const index = () => clamp(at(), 0, options.length - 1)
  return {
    key,
    name,
    steps: options.length,
    unit: () => index() / last,
    text,
    set: (unit) => {
      const next = clamp(Math.round(unit * last), 0, options.length - 1)
      if (next !== index()) pick(options[next])
    },
    ...held,
  }
}

export class PushPerform {
  /** The first scene on the pads, counted from 0: Up and Down move it. */
  private top = 0
  /** Which eight sounds the columns are: Page left and right move it. */
  private bank = 0
  /** What the encoders are: the three dials and how a move lands, or how far each sound is let through. */
  private encoders: 'dials' | 'sounds' = 'dials'
  /** The scene the jog wheel stands on; null until the wheel is turned. */
  private cursor: string | null = null
  /** The cues whose pads flash, each with the time that ends. */
  private readonly hits = new Map<string, number>()
  /** The rig whose cues are listened for, and the way to stop listening. */
  private heard: { rig: PerformRig; stop: () => void } | null = null

  constructor(private readonly owner: PagesOwner) {}

  /** Stops listening to the performance. */
  dispose(): void {
    this.heard?.stop()
    this.heard = null
    this.hits.clear()
  }

  // What is in view ---------------------------------------------------------------------

  /** The sounds a scene brings in and out, in the order the deck lists them: the painted ones, then the keys. */
  private sounds(page: AgentHost): DeckSound[] {
    return deckSounds(page.arrangement.snapshot.sounds, page.state().brushColours)
  }

  private bankOf(sounds: readonly DeckSound[]): { bank: number; banks: number } {
    const banks = Math.max(1, Math.ceil(sounds.length / PUSH_SCREEN_COLUMNS))
    return { bank: clamp(this.bank, 0, banks - 1), banks }
  }

  /** The eight sounds of the columns; fewer where the piece has no more. */
  private columns(page: AgentHost): DeckSound[] {
    const sounds = this.sounds(page)
    const { bank } = this.bankOf(sounds)
    return sounds.slice(bank * PUSH_SCREEN_COLUMNS, (bank + 1) * PUSH_SCREEN_COLUMNS)
  }

  /** How far down the scenes the rows can start: far enough to show the empty row after the last scene. */
  private lastTop(scenes: readonly PerformScene[]): number {
    return Math.max(0, scenes.length + 1 - PERFORM_SCENE_ROWS)
  }

  private topOf(scenes: readonly PerformScene[]): number {
    return clamp(this.top, 0, this.lastTop(scenes))
  }

  /** The place in the set of the scene a row of pads has: the first in view on the far row (7), the rest towards the player. */
  private placeAt(scenes: readonly PerformScene[], row: number): number {
    return this.topOf(scenes) + (PERFORM_SCENE_ROWS - row)
  }

  /** Moves the rows so the scene at `place` is on the pads. */
  private show(scenes: readonly PerformScene[], place: number): void {
    const top = this.topOf(scenes)
    if (place < top) this.top = place
    else if (place >= top + PERFORM_SCENE_ROWS) this.top = place - PERFORM_SCENE_ROWS + 1
  }

  /** How a move that waits for the set's line lands right now: on that line while the piece plays, else at once. */
  private lands(page: AgentHost): string {
    const state = page.perform.snapshot
    return state.live && page.state().transport === 'playing' ? lineWords(state.set.quantize) : 'at once'
  }

  /** Writes the set into the piece as the deck does: one undo step, without the three dials every piece has. */
  private write(page: AgentHost, next: PerformSet, label: string): void {
    page.arrangement.setPerform(storableSet(next), label)
  }

  // The pads ----------------------------------------------------------------------------

  /** Hears of every cue the performance plays, whoever asked for it, so its pad can flash. */
  private listen(rig: PerformRig): void {
    if (this.heard?.rig === rig) return
    this.heard?.stop()
    const stop = rig.onEvent((event) => {
      if (event.type === 'cue') this.hits.set(event.cue, this.owner.now() + PERFORM_HIT_MS)
    })
    this.heard = { rig, stop }
  }

  /**
   * What the 64 pads show, row by row from the near one. The near row is the
   * cues. On the others a pad is what its scene does with its sound: the
   * sound's colour bright for one it brings in, dim for one it takes out, and
   * dark for one it leaves alone. The row of the scene in play pulses and the
   * row of the one that waits blinks.
   */
  pads(page: AgentHost): PerformLight[] {
    this.listen(page.perform)
    const state = page.perform.snapshot
    const { scenes, cues } = state.set
    const columns = this.columns(page)
    const colours = page.state().brushColours
    const now = this.owner.now()
    for (const [cue, until] of this.hits) if (now >= until) this.hits.delete(cue)
    const lights: PerformLight[] = []
    for (let column = 0; column < PUSH_SCREEN_COLUMNS; column += 1) {
      const cue = cues[column]
      if (!cue) {
        // The pad after the last cue makes the brush in hand one.
        lights.push(column === cues.length ? { color: 'ready' } : DARK)
        continue
      }
      const sampleId = cueSampleId(cue)
      const colour = sampleId === null ? undefined : colours.get(sampleId)
      lights.push({ color: this.hits.has(cue.id) ? 'sounding' : colour === undefined ? 'key' : brushLed(colour) })
    }
    for (let row = 1; row <= PERFORM_SCENE_ROWS; row += 1) {
      const scene = scenes[this.placeAt(scenes, row)]
      // A scene gone to again while it plays waits like any other.
      const motion = !scene
        ? undefined
        : state.queued === scene.id
          ? ('blink' as const)
          : state.scene === scene.id
            ? ('pulse' as const)
            : undefined
      for (let column = 0; column < PUSH_SCREEN_COLUMNS; column += 1) {
        const sound = columns[column]
        const ride = scene && sound ? scene.rides[sound.track] : undefined
        if (!sound || ride === undefined) {
          lights.push(DARK)
          continue
        }
        const bright = isIn(ride)
        const color = soundLed(sound, !bright)
        // It moves towards the next thing down: a bright pad to its dim colour, a dim one to dark.
        lights.push(motion ? { color, to: bright ? soundLed(sound, true) : 0, motion } : { color })
      }
    }
    return lights
  }

  /** What Help says of a pad. The cues land on the line the piece has for them, which the agent can move off the beat. */
  padHelp(page: AgentHost, row: number): string {
    return row === 0
      ? `A cue pad: plays its sound once ${lineWords(page.perform.snapshot.set.cueQuantize)}, over the piece. The dim pad after the last makes the brush in hand a cue. With Delete held, takes the cue away`
      : 'A pad of a scene: brings its sound to where that scene has it, in or out. With Shift, changes what the scene does with that sound: in, out, left alone'
  }

  /**
   * A press on a pad. `shift` edits the scene the pad is of; `held` is Delete
   * or Duplicate down, which on the cue row takes a cue away and on a scene's
   * pad does nothing: those two act on the scene buttons.
   */
  pad(page: AgentHost, row: number, column: number, how: { shift: boolean; held: 'delete' | 'duplicate' | null }): void {
    this.listen(page.perform)
    const state = page.perform.snapshot
    const { set } = state
    if (row === 0) {
      const cue = set.cues[column]
      if (how.held === 'duplicate') this.owner.say('Duplicate copies a scene, with the button beside its row')
      else if (how.held === 'delete') {
        if (cue) this.removeCue(page, cue)
        else this.owner.say('No cue on this pad to take away')
      } else if (cue) this.playCue(page, cue)
      else if (column === set.cues.length) this.addCue(page)
      return
    }
    if (how.held !== null) {
      this.owner.say('Delete and Duplicate act on a scene with the button beside its row')
      return
    }
    const scene = set.scenes[this.placeAt(set.scenes, row)]
    if (!scene) {
      this.owner.say('No scene on this row: the dim button beside the pads keeps what sounds now as one')
      return
    }
    const sound = this.columns(page)[column]
    if (!sound) return
    const ride = scene.rides[sound.track]
    if (how.shift) {
      const rides = { ...scene.rides }
      // In, then out, then left as it is: the round the deck's editor goes.
      if (ride === undefined) rides[sound.track] = 1
      else if (isIn(ride)) rides[sound.track] = 0
      else delete rides[sound.track]
      this.write(page, withScene(set, { ...scene, rides }), 'Scene sounds')
      const now = rides[sound.track]
      this.owner.say(
        now === undefined
          ? `${scene.name} leaves ${sound.name} as it is`
          : `${scene.name} ${isIn(now) ? 'brings' : 'takes'} ${sound.name} ${isIn(now) ? 'in' : 'out'}`,
      )
      return
    }
    if (ride === undefined) {
      this.owner.say(`${scene.name} leaves ${sound.name} as it is. Shift and the pad changes that`)
      return
    }
    const lands = this.lands(page)
    page.perform.ride(sound.track, ride)
    this.owner.say(`${sound.name} ${isIn(ride) ? 'comes in' : 'goes out'} ${lands}, as ${scene.name} has it`)
  }

  private playCue(page: AgentHost, cue: PerformCue): void {
    const silent = () => this.owner.say(`${cue.name} did not play: the sound is off, or its sample could not be read`)
    const { piece } = page.arrangement
    page
      .playCue(cue.id)
      .then((at) => {
        if (at !== null) return
        // The page plays nothing on a piece that took the field while the cue's sound was read: that is no fault of the sound's.
        if (page.arrangement.piece !== piece) this.owner.say(`${cue.name} did not play: another piece took the field`)
        else silent()
      })
      .catch(silent)
  }

  private addCue(page: AgentHost): void {
    const { brush } = page.state()
    if (!brush) {
      this.owner.say('No brush in hand to make a cue of: Add lists the sounds')
      return
    }
    const { set } = page.perform.snapshot
    this.write(page, withCue(set, { id: cueIdFor(set, brush.name), name: brush.name, sample: String(brush.id) }), 'Add cue')
    this.owner.say(`${brush.name} is cue ${set.cues.length + 1}`)
  }

  private removeCue(page: AgentHost, cue: PerformCue): void {
    const { set } = page.perform.snapshot
    this.write(page, withoutCue(set, cue.id), 'Remove cue')
    this.owner.say(`The cue ${cue.name} taken away. Undo brings it back`)
  }

  // Scenes ------------------------------------------------------------------------------

  /** Goes to a scene as a press on its pad of the deck does: one that waits already is called off. */
  private go(page: AgentHost, scene: PerformScene): void {
    if (page.perform.snapshot.queued === scene.id) {
      page.perform.cancel()
      this.owner.say(`${scene.name} called off`)
      return
    }
    const again = page.perform.snapshot.scene === scene.id
    const lands = this.lands(page)
    page.goToScene(scene.id)
    // Gone to again, the scene in play is set again: what was moved by hand since goes back to it.
    if (again) this.owner.say(`${scene.name} again, ${lands}`)
    // On its own page the title says where the performance stands; elsewhere the press has to.
    else if (this.owner.settings.page !== 'perform') this.owner.say(`${scene.name} ${lands}`)
  }

  /** Keeps what sounds now as a new scene at the end of the row, and the music is in it from then. One undo step. */
  capture(page: AgentHost): void {
    const { set } = page.perform.snapshot
    const name = nextSceneName(set)
    const scene = page.perform.capture({ id: sceneIdFor(set, name), name })
    this.write(page, withScene(set, scene), 'Capture scene')
    // It is what is sounding: the music is in it from now, with nothing to morph.
    page.perform.go(scene.id, { quantize: 'none', morphBars: 0 })
    this.show(page.perform.snapshot.set.scenes, set.scenes.length)
    this.owner.say(`${name} keeps what sounds now`)
  }

  /** The scene in play takes what sounds now; its name, its morph and its rule stay. One undo step. */
  private update(page: AgentHost): void {
    const state = page.perform.snapshot
    const scene = state.set.scenes.find((candidate) => candidate.id === state.scene)
    if (!scene) {
      this.owner.say('No scene is in play to update: Capture keeps what sounds now as a new one')
      return
    }
    const next = { ...page.perform.capture({ id: scene.id, name: scene.name }), ...keptByUpdate(scene) }
    this.write(page, withScene(state.set, next), 'Update scene')
    this.owner.say(`${scene.name} is what sounds now`)
  }

  private removeScene(page: AgentHost, scene: PerformScene): void {
    this.write(page, withoutScene(page.perform.snapshot.set, scene.id), 'Delete scene')
    this.owner.say(`${scene.name} deleted. Undo brings it back`)
  }

  /** A copy after the scene, named as the deck's Duplicate names it: a scene is gone to by name, so no two share one. */
  private copyScene(page: AgentHost, scene: PerformScene, place: number): void {
    const { set } = page.perform.snapshot
    const name = freeName(
      set.scenes.map((other) => other.name),
      scene.name,
    )
    const copy = { ...scene, id: sceneIdFor(set, name), name }
    this.write(page, moveScene(withScene(set, copy), copy.id, place + 1), 'Duplicate scene')
    this.show(page.perform.snapshot.set.scenes, place + 1)
    this.owner.say(`${name}: a copy of ${scene.name}`)
  }

  /** The piece as composed again: every sound as the mix has it, the dials at rest, no scene in play. */
  reset(page: AgentHost): void {
    const state = page.perform.snapshot
    if (!resetHasWork(state)) {
      this.owner.say('Nothing is being performed: the piece sounds as it was composed')
      return
    }
    page.perform.reset()
    // With nothing heard yet, all it did was call off what waited for its line.
    this.owner.say(state.performing ? 'As composed again' : 'Called off: the piece stays as composed')
  }

  /** Scenes hand over by their own rules, or stay: the set's own switch, as the deck's Follow rules cell flips it. */
  private setFollow(page: AgentHost, on: boolean): void {
    const { set } = page.perform.snapshot
    if (set.follow !== on) this.write(page, { ...set, follow: on }, 'Follow rules')
  }

  /**
   * The eight buttons beside the pads: a scene each for the seven rows of
   * scenes, the first after the last scene to keep a new one, and beside the
   * cues Reset.
   */
  sceneButtons(page: AgentHost): PerformSceneButton[] {
    const state = page.perform.snapshot
    const { scenes } = state.set
    const buttons: PerformSceneButton[] = []
    for (let row = PERFORM_SCENE_ROWS; row >= 1; row -= 1) {
      const place = this.placeAt(scenes, row)
      const scene = scenes[place]
      if (scene) {
        buttons.push({
          does: `Goes to scene ${place + 1}, ${scene.name}, ${lineWords(state.set.quantize)}. With Delete held, deletes it; with Duplicate held, makes a copy after it`,
          light:
            state.queued === scene.id
              ? { color: 'scene', to: 'play', motion: 'blink' }
              : { color: state.scene === scene.id ? 'play' : 'scene' },
          press: () => this.go(page, scene),
          remove: () => this.removeScene(page, scene),
          copy: () => this.copyScene(page, scene, place),
        })
      } else if (place === scenes.length) {
        buttons.push({
          does: 'Keeps what sounds now as a new scene, here after the last, and the music is in it from then',
          light: { color: 'ready' },
          press: () => this.capture(page),
        })
      } else {
        buttons.push({
          does: `No scene here yet: the set has ${scenes.length}. The dim scene button keeps what sounds now as the next`,
          light: DARK,
          press: () => this.owner.say(`No scene ${place + 1} yet: the dim scene button keeps what sounds now as the next`),
        })
      }
    }
    buttons.push({
      does: 'Reset: gives the piece back as it was composed, with every sound as the mix has it, the dials at rest and no scene in play, and calls off what waits for its line. Lit while something is not as composed or waits',
      light: resetHasWork(state) ? { color: 'warm' } : DARK,
      press: () => this.reset(page),
    })
    return buttons
  }

  /** Whether Up (-1) or Down (1) has more scenes to show. */
  moreScenes(page: AgentHost, by: 1 | -1): boolean {
    const { scenes } = page.perform.snapshot.set
    const top = this.topOf(scenes)
    return by < 0 ? top > 0 : top < this.lastTop(scenes)
  }

  /** Up and Down: the rows of scenes move by one, and with Shift by all seven. */
  scrollScenes(page: AgentHost, by: 1 | -1): void {
    const { scenes } = page.perform.snapshot.set
    if (!this.moreScenes(page, by)) {
      this.owner.say(
        scenes.length === 0
          ? 'No scenes yet: Capture keeps what sounds now as the first'
          : by < 0
            ? 'The first scene is on the far row'
            : 'The last scene is on the pads',
      )
      return
    }
    this.top = clamp(this.topOf(scenes) + by * (this.owner.shift ? PERFORM_SCENE_ROWS : 1), 0, this.lastTop(scenes))
    const last = Math.min(scenes.length, this.top + PERFORM_SCENE_ROWS)
    this.owner.say(`Scenes ${this.top + 1} to ${last} of ${scenes.length} on the pads`)
  }

  // The jog wheel -----------------------------------------------------------------------

  /** A turn of the wheel walks the scenes: the display says which it stands on, and its press goes there. */
  walk(page: AgentHost, steps: number): void {
    const state = page.perform.snapshot
    const { scenes } = state.set
    if (scenes.length === 0) {
      this.owner.say('No scenes yet: Capture keeps what sounds now as the first')
      return
    }
    // From where it stood; the first turn starts from the scene in play, or from the end it turns away from.
    let at = scenes.findIndex((scene) => scene.id === this.cursor)
    if (at < 0) at = scenes.findIndex((scene) => scene.id === state.scene)
    if (at < 0) at = steps > 0 ? -1 : scenes.length
    const to = clamp(at + steps, 0, scenes.length - 1)
    this.cursor = scenes[to].id
    this.show(scenes, to)
    this.owner.say(`Scene ${to + 1} of ${scenes.length}: ${scenes[to].name}. The press of the wheel goes there`)
  }

  /** The press of the wheel goes to the scene it stands on. */
  enter(page: AgentHost): void {
    const scene = page.perform.snapshot.set.scenes.find((candidate) => candidate.id === this.cursor)
    if (!scene) {
      this.owner.say('Turn the wheel to a scene first: its press goes there')
      return
    }
    const lands = this.lands(page)
    page.goToScene(scene.id)
    this.owner.say(`${scene.name} ${lands}`)
  }

  /** A nudge of the wheel to the side goes to the scene before or after the one in play. */
  step(page: AgentHost, by: 1 | -1): void {
    const state = page.perform.snapshot
    const { scenes } = state.set
    if (scenes.length === 0) {
      this.owner.say('No scenes yet: Capture keeps what sounds now as the first')
      return
    }
    const at = scenes.findIndex((scene) => scene.id === state.scene)
    // With none in play, a nudge on comes to the first and a nudge back to the last.
    const to = at < 0 ? (by > 0 ? 0 : scenes.length - 1) : at + by
    const scene = scenes[to]
    if (!scene) {
      this.owner.say(`${scenes[at].name} is the ${by < 0 ? 'first' : 'last'} scene`)
      return
    }
    const lands = this.lands(page)
    page.goToScene(scene.id)
    this.show(scenes, to)
    this.owner.say(`${scene.name} ${lands}`)
  }

  // The touch strip ---------------------------------------------------------------------

  /** Where the Energy dial stands, 0 to 1: what the strip's lights show as a bar from the foot. */
  energy(page: AgentHost): number {
    return page.perform.snapshot.dials[ENERGY_DIAL] ?? 1
  }

  /** A finger on the strip is the Energy dial. */
  setEnergy(page: AgentHost, value: number): void {
    page.perform.dial(ENERGY_DIAL, clamp(value, 0, 1))
    this.owner.say(`Energy ${percent(this.energy(page))}`)
  }

  // The display -------------------------------------------------------------------------

  /** A dial under an encoder. Its value is this visit's: nothing is written to the piece, and there is no undo step. */
  private dialParam(page: AgentHost, dial: (typeof PERFORM_DIALS)[number]): PushParam {
    const value = () => page.perform.snapshot.dials[dial.id] ?? dial.rest
    return {
      key: `perform:dial:${dial.id}`,
      name: dial.name,
      unit: value,
      text: () => percent(value()),
      set: (unit) => {
        const from = value()
        const to = turnedTo(unit)
        // A turn that comes to where the dial rests, or goes over it, stops there: Reset's light can go out
        // again without Reset. A turn away from it leaves freely, however small its steps.
        const nearer = Math.abs(to - dial.rest) < Math.abs(from - dial.rest)
        const lands = (nearer && Math.abs(to - dial.rest) <= REST_REACH) || (from - dial.rest) * (to - dial.rest) < 0
        page.perform.dial(dial.id, lands ? dial.rest : to)
      },
      // Space and Tone rest in the middle.
      ...(dial.rest === 0.5 ? { from: 0.5 } : {}),
    }
  }

  /** How far a sound is let through, under an encoder: 0 is out and 1 as composed. It moves as the encoder turns, on no line. */
  private rideParam(page: AgentHost, sound: DeckSound): PushParam {
    const value = () => clamp(page.perform.rideOf(sound.track), 0, 1)
    return {
      key: `perform:ride:${sound.track}`,
      name: sound.name,
      unit: value,
      text: () => (isIn(value()) ? percent(value()) : 'Out'),
      set: (unit) => page.perform.ride(sound.track, turnedTo(unit), { quantize: 'none', morphBars: 0 }),
    }
  }

  /** The performance on the display: where it stands, the dials or the sounds on the encoders, the sounds on the buttons below. */
  view(page: AgentHost): View {
    const state = page.perform.snapshot
    const { set } = state
    const playing = page.state().transport === 'playing'
    const sounds = this.sounds(page)
    const { bank, banks } = this.bankOf(sounds)
    const shown = soundCells(state, sounds.slice(bank * PUSH_SCREEN_COLUMNS, (bank + 1) * PUSH_SCREEN_COLUMNS))
    const waits = lineWords(set.quantize)

    const top = emptyColumns<Soft>()
    const tab = (id: typeof this.encoders, label: string, does: string): Soft => ({
      label,
      on: this.encoders === id,
      press: () => void (this.encoders = id),
      does,
    })
    top[0] = tab('dials', 'Dials', 'Puts Energy, Space and Tone on the encoders, and how a move lands: Go on, Morph over, Follow rules')
    top[1] = tab('sounds', 'Sounds', 'Puts the sounds on the encoders: each turns how far the sound over its button is let through, from out to as composed')
    top[2] = {
      label: 'Follow',
      on: state.following,
      press: () => this.setFollow(page, !set.follow),
      does: 'Follow rules: each scene hands over by its own rule when its time is up. Off, a scene stays until another is gone to',
    }
    top[3] = {
      label: 'Capture',
      press: () => this.capture(page),
      does: 'Keeps what sounds now as a new scene, at the end of the row',
    }
    top[4] = {
      label: 'Update',
      press: () => this.update(page),
      does: 'The scene in play takes what sounds now: the sounds that are in and how far, and where the dials stand',
    }
    top[5] = {
      label: 'Reset',
      on: resetHasWork(state),
      led: 'warm',
      press: () => this.reset(page),
      does: 'Gives the piece back as it was composed: every sound as the mix has it, the dials at rest and no scene in play',
    }

    const bottom = emptyColumns<Soft>()
    const colors: (string | undefined)[] = []
    shown.forEach((cell, i) => {
      const stands = {
        in: `is in. A press takes it out ${waits}`,
        out: `is out. A press brings it in ${waits}`,
        coming: 'waits to come in. A press calls that off',
        going: 'waits to go out. A press calls that off',
        low: `is in, and the Energy dial holds it down. A press takes it out ${waits}`,
      }[cell.stand]
      bottom[i] = {
        label: cell.name,
        on: cell.stand === 'in' || cell.stand === 'coming' || cell.stand === 'low',
        ...(cell.colour === null
          ? {}
          : { led: brushLed(cell.colour), ledOff: brushLed(cell.colour, true), color: brushScreenColor(cell.colour) }),
        press: () => void page.perform.toggle(cell.track),
        does: `${cell.name} ${stands}`,
      }
      if (cell.colour !== null) colors[i] = brushScreenColor(cell.colour)
    })

    const params = emptyColumns<PushParam>()
    if (this.encoders === 'sounds') {
      shown.forEach((cell, i) => {
        params[i] = this.rideParam(page, cell)
      })
    } else {
      PERFORM_DIALS.forEach((dial, i) => {
        params[i] = this.dialParam(page, dial)
      })
      const now = () => page.perform.snapshot.set
      // These three are the set's, kept with the piece: one touch of an encoder is one undo step.
      const held = { touch: () => page.arrangement.beginGesture(), release: () => page.arrangement.endGesture() }
      params[3] = steppedParam(
        'perform:quantize',
        'Go on',
        QUANTIZE_CHOICES,
        () => {
          const grid = now().quantize
          const known = QUANTIZE_CHOICES.findIndex((choice) => sameQuantize(choice.value, grid))
          if (known >= 0) return known
          // A line the deck does not offer stands at the nearest it does: a count of bars by the bar or the fourth.
          return typeof grid === 'number' ? (grid >= 4 ? 3 : 2) : 0
        },
        () => {
          const grid = now().quantize
          const known = QUANTIZE_CHOICES.find((choice) => sameQuantize(choice.value, grid))
          return known ? known.label : typeof grid === 'number' ? barsLabel(grid) : 'Its own'
        },
        (choice) => this.write(page, { ...now(), quantize: choice.value }, 'Go on'),
        held,
      )
      params[4] = steppedParam(
        'perform:morph',
        'Morph over',
        MORPH_CHOICES,
        () => {
          const bars = now().morphBars
          let nearest = 0
          MORPH_CHOICES.forEach((choice, i) => {
            if (choice <= bars) nearest = i
          })
          return nearest
        },
        () => (now().morphBars <= 0 ? 'Cut' : barsLabel(now().morphBars)),
        (bars) => this.write(page, { ...now(), morphBars: bars }, 'Morph over'),
        held,
      )
      params[5] = steppedParam(
        'perform:follow',
        'Follow rules',
        [false, true],
        () => (page.perform.snapshot.following ? 1 : 0),
        () => (page.perform.snapshot.following ? 'On' : 'Off'),
        (on) => this.setFollow(page, on),
        held,
      )
    }

    const line = standingLine(state, playing ? page.perform.clock.get().queuedInBeats : null, ' → ')
    return {
      title: `Perform · ${line}${banks > 1 ? ` · ${bank + 1}/${banks}` : ''}`,
      top,
      bottom,
      params,
      ...(this.encoders === 'sounds' ? { colors } : {}),
      bank,
      banks,
      setBank: (to) => void (this.bank = to),
    }
  }
}
