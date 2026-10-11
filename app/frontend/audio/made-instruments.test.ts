import { describe, expect, it } from 'vitest'

import { STOCK_WASM_DEVICES, planZoneLoad } from '@kieranklaassen/live-mix/dsp'

import {
  ZONE_BUDGET_BYTES,
  ZONE_CAPACITY,
  ZONE_INSTRUMENT,
  SOUND_FRAMES_MIN,
  SOUND_GAIN_MAX_DB,
  budgetLine,
  instrumentBytes,
  instrumentMap,
  instrumentName,
  instrumentSamples,
  instrumentSizes,
  instrumentSummary,
  isMadeInstrument,
  isSoundEdited,
  keyFileName,
  keyName,
  layInstrumentSheet,
  madeInstrumentRefFrom,
  playedInstrument,
  soundAudio,
  soundEdit,
  soundEdits,
  soundFrames,
  soundsThatDiffer,
  withEditedSounds,
  withSoundEdit,
  withSoundEdits,
  type MadeInstrument,
} from './made-instruments'
import { takeSampleId } from './takes'

const tone = (frames: number, value: number) => new Float32Array(frames).fill(value)

function instrument(change: Partial<MadeInstrument> = {}): MadeInstrument {
  return {
    kind: 'instrument',
    id: 'felt',
    name: 'Felt',
    from: 'played',
    take: takeSampleId(3),
    sounds: [
      { name: 'C3', start: 0, frames: 100, channels: 1 },
      { name: 'G3', start: 100, frames: 60, channels: 2 },
    ],
    zones: [
      { sample: 'C3', rootKey: 48, loKey: 0, hiKey: 51 },
      { sample: 'G3', rootKey: 55, loKey: 52, hiKey: 127 },
    ],
    createdAt: 1,
    ...change,
  }
}

describe('the Zone Sampler as the app knows it', () => {
  it('is the library\'s zone-sampler, with the memory the app counts against', () => {
    const device = STOCK_WASM_DEVICES.find((one) => one.id === ZONE_INSTRUMENT) as { definition?: { zones?: unknown } } | undefined
    expect(device?.definition?.zones).toEqual(ZONE_CAPACITY)
    expect(ZONE_BUDGET_BYTES).toBe(64_000_000)
    expect(budgetLine(3_355_443)).toBe('3.2 of 61.0 MB')
  })
})

describe('a made instrument', () => {
  it('is told from anything else a saved piece lists', () => {
    expect(isMadeInstrument(instrument())).toBe(true)
    expect(isMadeInstrument({ ...instrument(), kind: 'sound' })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), id: '' })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), take: 7 })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), from: 'bought' })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), sounds: [{ name: 'C3', start: 0, frames: 0, channels: 1 }] })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), zones: [{ rootKey: 48 }] })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), zones: [{ sample: 'C3', rootKey: 48, loKey: 'c' }] })).toBe(false)
    expect(isMadeInstrument(null)).toBe(false)
    // A made sound's recipe is not one.
    expect(isMadeInstrument({ sampleId: 2_000_000_001, name: 'Drone', kind: 'drone' })).toBe(false)
  })

  it('reads what a piece says of its instrument', () => {
    expect(madeInstrumentRefFrom({ id: 'felt', name: 'Felt' })).toEqual({ id: 'felt', name: 'Felt' })
    expect(madeInstrumentRefFrom({ id: 'felt' })).toEqual({ id: 'felt', name: 'Instrument' })
    expect(madeInstrumentRefFrom({ name: 'Felt' })).toBeNull()
    expect(madeInstrumentRefFrom(undefined)).toBeNull()
    expect(madeInstrumentRefFrom('felt')).toBeNull()
  })

  it('counts its memory as the device does: four bytes a frame a channel', () => {
    expect(instrumentBytes(instrument().sounds)).toBe(100 * 4 + 60 * 2 * 4)
    expect(instrumentSummary(instrument())).toBe('2 keys, 0.0 MB')
    const plan = planZoneLoad(instrumentMap(instrument()), instrumentSizes(instrument(), 48000), ZONE_CAPACITY)
    expect(plan.ok && plan.bytes).toBe(instrumentBytes(instrument().sounds))
  })

  it('names keys with middle C as C4', () => {
    expect([24, 36, 43, 48, 60, 61, 70].map(keyName)).toEqual(['C1', 'C2', 'G2', 'C3', 'C4', 'C♯4', 'B♭4'])
    expect([61, 70].map(keyFileName)).toEqual(['Cs4', 'Bb4'])
  })

  it('keeps a name short and tidy', () => {
    expect(instrumentName('  Felt   piano ')).toBe('Felt piano')
    expect(instrumentName('x'.repeat(80))).toHaveLength(48)
  })
})

