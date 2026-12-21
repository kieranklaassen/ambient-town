// @vitest-environment jsdom
//
// The controls of a piece read by BPM (`pages/live/time-controls.tsx`): the
// tempo, the time signature, the grid and the click as one group of the
// status bar, the grid's menu, and the Time rows of the settings window,
// where the piece is said to be read by time or by BPM.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { COMMON_SIGNATURES, GRID_STEPS, MAX_BPM, MIN_BPM, signatureLabel, type FieldGrid } from '@/audio/tempo'
import { shortcutLabel } from '@/pages/live/keymap'
import {
  GridCell,
  GridMenu,
  TIME_BASE_NAME,
  TimeCells,
  TimeRows,
  clickInfo,
  gridInfo,
  timeBaseInfo,
  timeNote,
  typedBpm,
  type PieceTimeControls,
} from '@/pages/live/time-controls'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

/** What the info view would say with the pointer on the element with this test id. */
function infoOf(testId: string) {
  return resolveInfo(screen.getByTestId(testId), document.body)
}

const QUARTERS: FieldGrid = { step: '1/4', triplet: false, snap: true }

/** A piece read by BPM in four four at 120, on a grid of quarter notes, and what its controls call. */
function controls(over: Partial<PieceTimeControls> = {}): PieceTimeControls {
  return {
    by: 'bpm',
    onByChange: vi.fn(),
    bpm: 120,
    onTempoChange: vi.fn(),
    signature: { beats: 4, unit: 4 },
    onSignatureChange: vi.fn(),
    grid: QUARTERS,
    onGridChange: vi.fn(),
    click: false,
    onClickChange: vi.fn(),
    onTap: vi.fn(),
    ...over,
  }
}

/** The status bar's group, with the controls it was handed. */
function cells(over: Partial<PieceTimeControls> = {}) {
  const time = controls(over)
  const view = render(<TimeCells time={time} />)
  return { time, view }
}

/** The settings window's rows, with the controls they were handed. */
function rows(over: Partial<PieceTimeControls> = {}) {
  const time = controls(over)
  const view = render(<TimeRows time={time} />)
  return { time, view }
}

/** The status bar's group over a piece that takes what it is told, as the page's does. */
function Piece({ start, said }: { start: PieceTimeControls; said?: (what: string) => void }) {
  const [bpm, setBpm] = useState(start.bpm)
  const [signature, setSignature] = useState(start.signature)
  const [grid, setGrid] = useState(start.grid)
  return (
    <TimeCells
      time={{
        ...start,
        bpm,
        onTempoChange: (next) => {
          said?.(`tempo ${next}`)
          setBpm(next)
        },
        signature,
        onSignatureChange: (next) => {
          said?.(`signature ${signatureLabel(next)}`)
          setSignature(next)
        },
        grid,
        onGridChange: setGrid,
      }}
    />
  )
}

describe('typedBpm', () => {
  it('reads a tempo typed in figures, with a point or a comma for the decimal', () => {
    expect(typedBpm('124')).toBe(124)
    expect(typedBpm('98.5')).toBe(98.5)
    // A comma is the decimal key of many keyboards.
    expect(typedBpm('98,5')).toBe(98.5)
    expect(typedBpm(' 96 ')).toBe(96)
    expect(typedBpm('96.')).toBe(96)
    expect(typedBpm('.5')).toBe(0.5)
  })

  it('reads nothing else as a tempo', () => {
    for (const text of ['', ' ', 'abc', '.', ',', '1.2.3', '1,2,3', '1,234.5', '-96', '96 bpm', '9e2']) {
      expect(typedBpm(text), text).toBeNaN()
    }
  })
})

