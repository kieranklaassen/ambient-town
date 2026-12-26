// The made library: what is made in the app, kept as recipes in the browser's
// storage. Ids, order, what survives a reload and what a broken store does.

import { describe, expect, it, vi } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { MADE_SAMPLE_ID_BASE, type MadeSound } from '@/audio/made-sounds'

import {
  MADE_LOOKS_KEY,
  MADE_LIBRARY_KEY,
  MADE_LIBRARY_VERSION,
  MadeLibrary,
  effectPresetName,
  followOtherTabs,
  isMadeEffectPreset,
  isMadeSound,
  madePatchId,
  madeSampleItem,
  readMadeLibrary,
  sameEffectPresetName,
  type MadeChain,
  type MadeEffectPreset,
  type MadePreset,
} from './made-library'

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  return { storage, items }
}

function sound(sampleId: number, name = `Sound ${sampleId - MADE_SAMPLE_ID_BASE}`): MadeSound {
  return {
    sampleId,
    name,
    kind: 'pad',
    description: 'A held sine.',
    patch: {
      id: 'sound',
      name,
      category: 'made',
      description: '',
      instrument: { deviceId: 'sine' },
      effects: [{ deviceId: 'tape-echo', preset: 'Three heads', params: { mix: 0.3 } }],
    },
    notes: [{ note: 60, atSec: 0, durSec: 2, gain: 0.7 }],
    source: null,
    durationSec: 4,
    skipSec: 0,
    loopCrossfadeSec: 1,
    fadeOutSec: 0.05,
    peakDb: -6,
  }
}

function preset(id: string, name = id): MadePreset {
  return {
    id,
    name,
    category: 'pad',
    description: 'Strings in a hall.',
    instrument: { deviceId: 'string-machine' },
    effects: [{ deviceId: 'hall-reverb', preset: 'Hall' }],
  }
}

function chain(id: string, name = id): MadeChain {
  return {
    id,
    name,
    category: 'space',
    description: 'An echo into a plate.',
    effects: [{ deviceId: 'tape-echo' }, { deviceId: 'plate-reverb', params: { mix: 0.4 } }],
  }
}

const stored = (items: Map<string, string>) =>
  JSON.parse(items.get(MADE_LIBRARY_KEY) ?? 'null') as Record<string, unknown> | null

describe('made sounds', () => {
  it('starts empty, with the first id at two thousand million', () => {
    const library = new MadeLibrary()
    expect(library.snapshot).toEqual({ sounds: [], presets: [], chains: [], effects: [], instruments: [], looks: [] })
    expect(MADE_SAMPLE_ID_BASE).toBe(2_000_000_000)
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE)
    expect(library.saved).toBe(true)
    expect(library.sound(MADE_SAMPLE_ID_BASE)).toBeUndefined()
  })

  it('adds sounds in the order they were made and counts the ids up', () => {
    const library = new MadeLibrary()
    // Asking for the next id does not take it.
    expect(library.nextSampleId()).toBe(library.nextSampleId())
    const first = sound(library.nextSampleId())
    library.saveSound(first)
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 1)
    const second = sound(library.nextSampleId())
    library.saveSound(second)
    expect(library.snapshot.sounds).toEqual([first, second])
    expect(library.sound(first.sampleId)).toBe(first)
    expect(library.sound(second.sampleId)).toBe(second)
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
  })

  it('replaces a sound saved again under its id, in its place in the list', () => {
    const library = new MadeLibrary()
    library.saveSound(sound(MADE_SAMPLE_ID_BASE, 'One'))
    library.saveSound(sound(MADE_SAMPLE_ID_BASE + 1, 'Two'))
    library.saveSound(sound(MADE_SAMPLE_ID_BASE + 2, 'Three'))
    const renamed = { ...sound(MADE_SAMPLE_ID_BASE + 1, 'Two again'), durationSec: 9 }
    library.saveSound(renamed)
    expect(library.snapshot.sounds.map((entry) => entry.name)).toEqual(['One', 'Two again', 'Three'])
    expect(library.sound(MADE_SAMPLE_ID_BASE + 1)).toBe(renamed)
    // Saving an old sound again gives out no id twice.
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 3)
  })

  it('removes a sound and says whether there was one', () => {
    const library = new MadeLibrary()
    library.saveSound(sound(MADE_SAMPLE_ID_BASE))
    library.saveSound(sound(MADE_SAMPLE_ID_BASE + 1))
    expect(library.removeSound(MADE_SAMPLE_ID_BASE)).toBe(true)
    expect(library.snapshot.sounds.map((entry) => entry.sampleId)).toEqual([MADE_SAMPLE_ID_BASE + 1])
    expect(library.sound(MADE_SAMPLE_ID_BASE)).toBeUndefined()
    expect(library.removeSound(MADE_SAMPLE_ID_BASE)).toBe(false)
    expect(library.removeSound(7)).toBe(false)
  })

  it('takes an id for a sound that is still being rendered, and takes it back only while it is the last', () => {
    const library = new MadeLibrary()
    // Two sounds started one after the other, neither kept yet: each has its own id.
    const one = library.claimSampleId()
    const other = library.claimSampleId()
    expect([one, other]).toEqual([MADE_SAMPLE_ID_BASE, MADE_SAMPLE_ID_BASE + 1])
    // The first was refused while the second still renders: its id stays out of use.
    library.releaseSampleId(one)
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
    // The last one taken goes back, and is the next sound's.
    library.releaseSampleId(other)
    expect(library.claimSampleId()).toBe(MADE_SAMPLE_ID_BASE + 1)
    // One a sound was kept under does not go back.
    library.saveSound(sound(MADE_SAMPLE_ID_BASE + 1))
    library.releaseSampleId(MADE_SAMPLE_ID_BASE + 1)
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
  })

  it('does not take back an id a sound was kept under, though the sound has been deleted since', () => {
    const library = new MadeLibrary()
    const id = library.claimSampleId()
    // Kept, then deleted, and only then is its making refused (`renderAndKeep` gives the id back on any failure).
    library.saveSound(sound(id))
    library.removeSound(id)
    library.releaseSampleId(id)
    expect(library.nextSampleId()).toBe(id + 1)
    expect(library.claimSampleId()).toBe(id + 1)
  })

  it('never gives a deleted sound’s id to the next one', () => {
    const library = new MadeLibrary()
    library.saveSound(sound(library.nextSampleId()))
    library.saveSound(sound(library.nextSampleId()))
    library.removeSound(MADE_SAMPLE_ID_BASE + 1)
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
    library.removeSound(MADE_SAMPLE_ID_BASE)
    expect(library.snapshot.sounds).toEqual([])
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
  })

  it('keeps the ids counting up across a reload, after the newest sound was deleted', () => {
    const { storage, items } = memoryStorage()
    const library = new MadeLibrary(storage)
    library.saveSound(sound(library.nextSampleId()))
    library.saveSound(sound(library.nextSampleId()))
    library.saveSound(sound(library.nextSampleId()))
    library.removeSound(MADE_SAMPLE_ID_BASE + 2)
    library.removeSound(MADE_SAMPLE_ID_BASE + 1)
    expect(stored(items)?.nextSampleId).toBe(MADE_SAMPLE_ID_BASE + 3)

    const reloaded = new MadeLibrary(storage)
    expect(reloaded.snapshot.sounds.map((entry) => entry.sampleId)).toEqual([MADE_SAMPLE_ID_BASE])
    expect(reloaded.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 3)

    // With every sound gone the count still holds.
    reloaded.removeSound(MADE_SAMPLE_ID_BASE)
    const empty = new MadeLibrary(storage)
    expect(empty.snapshot.sounds).toEqual([])
    expect(empty.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 3)
  })

  it('counts on from the highest sound it holds when the stored count is missing or wrong', () => {
    const write = (nextSampleId: unknown) =>
      memoryStorage({
        [MADE_LIBRARY_KEY]: JSON.stringify({
          version: MADE_LIBRARY_VERSION,
          nextSampleId,
          sounds: [sound(MADE_SAMPLE_ID_BASE + 4)],
          presets: [],
          chains: [],
        }),
      }).storage
    expect(new MadeLibrary(write(undefined)).nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 5)
    expect(new MadeLibrary(write('soon')).nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 5)
    // A count below the made range, or behind the sounds there are, is not believed.
    expect(new MadeLibrary(write(12)).nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 5)
    expect(new MadeLibrary(write(MADE_SAMPLE_ID_BASE + 2)).nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 5)
    expect(new MadeLibrary(write(MADE_SAMPLE_ID_BASE + 9)).nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 9)
  })

  it('lists a made sound in the browser under a made: url that names its id', () => {
    const made = { ...sound(MADE_SAMPLE_ID_BASE + 12, 'Glass pad'), kind: 'drone' as const }
    expect(madeSampleItem(made)).toEqual({
      id: MADE_SAMPLE_ID_BASE + 12,
      name: 'Glass pad',
      url: 'made:2000000012',
      kind: 'drone',
      durationSec: 4,
      description: 'A held sine.',
    })
  })
})

