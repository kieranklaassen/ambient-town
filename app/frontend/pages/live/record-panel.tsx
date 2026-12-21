import { useCallback, useRef, useSyncExternalStore, type ReactNode } from 'react'

import { BlockHead, DeviceFrame, FINGER, infoProps, infoText, ListRow } from '@kieranklaassen/live-mix/react'

import { LIST_FRAME } from './instrument-rack'
import { useListFade } from './list-fade'
import { RECORD_MODES, recordMode, type RecordModeId } from './record-modes'
import AnswerBody, { answerState, type AnswerTools } from './record-answer'
import FreezeBody, { freezeState, type FreezeTools } from './record-freeze'
import GrainsBody, { grainsState, type GrainsTools } from './record-grains'
import InstrumentBody, { instrumentState, type InstrumentTools } from './record-instrument'
import PlayThisBody, { playState, type PlayThisTools } from './record-play'
import SingBody, { singState, type SingTools } from './record-sing'
import TapeBody, { tapeState, type TapeTools } from './record-tape'
import { WAY_ICONS, type WayState } from './record-way'

/** The Record panel, as the page holds it: the list of the ways or one way's controls, and each mode's own tools. */
export interface RecordTools {
  /** The way that was gone into last. */
  mode: RecordModeId
  /** That way's controls are shown; else the list of the ways is. */
  inside: boolean
  /** A way's row was pressed: its controls are shown. */
  onModeChange: (mode: RecordModeId) => void
  /** Back to the list of the ways. Nothing starts or stops by it. */
  onList: () => void
  /** The modes that are doing something now, shown or not: each has a mark on its row. */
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
  /** A narrow shell (a phone). The panel is as narrow as on a tight page there. */
  narrow?: boolean
  /** The page width in px under which the panel gives way to its narrow form; left out, `RECORD_TIGHT_UNDER_PX`. */
  tightUnder?: number
  record: RecordTools
}

/** What a mode's body is handed. */
export interface RecordBodyProps {
  enabled: boolean
  instrument: string
  record: RecordTools
}

/** The body of each mode in `RECORD_MODES`: its controls, under the head that names it. */
const RECORD_BODIES: Record<RecordModeId, (props: RecordBodyProps) => ReactNode> = {
  sing: ({ enabled, instrument, record }) => <SingBody enabled={enabled} instrument={instrument} sing={record.sing} />,
  freeze: ({ enabled, record }) => <FreezeBody enabled={enabled} freeze={record.freeze} />,
  grains: ({ enabled, record }) => <GrainsBody enabled={enabled} grains={record.grains} />,
  answer: ({ enabled, record }) => <AnswerBody enabled={enabled} answer={record.answer} />,
  play: ({ enabled, record }) => <PlayThisBody enabled={enabled} play={record.play} />,
  tape: ({ enabled, record }) => <TapeBody enabled={enabled} tape={record.tape} />,
  instrument: ({ enabled, record }) => <InstrumentBody enabled={enabled} instrument={record.instrument} />,
}

/** What each mode in `RECORD_MODES` is doing now, in words: at the head of its controls, and as the mark on its row. */
const RECORD_STATES: Record<RecordModeId, (record: RecordTools) => WayState> = {
  sing: (record) => singState(record.sing),
  freeze: (record) => freezeState(record.freeze),
  grains: (record) => grainsState(record.grains),
  answer: (record) => answerState(record.answer),
  // Its notes are on the field only while its controls are the ones shown.
  play: (record) => playState(record.inside && record.mode === 'play'),
  tape: (record) => tapeState(record.tape),
  instrument: (record) => instrumentState(record.instrument),
}

/** How wide the panel is: nineteen cells of the grid. */
export const RECORD_PANEL_PX = 380
/** How wide it is where the page is tight: eleven cells of the grid, with less said on each row. */
export const RECORD_PANEL_TIGHT_PX = 220
/**
 * A page narrower than this is tight: the chain of the live input (the
 * places and the strip at the bar's left, Input, Record, the effects, Out)
 * does not fit beside the browser with the panel at its full width, so the
 * panel gives way. The bar says so where Input is wider (`tightUnder`).
 */
export const RECORD_TIGHT_UNDER_PX = 1480
const tightQuery = (under: number): string => `(max-width: ${under - 1}px)`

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

