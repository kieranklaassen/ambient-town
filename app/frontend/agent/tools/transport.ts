// The transport and the arrangement's history: play, stop, seek, loop, undo.

import { LOOP_LENGTH_SEC } from '@/audio/live-engine'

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
    loop: host.arrangement.snapshot.loopEnabled,
    loopLengthSec: LOOP_LENGTH_SEC,
  }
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
      'Runs the timeline: "playing" plays the strokes from the playhead (with fromStart, from 0, as Space does), "paused" holds the playhead where it is, "stopped" stops and returns to the start.',
    area: 'transport',
    input: object(
      {
        state: choice('What the transport should do.', ['playing', 'paused', 'stopped']),
        fromStart: boolean('With "playing": start from 0 instead of the playhead.'),
      },
      ['state'],
    ),
    needsAudio: true,
    run: async (args: { state: 'playing' | 'paused' | 'stopped'; fromStart?: boolean }, host) => {
      needEngine(host)
      if (args.state === 'playing' && args.fromStart) host.seek(0)
      host.setTransport(args.state)
      await host.settle()
      return transportOf(host)
    },
  },
  {
    name: 'seek',
    title: 'Move the playhead',
    description: `Moves the playhead to a time on the timeline, 0 to ${LOOP_LENGTH_SEC} seconds, playing or not: what a click in the ruler does.`,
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
    name: 'undo',
    title: 'Undo',
    description:
      'Takes back the last edit to the arrangement: strokes, their fades and levels, the mixer of painted sounds, the instrument with its settings, and effects on the instrument, a sound or the master. Yours and the person\'s edits are on the same history. Not undoable: the live input and its effects, the master reverb, what was made or deleted in the library.',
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