describe('the take that holds an instrument\'s sounds', () => {
  it('lays the sounds back to back, and cuts them out again', () => {
    const { audio, sounds } = layInstrumentSheet(
      [
        { name: 'C3', channels: [tone(100, 0.1)] },
        { name: 'G3', channels: [tone(60, 0.2), tone(60, -0.2)] },
        { name: 'empty', channels: [new Float32Array(0)] },
      ],
      44100,
    )
    expect(audio.sampleRate).toBe(44100)
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0]).toHaveLength(160)
    expect(sounds).toEqual([
      { name: 'C3', start: 0, frames: 100, channels: 1 },
      { name: 'G3', start: 100, frames: 60, channels: 2 },
    ])
    const samples = instrumentSamples({ sounds }, audio)
    expect(samples.C3!.channels).toHaveLength(1)
    expect([...samples.C3!.channels[0]!.slice(0, 2)]).toEqual([tone(1, 0.1)[0], tone(1, 0.1)[0]])
    expect(samples.G3!.channels).toHaveLength(2)
    expect(samples.G3!.channels[1]![0]).toBeCloseTo(-0.2)
    expect(samples.G3!.sampleRate).toBe(44100)
  })

  it('stays one channel when every sound has one', () => {
    const { audio } = layInstrumentSheet([{ name: 'a', channels: [tone(10, 1)] }, { name: 'b', channels: [tone(5, 1)] }], 48000)
    expect(audio.channels).toHaveLength(1)
    expect(audio.channels[0]).toHaveLength(15)
  })

  it('leaves out a sound that runs past the end of a take cut short', () => {
    const samples = instrumentSamples(instrument(), { sampleRate: 48000, channels: [tone(120, 0)] })
    expect(Object.keys(samples)).toEqual(['C3'])
    expect(instrumentSamples(instrument(), { sampleRate: 48000, channels: [] })).toEqual({})
  })
})

