// lay_preset: an instrument preset rendered playing the chords of the piece
// and laid as one stroke across the whole of it. What Return on a preset in
// the browser does. The sound is rendered offline from the real device
// modules, as it is in a browser.

import { afterEach, describe, expect, it } from 'vitest'

import { PRESETS } from '@/audio/factory'
import { playsSample } from '@/audio/made-render'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { DEFAULT_BARS, LOOP_LENGTH_SEC, setFieldBars } from '@/audio/tempo'

import type { AgentHost } from '../host'
import { runTool } from '../run'
import { createTestHost } from '../testing'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Result = Record<string, any>

async function ok(host: AgentHost, name: string, args: unknown = {}): Promise<Result> {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Result
}

async function refused(host: AgentHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused: ${JSON.stringify(outcome.result)}`)
  return outcome.error
}

const FIRST = MADE_SAMPLE_ID_BASE
const HALL = 'sine-concert-hall'

afterEach(() => setFieldBars(DEFAULT_BARS))

describe('lay_preset', () => {
  it('renders the preset playing the four chords and lays it from the start of the piece to its end', async () => {
    const host = createTestHost()
    const laid = await ok(host, 'lay_preset', { patchId: HALL })
    expect(laid).toMatchObject({
      soundId: FIRST,
      name: 'Sine in a hall',
      source: 'made',
      durationSec: 32,
      loops: true,
      strokes: 1,
      chords: ['C', 'Em', 'Am', 'F'],
      url: madeSoundUrl(FIRST),
      where: 'Browser, Samples, Made tab',
      stroke: { soundId: FIRST, startSec: 0, durationSec: LOOP_LENGTH_SEC, row: 0, rows: 2 },
    })
    expect(laid.note).toBeUndefined()
    expect(laid.level.peakDb).toBeCloseTo(-6, 0)
    expect(laid.description).toBe('Sine in a hall playing the chords of the piece: C, Em, Am, F.')
    // One stroke, selected, and the sound is the brush.
    expect(host.arrangement.strokes).toHaveLength(1)
    expect(host.arrangement.strokes[0]).toMatchObject({ sampleId: FIRST, startSec: 0, durationSec: LOOP_LENGTH_SEC, fixedLength: true })
    expect(host.page.selectedId).toBe(laid.stroke.strokeId)
    expect(host.page.brush?.id).toBe(FIRST)
    // Kept as a recipe: the instrument and effects of the preset, eight seconds of the last chord ahead of the round.
    const preset = PRESETS.find((one) => one.id === HALL)!
    const recipe = host.made.sound(FIRST)!
    expect(recipe.patch.instrument).toEqual(preset.instrument)
    expect(recipe.patch.effects).toEqual(preset.effects)
    expect(recipe).toMatchObject({ durationSec: 32, skipSec: 8, source: null })
    expect(recipe.loopCrossfadeSec).toBeGreaterThan(0)
  }, 60_000)

  it('is one undo step for the stroke; the sound stays under Made', async () => {
    const host = createTestHost()
    await ok(host, 'lay_preset', { patchId: HALL })
    await ok(host, 'undo')
    expect(host.arrangement.strokes).toHaveLength(0)
    expect(host.made.sound(FIRST)?.name).toBe('Sine in a hall')
  }, 60_000)

  it('laid again with the chords as they were, lays the same sound under the first and renders nothing', async () => {
    const host = createTestHost()
    await ok(host, 'lay_preset', { patchId: HALL })
    const second = await ok(host, 'lay_preset', { patchId: HALL })
    expect(second).toMatchObject({ again: true, soundId: FIRST, name: 'Sine in a hall', stroke: { row: 2, startSec: 0, durationSec: LOOP_LENGTH_SEC } })
    expect(host.arrangement.strokes.map((stroke) => stroke.sampleId)).toEqual([FIRST, FIRST])
    expect(host.made.snapshot.sounds).toHaveLength(1)
  }, 60_000)

  it('laid again after the chords changed, renders a sound of its own under a name of its own', async () => {
    const host = createTestHost()
    await ok(host, 'lay_preset', { patchId: HALL })
    await ok(host, 'set_chords', { rhythm: 2 })
    const second = await ok(host, 'lay_preset', { patchId: HALL })
    expect(second.again).toBeUndefined()
    expect(second).toMatchObject({ soundId: FIRST + 1, name: 'Sine in a hall 2', stroke: { row: 2, startSec: 0, durationSec: LOOP_LENGTH_SEC } })
    expect(host.made.snapshot.sounds).toHaveLength(2)
  }, 60_000)

  it('plays as many whole chords as the piece has room for, and says so', async () => {
    const host = createTestHost()
    await ok(host, 'set_length', { bars: 8 })
    const laid = await ok(host, 'lay_preset', { patchId: HALL })
    expect(laid).toMatchObject({ durationSec: 16, chords: ['C', 'Em'], stroke: { startSec: 0, durationSec: 16 } })
    expect(laid.note).toContain('first 2 of the four chords')
  }, 60_000)

  it('repeats the round inside the stroke where the piece is longer than the four chords', async () => {
    const host = createTestHost()
    await ok(host, 'set_length', { bars: 32 })
    const laid = await ok(host, 'lay_preset', { patchId: HALL })
    expect(laid).toMatchObject({ durationSec: 32, chords: ['C', 'Em', 'Am', 'F'], stroke: { startSec: 0, durationSec: 64, repeats: true } })
  }, 60_000)

  it('plays the chords and the key the piece has now, and the one held while Hold is on', async () => {
    const host = createTestHost()
    host.setScale({ root: 4, scale: 'minor' })
    const minor = await ok(host, 'lay_preset', { patchId: HALL })
    expect(minor.chords).toHaveLength(4)
    expect(minor.chords[0]).toBe('Em')
    host.page.chordHold = 2
    const held = await ok(host, 'lay_preset', { patchId: HALL })
    expect(held.chords).toEqual([minor.chords[2]])
    expect(held.note).toBeUndefined()
    expect(held.description).toBe(`Sine in a hall playing the chords of the piece: ${minor.chords[2]}.`)
  }, 60_000)

  it('refuses a chain, an id there is none of, and a sample instrument with no brush to play', async () => {
    const host = createTestHost()
    const chains = (await ok(host, 'list_patches', { type: 'chain' })).patches
    expect(await refused(host, 'lay_preset', { patchId: chains[0].patchId })).toContain('effect chain')
    expect(await refused(host, 'lay_preset', { patchId: 'nothing-of-the-kind' })).toContain('no preset or chain')
    const sampled = PRESETS.find((preset) => playsSample(preset))
    if (sampled) expect(await refused(host, 'lay_preset', { patchId: sampled.id })).toContain('pick one as the brush first')
    expect(host.arrangement.strokes).toHaveLength(0)
    expect(host.made.snapshot.sounds).toHaveLength(0)
  })
})
