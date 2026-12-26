import { describe, expect, it } from 'vitest'

import type { ParamSpec, Preset } from '@kieranklaassen/live-mix'
import { KIT_INSTRUMENTS, previewPhrase, type FactoryPresetCategory } from '@kieranklaassen/live-mix/dsp'

import { presetPhrase } from '@/audio/factory'

import {
  atDefaults,
  currentPreset,
  devicePresetPatch,
  isBassInstrument,
  presetIsOn,
  presetSlug,
  retiredPresets,
  stepPreset,
} from './instrument-presets'

const spec = (min: number, max: number, def: number): ParamSpec =>
  ({ id: 0, name: '', min, max, default: def, taper: 'linear', unit: '' }) as ParamSpec

const SPECS = { cutoff: spec(20, 20000, 1000), mix: spec(0, 1, 0.5), drive: spec(0, 1, 0) }
const preset = (name: string, params: Record<string, number>): Preset => ({
  name,
  deviceId: 'ember',
  deviceVersion: 1,
  params,
})
const WARM = preset('Warm pad', { cutoff: 750, mix: 0.3 })
const GLASS = preset('Glass pad', { cutoff: 6000, mix: 0.3 })
const DRY = preset('Dry', { mix: 0.3 })

describe('presetIsOn', () => {
  it('is on while every knob is where it puts it: the ones it names, and the rest where they start', () => {
    expect(presetIsOn(WARM, { cutoff: 750, mix: 0.3, drive: 0 }, SPECS)).toBe(true)
    expect(presetIsOn(WARM, { cutoff: 751, mix: 0.3, drive: 0 }, SPECS)).toBe(true)
    expect(presetIsOn(WARM, { cutoff: 900, mix: 0.3, drive: 0 }, SPECS)).toBe(false)
    // A knob the preset does not name has left it behind once it is turned.
    expect(presetIsOn(WARM, { cutoff: 750, mix: 0.3, drive: 0.9 }, SPECS)).toBe(false)
  })

  it('takes a value as the device keeps it: in single precision, and inside the knob’s range', () => {
    expect(presetIsOn(DRY, { cutoff: 1000, mix: Math.fround(0.3), drive: 0 }, SPECS)).toBe(true)
    expect(presetIsOn(preset('Open', { cutoff: 40000 }), { cutoff: 20000, mix: 0.5, drive: 0 }, SPECS)).toBe(true)
  })

  it('is never on for a preset that names no knob the device has', () => {
    expect(presetIsOn(preset('Old', { gone: 1 }), { cutoff: 1000, mix: 0.5, drive: 0 }, SPECS)).toBe(false)
  })

  it('does not take a name every object has for a knob, or for a value', () => {
    // `toString` is no knob of this device: a preset naming only that is not its preset.
    expect(presetIsOn(preset('Old', { toString: 1 }), { cutoff: 1000, mix: 0.5, drive: 0 }, SPECS)).toBe(false)
    // A knob that is called `constructor`, left alone by the preset, is where the device starts it.
    const specs = { ...SPECS, constructor: spec(0, 1, 0.25) }
    expect(presetIsOn(DRY, { cutoff: 1000, mix: 0.3, drive: 0, constructor: 0.25 }, specs)).toBe(true)
    expect(presetIsOn(DRY, { cutoff: 1000, mix: 0.3, drive: 0, constructor: 0.5 }, specs)).toBe(false)
  })

  it('is on for a preset that names nothing while every knob is where the device starts it', () => {
    // Three effects ship their starting sound as a named preset: it is that preset, not "Default".
    expect(presetIsOn(preset('As it starts', {}), { cutoff: 1000, mix: 0.5, drive: 0 }, SPECS)).toBe(true)
    expect(presetIsOn(preset('As it starts', {}), { cutoff: 1000, mix: 0.6, drive: 0 }, SPECS)).toBe(false)
  })
})

describe('currentPreset', () => {
  const presets = [DRY, WARM, GLASS]

  it('is the preset the knobs are on, and none once one has been turned', () => {
    expect(currentPreset(presets, { cutoff: 6000, mix: 0.3, drive: 0 }, SPECS)?.name).toBe('Glass pad')
    expect(currentPreset(presets, { cutoff: 6000, mix: 0.4, drive: 0 }, SPECS)).toBeNull()
  })

  it('of two that fit, takes the one picked last, else the one that names more knobs', () => {
    // The same sound written twice: once with the knob it leaves alone spelled out.
    const spelled = preset('Dry, spelled out', { cutoff: 1000, mix: 0.3 })
    const both = [DRY, spelled, GLASS]
    const values = { cutoff: 1000, mix: 0.3, drive: 0 }
    expect(currentPreset(both, values, SPECS)?.name).toBe('Dry, spelled out')
    expect(currentPreset(both, values, SPECS, 'Dry')?.name).toBe('Dry')
    // One that was picked and no longer fits does not count.
    expect(currentPreset(both, values, SPECS, 'Glass pad')?.name).toBe('Dry, spelled out')
  })
})

describe('retiredPresets', () => {
  it('names the preset a saved piece is on once that preset was retuned, apart from the listed ones', () => {
    const descriptor = {
      id: 'ember',
      version: 1,
      params: SPECS,
      presets: { 'Warm pad': WARM.params, Dimmed: { cutoff: 400, mix: 0.3 } },
      retiredPresets: { Dim: { cutoff: 900, mix: 0.3 } },
    }
    const retired = retiredPresets(descriptor)
    expect(retired).toEqual([preset('Dim', { cutoff: 900, mix: 0.3 })])
    const saved = { cutoff: 900, mix: 0.3, drive: 0 }
    expect(currentPreset([WARM], saved, SPECS)).toBeNull()
    expect(currentPreset(retired, saved, SPECS)?.name).toBe('Dim')
    expect(retiredPresets({ id: 'ember', version: 1, params: SPECS })).toEqual([])
    expect(retiredPresets(null)).toEqual([])
  })
})

