// The words the beat and breath devices are found by, held to every list a
// person or the agent searches: the instrument picker, the effect picker, the
// Chains list, the Presets list, and the agent's lists of devices and patches.

import { describe, expect, it } from 'vitest'

import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { isInsertDevice } from '@kieranklaassen/live-mix/react'

import type { AgentHost } from '@/agent/host'
import { runTool } from '@/agent/run'
import { createTestHost } from '@/agent/testing'
import { chainPicks, chainResults } from '@/pages/live/chain-picker'
import { effectRows, findEffects } from '@/pages/live/effect-picker'
import { pickInstruments, soundResults } from '@/pages/live/instrument-picker'
import { patchSearchable } from '@/pages/live/patch-browser'
import { searchScore } from '@/pages/live/pick-search'
import { instrumentChoices } from '@/pages/live/instrument-rack'

import { DEVICES_WITH_WORDS, deviceWords, devicesWords, patchWords } from './device-words'
import { PRESETS } from './factory'

const INSTRUMENTS = ['binaural', 'isochronic', 'coloured-noise', 'breath-pacer', 'still-point', 'twin-bars']
const EFFECTS = ['ear-shift', 'band-pulse', 'winding-down']

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

describe('deviceWords', () => {
  it('has words for the nine devices of the family and for no device the engine lacks', () => {
    const shipped = new Set(STOCK_WASM_DEVICES.map((device) => device.id))
    expect([...DEVICES_WITH_WORDS].sort()).toEqual([...INSTRUMENTS, ...EFFECTS].sort())
    for (const id of DEVICES_WITH_WORDS) expect(shipped.has(id), id).toBe(true)
    expect(deviceWords('hall-reverb')).toEqual([])
    expect(deviceWords('constructor')).toEqual([])
  })

  it('has no word with beat in it, which finds the drums', () => {
    for (const id of DEVICES_WITH_WORDS) {
      for (const word of deviceWords(id)) expect(word, id).not.toContain('beat')
      for (const word of deviceWords(id)) expect(word, id).toBe(word.toLowerCase())
    }
  })

  it('gives a patch the words of its instrument and its effects, once each', () => {
    const words = patchWords({ instrument: { deviceId: 'binaural' }, effects: [{ deviceId: 'hall-reverb' }, { deviceId: 'ear-shift' }] })
    expect(words).toEqual(devicesWords(['binaural', 'ear-shift']))
    expect(new Set(words).size).toBe(words.length)
    expect(words).toContain('theta')
    expect(patchWords({ effects: [{ deviceId: 'hall-reverb' }] })).toEqual([])
  })
})

describe('a word typed', () => {
  it('finds one of these words only from its start, so rain and wave find none of the nine', async () => {
    const host = createTestHost()
    const ids = async (query: string) => (await ok(host, 'list_devices', { query })).devices.map((device: Result) => device.deviceId)
    expect((await ids('brain')).sort()).toEqual([...INSTRUMENTS, ...EFFECTS].sort())
    for (const typed of ['rain', 'wave', 'train', 'eta']) {
      for (const id of await ids(typed)) expect(DEVICES_WITH_WORDS, `${typed} found ${id}`).not.toContain(id)
    }
    const rows = effectRows(STOCK_WASM_DEVICES.filter(isInsertDevice))
    const wave = findEffects(rows, 'wave')
    for (const row of [...wave.named, ...wave.deep.map((entry) => entry.row)]) {
      if (!DEVICES_WITH_WORDS.includes(row.id)) continue
      // Found by a preset or control of its own that has the word, never by a hidden one.
      expect([...row.controls, ...row.presets].some((name) => name.toLowerCase().includes('wave')), row.id).toBe(true)
    }
  })
})