describe('The tempo field', () => {
  it('shows the tempo and says what it is', () => {
    cells({ bpm: 98.5 })
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    expect(field.value).toBe('98.5')
    expect(field.dataset.bpm).toBe('98.5')
    expect(field.getAttribute('aria-label')).toBe('Tempo in beats a minute')
    expect(field.closest('label')?.getAttribute('title')).toContain(`${MIN_BPM} to ${MAX_BPM} bpm`)
    expect(infoOf('tempo-field')).toMatchObject({ title: 'Tempo', text: expect.stringContaining(`${MIN_BPM} to ${MAX_BPM}`) })
    // Dragged as a number field is, a beat a minute at a time.
    expect(field.hasAttribute('data-number-drag')).toBe(true)
    expect(field.getAttribute('min')).toBe(String(MIN_BPM))
    expect(field.getAttribute('max')).toBe(String(MAX_BPM))
    expect(field.getAttribute('data-drag-step')).toBe('1')
  })

  it('sets a tempo only when it is finished: on Return, or when the field is left', () => {
    const { time } = cells()
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    field.focus()
    fireEvent.change(field, { target: { value: '1' } })
    fireEvent.change(field, { target: { value: '12' } })
    fireEvent.change(field, { target: { value: '128' } })
    // "1" and "12" on the way to "128" set nothing.
    expect(time.onTempoChange).not.toHaveBeenCalled()
    expect(field.value).toBe('128')
    fireEvent.keyDown(field, { key: 'Enter' })
    expect(time.onTempoChange).toHaveBeenCalledTimes(1)
    expect(time.onTempoChange).toHaveBeenCalledWith(128)
    // Return let go of the field.
    expect(document.activeElement).not.toBe(field)

    fireEvent.change(field, { target: { value: '98,5' } })
    fireEvent.blur(field)
    expect(time.onTempoChange).toHaveBeenCalledTimes(2)
    expect(time.onTempoChange).toHaveBeenLastCalledWith(98.5)
  })

  it('shows the tempo the piece took, and takes the one it shows, typed back, as no change', () => {
    const said: string[] = []
    render(<Piece start={controls()} said={(what) => said.push(what)} />)
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    fireEvent.change(field, { target: { value: '96' } })
    fireEvent.blur(field)
    expect(field.value).toBe('96')
    expect(field.dataset.bpm).toBe('96')
    fireEvent.change(field, { target: { value: '96' } })
    fireEvent.blur(field)
    fireEvent.change(field, { target: { value: '96.0' } })
    fireEvent.blur(field)
    expect(said).toEqual(['tempo 96'])
  })

  it('keeps figures, a point and a comma of what is typed, and no more than six of them', () => {
    cells()
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    fireEvent.change(field, { target: { value: '9x6 bpm' } })
    expect(field.value).toBe('96')
    fireEvent.change(field, { target: { value: '132.2555' } })
    expect(field.value).toBe('132.25')
  })

  it('drops what was typed on Escape', async () => {
    const { time } = cells()
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    field.focus()
    fireEvent.change(field, { target: { value: '64' } })
    fireEvent.keyDown(field, { key: 'Escape' })
    await act(async () => {})
    expect(field.value).toBe('120')
    expect(document.activeElement).not.toBe(field)
    expect(time.onTempoChange).not.toHaveBeenCalled()
  })

  it('sets nothing for a field emptied and left, or left as it was', () => {
    const { time } = cells()
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    fireEvent.change(field, { target: { value: '' } })
    fireEvent.blur(field)
    fireEvent.change(field, { target: { value: '.' } })
    fireEvent.blur(field)
    fireEvent.change(field, { target: { value: '1.2.3' } })
    fireEvent.blur(field)
    fireEvent.focus(field)
    fireEvent.blur(field)
    expect(time.onTempoChange).not.toHaveBeenCalled()
    expect(field.value).toBe('120')
  })

  it('takes the nearest tempo there is for one typed past either end', () => {
    const { time } = cells()
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    fireEvent.change(field, { target: { value: '500' } })
    fireEvent.blur(field)
    expect(time.onTempoChange).toHaveBeenLastCalledWith(MAX_BPM)
    fireEvent.change(field, { target: { value: '9' } })
    fireEvent.blur(field)
    expect(time.onTempoChange).toHaveBeenLastCalledWith(MIN_BPM)
    cleanup()
    // At the end already, there is nothing to set.
    const top = cells({ bpm: MAX_BPM })
    fireEvent.change(screen.getByTestId('tempo-field'), { target: { value: '500' } })
    fireEvent.blur(screen.getByTestId('tempo-field'))
    expect(top.time.onTempoChange).not.toHaveBeenCalled()
  })

  it('steps with the arrow keys, at once: by one, or by ten with Shift', () => {
    const { time } = cells()
    const field = screen.getByTestId<HTMLInputElement>('tempo-field')
    fireEvent.keyDown(field, { key: 'ArrowUp' })
    expect(time.onTempoChange).toHaveBeenLastCalledWith(121)
    fireEvent.keyDown(field, { key: 'ArrowDown' })
    expect(time.onTempoChange).toHaveBeenLastCalledWith(119)
    fireEvent.keyDown(field, { key: 'ArrowUp', shiftKey: true })
    expect(time.onTempoChange).toHaveBeenLastCalledWith(130)
    fireEvent.keyDown(field, { key: 'ArrowDown', shiftKey: true })
    expect(time.onTempoChange).toHaveBeenLastCalledWith(110)
    expect(time.onTempoChange).toHaveBeenCalledTimes(4)
    // A step drops what was being typed: the field says the tempo again.
    fireEvent.change(field, { target: { value: '7' } })
    fireEvent.keyDown(field, { key: 'ArrowUp' })
    expect(field.value).toBe('120')
    fireEvent.blur(field)
    expect(time.onTempoChange).toHaveBeenCalledTimes(5)
    expect(time.onTempoChange).toHaveBeenLastCalledWith(121)
  })

  it('stops a step at either end of the range', () => {
    const near = cells({ bpm: MAX_BPM - 5 })
    fireEvent.keyDown(screen.getByTestId('tempo-field'), { key: 'ArrowUp', shiftKey: true })
    expect(near.time.onTempoChange).toHaveBeenLastCalledWith(MAX_BPM)
    cleanup()
    const top = cells({ bpm: MAX_BPM })
    fireEvent.keyDown(screen.getByTestId('tempo-field'), { key: 'ArrowUp' })
    fireEvent.keyDown(screen.getByTestId('tempo-field'), { key: 'ArrowUp', shiftKey: true })
    expect(top.time.onTempoChange).not.toHaveBeenCalled()
    cleanup()
    const low = cells({ bpm: MIN_BPM + 5 })
    fireEvent.keyDown(screen.getByTestId('tempo-field'), { key: 'ArrowDown', shiftKey: true })
    expect(low.time.onTempoChange).toHaveBeenLastCalledWith(MIN_BPM)
    cleanup()
    const foot = cells({ bpm: MIN_BPM })
    fireEvent.keyDown(screen.getByTestId('tempo-field'), { key: 'ArrowDown' })
    expect(foot.time.onTempoChange).not.toHaveBeenCalled()
  })
})

