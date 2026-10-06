import { describe, expect, it } from 'vitest'

import { decodeWav, encodeWav, type PlanarAudio } from '@kieranklaassen/live-mix'

import {
  fileSampleRate,
  findInstrumentFile,
  findSampleFile,
  instrumentFileReport,
  instrumentFormatOf,
  layInstrumentFile,
  planInstrumentFile,
  readInstrumentFile,
  safeFileName,
  writeInstrumentFiles,
  type PickedFile,
} from './instrument-files'
import type { MadeInstrument } from './made-instruments'

const RATE = 48000
const hz = (key: number) => 440 * 2 ** ((key - 69) / 12)

function tone(key: number, seconds = 0.25, stereo = false, rate = RATE): PlanarAudio {
  const left = new Float32Array(Math.round(seconds * rate))
  for (let i = 0; i < left.length; i += 1) left[i] = 0.5 * Math.sin((2 * Math.PI * hz(key) * i) / rate)
  return { sampleRate: rate, channels: stereo ? [left, left.map((value) => value * 0.5)] : [left] }
}

const text = (path: string, body: string): PickedFile => ({ path, bytes: async () => new TextEncoder().encode(body).buffer as ArrayBuffer })
const wav = (path: string, audio: PlanarAudio): PickedFile => ({ path, bytes: async () => encodeWav(audio, { bitDepth: 16 }) })
const decode = async (bytes: ArrayBuffer) => decodeWav(bytes)

const SFZ = `// written by this test
<control> default_path=samples/
<global> ampeg_release=0.4
<group> lovel=0 hivel=127 cutoff=2000
<region> sample=c2.wav pitch_keycenter=36 lokey=0 hikey=41
<region> sample=g2.wav pitch_keycenter=43 lokey=42 hikey=53 tune=-12
<region> sample=c4.wav pitch_keycenter=60 lokey=54 hikey=127 loop_mode=loop_continuous loop_start=100 loop_end=4000
`

const DSPRESET = `<?xml version="1.0" encoding="UTF-8"?>
<DecentSampler minVersion="1.0.0">
  <ui><tab><labeled-knob label="Tone" /></tab></ui>
  <groups attack="0.01" release="0.6">
    <group>
      <sample path="Samples/c2.wav" rootNote="36" loNote="0" hiNote="47" />
      <sample path="Samples/c4.wav" rootNote="60" loNote="48" hiNote="127" />
    </group>
  </groups>
</DecentSampler>
`

const folder = () => [text('Felt/Felt.sfz', SFZ), wav('Felt/samples/c2.wav', tone(36)), wav('Felt/samples/g2.wav', tone(43)), wav('Felt/samples/c4.wav', tone(60))]

describe('finding the files', () => {
  it('knows the two kinds by their endings and no other', () => {
    expect(instrumentFormatOf('A/Felt.SFZ')).toBe('sfz')
    expect(instrumentFormatOf('Felt.dspreset')).toBe('dspreset')
    expect(instrumentFormatOf('Felt.wav')).toBeNull()
    expect(instrumentFormatOf('Felt.xml')).toBeNull()
  })

  it('opens the first instrument file by path and counts the others', () => {
    const found = findInstrumentFile([text('b.sfz', ''), wav('c2.wav', tone(36)), text('a.dspreset', '')])
    expect(found?.file.path).toBe('a.dspreset')
    expect(found?.others).toBe(1)
    expect(findInstrumentFile([wav('c2.wav', tone(36))])).toBeNull()
  })

  it('finds a sample beside the instrument file, by the tail of its path, or by name alone', () => {
    const files = folder()
    expect(findSampleFile('samples/c2.wav', 'Felt/Felt.sfz', files)?.path).toBe('Felt/samples/c2.wav')
    expect(findSampleFile('..\\Felt\\samples\\G2.WAV', 'Felt/Felt.sfz', files)?.path).toBe('Felt/samples/g2.wav')
    // Loose files have no folders: the name is all there is.
    expect(findSampleFile('samples/c4.wav', 'Felt.sfz', [wav('c4.wav', tone(60))])?.path).toBe('c4.wav')
    expect(findSampleFile('samples/d5.wav', 'Felt/Felt.sfz', files)).toBeNull()
  })

  it('reads the rate a WAV says it has', () => {
    expect(fileSampleRate(encodeWav(tone(60, 0.1, false, 44100)))).toBe(44100)
    expect(fileSampleRate(new TextEncoder().encode('not audio at all').buffer as ArrayBuffer)).toBeNull()
  })
})

