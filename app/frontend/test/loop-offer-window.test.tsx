// @vitest-environment jsdom
//
// The window that offers to extend the loop for a sound dropped on it that is
// longer: what it says, its two answers, the press on the dimmed page, and
// what the info view says of each. The whole page with a sound dropped on its
// field is in live-page-loop-offer.test.tsx; the sums are in
// pages/live/loop-offer.test.ts.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { extendLoopInfo, keepLoopInfo, loopOfferInfo, loopOfferQuestion, type LoopOffer } from '@/pages/live/loop-offer'
import { LoopOfferWindow } from '@/pages/live/loop-offer-window'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

// Rain, 45 seconds long, dropped at the start of a piece of sixteen bars: twenty three hold it.
const OFFER: LoopOffer = { strokeId: 'a', soundId: 7, name: 'Rain', soundSec: 45, bars: 16, toBars: 23, cut: false }

function shown(offer: LoopOffer | null = OFFER, byTempo = false) {
  const onAnswer = vi.fn<(extend: boolean) => void>()
  const view = render(<LoopOfferWindow offer={offer} byTempo={byTempo} bpm={120} onAnswer={onAnswer} />)
  return { onAnswer, view }
}

const infoOf = (testId: string) => resolveInfo(screen.getByTestId(testId), document.body)

