// Walk: a phone that is a remote catches sounds with its own microphone, and
// each catch lands on the main station as a take (`pages/live/use-walk.ts`).
// `walk_catch` is the phone's side, the Catch cell and Auto place in the
// station list of a remote; `take_catch` is the main station's side, which
// the phone calls with each part of the file.

import { WALK_ID, WALK_MAX_BYTES, WALK_MAX_PARTS, WALK_MAX_SEC, WALK_NAME_MAX, WALK_PART_BYTES } from '@/audio/walk-catch'

import type { AgentHost } from '../host'
import { boolean, fail, integer, object, round, string, type AgentTool } from '../tool'

/** Walk on this station, as an agent is told of it. */
export function describeWalk(host: AgentHost) {
  const { walk } = host.state()
  return {
    // False on a station that plays: Catch is a remote's.
    remote: walk.remote,
    // idle, opening (the microphone is being asked for), recording, or sending.
    phase: walk.phase,
    ...(walk.phase === 'recording' ? { recordedSec: walk.seconds } : {}),
    ...(walk.sent ? { partsSent: walk.sent.have, parts: walk.sent.of } : {}),
    autoPlace: walk.autoPlace,
    // The person has opened this station's microphone with a press of their own: until then on true is refused.
    microphoneOpenedByPerson: walk.allowed,
    maxSec: WALK_MAX_SEC,
    ...(walk.last ? { lastCatch: { soundId: walk.last.soundId, name: walk.last.name, durationSec: round(walk.last.durationSec, 2), placed: walk.last.placed } } : {}),
    ...(walk.note ? { note: walk.note } : {}),
  }
}

export const walkTools: AgentTool[] = [
  {
    name: 'walk_catch',
    title: 'Catch a sound with a remote\'s microphone',
    description:
      `Walk, in the station list of a station in control mode (a phone that is a remote): Catch records from that station's own microphone, and the catch lands on the main station as a take; with Auto place on it is laid as a stroke at the main station's playhead as well, otherwise it is under Takes there and becomes the brush. on true starts a catch, on false ends it and sends it: the file goes to the main station in parts over the stations' line, and the answer comes when the main station has kept it. A catch is at most ${WALK_MAX_SEC} seconds (it ends and is sent by itself there) and ${WALK_MAX_BYTES / (1024 * 1024)} MB. autoPlace sets Auto place, kept in the browser. on true never opens the microphone for you: it is taken only after the person has pressed Catch themselves once on this page, which is when the browser asks them for the microphone. Runs only on a remote: on a station that plays it is refused, and the Record panel records there. Without arguments it reports. You cannot hear the catch.`,
    area: 'input',
    input: object({
      on: boolean('Start a catch (true), or end it and send it to the main station (false).'),
      autoPlace: boolean('Auto place: lay each catch as a stroke at the main station\'s playhead.'),
    }),
    run: async (args: { on?: boolean; autoPlace?: boolean }, host) => {
      if (args.on === undefined && args.autoPlace === undefined) return describeWalk(host)
      const outcome = await host.walkCatch({ on: args.on, autoPlace: args.autoPlace })
      await host.settle()
      if (!outcome.ok) fail(outcome.reason)
      return { ...describeWalk(host), ...(outcome.kept ? { kept: outcome.kept } : {}) }
    },
  },
  {
    name: 'take_catch',
    title: 'Take a part of a catch from a remote',
    description:
      `The main station's side of Walk: takes one part of the file a remote caught with its microphone. A remote's Catch calls this once for each part; it is how a recorded file crosses the stations' line, which carries text. catchId names the catch, part and parts say which part of how many this is (at most ${WALK_MAX_PARTS}), data is that part of the file as base64 (at most ${WALK_PART_BYTES} bytes a part, ${WALK_MAX_BYTES / (1024 * 1024)} MB in all), mime is the kind of file as the recorder said. Until the last part is in, the answer counts the parts there are. With the last part the file is decoded and kept as a take, named name (else "Walk") with a number, cut at ${WALK_MAX_SEC} seconds; with autoPlace true it is laid as a stroke at the playhead, one undo step, otherwise it is a take with no stroke and becomes the brush. Fails in a sentence when a part is not readable, the catch is too large, this browser cannot decode that kind of file, or audio has not started here. Parts whose rest does not come within a minute are let go.`,
    area: 'input',
    input: object(
      {
        catchId: string('Names the catch: letters, digits, - and _.', { maxLength: 64 }),
        part: integer('Which part this is, from 1.', { minimum: 1, maximum: WALK_MAX_PARTS }),
        parts: integer('How many parts the catch has.', { minimum: 1, maximum: WALK_MAX_PARTS }),
        data: string('This part of the file, as base64.', { maxLength: Math.ceil(WALK_PART_BYTES / 3) * 4 }),
        mime: string('The kind of file, as the recorder said: audio/webm;codecs=opus, audio/mp4.', { maxLength: 80 }),
        name: string('What the take is called; a number is added.', { maxLength: WALK_NAME_MAX }),
        autoPlace: boolean('Lay it as a stroke at the playhead as well.'),
      },
      ['catchId', 'part', 'parts', 'data'],
    ),
    run: async (args: { catchId: string; part: number; parts: number; data: string; mime?: string; name?: string; autoPlace?: boolean }, host) => {
      if (!WALK_ID.test(args.catchId)) fail('A catch is named by letters, digits, - and _, 64 at most.')
      const taken = await host.takeCatch(args)
      if (taken.state === 'refused') fail(taken.reason)
      if (taken.state === 'waiting') return { partsIn: taken.have, parts: taken.of }
      await host.settle()
      return { kept: { ...taken.kept, durationSec: round(taken.kept.durationSec, 2) } }
    },
  },
]