describe('reading an .sfz', () => {
  it('reads the zones, finds the samples, and says what is not played', async () => {
    const read = (await readInstrumentFile(folder(), decode))!
    expect(read.format).toBe('sfz')
    expect(read.name).toBe('Felt')
    expect(read.map.zones.map((zone) => [zone.rootKey, zone.loKey, zone.hiKey])).toEqual([
      [36, 0, 41],
      [43, 42, 53],
      [60, 54, 127],
    ])
    expect(read.map.zones[1]!.tuneCents).toBe(-12)
    expect(read.map.zones[2]!.loop).toMatchObject({ start: 100, end: 4001 })
    expect(Object.keys(read.samples)).toHaveLength(3)
    expect(read.missing).toEqual([])
    expect(read.hints.releaseSec).toBeCloseTo(0.4)
    expect(read.unsupported.map((one) => one.name)).toContain('cutoff')
    const plan = planInstrumentFile(read)
    expect(plan.ok).toBe(true)
    const report = instrumentFileReport(read, plan)
    expect(report.join(' ')).toMatch(/asks for things that are not played here: .*cutoff \(3 places\)/)
    const laid = layInstrumentFile(read, plan)!
    expect(laid.sounds).toHaveLength(3)
    expect(laid.zones).toHaveLength(3)
    // Every zone names a sound that is laid, and the recording holds them all.
    for (const zone of laid.zones) expect(laid.sounds.some((sound) => sound.name === zone.sample)).toBe(true)
    const last = laid.sounds[laid.sounds.length - 1]!
    expect(laid.audio.channels[0]!.length).toBeGreaterThanOrEqual(last.start + last.frames)
  })

  it('moves loop points to the rate the sample was decoded at', async () => {
    const files = [text('a.sfz', '<region> sample=c4.wav pitch_keycenter=60 loop_mode=loop_continuous loop_start=441 loop_end=4410'), wav('c4.wav', tone(60, 0.25, false, 44100))]
    // The decoder hands the sound back at 48 kHz, as an audio context at that rate does.
    const read = (await readInstrumentFile(files, async (bytes) => ({ ...decodeWav(bytes), sampleRate: 48000 })))!
    // An .sfz names the last frame of a loop, the zone the one after it: 4411 frames at 44.1 kHz.
    expect(read.map.zones[0]!.loop).toMatchObject({ start: 480, end: 4801 })
  })

  it('leaves out the zones of samples that were not picked, and says which', async () => {
    const read = (await readInstrumentFile(folder().filter((file) => !file.path.endsWith('g2.wav')), decode))!
    expect(read.missing.map((one) => one.sample)).toEqual(['samples/g2.wav'])
    const plan = planInstrumentFile(read)
    const laid = layInstrumentFile(read, plan)!
    expect(laid.zones.map((zone) => zone.rootKey)).toEqual([36, 60])
    expect(instrumentFileReport(read, plan).join(' ')).toMatch(/1 sample the file names was not among the files that were picked: samples\/g2\.wav/)
  })

  it('says so when a sample cannot be decoded', async () => {
    const read = (await readInstrumentFile(folder(), async (bytes) => {
      if (decodeWav(bytes).channels[0]!.length > 0 && Math.abs(fileSampleRate(bytes)! - RATE) < 1 && new Uint8Array(bytes).length % 7 === 99) return decodeWav(bytes)
      throw new Error('it is not audio')
    }))!
    expect(read.missing).toHaveLength(3)
    const plan = planInstrumentFile(read)
    expect(layInstrumentFile(read, plan)).toBeNull()
    expect(instrumentFileReport(read, plan).join(' ')).toMatch(/3 samples could not be decoded/)
  })

  it('makes nothing of a file with no zones, and says so', async () => {
    const read = (await readInstrumentFile([text('Empty.sfz', '// nothing here')], decode))!
    expect(read.map.zones).toEqual([])
    const plan = planInstrumentFile(read)
    expect(layInstrumentFile(read, plan)).toBeNull()
    expect(instrumentFileReport(read, plan)[0]).toBe('“Empty” has no zones that could be read, so there is nothing to play.')
  })

  it('is null when no instrument file was picked', async () => {
    expect(await readInstrumentFile([wav('c2.wav', tone(36))], decode)).toBeNull()
  })
})