describe('a sound edited after its instrument was made', () => {
  const ramp = (frames: number, from = 0) => Float32Array.from({ length: frames }, (_, index) => from + index)

  it('plays whole and unchanged while it has no edit, as a view into the take', () => {
    const take = { sampleRate: 48000, channels: [ramp(160)] }
    const [c3] = instrument().sounds
    expect(isSoundEdited(c3!)).toBe(false)
    expect(soundFrames(c3!)).toBe(100)
    const audio = soundAudio(c3!, take)!
    expect(audio.channels[0]!.buffer).toBe(take.channels[0]!.buffer)
    expect([...audio.channels[0]!.subarray(0, 3)]).toEqual([0, 1, 2])
  })

  it('starts later and ends sooner, never down to nothing', () => {
    const [c3] = instrument().sounds
    const cut = withSoundEdit(c3!, { start: 20, end: 70 })
    expect(cut.edit).toEqual({ start: 20, end: 70 })
    expect(soundFrames(cut)).toBe(50)
    expect(isSoundEdited(cut)).toBe(true)
    const take = { sampleRate: 48000, channels: [ramp(160)] }
    const audio = soundAudio(cut, take)!
    expect(audio.channels[0]!.length).toBe(50)
    expect(audio.channels[0]![0]).toBe(20)
    expect(audio.channels[0]![49]).toBe(69)
    // A start dragged past the end stops short of it; an end of 0 is the sound's own.
    const past = soundEdit(withSoundEdit(c3!, { start: 500 }))
    expect(past.end - past.start).toBe(SOUND_FRAMES_MIN)
    expect(soundEdit(withSoundEdit(cut, { end: 0 })).end).toBe(100)
  })

  it('rises from silence and falls to it in straight lines, written into a copy and never into the take', () => {
    const take = { sampleRate: 48000, channels: [new Float32Array(160).fill(1)] }
    const [c3] = instrument().sounds
    const faded = withSoundEdit(c3!, { fadeIn: 10, fadeOut: 20 })
    const audio = soundAudio(faded, take)!
    const out = audio.channels[0]!
    expect(out.buffer).not.toBe(take.channels[0]!.buffer)
    expect(out[0]).toBe(0)
    expect(out[5]).toBeCloseTo(0.5)
    expect(out[10]).toBe(1)
    expect(out[99]).toBe(0)
    expect(out[89]).toBeCloseTo(0.5)
    expect(out[79]).toBe(1)
    expect([...take.channels[0]!].every((value) => value === 1)).toBe(true)
  })

  it('fades from where it now starts and to where it now ends, on both channels of a stereo sound', () => {
    const take = { sampleRate: 48000, channels: [new Float32Array(160).fill(1), new Float32Array(160).fill(-1)] }
    const [, g3] = instrument().sounds
    const audio = soundAudio(withSoundEdit(g3!, { start: 10, end: 50, fadeIn: 4, fadeOut: 4 }), take)!
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0]!.length).toBe(40)
    expect([audio.channels[0]![0], audio.channels[0]![2], audio.channels[0]![4]]).toEqual([0, 0.5, 1])
    expect([audio.channels[1]![39], audio.channels[1]![37], audio.channels[1]![35]]).toEqual([-0, -0.5, -1])
  })

  it('keeps a fade inside what is left of the sound, and a level inside its range', () => {
    const [c3] = instrument().sounds
    const edit = soundEdit(withSoundEdit(c3!, { start: 40, end: 60, fadeIn: 500, fadeOut: 500, gainDb: 99 }))
    expect(edit).toEqual({ start: 40, end: 60, fadeIn: 20, fadeOut: 0, gainDb: SOUND_GAIN_MAX_DB })
  })

  it('never lets the two fades overlap: one changed by itself stops where the other begins', () => {
    const [c3] = instrument().sounds
    expect(c3!.frames).toBe(100)
    expect(soundEdit(withSoundEdit(withSoundEdit(c3!, { fadeOut: 70 }), { fadeIn: 60 }))).toMatchObject({ fadeIn: 30, fadeOut: 70 })
    expect(soundEdit(withSoundEdit(withSoundEdit(c3!, { fadeIn: 60 }), { fadeOut: 70 }))).toMatchObject({ fadeIn: 60, fadeOut: 40 })
    // A trim that leaves less than the two fades keeps the fade in, and the fade out has what is left.
    expect(soundEdit(withSoundEdit(withSoundEdit(c3!, { fadeIn: 30, fadeOut: 30 }), { end: 40 }))).toMatchObject({ end: 40, fadeIn: 30, fadeOut: 10 })
    // A recipe written with fades that overlap is read the same way, and plays so.
    const read = { ...c3!, edit: { fadeIn: 80, fadeOut: 80 } }
    expect(soundEdit(read)).toMatchObject({ fadeIn: 80, fadeOut: 20 })
    const out = soundAudio(read, { sampleRate: 48000, channels: [new Float32Array(160).fill(1)] })!.channels[0]!
    expect(out[79]).toBeCloseTo(79 / 80, 6)
    expect(out[80]).toBeCloseTo(19 / 20, 6)
    // A fade in changed by itself on such a recipe stops at the fade out that plays, and leaves it as it plays.
    expect(soundEdit(withSoundEdit(read, { fadeIn: 90 }))).toMatchObject({ fadeIn: 80, fadeOut: 20 })
    expect(soundEdit(withSoundEdit(read, { fadeIn: 50 }))).toMatchObject({ fadeIn: 50, fadeOut: 20 })
    expect(soundEdit(withSoundEdit(read, { fadeOut: 30 }))).toMatchObject({ fadeIn: 80, fadeOut: 20 })
  })

  it('is the sound as it was made again once every edit is put back', () => {
    const [c3] = instrument().sounds
    const edited = withSoundEdit(c3!, { start: 20, fadeOut: 9, gainDb: -3 })
    expect(withSoundEdit(edited, { start: 0, fadeOut: 0, gainDb: 0 })).toEqual(c3)
    expect(withSoundEdit(edited, null)).toEqual(c3)
    expect('edit' in withSoundEdit(edited, null)).toBe(false)
  })

  it('reads an edit it cannot make sense of as none, so the instrument still loads', () => {
    const odd = { ...instrument().sounds[0]!, edit: { start: 'soon', end: -4, fadeIn: Number.NaN, gainDb: null } as never }
    expect(soundEdit(odd)).toEqual({ start: 0, end: 100, fadeIn: 0, fadeOut: 0, gainDb: 0 })
    expect(isSoundEdited(odd)).toBe(false)
    expect(isMadeInstrument(instrument({ sounds: [odd] }))).toBe(true)
    expect(soundEdit({ frames: 100, edit: 'none' as never })).toEqual({ start: 0, end: 100, fadeIn: 0, fadeOut: 0, gainDb: 0 })
  })

  it('takes less sample memory once it is cut, and the list says so', () => {
    const cut = withEditedSounds(instrument(), 'C3', { start: 50 }, 7)
    expect(instrumentBytes(instrument().sounds)).toBe(100 * 4 + 60 * 2 * 4)
    expect(instrumentBytes(cut.sounds)).toBe(50 * 4 + 60 * 2 * 4)
    expect(instrumentSizes(cut, 48000).C3).toEqual({ frames: 50, channels: 1, sampleRate: 48000 })
  })

  it('hands the device the cut sound and zones that count their frames from the cut', () => {
    const made = instrument({
      zones: [
        { sample: 'C3', rootKey: 48, start: 10, end: 90, loop: { start: 30, end: 80, crossfade: 4 } },
        { sample: 'G3', rootKey: 55, gainDb: -2 },
      ],
    })
    const edited = withEditedSounds(withEditedSounds(made, 'C3', { start: 20, end: 70 }, 5), 'G3', { gainDb: -4 }, 6)
    const map = instrumentMap(edited)
    // The zone's own start lay before the cut and its end after it: it plays the cut whole. Its loop is held inside.
    expect(map.zones[0]).toEqual({ sample: 'C3', rootKey: 48, loop: { start: 10, end: 50, crossfade: 4 } })
    expect(map.zones[1]).toEqual({ sample: 'G3', rootKey: 55, gainDb: -6 })
    const samples = instrumentSamples(edited, { sampleRate: 48000, channels: [ramp(160), ramp(160)] })
    expect(samples.C3!.channels[0]!.length).toBe(50)
    expect(samples.C3!.channels[0]![0]).toBe(20)
    // The recipe's own zones are as they were made: only what is handed over is moved.
    expect(edited.zones).toEqual(made.zones)
    const plan = planZoneLoad(map, instrumentSizes(edited, 48000), ZONE_CAPACITY)
    expect(plan.ok && plan.problems).toEqual([])
  })

  it('keeps a zone\'s own later start and earlier end inside the cut, and lets go of a loop the cut took away', () => {
    const made = instrument({ zones: [{ sample: 'C3', rootKey: 48, start: 40, end: 60, loop: { start: 80, end: 95 } }], sounds: [instrument().sounds[0]!] })
    const map = instrumentMap(withEditedSounds(made, 'C3', { start: 20, end: 70 }, 5))
    expect(map.zones[0]).toEqual({ sample: 'C3', rootKey: 48, start: 20, end: 40 })
  })

  it('stamps the instrument when a sound changes, and only then', () => {
    const made = instrument()
    expect(made.editedAt).toBeUndefined()
    const edited = withEditedSounds(made, 'C3', { fadeOut: 12 }, 1234)
    expect(edited.editedAt).toBe(1234)
    expect(edited.sounds[1]).toBe(made.sounds[1])
    // The same edit again, a sound that is not there, and putting back a sound that was never edited change nothing.
    expect(withEditedSounds(edited, 'C3', { fadeOut: 12 }, 9999)).toBe(edited)
    expect(withEditedSounds(made, 'B9', { fadeOut: 12 }, 9999)).toBe(made)
    expect(withEditedSounds(made, null, null, 9999)).toBe(made)
    // Every sound at once.
    const all = withEditedSounds(made, null, { fadeOut: 6 }, 77)
    expect(all.sounds.map((sound) => sound.edit)).toEqual([{ fadeOut: 6 }, { fadeOut: 6 }])
    expect(withEditedSounds(all, null, null, 78).sounds).toEqual(made.sounds)
  })

  it('writes the level into the audio only for a listen outside the device', () => {
    const take = { sampleRate: 48000, channels: [new Float32Array(160).fill(0.5)] }
    const quiet = withSoundEdit(instrument().sounds[0]!, { gainDb: -6.02 })
    expect(soundAudio(quiet, take)!.channels[0]![0]).toBe(0.5)
    expect(soundAudio(quiet, take, true)!.channels[0]![0]).toBeCloseTo(0.25, 2)
  })

  it('is left out, as before, when it runs past the end of its take', () => {
    expect(soundAudio(instrument().sounds[1]!, { sampleRate: 48000, channels: [ramp(120)] })).toBeNull()
  })
})