describe('atDefaults', () => {
  it('tells a device no knob of which has been turned', () => {
    expect(atDefaults({ cutoff: 1000, mix: 0.5, drive: 0 }, SPECS)).toBe(true)
    expect(atDefaults({ cutoff: 1000, mix: 0.5, drive: 0.1 }, SPECS)).toBe(false)
  })
})

describe('stepPreset', () => {
  const presets = [DRY, WARM, GLASS]

  it('steps to the next and the one before, round the ends', () => {
    expect(stepPreset(presets, 'Dry', 1)?.name).toBe('Warm pad')
    expect(stepPreset(presets, 'Glass pad', 1)?.name).toBe('Dry')
    expect(stepPreset(presets, 'Dry', -1)?.name).toBe('Glass pad')
  })

  it('from no preset goes to the first, or back to the last', () => {
    expect(stepPreset(presets, null, 1)?.name).toBe('Dry')
    expect(stepPreset(presets, null, -1)?.name).toBe('Glass pad')
    expect(stepPreset([], null, 1)).toBeNull()
  })
})

describe('devicePresetPatch', () => {
  it('is the instrument on its preset with no effects, under an id of its own', () => {
    expect(devicePresetPatch({ id: 'ember', name: 'Ember' }, 'Warm pad')).toEqual({
      id: 'device-preset:ember:Warm pad',
      name: 'Ember · Warm pad',
      category: 'pad',
      description: '',
      instrument: { deviceId: 'ember', preset: 'Warm pad' },
      effects: [],
    })
  })

  it('plays a kit’s preset on a beat and not on the pad’s held chord: its keys are drums', () => {
    expect(KIT_INSTRUMENTS.length).toBeGreaterThan(0)
    for (const id of KIT_INSTRUMENTS) {
      expect(devicePresetPatch({ id, name: 'Kit' }, 'Tight'), id).toEqual({
        id: `device-preset:${id}:Tight`,
        name: 'Kit · Tight',
        category: 'drum',
        description: '',
        instrument: { deviceId: id, preset: 'Tight' },
        effects: [],
      })
    }
    // Every other instrument holds the pad’s chord, as it always did.
    for (const id of ['ember', 'mallets', 'sampler', 'a-kit-of-nobody']) {
      expect(devicePresetPatch({ id, name: 'Other' }, 'Tight').category, id).toBe('pad')
    }
  })

  it('plays a bass’s preset on the bass’s line: one voice gives only the top note of the pad’s chord', () => {
    // The instruments the bank files under Bass before any other group, whatever it files a few of their presets under.
    const basses = ['sub-bass', 'fm-bass', 'acid-bass', 'string-bass', 'ladder-bass']
    for (const id of basses) {
      expect(isBassInstrument(id), id).toBe(true)
      expect(devicePresetPatch({ id, name: 'Bass' }, 'Deep').category, id).toBe('bass')
    }
    // An instrument with a bass preset or two among its others is not one, nor is one the bank does not have.
    for (const id of ['ember', 'tine-piano', 'drum-kit', 'a-bass-of-nobody']) expect(isBassInstrument(id), id).toBe(false)
    // The bank has a phrase for the group, and it lies where a bass is played: under the pad's chord.
    const notes = (category: FactoryPresetCategory) => previewPhrase({ category }).notes.map((note) => note.note)
    expect(Math.max(...notes('bass'))).toBeLessThan(Math.min(...notes('pad')))
  })
})

describe('the phrase an instrument’s preset is heard on', () => {
  const phraseOf = (id: string) => presetPhrase(devicePresetPatch({ id, name: id }, 'Any')).notes

  it('joins its notes for a voice that slides from key to key, inside the range it is played in', () => {
    for (const [id, low, high] of [['solo-cello', 36, 60], ['solo-viola', 48, 76], ['solo-violin', 55, 84], ['double-bass', 28, 50], ['ribbon', 48, 76], ['fingertip', 48, 76]] as const) {
      const notes = phraseOf(id)
      expect(notes.length, id).toBeGreaterThan(2)
      notes.forEach((note, index) => {
        expect(note.note, id).toBeGreaterThanOrEqual(low)
        expect(note.note, id).toBeLessThanOrEqual(high)
        const next = notes[index + 1]
        if (next) expect(note.atSec + note.durSec, id).toBeGreaterThan(next.atSec)
      })
    }
    // A voice for bass lines plays one.
    expect(phraseOf('three-waves')).toEqual(previewPhrase({ category: 'bass' }).notes)
    expect(phraseOf('step-line')).toEqual(previewPhrase({ category: 'bass' }).notes)
  })

  it('plays a tuned drum on a few keys far apart, and not a kit’s twelve neighbours', () => {
    const keys = [...new Set(phraseOf('struck-filters').map((note) => note.note))].sort((a, b) => a - b)
    expect(keys[0]).toBe(36)
    keys.slice(1).forEach((key, index) => expect(key - keys[index]).toBeGreaterThanOrEqual(5))
  })
})

describe('presetSlug', () => {
  it('makes a name fit for an id', () => {
    expect(presetSlug('Warm pad')).toBe('warm-pad')
    expect(presetSlug('  5ths & Octaves! ')).toBe('5ths-octaves')
  })
})