describe('made presets and chains', () => {
  it('keeps a patch with an instrument as a preset and one without as a chain', () => {
    const library = new MadeLibrary()
    const strings = preset('made-strings')
    const wash = chain('made-wash')
    library.savePatch(strings)
    library.savePatch(wash)
    expect(library.snapshot.presets).toEqual([strings])
    expect(library.snapshot.chains).toEqual([wash])
    expect(library.preset('made-strings')).toBe(strings)
    expect(library.chain('made-wash')).toBe(wash)
    // Each is looked up in its own list.
    expect(library.preset('made-wash')).toBeUndefined()
    expect(library.chain('made-strings')).toBeUndefined()
  })

  it('replaces a patch saved again under its id, in its place in the list', () => {
    const library = new MadeLibrary()
    library.savePatch(preset('made-a'))
    library.savePatch(preset('made-b'))
    library.savePatch(preset('made-c'))
    const renamed = { ...preset('made-b', 'B, darker'), category: 'drone' }
    library.savePatch(renamed)
    expect(library.snapshot.presets.map((entry) => entry.name)).toEqual(['made-a', 'B, darker', 'made-c'])
    expect(library.preset('made-b')).toBe(renamed)

    library.savePatch(chain('made-x'))
    library.savePatch(chain('made-y'))
    const shorter = { ...chain('made-x', 'X, shorter'), effects: [{ deviceId: 'tape-echo' }] }
    library.savePatch(shorter)
    expect(library.snapshot.chains.map((entry) => entry.name)).toEqual(['X, shorter', 'made-y'])
    expect(library.chain('made-x')?.effects).toEqual([{ deviceId: 'tape-echo' }])
    // Sounds are not touched by any of it.
    expect(library.snapshot.sounds).toEqual([])
  })

  it('removes a preset or a chain by id and says whether there was one', () => {
    const library = new MadeLibrary()
    library.savePatch(preset('made-strings'))
    library.savePatch(chain('made-wash'))
    library.savePatch(chain('made-dub'))
    expect(library.removePatch('made-strings')).toBe(true)
    expect(library.snapshot.presets).toEqual([])
    expect(library.snapshot.chains.map((entry) => entry.id)).toEqual(['made-wash', 'made-dub'])
    expect(library.removePatch('made-wash')).toBe(true)
    expect(library.snapshot.chains.map((entry) => entry.id)).toEqual(['made-dub'])
    expect(library.removePatch('made-wash')).toBe(false)
    expect(library.removePatch('sine-halo')).toBe(false)
  })

  it('makes a patch id from its name, numbered when that is taken', () => {
    expect(madePatchId('Warm Tape Pad', new Set())).toBe('made-warm-tape-pad')
    expect(madePatchId('  Über-wide: 100% wet!  ', new Set())).toBe('made-ber-wide-100-wet')
    expect(madePatchId('Warm tape pad', new Set(['made-warm-tape-pad']))).toBe('made-warm-tape-pad-2')
    expect(
      madePatchId('Warm tape pad', new Set(['made-warm-tape-pad', 'made-warm-tape-pad-2'])),
    ).toBe('made-warm-tape-pad-3')
    // A name with nothing to make an id from still gets one, and a long one is cut.
    expect(madePatchId('!!!', new Set())).toBe('made-patch')
    expect(madePatchId('a'.repeat(80), new Set())).toBe(`made-${'a'.repeat(40)}`)
  })
})