/** The seven ways, one row each. A bar too low for all of them scrolls the list, which says at which end there is more. */
function WayList({ record, tight }: { record: RecordTools; tight: boolean }) {
  const { running, onModeChange } = record
  const list = useRef<HTMLDivElement>(null)
  useListFade(list)
  return (
    <div ref={list} className="al-recway__list" role="group" aria-label="Way of recording" data-testid="record-modes">
      {RECORD_MODES.map((one) => {
        const state = RECORD_STATES[one.id](record)
        return (
          <ListRow
            key={one.id}
            icon={WAY_ICONS[one.id]}
            name={one.label}
            line={tight ? one.short : one.line}
            mark={state.lit ? state.text : undefined}
            title={one.title}
            onClick={() => onModeChange(one.id)}
            data-testid={`record-mode-${one.id}`}
            data-running={running.includes(one.id) ? '' : undefined}
            {...infoProps(
              one.label,
              infoText(
                one.info,
                'A press goes into it: its controls take the place of this list.',
                running.includes(one.id) ? 'It is at work now, which the mark on its row says.' : state.lit && `${state.text}, which the mark on its row says.`,
              ),
            )}
          />
        )
      })}
    </div>
  )
}

/**
 * Record, in the chain of the live input beside Input: ways of recording
 * that give something back. It opens as a list of them, one row each, with a
 * mark on a way that is at work; a press on a row goes into that way, whose
 * controls then take the place of the list under a head with the way back.
 * Going into a way or back only shows it: a way that is doing something
 * goes on.
 */
export default function RecordPanel({ enabled, instrument, narrow = false, tightUnder = RECORD_TIGHT_UNDER_PX, record }: RecordPanelProps) {
  const { mode, inside, running, onList } = record
  // Where the page is tight the panel is narrower, and so is a narrow shell's.
  const query = tightQuery(tightUnder)
  const watchTight = useCallback(
    (changed: () => void): (() => void) => {
      if (typeof window === 'undefined' || !window.matchMedia) return () => {}
      const media = window.matchMedia(query)
      media.addEventListener?.('change', changed)
      return () => media.removeEventListener?.('change', changed)
    },
    [query],
  )
  const tight = useSyncExternalStore(
    watchTight,
    () => (typeof window !== 'undefined' && window.matchMedia ? window.matchMedia(query).matches : false),
    () => false,
  )
  const shown = recordMode(mode)
  const now = RECORD_STATES[mode](record)
  // The ways at work beside the one shown: named in the head, since their marks are on the list.
  const others = RECORD_MODES.filter((one) => one.id !== mode && running.includes(one.id)).map((one) => one.label)

  return (
    <DeviceFrame
      title="Record"
      actions={<span className="al-recway__says">Seven ways to catch what you play</span>}
      info={infoText(
        'Ways of recording that give something back, beside the input they listen to. Each row is one way; a press goes into it, and Record at the head of its controls comes back to the list.',
        'What a way makes is kept with its own Keep, as a take with its stroke on the field.',
      )}
      className={`al-recway shrink-0 ${inside ? 'al-recway--inside' : ''} ${LIST_FRAME}`}
      style={{ width: tight ? RECORD_PANEL_TIGHT_PX : RECORD_PANEL_PX }}
      data-testid="device-record"
    >
      <div
        // On a phone the way's controls are a finger's size (the kit's `FINGER`).
        className={`al-recway__body ${narrow ? FINGER : ''}`}
        data-testid="record-body"
        data-mode={mode}
        data-view={inside ? 'way' : 'list'}
        data-tight={tight ? '' : undefined}
        data-narrow={narrow ? '' : undefined}
        // A panel the bar's edge cuts (a phone, where the chain is wider than the screen) comes whole into the bar on the first press in it.
        onClick={(event) => bringWhole(event.currentTarget)}
      >
        {inside ? (
          <>
            <BlockHead
              back={{
                label: 'Record',
                onClick: onList,
                props: {
                  title: 'Back to the list of the ways of recording',
                  'data-testid': 'record-back',
                  ...infoProps(
                    'Back to Record',
                    infoText(
                      `Leaves ${shown.label} and shows the list of the seven ways again. Nothing starts or stops by it: a way that is at work goes on, with a mark on its row.`,
                      mode === 'play' && 'The notes Play this drew on the field and marked on the keys go with it.',
                    ),
                  ),
                },
              }}
              title={shown.label}
              state={
                <span className="al-recway__state" title={now.text} data-testid={now.testId ?? 'record-state'} {...infoProps(now.title, now.info)}>
                  {now.text}
                </span>
              }
              on={now.lit}
              data-testid="record-head"
            >
              {others.length > 0 && (
                <span
                  className="al-recway__others"
                  title={`Also at work: ${others.join(', ')}`}
                  data-testid="record-others"
                  {...infoProps('Also at work', `${others.join(' and ')} ${others.length === 1 ? 'is' : 'are'} at work too, under this way. Record, at the left, goes back to the list, where each has its mark.`)}
                >
                  <i aria-hidden="true" />
                  <span>{others.join(', ')}</span>
                </span>
              )}
            </BlockHead>
            {RECORD_BODIES[mode]({ enabled, instrument, record })}
          </>
        ) : (
          <WayList record={record} tight={tight} />
        )}
      </div>
    </DeviceFrame>
  )
}
