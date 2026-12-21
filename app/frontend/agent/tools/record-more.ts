// The Record panel's later ways and the tools that came with them: Tape and
// its Shadow, Scrub inside Grains, Clean on a sound, and the open window
// beside Keep. The panel's list of its ways and its first ways are in `record.ts`.

import { WINDOW_MOMENTS_MAX, WINDOW_MOMENT_MAX_SEC, WINDOW_STAND_OUT_DB } from '@/audio/window-listen'
import { CLEAN_FADE_MS, CLEAN_JOINS, CLEAN_MAX_SEC, type CleanJoin } from '@/audio/clean'
import { REEL_MAX_SEC, REEL_SPEED_MAX } from '@/audio/reel'
import { SHADOW_AFTER, SHADOW_KINDS, type ShadowKind } from '@/audio/shadow'
import type { ModeSource } from '@/audio/live-engine'
import { SCRUB_PASS_MAX_SEC } from '@/pages/live/use-grains'
import { clockTime } from '@/pages/live/use-open-window'
import { TAPE_KEEPS, TAPE_SOURCES, type TapeKeeps } from '@/pages/live/use-reel'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, integer, list, number, object, round, type AgentTool } from '../tool'
import { describeGrains, describeKept } from './record'
import { findSound, needEngine } from './shared'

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

const scrubTools: AgentTool[] = [
  {
    name: 'scrub_grains',
    title: 'Scrub across the open sound by hand',
    description:
      `Scrub, a switch inside Grains in the Record panel: the wave of the open sound (open_grains) is dragged, and the sound is heard under the hand as it goes: forwards to the right, backwards to the left, as fast as the hand moves, silent while it is still. on switches it; with it on a press on the wave plays no grains. from and to (0 at the start of the sound to 1 at its end) make one drag from the one to the other in seconds (2 when left out, at most ${SCRUB_PASS_MAX_SEC}), at a steady speed, and switch Scrub on if it is off; to below from is backwards. It answers once the drag is over. The drag is in hand for keep_grains, which then keeps it as a take with its stroke where it was made; a new drag takes its place. The sound goes straight into the master: nothing of it is in the piece until it is kept. You cannot hear it; the person does. Whether Scrub is on is kept in the browser, not in the piece.`,
    area: 'input',
    input: object({
      on: boolean('Switch Scrub on (true) or off (false).'),
      from: number('Where the drag begins, 0 to 1 through the sound.', { minimum: 0, maximum: 1 }),
      to: number('Where the drag ends, 0 to 1 through the sound.', { minimum: 0, maximum: 1 }),
      seconds: number('How long the drag takes.', { minimum: 0.1, maximum: SCRUB_PASS_MAX_SEC }),
    }),
    run: async (args: { on?: boolean; from?: number; to?: number; seconds?: number }, host) => {
      const drags = args.from !== undefined || args.to !== undefined
      if (drags && (args.from === undefined || args.to === undefined)) fail('A drag needs both from and to.')
      if (drags && args.on === false) fail('A drag needs Scrub on: leave on out, or give true.')
      if (drags) {
        needEngine(host)
        if (!host.state().grains.sound) fail('No sound is open: open one with open_grains first.')
      }
      if (Object.values(args).some((value) => value !== undefined)) {
        const done = await host.scrubGrains(args)
        await host.settle()
        if (!done) fail(`Nothing was scrubbed: ${host.state().grains.note ?? 'the drag did not take'}`)
      }
      return describeGrains(host)
    },
  },
]

function describeClean(host: AgentHost) {
  const { clean } = host.state()
  if (!clean.sound) return { open: false, ...(clean.note ? { note: clean.note } : {}) }
  return {
    open: true,
    sound: { ...clean.sound, durationSec: round(clean.sound.durationSec, 2) },
    // In order. found false is one marked by hand; cut true is out of the copy.
    parts: clean.parts.map((part) => ({ id: part.id, fromSec: round(part.fromSec, 3), toSec: round(part.toSec, 3), cut: part.cut, found: part.found })),
    join: clean.join,
    fadeMs: clean.fade,
    // How long the cleaned copy would be.
    afterSec: round(clean.afterSec, 2),
    hearing: clean.hearing,
    ...(clean.note ? { note: clean.note } : {}),
  }
}

