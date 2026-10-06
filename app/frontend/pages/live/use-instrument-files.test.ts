// @vitest-environment jsdom

import { act, renderHook } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'

import { decodeWav, encodeWav, type PlanarAudio } from '@kieranklaassen/live-mix'

import type { PickedFile } from '@/audio/instrument-files'
import type { LiveEngine } from '@/audio/live-engine'
import { takeSampleId } from '@/audio/takes'
import { MadeLibrary } from './made-library'
import { IMPORT_NO_FILE, IMPORT_NOTHING_WAITS, useInstrumentFiles } from './use-instrument-files'
import type { KeepOutcome } from './use-keep'
import { unzip } from './zip'

const RATE = 48000

function tone(key: number, seconds = 0.25): PlanarAudio {
  const left = new Float32Array(Math.round(seconds * RATE))
  const hz = 440 * 2 ** ((key - 69) / 12)
  for (let i = 0; i < left.length; i += 1) left[i] = 0.5 * Math.sin((2 * Math.PI * hz * i) / RATE)
  return { sampleRate: RATE, channels: [left] }
}

const text = (path: string, body: string): PickedFile => ({ path, bytes: async () => new TextEncoder().encode(body).buffer as ArrayBuffer })
const wav = (path: string, audio: PlanarAudio): PickedFile => ({ path, bytes: async () => encodeWav(audio) })

const SFZ = `<group> ampeg_attack=0.02 ampeg_release=0.5 fil_type=lpf_2p
<region> sample=samples/c2.wav pitch_keycenter=36 lokey=0 hikey=47
<region> sample=samples/c4.wav pitch_keycenter=60 lokey=48 hikey=127
`

function rig({ decode = async (bytes: ArrayBuffer) => decodeWav(bytes) }: { decode?: (bytes: ArrayBuffer) => Promise<PlanarAudio> } = {}) {
  const kept = new Map<number, PlanarAudio>()
  const keep = {
    keep: vi.fn(async (_a: unknown, _b: unknown, how: { bring: () => Promise<{ audio: PlanarAudio; label: string; durationSec: number }[]> }): Promise<KeepOutcome> => {
      const [section] = await how.bring()
      const soundId = takeSampleId(kept.size + 1)
      kept.set(soundId, section!.audio)
      return { kept: true, takes: [{ soundId, name: section!.label, durationSec: section!.durationSec, strokes: [], notes: 0 }] }
    }),
  }
  const made = new MadeLibrary(null)
  const loadMadeInstrument = vi.fn(async (_id: string): Promise<string | null> => null)
  const saved: { blob: Blob; name: string }[] = []
  const engineRef = { current: {} as unknown as LiveEngine }
  const hook = renderHook(() =>
    useInstrumentFiles({
      engineRef,
      keep: keep as never,
      made,
      loadMadeInstrument,
      takeAudio: async (sampleId) => kept.get(sampleId) ?? null,
      encodeWav: (audio) => encodeWav(audio),
      save: (blob, name) => void saved.push({ blob, name }),
      decode,
    }),
  )
  return { ...hook, kept, keep, made, loadMadeInstrument, saved }
}