describe('change listeners', () => {
  it('tells its listeners of every change, with a new snapshot each time', () => {
    const library = new MadeLibrary()
    const changed = vi.fn()
    const stop = library.onChange(changed)
    const before = library.snapshot

    library.saveSound(sound(MADE_SAMPLE_ID_BASE))
    expect(changed).toHaveBeenCalledTimes(1)
    expect(library.snapshot).not.toBe(before)
    // Between changes the snapshot is the same object, so a store can hand it to React.
    expect(library.snapshot).toBe(library.snapshot)

    library.savePatch(preset('made-strings'))
    library.savePatch(chain('made-wash'))
    library.removePatch('made-wash')
    library.removeSound(MADE_SAMPLE_ID_BASE)
    expect(changed).toHaveBeenCalledTimes(5)

    // Removing what is not there changes nothing.
    const settled = library.snapshot
    library.removeSound(MADE_SAMPLE_ID_BASE)
    library.removePatch('made-wash')
    expect(changed).toHaveBeenCalledTimes(5)
    expect(library.snapshot).toBe(settled)

    stop()
    library.saveSound(sound(MADE_SAMPLE_ID_BASE + 1))
    expect(changed).toHaveBeenCalledTimes(5)
  })

  it('has already made the change when a listener hears of it', () => {
    const library = new MadeLibrary()
    const seen: number[] = []
    library.onChange(() => seen.push(library.snapshot.sounds.length))
    library.saveSound(sound(MADE_SAMPLE_ID_BASE))
    library.saveSound(sound(MADE_SAMPLE_ID_BASE + 1))
    library.removeSound(MADE_SAMPLE_ID_BASE)
    expect(seen).toEqual([1, 2, 1])
  })
})

describe('storage', () => {
  it('writes every change under its key and reads it all back', () => {
    const { storage, items } = memoryStorage()
    const library = new MadeLibrary(storage)
    expect(items.has(MADE_LIBRARY_KEY)).toBe(false)
    library.saveSound(sound(MADE_SAMPLE_ID_BASE, 'Glass pad'))
    library.savePatch(preset('made-strings'))
    library.savePatch(chain('made-wash'))
    expect(MADE_LIBRARY_KEY).toBe('ambient-live.made')
    expect(stored(items)).toEqual({
      version: 1,
      nextSampleId: MADE_SAMPLE_ID_BASE + 1,
      sounds: [sound(MADE_SAMPLE_ID_BASE, 'Glass pad')],
      presets: [preset('made-strings')],
      chains: [chain('made-wash')],
      effects: [],
    })

    const reloaded = new MadeLibrary(storage)
    expect(reloaded.snapshot).toEqual(library.snapshot)
    expect(readMadeLibrary(storage)).toEqual(library.snapshot)
    expect(reloaded.saved).toBe(true)

    reloaded.removePatch('made-strings')
    expect(new MadeLibrary(storage).snapshot.presets).toEqual([])
  })

  it('keeps what the fingers did on the notes of a sound, and reads no sound whose lines are no lines', () => {
    const { storage } = memoryStorage()
    const played = {
      ...sound(MADE_SAMPLE_ID_BASE, 'Bent'),
      notes: [{ note: 60, atSec: 0, durSec: 1, fingers: { bend: [[0, 0], [0.5, 2]], press: [[0, 0.3]] } as const }],
    }
    new MadeLibrary(storage).saveSound(played)
    expect(new MadeLibrary(storage).snapshot.sounds).toEqual([played])
    expect(isMadeSound({ ...played, notes: [{ ...played.notes[0], fingers: { bend: [[0]] } }] })).toBe(false)
    expect(isMadeSound({ ...played, notes: [{ ...played.notes[0], fingers: 'up' }] })).toBe(false)
  })

  it('goes on working when storage refuses a write, and says nothing was saved', () => {
    let full = true
    const { storage, items } = memoryStorage()
    const refusing: StorageLike = {
      ...storage,
      setItem: (key, value) => {
        if (full) throw new Error('QuotaExceededError')
        storage.setItem(key, value)
      },
    }
    const library = new MadeLibrary(refusing)
    const changed = vi.fn()
    library.onChange(changed)
    expect(library.saved).toBe(true)

    library.saveSound(sound(library.nextSampleId()))
    expect(library.saved).toBe(false)
    expect(items.has(MADE_LIBRARY_KEY)).toBe(false)
    // What was made is there for this visit, and listeners still hear of it.
    expect(library.snapshot.sounds).toHaveLength(1)
    expect(changed).toHaveBeenCalledTimes(1)
    library.savePatch(chain('made-wash'))
    library.saveSound(sound(library.nextSampleId()))
    library.removeSound(MADE_SAMPLE_ID_BASE)
    expect(library.snapshot.sounds.map((entry) => entry.sampleId)).toEqual([MADE_SAMPLE_ID_BASE + 1])
    expect(library.chain('made-wash')).toBeDefined()
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
    expect(library.saved).toBe(false)

    // Once storage takes a write again, everything made meanwhile is in it.
    full = false
    library.savePatch(preset('made-strings'))
    expect(library.saved).toBe(true)
    expect(new MadeLibrary(storage).snapshot).toEqual(library.snapshot)
    expect(new MadeLibrary(storage).nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
  })

  it('starts empty on a store that cannot be read', () => {
    const blocked: StorageLike = {
      getItem: () => {
        throw new Error('SecurityError')
      },
      setItem: () => {
        throw new Error('SecurityError')
      },
      removeItem: () => {},
    }
    const library = new MadeLibrary(blocked)
    expect(library.snapshot).toEqual({ sounds: [], presets: [], chains: [], effects: [], instruments: [], looks: [] })
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE)
    library.saveSound(sound(MADE_SAMPLE_ID_BASE))
    expect(library.snapshot.sounds).toHaveLength(1)
    expect(library.saved).toBe(false)
  })

  const everything = {
    nextSampleId: MADE_SAMPLE_ID_BASE + 7,
    sounds: [sound(MADE_SAMPLE_ID_BASE)],
    presets: [preset('made-strings')],
    chains: [chain('made-wash')],
  }

  it.each([
    ['text that is not JSON', '{"version":1,"sounds":['],
    ['JSON that is not an object', '"made"'],
    ['null', 'null'],
    ['an empty string', ''],
    ['an older version', JSON.stringify({ version: MADE_LIBRARY_VERSION - 1, ...everything })],
    ['a newer version', JSON.stringify({ version: MADE_LIBRARY_VERSION + 1, ...everything })],
    ['no version', JSON.stringify(everything)],
  ])('starts empty on %s', (_what, text) => {
    const { storage } = memoryStorage({ [MADE_LIBRARY_KEY]: text })
    expect(readMadeLibrary(storage)).toEqual({ sounds: [], presets: [], chains: [], effects: [], instruments: [], looks: [] })
    const library = new MadeLibrary(storage)
    expect(library.snapshot).toEqual({ sounds: [], presets: [], chains: [], effects: [], instruments: [], looks: [] })
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE)
    // The next change writes a store this build reads.
    library.saveSound(sound(MADE_SAMPLE_ID_BASE))
    expect(new MadeLibrary(storage).snapshot.sounds).toHaveLength(1)
  })

  it('leaves out the stored entries it cannot read and keeps the rest', () => {
    const good = sound(MADE_SAMPLE_ID_BASE + 3, 'Good')
    const { storage } = memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({
        version: MADE_LIBRARY_VERSION,
        sounds: [
          good,
          { ...sound(MADE_SAMPLE_ID_BASE + 4), sampleId: 12 },
          { ...sound(MADE_SAMPLE_ID_BASE + 5), kind: 'noise' },
          { ...sound(MADE_SAMPLE_ID_BASE + 6), notes: [{ note: 'C4', atSec: 0, durSec: 1 }] },
          { ...sound(MADE_SAMPLE_ID_BASE + 7), patch: { id: 'sound' } },
          { ...sound(MADE_SAMPLE_ID_BASE + 8), durationSec: null },
          'a sound',
          null,
        ],
        // A chain among the presets and a preset among the chains are not what the lists hold.
        presets: [preset('made-strings'), chain('made-stray'), { id: 'made-broken' }],
        chains: [chain('made-wash'), preset('made-lost'), 7],
      }),
    })
    const library = new MadeLibrary(storage)
    expect(library.snapshot.sounds).toEqual([good])
    expect(library.snapshot.presets).toEqual([preset('made-strings')])
    expect(library.snapshot.chains).toEqual([chain('made-wash')])
    expect(library.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 4)
  })

  it('reads lists that are missing or not lists as empty', () => {
    const { storage } = memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({ version: MADE_LIBRARY_VERSION, sounds: 'none', chains: {} }),
    })
    expect(readMadeLibrary(storage)).toEqual({ sounds: [], presets: [], chains: [], effects: [], instruments: [], looks: [] })
    expect(readMadeLibrary(null)).toEqual({ sounds: [], presets: [], chains: [], effects: [], instruments: [], looks: [] })
  })
})

