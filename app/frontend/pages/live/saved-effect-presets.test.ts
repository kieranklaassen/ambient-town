// The person's own presets of single effects: which names one can take, the
// name a save starts from, how one goes into a chain, and what becomes of one
// whose name its effect takes later.

import { describe, expect, it, vi } from 'vitest'

import type { PresetSource } from '@kieranklaassen/live-mix'

import { MadeLibrary, type MadeEffectPreset } from './made-library'
import {
  effectOnPreset,
  effectPresetNameFault,
  fittedEffectPreset,
  moveOffShippedNames,
  savedPresetNamed,
  savedPresetsOf,
  suggestedPresetName,
} from './saved-effect-presets'

const REPEAT: PresetSource = {
  presets: { Slap: { amount: 0.2 }, Dub: { amount: 0.8 } },
  // Shipped once and since retuned under another name; shipped under another name.
  retiredPresets: { 'Old dub': { amount: 0.7 } },
  formerPresets: { Slapback: 'Slap' },
}

const kept = (name: string, deviceId = 'repeat', amount = 0.33): MadeEffectPreset => ({
  name,
  deviceId,
  deviceVersion: 1,
  params: { amount },
})

describe('effectPresetNameFault', () => {
  it('takes a name of the person\'s own', () => {
    expect(effectPresetNameFault(REPEAT, 'Soft slap')).toBeNull()
    expect(effectPresetNameFault(REPEAT, '  Soft slap  ')).toBeNull()
    expect(effectPresetNameFault(REPEAT, 'Slap 2')).toBeNull()
    expect(effectPresetNameFault(REPEAT, 'x'.repeat(32))).toBeNull()
  })

  it('keeps every name the effect ships, shipped once or shipped under for the effect', () => {
    // A shipped preset name never changes what it loads: a saved one cannot stand in front of it.
    for (const [typed, own] of [
      ['Dub', 'Dub'],
      ['dub', 'Dub'],
      [' DUB ', 'Dub'],
      ['Old dub', 'Old dub'],
      ['slapback', 'Slapback'],
    ]) {
      expect(effectPresetNameFault(REPEAT, typed), typed).toBe(
        `"${own}" is one of this effect's own presets: pick another name.`,
      )
    }
  })

  it('reads a name as it is kept: one space where several were typed', () => {
    expect(effectPresetNameFault(REPEAT, 'old   dub')).toBe(`"Old dub" is one of this effect's own presets: pick another name.`)
    // Thirty-two letters once its spaces are one.
    expect(effectPresetNameFault(REPEAT, `${'x'.repeat(15)}    ${'y'.repeat(16)}`)).toBeNull()
  })

  it('wants a name, of a length a plate can show, that is not what the cell says with no preset on', () => {
    expect(effectPresetNameFault(REPEAT, '')).toBe('Give it a name.')
    expect(effectPresetNameFault(REPEAT, '   ')).toBe('Give it a name.')
    expect(effectPresetNameFault(REPEAT, 'x'.repeat(33))).toBe('A name has 32 letters at most.')
    expect(effectPresetNameFault(REPEAT, 'default')).toMatch(/no preset is on/)
    expect(effectPresetNameFault(REPEAT, 'No preset')).toMatch(/no preset is on/)
  })

  it('has only its own rules for an effect that is not known, or has no presets', () => {
    expect(effectPresetNameFault(null, 'Dub')).toBeNull()
    expect(effectPresetNameFault(undefined, '')).toBe('Give it a name.')
    expect(effectPresetNameFault({}, 'Dub')).toBeNull()
  })
})

describe('suggestedPresetName', () => {
  it('starts from the effect\'s name where the knobs are on no preset', () => {
    expect(suggestedPresetName(REPEAT, [], 'Repeat', null)).toBe('My Repeat')
    expect(suggestedPresetName(REPEAT, [kept('My Repeat')], 'Repeat', null)).toBe('My Repeat 2')
    expect(suggestedPresetName(REPEAT, [kept('my repeat'), kept('My Repeat 2')], 'Repeat', null)).toBe('My Repeat 3')
  })

  it('counts on from one of the effect\'s own, and keeps the name of one the person saved', () => {
    expect(suggestedPresetName(REPEAT, [], 'Repeat', 'Dub')).toBe('Dub 2')
    expect(suggestedPresetName(REPEAT, [kept('Dub 2')], 'Repeat', 'Dub')).toBe('Dub 3')
    expect(suggestedPresetName(REPEAT, [kept('Soft slap')], 'Repeat', 'Soft slap')).toBe('Soft slap')
  })

  it('stays within the length a name may have', () => {
    const long = suggestedPresetName(REPEAT, [], 'An effect with a very long name indeed', null)
    expect(long.length).toBeLessThanOrEqual(32)
    expect(effectPresetNameFault(REPEAT, long)).toBeNull()
    const longer = suggestedPresetName({ presets: { ['y'.repeat(32)]: {} } }, [], 'Repeat', 'y'.repeat(32))
    expect(longer).toBe(`${'y'.repeat(29)} 2`)
  })
})

