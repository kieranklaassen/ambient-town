// Where the instruments and the factory sounds are filed, held to the bank
// itself: every instrument has a family, the kits are drums and the basses
// are basses, and every sound played on a kit or a bass is in the group that
// says so and nowhere else.

import { describe, expect, it } from 'vitest'

import { FACTORY_PRESET_CATEGORIES, KIT_INSTRUMENTS, isKitInstrument, STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import { PRESETS } from './factory'
import { FACTORY_SAMPLES, variantSampleId } from './factory-sounds'
import { FILED_BY_HAND, INSTRUMENT_FAMILIES, INSTRUMENT_FAMILY_NAMES, SOUND_FAMILIES, SOUND_FAMILY_INFO, SOUND_FAMILY_NAMES, familyAnswers, familyOfSound, instrumentFamily, instrumentFamilyNamed, soundFamily, soundFamilyNamed } from './families'

const STOCK_INSTRUMENTS = STOCK_WASM_DEVICES.filter((device) => device.category === 'instrument').map((device) => device.id)
const presetsById = new Map(PRESETS.map((preset) => [preset.id, preset]))
const playedOn = (patch: (typeof FACTORY_SAMPLES)[number]['sound']['patch']) =>
  (typeof patch === 'string' ? presetsById.get(patch) : patch)?.instrument?.deviceId

describe('instrumentFamily', () => {
  it('has a family for every instrument the library ships and for the sine core, one of the bank’s groups', () => {
    const groups = FACTORY_PRESET_CATEGORIES.map((category) => category.id)
    expect(INSTRUMENT_FAMILIES.map((family) => family.id)).toEqual(groups)
    for (const id of [BUILT_IN_INSTRUMENT, ...STOCK_INSTRUMENTS]) {
      expect(groups, id).toContain(instrumentFamily(id)?.id)
    }
  })

  it('files an instrument where most of its presets are, but for the few it files by what they are', () => {
    for (const id of STOCK_INSTRUMENTS) {
      if (FILED_BY_HAND[id]) continue
      const family = instrumentFamily(id)!
      const own = PRESETS.filter((preset) => preset.instrument.deviceId === id)
      const inFamily = own.filter((preset) => preset.category === family.id).length
      for (const { id: other } of FACTORY_PRESET_CATEGORIES) {
        expect(inFamily, `${id}: ${family.id} against ${other}`).toBeGreaterThanOrEqual(own.filter((preset) => preset.category === other).length)
      }
    }
  })

  it('files by hand only instruments the library ships, each in a group of the bank', () => {
    expect(Object.keys(FILED_BY_HAND).sort()).toEqual(['double-bass', 'solo-cello', 'solo-viola', 'solo-violin', 'string-section', 'three-waves', 'two-gates'])
    for (const [id, family] of Object.entries(FILED_BY_HAND)) {
      expect(STOCK_INSTRUMENTS, id).toContain(id)
      expect(instrumentFamily(id)?.id, id).toBe(family)
    }
    // A bowed string is with the strings, and a voice for bass lines and leads with the basses.
    for (const id of ['solo-cello', 'solo-viola', 'solo-violin', 'string-section']) expect(instrumentFamily(id), id).toMatchObject({ label: 'Strings' })
    expect(instrumentFamily('double-bass')).toMatchObject({ label: 'Bass' })
    expect(instrumentFamily('three-waves')).toMatchObject({ label: 'Bass' })
    expect(instrumentFamily('two-gates')).toMatchObject({ label: 'Plucked' })
  })

  it('has every kit under Drums, and the instruments named for a bass under Bass', () => {
    expect(KIT_INSTRUMENTS.length).toBeGreaterThan(0)
    for (const id of KIT_INSTRUMENTS) expect(instrumentFamily(id), id).toMatchObject({ id: 'drum', label: 'Drums' })
    const basses = STOCK_INSTRUMENTS.filter((id) => id.endsWith('-bass'))
    expect(basses.length).toBeGreaterThan(0)
    for (const id of basses) expect(instrumentFamily(id), id).toMatchObject({ id: 'bass', label: 'Bass' })
    // The drums are the kits, and the one instrument whose keys are one drum at every pitch: it is a drum
    // to whoever looks for one, and no kit, so its keys are tuned and held to the scale as any other's are.
    expect(isKitInstrument('struck-filters')).toBe(false)
    expect(STOCK_INSTRUMENTS.filter((id) => instrumentFamily(id)?.id === 'drum').sort()).toEqual([...KIT_INSTRUMENTS, 'struck-filters'].sort())
  })

  it('has none for an instrument the bank has no preset of', () => {
    expect(instrumentFamily('native:some-plug-in')).toBeUndefined()
    expect(instrumentFamily('tape-echo')).toBeUndefined()
  })
})

describe('a family by any name it is asked for', () => {
  it('takes an instrument family by its id and by what its group is called', () => {
    for (const family of INSTRUMENT_FAMILIES) {
      expect(instrumentFamilyNamed(family.id), family.id).toBe(family)
      expect(instrumentFamilyNamed(family.label), family.label).toBe(family)
      expect(instrumentFamilyNamed(family.label.toLowerCase()), family.label).toBe(family)
    }
    // The kits' family is "drum" by its id and "Drums" on its group: both are asked for.
    expect(instrumentFamilyNamed('drum')?.id).toBe('drum')
    expect(instrumentFamilyNamed('drums')?.id).toBe('drum')
    expect(instrumentFamilyNamed(' Drums ')?.id).toBe('drum')
    expect(instrumentFamilyNamed('beat')).toBeUndefined()
    expect(instrumentFamilyNamed('')).toBeUndefined()
    // Each name once, every id among them, and each finds a family.
    expect(new Set(INSTRUMENT_FAMILY_NAMES).size).toBe(INSTRUMENT_FAMILY_NAMES.length)
    for (const family of INSTRUMENT_FAMILIES) expect(INSTRUMENT_FAMILY_NAMES).toContain(family.id)
    expect(INSTRUMENT_FAMILY_NAMES).toContain('drums')
    for (const name of INSTRUMENT_FAMILY_NAMES) expect(instrumentFamilyNamed(name), name).toBeDefined()
  })

  it('takes the drum loops by drum as well as by drums, and no other family by another name', () => {
    expect(SOUND_FAMILY_NAMES).toEqual(['bass', 'drums', 'drum', 'glitch'])
    for (const family of SOUND_FAMILIES) expect(soundFamilyNamed(family), family).toBe(family)
    expect(soundFamilyNamed('drum')).toBe('drums')
    expect(soundFamilyNamed('Drums')).toBe('drums')
    expect(soundFamilyNamed('strings')).toBeUndefined()
    expect(soundFamilyNamed('kit')).toBeUndefined()
    for (const name of SOUND_FAMILY_NAMES) expect(soundFamilyNamed(name), name).toBeDefined()
  })
})

describe('familyAnswers', () => {
  const drums = instrumentFamily('drum-kit')
  const keys = instrumentFamily('felt-piano')

  it('finds the drums by drums, drum, beat and percussion, from three letters on', () => {
    for (const typed of ['drums', 'drum', 'dru', 'beat', 'beats', 'percussion', 'rhythm', 'kit']) {
      expect(familyAnswers(drums, [typed]), typed).toBe(true)
      expect(familyAnswers(keys, [typed]), typed).toBe(false)
    }
    expect(familyAnswers(keys, ['piano'])).toBe(true)
    expect(familyAnswers(keys, ['keys'])).toBe(true)
  })

  it('leaves one or two letters to the names, and wants every word typed', () => {
    expect(familyAnswers(drums, ['dr'])).toBe(false)
    expect(familyAnswers(drums, ['b'])).toBe(false)
    expect(familyAnswers(drums, [])).toBe(false)
    expect(familyAnswers(drums, ['drum', 'soft'])).toBe(false)
    expect(familyAnswers(undefined, ['drums'])).toBe(false)
  })
})

describe('soundFamily', () => {
  const families = new Map(FACTORY_SAMPLES.map((sample) => [sample, soundFamily(sample.id)]))
  const of = (family: string) => FACTORY_SAMPLES.filter((sample) => families.get(sample) === family)

  it('files every sound played on a kit under Drums or Glitch, by the kit, and no other sound there', () => {
    const onKit = FACTORY_SAMPLES.filter((sample) => sample.sound.kit)
    expect(onKit.length).toBeGreaterThan(0)
    expect([...of('drums'), ...of('glitch')].sort((a, b) => a.id - b.id)).toEqual(onKit)
    expect(of('drums').length).toBeGreaterThan(0)
    expect(of('glitch').length).toBeGreaterThan(0)
    // Drums is every kit but the one whose keys are faults: the Drum Kit and the Club Kit, each with sounds there.
    const drumKits = KIT_INSTRUMENTS.filter((id) => id !== 'glitch-kit')
    expect([...drumKits].sort()).toEqual(['club-kit', 'drum-kit'])
    for (const sample of of('drums')) expect(drumKits, sample.name).toContain(playedOn(sample.sound.patch))
    for (const kit of drumKits) expect(of('drums').some((sample) => playedOn(sample.sound.patch) === kit), kit).toBe(true)
    for (const sample of of('glitch')) expect(playedOn(sample.sound.patch), sample.name).toBe('glitch-kit')
  })

  it('files under Drums what a kit plays once as it files its loops: a fill, which keeps time and ends, and a single hit', () => {
    const drums = of('drums')
    const fills = drums.filter((sample) => sample.sound.bpm !== undefined && sample.sound.loopCrossfadeSec === undefined)
    const hits = drums.filter((sample) => sample.sound.bpm === undefined)
    expect(fills.length).toBeGreaterThan(0)
    expect(hits.length).toBeGreaterThan(0)
    for (const sample of fills) expect(sample.sound.kind, sample.name).toBe('beat')
    for (const sample of hits) expect(sample.sound.kind, sample.name).toBe('oneshot')
    // What the group's header says of itself names both kits, and that not everything in it is a loop.
    expect(SOUND_FAMILY_INFO.drums).toContain('Drum Kit')
    expect(SOUND_FAMILY_INFO.drums).toContain('Club Kit')
    expect(SOUND_FAMILY_INFO.drums).toContain('fills')
    expect(SOUND_FAMILY_INFO.drums).not.toContain('Each keeps time')
    for (const text of Object.values(SOUND_FAMILY_INFO)) expect(text.length, text).toBeLessThanOrEqual(300)
  })

  it('files under Bass what a bass plays in the bass, and not a low sound of another instrument', () => {
    const bass = of('bass')
    expect(bass.length).toBeGreaterThan(0)
    for (const sample of bass) {
      expect(instrumentFamily(playedOn(sample.sound.patch)!)?.id, sample.name).toBe('bass')
      expect(Math.max(...sample.sound.phrase.notes.map((note) => note.note)), sample.name).toBeLessThanOrEqual(52)
    }
    // Every sound of an instrument that is only ever a bass is one.
    for (const sample of FACTORY_SAMPLES) {
      const on = playedOn(sample.sound.patch)
      if (on?.endsWith('-bass') && on !== 'ladder-bass') expect(families.get(sample), sample.name).toBe('bass')
    }
    // A drone as low as a bass on an instrument that is no bass is a drone.
    const low = FACTORY_SAMPLES.filter(
      (sample) =>
        sample.sound.kind === 'drone' &&
        sample.sound.phrase.notes.length > 0 &&
        sample.sound.phrase.notes.every((note) => note.note <= 52) &&
        instrumentFamily(playedOn(sample.sound.patch) ?? '')?.id !== 'bass',
    )
    expect(low.length).toBeGreaterThan(0)
    for (const sample of low) expect(families.get(sample), sample.name).toBeUndefined()
  })

  it('leaves under Beat loop only the pulses: no beat loop of the bank is on a kit or a bass', () => {
    const beats = FACTORY_SAMPLES.filter((sample) => sample.sound.kind === 'beat' && families.get(sample) === undefined)
    expect(beats.length).toBeGreaterThan(0)
    for (const sample of beats) {
      expect(sample.sound.kit, sample.name).toBeUndefined()
      expect(instrumentFamily(playedOn(sample.sound.patch)!)?.id, sample.name).not.toBe('bass')
    }
  })

  it('gives a variant its sound’s family, and no family to what is no factory sound', () => {
    const [loop] = of('drums')
    expect(soundFamily(variantSampleId(loop.sound, 7, { pattern: 50 }))).toBe('drums')
    expect(familyOfSound(loop.sound)).toBe('drums')
    expect(soundFamily(12)).toBeUndefined()
    expect(soundFamily(-3)).toBeUndefined()
    expect(SOUND_FAMILIES).toEqual(['bass', 'drums', 'glitch'])
  })
})