describe('saved effect presets', () => {
  const kept = (name: string, deviceId = 'tape-echo', params: Record<string, number> = { mix: 0.3, time: 0.42 }): MadeEffectPreset => ({
    name,
    deviceId,
    deviceVersion: 1,
    params,
  })

  it('keeps the presets of each effect in the order they were saved', () => {
    const library = new MadeLibrary()
    library.saveEffectPreset(kept('Slow tape'))
    library.saveEffectPreset(kept('Wide room', 'plate-reverb', { mix: 0.5 }))
    library.saveEffectPreset(kept('Short slap'))
    expect(library.snapshot.effects.map((preset) => preset.name)).toEqual(['Slow tape', 'Wide room', 'Short slap'])
    expect(library.effectPresets('tape-echo').map((preset) => preset.name)).toEqual(['Slow tape', 'Short slap'])
    expect(library.effectPresets('plate-reverb')).toEqual([kept('Wide room', 'plate-reverb', { mix: 0.5 })])
    expect(library.effectPresets('chorus')).toEqual([])
    // What else was made is not touched by it.
    expect(library.snapshot.sounds).toEqual([])
    expect(library.snapshot.chains).toEqual([])
  })

  it('finds a preset by its effect and its name, whatever the case and the space around it', () => {
    const library = new MadeLibrary()
    library.saveEffectPreset(kept('  Slow tape '))
    expect(library.effectPreset('tape-echo', 'Slow tape')?.name).toBe('Slow tape')
    expect(library.effectPreset('tape-echo', 'slow TAPE ')?.name).toBe('Slow tape')
    // The same name on another effect is another preset.
    expect(library.effectPreset('plate-reverb', 'Slow tape')).toBeUndefined()
    expect(sameEffectPresetName(' Slow Tape', 'slow tape')).toBe(true)
    expect(sameEffectPresetName('Slow tape', 'Slow tapes')).toBe(false)
  })

  it('keeps a name with one space where several were typed, and finds it however they are typed', () => {
    const library = new MadeLibrary()
    library.saveEffectPreset(kept('  Slow   tape\t echo '))
    expect(library.snapshot.effects[0].name).toBe('Slow tape echo')
    expect(effectPresetName('  Slow   tape ')).toBe('Slow tape')
    expect(sameEffectPresetName('Slow  tape', 'slow tape')).toBe(true)
    // Saved again with its spaces typed another way, it is the same preset.
    library.saveEffectPreset(kept('slow  tape  echo', 'tape-echo', { mix: 0.9 }))
    expect(library.effectPresets('tape-echo')).toEqual([kept('slow tape echo', 'tape-echo', { mix: 0.9 })])
    expect(library.effectPreset('tape-echo', 'Slow tape   echo')?.params).toEqual({ mix: 0.9 })
  })

  it('reads two stored presets of one effect that go by the same name as the first of them', () => {
    // No save leaves two, but storage can hold them: written by hand, or kept before spaces were tidied.
    const { storage } = memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({
        version: MADE_LIBRARY_VERSION,
        effects: [
          kept('Mine', 'tape-echo', { mix: 0.1 }),
          kept('mine', 'tape-echo', { mix: 0.2 }),
          kept('My  echo', 'tape-echo', { mix: 0.3 }),
          kept('My echo', 'tape-echo', { mix: 0.4 }),
          kept('Mine', 'plate-reverb', { mix: 0.5 }),
        ],
      }),
    })
    const library = new MadeLibrary(storage)
    expect(library.snapshot.effects.map((preset) => [preset.deviceId, preset.name, preset.params.mix])).toEqual([
      ['tape-echo', 'Mine', 0.1],
      ['tape-echo', 'My  echo', 0.3],
      ['plate-reverb', 'Mine', 0.5],
    ])
    // The cross on a row deletes the preset the row is of.
    expect(library.removeEffectPreset('tape-echo', 'My echo')).toBe(true)
    expect(library.effectPresets('tape-echo').map((preset) => preset.name)).toEqual(['Mine'])
  })

  it('remembers the one saved last, until it is deleted', () => {
    const library = new MadeLibrary()
    expect(library.lastEffectSaved).toBeNull()
    library.saveEffectPreset(kept('Slow tape'))
    library.saveEffectPreset(kept('Short slap'))
    expect(library.lastEffectSaved?.name).toBe('Short slap')
    library.removeEffectPreset('tape-echo', 'Slow tape')
    expect(library.lastEffectSaved?.name).toBe('Short slap')
    library.removeEffectPreset('tape-echo', 'short slap')
    expect(library.lastEffectSaved).toBeNull()
  })

  it('puts a preset saved again under its name in the place of the one before', () => {
    const library = new MadeLibrary()
    library.saveEffectPreset(kept('Slow tape'))
    library.saveEffectPreset(kept('Short slap'))
    library.saveEffectPreset(kept('slow tape', 'tape-echo', { mix: 0.9, time: 0.1 }))
    expect(library.effectPresets('tape-echo')).toEqual([
      kept('slow tape', 'tape-echo', { mix: 0.9, time: 0.1 }),
      kept('Short slap'),
    ])
    // The same name on another effect stands beside it.
    library.saveEffectPreset(kept('Slow tape', 'plate-reverb', { mix: 0.5 }))
    expect(library.snapshot.effects).toHaveLength(3)
  })

  it('keeps its own copy of the values it was given', () => {
    const library = new MadeLibrary()
    const params = { mix: 0.3 }
    library.saveEffectPreset(kept('Slow tape', 'tape-echo', params))
    params.mix = 1
    expect(library.effectPreset('tape-echo', 'Slow tape')?.params).toEqual({ mix: 0.3 })
  })

  it('removes one preset and says whether there was one', () => {
    const library = new MadeLibrary()
    const changed = vi.fn()
    library.saveEffectPreset(kept('Slow tape'))
    library.saveEffectPreset(kept('Slow tape', 'plate-reverb', { mix: 0.5 }))
    library.onChange(changed)
    expect(library.removeEffectPreset('tape-echo', 'SLOW TAPE')).toBe(true)
    expect(library.snapshot.effects).toEqual([kept('Slow tape', 'plate-reverb', { mix: 0.5 })])
    expect(changed).toHaveBeenCalledTimes(1)
    expect(library.removeEffectPreset('tape-echo', 'Slow tape')).toBe(false)
    expect(changed).toHaveBeenCalledTimes(1)
  })

  it('is written with what else was made and read back on the next visit', () => {
    const { storage, items } = memoryStorage()
    const library = new MadeLibrary(storage)
    library.saveSound(sound(MADE_SAMPLE_ID_BASE))
    library.saveEffectPreset(kept('Slow tape'))
    // The same key and the same version as before effects could be saved: nothing to move over.
    expect(stored(items)).toMatchObject({ version: MADE_LIBRARY_VERSION, effects: [kept('Slow tape')] })
    expect(MADE_LIBRARY_VERSION).toBe(1)
    const next = new MadeLibrary(storage)
    expect(next.snapshot).toEqual(library.snapshot)
    expect(next.effectPreset('tape-echo', 'Slow tape')).toEqual(kept('Slow tape'))
  })

  it('opens a library kept before effects could be saved, and keeps what it holds', () => {
    const { storage, items } = memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({
        version: MADE_LIBRARY_VERSION,
        nextSampleId: MADE_SAMPLE_ID_BASE + 1,
        sounds: [sound(MADE_SAMPLE_ID_BASE)],
        presets: [preset('made-strings')],
        chains: [chain('made-wash')],
      }),
    })
    const library = new MadeLibrary(storage)
    expect(library.snapshot.effects).toEqual([])
    expect(library.snapshot.sounds).toEqual([sound(MADE_SAMPLE_ID_BASE)])
    library.saveEffectPreset(kept('Slow tape'))
    expect(stored(items)).toMatchObject({
      sounds: [sound(MADE_SAMPLE_ID_BASE)],
      presets: [preset('made-strings')],
      chains: [chain('made-wash')],
      effects: [kept('Slow tape')],
    })
  })

  it('leaves out the stored presets it cannot read and keeps the rest', () => {
    const { storage } = memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({
        version: MADE_LIBRARY_VERSION,
        sounds: [],
        presets: [],
        chains: [],
        effects: [
          kept('Slow tape'),
          { ...kept('No name'), name: '  ' },
          { ...kept('No effect'), deviceId: '' },
          { ...kept('No version'), deviceVersion: '1' },
          { ...kept('A list'), params: [0.3] },
          { ...kept('A word'), params: { mix: 'half' } },
          { name: 'Bare' },
          'Slow tape',
          null,
        ],
      }),
    })
    expect(new MadeLibrary(storage).snapshot.effects).toEqual([kept('Slow tape')])
    for (const effects of ['none', {}, 7]) {
      const other = memoryStorage({
        [MADE_LIBRARY_KEY]: JSON.stringify({ version: MADE_LIBRARY_VERSION, sounds: [], presets: [], chains: [], effects }),
      })
      expect(readMadeLibrary(other.storage).effects).toEqual([])
    }
  })

  it('reads a preset of an effect that was renamed since under the id of today', () => {
    const { storage } = memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({
        version: MADE_LIBRARY_VERSION,
        sounds: [],
        presets: [],
        chains: [],
        effects: [kept('Wide room', 'dattorro', { mix: 0.5 })],
      }),
    })
    const library = new MadeLibrary(storage)
    expect(library.effectPresets('plate-reverb')).toEqual([kept('Wide room', 'plate-reverb', { mix: 0.5 })])
    expect(library.effectPresets('dattorro')).toEqual([])
  })

  it('holds for the visit when storage does not take the write', () => {
    const full: StorageLike = {
      getItem: () => null,
      setItem: () => {
        throw new Error('QuotaExceededError')
      },
      removeItem: () => {},
    }
    const library = new MadeLibrary(full)
    library.saveEffectPreset(kept('Slow tape'))
    expect(library.saved).toBe(false)
    expect(library.effectPresets('tape-echo')).toEqual([kept('Slow tape')])
  })

  it('takes a whole preset and nothing less', () => {
    expect(isMadeEffectPreset(kept('Slow tape'))).toBe(true)
    expect(isMadeEffectPreset({ ...kept('Slow tape'), params: {} })).toBe(true)
    expect(isMadeEffectPreset(null)).toBe(false)
    expect(isMadeEffectPreset('Slow tape')).toBe(false)
    expect(isMadeEffectPreset({ ...kept('Slow tape'), name: 7 })).toBe(false)
    expect(isMadeEffectPreset({ ...kept('Slow tape'), deviceVersion: Number.NaN })).toBe(false)
    expect(isMadeEffectPreset({ ...kept('Slow tape'), params: null })).toBe(false)
    expect(isMadeEffectPreset({ ...kept('Slow tape'), params: { mix: Number.POSITIVE_INFINITY } })).toBe(false)
  })
})