describe('the instrument picker', () => {
  const listed = pickInstruments(instrumentChoices(), null)
  const found = (query: string) =>
    soundResults({ instruments: listed, query, filter: null, shownId: null, loadedId: 'sine', starred: new Set(), recent: [] })
      .left.filter((row) => row.byName)
      .map((row) => row.instrument.id)

  it('finds the six instruments by brainwave, and the ones that beat or pulse at a rate by its band', () => {
    expect(found('brainwave').sort()).toEqual([...INSTRUMENTS].sort())
    expect(found('Brainwaves').sort()).toEqual([...INSTRUMENTS].sort())
    expect(found('theta').sort()).toEqual(['binaural', 'isochronic', 'twin-bars'])
    expect(found('binaural').sort()).toEqual(['binaural', 'isochronic', 'still-point', 'twin-bars'])
    expect(found('sleep')).toEqual(expect.arrayContaining(INSTRUMENTS))
    expect(found('breathing')).toEqual(['breath-pacer'])
  })

  it('still finds only the kits by beat', () => {
    expect(found('beat').sort()).toEqual(['club-kit', 'drum-kit', 'glitch-kit'])
  })
})

describe('the effect picker', () => {
  const rows = effectRows(STOCK_WASM_DEVICES.filter(isInsertDevice))

  it('finds the three effects by brainwave and by a band, among the named', () => {
    const named = (query: string) => findEffects(rows, query).named.map((row) => row.id)
    expect(named('brainwave').sort()).toEqual([...EFFECTS].sort())
    expect(named('gamma').sort()).toEqual([...EFFECTS].sort())
    expect(named('binaural')).toEqual(expect.arrayContaining(EFFECTS))
  })
})

describe('the Chains list', () => {
  it('finds a chain by the words of the effects it holds', () => {
    const rows = chainPicks([], [])
    const holding = rows.filter((row) => row.patch.effects.some((effect) => EFFECTS.includes(effect.deviceId)))
    expect(holding.length).toBeGreaterThan(0)
    const { groups } = chainResults({
      rows,
      query: 'brainwave',
      channel: 'sound',
      forChannel: false,
      context: 'all',
      kind: null,
      starred: new Set(),
      recent: [],
    })
    const shown = groups.flatMap((group) => group.rows.map((entry) => entry.row.patch.id))
    expect(shown.sort()).toEqual(holding.map((row) => row.patch.id).sort())
  })
})

describe('the Presets list', () => {
  it('finds a preset by the words of its instrument, ranked under one found by name', () => {
    const preset = PRESETS.find((entry) => entry.instrument.deviceId === 'binaural')!
    expect(searchScore(patchSearchable({ patch: preset }, 'Drones'), 'theta')).toBe(2)
    const plain = PRESETS.find((entry) => !DEVICES_WITH_WORDS.includes(entry.instrument.deviceId) && entry.effects.every((effect) => !DEVICES_WITH_WORDS.includes(effect.deviceId)))!
    expect(searchScore(patchSearchable({ patch: plain }, 'Pads'), 'theta')).toBeNull()
  })
})

describe('the agent’s lists', () => {
  it('list_devices finds the nine by brainwave and by theta those that beat or pulse at a rate', async () => {
    const host = createTestHost()
    const ids = async (query: string) => (await ok(host, 'list_devices', { query })).devices.map((device: Result) => device.deviceId)
    expect((await ids('brainwave')).sort()).toEqual([...INSTRUMENTS, ...EFFECTS].sort())
    expect((await ids('theta')).sort()).toEqual(['band-pulse', 'binaural', 'ear-shift', 'isochronic', 'twin-bars', 'winding-down'])
  })

  it('list_patches finds the presets and chains that hold one of the nine by brainwave', async () => {
    const host = createTestHost()
    const listed = await ok(host, 'list_patches', { query: 'brainwave', limit: 400 })
    expect(listed.total).toBeGreaterThan(0)
    for (const patch of listed.patches) {
      const devices = [patch.instrument, ...patch.effects].filter(Boolean)
      expect(devices.some((id: string) => DEVICES_WITH_WORDS.includes(id)), patch.patchId).toBe(true)
    }
    const theta = await ok(host, 'list_patches', { query: 'theta', type: 'preset', instrument: 'binaural', limit: 400 })
    const all = await ok(host, 'list_patches', { type: 'preset', instrument: 'binaural', limit: 400 })
    expect(theta.total).toBe(all.total)
  })
})
