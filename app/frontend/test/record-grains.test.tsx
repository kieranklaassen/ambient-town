// @vitest-environment jsdom
//
// Grains in the Record panel: Open, the wave that is pressed and dragged, by
// pointer and by key, Hold, the three settings, Keep and Instrument, and what
// each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { GRAIN_KEY_STEP, type GrainsTools } from '@/pages/live/record-grains'
import RecordPanel from '@/pages/live/record-panel'
import { DEFAULT_GRAINS, GRAINS_KEY, GRAIN_RANGES, grainParams, readGrains, type GrainSound } from '@/pages/live/use-grains'
import { undescribedControls } from './info-coverage'
import { grainsTools, recordTools } from './record-tools'

afterEach(cleanup)

const panel = (grains: GrainsTools, enabled = true) =>
  render(<RecordPanel enabled={enabled} instrument="Glass Pad" record={recordTools('grains', { grains })} />)

const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''

const sound: GrainSound = { soundId: 7, name: 'Rain on tin', durationSec: 4, wave: Float32Array.from([0, 0.5, 1, 0.5]) }

/** The wave, laid out 200 wide from the left edge. */
function wave(): HTMLElement {
  const element = screen.getByTestId('grains-wave')
  element.getBoundingClientRect = () => ({ left: 0, top: 0, width: 200, height: 60, right: 200, bottom: 60, x: 0, y: 0, toJSON: () => ({}) })
  return element
}