describe('The window that offers to extend the loop', () => {
  it('draws nothing while there is no offer', () => {
    const { view } = shown(null)
    expect(view.container.innerHTML).toBe('')
  })

  it('is a window in the middle of a dimmed page that names the sound and says what extending comes to', () => {
    const { view } = shown()
    const backdrop = screen.getByTestId('loop-offer-backdrop')
    // Over the whole page, with the window in its middle, as Clean and the list of shortcuts are.
    for (const part of ['fixed', 'inset-0', 'z-50', 'items-center', 'justify-center', 'bg-al-chrome/70']) {
      expect(backdrop.className.split(' '), part).toContain(part)
    }
    const dialog = screen.getByRole('dialog', { name: 'Rain is longer than the loop' })
    expect(dialog).toBe(screen.getByTestId('loop-offer'))
    expect(backdrop.contains(dialog)).toBe(true)
    expect(dialog.getAttribute('aria-modal')).toBe('true')
    expect(dialog.dataset.stroke).toBe('a')
    expect(screen.getByTestId('loop-offer-says').textContent).toBe(loopOfferQuestion(OFFER, false, 120))
    expect(dialog.getAttribute('aria-describedby')).toBe(screen.getByTestId('loop-offer-says').id)
    expect(screen.getByTestId('loop-offer-says').textContent).toContain('Extend the loop makes the piece 46 seconds')
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('has Extend the loop as the lit answer, the one Enter gives, with Keep the loop beside it', () => {
    const { onAnswer } = shown()
    const extend = screen.getByRole('button', { name: 'Extend the loop' })
    const keep = screen.getByRole('button', { name: 'Keep the loop' })
    expect(extend.dataset.bars).toBe('23')
    expect(extend.className.split(' ')).toContain('al-panel__action--main')
    expect(keep.className.split(' ')).not.toContain('al-panel__action--main')
    // The keyboard is on the window, not on an answer: a space typed as it opens presses nothing, and Enter extends.
    const dialog = screen.getByTestId('loop-offer')
    expect(document.activeElement).toBe(dialog)
    fireEvent.keyDown(dialog, { key: ' ' })
    expect(onAnswer).not.toHaveBeenCalled()
    fireEvent.keyDown(dialog, { key: 'Enter' })
    expect(onAnswer.mock.calls).toEqual([[true]])
    // Enter on an answer is that answer's own press, and not a second one of the lit answer.
    fireEvent.keyDown(keep, { key: 'Enter' })
    expect(onAnswer).toHaveBeenCalledTimes(1)
    // The answers are a panel's foot, which the sheet makes 28 px tall under a pointer and 40 under a finger.
    expect(extend.parentElement!.className.split(' ')).toContain('al-panel__foot')
    expect(keep.parentElement).toBe(extend.parentElement)
  })

  it('gives the focus back where it was when it closes', () => {
    const row = document.createElement('button')
    document.body.append(row)
    row.focus()
    const { view } = shown()
    expect(document.activeElement).toBe(screen.getByTestId('loop-offer'))
    view.rerender(<LoopOfferWindow offer={null} byTempo={false} bpm={120} onAnswer={() => {}} />)
    expect(document.activeElement).toBe(row)
    row.remove()
  })

  it('answers with the press: extend, or keep', () => {
    const { onAnswer } = shown()
    fireEvent.click(screen.getByTestId('loop-offer-extend'))
    expect(onAnswer).toHaveBeenLastCalledWith(true)
    fireEvent.click(screen.getByTestId('loop-offer-keep'))
    expect(onAnswer).toHaveBeenLastCalledWith(false)
    expect(onAnswer).toHaveBeenCalledTimes(2)
  })

  it('keeps the loop on a press on the dimmed page, and not on a press in the window', () => {
    const { onAnswer } = shown()
    const backdrop = screen.getByTestId('loop-offer-backdrop')
    fireEvent.pointerDown(screen.getByTestId('loop-offer-says'))
    fireEvent.click(screen.getByTestId('loop-offer-says'))
    expect(onAnswer).not.toHaveBeenCalled()
    fireEvent.pointerDown(backdrop)
    fireEvent.click(backdrop)
    expect(onAnswer.mock.calls).toEqual([[false]])
  })

  it('does not take the click that follows the tap that laid the sound for an answer', () => {
    const { onAnswer } = shown()
    const backdrop = screen.getByTestId('loop-offer-backdrop')
    // The press came down on the field, before the page was dimmed: only its click lands here.
    fireEvent.click(backdrop)
    expect(onAnswer).not.toHaveBeenCalled()
    // A press that came down in the window and was let go outside it answers nothing either.
    fireEvent.pointerDown(screen.getByTestId('loop-offer-says'))
    fireEvent.click(backdrop)
    expect(onAnswer).not.toHaveBeenCalled()
  })

  it('does not let a key held since before it opened answer', () => {
    const { onAnswer } = shown()
    // Return in the browser lays the sound: held on, it repeats, and its repeats are no answer.
    fireEvent.keyDown(screen.getByTestId('loop-offer'), { key: 'Enter', repeat: true })
    expect(onAnswer).not.toHaveBeenCalled()
    // Nor a press on an answer the keyboard has been moved to.
    expect(fireEvent.keyDown(screen.getByTestId('loop-offer-extend'), { key: 'Enter', repeat: true })).toBe(false)
    expect(fireEvent.keyDown(screen.getByTestId('loop-offer-extend'), { key: 'Enter' })).toBe(true)
  })

  it('says in the info view what each does, in seconds in a piece read by time', () => {
    shown()
    expect(infoOf('loop-offer')).toEqual({ title: 'Longer than the loop', text: loopOfferInfo(OFFER, false, 120) })
    expect(infoOf('loop-offer-extend')?.title).toBe('Extend the loop')
    expect(infoOf('loop-offer-extend')?.text).toContain(extendLoopInfo(OFFER, false, 120))
    expect(infoOf('loop-offer-extend')?.text).toContain('Enter')
    expect(infoOf('loop-offer-keep')?.title).toBe('Keep the loop')
    expect(infoOf('loop-offer-keep')?.text).toContain(keepLoopInfo(OFFER, false, 120))
    expect(infoOf('loop-offer-keep')?.text).toContain('Esc')
    expect(infoOf('loop-offer-backdrop')?.text).toContain('A press here is Keep the loop')
    expect(infoOf('loop-offer-extend')?.text).toContain('46 seconds')
    for (const id of ['loop-offer', 'loop-offer-extend', 'loop-offer-keep']) {
      expect(infoOf(id)?.text).not.toMatch(/\bbars?\b|\bbeats?\b/i)
    }
  })

  it('says bars in a piece read by tempo', () => {
    shown(OFFER, true)
    expect(screen.getByTestId('loop-offer-says').textContent).toContain('the piece is 16 bars')
    expect(screen.getByTestId('loop-offer-says').textContent).toContain('Extend the loop makes the piece 23 bars')
    expect(infoOf('loop-offer')?.text).toContain('the piece 16 bars')
    expect(infoOf('loop-offer-extend')?.text).toContain('23 bars')
    expect(infoOf('loop-offer-keep')?.text).toContain('Bars, in the row over the field')
  })
})
