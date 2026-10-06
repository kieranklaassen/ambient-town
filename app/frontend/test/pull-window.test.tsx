// @vitest-environment jsdom
//
// Pull instrument's window: the wave with its notes and hits marked and
// named, a press on one, Keep all notes, Hits from, the name, Make
// instrument, and what each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import PullWindow, { type PullTools } from '@/pages/live/pull-window'
import type { PullMoment } from '@/pages/live/use-pull-instrument'
import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const moment = (id: number, key: number | null, change: Partial<PullMoment> = {}): PullMoment => ({ id, fromSec: id * 2 - 1.5, toSec: id * 2, key, cents: key === null ? 0 : -4, levelDb: -11.4, kept: false, landsOn: key, ...change })

const MOMENTS = [moment(1, 36), moment(2, 48, { kept: true }), moment(3, null), moment(4, null, { kept: true, landsOn: 24 })]

function pullTools(change: Partial<PullTools> = {}): PullTools {
  return {
    sound: { soundId: 7, name: 'Strings take', durationSec: 10, wave: new Float32Array(900) },
    moments: MOMENTS,
    hitsFrom: 24,
    armed: null,
    hearing: null,
    name: '',
    making: false,
    usedBytes: 1_258_291,
    budgetBytes: 64_000_000,
    note: null,
    onPress: vi.fn(),
    onKeepAll: vi.fn(),
    onHitsFromChange: vi.fn(),
    onNameChange: vi.fn(),
    onMake: vi.fn(),
    onClose: vi.fn(),
    ...change,
  }
}

const show = (pull: PullTools, enabled = true) => render(<div data-lm-theme="graphite"><PullWindow enabled={enabled} pull={pull} /></div>)
const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

describe('the Pull instrument window', () => {
  it('says what every control does, in each of its states', () => {
    for (const pull of [pullTools(), pullTools({ armed: 1, hearing: 1 }), pullTools({ armed: 2, making: true }), pullTools({ moments: [], usedBytes: 0 }), pullTools({ note: 'That moment does not fit.' })]) {
      const { container, unmount } = show(pull)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = show(pullTools(), false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('draws nothing with no sound open', () => {
    const { container } = show(pullTools({ sound: null }))
    expect(container.querySelector('[data-testid="pull-window"]')).toBeNull()
  })

  it('names the sound, and marks each note by its key and each hit as a hit, where it lies', () => {
    show(pullTools())
    expect(screen.getByTestId('pull-title').textContent).toBe('Pull instrument · Strings take · 10 s')
    expect(MOMENTS.map((one) => screen.getByTestId(`pull-moment-${one.id}`).textContent)).toEqual(['C2', 'C3', 'hit', 'C1'])
    const first = screen.getByTestId('pull-moment-1')
    expect(first.style.left).toBe('5%')
    expect(first.style.width).toBe('15%')
    expect(first.getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByTestId('pull-moment-2').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('pull-moment-4').getAttribute('data-lands-on')).toBe('24')
    expect(text('pull-moment-1')).toContain('C2, 4 cents flat, -11 dB')
    expect(text('pull-moment-1')).toContain('A press hears it; the next press keeps it.')
    expect(text('pull-moment-4')).toContain('lands on C1, at its own pitch whatever the key')
    expect(screen.getByTestId('pull-readout').textContent).toBe('2 notes · 2 hits · 2 kept · 1.2 of 61.0 MB')
  })

  it('hands a press on a moment over, and says what the next press does once it was heard', () => {
    const pull = pullTools({ armed: 1, hearing: 1 })
    show(pull)
    fireEvent.click(screen.getByTestId('pull-moment-1'))
    expect(pull.onPress).toHaveBeenCalledWith(1)
    expect(screen.getByTestId('pull-moment-1').getAttribute('data-armed')).toBe('true')
    expect(text('pull-moment-1')).toContain('It was just heard: this press keeps it.')
    expect(screen.getByTestId('pull-moment-1').getAttribute('aria-label')).toBe('C2, 0.5 s to 2 s: not kept; press again to keep it')
  })

  it('keeps all the notes or none, sets where hits start, and takes a name', () => {
    const pull = pullTools()
    show(pull)
    fireEvent.click(screen.getByTestId('pull-keep-all'))
    expect(pull.onKeepAll).toHaveBeenLastCalledWith(true)
    fireEvent.click(screen.getByTestId('pull-keep-none'))
    expect(pull.onKeepAll).toHaveBeenLastCalledWith(false)
    fireEvent.change(screen.getByTestId('pull-hits-from'), { target: { value: '36' } })
    expect(pull.onHitsFromChange).toHaveBeenCalledWith(36)
    expect(text('pull-hits-from')).toContain('C1 now')
    fireEvent.change(screen.getByTestId('pull-name'), { target: { value: 'Cello' } })
    expect(pull.onNameChange).toHaveBeenCalledWith('Cello')
  })

  it('makes the instrument only when something is kept', () => {
    const pull = pullTools()
    show(pull)
    fireEvent.click(screen.getByTestId('pull-make'))
    expect(pull.onMake).toHaveBeenCalledTimes(1)
    cleanup()
    show(pullTools({ moments: [moment(1, 36)], usedBytes: 0 }))
    expect((screen.getByTestId('pull-make') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('pull-keep-none') as HTMLButtonElement).disabled).toBe(true)
    expect(text('pull-make')).toContain('Waits for a moment to be kept')
  })

  it('shows why something was not done in place of the readout, and closes by its cell or the dimmed page', () => {
    const pull = pullTools({ note: 'That moment does not fit.' })
    show(pull)
    expect(screen.getByTestId('pull-readout').textContent).toBe('That moment does not fit.')
    fireEvent.click(screen.getByTestId('pull-close'))
    fireEvent.mouseDown(screen.getByTestId('pull-backdrop'))
    expect(pull.onClose).toHaveBeenCalledTimes(2)
    fireEvent.mouseDown(screen.getByTestId('pull-window'))
    expect(pull.onClose).toHaveBeenCalledTimes(2)
  })

  it('shows the wave wider at a zoom', () => {
    show(pullTools())
    fireEvent.click(screen.getByTestId('pull-zoom-4'))
    expect(screen.getByTestId('pull-wave').style.width).toBe('400%')
  })
})