describe('The signature list', () => {
  const listed = () => [...screen.getByTestId<HTMLSelectElement>('signature-select').options].map((option) => option.value)

  it('lists the common signatures, with the piece\'s picked', () => {
    cells({ signature: { beats: 6, unit: 8 } })
    const select = screen.getByTestId<HTMLSelectElement>('signature-select')
    expect(listed()).toEqual(COMMON_SIGNATURES.map(signatureLabel))
    expect(listed()).toEqual(['2/4', '3/4', '4/4', '5/4', '6/4', '7/4', '6/8', '7/8', '9/8', '12/8'])
    expect(select.value).toBe('6/8')
    expect(select.getAttribute('aria-label')).toBe('Time signature')
    expect(infoOf('signature-select')).toMatchObject({ title: 'Time signature', text: expect.stringContaining('6 to the bar') })
    expect(infoOf('signature-select')?.text).toContain('eighth note')
  })

  it('lists a signature that is none of them while it is the piece\'s, and no longer once it is not', () => {
    const start = controls({ signature: { beats: 11, unit: 8 } })
    render(<Piece start={start} />)
    const select = screen.getByTestId<HTMLSelectElement>('signature-select')
    expect(listed()).toEqual(['11/8', ...COMMON_SIGNATURES.map(signatureLabel)])
    expect(select.value).toBe('11/8')
    // Any other is typed in Find: the info view says so.
    expect(infoOf('signature-select')?.text).toContain('typed as "signature 11/8"')
    fireEvent.change(select, { target: { value: '4/4' } })
    expect(select.value).toBe('4/4')
    expect(listed()).toEqual(COMMON_SIGNATURES.map(signatureLabel))
  })

  it('sets the signature that is picked', () => {
    const { time } = cells()
    fireEvent.change(screen.getByTestId('signature-select'), { target: { value: '3/4' } })
    expect(time.onSignatureChange).toHaveBeenCalledTimes(1)
    expect(time.onSignatureChange).toHaveBeenCalledWith({ beats: 3, unit: 4 })
    fireEvent.change(screen.getByTestId('signature-select'), { target: { value: '12/8' } })
    expect(time.onSignatureChange).toHaveBeenLastCalledWith({ beats: 12, unit: 8 })
  })
})