describe('the saved presets of one effect', () => {
  const all = [kept('Soft slap'), kept('Wide', 'room', 0.5), kept('Long', 'repeat', 0.9)]

  it('are found by effect, in the order they were saved, and by name whatever its case', () => {
    expect(savedPresetsOf(all, 'repeat').map((preset) => preset.name)).toEqual(['Soft slap', 'Long'])
    expect(savedPresetsOf(all, 'fuzz')).toEqual([])
    expect(savedPresetNamed(all, 'repeat', 'soft SLAP')).toBe(all[0])
    expect(savedPresetNamed(all, 'room', 'Soft slap')).toBeUndefined()
  })

  it('go into a chain by their knob values, and the effect\'s own by name', () => {
    expect(effectOnPreset(all, 'repeat', null)).toEqual({ deviceId: 'repeat' })
    expect(effectOnPreset(all, 'repeat', 'Soft slap')).toEqual({ deviceId: 'repeat', params: { amount: 0.33 } })
    expect(effectOnPreset(all, 'repeat', 'Dub')).toEqual({ deviceId: 'repeat', preset: 'Dub' })
    // Its own copy of the values: the chain's device is not the library's entry.
    expect(effectOnPreset(all, 'repeat', 'Soft slap').params).not.toBe(all[0].params)
  })
})

describe('fittedEffectPreset', () => {
  // Repeat as it is today: it had a "tone" once, and has none now.
  const today = (deviceId: string) => (deviceId === 'repeat' ? { params: { amount: { min: 0, max: 1, default: 0.5 } } } : undefined)

  it('leaves out a knob the effect has no more, and keeps the rest where they stood', () => {
    const old: MadeEffectPreset = { name: 'Bright', deviceId: 'repeat', deviceVersion: 1, params: { amount: 0.7, tone: 0.9 } }
    expect(fittedEffectPreset(old, today)).toEqual({ ...old, params: { amount: 0.7 } })
    // What is stored is not changed by it.
    expect(old.params).toEqual({ amount: 0.7, tone: 0.9 })
  })

  it('is the preset itself where the effect has every knob it names', () => {
    const whole = kept('Soft slap')
    expect(fittedEffectPreset(whole, today)).toBe(whole)
  })

  it('leaves out a knob by a name every object answers to, which the effect does not have', () => {
    // Storage can hold anything: a "constructor" among the knobs is no knob of the effect's.
    const odd: MadeEffectPreset = {
      name: 'Odd',
      deviceId: 'repeat',
      deviceVersion: 1,
      params: { amount: 0.7, constructor: 5, toString: 1, hasOwnProperty: 2 },
    }
    expect(fittedEffectPreset(odd, today).params).toEqual({ amount: 0.7 })
  })

  it('leaves alone a preset of an effect that is not known, or names its own knobs as it goes', () => {
    const plugin = { ...kept('Wide', 'room'), params: { anything: 1 } }
    expect(fittedEffectPreset(plugin, today)).toBe(plugin)
    const open = (_deviceId: string) => ({ params: {}, dynamicParams: true })
    expect(fittedEffectPreset(plugin, open)).toBe(plugin)
  })

  it('fits to the app\'s own effects where it is told of no others', () => {
    const tape: MadeEffectPreset = { name: 'Mine', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.4, bogus: 5 } }
    expect(fittedEffectPreset(tape).params).toEqual({ mix: 0.4 })
  })
})

describe('moveOffShippedNames', () => {
  const describeEffect = (deviceId: string) => (deviceId === 'repeat' ? REPEAT : undefined)

  it('gives a saved preset whose name the effect took since a free name, with its settings', () => {
    const made = new MadeLibrary()
    // Saved when Repeat had no Dub of its own; and a "Dub 2" is taken already.
    made.saveEffectPreset(kept('Dub', 'repeat', 0.41))
    made.saveEffectPreset(kept('Dub 2', 'repeat', 0.42))
    made.saveEffectPreset(kept('Soft slap'))
    made.saveEffectPreset(kept('Dub', 'room', 0.5))
    moveOffShippedNames(made, describeEffect)
    expect(made.effectPresets('repeat').map((preset) => [preset.name, preset.params.amount])).toEqual([
      ['Dub 2', 0.42],
      ['Soft slap', 0.33],
      ['Dub 3', 0.41],
    ])
    // Dub is the effect's again, to load what the effect ships.
    expect(made.effectPreset('repeat', 'Dub')).toBeUndefined()
    // An effect that is not known keeps what it has.
    expect(made.effectPresets('room')).toEqual([kept('Dub', 'room', 0.5)])
  })

  it('tells of each one it moved, and leaves none of them as the one saved last', () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(kept('Dub', 'repeat', 0.41))
    made.saveEffectPreset(kept('Soft slap'))
    const moved = vi.fn()
    moveOffShippedNames(made, describeEffect, moved)
    expect(moved.mock.calls).toEqual([['repeat', 'Dub', 'Dub 2']])
    // No plate names a preset for having been saved when none was saved by hand.
    expect(made.lastEffectSaved).toBeNull()
  })

  it('changes nothing, and writes nothing, where no name is taken', () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(kept('Soft slap'))
    const before = made.snapshot
    moveOffShippedNames(made, describeEffect)
    expect(made.snapshot).toBe(before)
  })
})
