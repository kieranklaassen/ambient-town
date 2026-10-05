// @vitest-environment jsdom
// The page's one store of stars and recent picks while another tab of the app
// writes the same storage: what a list that is open shows, and what is kept.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, render, screen } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'

import {
  RECENT_STORAGE_KEY,
  STARRED_STORAGE_KEY,
  deviceKey,
  pickPrefs,
  presetKey,
  resetPickPrefs,
} from '@/pages/live/pick-prefs'
import { usePickPrefs } from '@/pages/live/use-pick-prefs'

function Probe() {
  const { starred, recent } = usePickPrefs()
  return (
    <>
      <p data-testid="starred">{[...starred].join(' | ')}</p>
      <p data-testid="recent">{recent.join(' | ')}</p>
    </>
  )
}

/** Another tab writes a key: the browser tells every other tab of it, and not the one that wrote. */
function otherTabWrites(key: string, list: readonly string[]) {
  window.localStorage.setItem(key, JSON.stringify(list))
  window.dispatchEvent(new StorageEvent('storage', { key }))
}

const kept = (key: string): string[] => JSON.parse(window.localStorage.getItem(key) ?? '[]') as string[]

beforeEach(() => {
  window.localStorage.clear()
  resetPickPrefs()
})

afterEach(cleanup)

describe('stars and recent picks with another tab open', () => {
  it('shows in an open list the star and the pick of the other tab, as they are made', () => {
    render(<Probe />)
    expect(screen.getByTestId('starred').textContent).toBe('')
    act(() => otherTabWrites(STARRED_STORAGE_KEY, [presetKey('tape-echo', 'Three heads')]))
    expect(screen.getByTestId('starred').textContent).toBe('preset:tape-echo:Three heads')
    act(() => otherTabWrites(RECENT_STORAGE_KEY, [deviceKey('chorus')]))
    expect(screen.getByTestId('recent').textContent).toBe('device:chorus')
    // Its own star goes in beside the other tab's.
    act(() => pickPrefs().setStarred(presetKey('tape-echo', 'Dub wash'), true))
    expect(kept(STARRED_STORAGE_KEY)).toEqual(['preset:tape-echo:Three heads', 'preset:tape-echo:Dub wash'])
  })

  it('hears of the other tab with no list open, and of everything being cleared', () => {
    const prefs = pickPrefs()
    otherTabWrites(STARRED_STORAGE_KEY, [deviceKey('chorus')])
    expect([...prefs.getSnapshot().starred]).toEqual(['device:chorus'])
    window.localStorage.clear()
    window.dispatchEvent(new StorageEvent('storage', { key: null }))
    expect(prefs.getSnapshot().starred.size).toBe(0)
  })

  it('keeps the star of the other tab where word of it never came', () => {
    const prefs = pickPrefs()
    prefs.setStarred(deviceKey('chorus'), true)
    window.localStorage.setItem(STARRED_STORAGE_KEY, JSON.stringify([deviceKey('chorus'), deviceKey('phaser')]))
    prefs.setStarred(deviceKey('flanger'), true)
    expect(kept(STARRED_STORAGE_KEY)).toEqual(['device:chorus', 'device:phaser', 'device:flanger'])
  })

  it('stops listening once the store is forgotten', () => {
    const former = pickPrefs()
    resetPickPrefs()
    otherTabWrites(STARRED_STORAGE_KEY, [deviceKey('chorus')])
    expect(former.getSnapshot().starred.size).toBe(0)
    expect([...pickPrefs().getSnapshot().starred]).toEqual(['device:chorus'])
  })
})