describe('The grid cell', () => {
  it('says the grid, and that the snap is off when it is', () => {
    const { view } = cells({ grid: { step: '1/8', triplet: true, snap: true } })
    const cell = screen.getByTestId('grid-cell')
    expect(cell.textContent).toBe('Grid1/8T')
    expect(cell.dataset.grid).toBe('1/8T')
    expect(cell.dataset.snap).toBe('true')
    expect(cell.getAttribute('title')).toBe('The grid: a line every 1/8T. Press for its steps, triplets and the snap')
    expect(cell.className).not.toContain('al-cell--target')
    expect(infoOf('grid-cell')).toMatchObject({ title: 'Grid', text: expect.stringContaining('a line every eighth-note triplet') })
    expect(infoOf('grid-cell')?.text).toContain('What is painted, dropped, moved or trimmed lands on it')

    view.rerender(<TimeCells time={controls({ grid: { step: '2 bars', triplet: true, snap: false } })} />)
    // A grid of whole bars has no triplets to say.
    expect(cell.textContent).toBe('Grid2 bars')
    expect(cell.dataset.grid).toBe('2 bars')
    expect(cell.dataset.snap).toBe('false')
    expect(cell.getAttribute('title')).toContain('a line every 2 bars, with the snap off')
    expect(cell.className).toContain('al-cell--target')
    expect(infoOf('grid-cell')?.text).toContain('The snap is off: the lines are drawn and nothing lands on them.')
  })

  it('opens its menu on a press, and Escape shuts it', () => {
    cells()
    const cell = screen.getByTestId('grid-cell')
    expect(cell.getAttribute('aria-haspopup')).toBe('menu')
    expect(cell.getAttribute('aria-expanded')).toBe('false')
    expect(screen.queryByTestId('grid-menu')).toBeNull()
    fireEvent.click(cell)
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    const menu = screen.getByTestId('grid-menu')
    expect(menu.getAttribute('role')).toBe('menu')
    expect(menu.getAttribute('aria-label')).toBe('Grid menu')
    fireEvent.keyDown(document.body, { key: 'Escape' })
    expect(screen.queryByTestId('grid-menu')).toBeNull()
    expect(cell.getAttribute('aria-expanded')).toBe('false')
  })

  it('stays open while steps are tried, and says the grid as it is each time', () => {
    render(<Piece start={controls()} />)
    fireEvent.click(screen.getByTestId('grid-cell'))
    fireEvent.click(screen.getByTestId('grid-step-1-16'))
    expect(screen.getByTestId('grid-cell').dataset.grid).toBe('1/16')
    expect(screen.getByTestId('grid-step-1-16').getAttribute('aria-checked')).toBe('true')
    fireEvent.click(screen.getByTestId('grid-triplet'))
    expect(screen.getByTestId('grid-cell').dataset.grid).toBe('1/16T')
    expect(screen.getByTestId('grid-menu-steps').textContent).toContain('1/16T')
    fireEvent.click(screen.getByTestId('grid-snap'))
    expect(screen.getByTestId('grid-cell').dataset.snap).toBe('false')
    expect(screen.queryByTestId('grid-menu')).not.toBeNull()
  })
})

