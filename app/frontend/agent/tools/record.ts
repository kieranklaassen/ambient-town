// The Record panel beside Input: the ways of recording that give something
// back. Sing's tools are with the live input's (`io.ts`); the panel's list
// of its ways and the ways that came after Sing are here.

import { pieceSecOf } from '@/audio/loop-brace'
import { PROMPT_KINDS, PROMPT_SHAPES, type PromptKind } from '@/audio/prompts'
import { RECORD_MODES, RECORD_MODE_IDS, recordMode, type RecordModeId } from '@/pages/live/record-modes'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, integer, number, object, round, string, type AgentTool } from '../tool'
import { findSound, needEngine } from './shared'
import { describeStroke } from './strokes'

/** The panel as it stands: the list or the way that is shown, the ways at work, and every way with what it is. */
function describeRecord(host: AgentHost) {
  const { record } = host.state()
  return {
    // The way that was gone into last; its controls are up only while view is 'way'.
    mode: record.mode,
    view: record.inside ? ('way' as const) : ('list' as const),
    shows: record.inside ? recordMode(record.mode).label : 'The list of the ways',
    running: record.running,
    modes: RECORD_MODES.map((mode) => ({ mode: mode.id, label: mode.label, what: mode.info })),
  }
}

function describeFreeze(host: AgentHost) {
  const { freeze } = host.state()
  return {
    held: freeze.held,
    latch: freeze.latch,
    // What keep_frozen would keep now.
    inHandSec: round(freeze.heldSec, 2),
    ...(freeze.note ? { note: freeze.note } : {}),
  }
}

export function describeGrains(host: AgentHost) {
  const { grains } = host.state()
  return {
    sound: grains.sound ? { ...grains.sound, durationSec: round(grains.sound.durationSec, 2) } : null,
    // What open_grains opens when it is given no soundId.
    ...(grains.openable ? { wouldOpen: grains.openable } : {}),
    sounding: grains.sounding,
    spot: grains.spot === null ? null : round(grains.spot, 3),
    hold: grains.hold,
    scrub: grains.scrub,
    sizeMs: grains.size,
    spray: grains.spray,
    density: grains.density,
    pitch: grains.pitch,
    // What keep_grains would keep now.
    inHandSec: round(grains.scrubSec > 0 ? grains.scrubSec : grains.heldSec, 2),
    ...(grains.note ? { note: grains.note } : {}),
  }
}

function describeAnswer(host: AgentHost) {
  const { answer } = host.state()
  return {
    on: answer.on,
    // 'call' while the call sounds, 'answer' while the room for the answer is open.
    ...(answer.phase ? { phase: answer.phase, round: answer.round } : {}),
    from: answer.from,
    beats: answer.beats,
    lengthSec: round(answer.lengthSec, 2),
    lead: answer.lead,
    ...(answer.note ? { note: answer.note } : {}),
  }
}

function describePrompt(host: AgentHost) {
  const { prompt } = host.state()
  return {
    // Its notes are on the field and on the keys only while Play this is the way shown.
    shown: prompt.shown,
    kind: prompt.kind,
    name: prompt.name,
    words: prompt.words,
    lengthSec: round(prompt.lengthSec, 2),
    notes: prompt.notes.map((one) => ({ note: one.note, atSec: round(one.atSec, 3), durSec: round(one.durationSec, 3) })),
    // Where on the loop its ghost notes begin.
    onFieldAtSec: round(pieceSecOf(prompt.atSec), 2),
    shapes: PROMPT_SHAPES[prompt.kind].map((shape) => shape.name),
  }
}

/** What a Keep of a record mode made, as the caller is told of it. */
export function describeKept(host: AgentHost, outcome: Extract<Awaited<ReturnType<AgentHost['keepFrozen']>>, { kept: true }>) {
  return {
    kept: outcome.takes.map((take) => ({
      soundId: take.soundId,
      name: take.name,
      durationSec: round(take.durationSec, 2),
      strokes: take.strokes.map((stroke) => describeStroke(stroke)),
    })),
    ...(host.state().takesPersistent ? {} : { takesNote: 'This browser is not keeping takes: they last until the page closes.' }),
  }
}

