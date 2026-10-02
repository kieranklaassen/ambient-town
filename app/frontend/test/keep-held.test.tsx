// @vitest-environment jsdom
//
// What the keep buffer holds, on the page. While something is played the
// buffer says what it holds again every 0.12 s. That is kept in a store
// (`pages/live/value-store`, in `useKeep`): the ghosts on the field and the
// Keep button listen to it, and the timeline, the strokes on it and the
// transport bar are not rendered again each time.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { resolveInfo } from '@kieranklaassen/live-mix/react'
import type { ComponentProps } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { createPlayheadStore } from '@/pages/live/playhead-store'
import Timeline from '@/pages/live/timeline'
import { ROW_PX, createSampleRegion } from '@/pages/live/timeline-model'
import Transport, { keepTitle } from '@/pages/live/transport'
import type { KeepGhostStroke } from '@/pages/live/use-keep'
import { createValueStore } from '@/pages/live/value-store'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

// How many times a stroke has been rendered: as many times as the timeline has, for each stroke on it.
const strokes = vi.hoisted(() => ({ renders: 0 }))
vi.mock('@/pages/live/timeline-clip', async (importOriginal) => {
  const actual = await importOriginal<typeof import('@/pages/live/timeline-clip')>()
  const TimelineClip = actual.default
  return {
    ...actual,
    default: (props: ComponentProps<typeof TimelineClip>) => {
      strokes.renders += 1
      return <TimelineClip {...props} />
    },
  }
})

// The pane is 800 px wide for a loop of 32 s, 25 px a second, and 24 rows of 20 px.
const FIELD = { width: 800, height: 24 * ROW_PX }