describe('The grid menu', () => {
  function menu(grid: FieldGrid = QUARTERS) {
    const onChange = vi.fn()
    const onClose = vi.fn()
    render(<GridMenu at={{ x: 10, y: 10 }} grid={grid} onChange={onChange} onClose={onClose} />)
    return { onChange, onClose }
  }
  const stepId = (step: string) => `grid-step-${step.replace(/[ /]/g, '-')}`

  it('has a cell for every step, bars then notes, with the grid\'s own lit', () => {
    menu({ step: '1/8', triplet: false, snap: true })
    const steps = GRID_STEPS.map((step) => screen.getByTestId(stepId(step)))
    expect(steps.map((cell) => cell.textContent)).toEqual(['8', '4', '2', '1', '1/2', '1/4', '1/8', '1/16', '1/32'])
    expect(steps.filter((cell) => cell.getAttribute('aria-checked') === 'true').map((cell) => cell.textContent)).toEqual(['1/8'])
    expect(infoOf(stepId('2 bars'))).toMatchObject({ title: 'Grid 2 bars', text: expect.stringContaining('a line every 2 bars') })
    expect(infoOf(stepId('1/16'))).toMatchObject({ title: 'Grid 1/16', text: expect.stringContaining('a line every sixteenth note') })
  })

  it('sets the step that is pressed and keeps the rest of the grid', () => {
    const grid: FieldGrid = { step: '1/4', triplet: true, snap: false }
    const { onChange, onClose } = menu(grid)
    fireEvent.click(screen.getByTestId(stepId('1/16')))
    expect(onChange).toHaveBeenLastCalledWith({ step: '1/16', triplet: true, snap: false })
    fireEvent.click(screen.getByTestId(stepId('2 bars')))
    expect(onChange).toHaveBeenLastCalledWith({ step: '2 bars', triplet: true, snap: false })
    fireEvent.click(screen.getByTestId(stepId('1 bar')))
    expect(onChange).toHaveBeenLastCalledWith({ step: '1 bar', triplet: true, snap: false })
    // The menu stays open for the next press.
    expect(onClose).not.toHaveBeenCalled()
  })

  it('steps the grid narrower and wider, and names the keys that do', () => {
    const { onChange } = menu({ step: '1/4', triplet: false, snap: true })
    expect(screen.getByTestId('grid-narrow').textContent).toBe(`Narrower ${shortcutLabel('grid.narrow')}`)
    expect(screen.getByTestId('grid-widen').textContent).toBe(`Wider ${shortcutLabel('grid.widen')}`)
    fireEvent.click(screen.getByTestId('grid-narrow'))
    expect(onChange).toHaveBeenLastCalledWith({ step: '1/8', triplet: false, snap: true })
    fireEvent.click(screen.getByTestId('grid-widen'))
    expect(onChange).toHaveBeenLastCalledWith({ step: '1/2', triplet: false, snap: true })
    expect(infoOf('grid-narrow')).toMatchObject({ title: 'Narrower grid', text: expect.stringMatching(/^Halves the step of the grid\.\nKey: /) })
    expect(infoOf('grid-widen')).toMatchObject({ title: 'Wider grid', text: expect.stringMatching(/^Doubles the step of the grid\.\nKey: /) })
  })

  it('goes from notes to bars and back as it is stepped', () => {
    const { onChange } = menu({ step: '1/2', triplet: false, snap: true })
    fireEvent.click(screen.getByTestId('grid-widen'))
    expect(onChange).toHaveBeenLastCalledWith({ step: '1 bar', triplet: false, snap: true })
    cleanup()
    const bar = menu({ step: '1 bar', triplet: false, snap: true })
    fireEvent.click(screen.getByTestId('grid-narrow'))
    expect(bar.onChange).toHaveBeenLastCalledWith({ step: '1/2', triplet: false, snap: true })
  })

  it('holds Narrower at the narrowest grid and Wider at the widest, and says why', () => {
    const narrowest = menu({ step: '1/32', triplet: false, snap: true })
    const narrow = screen.getByTestId<HTMLButtonElement>('grid-narrow')
    expect(narrow.disabled).toBe(true)
    expect(narrow.title).toBe('This is the narrowest grid.')
    expect(infoOf('grid-narrow')).toMatchObject({ title: 'Narrower grid', text: 'This is the narrowest grid.' })
    expect(screen.getByTestId<HTMLButtonElement>('grid-widen').disabled).toBe(false)
    fireEvent.click(narrow)
    expect(narrowest.onChange).not.toHaveBeenCalled()
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()

    const widest = menu({ step: '8 bars', triplet: false, snap: true })
    const widen = screen.getByTestId<HTMLButtonElement>('grid-widen')
    expect(widen.disabled).toBe(true)
    expect(widen.title).toBe('This is the widest grid.')
    expect(infoOf('grid-widen')).toMatchObject({ title: 'Wider grid', text: 'This is the widest grid.' })
    expect(screen.getByTestId<HTMLButtonElement>('grid-narrow').disabled).toBe(false)
    fireEvent.click(widen)
    expect(widest.onChange).not.toHaveBeenCalled()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('switches triplets and the snap, each lit while it is on', () => {
    const { onChange } = menu({ step: '1/8', triplet: false, snap: true })
    expect(screen.getByTestId('grid-triplet').getAttribute('aria-checked')).toBe('false')
    expect(screen.getByTestId('grid-snap').getAttribute('aria-checked')).toBe('true')
    fireEvent.click(screen.getByTestId('grid-triplet'))
    expect(onChange).toHaveBeenLastCalledWith({ step: '1/8', triplet: true, snap: true })
    fireEvent.click(screen.getByTestId('grid-snap'))
    expect(onChange).toHaveBeenLastCalledWith({ step: '1/8', triplet: false, snap: false })
    cleanup()

    const other = menu({ step: '1/8', triplet: true, snap: false })
    expect(screen.getByTestId('grid-triplet').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('grid-snap').getAttribute('aria-checked')).toBe('false')
    // The heading says the grid as it reads: a triplet's with its T.
    expect(screen.getByTestId('grid-menu-steps').textContent).toContain('1/8T')
    fireEvent.click(screen.getByTestId('grid-triplet'))
    expect(other.onChange).toHaveBeenLastCalledWith({ step: '1/8', triplet: false, snap: false })
    fireEvent.click(screen.getByTestId('grid-snap'))
    expect(other.onChange).toHaveBeenLastCalledWith({ step: '1/8', triplet: true, snap: true })
  })
})

describe('Tap and the click', () => {
  it('hands each press of Tap on, at the foot and in the settings', () => {
    const foot = cells()
    fireEvent.click(screen.getByTestId('tempo-tap'))
    fireEvent.click(screen.getByTestId('tempo-tap'))
    expect(foot.time.onTap).toHaveBeenCalledTimes(2)
    expect(foot.time.onTempoChange).not.toHaveBeenCalled()
    expect(infoOf('tempo-tap')).toMatchObject({ title: 'Tap tempo', text: expect.stringContaining('press it in time') })
    cleanup()
    const settings = rows()
    fireEvent.click(screen.getByTestId('settings-tempo-tap'))
    expect(settings.time.onTap).toHaveBeenCalledTimes(1)
  })

  it('switches the click on and off, lit while it is on', () => {
    const off = cells({ click: false })
    const cell = screen.getByTestId('click-cell')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(cell.className).not.toContain('al-cell--on')
    expect(infoOf('click-cell')).toMatchObject({ title: 'Click', text: clickInfo(false) })
    fireEvent.click(cell)
    expect(off.time.onClickChange).toHaveBeenLastCalledWith(true)
    cleanup()

    const on = cells({ click: true })
    expect(screen.getByTestId('click-cell').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('click-cell').className).toContain('al-cell--on')
    expect(infoOf('click-cell')?.text).toBe(clickInfo(true))
    fireEvent.click(screen.getByTestId('click-cell'))
    expect(on.time.onClickChange).toHaveBeenLastCalledWith(false)
    cleanup()

    // The same switch stands in the settings.
    const settings = rows({ click: true })
    expect(screen.getByTestId('settings-click').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('settings-click'))
    expect(settings.time.onClickChange).toHaveBeenLastCalledWith(false)
    // On or off, it says that it is only heard and is this browser's own.
    for (const state of [true, false]) {
      expect(clickInfo(state)).toContain('It is only heard')
      expect(clickInfo(state)).toContain('It is kept in this browser, not in the piece.')
    }
  })
})

describe('gridInfo', () => {
  it('says the step as a person does, and what the snap does', () => {
    expect(gridInfo({ step: '1/16', triplet: false, snap: true })).toContain('a line every sixteenth note,')
    expect(gridInfo({ step: '1/8', triplet: true, snap: true })).toContain('a line every eighth-note triplet,')
    expect(gridInfo({ step: '2 bars', triplet: false, snap: true })).toContain('a line every 2 bars,')
    // Bars are left whole: a triplet grid of them is said as bars.
    expect(gridInfo({ step: '1 bar', triplet: true, snap: true })).toContain('a line every 1 bar,')
    expect(gridInfo(QUARTERS)).toContain('lands on it')
    expect(gridInfo({ ...QUARTERS, snap: false })).toContain('The snap is off')
    expect(gridInfo(QUARTERS)).toContain('It is kept in this browser, not in the piece.')
  })
})

describe('The Time rows of the settings', () => {
  const radios = () => screen.getAllByRole('radio').map((radio) => [radio.textContent, radio.getAttribute('aria-checked')])
  const BY_TEMPO_ROWS = [
    'settings-tempo',
    'settings-signature',
    'settings-grid',
    'settings-grid-triplet',
    'settings-grid-snap',
    'settings-tempo-tap',
    'settings-click',
  ]

  it('read by time: the two ways with Time picked, no tempo, signature or grid, and a note that names the tempo', () => {
    rows({ by: 'time', bpm: 98.5 })
    expect(screen.getByRole('radiogroup', { name: 'How the piece is read' })).toBeTruthy()
    expect(radios()).toEqual([
      ['Time', 'true'],
      ['BPM', 'false'],
    ])
    expect(screen.getByTestId('time-base-time').className).toContain('al-panel__option--on')
    expect(screen.getByTestId('time-base-bpm').className).not.toContain('al-panel__option--on')
    for (const id of BY_TEMPO_ROWS) expect(screen.queryByTestId(id), id).toBeNull()
    const note = screen.getByTestId('time-note').textContent
    expect(note).toContain('In seconds, with no grid.')
    expect(note).toContain('The tempo underneath is 98.5 bpm')
    // How to set it all the same is a thing to look up.
    expect(infoOf('time-note')?.text).toContain('typed as "tempo 96"')
  })

  it('read by BPM: BPM picked, and the tempo, the signature and the grid each on a row', () => {
    rows({ by: 'bpm', bpm: 98.5, signature: { beats: 6, unit: 8 }, grid: { step: '1/8', triplet: true, snap: false } })
    expect(radios()).toEqual([
      ['Time', 'false'],
      ['BPM', 'true'],
    ])
    for (const id of BY_TEMPO_ROWS) expect(screen.queryByTestId(id), id).not.toBeNull()
    expect(screen.getByTestId<HTMLInputElement>('settings-tempo').value).toBe('98.5')
    expect(screen.getByTestId<HTMLSelectElement>('settings-signature').value).toBe('6/8')
    const grid = screen.getByTestId<HTMLSelectElement>('settings-grid')
    expect(grid.value).toBe('1/8')
    expect([...grid.options].map((option) => option.value)).toEqual([...GRID_STEPS])
    expect(screen.getByTestId('settings-grid-triplet').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('settings-grid-snap').getAttribute('aria-pressed')).toBe('false')
    const note = screen.getByTestId('time-note').textContent
    expect(note).toContain('Length is typed in bars.')
    expect(note).not.toContain('tempo underneath')
  })

  it('says where else the tempo and the grid are on this screen, and of no place where they are nowhere', () => {
    // A screen with a status bar: the group is at its foot.
    rows({ by: 'bpm', cellsAt: 'foot' })
    expect(screen.getByTestId('time-note').textContent).toBe(
      'The tempo, the signature, the grid and the click are at the foot of the page too. Length is typed in bars.',
    )
    expect(infoOf('time-base-bpm')?.text).toContain('the tempo, the time signature and the grid are at the foot of the page,')
    cleanup()

    // A screen too small for one: the group is in the top bar's menu, and nothing is said of a foot.
    rows({ by: 'bpm', cellsAt: 'menu' })
    expect(screen.getByTestId('time-note').textContent).toBe(
      'The tempo, the signature, the grid and the click are in the menu at the top of the page too, before Key. Length is typed in bars.',
    )
    expect(infoOf('time-base-bpm')?.text).toContain('the tempo, the time signature and the grid are in the menu at the top of the page,')
    expect(infoOf('time-base-bpm')?.text).not.toContain('foot')
    cleanup()

    // Focus mode, where the page has the group nowhere: the rows here are all there is.
    rows({ by: 'bpm' })
    expect(screen.getByTestId('time-note').textContent).toBe('Length is typed in bars.')
    expect(timeNote()).toBe('Length is typed in bars.')
    expect(infoOf('time-base-bpm')?.text).toContain('the tempo, the time signature and the grid are here in the settings,')
    cleanup()

    // The BPM choice is on the page of a piece read by time too, with no rows under it yet: it names the same places.
    rows({ by: 'time', cellsAt: 'menu' })
    expect(infoOf('time-base-bpm')?.text).toBe(timeBaseInfo('bpm', 'menu'))
    cleanup()
    rows({ by: 'time' })
    expect(infoOf('time-base-bpm')?.text).toContain('are here in the settings,')
  })

  it('says what each way of reading is', () => {
    rows({ by: 'time', cellsAt: 'foot' })
    expect(infoOf('time-base-time')).toEqual({ title: `${TIME_BASE_NAME.time} based`, text: timeBaseInfo('time') })
    expect(infoOf('time-base-bpm')).toEqual({ title: `${TIME_BASE_NAME.bpm} based`, text: timeBaseInfo('bpm', 'foot') })
    expect(TIME_BASE_NAME).toEqual({ time: 'Time', bpm: 'BPM' })
    expect(timeBaseInfo('time')).toContain('read in seconds')
    // Read by time the text names no place: it is the same on every screen.
    expect(timeBaseInfo('time', 'menu')).toBe(timeBaseInfo('time'))
    for (const at of ['foot', 'menu', undefined] as const) expect(timeBaseInfo('bpm', at)).toContain('read in bars and beats')
  })

  it('asks for the way that is pressed', () => {
    const { time } = rows({ by: 'time' })
    fireEvent.click(screen.getByTestId('time-base-bpm'))
    expect(time.onByChange).toHaveBeenLastCalledWith('bpm')
    cleanup()
    const byTempo = rows({ by: 'bpm' })
    fireEvent.click(screen.getByTestId('time-base-time'))
    expect(byTempo.time.onByChange).toHaveBeenCalledTimes(1)
    expect(byTempo.time.onByChange).toHaveBeenLastCalledWith('time')
  })

  it('sets the tempo as the field at the foot does: when it is finished, and by steps', () => {
    const { time } = rows()
    const field = screen.getByTestId<HTMLInputElement>('settings-tempo')
    field.focus()
    fireEvent.change(field, { target: { value: '12' } })
    fireEvent.change(field, { target: { value: '128' } })
    expect(time.onTempoChange).not.toHaveBeenCalled()
    fireEvent.keyDown(field, { key: 'Enter' })
    expect(time.onTempoChange).toHaveBeenCalledTimes(1)
    expect(time.onTempoChange).toHaveBeenCalledWith(128)
    fireEvent.keyDown(field, { key: 'ArrowUp', shiftKey: true })
    expect(time.onTempoChange).toHaveBeenLastCalledWith(130)
  })

  it('sets the signature, the step of the grid, triplets and the snap', () => {
    const { time } = rows({ grid: { step: '1/4', triplet: false, snap: true } })
    fireEvent.change(screen.getByTestId('settings-signature'), { target: { value: '3/4' } })
    expect(time.onSignatureChange).toHaveBeenLastCalledWith({ beats: 3, unit: 4 })
    fireEvent.change(screen.getByTestId('settings-grid'), { target: { value: '1/16' } })
    expect(time.onGridChange).toHaveBeenLastCalledWith({ step: '1/16', triplet: false, snap: true })
    fireEvent.click(screen.getByTestId('settings-grid-triplet'))
    expect(time.onGridChange).toHaveBeenLastCalledWith({ step: '1/4', triplet: true, snap: true })
    fireEvent.click(screen.getByTestId('settings-grid-snap'))
    expect(time.onGridChange).toHaveBeenLastCalledWith({ step: '1/4', triplet: false, snap: false })
    expect(time.onGridChange).toHaveBeenCalledTimes(3)
  })
})

describe('What the info view says of them', () => {
  it('has a sentence for every control of the status bar\'s group', () => {
    for (const over of [
      {},
      { bpm: 98.5, signature: { beats: 11, unit: 8 }, grid: { step: '1/8', triplet: true, snap: false }, click: true } as const,
    ]) {
      const { view } = cells(over)
      expect(screen.getByTestId('time-cells').getAttribute('role')).toBe('group')
      expect(undescribedControls(view.container)).toEqual([])
      cleanup()
    }
  })

  it('has a sentence for every cell of the grid\'s menu, opened from its cell', () => {
    for (const grid of [QUARTERS, { step: '1/32', triplet: true, snap: false }, { step: '8 bars', triplet: false, snap: true }] as const) {
      render(<GridCell grid={grid} onChange={vi.fn()} />)
      fireEvent.click(screen.getByTestId('grid-cell'))
      expect(screen.getByTestId('grid-menu').querySelectorAll('button')).toHaveLength(GRID_STEPS.length + 4)
      // The menu is put in the page, outside what was rendered: the whole page is asked.
      expect(undescribedControls(document.body), grid.step).toEqual([])
      cleanup()
    }
  })

  it('has a sentence for every row of the settings, read by time and read by BPM', () => {
    for (const by of ['time', 'bpm'] as const) {
      const { view } = rows({ by })
      expect(undescribedControls(view.container), by).toEqual([])
      cleanup()
    }
  })
})