export const recordTools: AgentTool[] = [
  {
    name: 'set_record_mode',
    title: 'Show a way of recording in the Record panel',
    description:
      'The Record panel beside Input (the chain of the Mic) holds ways of recording that give something back. It opens as a list of them, one row each, with a mark on a way that is at work; going into a way puts its controls in the place of the list, under a head with the way back. mode goes into that way and brings the panel up. Going into a way only shows it: nothing starts or stops, and a way that is at work goes on (running lists those). Without arguments it only reports: view (list, or way while a way\'s controls are up), the way gone into last, the ways at work, and every way with what it does. The way back to the list is the person\'s: you name a way outright and read the marks from running. Each way has tools of its own. The way gone into last is kept in the browser, not in the piece.',
    area: 'input',
    input: object({
      mode: choice('The way of recording to show.', RECORD_MODE_IDS),
    }),
    run: async (args: { mode?: RecordModeId }, host) => {
      if (args.mode !== undefined) host.setRecordMode(args.mode)
      await host.settle()
      return describeRecord(host)
    },
  },
  {
    name: 'freeze_moment',
    title: 'Freeze a moment as an endless still sound',
    description:
      'Freeze, in the Record panel beside Input: the sound of one instant is held as an endless still sound. hold true catches what the keys (as heard, after their effects) and the live input (while it is on) sound at that moment and keeps it sounding until hold false; a second hold true catches the moment anew. Caught in silence it waits and holds the next sound that comes, so play first (play_notes) and hold while it sounds. It never opens the microphone. latch true makes a press of the pad hold until the next press, for the person\'s hands; latch false lets go of what is held. What is let go dies away in about a second. Without arguments it only reports: whether a moment is held, how many seconds of the last one are in hand (inHandSec), and the note that says why nothing was held or kept. The held sound is made by the engine\'s Sustain device on a voice of its own, straight into the master: nothing of it is in the piece until keep_frozen. You cannot hear it; the person does. The latch is kept in the browser, not in the piece.',
    area: 'input',
    input: object({
      hold: boolean('Hold the sound of this moment (true), or let go of what is held (false).'),
      latch: boolean('A press of the pad holds until the next press (true), or only while it is held down (false).'),
    }),
    run: async (args: { hold?: boolean; latch?: boolean }, host) => {
      if (args.hold === true) needEngine(host)
      if (args.hold !== undefined || args.latch !== undefined) await host.setFreeze({ hold: args.hold, latch: args.latch })
      await host.settle()
      const { freeze } = host.state()
      if (args.hold === true && !freeze.held) fail(`Nothing is held: ${freeze.note ?? 'the hold did not take'}`)
      return describeFreeze(host)
    },
  },
  {
    name: 'keep_frozen',
    title: 'Keep the frozen moment as a take',
    description:
      'Keeps the last moment Freeze held (freeze_moment) as a stroke on the timeline: Keep in the Record panel, Freeze. A moment that is still held is let go first and its sound is waited for while it dies away. It lands as a take ("Freeze 3") with its stroke where the hold began, as long as the moment sounded and at most one pass of the loop; past the end of the loop it is two strokes of one take. One undo step. It is audio once kept, a take like any other (source "take" in list_sounds). Fails when nothing has been frozen since the last Keep.',
    area: 'input',
    input: NO_ARGUMENTS,
    needsAudio: true,
    run: async (_args: Record<string, never>, host) => {
      needEngine(host)
      const outcome = await host.keepFrozen()
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return { ...describeKept(host, outcome), ...describeFreeze(host) }
    },
  },
  {
    name: 'open_grains',
    title: 'Open a sound as a wave for grains',
    description:
      'Grains, in the Record panel beside Input: any sample, take or stroke\'s sound is opened as a wave, and play_grains then plays small grains of it from a spot. soundId names the sound (list_sounds; a stroke\'s sound is its soundId in list_strokes). Without it this opens what the panel\'s Open would: the sound of the selected stroke, with the spot where that stroke begins in it, else the sound in hand (set_brush). at puts the spot, 0 at the start of the sound to 1 at its end. Opening lets go of grains that sound. The open sound is the page\'s, not the piece\'s: it is gone when the page is, and nothing of it is in the piece until keep_grains.',
    area: 'input',
    input: object({
      soundId: integer('The sound to open. Left out, the selected stroke\'s sound, else the sound in hand.'),
      at: number('Where the spot is put, 0 to 1 through the sound.', { minimum: 0, maximum: 1 }),
    }),
    needsAudio: true,
    run: async (args: { soundId?: number; at?: number }, host) => {
      needEngine(host)
      if (args.soundId !== undefined) findSound(host, args.soundId)
      else if (!host.state().grains.openable) fail('Nothing is in hand to open: give a soundId, or set_brush or select a stroke first.')
      const opened = await host.openGrains({ soundId: args.soundId, at: args.at })
      await host.settle()
      if (!opened) fail(`Nothing was opened: ${host.state().grains.note ?? 'the sound could not be read'}`)
      return describeGrains(host)
    },
  },
  {
    name: 'play_grains',
    title: 'Play grains from a spot of the open sound',
    description:
      'Grains, in the Record panel: plays small grains of the sound open_grains opened, from one spot of it. on true presses the spot (at, 0 to 1 through the sound; left out, where the spot already is, or the middle) and the grains sound until on false; at alone moves the spot under grains that sound. size is how long a grain lasts in milliseconds (10 to 2000), spray how far from the spot grains may start (0 on the spot, 1 all over the sound), density how many overlap (1 to 16); all three are heard at once. pitch is a note number: 60 plays the sound at its own pitch, 72 an octave up; it is what a key sets, and while grains sound a key played by the person sets it and does not play the instrument. hold true keeps grains sounding after the person lets go of a press; hold false lets go of grains nobody is pressing. Without arguments it only reports: the open sound, the spot, the settings, whether grains sound, how many seconds are in hand for keep_grains (inHandSec) and the note that says why nothing opened, played or was kept. The grains are made by the engine\'s Grain device on a voice of its own, straight into the master: nothing of them is in the piece until keep_grains. You cannot hear them; the person does. Hold and the three settings are kept in the browser, not in the piece.',
    area: 'input',
    input: object({
      on: boolean('Press the spot so grains sound (true), or let them go (false).'),
      at: number('The spot, 0 to 1 through the sound.', { minimum: 0, maximum: 1 }),
      size: number('How long a grain lasts, in milliseconds.', { minimum: 10, maximum: 2000 }),
      spray: number('How far from the spot a grain may start, 0 to 1.', { minimum: 0, maximum: 1 }),
      density: number('How many grains overlap.', { minimum: 1, maximum: 16 }),
      pitch: integer('The pitch of the grains as a note number; 60 is the sound at its own pitch.', { minimum: 0, maximum: 127 }),
      hold: boolean('Grains go on after a press is let go (true), or sound only while it is pressed (false).'),
    }),
    run: async (
      args: { on?: boolean; at?: number; size?: number; spray?: number; density?: number; pitch?: number; hold?: boolean },
      host,
    ) => {
      if (args.on === true) needEngine(host)
      if (Object.values(args).some((value) => value !== undefined)) await host.playGrains(args)
      await host.settle()
      const { grains } = host.state()
      if (args.on === true && !grains.sounding) fail(`Nothing sounds: ${grains.note ?? 'the press did not take'}`)
      return describeGrains(host)
    },
  },
  {
    name: 'keep_grains',
    title: 'Keep what the grains played',
    description:
      'Keeps what play_grains (or the person, on the wave) just played: Keep in the Record panel, Grains. After scrub_grains (or a drag by the person with Scrub on) it keeps that drag instead, as a take named "Scrub 3". Grains that still sound are let go first and their ring is waited for. It lands as a take ("Grains 3") with its stroke where the first press was, as long as it sounded and at most one pass of the loop; past the end of the loop it is two strokes of one take. Presses with less than two seconds between them are one phrase. One undo step. It is audio once kept, a take like any other (source "take" in list_sounds). Fails when nothing was played since the last Keep. as "instrument" does the panel\'s Instrument in its place: the open sound goes under the keys as the Grain instrument, on the spot, Size, Spray and Density set here, and becomes the sound in hand; one undo step takes the instrument back, and nothing is kept as a take.',
    area: 'input',
    input: object({
      as: choice('A take of what was heard (the default), or the open sound as the instrument under the keys.', ['take', 'instrument']),
    }),
    needsAudio: true,
    run: async (args: { as?: 'take' | 'instrument' }, host) => {
      needEngine(host)
      if (args.as === 'instrument') {
        const made = await host.grainsAsInstrument()
        await host.settle()
        if (!made) fail(`The instrument was not set: ${host.state().grains.note ?? 'no sound is open'}`)
        return { instrument: host.state().instrumentId, ...describeGrains(host) }
      }
      const outcome = await host.keepGrains()
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return { ...describeKept(host, outcome), ...describeGrains(host) }
    },
  },
  {
    name: 'answer_piece',
    title: 'Call, and leave room for an answer',
    description:
      'Answer the piece, in the Record panel beside Input: a short call sounds, then the same length is left empty for an answer, round after round until on false. from "key" makes the call by rule from the piece\'s key and the chord that sounds now (the notes of that chord, in one of six shapes, another each round; the key\'s own chord when no chord plays), on a second copy of the instrument under the keys; from "stroke" lifts it from the selected stroke (select_stroke): its sound from where the stroke begins in it. beats is the length of the call and of the room after it: 2, 4 or 8 beats, which lengthSec gives in seconds at the piece\'s tempo. lead true makes the notes answered on the keys the next call (with from "key"). The answer is whatever is played while phase is "answer": by the person on the keys or into the live input, or by you with play_notes. Nothing is scored and there is no right answer. The call goes straight into the master and is in no take; nothing of it is in the piece. The room for the answer is marked on the field at the playhead. Without arguments it only reports: whether it runs, the round and its phase, the settings and the note that says why it did not start. You cannot hear the call; the person does. from, beats and lead are kept in the browser, not in the piece.',
    area: 'input',
    input: object({
      on: boolean('Start calling (true) or stop (false).'),
      from: choice('Where the call comes from.', ['key', 'stroke']),
      beats: choice('How long the call is, and the room for the answer, in beats.', [2, 4, 8]),
      lead: boolean('The answer played on the keys becomes the next call (true), or every call is made afresh (false).'),
    }),
    run: async (args: { on?: boolean; from?: 'key' | 'stroke'; beats?: 2 | 4 | 8; lead?: boolean }, host) => {
      if (args.on === true) needEngine(host)
      if (Object.values(args).some((value) => value !== undefined)) await host.setAnswer(args)
      await host.settle()
      const { answer } = host.state()
      if (args.on === true && !answer.on) fail(`Answer did not start: ${answer.note ?? 'the switch did not take'}`)
      return describeAnswer(host)
    },
  },
  {
    name: 'keep_answer',
    title: 'Keep what was played in answer',
    description:
      'Keeps what was played in answer to the calls of answer_piece: Keep in the Record panel, Answer. Answer is switched off first. What the keys and the live input hold lands as takes ("Answer 3") with their strokes where they were played, as keep_played lays them; the call is in none of them. While the timeline runs only what lies where an answer had the floor is kept; with the timeline standing still, all that was played since. One undo step. Fails when nothing was played in answer.',
    area: 'input',
    input: NO_ARGUMENTS,
    needsAudio: true,
    run: async (_args: Record<string, never>, host) => {
      needEngine(host)
      const outcome = await host.keepAnswer()
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return { ...describeKept(host, outcome), ...describeAnswer(host) }
    },
  },
  {
    name: 'show_prompt',
    title: 'Show something to play',
    description:
      'Play this, in the Record panel beside Input: shows the person something small to play, made by rule from the piece\'s key and the chord that sounds now (the key\'s own chord when none plays). kind picks a chord to hold, a pattern to repeat or a phrase to play; another true draws a different shape of that kind by lot; shape picks one by its name (shapes lists the names of the kind shown). Any of them brings the panel up on Play this, and the prompt is then drawn on a stave in the panel, as ghost notes on the field at the playhead, and as marked keys on the keyboard, with one line of words. It reports the prompt: its name, its words, and its notes (note numbers, each with where it lies and how long it lasts, in seconds), all on the keys from C3 to E♭4 and in the key. It is a suggestion: nothing plays it, nothing listens for it and nothing is scored. You can play it yourself with play_notes from the notes reported. What the person plays is kept by keep_played, as anything played is. Without arguments it only reports the prompt as it stands. The kind and the shape are kept in the browser, not in the piece.',
    area: 'input',
    input: object({
      kind: choice('What kind of thing to play.', PROMPT_KINDS),
      another: boolean('Draw a different shape of the kind by lot.'),
      shape: string('A shape by its name, of the kind given or the kind shown: "Still water".'),
    }),
    run: async (args: { kind?: PromptKind; another?: boolean; shape?: string }, host) => {
      if (args.kind !== undefined || args.another || args.shape !== undefined) {
        const found = host.setPrompt({ kind: args.kind, another: args.another, shape: args.shape })
        if (!found) {
          const kind = args.kind ?? host.state().prompt.kind
          fail(`No ${kind} is called "${args.shape}". The ${kind}s are: ${PROMPT_SHAPES[kind].map((shape) => shape.name).join(', ')}.`)
        }
      }
      await host.settle()
      return describePrompt(host)
    },
  },
]