describe('opening an instrument file', () => {
  it('makes an instrument of an .sfz and its samples, puts it under the keys, and says what is not played', async () => {
    const { result, made, loadMadeInstrument, kept } = rig()
    let outcome!: Awaited<ReturnType<typeof result.current.importFiles>>
    await act(async () => void (outcome = await result.current.importFiles([text('Felt/Felt.sfz', SFZ), wav('Felt/samples/c2.wav', tone(36)), wav('Felt/samples/c4.wav', tone(60))])))
    const instrument = outcome.instrument!
    expect(instrument).toMatchObject({ name: 'Felt', from: 'imported', attackSec: 0.02, releaseSec: 0.5 })
    expect(instrument.zones.map((zone) => zone.rootKey)).toEqual([36, 60])
    expect(made.snapshot.instruments.map((one) => one.id)).toEqual([instrument.id])
    expect(loadMadeInstrument).toHaveBeenCalledWith(instrument.id)
    // Its sounds are one take, back to back.
    expect(kept.get(instrument.take)!.channels[0]!.length).toBeGreaterThanOrEqual(instrument.sounds[1]!.start + instrument.sounds[1]!.frames)
    expect(outcome.report[0]).toMatch(/^Opened “Felt”: .* in 2 zones\. It is under the keys\.$/)
    expect(outcome.report.join(' ')).toMatch(/asks for things that are not played here: fil_type \(2 places\)/)
    expect(result.current.note).toBe(outcome.report.join('\n'))
    expect(result.current.canThin).toBe(false)
    act(() => result.current.dismiss())
    expect(result.current.note).toBeNull()
  })

  it('gives a second opening of the same file a name of its own', async () => {
    const { result, made } = rig()
    const files = [text('Felt.sfz', SFZ), wav('c2.wav', tone(36)), wav('c4.wav', tone(60))]
    await act(async () => void (await result.current.importFiles(files)))
    await act(async () => void (await result.current.importFiles(files)))
    expect(made.snapshot.instruments.map((one) => one.name).sort()).toEqual(['Felt', 'Felt 2'])
  })

  it('makes nothing where no instrument file was picked, or none of its samples', async () => {
    const { result, made, keep } = rig()
    let outcome!: Awaited<ReturnType<typeof result.current.importFiles>>
    await act(async () => void (outcome = await result.current.importFiles([wav('c2.wav', tone(36))])))
    expect(outcome).toEqual({ instrument: null, report: [IMPORT_NO_FILE], overBudget: false })
    await act(async () => void (outcome = await result.current.importFiles([text('Felt.sfz', SFZ)])))
    expect(outcome.instrument).toBeNull()
    expect(outcome.report.join(' ')).toMatch(/2 samples the file names were not among the files that were picked/)
    expect(outcome.report[outcome.report.length - 1]).toMatch(/^It was not loaded: none of the sounds its zones name/)
    expect(made.snapshot.instruments).toEqual([])
    expect(keep.keep).not.toHaveBeenCalled()
  })

  it('holds one that does not fit until Load less, then loads it thinned', async () => {
    // The decoder says each sample is 3,000,000 frames of stereo: 91.6 MB in all against 61.0 MB.
    const long = new Float32Array(3_000_000)
    const { result, made } = rig({ decode: async () => ({ sampleRate: RATE, channels: [long, long] }) })
    const keys = [36, 48, 60, 72]
    const sfz = keys.map((key, index) => `<region> sample=${key}.wav pitch_keycenter=${key} lokey=${index === 0 ? 0 : key - 6} hikey=${index === 3 ? 127 : key + 5}`).join('\n')
    let outcome!: Awaited<ReturnType<typeof result.current.importFiles>>
    await act(async () => void (outcome = await result.current.importFiles([text('Huge.sfz', sfz), ...keys.map((key) => wav(`${key}.wav`, tone(key, 0.01)))])))
    expect(outcome).toMatchObject({ instrument: null, overBudget: true })
    expect(result.current.note).toMatch(/^It needs 91\.6 MB of sample memory and the Zone Sampler has 61\.0 MB, so it was not loaded\./)
    expect(result.current.canThin).toBe(true)
    expect(made.snapshot.instruments).toEqual([])
    await act(async () => void (outcome = await result.current.thin()))
    expect(outcome.instrument).toMatchObject({ name: 'Huge', from: 'imported' })
    expect(outcome.instrument!.sounds.every((sound) => sound.channels === 1)).toBe(true)
    expect(outcome.report.join(' ')).toMatch(/To fit 61\.0 MB it was loaded with stereo folded to mono\./)
    expect(result.current.canThin).toBe(false)
    // Nothing waits any more.
    await act(async () => void (outcome = await result.current.thin()))
    expect(outcome.report).toEqual([IMPORT_NOTHING_WAITS])
  })
})

describe('writing an instrument out', () => {
  for (const format of ['sfz', 'dspreset'] as const) {
    it(`hands the downloads one zip with the .${format} file and its samples, which opens again as the same instrument`, async () => {
      const { result, saved, made } = rig()
      let opened!: Awaited<ReturnType<typeof result.current.importFiles>>
      await act(async () => void (opened = await result.current.importFiles([text('Felt.sfz', SFZ), wav('c2.wav', tone(36)), wav('c4.wav', tone(60))])))
      let outcome!: Awaited<ReturnType<typeof result.current.exportInstrument>>
      await act(async () => void (outcome = await result.current.exportInstrument(opened.instrument!.id, format)))
      expect(outcome.saved).toBe(`Felt ${format}.zip`)
      expect(outcome.report[0]).toBe(`“Felt” was written as Felt ${format}.zip: a .${format} file and 2 samples as WAV files.`)
      expect(saved).toHaveLength(1)
      const files = await unzip(new Uint8Array(await saved[0]!.blob.arrayBuffer()))
      expect([...files.keys()].sort()).toEqual([`Felt/Felt.${format}`, 'Felt/samples/c2.wav', 'Felt/samples/c4.wav'])
      const again: PickedFile[] = [...files].map(([path, bytes]) => ({ path, bytes: async () => bytes.slice().buffer as ArrayBuffer }))
      await act(async () => void (opened = await result.current.importFiles(again)))
      expect(opened.instrument!.zones.map((zone) => [zone.rootKey, zone.loKey, zone.hiKey])).toEqual([
        [36, 0, 47],
        [60, 48, 127],
      ])
      expect(made.snapshot.instruments).toHaveLength(2)
    })
  }

  it('writes nothing for an instrument that is not there, or whose recording is not', async () => {
    const { result, saved, kept } = rig()
    let outcome!: Awaited<ReturnType<typeof result.current.exportInstrument>>
    await act(async () => void (outcome = await result.current.exportInstrument('nobody', 'sfz')))
    expect(outcome).toEqual({ saved: null, report: ['That instrument is not in the library.'] })
    let opened!: Awaited<ReturnType<typeof result.current.importFiles>>
    await act(async () => void (opened = await result.current.importFiles([text('Felt.sfz', SFZ), wav('c2.wav', tone(36)), wav('c4.wav', tone(60))])))
    kept.clear()
    await act(async () => void (outcome = await result.current.exportInstrument(opened.instrument!.id, 'sfz')))
    expect(outcome.report).toEqual(['The recording that holds the sounds of “Felt” is not in this browser, so there is nothing to write.'])
    expect(saved).toEqual([])
  })
})