describe('what was kept before a device changed what its numbers mean', () => {
  // A compressor into a low-pass, as a build with those two at version 1 kept it: the chain says nothing of versions.
  const squeeze: MadeChain = {
    id: 'made-squeeze',
    name: 'Squeeze',
    category: 'dynamics',
    description: 'A compressor into a cut.',
    effects: [
      { deviceId: 'compressor', params: { threshold: -30, makeupDb: 6 } },
      { deviceId: 'filter', preset: 'Low-pass gentle' },
    ],
  }
  const carried = {
    ...squeeze,
    effects: [
      { deviceId: 'compressor', params: { threshold: -30, makeupDb: 12.55 } },
      { deviceId: 'filter', preset: 'Low-pass gentle', params: { q: 1.0593 } },
    ],
    deviceVersions: { compressor: 2, filter: 2 },
  }
  const earlier = (over: Record<string, unknown> = {}) =>
    memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({
        version: MADE_LIBRARY_VERSION,
        nextSampleId: MADE_SAMPLE_ID_BASE + 1,
        sounds: [sound(MADE_SAMPLE_ID_BASE)],
        presets: [preset('made-strings'), { ...squeeze, id: 'made-held', instrument: { deviceId: 'sine' } }],
        chains: [chain('made-wash'), squeeze],
        effects: [
          { name: 'Hard', deviceId: 'compressor', deviceVersion: 1, params: { threshold: -40, knee: 30, ratio: 12, makeupDb: 0 } },
          { name: 'Dull', deviceId: 'filter', deviceVersion: 1, params: { type: 0, frequency: 900, q: 6, gain: 0 } },
          { name: 'Slow tape', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.3 } },
        ],
        ...over,
      }),
    })

  it('reads a chain, a preset and a saved effect preset rewritten to sound as they did', () => {
    const { storage } = earlier()
    const library = new MadeLibrary(storage)
    expect(library.snapshot.chains).toEqual([chain('made-wash'), carried])
    expect(library.snapshot.presets).toEqual([
      preset('made-strings'),
      { ...carried, id: 'made-held', instrument: { deviceId: 'sine' } },
    ])
    expect(library.snapshot.effects).toEqual([
      // 12.05 dB is what the node added under a threshold of -40 dB.
      { name: 'Hard', deviceId: 'compressor', deviceVersion: 2, params: { threshold: -40, knee: 30, ratio: 12, makeupDb: 12.05 } },
      { name: 'Dull', deviceId: 'filter', deviceVersion: 2, params: { type: 0, frequency: 900, q: 1.9953, gain: 0 } },
      { name: 'Slow tape', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.3 } },
    ])
    // What holds neither device is the recipe it was: a session's copy of it is still the same sound.
    expect(library.snapshot.sounds).toEqual([sound(MADE_SAMPLE_ID_BASE)])
  })

  it('leaves the browser as it was until something is kept, then writes it rewritten, and not again', () => {
    const { storage, items } = earlier()
    const before = items.get(MADE_LIBRARY_KEY)
    const library = new MadeLibrary(storage)
    expect(items.get(MADE_LIBRARY_KEY)).toBe(before)
    library.saveEffectPreset({ name: 'Wide', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.6 } })
    expect((stored(items)?.chains as unknown[])[1]).toEqual(carried)
    // Read again, by this build or the next: it says what it is written for.
    const again = new MadeLibrary(storage)
    expect(again.snapshot).toEqual(library.snapshot)
    expect(again.snapshot.chains[1]).toEqual(carried)
  })

  it('is read as it is by a build from before, which keeps what it says', () => {
    // An earlier build reads a patch whole and writes it back whole (`isPatch` asks for no more than it knows).
    const { storage, items } = earlier({ chains: [carried] })
    const kept = (stored(items)?.chains as unknown[])[0]
    expect(kept).toEqual(carried)
    expect(new MadeLibrary(storage).snapshot.chains).toEqual([carried])
  })

  it('keeps a chain made today as written for the devices of today', () => {
    const { storage, items } = memoryStorage()
    const library = new MadeLibrary(storage)
    library.savePatch(squeeze)
    library.savePatch(chain('made-wash'))
    expect(stored(items)?.chains).toEqual([
      { ...squeeze, deviceVersions: { compressor: 2, filter: 2 } },
      // A chain with neither device says nothing: it is the chain it would have been.
      chain('made-wash'),
    ])
    expect(new MadeLibrary(storage).snapshot.chains[0].effects).toEqual(squeeze.effects)
  })

  it('keeps a sound made today the same way, and one without either device as it was handed over', () => {
    const { storage, items } = memoryStorage()
    const library = new MadeLibrary(storage)
    const plain = sound(MADE_SAMPLE_ID_BASE)
    const squeezed: MadeSound = {
      ...sound(MADE_SAMPLE_ID_BASE + 1),
      patch: { ...sound(MADE_SAMPLE_ID_BASE + 1).patch, effects: squeeze.effects },
    }
    library.saveSound(plain)
    library.saveSound(squeezed)
    expect(library.sound(MADE_SAMPLE_ID_BASE)).toBe(plain)
    expect((stored(items)?.sounds as MadeSound[])[1].patch).toEqual({
      ...squeezed.patch,
      deviceVersions: { compressor: 2, filter: 2 },
    })
    expect(new MadeLibrary(storage).sound(MADE_SAMPLE_ID_BASE + 1)?.patch.effects).toEqual(squeeze.effects)
  })
})

