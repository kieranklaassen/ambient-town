// @vitest-environment jsdom
//
// The glass in the Keys chain: a switch among what plays the Keys puts it there, with the choices it has
// in focus mode.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'
import GlassBlock from '@/pages/live/glass/glass-block'
import { GlassPrefsStore } from '@/pages/live/glass/glass-prefs'
import { GlassToggle } from '@/pages/live/glass/glass-toggle'
import type { GlassPlay } from '@/pages/live/glass/use-glass'

import { undescribedControls } from './info-coverage'

beforeEach(() => {
  vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(600)
  vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(250)
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
})
afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

function chain(over: Partial<GlassPlay> = {}) {
  const play: GlassPlay = {
    hands: { play: vi.fn(), cut: vi.fn() },
    prefs: new GlassPrefsStore(null),
    piece: { scale: DEFAULT_SCALE_LOCK, locked: false, kit: false },
    skin: null,
    latched: [],
    name: 'Sine',
    fingers: true,
    quiet: null,
    ...over,
  }
  const view = render(
    <>
      <GlassToggle prefs={play.prefs} testId="toggle" />
      <GlassBlock {...play} />
    </>,
  )
  return { ...view, play }
}

describe('the glass in the Keys chain', () => {
  it('is there where it is chosen, and the small keyboard is what the screen has by itself', () => {
    const { container, play } = chain()
    expect(screen.queryByTestId('device-glass')).toBeNull()
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(screen.getByTestId('toggle'))
    expect(play.prefs.get().playedOn).toBe('glass')
    expect(screen.getByTestId('device-glass').contains(screen.getByTestId('glass'))).toBe(true)
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(screen.getByTestId('toggle'))
    expect(screen.queryByTestId('device-glass')).toBeNull()
  })

  it('has the same choices as in focus mode, and says what an instrument without fingers does', () => {
    const prefs = new GlassPrefsStore(null)
    prefs.change({ playedOn: 'glass' })
    const { container, play } = chain({ prefs, fingers: false, quiet: 'Bells plays each note as it is struck: no bend, press or slide' })
    expect(screen.getByTestId('glass-rows').textContent).toContain('3')
    fireEvent.click(screen.getByTestId('glass-rows-down'))
    fireEvent.click(screen.getByTestId('glass-layout-semitones'))
    expect(play.prefs.get()).toMatchObject({ rows: 2, layout: 'semitones' })
    expect(screen.getByTestId('glass-quiet').textContent).toContain('as it is struck')
    expect(undescribedControls(container)).toEqual([])
  })
})
