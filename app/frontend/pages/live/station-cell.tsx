import { useState } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { inControlMode } from '@/station/roster'
import type { StationSnapshot } from '@/station/station'
import HeaderPanel from './header-panel'
import {
  PanelAction,
  PanelActionRow,
  PanelChoice,
  PanelGroup,
  PanelHeading,
  PanelItem,
  PanelList,
  PanelRow,
  PanelStatus,
  PanelSwitch,
} from './panel-parts'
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

/** The panel's width in px: narrower than a phone held upright. */
const LIST_WIDTH = 340

/** The stations in the order the list shows them: the main station first, then the others as the roster has them. */
function listed(snapshot: StationSnapshot) {
  const { main, stations } = snapshot
  return main ? [main, ...stations.filter((station) => station.id !== main.id)] : stations
}

/**
 * Walk, on a remote: Catch records from this station's own microphone and
 * sends what it caught to the main station as a take; Auto place has each
 * laid at the playhead there.
 */
function WalkCells({ walk, main }: { walk: Walk; main: string | null }) {
  const busy = walk.phase === 'opening' || walk.phase === 'sending'
  return (
    <PanelGroup data-testid="walk">
      <PanelHeading {...infoProps(WALK.heading, WALK.info)}>{WALK.label}</PanelHeading>
      <PanelSwitch
        label={WALK.autoPlace}
        on={walk.autoPlace}
        role="switch"
        aria-checked={walk.autoPlace}
        aria-pressed={undefined}
        onClick={() => walk.setAutoPlace(!walk.autoPlace)}
        data-testid="walk-auto-place"
        {...infoProps(WALK.autoPlace, walkAutoPlaceInfo(walk.autoPlace, main))}
      />
      <PanelActionRow>
        <PanelAction
          disabled={busy}
          aria-pressed={walk.phase === 'recording'}
          onClick={() => void walk.press()}
          className="al-panel__action--wide"
          data-testid="walk-catch"
          data-phase={walk.phase}
          {...infoProps(WALK.catch, walkCatchInfo(walk.phase, main))}
        >
          {walkCatchLabel(walk.phase, walk.clock, walk.sent)}
        </PanelAction>
      </PanelActionRow>
      {walk.note && (
        <PanelStatus tone={walk.note.error ? 'error' : 'plain'} role="status" data-testid="walk-note" {...infoProps(WALK.heading, WALK.noteInfo)}>
          {walk.note.text}
        </PanelStatus>
      )}
    </PanelGroup>
  )
}

/**
 * What the station cell and the mark on the field's corner open: the
 * stations that are open, each with what it does, then the switch between
 * Control mode and Play here, and how this station's own line stands.
 */
function StationList({ station, walk }: { station: StationNotes; walk?: Walk }) {
  const { snapshot, role, main } = station
  if (!snapshot || !role) return null
  const inControl = inControlMode(snapshot.role)
  // The station Control mode would make this one a remote of. One that does not pair has no button: its row says why.
  const target = controlTarget(snapshot)
  const line = lineState(snapshot.line)
  return (
    <>
      <PanelGroup>
        <PanelHeading {...infoProps(STATION_LIST, stationCell(role, main).info)}>{STATION_LIST}</PanelHeading>
        <PanelList data-testid="station-list">
          {listed(snapshot).map((entry) => {
            const words = stationRow(entry, snapshot, station.updater)
            return (
              <PanelItem
                key={entry.id}
                mark={entry.self}
                name={words.name}
                figures={[
                  words.says,
                  ...(words.build
                    ? [
                        <span key="build" data-testid="station-build">
                          {words.build}
                        </span>,
                      ]
                    : []),
                ]}
                note={
                  words.older && (
                    <span data-testid="station-older" {...infoProps(words.older.heading, words.older.info)}>
                      {words.older.text}
                    </span>
                  )
                }
                data-testid="station-row"
                data-station={entry.id}
                data-self={entry.self ? '' : undefined}
                data-main={entry.id === snapshot.main?.id ? '' : undefined}
              />
            )
          })}
        </PanelList>
      </PanelGroup>
      <PanelGroup>
        <PanelRow label={STATION_SWITCH.label} info={infoProps(STATION_SWITCH.heading, STATION_SWITCH.info)}>
          <PanelChoice
            aria-label={STATION_SWITCH.label}
            data-testid="station-switch"
            value={inControl ? 'control' : 'play'}
            onChoose={(choice) => station.choose(choice)}
            options={[
              ...(!target || target.pairs
                ? [
                    {
                      value: 'control' as const,
                      label: CONTROL_MODE,
                      testId: 'station-control',
                      info: infoProps(CONTROL_MODE, controlModeInfo(target?.name ?? null, target ? null : 'no-main')),
                    },
                  ]
                : []),
              {
                value: 'play' as const,
                label: PLAY_HERE,
                testId: 'station-play',
                info: infoProps(PLAY_HERE, playHereInfo(snapshot.role, main)),
              },
            ]}
          />
        </PanelRow>
        <PanelStatus role="status" data-testid="station-line" data-line={snapshot.line} {...infoProps(line.heading, line.info)}>
          {line.label}
        </PanelStatus>
      </PanelGroup>
      {inControl && walk?.remote && <WalkCells walk={walk} main={main} />}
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
