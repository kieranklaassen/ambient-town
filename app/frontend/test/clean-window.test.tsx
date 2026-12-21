// @vitest-environment jsdom
//
// The Clean window: the wave with its loud parts ringed, a press that cuts
// one or marks one by hand, edges that drag, Join, Fade, Hear before and
// after, Keep and Close, and what each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import CleanWindow, { CLEAN_EDGE_STEP_SEC, type CleanTools } from '@/pages/live/clean-window'
import { CLEAN_KEY, DEFAULT_CLEAN, readClean, type CleanSound } from '@/pages/live/use-clean'
import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const sound: CleanSound = { soundId: 7, name: 'Rain on tin', durationSec: 10, wave: Float32Array.from([0, 0.5, 1, 0.5]) }
const found = { id: 1, fromSec: 2, toSec: 2.4, cut: false, found: true }
const cut = { id: 2, fromSec: 6, toSec: 6.5, cut: true, found: true }
const byHand = { id: 3, fromSec: 8, toSec: 8.25, cut: true, found: false }

function cleanTools(change: Partial<CleanTools> = {}): CleanTools {
  return {
    sound,
    parts: [found, cut, byHand],
    join: 'close',
    fade: 30,
    afterSec: 9.2,
    hearing: null,
    keeping: false,
    note: null,
    onToggle: vi.fn(),
    onEdges: vi.fn(),
    onAdd: vi.fn(),
    onJoinChange: vi.fn(),
    onFadeChange: vi.fn(),
    onHear: vi.fn(),
    onKeep: vi.fn(),
    onClose: vi.fn(),
    ...change,
  }
}

const show = (clean: CleanTools, enabled = true) => render(<CleanWindow enabled={enabled} clean={clean} />)
const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

/** The wave, laid out 1000 wide from the left edge: 100 px a second. */
function wave(): HTMLElement {
  const element = screen.getByTestId('clean-wave')
  element.getBoundingClientRect = () => ({ left: 0, top: 0, width: 1000, height: 140, right: 1000, bottom: 140, x: 0, y: 0, toJSON: () => ({}) })
  return element
}

