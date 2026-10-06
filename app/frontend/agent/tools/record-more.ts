// The Record panel's later ways and the tools that came with them: Tape and
// its Shadow, Scrub inside Grains, Clean on a sound, and the open window
// beside Keep. The panel's mode cells and its first ways are in `record.ts`.

import { REEL_MAX_SEC, REEL_SPEED_MAX } from '@/audio/reel'
import { SHADOW_AFTER, SHADOW_KINDS, type ShadowKind } from '@/audio/shadow'
import type { ModeSource } from '@/audio/live-engine'
import { TAPE_KEEPS, TAPE_SOURCES, type TapeKeeps } from '@/pages/live/use-reel'

import type { AgentHost } from '../host'
import { boolean, choice, fail, number, object, round, type AgentTool } from '../tool'
import { describeKept } from './record'
import { needEngine } from './shared'

function describeTape(host: AgentHost) {
  const { tape } = host.state()
  return {
    recording: tape.recording,
    playing: tape.playing,
    // Its length at normal speed.
    reel: tape.reel ? { durationSec: round(tape.reel.durationSec, 2), recordedFast: tape.reel.fast } : null,
    from: tape.from,
    fast: tape.fast,
    speed: round(tape.speed, 3),
    wobble: tape.wobble,
    shadow: { on: tape.shadow, afterSec: tape.after, kind: tape.kind },
    keeps: tape.keeps,
    // What keep_tape would keep now: of the reel's pass, and of the line under the shadow.
    inHandSec: { reel: round(tape.passSec, 2), line: round(tape.lineSec, 2) },
    ...(tape.note ? { note: tape.note } : {}),
  }
}

const tapeTools: AgentTool[] = [
  {
    name: 'tape_reel',
    title: 'Record onto the tape reel and play it by hand',
    description:
      `Tape, in the Record panel beside Input: a reel. record true records what sounds on from ("input" the live input, which it opens if it is off as Record does; "keys" the keys as they are heard; "piece" the piece's own output) onto the reel, in place of what is on it, until record false, at most ${REEL_MAX_SEC} seconds; play something meanwhile (play_notes, set_transport). play true plays the reel round and round, heard with the piece, until play false. speed is the speed the hand asks for while it plays: 1 its own speed, 0.5 half (an octave down), 2 double (an octave up), below 0 backwards, 0 standing still, from -${REEL_SPEED_MAX} to ${REEL_SPEED_MAX}; pitch follows speed as on a machine, and the reel glides to a new speed. wobble 0 to 1 makes it run unsteadily. fast true records the next reel at double speed, so playing it at speed 1 is twice as long and an octave lower. keeps sets what the panel's Keep keeps. Without arguments it only reports: the reel, whether it records or plays, the settings, Shadow, how many seconds are in hand for keep_tape and the note that says why nothing was recorded, played or kept. The reel is the page's own, straight into the master: nothing of it is in the piece until keep_tape. You cannot hear it; the person does. from, fast, wobble and keeps are kept in the browser, not in the piece.`,
    area: 'input',
    input: object({
      record: boolean('Start recording onto the reel (true), or end the recording so that what sounded is the reel (false).'),
      play: boolean('Play the reel (true) or stop it (false).'),
      from: choice('What the reel records.', TAPE_SOURCES),
      fast: boolean('Record the next reel at double speed, so normal playback is slow and low.'),
      speed: number('The speed of the reel: 1 its own, below 0 backwards.', { minimum: -REEL_SPEED_MAX, maximum: REEL_SPEED_MAX }),
      wobble: number('How unsteadily the reel runs, 0 to 1.', { minimum: 0, maximum: 1 }),
      keeps: choice('What Keep in the panel keeps: the reel\'s pass, or the line, the shadow or both.', TAPE_KEEPS),
    }),
    run: async (
      args: { record?: boolean; play?: boolean; from?: ModeSource; fast?: boolean; speed?: number; wobble?: number; keeps?: TapeKeeps },
      host,
    ) => {
      if (args.record === true || args.play === true) needEngine(host)
      if (args.record === true && args.play === true) fail('The reel records or plays, not both: record first, then play.')
      if (Object.values(args).some((value) => value !== undefined)) await host.setTape(args)
      await host.settle()
      const { tape } = host.state()
      if (args.record === true && !tape.recording) fail(`The reel is not recording: ${tape.note ?? 'the press did not take'}`)
      if (args.play === true && !tape.playing) fail(`The reel is not playing: ${tape.note ?? 'the press did not take'}`)
      return describeTape(host)
    },
  },
  {
    name: 'shadow_playing',
    title: 'Return what is played as a shadow',
    description:
      `Shadow, a switch inside Tape in the Record panel: what is played comes back a few seconds later, made over, and keeps coming back as the playing goes on. on true starts it; it follows what Tape records from where that is the live input or the keys (tape_reel from), and refuses with "piece". afterSec is how long after it was played a stretch comes back, ${SHADOW_AFTER.min} to ${SHADOW_AFTER.max} seconds; the line is taken a stretch of that length at a time. kind is how it comes back: "half" at half speed (twice as long, an octave lower, so shadows overlap), "back" backwards, "octave" an octave down in its own time. Changing afterSec or kind begins the line afresh. The shadow goes straight into the master and is in no take until keep_tape with what "line", "shadow" or "both". Play with play_notes, or the person plays. You cannot hear it; the person does. afterSec and kind are kept in the browser, not in the piece.`,
    area: 'input',
    input: object({
      on: boolean('Switch Shadow on (true) or off (false).'),
      afterSec: number('How many seconds later a stretch comes back.', { minimum: SHADOW_AFTER.min, maximum: SHADOW_AFTER.max }),
      kind: choice('How the shadow comes back.', SHADOW_KINDS),
    }),
    run: async (args: { on?: boolean; afterSec?: number; kind?: ShadowKind }, host) => {
      if (args.on === true) needEngine(host)
      if (Object.values(args).some((value) => value !== undefined)) {
        await host.setShadow({ on: args.on, after: args.afterSec, kind: args.kind })
      }
      await host.settle()
      const { tape } = host.state()
      if (args.on === true && !tape.shadow) fail(`Shadow is not on: ${tape.note ?? 'the switch did not take'}`)
      return describeTape(host)
    },
  },
  {
    name: 'keep_tape',
    title: 'Keep what the tape or the shadow sounded',
    description:
      'Keep in the Record panel, Tape. what "reel" keeps the pass of the reel that was heard since Play, rendered as it sounded with its speed moves, Reverse and Wobble: a take ("Tape 3") with its stroke where Play was pressed; a reel that still plays is stopped first. what "line" keeps what was played under the shadow, "shadow" the shadow as it sounded, "both" the two as two takes ("Line 4", "Shadow 5"), each with its stroke where it sounded; the line then begins afresh. Left out, what is what the panel\'s picker says (keeps in tape_reel). Each is at most one pass of the loop long; past the end of the loop it is two strokes of one take. One undo step. It is audio once kept, a take like any other (source "take" in list_sounds): the piece carries no speed or shadow. Fails when there is nothing in hand.',
    area: 'input',
    input: object({
      what: choice('What to keep.', TAPE_KEEPS),
    }),
    needsAudio: true,
    run: async (args: { what?: TapeKeeps }, host) => {
      needEngine(host)
      const outcome = await host.keepTape(args.what)
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return { ...describeKept(host, outcome), ...describeTape(host) }
    },
  },
]

export const recordMoreTools: AgentTool[] = [...tapeTools]
