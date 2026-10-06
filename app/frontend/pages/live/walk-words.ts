// Every sentence Walk shows on a remote: the cells in its station list.

import { infoText } from '@kieranklaassen/live-mix/react'

import { WALK_MAX_SEC } from '@/audio/walk-catch'
import type { WalkPhase } from './use-walk'

export const WALK = {
  label: 'Walk',
  heading: 'Walk',
  info: `Catch sounds where you are, with this station's own microphone: each catch lands on the main station as a take. This station plays nothing; the main station does. A catch is at most ${WALK_MAX_SEC} seconds.`,
  catch: 'Catch',
  autoPlace: 'Auto place',
  noteInfo: 'What became of the last catch: where it landed on the main station, or why it did not get there.',
}

/** What the Catch cell reads. */
export function walkCatchLabel(phase: WalkPhase, clock: string, sent: { have: number; of: number } | null): string {
  if (phase === 'opening') return 'Microphone…'
  if (phase === 'recording') return `Stop ${clock}`
  if (phase === 'sending') return sent ? `Sending ${sent.have}/${sent.of}` : 'Sending…'
  return WALK.catch
}

export function walkCatchInfo(phase: WalkPhase, main: string | null): string {
  const where = main ?? 'the main station'
  if (phase === 'opening') return 'Waits for the microphone: the browser asks you for it the first time.'
  if (phase === 'recording') return infoText(`Recording from this station's microphone. A press ends the catch and sends it to ${where}.`, `At ${WALK_MAX_SEC} seconds it ends and is sent by itself.`)
  if (phase === 'sending') return `The catch is on its way to ${where}, as a file in parts over the stations' line. The cell is free again when ${where} has it.`
  return infoText(
    `Records from this station's microphone until it is pressed again, then sends what it caught to ${where}, where it is kept as a take.`,
    `At most ${WALK_MAX_SEC} seconds a catch. The microphone is open only while a catch is recorded, and nothing is played here.`,
  )
}

export function walkAutoPlaceInfo(on: boolean, main: string | null): string {
  const where = main ?? 'the main station'
  return on
    ? `On: each catch is laid as a stroke where the playhead of ${where} is when it arrives, and can be undone there. Off, a catch is only a take under Takes.`
    : `Off: a catch is a take under Takes on ${where}, and the brush there. On, each catch is also laid as a stroke where its playhead is when the catch arrives.`
}