describe('reading a .dspreset', () => {
  it('reads the zones and the envelope, and lists what is not played', async () => {
    const read = (await readInstrumentFile([text('Glass/Glass.dspreset', DSPRESET), wav('Glass/Samples/c2.wav', tone(36)), wav('Glass/Samples/c4.wav', tone(60))], decode))!
    expect(read.format).toBe('dspreset')
    expect(read.name).toBe('Glass')
    expect(read.map.zones.map((zone) => [zone.rootKey, zone.loKey, zone.hiKey])).toEqual([
      [36, 0, 47],
      [60, 48, 127],
    ])
    expect(read.hints).toMatchObject({ attackSec: 0.01, releaseSec: 0.6 })
    expect(read.missing).toEqual([])
    expect(read.unsupported.length).toBeGreaterThan(0)
    expect(layInstrumentFile(read, planInstrumentFile(read))!.sounds).toHaveLength(2)
  })
})

describe('an instrument too large for the sample memory', () => {
  // Sounds are stood in for by sizes alone: a plan reads frames and channels, not the audio.
  const big = (frames: number, channels: number): PlanarAudio => ({ sampleRate: RATE, channels: Array.from({ length: channels }, () => ({ length: frames }) as unknown as Float32Array) })

  it('is refused whole with the sizes in plain words, and fits when thinned', async () => {
    const zones = [36, 48, 60, 72].map((key, index) => ({ sample: `${key}.wav`, rootKey: key, loKey: index === 0 ? 0 : key - 6, hiKey: index === 3 ? 127 : key + 5 }))
    const samples = Object.fromEntries(zones.map((zone) => [zone.sample, big(3_000_000, 2)]))
    const read = { name: 'Huge', format: 'sfz' as const, map: { name: 'Huge', zones }, samples, hints: {}, unsupported: [], warnings: [], missing: [], others: 0 }
    const whole = planInstrumentFile(read)
    expect(whole.ok).toBe(false)
    expect(layInstrumentFile(read, whole)).toBeNull()
    expect(instrumentFileReport(read, whole).join(' ')).toMatch(/^It needs 91\.6 MB of sample memory and the Zone Sampler has 61\.0 MB, so it was not loaded\. Load less loads it thinned/)
    const thinned = planInstrumentFile(read, true)
    expect(thinned.ok).toBe(true)
    expect(thinned.mono).toBe(true)
    expect(thinned.bytes).toBeLessThanOrEqual(thinned.budgetBytes)
    expect(instrumentFileReport(read, thinned).join(' ')).toBe('To fit 61.0 MB it was loaded with stereo folded to mono. The keys left out play the nearest one that is kept.')
  })
})