describe('two tabs of the app', () => {
  const kept = (name: string, mix = 0.3): MadeEffectPreset => ({
    name,
    deviceId: 'tape-echo',
    deviceVersion: 1,
    params: { mix },
  })

  /** A window, as far as storage events go: `tell` is another tab writing a key. */
  function otherTabs() {
    const heard = new Set<(event: { key: string | null }) => void>()
    return {
      addEventListener: (_type: 'storage', listener: (event: { key: string | null }) => void) => void heard.add(listener),
      removeEventListener: (_type: 'storage', listener: (event: { key: string | null }) => void) =>
        void heard.delete(listener),
      tell: (key: string | null) => heard.forEach((listener) => listener({ key })),
      listening: () => heard.size,
    }
  }

  it('takes up what the other tab saved, and keeps it with its own next save', () => {
    const { storage, items } = memoryStorage()
    const here = new MadeLibrary(storage)
    const there = new MadeLibrary(storage)
    const events = otherTabs()
    const changed = vi.fn()
    here.onChange(changed)
    followOtherTabs(here, events)

    there.saveEffectPreset(kept('From there'))
    there.savePatch(chain('made-there'))
    events.tell(MADE_LIBRARY_KEY)
    expect(here.snapshot.effects.map((preset) => preset.name)).toEqual(['From there'])
    expect(here.snapshot.chains.map((entry) => entry.id)).toEqual(['made-there'])
    expect(changed).toHaveBeenCalledTimes(1)

    // This tab's next save writes the whole list: the other tab's preset is in it.
    here.saveEffectPreset(kept('From here'))
    expect((stored(items)?.effects as MadeEffectPreset[]).map((preset) => preset.name)).toEqual(['From there', 'From here'])
  })

  it('takes up what the other tab deleted, and forgets it as the one saved last', () => {
    const { storage } = memoryStorage()
    const here = new MadeLibrary(storage)
    here.saveEffectPreset(kept('Slow tape'))
    const there = new MadeLibrary(storage)
    const events = otherTabs()
    followOtherTabs(here, events)
    there.removeEffectPreset('tape-echo', 'Slow tape')
    events.tell(MADE_LIBRARY_KEY)
    expect(here.snapshot.effects).toEqual([])
    expect(here.lastEffectSaved).toBeNull()
  })

  it('forgets the one saved last when it is deleted after the other tab wrote the list', () => {
    const { storage } = memoryStorage()
    const here = new MadeLibrary(storage)
    here.saveEffectPreset(kept('Slow tape'))
    const there = new MadeLibrary(storage)
    const events = otherTabs()
    followOtherTabs(here, events)
    // The other tab saves one of its own: this tab reads the whole list back, its own preset among it.
    there.saveEffectPreset(kept('From there', 'plate-reverb', { mix: 0.5 }))
    events.tell(MADE_LIBRARY_KEY)
    expect(here.lastEffectSaved?.name).toBe('Slow tape')
    here.removeEffectPreset('tape-echo', 'Slow tape')
    expect(here.lastEffectSaved).toBeNull()
  })

  it('hears only of its own key, and of everything being cleared', () => {
    const { storage, items } = memoryStorage()
    const here = new MadeLibrary(storage)
    here.saveEffectPreset(kept('Slow tape'))
    const events = otherTabs()
    const changed = vi.fn()
    here.onChange(changed)
    const stop = followOtherTabs(here, events)
    events.tell('ambient-live.starred')
    expect(changed).not.toHaveBeenCalled()
    items.clear()
    events.tell(null)
    expect(here.snapshot.effects).toEqual([])
    expect(changed).toHaveBeenCalledTimes(1)
    stop()
    expect(events.listening()).toBe(0)
  })

  it('never gives a sound an id the other tab gave one', () => {
    const { storage } = memoryStorage()
    const here = new MadeLibrary(storage)
    const there = new MadeLibrary(storage)
    const events = otherTabs()
    followOtherTabs(here, events)
    there.saveSound(sound(there.nextSampleId()))
    there.saveSound(sound(there.nextSampleId()))
    there.removeSound(MADE_SAMPLE_ID_BASE + 1)
    events.tell(MADE_LIBRARY_KEY)
    expect(here.snapshot.sounds.map((entry) => entry.sampleId)).toEqual([MADE_SAMPLE_ID_BASE])
    expect(here.nextSampleId()).toBe(MADE_SAMPLE_ID_BASE + 2)
  })

  it('keeps what it holds once its own writes fail: nothing in storage has it', () => {
    const { storage } = memoryStorage()
    let full = false
    const failing: StorageLike = {
      ...storage,
      setItem: (key, value) => {
        if (full) throw new Error('full')
        storage.setItem(key, value)
      },
    }
    const here = new MadeLibrary(failing)
    const events = otherTabs()
    followOtherTabs(here, events)
    full = true
    here.saveEffectPreset(kept('Only here'))
    expect(here.saved).toBe(false)
    new MadeLibrary(storage).saveEffectPreset(kept('From there'))
    events.tell(MADE_LIBRARY_KEY)
    expect(here.snapshot.effects.map((preset) => preset.name)).toEqual(['Only here'])
  })
})

