// @vitest-environment jsdom
//
// Focus mode's one bar: the hand, under the field. Its cells say what they
// do, a slot is pressed, held and carried off, and the field in focus mode
// puts its own bars away and stands the bar on its foot.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { findInfo } from '@kieranklaassen/live-mix/react'

import { HAND_KINDS, type HandSound } from '@/pages/live/focus-hand'
import FocusStrip, { CARRY_PX, FocusCell, HOLD_PRESS_MS, PRESS_OVER_MS, type HandSlot } from '@/pages/live/focus-strip'
import { FocusBarTab, type FocusBar } from '@/pages/live/perform-strip'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import { SketchQuestion, type SketchBlank } from '@/pages/live/sketch-stroke'
import type { Sketch } from '@/pages/live/sketches'
import Timeline from '@/pages/live/timeline'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.restoreAllMocks()
})

const NAMES = ['Low drone F', 'Glass pad Dmaj9', 'Hill wind', 'Bowl A', 'Harp phrase Am']
const SOUNDS: HandSound[] = HAND_KINDS.map((kind, slot) => ({
  id: 1_000_000_100 + slot,
  name: NAMES[slot],
  url: `/factory/${slot}`,
  kind,
  durationSec: 8,
  description: `What ${NAMES[slot]} is.`,
}))

type Props = ComponentProps<typeof FocusStrip>

function strip(over: Partial<Props> = {}) {
  const slots: HandSlot[] = SOUNDS.map((sound, slot) => ({ sound, held: false, colour: slot === 0 ? 2 : null }))
  const props = {
    slots,
    pick: 'any',
    next: 1,
    onPick: vi.fn<Props['onPick']>(),
    onHold: vi.fn<Props['onHold']>(),
    onCarry: vi.fn<Props['onCarry']>(),
    onCarryEnd: vi.fn<NonNullable<Props['onCarryEnd']>>(),
    soundingId: null,
    readingId: null,
    playing: false,
    onPlay: vi.fn<Props['onPlay']>(),
    onDeal: vi.fn<Props['onDeal']>(),
    onScatter: vi.fn<Props['onScatter']>(),
    onNew: vi.fn<Props['onNew']>(),
    making: false,
    tool: 'paint',
    onToolChange: vi.fn<Props['onToolChange']>(),
    canUndo: true,
    canRedo: false,
    onUndo: vi.fn<Props['onUndo']>(),
    onRedo: vi.fn<Props['onRedo']>(),
    onLeave: vi.fn<Props['onLeave']>(),
    say: null,
    ...over,
  } satisfies Props
  const view = render(<FocusStrip {...props} />)
  return { ...view, props }
}

const slot = (kind: string) => screen.getByTestId(`hand-slot-${kind}`)
const TOUCH = { pointerType: 'touch', pointerId: 7, button: 0, buttons: 1 }
const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }

