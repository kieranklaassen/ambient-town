// The voice's knobs on an engine that runs: Add a filter, and the voice
// moving what it was given through the piece.

import { afterEach, describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { VOWEL_FILTER, VOWEL_FILTER_OPEN } from '@/audio/vowel-filter'

import { runTool } from '../run'
import { createAudioTestHost, standIn } from '../testing-engine'
import type { TestHost } from '../testing'

type Row = Record<string, any>

const engines: LiveEngine[] = []

afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function audioHost() {
  const made = await createAudioTestHost()
  engines.push(made.engine)
  // Node cannot make the filter's own node: a stand-in with its name and parameters takes its place.
  standIn(made.engine, made.context, 'filter')
  return made
}

describe('map_voice with filter', () => {
  it('puts a low-pass after the effects of the Keys and gives its frequency to the vowel', async () => {
    const { host } = await audioHost()
    const result = await call(host, 'map_voice', { source: 'vowel', filter: true })
    expect(result.moves).toHaveLength(1)
    const [move] = result.moves
    expect(move).toMatchObject({ source: 'vowel', name: 'Filter Frequency', to: VOWEL_FILTER_OPEN })
    expect(move.control).toMatch(/^device:.+:frequency$/)
    // From where the filter stands as it was added: 400 Hz, a little under half of its knob's travel.
    expect(move.from).toBeGreaterThan(0.38)
    expect(move.from).toBeLessThan(0.48)
    const keys = await call(host, 'get_channel', { channel: 'instrument' })
    const filter = keys.effects.at(-1)
    expect(filter).toMatchObject({ deviceId: 'filter' })
    expect(filter.params).toMatchObject({ type: 0, frequency: VOWEL_FILTER.params!.frequency, q: VOWEL_FILTER.params!.q })
    expect(host.log).toContain('add vowel filter')
    // One undo step takes the filter out of the piece again.
    await call(host, 'undo')
    expect((await call(host, 'get_channel', { channel: 'instrument' })).effects.some((effect: Row) => effect.deviceId === 'filter')).toBe(false)
  })

  it('moves the knob it was given as the vowel moves: an edit of the piece, as a hand would make', async () => {
    const { host } = await audioHost()
    await call(host, 'map_voice', { source: 'vowel', filter: true })
    const frequency = async () => {
      await host.settle()
      return (await call(host, 'get_channel', { channel: 'instrument' })).effects.at(-1).params.frequency as number
    }
    host.sing('vowel', 0)
    expect(await frequency()).toBeCloseTo(400, -1)
    host.sing('vowel', 1)
    const open = await frequency()
    // 0.8 of the way up a knob that runs from 20 Hz to 20 kHz: about 5 kHz.
    expect(open).toBeGreaterThan(4000)
    expect(open).toBeLessThan(6500)
    host.sing('vowel', 0.5)
    const half = await frequency()
    expect(half).toBeGreaterThan(400)
    expect(half).toBeLessThan(open)
    // How loud the voice is moves nothing of the vowel's.
    host.sing('loudness', 1)
    expect(await frequency()).toBe(half)
  })

  it('moves a fader over the part of its travel it was given, and the other way with the ends turned', async () => {
    const { host } = await audioHost()
    await call(host, 'map_voice', { source: 'loudness', control: 'strip:synth:level', from: 0.25, to: 0.75 })
    const level = async () => {
      await host.settle()
      return (await call(host, 'get_mix')).controls.find((control: Row) => control.controlId === 'synth.level') as Row
    }
    host.sing('loudness', 0)
    const soft = (await level()).value as number
    host.sing('loudness', 1)
    const loud = (await level()).value as number
    expect(loud).toBeGreaterThan(soft)
    await call(host, 'map_voice', { source: 'loudness', control: 'strip:synth:level', from: 0.75, to: 0.25 })
    host.sing('loudness', 1)
    expect((await level()).value).toBeCloseTo(soft, 5)
    // Taken off, the fader stays where the voice left it.
    await call(host, 'unmap_voice', { source: 'loudness' })
    host.sing('loudness', 0)
    expect((await level()).value).toBeCloseTo(soft, 5)
  })
})