beforeEach(() => {
  strokes.renders = 0
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockReturnValue({
    left: 0,
    top: 0,
    right: FIELD.width,
    bottom: FIELD.height,
    width: FIELD.width,
    height: FIELD.height,
    x: 0,
    y: 0,
    toJSON: () => ({}),
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** A section of what was played, from 8 s on row 4, as the buffer has it once it is `durationSec` long. */
function piece(durationSec: number, notes = 2, more: Partial<KeepGhostStroke> = {}): KeepGhostStroke {
  return {
    key: '3-0',
    section: 3,
    from: 'keys',
    colour: 2,
    row: 4,
    rows: 2,
    startSec: 8,
    durationSec,
    peaks: { min: new Float32Array(4), max: new Float32Array(4) } as KeepGhostStroke['peaks'],
    notes: Array.from({ length: notes }, (_, index) => ({ pitch: 60 + index, startSec: index, durationSec: 0.5, gain: 0.8 })),
    pitches: [60, 60 + notes - 1],
    newest: true,
    landing: false,
    ...more,
  }
}

function timeline(overrides: Partial<ComponentProps<typeof Timeline>> = {}) {
  const played = createValueStore<readonly KeepGhostStroke[]>([])
  const onKeepPlayed = vi.fn()
  render(
    <Timeline
      regions={[createSampleRegion({ id: 'a', sampleId: 1, name: 'pad', startSec: 20, durationSec: 4, row: 12 })]}
      clipFades={new Map()}
      sampleInfo={new Map([[1, { peaks: null, analysis: null, durationSec: 8 }]])}
      brushColours={new Map()}
      tool="select"
      brush={null}
      selectedId={null}
      depth={1}
      playhead={createPlayheadStore()}
      startSec={0}
      onSeek={vi.fn()}
      zoom={1}
      onZoomChange={vi.fn()}
      follow={false}
      playing={false}
      onFollowHold={vi.fn()}
      onDropSample={vi.fn()}
      onClipAdd={vi.fn()}
      onClipChange={vi.fn()}
      onClipRemove={vi.fn()}
      onErase={vi.fn()}
      onGestureStart={vi.fn()}
      onGestureEnd={vi.fn()}
      onSelect={vi.fn()}
      onPaintStart={vi.fn()}
      onPaintEnd={vi.fn()}
      played={played}
      onKeepPlayed={onKeepPlayed}
      {...overrides}
    />,
  )
  return { played, onKeepPlayed }
}

describe('What was played, on the field', () => {
  it('is drawn as the buffer says it, again and again, and the strokes are not rendered again', () => {
    const { played } = timeline()
    expect(screen.queryByTestId('keep-ghost')).toBeNull()

    act(() => played.set([piece(1)]))
    const ghost = screen.getByTestId('keep-ghost')
    expect(ghost.parentElement).toBe(screen.getByTestId('timeline-surface'))
    expect(ghost.className).toBe('al-keep-ghost')
    expect(ghost.style.left).toBe('200px')
    expect(ghost.style.top).toBe('80px')
    expect(ghost.style.width).toBe('25px')
    expect(ghost.dataset.pressable).toBe('true')

    const before = strokes.renders
    expect(before).toBeGreaterThan(0)
    // It grows every 0.12 s as it is played, and a note is struck in it.
    act(() => played.set([piece(1.12)]))
    act(() => played.set([piece(1.24, 3)]))
    expect(screen.getByTestId('keep-ghost')).toBe(ghost)
    expect(ghost.style.width).toBe('31px')
    expect(ghost.dataset.notes).toBe('3')
    // A second section, and the first no longer the newest.
    act(() => played.set([piece(1.24, 3, { newest: false }), piece(0.5, 0, { key: '9-0', section: 9, startSec: 14, row: 6 })]))
    expect(screen.getAllByTestId('keep-ghost').map((drawn) => drawn.dataset.section)).toEqual(['3', '9'])
    expect(ghost.dataset.newest).toBe('false')
    // Kept, or gone from the buffer.
    act(() => played.set([]))
    expect(screen.queryByTestId('keep-ghost')).toBeNull()
    expect(strokes.renders).toBe(before)
  })

  it('takes the place of the hint on an empty field, which comes back when nothing is held', () => {
    const { played } = timeline({ regions: [] })
    expect(screen.getByTestId('timeline-empty')).toBeTruthy()
    act(() => played.set([piece(1)]))
    expect(screen.queryByTestId('timeline-empty')).toBeNull()
    act(() => played.set([piece(1.12)]))
    expect(screen.queryByTestId('timeline-empty')).toBeNull()
    act(() => played.set([]))
    expect(screen.getByTestId('timeline-empty')).toBeTruthy()
  })

  it('keeps the section a press lands on, found in what the buffer holds at that moment', () => {
    const { played, onKeepPlayed } = timeline()
    act(() => played.set([piece(1)]))
    act(() => played.set([piece(4)]))
    // 10 s into the loop on row 4: inside the section only since it grew.
    fireEvent.click(screen.getByTestId('keep-ghost'))
    expect(onKeepPlayed).toHaveBeenCalledExactlyOnceWith(3, 'keys')
  })

  it('says what is under a still pointer as it grows, with a tool that reaches the field through it', () => {
    const { played } = timeline({ tool: 'paint', brush: { sampleId: 1, name: 'pad', url: '/u', rows: 2 } })
    act(() => played.set([piece(2)]))
    const surface = screen.getByTestId('timeline-surface')
    // 9 s on row 4: over the section.
    fireEvent.pointerMove(surface, { clientX: 225, clientY: 4 * ROW_PX + 10, pointerId: 1, pointerType: 'mouse' })
    expect(resolveInfo(surface)?.title).toBe('Played, not kept')
    expect(resolveInfo(surface)?.text).toMatch(/^2\.0 s and 2 notes you just played/)

    const before = strokes.renders
    // The same to the tenth of a second: nothing new to say, and the timeline is not rendered.
    act(() => played.set([piece(2.04)]))
    expect(strokes.renders).toBe(before)
    act(() => played.set([piece(2.5, 3)]))
    expect(resolveInfo(surface)?.text).toMatch(/^2\.5 s and 3 notes you just played/)
    // It was kept: the field speaks for itself again.
    act(() => played.set([]))
    expect(resolveInfo(surface)?.title).not.toBe('Played, not kept')
  })
})

describe('The Keep button', () => {
  it('says how much it would keep as the buffer counts on', () => {
    const heldSec = createValueStore(0)
    render(
      <Transport
        transport="playing"
        playhead={createPlayheadStore(3.5)}
        loopEnabled
        onTransportChange={vi.fn()}
        onLoopEnabledChange={vi.fn()}
        keep={{ state: 'idle', source: 'keys', heldSec }}
        keepEnabled
        onKeep={vi.fn()}
        onKeepSourceChange={vi.fn()}
      />,
    )
    const button = screen.getByTestId('transport-keep')
    const source = screen.getByTestId('transport-keep-source')
    expect(button.nextElementSibling).toBe(source)
    expect(button.dataset.held).toBe('false')
    expect(button.classList.contains('al-cell--target')).toBe(false)
    expect(button.title).toBe(keepTitle({ state: 'idle', source: 'keys', heldSec: 0 }))

    act(() => heldSec.set(0.36))
    expect(screen.getByTestId('transport-keep')).toBe(button)
    expect(button.dataset.held).toBe('true')
    expect(button.classList.contains('al-cell--target')).toBe(true)
    expect(button.title).toMatch(/^Keep everything drawn on the field, 1 s of Keys/)
    act(() => heldSec.set(6.2))
    expect(button.title).toBe(keepTitle({ state: 'idle', source: 'keys', heldSec: 6.2 }))
    expect(resolveInfo(button)?.text).toMatch(/6 s of Keys, as strokes where it shows/)
    act(() => heldSec.set(0))
    expect(button.dataset.held).toBe('false')
    expect(button.nextElementSibling).toBe(source)
  })
})