describe('Grains in the Record panel', () => {
  it('says what every control does, in each of its states', () => {
    for (const grains of [
      grainsTools(),
      grainsTools({ openable: 'Rain on tin' }),
      grainsTools({ sound, openable: 'Rain on tin', sounding: true, hold: true, pitch: 67 }),
      grainsTools({ sound, busy: true, keeping: true, pitch: 53 }),
      grainsTools({ sound, scrub: true, sounding: true }),
      grainsTools({ scrub: true }),
      grainsTools({ note: 'No sound is open.' }),
    ]) {
      const { container, unmount } = panel(grains)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container } = panel(grainsTools(), false)
    expect(undescribedControls(container)).toEqual([])
    expect(text('grains-open')).toContain('audio engine')
  })

  it('opens what is in hand, and waits when nothing is', () => {
    const none = grainsTools()
    const first = panel(none)
    expect((screen.getByTestId('grains-open') as HTMLButtonElement).disabled).toBe(true)
    expect(text('grains-open')).toContain('Nothing is in hand')
    expect((screen.getByTestId('grains-instrument') as HTMLButtonElement).disabled).toBe(true)
    first.unmount()
    const grains = grainsTools({ openable: 'Rain on tin' })
    panel(grains)
    expect(text('grains-open')).toContain('Rain on tin')
    fireEvent.click(screen.getByTestId('grains-open'))
    expect(grains.onOpen).toHaveBeenCalledTimes(1)
    // Where there is no room for the whole line it ends in dots, and its title says all of it.
    const line = screen.getByTestId('grains-sound')
    expect(line.title).toBe('It would open Rain on tin')
    expect(line.textContent).toBe(line.title)
    expect(line.firstElementChild?.className).toContain('truncate')
  })

  it('names the open sound with its length in seconds, and draws its wave', () => {
    panel(grainsTools({ sound }))
    expect(screen.getByTestId('grains-sound').textContent).toContain('Rain on tin · 4 s')
    expect(screen.getByTestId('grains-wave-path').getAttribute('d')).toMatch(/^M12\.50 /)
  })

  it('plays from the spot the pointer presses, follows a drag, and lets go when it comes up', () => {
    const grains = grainsTools({ sound })
    panel(grains)
    const element = wave()
    fireEvent.pointerDown(element, { button: 0, pointerId: 1, clientX: 50 })
    expect(grains.onPress).toHaveBeenLastCalledWith(0.25)
    fireEvent.pointerMove(element, { pointerId: 1, clientX: 150 })
    expect(grains.onMove).toHaveBeenLastCalledWith(0.75)
    fireEvent.pointerMove(element, { pointerId: 1, clientX: 900 })
    expect(grains.onMove).toHaveBeenLastCalledWith(1)
    fireEvent.pointerUp(element, { pointerId: 1 })
    expect(grains.onRelease).toHaveBeenCalledTimes(1)
    // A pointer that only passes over moves nothing.
    fireEvent.pointerMove(element, { pointerId: 1, clientX: 20 })
    expect(grains.onMove).toHaveBeenCalledTimes(2)
  })

  it('does nothing on a press with no sound open, or with another button', () => {
    const empty = grainsTools()
    const first = panel(empty)
    fireEvent.pointerDown(wave(), { button: 0, pointerId: 1, clientX: 50 })
    expect(empty.onPress).not.toHaveBeenCalled()
    first.unmount()
    const grains = grainsTools({ sound })
    panel(grains)
    fireEvent.pointerDown(wave(), { button: 2, pointerId: 1, clientX: 50 })
    expect(grains.onPress).not.toHaveBeenCalled()
  })

  it('plays the spot from the keyboard: Space where it is, the arrows a step either side', () => {
    const grains = grainsTools({ sound, view: { read: () => ({ cloud: null, sec: 0, spot: 0.4 }) } })
    panel(grains)
    const element = wave()
    fireEvent.keyDown(element, { key: ' ' })
    fireEvent.keyDown(element, { key: ' ', repeat: true })
    expect(grains.onPress).toHaveBeenCalledTimes(1)
    expect(grains.onPress).toHaveBeenLastCalledWith(0.4)
    fireEvent.keyUp(element, { key: ' ' })
    expect(grains.onRelease).toHaveBeenCalledTimes(1)
    fireEvent.keyDown(element, { key: 'ArrowRight' })
    expect(grains.onPress).toHaveBeenLastCalledWith(0.4 + GRAIN_KEY_STEP)
    fireEvent.keyDown(element, { key: 'ArrowRight', repeat: true })
    expect(grains.onMove).toHaveBeenLastCalledWith(0.4 + GRAIN_KEY_STEP)
    fireEvent.keyUp(element, { key: 'ArrowRight' })
    expect(grains.onRelease).toHaveBeenCalledTimes(2)
  })

  it('lets go when the wave loses focus mid-press', () => {
    const grains = grainsTools({ sound })
    panel(grains)
    const element = wave()
    fireEvent.keyDown(element, { key: 'Enter' })
    fireEvent.blur(element)
    expect(grains.onRelease).toHaveBeenCalledTimes(1)
  })

  it('switches Hold, and says what it does either way', () => {
    const grains = grainsTools({ sound })
    const first = panel(grains)
    fireEvent.click(screen.getByTestId('grains-hold'))
    expect(grains.onHoldChange).toHaveBeenLastCalledWith(true)
    expect(text('grains-hold')).toContain('Off:')
    first.unmount()
    panel(grainsTools({ sound, hold: true }))
    expect(screen.getByTestId('grains-hold').getAttribute('aria-pressed')).toBe('true')
    expect(text('grains-hold')).toContain('On:')
  })

  it('switches Scrub, and with it on the wave and Keep say what a drag does', () => {
    const off = grainsTools({ sound })
    const first = panel(off)
    expect(screen.getByTestId('grains-scrub').getAttribute('aria-pressed')).toBe('false')
    expect(text('grains-scrub')).toContain('plays grains')
    fireEvent.click(screen.getByTestId('grains-scrub'))
    expect(off.onScrubChange).toHaveBeenLastCalledWith(true)
    first.unmount()
    const on = grainsTools({ sound, scrub: true })
    panel(on)
    expect(screen.getByTestId('grains-scrub').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('grains-wave').getAttribute('data-scrub')).toBe('true')
    expect(text('grains-wave')).toContain('heard under the hand')
    expect(text('grains-wave')).toContain('a finger')
    expect(text('grains-keep')).toContain('last drag')
    fireEvent.click(screen.getByTestId('grains-scrub'))
    expect(on.onScrubChange).toHaveBeenLastCalledWith(false)
    // The drag is the same press, move and release the grains have.
    const element = wave()
    fireEvent.pointerDown(element, { button: 0, pointerId: 1, clientX: 50 })
    fireEvent.pointerMove(element, { pointerId: 1, clientX: 150 })
    fireEvent.pointerUp(element, { pointerId: 1 })
    expect(on.onPress).toHaveBeenLastCalledWith(0.25)
    expect(on.onMove).toHaveBeenLastCalledWith(0.75)
    expect(on.onRelease).toHaveBeenCalledTimes(1)
  })

  it('sets Size, Spray and Density as they are typed, within their ranges', () => {
    const grains = grainsTools({ sound })
    panel(grains)
    fireEvent.change(screen.getByTestId('grains-size'), { target: { value: '400' } })
    expect(grains.onSet).toHaveBeenLastCalledWith('size', 400)
    fireEvent.change(screen.getByTestId('grains-spray'), { target: { value: '0.5' } })
    expect(grains.onSet).toHaveBeenLastCalledWith('spray', 0.5)
    fireEvent.change(screen.getByTestId('grains-density'), { target: { value: '12' } })
    expect(grains.onSet).toHaveBeenLastCalledWith('density', 12)
    fireEvent.change(screen.getByTestId('grains-density'), { target: { value: '99' } })
    expect(grains.onSet).toHaveBeenCalledTimes(3)
    expect(text('grains-size')).toContain('10 to 2000 ms')
  })

  it('keeps, makes the instrument, and shows the pitch the keys set', () => {
    const grains = grainsTools({ sound, pitch: 67 })
    panel(grains)
    fireEvent.click(screen.getByTestId('grains-keep'))
    expect(grains.onKeep).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('grains-instrument'))
    expect(grains.onInstrument).toHaveBeenCalledTimes(1)
    expect(screen.getByTestId('grains-pitch').textContent).toContain('G4')
    expect(text('grains-pitch')).toContain('7 semitones above')
  })

  it('draws the spot and the grains from what the cloud is set to', () => {
    const cloud = { spot: 0.5, sizeSec: 0.2, density: 4, spray: 0, durationSec: 4, speed: 1 }
    panel(grainsTools({ sound, sounding: true, view: { read: () => ({ cloud, sec: 1, spot: 0.5 }) } }))
    expect(screen.getByTestId('grains-spot').getAttribute('d')).toBe('M50.00 0V100')
    const drawn = ['grains-marks-faint', 'grains-marks-mid', 'grains-marks'].map((id) => screen.getByTestId(id).getAttribute('d') ?? '').join('')
    expect(drawn.match(/M/g)?.length).toBeGreaterThanOrEqual(3)
  })

  it('shows a note in place of the wave, and shuts it', () => {
    const grains = grainsTools({ note: 'No sound is open.' })
    panel(grains)
    expect(screen.getByTestId('grains-note').textContent).toContain('No sound is open.')
    fireEvent.click(screen.getByTestId('grains-note-close'))
    expect(grains.onNoteDismiss).toHaveBeenCalledTimes(1)
  })
})

