// @vitest-environment jsdom
//
// The note that offers to extend the loop for a sound laid whole that runs
// past its end: what it says, its two presses, and what the info view says of each.
// The whole page with a sound dropped on its field is in
// live-page-loop-offer.test.tsx; the sums are in pages/live/loop-offer.test.ts.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { extendLoopInfo, keepLoopInfo, loopOfferInfo, type LoopOffer } from '@/pages/live/loop-offer'
import { LoopOfferNote } from '@/pages/live/loop-offer-note'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

// Rain, 45 seconds long, dropped at the start of a piece of sixteen bars: twenty three hold it.
const OFFER: LoopOffer = { strokeId: 'a', soundId: 7, name: 'Rain', soundSec: 45, bars: 16, toBars: 23, cut: false }

function note(offer: LoopOffer | null = OFFER, byTempo = false) {
  const onAnswer = vi.fn<(extend: boolean) => void>()
  const view = render(<LoopOfferNote offer={offer} byTempo={byTempo} bpm={120} onAnswer={onAnswer} />)
  return { onAnswer, view }
}

const infoOf = (testId: string) => resolveInfo(screen.getByTestId(testId), document.body)

describe('The note that offers to extend the loop', () => {
  it('draws nothing while there is no offer', () => {
    const { view } = note(null)
    expect(view.container.innerHTML).toBe('')
  })

  it('says which sound runs past the end of the loop, and has the two answers as presses', () => {
    const { view } = note()
    const shown = screen.getByTestId('loop-offer')
    expect(shown.getAttribute('role')).toBe('status')
    expect(shown.dataset.stroke).toBe('a')
    expect(shown.textContent).toBe('Rain runs past the end of the loopExtend the loopKeep the loop')
    // The line is cut off where the bar is narrow: its title has it whole.
    expect(shown.querySelector('span')?.getAttribute('title')).toBe('Rain runs past the end of the loop')
    expect(screen.getByRole('button', { name: 'Extend the loop' }).dataset.bars).toBe('23')
    expect(screen.getByRole('button', { name: 'Keep the loop' })).toBeTruthy()
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('answers with the press: extend, or keep', () => {
    const { onAnswer } = note()
    fireEvent.click(screen.getByTestId('loop-offer-extend'))
    expect(onAnswer).toHaveBeenLastCalledWith(true)
    fireEvent.click(screen.getByTestId('loop-offer-keep'))
    expect(onAnswer).toHaveBeenLastCalledWith(false)
    expect(onAnswer).toHaveBeenCalledTimes(2)
  })

  it('says in the info view what each does, in seconds in a piece read by time', () => {
    note()
    expect(infoOf('loop-offer')).toEqual({ title: 'Cut at the end of the loop', text: loopOfferInfo(OFFER, false, 120) })
    expect(infoOf('loop-offer-extend')).toEqual({ title: 'Extend the loop', text: extendLoopInfo(OFFER, false, 120) })
    expect(infoOf('loop-offer-keep')).toEqual({ title: 'Keep the loop', text: keepLoopInfo(OFFER, false, 120) })
    expect(infoOf('loop-offer-extend')?.text).toContain('46 seconds')
    for (const id of ['loop-offer', 'loop-offer-extend', 'loop-offer-keep']) {
      expect(infoOf(id)?.text).not.toMatch(/\bbars?\b|\bbeats?\b/i)
    }
  })

  it('says bars in a piece read by tempo', () => {
    note(OFFER, true)
    expect(infoOf('loop-offer')?.text).toContain('the piece 16 bars')
    expect(infoOf('loop-offer-extend')?.text).toContain('23 bars')
    expect(infoOf('loop-offer-keep')?.text).toContain('Bars, in the row over the field')
  })

  it('is two rows tall under a finger, with its words on two lines, as the stations’ offer is over the field', () => {
    note()
    expect(screen.getByTestId('loop-offer').className).toContain('pointer-coarse:h-10!')
    expect(screen.getByTestId('loop-offer').querySelector('span')?.className).toContain('pointer-coarse:line-clamp-2')
  })
})
