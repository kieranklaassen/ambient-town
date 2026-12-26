// @vitest-environment jsdom
//
// The desk of the mix as a person works it: the cell in the tabs' row with
// the desks in its panel, the line under the strips, and what stands beside
// the desk's plate in a chain. The piece behind them is the page's own
// arrangement, so what a press does is what it does in the app.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useCallback, useMemo, useState, useSyncExternalStore } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { MASTER_OWNER } from '@kieranklaassen/live-mix'

import { SYNTH_TRACK, brushTrackName } from '@/audio/arrangement-score'
import { deskLine, deskName, deskWord, desksHere, type DeskId } from '@/audio/desks'
import { Arrangement } from '@/pages/live/arrangement'
import { DeskCell, DeskEdge, DeskSeat } from '@/pages/live/desk-panel'
import { DeskContext, type DeskTools } from '@/pages/live/desk-tools'
import { createSampleRegion } from '@/pages/live/timeline-model'
import { SwitchedOffContext } from '@/pages/live/use-station-notes'

import { undescribedControls } from './info-coverage'

const RAIN = 7
const [FIRST, SECOND, THIRD] = desksHere()

afterEach(cleanup)

function town(): Arrangement {
  const arrangement = new Arrangement()
  const rain = createSampleRegion({ sampleId: RAIN, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 })
  arrangement.commit([{ ...rain, id: 'rain' }], 'Paint')
  return arrangement
}

const CHANNELS = [{ name: 'Rain', strip: { name: brushTrackName(RAIN) } }]

interface ShownProps {
  arrangement: Arrangement
  onOpen?: () => void
  desks?: readonly DeskId[]
}

/** The three places a mix shows its desk, over one arrangement. */
function Shown({ arrangement, onOpen = () => {}, desks = desksHere() }: ShownProps) {
  const [, setHeld] = useState(false)
  const { desk: state } = useSyncExternalStore(
    useCallback((heard) => arrangement.onChange(heard), [arrangement]),
    () => arrangement.snapshot,
  )
  const tools = useMemo<DeskTools>(
    () => ({
      state,
      desks,
      onPick: (next) => void arrangement.setDesk(next),
      onValue: (value, to) => arrangement.setDeskValue(value, to),
      onHeld: setHeld,
      onCompare: () => void arrangement.compareDesk(),
      onTakeOff: (owner) => void arrangement.takeOffDesk(owner),
      onPutBack: (owners) => void arrangement.putBackOnDesk(owners),
    }),
    [arrangement, desks, state],
  )
  return (
    <DeskContext.Provider value={tools}>
      <DeskCell channels={CHANNELS} />
      <DeskEdge owner={brushTrackName(RAIN)} name="Rain" onOpen={onOpen} testId="edge" />
      <DeskEdge owner={MASTER_OWNER} name="Master" named onOpen={onOpen} testId="master-edge" />
      <DeskSeat owner={brushTrackName(RAIN)} channelLabel="Rain" testId="seat" />
      <DeskSeat owner={MASTER_OWNER} channelLabel="the Master" sum testId="master-seat" />
    </DeskContext.Provider>
  )
}

const press = (id: string) => act(() => void fireEvent.click(screen.getByTestId(id)))
const pressed = () => screen.getAllByRole('button', { pressed: true }).map((front) => front.dataset.testid)

