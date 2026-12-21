// @vitest-environment jsdom
//
// The marker lane as a person meets it: a click sends the playhead to a
// marker, a double click plays from it or sets one on the open lane, a drag
// moves it along the grid, and its name is typed where it stands.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useEffect, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { Arrangement } from '@/pages/live/arrangement'
import { MarkerCorner, MarkerLane, markerTitle, setMarkerTitle, type TimelineMarkers } from '@/pages/live/marker-lane'
import { moveMarker, type Marker } from '@/pages/live/markers'
import { undescribedControls } from './info-coverage'
import { LOOP_LENGTH_SEC } from '@/pages/live/timeline-model'

const LIST: Marker[] = [
  { id: 'a', sec: 4, name: '' },
  { id: 'b', sec: 16, name: 'Bridge' },
]

/** The lane is this wide, so a second is ten pixels of it. */
const WIDTH = LOOP_LENGTH_SEC * 10
const x = (sec: number) => sec * 10

function handlers() {
  return {
    onToggleAtPlayhead: vi.fn(),
    onAdd: vi.fn(),
    onJump: vi.fn(),
    onPlay: vi.fn(),
    onSelect: vi.fn(),
    onMove: vi.fn(),
    onMoveStart: vi.fn(),
    onMoveEnd: vi.fn(),
    onRename: vi.fn(),
  }
}

function lane(overrides: Partial<TimelineMarkers> = {}) {
  const calls = handlers()
  const view = render(
    <MarkerLane list={LIST} selectedId={null} renamingId={null} atPlayhead={null} {...calls} {...overrides} />,
  )
  return { calls, view }
}

