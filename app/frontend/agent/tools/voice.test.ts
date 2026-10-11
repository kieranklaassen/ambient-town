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

  it('adds one filter: asked again while the vowel moves it, it says so and adds none', async () => {
    const { host } = await audioHost()
    await call(host, 'map_voice', { source: 'vowel', filter: true })
    const outcome = await runTool(host, 'map_voice', { source: 'vowel', filter: true }, 'script')
    expect(outcome.ok).toBe(false)
    expect(outcome.ok ? '' : outcome.error).toContain('already moves a filter')
    const filters = (await call(host, 'get_channel', { channel: 'instrument' })).effects.filter((effect: Row) => effect.deviceId === 'filter')
    expect(filters).toHaveLength(1)
  })

  it('makes no undo step of where the voice puts a knob, and leaves redo alone', async () => {
    const { host } = await audioHost()
    // An edit by hand first, which undo must still reach after a long sung line.
    await call(host, 'set_control', { controlId: 'synth.pan', value: 0.4 })
    await call(host, 'map_voice', { source: 'vowel', filter: true })
    await call(host, 'map_voice', { source: 'loudness', control: 'strip:synth:level', from: 0, to: 1 })
    // Two knobs moved in turn, six hundred times: more than the history holds.
    for (let index = 0; index < 600; index += 1) {
      host.sing('vowel', (index % 20) / 20)
      host.sing('loudness', ((index + 7) % 20) / 20)
    }
    await host.settle()
    const filter = async () => (await call(host, 'get_channel', { channel: 'instrument' })).effects.find((effect: Row) => effect.deviceId === 'filter') as Row | undefined
    const pan = async () => (await call(host, 'get_mix')).controls.find((control: Row) => control.controlId === 'synth.pan').value as number
    // The knob stands where the voice left it, in the piece.
    expect((await filter())!.params.frequency).toBeGreaterThan(400)
    // The first undo is the filter, the second the pan: nothing the voice did stands between them.
    await call(host, 'undo')
    expect(await filter()).toBeUndefined()
    // Its knob is gone: the vowel's move is listed as gone, where it can be seen and taken off.
    const listed = (await call(host, 'set_sing')).moves as Row[]
    expect(listed.map((move) => [move.source, move.gone ?? false])).toEqual([
      ['vowel', true],
      ['loudness', false],
    ])
    await call(host, 'undo')
    expect(await pan()).not.toBeCloseTo(0.4, 5)
    // Singing on does not take redo away.
    host.sing('loudness', 0.5)
    await host.settle()
    await call(host, 'redo')
    expect(await pan()).toBeCloseTo(0.4, 5)
    await call(host, 'redo')
    expect(await filter()).toBeDefined()
    // Brought back, the filter is the vowel's again.
    expect((await call(host, 'set_sing')).moves.map((move: Row) => [move.source, move.gone ?? false])).toEqual([
      ['vowel', false],
      ['loudness', false],
    ])
  })

  it('takes a knob that is gone off the voice by its id', async () => {
    const { host } = await audioHost()
    await call(host, 'map_voice', { source: 'vowel', filter: true })
    const gone = ((await call(host, 'set_sing')).moves as Row[])[0]!
    await call(host, 'undo')
    // The filter left the piece: an effect added later under its id would be the vowel's unasked.
    const after = await call(host, 'unmap_voice', { control: gone.control })
    expect(after.moves).toEqual([])
    await call(host, 'redo')
    expect((await call(host, 'set_sing')).moves).toEqual([])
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