describe('isMadeSound', () => {
  it('takes a whole recipe and nothing less', () => {
    const whole = sound(MADE_SAMPLE_ID_BASE)
    expect(isMadeSound(whole)).toBe(true)
    // An effect chain over another sound has no instrument and no notes.
    const { instrument: _instrument, ...effectsOnly } = whole.patch
    expect(isMadeSound({ ...whole, patch: effectsOnly, notes: [], source: 1_000_000_001 })).toBe(true)
    expect(isMadeSound({ ...whole, notes: [{ note: 60, atSec: 0, durSec: 1 }] })).toBe(true)

    expect(isMadeSound(null)).toBe(false)
    expect(isMadeSound('made:2000000000')).toBe(false)
    expect(isMadeSound({ ...whole, sampleId: MADE_SAMPLE_ID_BASE - 1 })).toBe(false)
    expect(isMadeSound({ ...whole, sampleId: Number.NaN })).toBe(false)
    expect(isMadeSound({ ...whole, name: 7 })).toBe(false)
    expect(isMadeSound({ ...whole, kind: 'loud' })).toBe(false)
    expect(isMadeSound({ ...whole, description: undefined })).toBe(false)
    expect(isMadeSound({ ...whole, source: '7' })).toBe(false)
    expect(isMadeSound({ ...whole, notes: [{ note: 60, atSec: 0, durSec: 1, gain: 'loud' }] })).toBe(false)
    for (const field of ['durationSec', 'skipSec', 'loopCrossfadeSec', 'fadeOutSec', 'peakDb'] as const) {
      expect(isMadeSound({ ...whole, [field]: undefined }), field).toBe(false)
      expect(isMadeSound({ ...whole, [field]: Number.POSITIVE_INFINITY }), field).toBe(false)
    }
  })

  it('takes a generated sound with the whole of what it was made from', () => {
    const generated = {
      seed: 42,
      kind: 'pad',
      degree: 3,
      key: { root: 4, mode: 'minor' },
      chord: 'Am9',
      pitched: true,
    }
    const whole = { ...sound(MADE_SAMPLE_ID_BASE), generated }
    expect(isMadeSound(whole)).toBe(true)
    expect(isMadeSound({ ...whole, generated: { ...generated, kind: 'oneshot', pitched: false } })).toBe(true)

    expect(isMadeSound({ ...whole, generated: null })).toBe(false)
    expect(isMadeSound({ ...whole, generated: {} })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, seed: '42' } })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, kind: 'loud' } })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, degree: undefined } })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, chord: 7 } })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, pitched: 'yes' } })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, key: null } })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, key: { root: 4, mode: 'locrian' } } })).toBe(false)
    expect(isMadeSound({ ...whole, generated: { ...generated, key: { mode: 'minor' } } })).toBe(false)
  })

  it('keeps what a generated sound was made from over a reload', () => {
    const { storage } = memoryStorage()
    const generated = { seed: 7, kind: 'drone', degree: 0, key: { root: 0, mode: 'major' }, chord: 'C', pitched: true } as const
    const library = new MadeLibrary(storage)
    library.saveSound({ ...sound(MADE_SAMPLE_ID_BASE), generated })
    expect(new MadeLibrary(storage).sound(MADE_SAMPLE_ID_BASE)?.generated).toEqual(generated)
  })
})