beforeEach(() => {
  // jsdom lays nothing out: the lane is given its width, and has no pointer capture.
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockReturnValue({
    left: 0,
    top: 0,
    right: WIDTH,
    bottom: 20,
    width: WIDTH,
    height: 20,
    x: 0,
    y: 0,
    toJSON: () => ({}),
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

describe('the marker lane', () => {
  it('stands each marker at its place, with its number or its name', () => {
    lane()
    const first = screen.getByTestId('marker-1')
    const second = screen.getByTestId('marker-2')
    expect(first.style.left).toBe('12.5%')
    expect(second.style.left).toBe('50%')
    expect(first.textContent).toBe('1')
    expect(second.textContent).toBe('Bridge')
    expect(second.getAttribute('aria-label')).toBe('Marker 2, Bridge')
    expect(second.getAttribute('data-map-target')).toBe('marker.jump.2')
    expect(screen.getByTestId('marker-lane').getAttribute('data-markers')).toBe('2')
  })

  it('tells each marker where the next one stands, so a name ends before it', () => {
    lane()
    expect(screen.getByTestId('marker-1').style.getPropertyValue('--al-marker-next')).toBe('50%')
    expect(screen.getByTestId('marker-2').style.getPropertyValue('--al-marker-next')).toBe('')
  })

  it('writes as much of a name as there is room for before the next marker, and says the whole of it', () => {
    const calls = handlers()
    const close = [{ id: 'a', sec: 4, name: 'Opening' }, { id: 'b', sec: 6, name: 'Bridge' }, { id: 'c', sec: 6.5, name: '' }]
    const at = (pxPerSec: number) => {
      const view = render(<MarkerLane list={close} selectedId={null} renamingId={null} atPlayhead={null} {...calls} pxPerSec={pxPerSec} />)
      const said = [1, 2, 3].map((number) => screen.getByTestId(`marker-${number}`).textContent)
      expect(screen.getByTestId('marker-2').getAttribute('aria-label')).toBe('Marker 2, Bridge')
      view.unmount()
      return said
    }
    expect(at(100)).toEqual(['Opening', 'Bridge', '3'])
    expect(at(40)).toEqual(['Opening', '2', '3'])
    expect(at(20)).toEqual(['1', '', '3'])
    expect(at(10)).toEqual(['1', '', '3'])
    // Before the field is measured nothing is known of the room.
    expect(at(0)).toEqual(['Opening', 'Bridge', '3'])
  })

  it('says in the info view what every marker, the lane and the name field are', () => {
    const { view } = lane({ selectedId: 'b' })
    expect(undescribedControls(view.container)).toEqual([])
    expect(screen.getByTestId('marker-2').getAttribute('data-lm-info-title')).toBe('Marker 2: Bridge')
    view.unmount()
    expect(undescribedControls(lane({ renamingId: 'a' }).view.container)).toEqual([])
  })

  it('says it is the place for markers while it has none', () => {
    lane({ list: [] })
    expect(screen.getByTestId('marker-lane').textContent).toBe('Markers')
  })

  it('sends the playhead to a marker that is clicked, and selects it', () => {
    const { calls } = lane()
    const marker = screen.getByTestId('marker-2')
    fireEvent.pointerDown(marker, { pointerId: 1, button: 0, clientX: x(16) })
    fireEvent.pointerUp(marker, { pointerId: 1, clientX: x(16) })
    expect(calls.onSelect).toHaveBeenCalledWith('b')
    expect(calls.onJump).toHaveBeenCalledWith(LIST[1])
    expect(calls.onMoveStart).not.toHaveBeenCalled()
  })

  it('jumps on a press that came from no pointer: a mapped key, a screen reader', () => {
    const { calls } = lane()
    screen.getByTestId('marker-1').click()
    expect(calls.onJump).toHaveBeenCalledWith(LIST[0])
  })

  it('plays from a marker that is double-clicked, and sets none there', () => {
    const { calls } = lane()
    fireEvent.doubleClick(screen.getByTestId('marker-1'))
    expect(calls.onPlay).toHaveBeenCalledWith(LIST[0])
    expect(calls.onAdd).not.toHaveBeenCalled()
  })

  it('moves a dragged marker along the grid as one edit, and does not jump', () => {
    const { calls } = lane()
    const marker = screen.getByTestId('marker-1')
    fireEvent.pointerDown(marker, { pointerId: 1, button: 0, clientX: x(4) + 2 })
    // A hand that only trembles is still a click.
    fireEvent.pointerMove(marker, { pointerId: 1, clientX: x(4) + 3 })
    expect(calls.onMoveStart).not.toHaveBeenCalled()
    fireEvent.pointerMove(marker, { pointerId: 1, clientX: x(9.1) + 2 })
    fireEvent.pointerMove(marker, { pointerId: 1, clientX: x(10.3) + 2 })
    fireEvent.pointerUp(marker, { pointerId: 1, clientX: x(10.3) + 2 })
    expect(calls.onMoveStart).toHaveBeenCalledTimes(1)
    expect(calls.onMove.mock.calls).toEqual([
      ['a', 9],
      ['a', 10.5],
    ])
    expect(calls.onMoveEnd).toHaveBeenCalledTimes(1)
    expect(calls.onJump).not.toHaveBeenCalled()
  })

  it('lets go of the grid with Alt held', () => {
    const { calls } = lane()
    const marker = screen.getByTestId('marker-1')
    fireEvent.pointerDown(marker, { pointerId: 1, button: 0, clientX: x(4) })
    fireEvent.pointerMove(marker, { pointerId: 1, clientX: x(9.13), altKey: true })
    expect(calls.onMove).toHaveBeenCalledWith('a', 9.13)
  })

  it('sets a marker where the open lane is double-clicked, and lets go of the selection on a press there', () => {
    const { calls } = lane({ selectedId: 'a' })
    const open = screen.getByTestId('marker-lane')
    fireEvent.pointerDown(open, { pointerId: 1, button: 0, clientX: x(22.2) })
    expect(calls.onSelect).toHaveBeenCalledWith(null)
    fireEvent.doubleClick(open, { clientX: x(22.2) })
    expect(calls.onAdd).toHaveBeenCalledWith(22)
  })

  it('shows which marker is selected', () => {
    lane({ selectedId: 'b' })
    expect(screen.getByTestId('marker-2').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('marker-1').getAttribute('aria-pressed')).toBe('false')
  })

  it('takes a name typed where the marker stands: Enter keeps it, Esc leaves it', () => {
    const { calls, view } = lane({ renamingId: 'b' })
    const field = screen.getByTestId('marker-name-field') as HTMLInputElement
    expect(field.value).toBe('Bridge')
    expect(document.activeElement).toBe(field)
    fireEvent.change(field, { target: { value: 'Coda' } })
    fireEvent.keyDown(field, { key: 'Enter' })
    expect(calls.onRename).toHaveBeenCalledWith('b', 'Coda')
    // The blur that follows says nothing more.
    fireEvent.blur(field)
    expect(calls.onRename).toHaveBeenCalledTimes(1)
    view.unmount()

    const again = lane({ renamingId: 'a' })
    const other = screen.getByTestId('marker-name-field') as HTMLInputElement
    fireEvent.change(other, { target: { value: 'Nope' } })
    fireEvent.keyDown(other, { key: 'Escape' })
    expect(again.calls.onRename).toHaveBeenCalledWith('a', null)
  })

  it('goes on taking the name while a word of it is being composed: Enter and Esc are the input method\'s then', () => {
    const { calls } = lane({ renamingId: 'b' })
    const field = screen.getByTestId('marker-name-field') as HTMLInputElement
    fireEvent.change(field, { target: { value: 'こーだ' } })
    // Esc calls off the word, Enter takes it: neither is the end of the name.
    fireEvent.keyDown(field, { key: 'Escape', isComposing: true })
    fireEvent.keyDown(field, { key: 'Enter', isComposing: true })
    expect(calls.onRename).not.toHaveBeenCalled()
    fireEvent.keyDown(field, { key: 'Enter' })
    expect(calls.onRename).toHaveBeenCalledExactlyOnceWith('b', 'こーだ')
  })

  it('keeps what was typed when the field is clicked away from', () => {
    const { calls } = lane({ renamingId: 'a' })
    const field = screen.getByTestId('marker-name-field') as HTMLInputElement
    fireEvent.change(field, { target: { value: 'Intro' } })
    fireEvent.blur(field)
    expect(calls.onRename).toHaveBeenCalledWith('a', 'Intro')
  })

  it('says where each marker stands, so the styles can end a name and keep the name field inside the loop', () => {
    const { view } = lane({ renamingId: 'a' })
    // The lane cuts what would pass the end of the loop: the pane never scrolls past it for a marker's name.
    expect(screen.getByTestId('marker-lane').className).toContain('overflow-x-clip')
    const marker = screen.getByTestId('marker-2')
    expect(marker.style.left).toBe('50%')
    expect(marker.style.getPropertyValue('--al-marker-at')).toBe('50%')
    // The field is placed by the styles from the same figure, not at the marker whatever room there is.
    const field = screen.getByTestId('marker-name-field')
    expect(field.style.left).toBe('')
    expect(field.style.getPropertyValue('--al-marker-at')).toBe('12.5%')
    view.unmount()
  })
})

describe('a marker whose button goes while it is held', () => {
  /** The lane on an arrangement, with the page's own wiring between them for a move. */
  function LaneOn({ arrangement }: { arrangement: Arrangement }) {
    const [list, setList] = useState(arrangement.snapshot.markers)
    const [calls] = useState(handlers)
    useEffect(() => arrangement.onChange(() => setList(arrangement.snapshot.markers)), [arrangement])
    return (
      <MarkerLane
        {...calls}
        list={list}
        selectedId={null}
        renamingId={null}
        atPlayhead={null}
        onMove={(markerId, sec) =>
          arrangement.setMarkers(moveMarker(arrangement.snapshot.markers, markerId, sec), 'Move marker')
        }
        onMoveStart={() => arrangement.beginGesture()}
        onMoveEnd={() => arrangement.endGesture()}
      />
    )
  }

  it('ends the move when an undo takes the marker away: what is done after it is not all one undo step', () => {
    const arrangement = new Arrangement()
    arrangement.setMarkers([{ id: 'a', sec: 4, name: '' }], 'Set marker')
    render(<LaneOn arrangement={arrangement} />)
    const marker = screen.getByTestId('marker-1')
    fireEvent.pointerDown(marker, { pointerId: 1, button: 0, clientX: x(4) })
    fireEvent.pointerMove(marker, { pointerId: 1, clientX: x(9) })
    expect(arrangement.snapshot.markers.map((kept) => kept.sec)).toEqual([9])
    // With the button still down, one undo takes back the move and the next the marker itself.
    act(() => void arrangement.undo())
    expect(arrangement.snapshot.markers.map((kept) => kept.sec)).toEqual([4])
    act(() => void arrangement.undo())
    expect(screen.queryByTestId('marker-1')).toBeNull()
    // The button comes up over the open lane: no marker is there to hear it.
    fireEvent.pointerUp(screen.getByTestId('marker-lane'), { pointerId: 1, clientX: x(9) })
    // A marker set, the marker moved and the loop switched off, all from the keys: three steps.
    const before = arrangement.undoSteps.length
    act(() => arrangement.setMarkers([{ id: 'b', sec: 2, name: '' }], 'Set marker'))
    act(() => arrangement.setMarkers([{ id: 'b', sec: 3, name: '' }], 'Move marker'))
    act(() => arrangement.setLoopEnabled(false))
    expect(arrangement.undoSteps.length - before).toBe(3)
  })

  it('ends the move once, and jumps nowhere, when the marker is taken away or its name is typed', () => {
    for (const gone of [{ list: [LIST[1]] }, { renamingId: 'a' }]) {
      const { calls, view } = lane()
      const marker = screen.getByTestId('marker-1')
      fireEvent.pointerDown(marker, { pointerId: 1, button: 0, clientX: x(4) })
      fireEvent.pointerMove(marker, { pointerId: 1, clientX: x(9) })
      expect(calls.onMoveStart).toHaveBeenCalledTimes(1)
      expect(calls.onMoveEnd).not.toHaveBeenCalled()
      view.rerender(
        <MarkerLane list={LIST} selectedId="a" renamingId={null} atPlayhead={null} {...calls} {...gone} />,
      )
      expect(calls.onMoveEnd).toHaveBeenCalledTimes(1)
      // And is over: the lane drawn again ends nothing more.
      view.rerender(<MarkerLane list={[]} selectedId={null} renamingId={null} atPlayhead={null} {...calls} />)
      expect(calls.onMoveEnd).toHaveBeenCalledTimes(1)
      expect(calls.onJump).not.toHaveBeenCalled()
      view.unmount()
    }
  })

  it('ends the move when the lane itself is taken away, as focus mode takes it, and none for a marker only pressed', () => {
    const { calls, view } = lane()
    const marker = screen.getByTestId('marker-1')
    fireEvent.pointerDown(marker, { pointerId: 1, button: 0, clientX: x(4) })
    fireEvent.pointerMove(marker, { pointerId: 1, clientX: x(9) })
    expect(calls.onMoveStart).toHaveBeenCalledTimes(1)
    view.unmount()
    expect(calls.onMoveEnd).toHaveBeenCalledTimes(1)
    expect(calls.onJump).not.toHaveBeenCalled()

    const pressed = lane()
    fireEvent.pointerDown(screen.getByTestId('marker-1'), { pointerId: 1, button: 0, clientX: x(4) })
    pressed.view.unmount()
    expect(pressed.calls.onMoveEnd).not.toHaveBeenCalled()
  })

  it('ends no move for a marker that was only pressed, nor while the held marker is still there', () => {
    const { calls, view } = lane()
    const marker = screen.getByTestId('marker-1')
    fireEvent.pointerDown(marker, { pointerId: 1, button: 0, clientX: x(4) })
    view.rerender(<MarkerLane list={[LIST[1]]} selectedId="a" renamingId={null} atPlayhead={null} {...calls} />)
    expect(calls.onMoveEnd).not.toHaveBeenCalled()
    view.unmount()

    const moved = lane()
    const held = screen.getByTestId('marker-1')
    fireEvent.pointerDown(held, { pointerId: 1, button: 0, clientX: x(4) })
    fireEvent.pointerMove(held, { pointerId: 1, clientX: x(9) })
    // The move itself draws the lane again, with the marker at its new place.
    moved.view.rerender(
      <MarkerLane
        list={[{ ...LIST[0], sec: 9 }, LIST[1]]}
        selectedId="a"
        renamingId={null}
        atPlayhead={null}
        {...moved.calls}
      />,
    )
    expect(moved.calls.onMoveEnd).not.toHaveBeenCalled()
    fireEvent.pointerUp(held, { pointerId: 1, clientX: x(9) })
    expect(moved.calls.onMoveEnd).toHaveBeenCalledTimes(1)
  })
})

describe('the Set cell', () => {
  it('sets a marker at the playhead, and removes the one the playhead stands on', () => {
    const onToggleAtPlayhead = vi.fn()
    const { rerender } = render(<MarkerCorner atPlayhead={null} onToggleAtPlayhead={onToggleAtPlayhead} />)
    const cell = screen.getByTestId('marker-set')
    // A flag with a plus: a word there would read as a marker's name.
    const flag = () => cell.querySelector('svg')!.innerHTML
    const sets = flag()
    expect(cell.textContent).toBe('')
    expect(cell.getAttribute('aria-label')).toBe('Set a marker at the playhead')
    expect(cell.getAttribute('data-map-target')).toBe('marker.set')
    fireEvent.click(cell)
    expect(onToggleAtPlayhead).toHaveBeenCalledTimes(1)
    rerender(<MarkerCorner atPlayhead={LIST[0]} onToggleAtPlayhead={onToggleAtPlayhead} />)
    expect(flag()).not.toBe(sets)
    expect(cell.getAttribute('aria-label')).toBe('Remove the marker at the playhead')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says its key, as the platform writes it', () => {
    expect(setMarkerTitle(false, false)).toContain('(Shift+M)')
    expect(markerTitle(2, '', true)).toContain('⌘+R names it')
    expect(setMarkerTitle(true, false)).toMatch(/^Remove the marker/)
    expect(markerTitle(2, 'Bridge', false)).toMatch(/^Marker 2, Bridge\. Click to put the playhead here/)
    expect(markerTitle(2, '', false)).toContain('Ctrl+R names it')
  })
})