describe('writing an instrument out', () => {
  const take: PlanarAudio = (() => {
    const a = tone(36).channels[0]!
    const b = tone(60).channels[0]!
    const left = new Float32Array(a.length + b.length)
    left.set(a)
    left.set(b, a.length)
    return { sampleRate: RATE, channels: [left] }
  })()
  const frames = take.channels[0]!.length / 2
  const instrument: Pick<MadeInstrument, 'name' | 'sounds' | 'zones'> = {
    name: 'Felt: soft/1',
    sounds: [
      { name: 'C2', start: 0, frames, channels: 1 },
      { name: 'C4', start: frames, frames, channels: 1 },
    ],
    zones: [
      { sample: 'C2', rootKey: 36, loKey: 0, hiKey: 47, tuneCents: 7 },
      { sample: 'C4', rootKey: 60, loKey: 48, hiKey: 127, loop: { start: 100, end: 4000 } },
    ],
  }

  it('gives names any system takes', () => {
    expect(safeFileName('Felt: soft/1')).toBe('Felt_ soft_1')
    expect(safeFileName('C♯3')).toBe('Cs3')
    expect(safeFileName('…')).toBe('_')
    expect(safeFileName('  ..  ')).toBe('sound')
  })

  for (const format of ['sfz', 'dspreset'] as const) {
    it(`writes ${format} with its samples, and reads the same instrument back`, async () => {
      const written = writeInstrumentFiles(instrument, take, format, (audio) => encodeWav(audio))
      expect(written.files.map((file) => file.name)).toEqual([`Felt_ soft_1.${format}`, 'samples/C2.wav', 'samples/C4.wav'])
      const picked: PickedFile[] = written.files.map((file) => ({ path: `Out/${file.name}`, bytes: async () => file.bytes.slice().buffer as ArrayBuffer }))
      const read = (await readInstrumentFile(picked, decode))!
      expect(read.format).toBe(format)
      expect(read.missing).toEqual([])
      expect(read.unsupported).toEqual([])
      expect(read.map.zones.map((zone) => [zone.rootKey, zone.loKey, zone.hiKey, Math.round(zone.tuneCents ?? 0)])).toEqual([
        [36, 0, 47, 7],
        [60, 48, 127, 0],
      ])
      expect(read.map.zones[1]!.loop).toMatchObject({ start: 100, end: 4000 })
      const laid = layInstrumentFile(read, planInstrumentFile(read))!
      expect(laid.sounds.map((sound) => sound.frames)).toEqual([frames, frames])
      // The sound itself comes back: the second sound is the C4 that went out.
      const back = laid.audio.channels[0]!.subarray(laid.sounds[1]!.start, laid.sounds[1]!.start + frames)
      let worst = 0
      for (let i = 0; i < frames; i += 1) worst = Math.max(worst, Math.abs(back[i]! - take.channels[0]![frames + i]!))
      expect(worst).toBeLessThan(0.001)
    })
  }

  it('leaves out a sound the recording does not hold whole, and says so', () => {
    const short = { sampleRate: RATE, channels: [take.channels[0]!.subarray(0, frames + 10)] }
    const written = writeInstrumentFiles(instrument, short, 'sfz', (audio) => encodeWav(audio))
    expect(written.files.map((file) => file.name)).toEqual(['Felt_ soft_1.sfz', 'samples/C2.wav'])
    expect(written.warnings[0]).toBe('The sound “C4” is not whole in the instrument\'s recording, so it was left out.')
    expect(new TextDecoder().decode(written.files[0]!.bytes)).not.toMatch(/C4/)
  })

  it('gives two sounds that would share a file name a file each', () => {
    const twice = { ...instrument, sounds: [{ name: 'a/C2.wav', start: 0, frames, channels: 1 as const }, { name: 'b/c2.wav', start: frames, frames, channels: 1 as const }], zones: [{ sample: 'a/C2.wav', rootKey: 36 }, { sample: 'b/c2.wav', rootKey: 60 }] }
    expect(writeInstrumentFiles(twice, take, 'sfz', (audio) => encodeWav(audio)).files.map((file) => file.name)).toEqual(['Felt_ soft_1.sfz', 'samples/C2.wav', 'samples/c2 2.wav'])
  })
})
