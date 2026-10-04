// @vitest-environment jsdom
// What the page hands the lists of an effect's presets: the saved ones fitted
// to the effect as it is today, the one saved last, and a star that goes when
// its preset does.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, render } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'

import { MadeLibrary, type MadeEffectPreset } from '@/pages/live/made-library'
import { pickPrefs, presetKey, resetPickPrefs } from '@/pages/live/pick-prefs'
import { SavedEffectPresetsProvider, useSavedEffectPresets, type SavedEffectPresets } from '@/pages/live/saved-effect-presets'

const kept = (name: string, params: Record<string, number> = { amount: 0.3 }): MadeEffectPreset => ({
  name,
  deviceId: 'repeat',
  deviceVersion: 1,
  params,
})

// Repeat as it is today: one knob.
const today = (deviceId: string) =>
  deviceId === 'repeat' ? { params: { amount: { min: 0, max: 1, default: 0.5 } } } : undefined

let seen: SavedEffectPresets

function Probe() {
  seen = useSavedEffectPresets()
  return null
}

function show(made: MadeLibrary) {
  render(
    <SavedEffectPresetsProvider made={made} describe={today}>
      <Probe />
    </SavedEffectPresetsProvider>,
  )
}

beforeEach(() => {
  window.localStorage.clear()
  resetPickPrefs()
})

afterEach(cleanup)

describe('SavedEffectPresetsProvider', () => {
  it('lists each saved preset with the knobs its effect has today', () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(kept('Bright', { amount: 0.7, tone: 0.9 }))
    made.saveEffectPreset(kept('Plain'))
    show(made)
    expect(seen.all.map((preset) => [preset.name, preset.params])).toEqual([
      ['Bright', { amount: 0.7 }],
      ['Plain', { amount: 0.3 }],
    ])
    // The library keeps what was saved, knob for knob.
    expect(made.effectPreset('repeat', 'Bright')?.params).toEqual({ amount: 0.7, tone: 0.9 })
  })

  it('names the one saved last, by whoever saved it', () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(kept('Before the page'))
    made.lastEffectSaved = null
    show(made)
    expect(seen.last).toBeNull()
    act(() => seen.save(kept('By hand')))
    expect(seen.last?.name).toBe('By hand')
    // The agent's tool saves on the library itself.
    act(() => made.saveEffectPreset(kept('By the agent')))
    expect(seen.last?.name).toBe('By the agent')
  })

  it('takes the star and the recent pick of a preset that is deleted, and of no other', () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(kept('Mine'))
    made.saveEffectPreset(kept('Other'))
    const prefs = pickPrefs()
    prefs.setStarred(presetKey('repeat', 'Mine'), true)
    prefs.setStarred(presetKey('repeat', 'Other'), true)
    prefs.noteRecent(presetKey('repeat', 'Mine'))
    show(made)
    act(() => seen.remove('repeat', 'mine'))
    expect([...prefs.getSnapshot().starred]).toEqual(['preset:repeat:Other'])
    expect(prefs.getSnapshot().recent).toEqual([])
    // Saved again under the name, it starts without a star.
    act(() => seen.save(kept('Mine')))
    expect(prefs.getSnapshot().starred.has(presetKey('repeat', 'Mine'))).toBe(false)
  })

  it('keeps the star of a preset saved again under its name', () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(kept('Mine'))
    const prefs = pickPrefs()
    prefs.setStarred(presetKey('repeat', 'Mine'), true)
    show(made)
    act(() => seen.save(kept('Mine', { amount: 0.9 })))
    expect(prefs.getSnapshot().starred.has(presetKey('repeat', 'Mine'))).toBe(true)
  })

  it('lets a star go with a preset the agent or another tab deleted', () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(kept('Mine'))
    const prefs = pickPrefs()
    prefs.setStarred(presetKey('repeat', 'Mine'), true)
    show(made)
    act(() => void made.removeEffectPreset('repeat', 'Mine'))
    expect(prefs.getSnapshot().starred.size).toBe(0)
  })
})