describe('the Clean window', () => {
  it('is not there with no sound open', () => {
    const { container } = show(cleanTools({ sound: null }))
    expect(container.innerHTML).toBe('')
  })

  it('says what every control does, in each of its states', () => {
    for (const clean of [
      cleanTools(),
      cleanTools({ parts: [], afterSec: 10 }),
      cleanTools({ join: 'fill', hearing: 'before', keeping: true }),
      cleanTools({ hearing: 'after', note: 'Nothing is cut yet.' }),
    ]) {
      const { container, unmount } = show(clean)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = show(cleanTools(), false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('names the sound with its length in seconds, and reads what was found', () => {
    show(cleanTools())
    expect(screen.getByTestId('clean-title').textContent).toBe('Clean · Rain on tin · 10 s')
    expect(screen.getByTestId('clean-readout').textContent).toBe('2 found · 2 cut · 9.2 s after')
    expect(text('clean-readout')).toContain('2 sudden loud parts were found')
    expect(text('clean-window')).toContain('cannot tell a voice')
    expect(screen.getByTestId('clean-wave-path').getAttribute('d')).not.toBe('')
  })

  it('rings each part where it lies, and fills the ones that are cut', () => {
    show(cleanTools())
    const part = screen.getByTestId('clean-part-1')
    expect(part.style.left).toBe('20%')
    expect(Number.parseFloat(part.style.width)).toBeCloseTo(4)
    expect(part.getAttribute('data-cut')).toBe('false')
    expect(screen.getByTestId('clean-part-2').getAttribute('data-cut')).toBe('true')
    expect(screen.getByTestId('clean-part-3').getAttribute('data-found')).toBe('false')
    expect(screen.getByTestId('clean-ring-1').getAttribute('aria-pressed')).toBe('false')
    expect(text('clean-ring-1')).toContain('ringed, not cut')
    expect(text('clean-ring-2')).toContain('A press puts it back in')
    expect(text('clean-ring-3')).toContain('marked by hand')
  })

  it('cuts a part on a press on its ring, and marks one by hand on a press elsewhere', () => {
    const clean = cleanTools()
    show(clean)
    const element = wave()
    fireEvent.pointerDown(screen.getByTestId('clean-ring-1'), { button: 0, clientX: 210 })
    fireEvent.click(screen.getByTestId('clean-ring-1'))
    expect(clean.onToggle).toHaveBeenLastCalledWith(1)
    // The press on the ring was the ring's: nothing was marked under it.
    expect(clean.onAdd).not.toHaveBeenCalled()
    fireEvent.pointerDown(element, { button: 0, clientX: 450 })
    expect(clean.onAdd).toHaveBeenLastCalledWith(4.5)
    fireEvent.pointerDown(element, { button: 2, clientX: 450 })
    expect(clean.onAdd).toHaveBeenCalledTimes(1)
  })

  it('drags an edge of a part, and moves it with the arrow keys', () => {
    const clean = cleanTools()
    show(clean)
    wave()
    const from = screen.getByTestId('clean-edge-from-1')
    fireEvent.pointerDown(from, { button: 0, pointerId: 1, clientX: 200 })
    fireEvent.pointerMove(from, { pointerId: 1, clientX: 150 })
    expect(clean.onEdges).toHaveBeenLastCalledWith(1, 1.5, 2.4)
    // An edge does not cross the other one.
    fireEvent.pointerMove(from, { pointerId: 1, clientX: 900 })
    expect(clean.onEdges).toHaveBeenLastCalledWith(1, 2.4, 2.4)
    fireEvent.pointerUp(from, { pointerId: 1 })
    fireEvent.pointerMove(from, { pointerId: 1, clientX: 100 })
    expect(clean.onEdges).toHaveBeenCalledTimes(2)
    expect(clean.onAdd).not.toHaveBeenCalled()
    const to = screen.getByTestId('clean-edge-to-1')
    fireEvent.keyDown(to, { key: 'ArrowRight' })
    expect(clean.onEdges).toHaveBeenLastCalledWith(1, 2, 2.4 + CLEAN_EDGE_STEP_SEC)
    fireEvent.keyDown(to, { key: 'ArrowLeft' })
    expect(clean.onEdges).toHaveBeenLastCalledWith(1, 2, 2.4 - CLEAN_EDGE_STEP_SEC)
    expect(to.getAttribute('aria-valuetext')).toBe('2.4 s')
  })

  it('sets Join and Fade, within its range', () => {
    const clean = cleanTools()
    show(clean)
    fireEvent.change(screen.getByTestId('clean-join'), { target: { value: 'fill' } })
    expect(clean.onJoinChange).toHaveBeenLastCalledWith('fill')
    expect(text('clean-join')).toContain('shorter')
    fireEvent.change(screen.getByTestId('clean-fade'), { target: { value: '80' } })
    expect(clean.onFadeChange).toHaveBeenLastCalledWith(80)
    fireEvent.change(screen.getByTestId('clean-fade'), { target: { value: '9000' } })
    expect(clean.onFadeChange).toHaveBeenCalledTimes(1)
  })

  it('hears before and after, and shows which plays', () => {
    const clean = cleanTools()
    const first = show(clean)
    fireEvent.click(screen.getByTestId('clean-hear-before'))
    expect(clean.onHear).toHaveBeenLastCalledWith('before')
    fireEvent.click(screen.getByTestId('clean-hear-after'))
    expect(clean.onHear).toHaveBeenLastCalledWith('after')
    first.unmount()
    show(cleanTools({ hearing: 'after' }))
    expect(screen.getByTestId('clean-hear-after').textContent).toBe('Stop')
    expect(screen.getByTestId('clean-hear-after').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('clean-hear-before').textContent).toBe('Hear before')
  })

  it('keeps once something is cut, and says the sound itself stays as it is', () => {
    const clean = cleanTools()
    const first = show(clean)
    fireEvent.click(screen.getByTestId('clean-keep'))
    expect(clean.onKeep).toHaveBeenCalledTimes(1)
    expect(text('clean-keep')).toContain('stays as it is')
    first.unmount()
    show(cleanTools({ parts: [found] }))
    expect((screen.getByTestId('clean-keep') as HTMLButtonElement).disabled).toBe(true)
    expect(text('clean-keep')).toContain('Waits for a part to be cut')
  })

  it('closes on Close and on a press on the dimmed page, and zooms the wave', () => {
    const clean = cleanTools()
    show(clean)
    fireEvent.click(screen.getByTestId('clean-close'))
    fireEvent.mouseDown(screen.getByTestId('clean-backdrop'))
    expect(clean.onClose).toHaveBeenCalledTimes(2)
    fireEvent.mouseDown(screen.getByTestId('clean-window'))
    expect(clean.onClose).toHaveBeenCalledTimes(2)
    expect(screen.getByTestId('clean-wave').style.width).toBe('100%')
    fireEvent.click(screen.getByTestId('clean-zoom-4'))
    expect(screen.getByTestId('clean-wave').style.width).toBe('400%')
    expect(screen.getByTestId('clean-zoom-4').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('clean-zoom-1').getAttribute('aria-checked')).toBe('false')
  })

  it('shows why nothing was heard or kept where the readout is', () => {
    show(cleanTools({ note: 'Nothing is cut yet: press a ringed part.' }))
    expect(screen.getByTestId('clean-readout').textContent).toBe('Nothing is cut yet: press a ringed part.')
  })
})

describe('what Clean remembers', () => {
  it('reads Join and Fade from the browser, each held to what it may be', () => {
    const stored = (value: string) => readClean({ getItem: (key) => (key === CLEAN_KEY ? value : null) })
    expect(readClean(null)).toEqual(DEFAULT_CLEAN)
    expect(DEFAULT_CLEAN).toEqual({ join: 'close', fade: 30 })
    expect(stored('{"join":"fill","fade":9000}')).toEqual({ join: 'fill', fade: 500 })
    expect(stored('{"join":"melt","fade":"x"}')).toEqual(DEFAULT_CLEAN)
    expect(stored('not json')).toEqual(DEFAULT_CLEAN)
  })
})
