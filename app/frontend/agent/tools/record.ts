// The Record panel beside Input: the ways of recording that give something
// back. Sing's tools are with the live input's (`io.ts`); the panel's mode
// cells and the ways that came after it are here.

import { RECORD_MODES, RECORD_MODE_IDS, recordMode, type RecordModeId } from '@/pages/live/record-modes'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, object, round, type AgentTool } from '../tool'
import { needEngine } from './shared'
import { describeStroke } from './strokes'

/** The panel as it stands: the way that is shown, the ways at work, and every way with what it is. */
function describeRecord(host: AgentHost) {
  const { record } = host.state()
  return {
    mode: record.mode,
    shows: recordMode(record.mode).label,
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

/** What a Keep of a record mode made, as the caller is told of it. */
function describeKept(host: AgentHost, outcome: Extract<Awaited<ReturnType<AgentHost['keepFrozen']>>, { kept: true }>) {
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
      'The Record panel beside Input (the chain of the Mic) holds ways of recording that give something back, one cell each; the controls of the one that is picked stand under the cells. mode picks the way that is shown and brings the panel up. Picking a way only shows it: nothing starts or stops, and a way that is at work goes on (running lists those). Without arguments it only reports: the way shown, the ways at work, and every way with what it does. Each way has tools of its own. The choice is kept in the browser, not in the piece.',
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
      'Freeze, in the Record panel beside Input: the sound of one instant is held as an endless still sound. hold true catches what the keys (as heard, after their effects) and the live input (while it is on) sound at that moment and keeps it sounding until hold false; a second hold true catches the moment anew. Caught in silence it waits and holds the next sound that comes, so play first (play_notes) and hold while it sounds. It never opens the microphone. latch true makes a press of the cell hold until the next press, for the person\'s hands; latch false lets go of what is held. What is let go dies away in about a second. Without arguments it only reports: whether a moment is held, how many seconds of the last one are in hand (inHandSec), and the note that says why nothing was held or kept. The held sound is made by the engine\'s Sustain device on a voice of its own, straight into the master: nothing of it is in the piece until keep_frozen. You cannot hear it; the person does. The latch is kept in the browser, not in the piece.',
    area: 'input',
    input: object({
      hold: boolean('Hold the sound of this moment (true), or let go of what is held (false).'),
      latch: boolean('A press of the cell holds until the next press (true), or only while it is held down (false).'),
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
]