describe('what Grains is set to', () => {
  it('reads what the browser kept, within the ranges, and falls back on what it ships with', () => {
    expect(readGrains(null)).toEqual(DEFAULT_GRAINS)
    expect(DEFAULT_GRAINS).toEqual({ size: 180, spray: 0.15, density: 8, hold: false, scrub: false })
    const stored = (value: string) => readGrains({ getItem: (key) => (key === GRAINS_KEY ? value : null) })
    expect(stored('{"size":5000,"spray":-1,"density":4,"hold":true}')).toEqual({ size: GRAIN_RANGES.size.max, spray: 0, density: 4, hold: true, scrub: false })
    expect(stored('{"scrub":true}')).toEqual({ ...DEFAULT_GRAINS, scrub: true })
    expect(stored('{"scrub":"yes"}')).toEqual(DEFAULT_GRAINS)
    expect(stored('not json')).toEqual(DEFAULT_GRAINS)
    expect(stored('{"size":"big"}')).toEqual(DEFAULT_GRAINS)
  })

  it('sets the device to stand still on the spot with the three settings', () => {
    const params = grainParams({ size: 300, spray: 0.4, density: 6 }, 0.25)
    expect(params).toMatchObject({ position: 0.25, scan: 0, size: 300, spray: 0.4, density: 6, reverse: 0, octaves: 0 })
    expect(grainParams(DEFAULT_GRAINS, 7).position).toBe(1)
  })
})
