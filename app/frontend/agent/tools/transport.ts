// The transport, the view of the timeline and the arrangement's history:
// play, stop, seek, the tape's speed, loop, realign, the counted pass and the
// piece's seed, follow and zoom, undo.

import { LOOP_LENGTH_SEC } from '@/audio/live-engine'
import {
  SEED_MAX,
  SEED_MIN,
  anotherSeed,
  chanceLabel,
  soundPasses,
  strokeSounds,
} from '@/audio/passes'
import {
  LANE_STRETCH_MAX,
  REALIGN_CHOICES,
  formatSpan,
  nextMeetSec,
  realignHorizonSec,
  type Realign,
} from '@/audio/realign'
import { TAPE_MAX_DRIFT, clampTapeSpeed, tapeCents } from '@/audio/tape'
import { lanePositionSec } from '@/pages/live/lane-playheads'
import { ZOOM_MAX, ZOOM_MIN } from '@/pages/live/timeline-view'

import {
  boolean,
  choice,
  fail,
  integer,
  number,
  object,
  round,
  type AgentTool,
} from '../tool'
import type { AgentHost } from '../host'
import { needEngine } from './shared'

function transportOf(host: AgentHost) {
  const state = host.state()
  return {
    state: state.transport,
    positionSec: round(state.playheadSec, 2),
    placedSec: round(state.startSec, 2),
    loop: host.arrangement.snapshot.loopEnabled,
    loopLengthSec: LOOP_LENGTH_SEC,
    pass: state.pass + 1,
  }
}

/** The most passes ahead a tool goes: far more than a sitting lasts (a pass is 32 s). */
const PASS_MAX = 9999

/**
 * The seed, the pass that is playing, and what the strokes left to chance do
 * on it. A stroke of a sound whose lane has a length of its own (realign) is
 * drawn on the pass that lane is on, not the field's.
 */
export function chanceOf(host: AgentHost) {
  const { seed, strokes, sounds } = host.arrangement.snapshot
  const { pass, elapsedSec } = host.state()
  const passes = soundPasses(sounds, pass, elapsedSec)
  const chancy = strokes.filter((stroke) => stroke.chance < 1)
  return {
    seed,
    pass: pass + 1,
    strokesLeftToChance: chancy.length,
    sittingOutThisPass: chancy
      .filter((stroke) => !strokeSounds(stroke, passes.get(stroke.sampleId) ?? pass, seed))
      .map((stroke) => ({ strokeId: stroke.id, name: stroke.name, chance: chanceLabel(stroke.chance) })),
  }
}

/**
 * How long before the piece comes round, and where that stands: each painted
 * sound's lane with its length and where it is in it, and when they next all
 * meet. With realign off every lane is the field's loop.
 */
export function realignOf(host: AgentHost) {
  const { realign, meetsEverySec, sounds, loopEnabled } = host.arrangement.snapshot
  const { elapsedSec, pass } = host.state()
  const passes = soundPasses(sounds, pass, elapsedSec)
  const meetsInSec = nextMeetSec(meetsEverySec, elapsedSec)
  return {
    every: realign,
    // Played through once, the lanes have nothing to come round to.
    inForce: realign !== 'off' && loopEnabled,
    ranSec: round(elapsedSec, 2),
    meetsEverySec: round(meetsEverySec, 2),
    meetsInSec: round(meetsInSec, 2),
    meetsIn: formatSpan(meetsInSec),
    lanes: sounds
      .filter((sound) => sound.strokes > 0)
      .map((sound) => ({
        soundId: sound.sampleId,
        name: sound.name,
        lengthSec: round(sound.laneSec, 3),
        positionSec: round(lanePositionSec(sound.laneSec, elapsedSec), 2),
        pass: (passes.get(sound.sampleId) ?? pass) + 1,
      })),
  }
}

const HORIZONS = (['10m', '1h', '8h'] as const)
  .map((every) => `"${every}" is ${formatSpan(realignHorizonSec(every, LOOP_LENGTH_SEC) ?? 0)}`)
  .join(', ')

const TAPE_SLOWEST = round(1 - TAPE_MAX_DRIFT, 2)
const TAPE_FASTEST = round(1 + TAPE_MAX_DRIFT, 2)

function viewOf(host: AgentHost) {
  const { zoom, follow } = host.state()
  return { follow, zoom: round(zoom, 2), secondsInView: round(LOOP_LENGTH_SEC / zoom, 2) }
}

function historyOf(host: AgentHost) {
  const { strokes, canUndo, canRedo } = host.arrangement.snapshot
  return { strokes: strokes.length, canUndo, canRedo }
}