describe('looks of the visual styles', () => {
  const look = (light: number) => ({ variation: 1 as const, world: { light } })

  it('are kept under a key of their own, and read back', () => {
    const { storage, items } = memoryStorage()
    const library = new MadeLibrary(storage)
    const kept = library.saveLook('melt', '  Copper   dusk ', look(0.4))
    expect(kept).toMatchObject({ kind: 'melt', name: 'Copper dusk', look: { called: 'Copper dusk', world: { light: 0.4 } } })
    expect([...items.keys()]).toEqual([MADE_LOOKS_KEY])
    expect(new MadeLibrary(storage).snapshot.looks).toEqual([kept])
  })

  it('go by one name in a style: a name saved again is the same look with another picture', () => {
    const library = new MadeLibrary()
    const first = library.saveLook('melt', 'Copper dusk', look(0.4))
    const again = library.saveLook('melt', 'copper DUSK', look(0.8))
    expect(again).toEqual({ ...first, look: { ...first.look, world: { light: 0.8 } } })
    library.saveLook('aurora', 'Copper dusk', look(0.4))
    expect(library.snapshot.looks).toHaveLength(2)
    expect(library.look(first.id)).toEqual(again)
  })

  it('are deleted by their id, and nothing else goes', () => {
    const library = new MadeLibrary()
    const kept = library.saveLook('melt', 'One', look(0.4))
    library.saveLook('melt', 'Two', look(0.5))
    expect(library.removeLook('look-nope')).toBe(false)
    expect(library.removeLook(kept.id)).toBe(true)
    expect(library.snapshot.looks.map(({ name }) => name)).toEqual(['Two'])
  })

  it('lose one that cannot be read, and an older or damaged store, without the rest of the library', () => {
    const { storage, items } = memoryStorage()
    const library = new MadeLibrary(storage)
    const kept = library.saveLook('melt', 'One', look(0.4))
    items.set(MADE_LOOKS_KEY, JSON.stringify({ version: 1, looks: [kept, { ...kept }, { id: 'look-b' }, null] }))
    expect(readMadeLibrary(storage).looks).toEqual([kept])
    for (const text of ['{', '[]', JSON.stringify({ version: 0, looks: [kept] }), JSON.stringify({ version: 1 })]) {
      items.set(MADE_LOOKS_KEY, text)
      expect(readMadeLibrary(storage).looks).toEqual([])
    }
  })

  it('follow another tab of the app', () => {
    const { storage } = memoryStorage()
    const here = new MadeLibrary(storage)
    const listeners: ((event: { key: string | null }) => void)[] = []
    followOtherTabs(here, { addEventListener: (_type, heard) => void listeners.push(heard), removeEventListener: () => {} })
    new MadeLibrary(storage).saveLook('melt', 'One', look(0.4))
    for (const heard of listeners) heard({ key: MADE_LOOKS_KEY })
    expect(here.snapshot.looks.map(({ name }) => name)).toEqual(['One'])
  })
})