const cleanTools: AgentTool[] = [
  {
    name: 'clean_sound',
    title: 'Open a sound to clean loud parts out of',
    description:
      `Clean: opens a sound in a window as a wave and finds its sudden loud parts, the kind a slammed door, a cough or a knock leaves in a recording: stretches where the level jumps well above what is steady around them and is soon over. It is Clean audio in a sound's menu (a right-click on its row in the browser or on a stroke of it; under a finger the ⋯ cell on the row, or a long press on the stroke), Clean on the selected stroke in the paint bar, and Find's Clean audio for the sound in hand. soundId names the sound (list_sounds; a stroke's sound is its soundId in list_strokes); inHand true opens what Find's would: the selected stroke's sound, else the sound in hand. It reports the parts found, each with an id and its seconds; none of them is cut until set_clean cuts it. It finds loud and sudden and nothing else: it cannot tell a voice from any other sound, and a quiet voice is not found. A sound that is loud all along has no parts. close true shuts the window and keeps nothing. Sounds of up to ${CLEAN_MAX_SEC} seconds open. Without arguments it only reports what is open. The sound itself is never changed: keep_cleaned makes a copy. Nothing of this is in the piece.`,
    area: 'input',
    input: object({
      soundId: integer('The sound to open.'),
      inHand: boolean('Open the selected stroke\'s sound, else the sound in hand.'),
      close: boolean('Shut the window without keeping anything.'),
    }),
    run: async (args: { soundId?: number; inHand?: boolean; close?: boolean }, host) => {
      const opens = args.soundId !== undefined || args.inHand === true
      if (args.close === true) {
        if (opens) fail('Open a sound or close the window, not both.')
        host.closeClean()
        await host.settle()
        return describeClean(host)
      }
      if (opens) {
        needEngine(host)
        if (args.soundId !== undefined) findSound(host, args.soundId)
        else if (!host.state().grains.openable) fail('Nothing is in hand to open: give a soundId, or set_brush or select a stroke first.')
        const opened = await host.openClean({ soundId: args.soundId })
        await host.settle()
        if (!opened) fail(`Nothing was opened: ${host.state().clean.note ?? 'the sound could not be read'}`)
      }
      return describeClean(host)
    },
  },
  {
    name: 'set_clean',
    title: 'Cut loud parts and set how they are joined',
    description:
      `Clean, with a sound open (clean_sound): cut lists the ids of parts to cut out of the copy, restore the ids to put back (a part marked by hand goes when it is restored). add marks a stretch that was not found, fromSec to toSec, and cuts it. edges moves the start and end of one part, to take in all of a loud sound or to spare what lies beside it. join is how what is left is joined: "close" moves what comes after up to what came before, so the copy is shorter; "fill" keeps the length and fills each cut with the sound either side of it, turned round so it carries on without a step. fadeMs is the crossfade at each join, ${CLEAN_FADE_MS.min} to ${CLEAN_FADE_MS.max} milliseconds. hear "before" plays the sound as it is and "after" the cleaned copy, both from a little ahead of the first cut, beside the piece; "stop" stops it. You cannot hear either; the person does. It reports the parts, the join and how long the copy would be. join and fadeMs are kept in the browser; nothing is in the piece.`,
    area: 'input',
    input: object({
      cut: list('The ids of the parts to cut.', integer('A part\'s id.')),
      restore: list('The ids of the parts to put back.', integer('A part\'s id.')),
      add: object({ fromSec: number('Where the stretch begins, in seconds.', { minimum: 0 }), toSec: number('Where it ends, in seconds.', { minimum: 0 }) }, ['fromSec', 'toSec']),
      edges: object(
        { id: integer('The part.'), fromSec: number('Where it begins, in seconds.', { minimum: 0 }), toSec: number('Where it ends, in seconds.', { minimum: 0 }) },
        ['id', 'fromSec', 'toSec'],
      ),
      join: choice('How what is left is joined where a part was cut.', CLEAN_JOINS),
      fadeMs: number('The crossfade at a join, in milliseconds.', { minimum: CLEAN_FADE_MS.min, maximum: CLEAN_FADE_MS.max }),
      hear: choice('Play the sound as it is, the cleaned copy, or stop.', ['before', 'after', 'stop']),
    }),
    run: async (
      args: {
        cut?: number[]
        restore?: number[]
        add?: { fromSec: number; toSec: number }
        edges?: { id: number; fromSec: number; toSec: number }
        join?: CleanJoin
        fadeMs?: number
        hear?: 'before' | 'after' | 'stop'
      },
      host,
    ) => {
      const { clean } = host.state()
      const acts = Object.values(args).some((value) => value !== undefined)
      if (acts && !clean.sound) fail('No sound is open to clean: open one with clean_sound first.')
      if (args.hear === 'before' || args.hear === 'after') needEngine(host)
      const span = args.add ?? args.edges
      if (span && clean.sound && (span.toSec <= span.fromSec || span.fromSec >= clean.sound.durationSec)) {
        fail(`A part runs from fromSec to a later toSec inside the sound, which is ${round(clean.sound.durationSec, 2)} seconds long.`)
      }
      const named = [...(args.cut ?? []), ...(args.restore ?? []), ...(args.edges ? [args.edges.id] : [])]
      const missing = named.filter((id) => !clean.parts.some((part) => part.id === id))
      if (missing.length > 0) fail(`No part has the id ${missing.join(', ')}: the parts are ${clean.parts.map((part) => part.id).join(', ') || 'none'}.`)
      if (acts) {
        const done = await host.setClean({ cut: args.cut, restore: args.restore, add: args.add, edges: args.edges, join: args.join, fade: args.fadeMs, hear: args.hear })
        await host.settle()
        if (!done) fail(`Clean did not take that: ${host.state().clean.note ?? 'a part named is not there'}`)
      }
      return describeClean(host)
    },
  },
  {
    name: 'keep_cleaned',
    title: 'Keep the cleaned copy as a take',
    description:
      'Keep in the Clean window: the open sound with its cut parts out and joined becomes a take of its own, named after the sound ("Rain clean 4"), listed under Takes and put in hand as the brush. The sound that was opened, and every stroke painted with it, stays as it is: to use the copy in a stroke\'s place, paint or replace with the new take. The window shuts. No stroke is laid, so there is nothing for undo to take back; delete_take removes the copy. Fails when nothing is cut.',
    area: 'input',
    input: NO_ARGUMENTS,
    needsAudio: true,
    run: async (_args: Record<string, never>, host) => {
      needEngine(host)
      const outcome = await host.keepCleaned()
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return { ...describeKept(host, outcome), ...describeClean(host) }
    },
  },
]