export const transportTools: AgentTool[] = [
  {
    name: 'set_transport',
    title: 'Play, pause or stop',
    description:
      'Runs the timeline. "playing" plays what is under the playhead and on from there: a stroke the playhead is inside sounds from that point in it, not only strokes that start later. It starts where the playhead is (the Play button); with from "placed", where the playhead was last put by seek or a click (placedSec: what Space does); with from "start", at 0. "paused" holds the playhead where it is. "stopped" stops and returns to where the playhead was last put; stopped again, it goes to 0.',
    area: 'transport',
    input: object(
      {
        state: choice('What the transport should do.', ['playing', 'paused', 'stopped']),
        from: choice('With "playing": where to start. Default "here", where the playhead is.', [
          'here',
          'placed',
          'start',
        ]),
      },
      ['state'],
    ),
    needsAudio: true,
    run: async (
      args: { state: 'playing' | 'paused' | 'stopped'; from?: 'here' | 'placed' | 'start' },
      host,
    ) => {
      needEngine(host)
      if (args.state === 'playing' && args.from === 'start') host.seek(0)
      if (args.state === 'playing' && args.from === 'placed') host.playFromStart()
      else host.setTransport(args.state)
      await host.settle()
      return transportOf(host)
    },
  },
  {
    name: 'seek',
    title: 'Move the playhead',
    description: `Puts the playhead at a time on the timeline, 0 to ${LOOP_LENGTH_SEC} seconds, and it stays there: what a click in the ruler or on the open field does. Playing, the timeline carries on from that point at once, with the strokes it lands inside sounding from there. Stopped, the next play from "placed" starts there and the stop after it comes back to it. A timeline that follows scrolls to it.`,
    area: 'transport',
    input: object(
      { positionSec: number('Seconds from the start.', { minimum: 0, maximum: LOOP_LENGTH_SEC }) },
      ['positionSec'],
    ),
    needsAudio: true,
    run: async (args: { positionSec: number }, host) => {
      needEngine(host)
      host.seek(args.positionSec)
      await host.settle()
      return transportOf(host)
    },
  },
  {
    name: 'set_tape_speed',
    title: 'Push or pull the tape',
    description: `Runs the timeline a little faster or slower than its own speed, the way a hand on a tape reel does: what a person does by holding Play and dragging right (faster) or left (slower). speed is a ratio: 1 is the tape's own speed, ${TAPE_FASTEST} the fastest and ${TAPE_SLOWEST} the slowest a hand can make it, about a semitone either way. The painted strokes are what is on the tape: they sound higher and come sooner, or lower and later, and the playhead and the chord changes move with them. Keys, the live input and the reverb are not on the tape. The speed glides there in about a third of a second and stays until you set 1 again; a person letting go of Play also brings it back to 1. It is not saved and not in an exported file. Refused while a take is being recorded.`,
    area: 'transport',
    input: object(
      {
        speed: number("How fast against the tape's own speed.", {
          minimum: TAPE_SLOWEST,
          maximum: TAPE_FASTEST,
        }),
      },
      ['speed'],
    ),
    needsAudio: true,
    run: async (args: { speed: number }, host) => {
      needEngine(host)
      const speed = clampTapeSpeed(args.speed)
      if (!host.holdTape(speed)) {
        fail(
          'The tape stays at its own speed while a take is being recorded and until that take has played through once. Stop the recording, or ask again when the loop has come round.',
        )
      }
      await host.settle()
      return { ...transportOf(host), tapeSpeed: round(speed, 3), cents: round(tapeCents(speed), 1) }
    },
  },
  {
    name: 'set_timeline_view',
    title: 'Follow the playhead; zoom the timeline',
    description: `How the timeline is looked at, which changes nothing that is heard. follow: on, the view scrolls along with the playhead as it plays and holds it in the middle, so the loop runs past under it, as Follow can in Ableton Live; stopped, it only keeps the playhead in sight; off, the view stays where it was put. Scrolling by hand or editing a stroke while it plays makes following wait ("held") until the next play, seek, or follow set on again. zoom: ${ZOOM_MIN} shows the whole ${LOOP_LENGTH_SEC}-second loop, ${ZOOM_MAX} a sixteenth of it; following only has somewhere to go when zoomed in. Call it with neither to read the view.`,
    area: 'transport',
    input: object({
      follow: boolean('The view moves with the playhead.'),
      zoom: number(`How far in: ${ZOOM_MIN} is the whole loop.`, { minimum: ZOOM_MIN, maximum: ZOOM_MAX }),
    }),
    run: async (args: { follow?: boolean; zoom?: number }, host) => {
      if (args.zoom !== undefined) host.setZoom(args.zoom)
      if (args.follow !== undefined) host.setFollow(args.follow)
      await host.settle()
      return viewOf(host)
    },
  },
  {
    name: 'set_loop',
    title: 'Loop on or off',
    description: `Whether the timeline starts over when it reaches ${LOOP_LENGTH_SEC} seconds (on by default), or plays through once and stops.`,
    area: 'transport',
    input: object({ enabled: boolean('Loop the timeline.') }, ['enabled']),
    run: async (args: { enabled: boolean }, host) => {
      host.arrangement.setLoopEnabled(args.enabled)
      await host.settle()
      return transportOf(host)
    },
  },
  {
    name: 'set_realign',
    title: 'Choose when the piece comes round',
    description: `How long before the piece comes round to the same place. "off" (the default): every sound repeats with the ${LOOP_LENGTH_SEC}-second field, so every pass is the same. With a time, each painted sound's lane loops at a length of its own, between ${LOOP_LENGTH_SEC} and ${LOOP_LENGTH_SEC * LANE_STRETCH_MAX} seconds, like tape loops of unequal length: the sounds start together, slide apart, and are all back at their start together only after that time, to the nearest whole pass of the field (${HORIZONS}). "never" picks lengths that do not all meet again in any time worth waiting for. You do not set the lengths; they follow from this one choice and the order the sounds were first used. Nothing painted changes: a lane is never shorter than the field, so every stroke still plays whole once per pass of its lane, with silence after the field's end until the lane comes round. The first sound used keeps the field's length, so the main playhead is its playhead, and recorded takes stay on the field's loop too. The lanes start together at stop, and pause and seek keep them as far apart as they had slid. A stroke left to chance (its chance) is drawn on the passes of its own lane, so each lane also says the pass it is on. An export of several passes lays each lane end to end at its own length, as it plays. Needs the loop on. Undoable. Returns each lane's length, where it is and its pass, and when they next all meet (get_state has the same under realign).`,
    area: 'transport',
    input: object({ every: choice('When the piece comes round.', REALIGN_CHOICES) }, ['every']),
    run: async (args: { every: Realign }, host) => {
      if (args.every !== 'off' && !host.arrangement.snapshot.loopEnabled) {
        fail('The loop is off, so the timeline plays through once and there is nothing to come round to. Turn it on with set_loop first.')
      }
      host.arrangement.setRealign(args.every)
      await host.settle()
      return realignOf(host)
    },
  },
  {
    name: 'set_pass',
    title: 'Go to a pass',
    description: `The passes of the loop are counted from Stop: the first time round is pass 1, and the count goes up by one each time the loop comes round. A pause, a seek and a loop switch stay in the pass; Stop goes back to pass 1. This goes to any pass, where the playhead is: what the − and + beside the pass count do, and a click on the count (pass 1). It matters once something is left to chance: a stroke with a chance sounds on some passes and not others, and drifting chords move on round by round, both drawn from the piece's seed, so pass 14 is the same every time it is played or exported. The answer names the strokes that sit the pass out. Playing, the pass is heard at once.`,
    area: 'transport',
    input: object({ pass: integer('The pass to go to; 1 is the first.', { minimum: 1, maximum: PASS_MAX }) }, ['pass']),
    run: async (args: { pass: number }, host) => {
      host.setPass(args.pass - 1)
      await host.settle()
      return { ...transportOf(host), ...chanceOf(host) }
    },
  },
  {
    name: 'set_seed',
    title: 'Set the seed',
    description: `The seed is the one number everything left to chance in the piece is drawn from: which passes a stroke with a chance sounds on, and how the chords drift. It is saved with the piece, ${SEED_MIN} to ${SEED_MAX}; a new piece has ${SEED_MIN}. One seed always plays the same passes, live and in an export; another seed is another take of the same piece. Give seed to set it (the Seed field), or another: true to have one picked (Reseed). One undo step. Call it with neither to read the seed and what this pass does with it.`,
    area: 'transport',
    input: object({
      seed: integer('The seed to set.', { minimum: SEED_MIN, maximum: SEED_MAX }),
      another: boolean('Pick another seed than the one it has.'),
    }),
    run: async (args: { seed?: number; another?: boolean }, host) => {
      if (args.seed !== undefined && args.another) fail('Give seed or another, not both.')
      const before = host.arrangement.snapshot.seed
      if (args.seed !== undefined) host.arrangement.setSeed(args.seed)
      else if (args.another) host.arrangement.setSeed(anotherSeed(before))
      await host.settle()
      return { ...chanceOf(host), ...(host.arrangement.snapshot.seed !== before ? { was: before } : {}) }
    },
  },
  {
    name: 'undo',
    title: 'Undo',
    description:
      'Takes back the last edit to the arrangement: strokes, their fades, levels and chance, the seed, when the piece comes round (realign), the mixer of painted sounds, the instrument with its settings, and effects on the instrument, a sound or the master. Yours and the person\'s edits are on the same history. Not undoable: the live input and its effects, the master reverb, what was made or deleted in the library.',
    area: 'transport',
    input: object({ steps: integer('How many edits to take back (default 1).', { minimum: 1, maximum: 50 }) }),
    run: async (args: { steps?: number }, host) => {
      let undone = 0
      for (let step = 0; step < (args.steps ?? 1); step += 1) {
        if (!host.arrangement.undo()) break
        undone += 1
      }
      if (undone === 0) fail('There is nothing to undo.')
      await host.settle()
      return { undone, ...historyOf(host) }
    },
  },
  {
    name: 'redo',
    title: 'Redo',
    description: 'Brings back the edit undo last took away.',
    area: 'transport',
    input: object({ steps: integer('How many edits to bring back (default 1).', { minimum: 1, maximum: 50 }) }),
    run: async (args: { steps?: number }, host) => {
      let redone = 0
      for (let step = 0; step < (args.steps ?? 1); step += 1) {
        if (!host.arrangement.redo()) break
        redone += 1
      }
      if (redone === 0) fail('There is nothing to redo.')
      await host.settle()
      return { redone, ...historyOf(host) }
    },
  },
]
