// The Record panel beside Input: the ways of recording that give something
// back. Sing's tools are with the live input's (`io.ts`); the panel's mode
// cells and the ways that came after it are here.

import { RECORD_MODES, RECORD_MODE_IDS, recordMode, type RecordModeId } from '@/pages/live/record-modes'

import type { AgentHost } from '../host'
import { choice, object, type AgentTool } from '../tool'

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
]