describe('a piece\'s own edits of its instrument\'s sounds', () => {
  const two = instrument({
    sounds: [
      { name: 'C3', start: 0, frames: 1000, channels: 1 },
      { name: 'C4', start: 1000, frames: 2000, channels: 1 },
    ],
  })

  it('are read from what the piece says of its instrument, leniently, and left out where it keeps none', () => {
    expect(madeInstrumentRefFrom({ id: 'felt', name: 'Felt' })).toEqual({ id: 'felt', name: 'Felt' })
    expect(madeInstrumentRefFrom({ id: 'felt', name: 'Felt', edits: [] })).toEqual({ id: 'felt', name: 'Felt', edits: [] })
    expect(madeInstrumentRefFrom({ id: 'felt', name: 'Felt', edits: [{ sound: 'C3', start: 100, fadeOut: 50, gainDb: -3, more: 'x' }] })).toEqual({
      id: 'felt',
      name: 'Felt',
      edits: [{ sound: 'C3', start: 100, fadeOut: 50, gainDb: -3 }],
    })
    // What is no edit is passed over; edits that are no list at all are as none kept.
    expect(madeInstrumentRefFrom({ id: 'felt', name: 'Felt', edits: [null, 4, { start: 3 }, { sound: '' }, { sound: 'C4', end: 'soon', fadeIn: Number.NaN }] })).toEqual({
      id: 'felt',
      name: 'Felt',
      edits: [{ sound: 'C4' }],
    })
    expect(madeInstrumentRefFrom({ id: 'felt', name: 'Felt', edits: { C3: { start: 1 } } })).toEqual({ id: 'felt', name: 'Felt' })
  })

  it('are the edits of the sounds that play otherwise than made, each as it plays', () => {
    expect(soundEdits(two)).toEqual([])
    const edited = withEditedSounds(two, 'C4', { start: 500, fadeOut: 5000, gainDb: 40 })
    expect(soundEdits(edited)).toEqual([{ sound: 'C4', start: 500, fadeOut: 1500, gainDb: SOUND_GAIN_MAX_DB }])
  })

  it('take the place of the library\'s: a sound they do not name plays as it was made', () => {
    const library = withEditedSounds(two, null, { fadeIn: 10 })
    const played = playedInstrument(library, { edits: [{ sound: 'C4', end: 1500 }] })
    expect(played.sounds.map((sound) => sound.edit)).toEqual([undefined, { end: 1500 }])
    expect(played).toMatchObject({ id: library.id, take: library.take, zones: library.zones })
    // The library's instrument is not written to.
    expect(library.sounds.map((sound) => sound.edit)).toEqual([{ fadeIn: 10 }, { fadeIn: 10 }])
    // None kept: the instrument as the library has it, the very same.
    expect(playedInstrument(library, {})).toBe(library)
    // Kept and the same as the library's: the same object, so nothing is handed to the device again.
    expect(playedInstrument(library, { edits: soundEdits(library) })).toBe(library)
    // A sound named twice plays as the later says, one that is not there is passed over, and figures are held in range.
    expect(withSoundEdits(two, [{ sound: 'C3', start: 100 }, { sound: 'C3', start: 200 }, { sound: 'D9', start: 5 }, { sound: 'C4', start: 99999 }]).sounds.map((sound) => sound.edit)).toEqual([
      { start: 200 },
      { start: 2000 - SOUND_FRAMES_MIN },
    ])
    // A sound may be named as anything, what every object answers to among it.
    const odd = instrument({ sounds: [{ name: '__proto__', start: 0, frames: 1000, channels: 1 }, { name: 'constructor', start: 1000, frames: 1000, channels: 1 }] })
    const kept = soundEdits(withEditedSounds(odd, null, { fadeIn: 7 }))
    expect(kept).toEqual([{ sound: '__proto__', fadeIn: 7 }, { sound: 'constructor', fadeIn: 7 }])
    expect(withSoundEdits(odd, kept).sounds.map((sound) => sound.edit)).toEqual([{ fadeIn: 7 }, { fadeIn: 7 }])
    expect(madeInstrumentRefFrom(JSON.parse(JSON.stringify({ id: 'odd', name: 'Odd', edits: kept })))?.edits).toEqual(kept)
  })

  it('are counted against the library\'s by how the sounds play', () => {
    const library = withEditedSounds(two, 'C3', { fadeIn: 10 })
    expect(soundsThatDiffer(library, library)).toBe(0)
    expect(soundsThatDiffer(playedInstrument(library, { edits: [] }), library)).toBe(1)
    expect(soundsThatDiffer(playedInstrument(library, { edits: [{ sound: 'C3', fadeIn: 10 }, { sound: 'C4', gainDb: -2 }] }), library)).toBe(1)
    // Written otherwise, played the same: an end at the sound's own length is no trim.
    expect(soundsThatDiffer(playedInstrument(library, { edits: [{ sound: 'C3', fadeIn: 10, end: 1000 }] }), library)).toBe(0)
  })
})
