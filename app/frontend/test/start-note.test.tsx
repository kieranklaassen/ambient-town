// @vitest-environment jsdom
//
// The line on an empty field that says where the piece starts, with Another
// and Plain beside it (`pages/live/start-note.tsx`).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { findInfo } from '@kieranklaassen/live-mix/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { PieceStart } from '@/audio/piece-start'
import { StartNote, startInfo } from '@/pages/live/start-note'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const HALL: PieceStart = { space: 'hall', size: 0.8, key: { root: 4, scale: 'minor' }, seed: 4821 }
const HOSTED: PieceStart = {
  space: 'plugin',
  size: 0.5,
  key: { root: 9, scale: 'dorian' },
  seed: 77,
  plugin: { id: 'VST3-ValhallaVintageVerb-1', name: 'ValhallaVintageVerb', mixParam: 'p12' },
}

function note(start: PieceStart | null, pressable = true) {
  const onAnother = vi.fn()
  const onPlain = vi.fn()
  const view = render(<StartNote start={start} pressable={pressable} onAnother={onAnother} onPlain={onPlain} />)
  return { onAnother, onPlain, container: view.container }
}

const infoOf = (testId: string) => findInfo(screen.getByTestId(testId))?.entry

describe('StartNote', () => {
  it('says where the piece starts: its key, the size and name of its space, and its seed', () => {
    const { container } = note(HALL)
    expect(screen.getByTestId('start-line').textContent).toBe('Starts in E minor, a large Hall, seed 4821')
    expect(screen.getByTestId('start-note').dataset.space).toBe('hall')
    expect(screen.getByTestId('start-another').textContent).toBe('Another')
    expect(screen.getByTestId('start-plain').textContent).toBe('Plain')
    expect(undescribedControls(container)).toEqual([])
  })

  it('names a hosted reverb and how far it is mixed in', () => {
    note(HOSTED)
    expect(screen.getByTestId('start-line').textContent).toBe(
      'Starts in A dorian, ValhallaVintageVerb, mixed in at 28%, seed 77',
    )
    expect(screen.getByTestId('start-note').dataset.space).toBe('plugin')
  })

  it('draws another start on Another and goes back to a plain one on Plain', () => {
    const { onAnother, onPlain } = note(HALL)
    fireEvent.click(screen.getByTestId('start-another'))
    expect(onAnother).toHaveBeenCalledTimes(1)
    expect(onPlain).not.toHaveBeenCalled()
    fireEvent.click(screen.getByTestId('start-plain'))
    expect(onPlain).toHaveBeenCalledTimes(1)
    expect(onAnother).toHaveBeenCalledTimes(1)
  })

  it('keeps a press on a button from the field under it, which would move the playhead', () => {
    const onFieldDown = vi.fn()
    const onFieldClick = vi.fn()
    render(
      // eslint-disable-next-line jsx-a11y/no-static-element-interactions
      <div onPointerDown={onFieldDown} onClick={onFieldClick}>
        <StartNote start={HALL} pressable onAnother={() => {}} onPlain={() => {}} />
      </div>,
    )
    for (const testId of ['start-another', 'start-plain']) {
      fireEvent.pointerDown(screen.getByTestId(testId))
      fireEvent.click(screen.getByTestId(testId))
    }
    expect(onFieldDown).not.toHaveBeenCalled()
    expect(onFieldClick).not.toHaveBeenCalled()
  })

  it('on a plain start says so, and offers to draw one', () => {
    const { onAnother, container } = note(null)
    expect(screen.getByTestId('start-line').textContent).toBe('A plain start')
    expect(screen.getByTestId('start-note').dataset.space).toBe('plain')
    expect(screen.getByTestId('start-another').textContent).toBe('Draw a start')
    // There is nothing to go back to.
    expect(screen.queryByTestId('start-plain')).toBeNull()
    fireEvent.click(screen.getByTestId('start-another'))
    expect(onAnother).toHaveBeenCalledTimes(1)
    expect(undescribedControls(container)).toEqual([])
  })

  it('is only to be read with a brush in hand: no buttons, and nothing that takes the pointer', () => {
    const { container } = note(HALL, false)
    expect(screen.getByTestId('start-line').textContent).toBe('Starts in E minor, a large Hall, seed 4821')
    expect(screen.queryByTestId('start-another')).toBeNull()
    expect(screen.queryByTestId('start-plain')).toBeNull()
    expect(screen.getByTestId('start-note').className).not.toContain('pointer-events-auto')
    expect(undescribedControls(container)).toEqual([])
  })

  it('folds on a narrow field: the buttons go under a sentence that may break, and nothing is wider than the field', () => {
    // No layout in jsdom: the classes are what a phone gets (`start/phone.mjs` measures it in a browser).
    note(HOSTED)
    const box = screen.getByTestId('start-note')
    expect(box.className).toContain('flex-wrap')
    expect(box.className).toContain('max-w-full')
    const line = screen.getByTestId('start-line')
    expect(line.className).toContain('min-w-0')
    expect(line.className).not.toContain('whitespace-nowrap')
    // The two buttons stay together, in a row of their own, taller under a finger.
    const buttons = screen.getByTestId('start-another').parentElement
    expect(buttons).toBe(screen.getByTestId('start-plain').parentElement)
    expect(buttons).not.toBe(box)
    expect(buttons?.className).toContain('pointer-coarse:min-h-[30px]')
  })

  it('has its own words in the info view for the line and for each button', () => {
    note(HALL)
    expect(infoOf('start-line')).toEqual(startInfo(HALL))
    expect(infoOf('start-line')?.text).toContain('E minor, a large Hall, seed 4821')
    expect(infoOf('start-another')?.title).toBe('Another start')
    expect(infoOf('start-another')?.text).toContain('another key and another seed')
    expect(infoOf('start-another')?.text).toContain('Undo brings the last one back.')
    expect(infoOf('start-plain')?.title).toBe('Plain start')
    expect(infoOf('start-plain')?.text).toContain('The key and the seed stay.')
    cleanup()
    note(null)
    expect(infoOf('start-line')).toEqual(startInfo(null))
    expect(startInfo(null).text).toContain('plain start')
  })

  it('keeps what it says in the info view short enough to read at a glance', () => {
    for (const start of [HALL, HOSTED, null]) {
      expect(startInfo(start).text.length).toBeLessThanOrEqual(300)
    }
    note(HALL)
    for (const testId of ['start-another', 'start-plain']) {
      expect((infoOf(testId)?.text ?? '').length).toBeLessThanOrEqual(300)
    }
  })
})
