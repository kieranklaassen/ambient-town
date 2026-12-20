// @vitest-environment jsdom
//
// Play held as tape, as the transport bar shows it: the button that is still a
// button, the hand on it, and the drift read out where the loop's length is.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useRef, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { TAPE_MAX_DRIFT, TAPE_THROW_PX } from '@/audio/tape'
import { LOOP_LENGTH_SEC } from '@/pages/live/timeline-model'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Transport, { TAPE_LOCKED_TITLE, playTitle, type TransportState } from '@/pages/live/transport'
import { TAPE_HOLD_MS, useTape, type TapeHold } from '@/pages/live/use-tape'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

beforeEach(() => {
  vi.useFakeTimers({
    toFake: ['setTimeout', 'clearTimeout', 'setInterval', 'clearInterval', 'performance', 'Date'],
  })
})

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

const still: TapeHold = {
  speed: 1,
  held: false,
  locked: false,
  onPointerDown: () => {},
  onPointerMove: () => {},
  onPointerUp: () => {},
  answered: () => false,
}

function renderBar(tape?: TapeHold, transport: TransportState = 'playing') {
  const onTransportChange = vi.fn()
  render(
    <Transport
      transport={transport}
      playhead={createPlayheadStore(3.5)}
      loopEnabled
      onTransportChange={onTransportChange}
      onLoopEnabledChange={vi.fn()}
      tape={tape}
    />,
  )
  return { onTransportChange, play: screen.getByTestId('transport-play-pause') as HTMLButtonElement }
}

describe('the play button, held as tape', () => {
  it('says what a hold does, after what a click does', () => {
    expect(playTitle(false, false)).toBe('Play from the playhead (Space)')
    expect(playTitle(true, false)).toBe('Pause where it is (Shift+Space)')
    expect(playTitle(true, true)).toMatch(/^Pause where it is \(Shift\+Space\)\. Hold it and drag: right pushes the tape faster, left pulls it slower/)
    expect(renderBar(still).play.title).toBe(playTitle(true, true))
  })

  it('is only a button where there is no tape', () => {
    const { play, onTransportChange } = renderBar(undefined)
    expect(play.dataset.tape).toBeUndefined()
    expect(play.title).toBe('Pause where it is (Shift+Space)')
    expect(screen.queryByTestId('tape-speed')).toBeNull()
    fireEvent.click(play)
    expect(onTransportChange).toHaveBeenCalledExactlyOnceWith('paused')
  })

  it('shows the loop length while the tape runs at its own speed', () => {
    const { play } = renderBar(still)
    expect(play.dataset.tape).toBe('rest')
    expect(play.querySelector('.al-tape')).toBeNull()
    expect(screen.queryByTestId('tape-speed')).toBeNull()
    expect(play.closest('[aria-label="Transport"]')!.textContent).toContain(`/ ${LOOP_LENGTH_SEC} s`)
  })

  it('reads the drift out in its place, with a mark as far along as the hand has pushed', () => {
    const { play } = renderBar({ ...still, held: true, speed: 1 + TAPE_MAX_DRIFT / 2 })
    expect(play.dataset.tape).toBe('held')
    expect(screen.getByTestId('tape-speed').textContent).toBe('+3.0%')
    expect(play.closest('[aria-label="Transport"]')!.textContent).not.toContain(`/ ${LOOP_LENGTH_SEC} s`)
    const mark = play.querySelector<HTMLElement>('.al-tape')!
    expect(Number(mark.style.getPropertyValue('--al-tape-reach'))).toBeCloseTo(0.5, 12)
    expect(mark.getAttribute('aria-hidden')).toBe('true')
  })

  it('keeps reading it out after the hand has let go, until the tape is back up to speed', () => {
    const { play } = renderBar({ ...still, speed: 0.988 })
    expect(play.dataset.tape).toBe('returning')
    expect(screen.getByTestId('tape-speed').textContent).toBe('−1.2%')
    expect(Number(play.querySelector<HTMLElement>('.al-tape')!.style.getPropertyValue('--al-tape-reach'))).toBeCloseTo(-0.2, 12)
  })

  it('reads a hand that has not pushed yet as no drift', () => {
    renderBar({ ...still, held: true })
    expect(screen.getByTestId('tape-speed').textContent).toBe('0.0%')
  })

  it('says so when a hand has nothing to push', () => {
    const { play } = renderBar({ ...still, held: true, locked: true })
    expect(play.dataset.tape).toBe('locked')
    const readout = screen.getByTestId('tape-speed')
    expect(readout.textContent).toBe('rec')
    expect(readout.title).toBe(TAPE_LOCKED_TITLE)
  })

  it('leaves a click that its press already answered alone', () => {
    const answered = vi.fn(() => true)
    const { play, onTransportChange } = renderBar({ ...still, answered })
    fireEvent.click(play)
    expect(answered).toHaveBeenCalledTimes(1)
    expect(onTransportChange).not.toHaveBeenCalled()
  })
})