function describeWindow(host: AgentHost) {
  const { openWindow } = host.state()
  return {
    listening: openWindow.listening,
    // By the clock on the person's computer.
    since: openWindow.sinceMs === null ? null : clockTime(openWindow.sinceMs),
    listenedSec: round(openWindow.heardSec, 0),
    standOutDb: openWindow.standOut,
    // Oldest first. at is when it happened, by the clock; byDb how far it stood above the room at its loudest.
    moments: openWindow.moments.map((moment) => ({ id: moment.id, at: clockTime(moment.atMs), durationSec: round(moment.durationSec, 2), byDb: round(moment.byDb, 1) })),
    holdsAtMost: { moments: WINDOW_MOMENTS_MAX, secondsEach: WINDOW_MOMENT_MAX_SEC },
    hearing: openWindow.hearing,
    ...(openWindow.note ? { note: openWindow.note } : {}),
  }
}

const windowTools: AgentTool[] = [
  {
    name: 'open_window',
    title: 'Leave the input listening for what stands out',
    description:
      `The open window, the cell beside Keep in the top bar: the live input is left listening for as long as it is on, and only what stood out from the room's steady level is kept, as short moments, each with the time it happened by the clock. on true opens it, but only over a live input that is already on: this never opens the microphone, which is the person's to switch on (set_live_input, or their press on the window's own switch); on false shuts it, and the moments stay. standOutDb is how far above the steady level a sound must rise, ${WINDOW_STAND_OUT_DB.min} to ${WINDOW_STAND_OUT_DB.max} decibels; the steady level is followed slowly, so a sound that stays becomes the room. At most ${WINDOW_MOMENTS_MAX} moments of at most ${WINDOW_MOMENT_MAX_SEC} seconds are held; past that the one that stood out least is let go, and everything else it hears is let go as it passes. hear plays a moment by its id beside the piece (hear 0 stops); drop lets one go; clear true lets all go. Without arguments it only reports: whether it listens and since when, and the moments. Nothing leaves the person's computer and nothing is in the piece until keep_moment. A browser may put a tab in the background to sleep, and it then hears nothing: the Mac app suits long listening best. You cannot hear the moments; the person does. standOutDb is kept in the browser.`,
    area: 'input',
    input: object({
      on: boolean('Open the window over a live input that is already on (true), or shut it (false).'),
      standOutDb: number('How far above the room a sound must rise to be kept, in decibels.', { minimum: WINDOW_STAND_OUT_DB.min, maximum: WINDOW_STAND_OUT_DB.max }),
      hear: integer('Play the moment with this id; 0 stops what plays.', { minimum: 0 }),
      drop: integer('Let the moment with this id go.', { minimum: 1 }),
      clear: boolean('Let every moment go.'),
    }),
    run: async (args: { on?: boolean; standOutDb?: number; hear?: number; drop?: number; clear?: boolean }, host) => {
      const state = host.state()
      if (args.on === true) {
        needEngine(host)
        if (!state.input.enabled && !state.openWindow.listening) {
          fail('The live input is off, and the open window does not open the microphone for you: ask the person to open the window themselves, or switch the input on with set_live_input if they asked for that, then try again.')
        }
      }
      if (args.hear !== undefined && args.hear > 0) needEngine(host)
      const named = [args.hear, args.drop].filter((id): id is number => id !== undefined && id > 0)
      const missing = named.filter((id) => !state.openWindow.moments.some((moment) => moment.id === id))
      if (missing.length > 0) fail(`No moment has the id ${missing.join(', ')}: the moments are ${state.openWindow.moments.map((moment) => moment.id).join(', ') || 'none'}.`)
      if (Object.values(args).some((value) => value !== undefined)) {
        const done = await host.setOpenWindow({
          on: args.on,
          standOut: args.standOutDb,
          hear: args.hear === undefined ? undefined : args.hear === 0 ? null : args.hear,
          drop: args.drop,
          clear: args.clear,
        })
        await host.settle()
        if (!done) fail(`The window did not take that: ${host.state().openWindow.note ?? 'what was asked could not be done'}`)
      }
      return describeWindow(host)
    },
  },
  {
    name: 'keep_moment',
    title: 'Keep a moment the open window heard',
    description:
      'Keeps what the open window heard (open_window lists the moments). id keeps that moment as a take of its own ("Moment 4"), listed under Takes and put in hand as the brush; it then leaves the list. toGrains true joins every moment, oldest first with a short gap between, into one take ("Moments 5") and opens it in Grains in the Record panel, to play grains from or scrub (play_grains, scrub_grains); the list stays. No stroke is laid either way: paint with the take to put it in the piece. Fails when there is no such moment, or none at all.',
    area: 'input',
    input: object({
      id: integer('The moment to keep.', { minimum: 1 }),
      toGrains: boolean('Join all the moments into one take and open it in Grains.'),
    }),
    needsAudio: true,
    run: async (args: { id?: number; toGrains?: boolean }, host) => {
      needEngine(host)
      if ((args.id === undefined) === (args.toGrains !== true)) fail('Give the id of a moment to keep, or toGrains true for all of them, not both.')
      const outcome = await host.keepMoment({ id: args.id, toGrains: args.toGrains })
      await host.settle()
      if (!outcome.kept) fail(outcome.reason)
      return { ...describeKept(host, outcome), ...describeWindow(host), ...(args.toGrains ? { grains: describeGrains(host) } : {}) }
    },
  },
]

export const recordMoreTools: AgentTool[] = [...tapeTools, ...scrubTools, ...cleanTools, ...windowTools]