describe('the cell of a mix on no desk', () => {
  it('says so, shows no line, no seat and nothing to compare, and opens the desks', () => {
    const { container } = render(<Shown arrangement={town()} />)
    expect(screen.getByTestId('mix-desk').getAttribute('aria-label')).toBe('Desk of the mix: none')
    for (const id of ['edge', 'master-edge', 'seat', 'master-seat', 'mix-desk-compare', 'desk-panel']) {
      expect(screen.queryByTestId(id), id).toBeNull()
    }
    expect(undescribedControls(container)).toEqual([])
    press('mix-desk')
    const panel = screen.getByTestId('desk-panel')
    expect(within(panel).getAllByRole('button').filter((button) => 'front' in button.dataset).map((button) => button.dataset.testid)).toEqual([
      'desk-front-none',
      ...desksHere().map((desk) => `desk-front-${desk}`),
    ])
    expect(pressed()).toEqual(['desk-front-none'])
    expect(screen.getByTestId<HTMLButtonElement>('desk-compare').disabled).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('has each desk by its name, with its one word, and says its line under the pointer', () => {
    render(<Shown arrangement={town()} />)
    press('mix-desk')
    for (const desk of desksHere()) {
      const front = screen.getByTestId(`desk-front-${desk}`)
      expect(front.textContent).toBe(`${deskWord(desk)}${deskName(desk)}`)
      act(() => void fireEvent.pointerEnter(front))
      expect(screen.getByTestId('desk-says').textContent).toBe(`${deskName(desk)}. ${deskLine(desk)}`)
      act(() => void fireEvent.pointerLeave(front))
    }
  })

  it('offers only the desks it is handed, and opens on a mix that stands on one that is not among them', () => {
    const arrangement = town()
    arrangement.setDesk(THIRD)
    render(<Shown arrangement={arrangement} desks={[FIRST, SECOND]} />)
    press('mix-desk')
    expect(screen.queryByTestId(`desk-front-${THIRD}`)).toBeNull()
    expect(screen.queryAllByRole('button', { pressed: true })).toEqual([])
    expect(screen.getByTestId('desk-says').textContent).toContain(deskName(THIRD))
  })
})

describe('a mix on a desk', () => {
  it('is put there by one press, which leaves the panel open for the next, and is one step of undo', () => {
    const arrangement = town()
    const { container } = render(<Shown arrangement={arrangement} />)
    press('mix-desk')
    press(`desk-front-${FIRST}`)
    expect(arrangement.snapshot.desk.desk).toBe(FIRST)
    expect(pressed()).toEqual([`desk-front-${FIRST}`])
    expect(screen.getByTestId('desk-strips').textContent).toBe('3 channels on it')
    press(`desk-front-${SECOND}`)
    expect(screen.getByTestId('mix-desk').textContent).toContain(deskName(SECOND))
    expect(screen.getByTestId('desk-compare').textContent).toBe(`Compare with${deskName(FIRST)}`)
    expect(undescribedControls(container)).toEqual([])
    expect(undescribedControls(document.body)).toEqual([])
    act(() => void arrangement.undo())
    expect(arrangement.snapshot.desk.desk).toBe(FIRST)
  })

  it('goes back and forth with Compare, in the row and in the panel', () => {
    const arrangement = town()
    arrangement.setDesk(FIRST)
    arrangement.setDesk(SECOND)
    render(<Shown arrangement={arrangement} />)
    press('mix-desk-compare')
    expect(arrangement.snapshot.desk.desk).toBe(FIRST)
    press('mix-desk')
    press('desk-compare')
    expect(arrangement.snapshot.desk.desk).toBe(SECOND)
  })

  it('shows its line under each strip, with its name once, and a press opens the plate', () => {
    const arrangement = town()
    arrangement.setDesk(FIRST)
    const onOpen = vi.fn()
    render(<Shown arrangement={arrangement} onOpen={onOpen} />)
    expect(screen.getByTestId('edge').textContent).toBe('')
    expect(screen.getByTestId('master-edge').textContent).toBe(deskName(FIRST))
    press('edge')
    expect(onOpen).toHaveBeenCalledOnce()
  })

  it('says in a chain whose plate it is, and takes one channel off and puts it back', () => {
    const arrangement = town()
    arrangement.setDesk(FIRST)
    render(<Shown arrangement={arrangement} />)
    expect(screen.getByTestId('seat').textContent).toContain('This plate is its strip for Rain.')
    expect(screen.getByTestId('master-seat').textContent).toContain('The first plate is its sum.')
    press('seat-take-off')
    expect(arrangement.snapshot.desk.off).toEqual([brushTrackName(RAIN)])
    expect(screen.getByTestId('seat').textContent).toContain(`Rain is off ${deskName(FIRST)}. The rest of the mix is on it.`)
    expect(screen.getByTestId('edge').getAttribute('aria-label')).toBe('Rain is off the desk: open its chain')
    press('mix-desk')
    expect(screen.getByTestId('desk-off').textContent).toContain('Rain is off the desk')
    expect(undescribedControls(document.body)).toEqual([])
    press('desk-put-back')
    expect(arrangement.snapshot.desk.off).toEqual([])
    press('seat-take-off')
    press('seat-put-back')
    expect(arrangement.snapshot.desk.off).toEqual([])
  })

  it('names up to three channels that are off it, and counts more', () => {
    const arrangement = town()
    arrangement.setDesk(FIRST)
    arrangement.takeOffDesk(brushTrackName(RAIN))
    arrangement.takeOffDesk(SYNTH_TRACK)
    render(<Shown arrangement={arrangement} />)
    press('mix-desk')
    expect(screen.getByTestId('desk-off').textContent).toMatch(/Keys and Rain are off the desk|Rain and Keys are off the desk/)
    act(() => {
      arrangement.takeOffDesk('input')
      arrangement.takeOffDesk(MASTER_OWNER)
    })
    expect(screen.queryByTestId('desk-off')?.textContent ?? '').not.toContain('undefined')
  })

  it('closes with Escape, and the keys go back to the cell', () => {
    render(<Shown arrangement={town()} />)
    press('mix-desk')
    act(() => void fireEvent.keyDown(screen.getByTestId('desk-front-none'), { key: 'ArrowRight' }))
    expect((document.activeElement as HTMLElement).dataset.testid).toBe(`desk-front-${FIRST}`)
    act(() => void fireEvent.keyDown(document.activeElement!, { key: 'Escape' }))
    expect(screen.queryByTestId('desk-panel')).toBeNull()
    expect(document.activeElement).toBe(screen.getByTestId('mix-desk'))
  })
})

describe('a mix on a desk this build does not have', () => {
  it('says so, keeps it, and offers the others', () => {
    const arrangement = town()
    arrangement.setDesk(FIRST)
    const later = structuredClone(arrangement.document.score)
    for (const host of [later.master, ...later.tracks.map((track) => track.strip), ...later.groups.map((group) => group.strip)]) {
      host.inserts = host.inserts.map((device) => (device.deviceId === FIRST ? { ...device, deviceId: 'tomorrow-desk' } : device))
    }
    arrangement.document.load(later)
    render(<Shown arrangement={arrangement} />)
    expect(screen.getByTestId('mix-desk').textContent).toContain('Tomorrow Desk')
    press('mix-desk')
    expect(screen.getByTestId('desk-not-here').textContent).toBe('This version of the app cannot play Tomorrow Desk. The piece keeps it.')
    expect(undescribedControls(document.body)).toEqual([])
    press(`desk-front-${FIRST}`)
    expect(arrangement.snapshot.desk.desk).toBe(FIRST)
    expect(screen.queryByTestId('desk-not-here')).toBeNull()
  })
})

describe('on a remote', () => {
  it('shows the desk and is switched off, with what it says of itself', () => {
    const arrangement = town()
    arrangement.setDesk(FIRST)
    const { container } = render(
      <SwitchedOffContext value={{ main: 'Studio' }}>
        <Shown arrangement={arrangement} />
      </SwitchedOffContext>,
    )
    expect(screen.getByTestId('mix-desk').textContent).toContain(deskName(FIRST))
    expect(screen.getByTestId<HTMLButtonElement>('mix-desk').disabled).toBe(true)
    expect(screen.getByTestId<HTMLButtonElement>('mix-desk-compare').disabled).toBe(true)
    expect(undescribedControls(container)).toEqual([])
  })
})