describe('the hand bar', () => {
  it('shows Play, Any, five slots by kind and name, and the cells that change the hand', () => {
    const { container } = strip()
    expect(screen.getByTestId('focus-strip')).toBeTruthy()
    for (const [index, kind] of HAND_KINDS.entries()) {
      expect(slot(kind).textContent).toContain(NAMES[index])
      expect(slot(kind).getAttribute('data-sound')).toBe(String(SOUNDS[index].id))
    }
    expect(slot('drone').textContent).toContain('Drone')
    expect(slot('oneshot').textContent).toContain('Hit')
    expect(slot('melodic').textContent).toContain('Phrase')
    for (const id of ['focus-play', 'hand-any', 'hand-deal', 'hand-scatter', 'hand-new', 'focus-undo', 'focus-redo', 'focus-leave']) {
      expect(screen.getByTestId(id), id).toBeTruthy()
    }
    // The tools a hand needs, Sketch among them; the level line is the full app's.
    expect(['select', 'paint', 'erase', 'sketch'].map((tool) => screen.getByTestId(`focus-tool-${tool}`).textContent)).toEqual([
      'Select',
      'Paint',
      'Erase',
      'Sketch',
    ])
    expect(screen.queryByTestId('focus-tool-automate')).toBeNull()
    expect(undescribedControls(container)).toEqual([])
  })

  it('says of every cell what it does, with the keys there are', () => {
    strip()
    const info = (id: string) => findInfo(screen.getByTestId(id))!.entry
    expect(info('hand-deal')).toMatchObject({ title: 'Deal' })
    expect(info('hand-deal').text).toContain('every sound it has before one comes round again')
    expect(info('hand-scatter').text).toContain('One undo takes a throw back')
    expect(info('hand-new').text).toContain('in the key of the piece')
    expect(info('focus-leave').text).toContain('Esc')
    expect(info('hand-slot-pad').title).toBe('Pad')
    expect(info('hand-slot-pad').text).toContain('Glass pad Dmaj9')
    expect(info('hand-any').text).toContain('Next: Glass pad Dmaj9')
    expect(info('focus-play').text).toContain('Space')
  })

  it('marks Any as the brush and the slot it has come to, and a picked slot as the brush', () => {
    const any = strip()
    expect(screen.getByTestId('hand-any').getAttribute('aria-checked')).toBe('true')
    expect(slot('pad').hasAttribute('data-next')).toBe(true)
    expect(slot('drone').hasAttribute('data-next')).toBe(false)
    expect(HAND_KINDS.every((kind) => slot(kind).getAttribute('aria-checked') === 'false')).toBe(true)
    any.unmount()

    strip({ pick: 2, next: 2 })
    expect(screen.getByTestId('hand-any').getAttribute('aria-checked')).toBe('false')
    expect(slot('texture').getAttribute('aria-checked')).toBe('true')
    // The mark is Any's: a picked slot needs none.
    expect(slot('texture').hasAttribute('data-next')).toBe(false)
  })

  it('picks a slot on a press, and Any', () => {
    const { props } = strip()
    fireEvent.pointerDown(slot('texture'), { ...MOUSE, clientX: 300, clientY: 20 })
    fireEvent.pointerUp(slot('texture'), { ...MOUSE, clientX: 300, clientY: 20 })
    fireEvent.click(slot('texture'))
    expect(props.onPick).toHaveBeenCalledExactlyOnceWith(2)
    fireEvent.click(screen.getByTestId('hand-any'))
    expect(props.onPick).toHaveBeenLastCalledWith('any')
    expect(props.onHold).not.toHaveBeenCalled()
    expect(props.onCarry).not.toHaveBeenCalled()
  })

  it('holds a slot from the cell beside it, with Alt and with the other button, and takes no letter for itself', () => {
    const { props } = strip()
    fireEvent.click(screen.getByTestId('hand-hold-pad'))
    expect(props.onHold).toHaveBeenLastCalledWith(1, true)
    fireEvent.click(slot('drone'), { altKey: true })
    expect(props.onHold).toHaveBeenLastCalledWith(0, true)
    fireEvent.contextMenu(slot('texture'))
    expect(props.onHold).toHaveBeenLastCalledWith(2, true)
    expect(props.onHold).toHaveBeenCalledTimes(3)
    // None of these is a pick.
    expect(props.onPick).not.toHaveBeenCalled()
    // A letter pressed with a slot focused is the page's: H is a note while the keys play, and it goes on up to them.
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    fireEvent.keyDown(slot('oneshot'), { key: 'h' })
    window.removeEventListener('keydown', heard)
    expect(heard).toHaveBeenCalledTimes(1)
    expect(props.onHold).toHaveBeenCalledTimes(3)
  })

  it('has Any and the five slots as one choice of six', () => {
    strip()
    const group = screen.getByRole('radiogroup', { name: 'The hand' })
    const radios = [...group.querySelectorAll('[role=radio]')]
    expect(radios).toHaveLength(6)
    expect(radios[0]).toBe(screen.getByTestId('hand-any'))
    expect(radios.filter((radio) => radio.getAttribute('aria-checked') === 'true')).toEqual([screen.getByTestId('hand-any')])
  })

  it('says a held slot is held where it has no cell beside it to say so', () => {
    const slots: HandSlot[] = SOUNDS.map((sound, index) => ({ sound, held: index === 0, colour: null }))
    strip({ slots, compact: true })
    expect(slot('drone').textContent).toContain('held')
    expect(slot('pad').textContent).not.toContain('held')
  })

  it('lets go of a held slot the same ways, and says it is held', () => {
    const slots: HandSlot[] = SOUNDS.map((sound, index) => ({ sound, held: index === 1, colour: null }))
    const { props } = strip({ slots })
    expect(screen.getByTestId('hand-hold-pad').getAttribute('aria-pressed')).toBe('true')
    expect(findInfo(slot('pad'))!.entry.text).toContain('It is held')
    fireEvent.click(screen.getByTestId('hand-hold-pad'))
    expect(props.onHold).toHaveBeenLastCalledWith(1, false)
  })

  it('holds a slot a finger stays on, and that press is no pick', () => {
    vi.useFakeTimers()
    const { props } = strip()
    fireEvent.pointerDown(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    act(() => void vi.advanceTimersByTime(HOLD_PRESS_MS - 1))
    expect(props.onHold).not.toHaveBeenCalled()
    act(() => void vi.advanceTimersByTime(1))
    expect(props.onHold).toHaveBeenCalledExactlyOnceWith(1, true)
    fireEvent.pointerUp(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    fireEvent.click(slot('pad'))
    expect(props.onPick).not.toHaveBeenCalled()
    // The browser's own long-press menu, coming after, toggles nothing a second time.
    fireEvent.pointerDown(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    act(() => void vi.advanceTimersByTime(HOLD_PRESS_MS))
    fireEvent.contextMenu(slot('pad'))
    expect(props.onHold).toHaveBeenCalledTimes(2)
  })

  it('does not hold on a short tap, nor for a mouse kept down', () => {
    vi.useFakeTimers()
    const { props } = strip()
    fireEvent.pointerDown(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    act(() => void vi.advanceTimersByTime(120))
    fireEvent.pointerUp(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    fireEvent.click(slot('pad'))
    act(() => void vi.advanceTimersByTime(HOLD_PRESS_MS * 2))
    expect(props.onHold).not.toHaveBeenCalled()
    expect(props.onPick).toHaveBeenCalledExactlyOnceWith(1)

    fireEvent.pointerDown(slot('drone'), { ...MOUSE, clientX: 100, clientY: 20 })
    act(() => void vi.advanceTimersByTime(HOLD_PRESS_MS * 2))
    expect(props.onHold).not.toHaveBeenCalled()
  })

  it('carries a slot that is pressed and moved, once, and that press is neither a pick nor a hold', () => {
    vi.useFakeTimers()
    const { props } = strip()
    fireEvent.pointerDown(slot('melodic'), { ...TOUCH, clientX: 500, clientY: 20 })
    fireEvent.pointerMove(slot('melodic'), { ...TOUCH, clientX: 500 + CARRY_PX - 1, clientY: 20 })
    expect(props.onCarry).not.toHaveBeenCalled()
    fireEvent.pointerMove(slot('melodic'), { ...TOUCH, clientX: 500, clientY: 20 - CARRY_PX })
    expect(props.onCarry).toHaveBeenCalledExactlyOnceWith(4, TOUCH.pointerId)
    fireEvent.pointerMove(slot('melodic'), { ...TOUCH, clientX: 480, clientY: -60 })
    expect(props.onCarry).toHaveBeenCalledTimes(1)
    act(() => void vi.advanceTimersByTime(HOLD_PRESS_MS * 2))
    expect(props.onCarryEnd).not.toHaveBeenCalled()
    fireEvent.pointerUp(slot('melodic'), { ...TOUCH, clientX: 480, clientY: -60 })
    // The lift ends the carry, whether or not the field heard of it.
    expect(props.onCarryEnd).toHaveBeenCalledTimes(1)
    fireEvent.click(slot('melodic'))
    expect(props.onHold).not.toHaveBeenCalled()
    expect(props.onPick).not.toHaveBeenCalled()
  })

  it('ends a carry that is flicked and lifted at once, and one the browser takes away', () => {
    const { props } = strip()
    fireEvent.pointerDown(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    fireEvent.pointerMove(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 - CARRY_PX - 4 })
    fireEvent.pointerUp(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 - CARRY_PX - 4 })
    expect(props.onCarry).toHaveBeenCalledTimes(1)
    expect(props.onCarryEnd).toHaveBeenCalledTimes(1)
    fireEvent.pointerDown(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    fireEvent.pointerMove(slot('pad'), { ...TOUCH, clientX: 230, clientY: 20 })
    fireEvent.pointerCancel(slot('pad'), TOUCH)
    expect(props.onCarryEnd).toHaveBeenCalledTimes(2)
    // A press that carried nothing ends no carry.
    fireEvent.pointerDown(slot('pad'), { ...MOUSE, clientX: 200, clientY: 20 })
    fireEvent.pointerUp(slot('pad'), { ...MOUSE, clientX: 200, clientY: 20 })
    expect(props.onCarryEnd).toHaveBeenCalledTimes(2)
  })

  it('lets a press go once its click could no longer come: the next click and right click are their own', () => {
    vi.useFakeTimers()
    const { props } = strip()
    // A carry with a finger is followed by no click.
    fireEvent.pointerDown(slot('pad'), { ...TOUCH, clientX: 200, clientY: 20 })
    fireEvent.pointerMove(slot('pad'), { ...TOUCH, clientX: 200, clientY: -40 })
    fireEvent.pointerUp(slot('pad'), { ...TOUCH, clientX: 200, clientY: -40 })
    act(() => void vi.advanceTimersByTime(PRESS_OVER_MS + 10))
    // Enter on a slot is a click with no press before it.
    fireEvent.click(slot('pad'))
    expect(props.onPick).toHaveBeenCalledExactlyOnceWith(1)
    fireEvent.pointerDown(slot('drone'), { ...TOUCH, clientX: 100, clientY: 20 })
    fireEvent.pointerMove(slot('drone'), { ...TOUCH, clientX: 100, clientY: -40 })
    fireEvent.pointerUp(slot('drone'), { ...TOUCH, clientX: 100, clientY: -40 })
    act(() => void vi.advanceTimersByTime(PRESS_OVER_MS + 10))
    fireEvent.contextMenu(slot('drone'))
    fireEvent.contextMenu(slot('drone'))
    expect(props.onHold).toHaveBeenCalledTimes(2)
  })

  it('has an empty slot that takes no press, and says there is none of its kind', () => {
    const slots: HandSlot[] = SOUNDS.map((sound, index) => ({ sound: index === 2 ? null : sound, held: false, colour: null }))
    const { props, container } = strip({ slots })
    expect((slot('texture') as HTMLButtonElement).disabled).toBe(true)
    expect(slot('texture').textContent).toContain('None')
    expect((screen.getByTestId('hand-hold-texture') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.pointerDown(slot('texture'), { ...TOUCH, clientX: 300, clientY: 20 })
    fireEvent.pointerMove(slot('texture'), { ...TOUCH, clientX: 300, clientY: -40 })
    expect(props.onCarry).not.toHaveBeenCalled()
    expect(findInfo(slot('texture'))!.entry.text).toContain('The hand has no texture')
    expect(undescribedControls(container)).toEqual([])
  })

  it('calls what each of the other cells is for', () => {
    const { props } = strip({ canRedo: true })
    fireEvent.click(screen.getByTestId('focus-play'))
    fireEvent.click(screen.getByTestId('hand-deal'))
    fireEvent.click(screen.getByTestId('hand-scatter'))
    fireEvent.click(screen.getByTestId('hand-new'))
    fireEvent.click(screen.getByTestId('focus-tool-erase'))
    fireEvent.click(screen.getByTestId('focus-undo'))
    fireEvent.click(screen.getByTestId('focus-redo'))
    fireEvent.click(screen.getByTestId('focus-leave'))
    expect(props.onPlay).toHaveBeenCalledTimes(1)
    expect(props.onDeal).toHaveBeenCalledTimes(1)
    expect(props.onScatter).toHaveBeenCalledTimes(1)
    expect(props.onNew).toHaveBeenCalledTimes(1)
    expect(props.onToolChange).toHaveBeenCalledExactlyOnceWith('erase')
    expect(props.onUndo).toHaveBeenCalledTimes(1)
    expect(props.onRedo).toHaveBeenCalledTimes(1)
    expect(props.onLeave).toHaveBeenCalledTimes(1)
  })

  it('presses a cell once for a Return that is held: the repeats are kept from the browser', () => {
    strip({ canRedo: true })
    // The browser presses the button in focus for every repeat of the key: Play then starts and stops the loop
    // some thirty times a second, Deal runs through the hand, and Scatter takes its throw back and throws again.
    const cells = ['focus-play', 'hand-any', 'hand-slot-pad', 'hand-hold-pad', 'hand-deal', 'hand-scatter', 'hand-new']
    for (const id of [...cells, 'focus-tool-erase', 'focus-leave']) {
      expect(fireEvent.keyDown(screen.getByTestId(id), { key: 'Enter', repeat: true }), id).toBe(false)
    }
    // Undo and Redo step on while a key is held, as Mod+Z and its redo do.
    for (const id of ['focus-undo', 'focus-redo']) {
      expect(fireEvent.keyDown(screen.getByTestId(id), { key: 'Enter', repeat: true }), id).toBe(true)
    }
    // Let go and pressed again, Return is the cell's own press. Space held is the browser's, which presses once as it comes up.
    expect(fireEvent.keyDown(screen.getByTestId('hand-deal'), { key: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(screen.getByTestId('hand-deal'), { key: ' ', repeat: true })).toBe(true)
  })

  it('shows what is going on: playing, a sound sounding or being read, a new one being made, nothing to redo', () => {
    strip({ playing: true, soundingId: SOUNDS[0].id, readingId: SOUNDS[3].id, making: true, tool: 'sketch' })
    expect(screen.getByTestId('focus-play').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('focus-play').getAttribute('aria-label')).toBe('Stop')
    expect(slot('drone').hasAttribute('data-sounding')).toBe(true)
    expect(slot('oneshot').hasAttribute('data-reading')).toBe(true)
    expect(slot('oneshot').textContent).toContain('Reading')
    expect((screen.getByTestId('hand-new') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('focus-redo') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('focus-tool-sketch').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('focus-tool-paint').getAttribute('aria-checked')).toBe('false')
  })

  it('says a line over the field, and has the top bar\'s notes beside it', () => {
    const { container } = strip({ say: 'Dealt: Low drone F, Glass pad Dmaj9', notes: <p data-testid="a-note">Click once for sound</p> })
    expect(screen.getByTestId('focus-say').textContent).toBe('Dealt: Low drone F, Glass pad Dmaj9')
    expect(screen.getByTestId('focus-say').getAttribute('role')).toBe('status')
    expect(screen.getByTestId('a-note')).toBeTruthy()
    expect(undescribedControls(container)).toEqual([])
    cleanup()
    strip()
    expect(screen.queryByTestId('focus-say')).toBeNull()
  })

  it('on a narrow screen draws the tools as glyphs and a slot without the cell beside it', () => {
    const slots: HandSlot[] = SOUNDS.map((sound, index) => ({ sound, held: index === 0, colour: null }))
    const { container } = strip({ compact: true, slots })
    expect(screen.getByTestId('focus-strip').hasAttribute('data-compact')).toBe(true)
    expect(screen.queryByTestId('hand-hold-drone')).toBeNull()
    for (const tool of ['select', 'paint', 'erase', 'sketch']) {
      const cell = screen.getByTestId(`focus-tool-${tool}`)
      expect(cell.querySelector('svg'), tool).toBeTruthy()
      expect(cell.getAttribute('aria-label')).toBeTruthy()
    }
    // A held slot says so on itself.
    expect(slot('drone').querySelector('.al-hand__pin')).toBeTruthy()
    expect(slot('pad').querySelector('.al-hand__pin')).toBeNull()
    // The four cells with a word are the ones the stylesheet keeps as wide as their word in a phone's narrowest bar.
    for (const id of ['hand-deal', 'hand-scatter', 'hand-new', 'focus-leave']) {
      expect(screen.getByTestId(id).classList.contains('al-hand__act'), id).toBe(true)
    }
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('the way in', () => {
  it('is a cell that switches focus mode, and says what the mode is and its keys', () => {
    const onChange = vi.fn<(on: boolean) => void>()
    const { container, rerender } = render(<FocusCell on={false} onChange={onChange} />)
    const cell = screen.getByTestId('focus-toggle')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(cell)
    expect(onChange).toHaveBeenCalledExactlyOnceWith(true)
    const info = findInfo(cell)!.entry
    expect(info.title).toBe('Focus mode')
    expect(info.text).toContain('Shift+F twice')
    expect(info.text).toContain('a phone and an iPad')
    expect(undescribedControls(container)).toEqual([])
    rerender(<FocusCell on onChange={onChange} />)
    fireEvent.click(screen.getByTestId('focus-toggle'))
    expect(onChange).toHaveBeenLastCalledWith(false)
  })
})

// A field 800 px wide and 24 rows of 20 px.
const FIELD = { width: 800, height: 480 }

function field(focus: boolean) {
  const [playhead] = [createPlayheadStore(0)]
  return render(
    <Timeline
      regions={[]}
      clipFades={new Map()}
      sampleInfo={new Map()}
      brushColours={new Map()}
      tool="paint"
      brush={{ sampleId: 1, name: 'pad', url: '/u', rows: 2 }}
      selectedId={null}
      depth={1}
      playhead={playhead}
      startSec={0}
      zoom={1}
      onZoomChange={() => {}}
      follow={false}
      playing={false}
      onFollowHold={() => {}}
      onDropSample={() => {}}
      onSeek={() => {}}
      onSelect={() => {}}
      onClipAdd={() => {}}
      onClipChange={() => {}}
      onClipRemove={() => {}}
      onErase={() => {}}
      onGestureStart={() => {}}
      onGestureEnd={() => {}}
      onPaintStart={() => {}}
      onPaintEnd={() => {}}
      focus={focus}
      emptyLine={focus ? 'Draw anywhere. Each stroke is a sound of the hand' : undefined}
      footer={focus ? <div data-testid="the-foot">the hand</div> : undefined}
      toolbar={focus ? undefined : <div data-testid="the-toolbar">tools</div>}
    />,
  )
}

describe('the field in focus mode', () => {
  beforeEach(() => {
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(FIELD.width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(FIELD.height)
  })

  it('puts its rulers and its marker lane away, and stands the bar it is given on its foot', () => {
    field(true)
    const pane = screen.getByTestId('paint-timeline')
    expect(pane.hasAttribute('data-focus')).toBe(true)
    expect(pane.hasAttribute('data-fill-block-end')).toBe(true)
    expect(screen.queryByTestId('depth-ruler')).toBeNull()
    expect(screen.queryByTestId('marker-lane')).toBeNull()
    expect(screen.queryByTestId('loop-brace-end')).toBeNull()
    // Kept, since the playhead and the grid are measured against it, but not shown.
    expect(screen.getByTestId('timeline-ruler').closest('.hidden')).toBeTruthy()
    expect(screen.getByTestId('the-foot').textContent).toBe('the hand')
    // The foot comes after the field in the pane.
    const surface = screen.getByTestId('timeline-surface')
    expect(surface.compareDocumentPosition(screen.getByTestId('the-foot')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(pane.textContent).toContain('Draw anywhere. Each stroke is a sound of the hand')
  })

  it('is the whole field otherwise: rulers, lane, and its own line on an empty field', () => {
    field(false)
    const pane = screen.getByTestId('paint-timeline')
    expect(pane.hasAttribute('data-focus')).toBe(false)
    expect(screen.getByTestId('depth-ruler')).toBeTruthy()
    expect(screen.getByTestId('timeline-ruler').closest('.hidden')).toBeNull()
    expect(screen.queryByTestId('the-foot')).toBeNull()
    expect(screen.getByTestId('the-toolbar')).toBeTruthy()
    expect(pane.textContent).toContain('Drag across the field to paint the brush onto the loop')
  })
})

const SKETCH: Sketch = {
  id: 'sketch-1',
  startSec: 4,
  durationSec: 4,
  row: 6,
  rows: 2,
  levels: [],
  words: '',
  state: 'asking',
  note: null,
  by: 'You',
  at: 0,
}

const HAND: SketchBlank = {
  label: 'Hand',
  placeholder: 'Say what it is, or leave it to the hand',
  says: 'Left empty, the hand answers.',
}

function question(blank: SketchBlank | null) {
  const onAsk = vi.fn<(id: string, words: string) => void>()
  const view = render(
    <SketchQuestion
      sketch={SKETCH}
      pxPerSec={25}
      rowPx={20}
      loopPx={800}
      fieldPx={480}
      held="No model here."
      blank={blank}
      onAsk={onAsk}
      onDrop={() => {}}
      onStop={() => {}}
    />,
  )
  return { ...view, onAsk }
}

describe('a sketch\'s question in focus mode', () => {
  it('offers the hand while it has no words, and Make once it has some', () => {
    const { onAsk, container } = question(HAND)
    const words = screen.getByTestId('sketch-words') as HTMLInputElement
    const make = screen.getByTestId('sketch-make')
    expect(words.placeholder).toBe('Say what it is, or leave it to the hand')
    expect(make.textContent).toBe('Hand')
    expect(findInfo(make)!.entry).toMatchObject({ title: 'Hand' })
    expect(findInfo(make)!.entry.text).toContain('the hand answers')
    expect(findInfo(words)!.entry.text).toContain('the hand answers')
    fireEvent.click(make)
    expect(onAsk).toHaveBeenLastCalledWith('sketch-1', '')

    fireEvent.change(words, { target: { value: 'a distant bell' } })
    expect(make.textContent).toBe('Make')
    expect(findInfo(make)!.entry.title).toBe('Make')
    fireEvent.click(make)
    expect(onAsk).toHaveBeenLastCalledWith('sketch-1', 'a distant bell')
    // Spaces alone are no words.
    fireEvent.change(words, { target: { value: '   ' } })
    expect(make.textContent).toBe('Hand')
    expect(undescribedControls(container)).toEqual([])
  })

  it('is the question it always was outside focus mode', () => {
    question(null)
    expect((screen.getByTestId('sketch-words') as HTMLInputElement).placeholder).toBe('Describe the sound')
    expect(screen.getByTestId('sketch-make').textContent).toBe('Make')
    expect(findInfo(screen.getByTestId('sketch-words'))!.entry.text).toContain('the shape you drew and the piece decide')
  })
})

describe('the tab to the other bar of focus mode', () => {
  /** The tab the page hands the bar, and what it is told when a side of it is pressed. */
  function handed(bar: FocusBar = 'hand') {
    const onChange = vi.fn<(bar: FocusBar) => void>()
    return { onChange, tab: <FocusBarTab bar={bar} onChange={onChange} /> }
  }

  it('stands on the bar\'s top edge under the notes, where the bar is handed one', () => {
    const { tab } = handed()
    strip({ say: 'Dealt: Low drone F', notes: <p data-testid="a-note">Click once for sound</p>, tab })
    const edge = screen.getByTestId('focus-say').parentElement!
    expect(edge.className).toBe('al-hand__over')
    // The line first, then the notes with the tab after them.
    const beside = screen.getByTestId('a-note').parentElement!
    expect([...edge.children]).toEqual([screen.getByTestId('focus-say'), beside])
    expect([...beside.children]).toEqual([screen.getByTestId('a-note'), screen.getByTestId('focus-bar-tab')])
    // The hand is the bar that shows.
    expect(screen.getByTestId('focus-bar-hand').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('focus-bar-perform').getAttribute('aria-checked')).toBe('false')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is there with nothing said and no notes over the bar', () => {
    const { tab } = handed()
    const { container } = strip({ tab })
    expect(screen.queryByTestId('focus-say')).toBeNull()
    const edge = container.querySelector('.al-hand__over')!
    expect(edge.contains(screen.getByTestId('focus-bar-tab'))).toBe(true)
    // The edge comes before the hand and the cells that change it.
    expect(screen.getByTestId('focus-strip').firstElementChild).toBe(edge)
    expect(undescribedControls(container)).toEqual([])
  })

  it('asks for the other bar on a press, which is no press on the hand', () => {
    const { onChange, tab } = handed()
    const { props } = strip({ tab })
    fireEvent.click(screen.getByTestId('focus-bar-perform'))
    expect(onChange).toHaveBeenCalledExactlyOnceWith('perform')
    expect(props.onPick).not.toHaveBeenCalled()
    expect(props.onToolChange).not.toHaveBeenCalled()
    expect(props.onLeave).not.toHaveBeenCalled()
    // The hand is still one choice of six: the tab is a choice of its own.
    const choices = (name: string) => screen.getByRole('radiogroup', { name }).querySelectorAll('[role=radio]')
    expect(choices('The hand')).toHaveLength(6)
    expect(choices('Focus mode\'s bar')).toHaveLength(2)
  })

  it('adds nothing to a bar that is handed none', () => {
    const bare = strip()
    expect(screen.queryByTestId('focus-bar-tab')).toBeNull()
    expect(screen.queryByRole('radiogroup', { name: 'Focus mode\'s bar' })).toBeNull()
    // No top edge at all: the bar is the hand and the cells that change it.
    expect(bare.container.querySelector('.al-hand__over')).toBeNull()
    expect(screen.getByTestId('focus-strip').children).toHaveLength(2)
    bare.unmount()
    // With notes and no tab, the notes are all there is beside the line.
    strip({ say: 'Dealt', notes: <p data-testid="a-note">Click once for sound</p> })
    expect([...screen.getByTestId('a-note').parentElement!.children]).toEqual([screen.getByTestId('a-note')])
    expect(screen.queryByTestId('focus-bar-tab')).toBeNull()
  })
})
