import { useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { inControlMode } from '@/station/roster'
import type { StationSnapshot } from '@/station/station'
import HeaderPanel from './header-panel'
import { TOP_BAR_RANKS } from './top-bar-ranks'
import {
  CONTROL_MODE,
  PLAY_HERE,
  STATION_LIST,
  STATION_SWITCH,
  controlModeInfo,
  lineState,
  playHereInfo,
  stationCell,
  stationRow,
} from './station-words'
import { controlTarget, type StationNotes } from './use-station-notes'
import type { Walk } from './use-walk'
import { WALK, walkAutoPlaceInfo, walkCatchInfo, walkCatchLabel } from './walk-words'

/** The panel's width in px: a whole number of 20px cells, and narrower than a phone held upright. */
const LIST_WIDTH = 260

/** The stations in the order the list shows them: the main station first, then the others as the roster has them. */
function listed(snapshot: StationSnapshot) {
  const { main, stations } = snapshot
  return main ? [main, ...stations.filter((station) => station.id !== main.id)] : stations
}

/**
 * What the station cell and the mark on the field's corner open: the
 * stations that are open, each with what it does, then the switch between
 * Control mode and Play here, and how this station's own line stands.
 */
/**
 * Walk, on a remote: Catch records from this station's own microphone and
 * sends what it caught to the main station as a take; Auto place has each
 * laid at the playhead there. Under a finger its cells are 40px tall.
 */
function WalkCells({ walk, main }: { walk: Walk; main: string | null }) {
  const busy = walk.phase === 'opening' || walk.phase === 'sending'
  return (
    <>
      <p className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim" {...infoProps(WALK.heading, WALK.info)}>
        {WALK.label}
      </p>
      <div className="al-bar flex h-5 border-b border-al-border pointer-coarse:h-[41px]" data-testid="walk">
        <button
          type="button"
          disabled={busy}
          aria-pressed={walk.phase === 'recording'}
          onClick={() => void walk.press()}
          className={`al-cell flex-1 ${walk.phase === 'recording' ? 'al-cell--on' : ''}`}
          data-testid="walk-catch"
          data-phase={walk.phase}
          {...infoProps(WALK.catch, walkCatchInfo(walk.phase, main))}
        >
          {walkCatchLabel(walk.phase, walk.clock, walk.sent)}
        </button>
        <button
          type="button"
          role="switch"
          aria-checked={walk.autoPlace}
          onClick={() => walk.setAutoPlace(!walk.autoPlace)}
          className={`al-cell w-24 border-r-0 ${walk.autoPlace ? 'al-cell--on' : ''}`}
          data-testid="walk-auto-place"
          {...infoProps(WALK.autoPlace, walkAutoPlaceInfo(walk.autoPlace, main))}
        >
          {WALK.autoPlace}
        </button>
      </div>
      {walk.note && (
        <p
          className={`border-b border-al-border px-1.5 py-0.5 text-[10px] leading-4 ${walk.note.error ? 'text-al-danger' : 'text-al-muted'}`}
          role="status"
          data-testid="walk-note"
          {...infoProps(WALK.heading, WALK.noteInfo)}
        >
          {walk.note.text}
        </p>
      )}
    </>
  )
}

function StationList({ station, walk }: { station: StationNotes; walk?: Walk }) {
  const { snapshot, role, main } = station
  if (!snapshot || !role) return null
  const inControl = inControlMode(snapshot.role)
  // The station Control mode would make this one a remote of. One that does not pair has no button: its row says why.
  const target = controlTarget(snapshot)
  const line = lineState(snapshot.line)
  const side = 'al-cell flex-1 last:border-r-0'
  return (
    <>
      <p
        className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
        {...infoProps(STATION_LIST, stationCell(role, main).info)}
      >
        {STATION_LIST}
      </p>
      <ul data-testid="station-list">
        {listed(snapshot).map((entry) => {
          const words = stationRow(entry, snapshot, station.updater)
          return (
            <li
              key={entry.id}
              className="border-b border-al-border px-1.5"
              data-testid="station-row"
              data-station={entry.id}
              data-self={entry.self ? '' : undefined}
              data-main={entry.id === snapshot.main?.id ? '' : undefined}
            >
              <p className="flex min-h-5 items-center gap-1.5">
                <span className={`min-w-0 truncate ${entry.self ? 'text-al-text' : 'text-al-muted'}`}>{words.name}</span>
                <span className="shrink-0 text-[10px] text-al-dim">{words.says}</span>
                {words.build && (
                  <span className="ml-auto shrink-0 text-[10px] text-al-dim" data-testid="station-build">
                    {words.build}
                  </span>
                )}
              </p>
              {words.older && (
                <p
                  className="pb-1 text-[10px] leading-4 text-al-muted"
                  data-testid="station-older"
                  {...infoProps(words.older.heading, words.older.info)}
                >
                  {words.older.text}
                </p>
              )}
            </li>
          )
        })}
      </ul>
      <p
        className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
        {...infoProps(STATION_SWITCH.heading, STATION_SWITCH.info)}
      >
        {STATION_SWITCH.label}
      </p>
      {/* Under a finger the two are as tall as the offer's: what is pressed here is remembered too. */}
      <div
        className="al-bar flex h-5 border-b border-al-border pointer-coarse:h-10"
        role="radiogroup"
        aria-label={STATION_SWITCH.label}
        data-testid="station-switch"
      >
        {(!target || target.pairs) && (
          <button
            type="button"
            role="radio"
            aria-checked={inControl}
            onClick={() => station.choose('control')}
            className={`${side} ${inControl ? 'al-cell--on' : ''}`}
            data-testid="station-control"
            {...infoProps(CONTROL_MODE, controlModeInfo(target?.name ?? null, target ? null : 'no-main'))}
          >
            {CONTROL_MODE}
          </button>
        )}
        <button
          type="button"
          role="radio"
          aria-checked={!inControl}
          onClick={() => station.choose('play')}
          className={`${side} ${inControl ? '' : 'al-cell--on'}`}
          data-testid="station-play"
          {...infoProps(PLAY_HERE, playHereInfo(snapshot.role, main))}
        >
          {PLAY_HERE}
        </button>
      </div>
      {inControl && walk?.remote && <WalkCells walk={walk} main={main} />}
      <p
        className="flex min-h-5 items-center px-1.5 text-[10px] text-al-muted"
        role="status"
        data-testid="station-line"
        data-line={snapshot.line}
        {...infoProps(line.heading, line.info)}
      >
        {line.label}
      </p>
    </>
  )
}

/**
 * The station cell of the top bar: what this station is, in a word or two,
 * and under it the list of the stations with the switch. It is there when
 * more than one station is open or this one does not play; a station that
 * plays alone has nothing to list.
 */
export default function StationCell({ station, walk }: { station: StationNotes; walk?: Walk }) {
  const [open, setOpen] = useState(false)
  if (!station.cell || !station.role) return null
  const cell = stationCell(station.role, station.main)
  return (
    <HeaderPanel
      open={open}
      onOpenChange={setOpen}
      label={<span className="truncate">{cell.label}</span>}
      cellClassName="al-gap al-topbar__station"
      name={STATION_LIST}
      width={LIST_WIDTH}
      align="right"
      testId="station-cell"
      cellProps={{ 'data-role': station.snapshot?.role, 'data-rank': String(TOP_BAR_RANKS.station) }}
      info={infoProps(cell.heading, cell.info)}
    >
      <StationList station={station} walk={walk} />
    </HeaderPanel>
  )
}

/**
 * The same list in focus mode, where the top bar is put away: a mark on the
 * corner of the field, which the page stands in the field's pane. Its two
 * squares are the main station and this one, which is drawn hollow while it
 * is a remote. Under a finger it is 40px each way. The hand's bar gains no
 * cell for it.
 */
export function StationMark({ station, walk }: { station: StationNotes; walk?: Walk }) {
  const [open, setOpen] = useState(false)
  if (!station.cell || !station.role) return null
  const cell = stationCell(station.role, station.main)
  const inControl = inControlMode(station.role)
  return (
    // The ground is the corner's own: the cell on it still lights while its list is open.
    <div className="al-station-mark">
      <HeaderPanel
        open={open}
        onOpenChange={setOpen}
        label={
          <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" stroke="currentColor" strokeWidth="1.25">
            <path d="M1 3H5V7H1Z" fill="currentColor" />
            <path d="M7 3H11V7H7Z" fill={inControl ? 'none' : 'currentColor'} />
          </svg>
        }
        title={cell.label}
        cellClassName="px-0 pointer-coarse:size-10"
        name={STATION_LIST}
        width={LIST_WIDTH}
        align="right"
        testId="station-mark"
        cellProps={{ 'aria-label': STATION_LIST, 'data-role': station.snapshot?.role }}
        info={infoProps(cell.heading, cell.info)}
      >
        <StationList station={station} walk={walk} />
      </HeaderPanel>
    </div>
  )
}
