import { useSyncExternalStore, type ReactNode } from 'react'

import { DeviceFrame, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { LIST_FRAME } from './instrument-rack'
import { RECORD_MODES, RECORD_ROW_CELLS, recordMode, type RecordModeId } from './record-modes'
import AnswerBody, { type AnswerTools } from './record-answer'
import FreezeBody, { type FreezeTools } from './record-freeze'
import GrainsBody, { type GrainsTools } from './record-grains'
import InstrumentBody, { type InstrumentTools } from './record-instrument'
import PlayThisBody, { type PlayThisTools } from './record-play'
import SingBody, { type SingTools } from './record-sing'
import TapeBody, { type TapeTools } from './record-tape'

/** The Record panel, as the page holds it: the mode that is shown, and each mode's own tools. */
export interface RecordTools {
  mode: RecordModeId
  onModeChange: (mode: RecordModeId) => void
  /** The modes that are doing something now, shown or not: each has a mark on its cell. */
  running: readonly RecordModeId[]
  sing: SingTools
  freeze: FreezeTools
  grains: GrainsTools
  answer: AnswerTools
  play: PlayThisTools
  tape: TapeTools
  instrument: InstrumentTools
}

interface RecordPanelProps {
  /** Audio has started. */
  enabled: boolean
  /** The instrument under the keys, by name. */
  instrument: string
  /** A narrow shell: the mode cells are one picker. */
  narrow?: boolean
  record: RecordTools
}

/** What a mode's body is handed. */
export interface RecordBodyProps {
  enabled: boolean
  instrument: string
  record: RecordTools
}

/** The body of each mode in `RECORD_MODES`: its controls, under the mode cells. */
const RECORD_BODIES: Record<RecordModeId, (props: RecordBodyProps) => ReactNode> = {
  sing: ({ enabled, instrument, record }) => <SingBody enabled={enabled} instrument={instrument} sing={record.sing} />,
  freeze: ({ enabled, record }) => <FreezeBody enabled={enabled} freeze={record.freeze} />,
  grains: ({ enabled, record }) => <GrainsBody enabled={enabled} grains={record.grains} />,
  answer: ({ enabled, record }) => <AnswerBody enabled={enabled} answer={record.answer} />,
  play: ({ enabled, record }) => <PlayThisBody enabled={enabled} play={record.play} />,
  tape: ({ enabled, record }) => <TapeBody enabled={enabled} tape={record.tape} />,
  instrument: ({ enabled, record }) => <InstrumentBody enabled={enabled} instrument={record.instrument} />,
}

/** How wide the panel is: its mode cells side by side, each a whole number of the grid's cells. */
export const RECORD_PANEL_PX = RECORD_ROW_CELLS * 20
/** How wide it is where the page is tight: eleven cells of the grid, with the mode cells as one picker. */
export const RECORD_PANEL_TIGHT_PX = 220
/**
 * A page this wide or narrower is tight: the chain of the live input (Input,
 * Record, the effects, Out) does not fit beside the mix with the panel at
 * its full width, so the panel gives way.
 */
export const RECORD_TIGHT_QUERY = '(max-width: 1439px)'

function watchTight(changed: () => void): () => void {
  if (typeof window === 'undefined' || !window.matchMedia) return () => {}
  const query = window.matchMedia(RECORD_TIGHT_QUERY)
  query.addEventListener?.('change', changed)
  return () => query.removeEventListener?.('change', changed)
}
const isTight = () => (typeof window !== 'undefined' && window.matchMedia ? window.matchMedia(RECORD_TIGHT_QUERY).matches : false)

/** Scrolls the chain so that the panel a press landed in stands whole in it; nothing where it does already. */
function bringWhole(body: HTMLElement): void {
  const panel = body.closest<HTMLElement>('[data-testid="device-record"]')
  const bar = panel?.closest<HTMLElement>('[data-testid="device-chain"]')
  if (!panel || !bar || typeof panel.scrollIntoView !== 'function') return
  const edge = bar.getBoundingClientRect()
  const box = panel.getBoundingClientRect()
  if (box.width === 0 || box.width > edge.width || (box.left >= edge.left && box.right <= edge.right)) return
  panel.scrollIntoView({ block: 'nearest', inline: 'nearest' })
}

/**
 * Record, in the chain of the live input beside Input: ways of recording
 * that give something back. A row of mode cells (one picker on a narrow
 * screen), and under it the controls of the mode that is picked.
 * Picking a mode only shows it: a mode that is doing something goes on, with
 * a mark on its cell.
 */
export default function RecordPanel({ enabled, instrument, narrow = false, record }: RecordPanelProps) {
  const { mode, running, onModeChange } = record
  // Where the page is tight the panel is narrower and its cells are one picker, as on a narrow shell.
  const tight = useSyncExternalStore(watchTight, isTight, () => false)
  const picker = narrow || tight
  const shown = recordMode(mode)
  const said = (id: RecordModeId) =>
    infoText(
      recordMode(id).info,
      id === mode ? 'Its controls are shown below.' : 'A press shows its controls below.',
      running.includes(id) && 'It is at work now, which the mark on its cell says.',
    )

  return (
    <DeviceFrame
      title="Record"
      info={infoText(
        'Ways of recording that give something back, beside the input they listen to. Each cell is one way; its controls stand under the cells.',
        'What a way makes is kept with its own Keep, as a take with its stroke on the field.',
      )}
      className={`shrink-0 ${LIST_FRAME}`}
      style={{ width: tight ? RECORD_PANEL_TIGHT_PX : RECORD_PANEL_PX }}
      data-testid="device-record"
    >
      <div
        className="flex h-full min-h-0 flex-col text-[11px]"
        data-testid="record-body"
        data-mode={mode}
        data-tight={tight ? '' : undefined}
        // A panel the bar's edge cuts (a phone, where the chain is wider than the screen) comes whole into the bar on the first press in it.
        onClick={(event) => bringWhole(event.currentTarget)}
      >
        {picker ? (
          <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-border">
            <select
              aria-label="Way of recording"
              value={mode}
              onChange={(event) => onModeChange(event.target.value as RecordModeId)}
              className="al-field min-w-0 flex-1"
              data-testid="record-mode-picker"
              title={shown.title}
              {...infoProps('Way of recording', infoText(`${shown.label} is shown. ${shown.info}`, 'The list has the other ways.'))}
            >
              {RECORD_MODES.map((one) => (
                <option key={one.id} value={one.id} title={one.title}>
                  {running.includes(one.id) ? `${one.label} •` : one.label}
                </option>
              ))}
            </select>
          </div>
        ) : (
          <div className="al-wrapbar shrink-0 border-b border-al-border" role="group" aria-label="Way of recording" data-testid="record-modes">
            {RECORD_MODES.map((one) => (
              <button
                key={one.id}
                type="button"
                aria-pressed={one.id === mode}
                title={one.title}
                onClick={() => onModeChange(one.id)}
                className={`al-cell h-5 ${one.id === mode ? 'al-cell--on' : ''}`}
                style={{ flex: `0 0 ${(one.cells / RECORD_ROW_CELLS) * 100}%` }}
                data-testid={`record-mode-${one.id}`}
                data-running={running.includes(one.id) ? '' : undefined}
                {...infoProps(one.label, said(one.id))}
              >
                {one.label}
                {running.includes(one.id) && <span aria-hidden="true"> •</span>}
              </button>
            ))}
          </div>
        )}
        <div className="relative flex min-h-0 flex-1 flex-col">{RECORD_BODIES[mode]({ enabled, instrument, record })}</div>
      </div>
    </DeviceFrame>
  )
}