/** The bar with the real hold behind it, and a transport that remembers what it was told. */
function Rig({ initial, speeds }: { initial: TransportState; speeds: number[] }) {
  const [transport, setTransport] = useState(initial)
  const transportRef = useRef(initial)
  const change = (next: TransportState) => {
    transportRef.current = next
    setTransport(next)
  }
  const { tape } = useTape({
    transportRef,
    changeTransport: change,
    setSpeed: (speed) => {
      speeds.push(speed)
      return true
    },
    locked: () => false,
  })
  return (
    <Transport
      transport={transport}
      playhead={createPlayheadStore()}
      loopEnabled
      onTransportChange={change}
      onLoopEnabledChange={() => {}}
      tape={tape}
    />
  )
}

describe('holding Play, on the bar', () => {
  const wait = (ms: number) => act(() => void vi.advanceTimersByTime(ms))
  const at = (clientX: number) => ({ clientX, pointerId: 1, button: 0 })

  it('a click still plays and pauses', () => {
    const speeds: number[] = []
    render(<Rig initial="stopped" speeds={speeds} />)
    const play = screen.getByTestId('transport-play-pause')
    // The press starts it, and the click that follows the press does not stop it again.
    fireEvent.pointerDown(play, at(100))
    expect(play.getAttribute('aria-label')).toBe('Pause')
    wait(60)
    fireEvent.pointerUp(play, at(100))
    fireEvent.click(play, { detail: 1 })
    expect(play.getAttribute('aria-label')).toBe('Pause')
    // A second short press pauses, on its click as before.
    wait(600)
    fireEvent.pointerDown(play, at(100))
    wait(60)
    fireEvent.pointerUp(play, at(100))
    expect(play.getAttribute('aria-label')).toBe('Pause')
    fireEvent.click(play, { detail: 1 })
    expect(play.getAttribute('aria-label')).toBe('Play')
    expect(speeds).toEqual([])
  })

  it('Space on the button is a click, never a hold', () => {
    render(<Rig initial="stopped" speeds={[]} />)
    const play = screen.getByTestId('transport-play-pause')
    fireEvent.click(play, { detail: 0 })
    expect(play.getAttribute('aria-label')).toBe('Pause')
    fireEvent.click(play, { detail: 0 })
    expect(play.getAttribute('aria-label')).toBe('Play')
  })

  it('held and dragged it pushes the tape, shows by how much, and lets it come back', () => {
    const speeds: number[] = []
    render(<Rig initial="stopped" speeds={speeds} />)
    const play = screen.getByTestId('transport-play-pause')
    fireEvent.pointerDown(play, at(200))
    wait(TAPE_HOLD_MS)
    expect(play.dataset.tape).toBe('held')
    expect(screen.getByTestId('tape-speed').textContent).toBe('0.0%')

    fireEvent.pointerMove(play, at(200 + TAPE_THROW_PX))
    wait(1500)
    expect(speeds.at(-1)).toBeCloseTo(1 + TAPE_MAX_DRIFT, 12)
    expect(screen.getByTestId('tape-speed').textContent).toBe('+6.0%')

    fireEvent.pointerMove(play, at(200 - TAPE_THROW_PX))
    wait(1500)
    expect(screen.getByTestId('tape-speed').textContent).toBe('−6.0%')

    fireEvent.pointerUp(play, at(200 - TAPE_THROW_PX))
    fireEvent.click(play, { detail: 1 })
    expect(play.dataset.tape).toBe('returning')
    // Still playing: letting go of the tape is not a click on Pause.
    expect(play.getAttribute('aria-label')).toBe('Pause')
    wait(3000)
    expect(speeds.at(-1)).toBe(1)
    expect(play.dataset.tape).toBe('rest')
    expect(screen.queryByTestId('tape-speed')).toBeNull()
  })

  it('lets go when the pointer is taken away from it', () => {
    const speeds: number[] = []
    render(<Rig initial="playing" speeds={speeds} />)
    const play = screen.getByTestId('transport-play-pause')
    fireEvent.pointerDown(play, at(200))
    fireEvent.pointerMove(play, at(260))
    wait(1000)
    expect(play.dataset.tape).toBe('held')
    fireEvent.pointerCancel(play, at(260))
    expect(play.dataset.tape).toBe('returning')
    wait(3000)
    expect(speeds.at(-1)).toBe(1)
  })
})
