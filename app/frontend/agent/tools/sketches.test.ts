// The sketch tools: a sound drawn on the field before it exists, read, filled
// and let go, by an agent as by the person.

import { describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { MAX_SKETCHES } from '@/pages/live/sketches'

import { runTool, type ToolCaller } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { agentTool } from './index'
import { fillSketchWith } from './sketches'

// A pad is rendered for each fill: seconds alone, more than the default allows on a busy machine.
vi.setConfig({ testTimeout: 30_000 })

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}, caller: ToolCaller = 'script', agent: string | null = null) {
  const outcome = await runTool(host, name, args, caller, agent)
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

const SWELL = [[0, 0.2], [0.5, 1], [1, 0.4]]
const openIds = (host: TestHost) => host.sketches.snapshot.open.map((sketch) => sketch.id)

describe('sketch_sound', () => {
  it('puts a sketch on the field and nothing in the arrangement', async () => {
    const host = createTestHost()
    const result = await call(
      host,
      'sketch_sound',
      { startSec: 4, durationSec: 4, levels: SWELL, words: 'a distant bell' },
      'bridge',
      'Claude Code',
    )
    expect(result.sketches).toBe(1)
    expect(result.note).toMatch(/Nothing sounds or is saved yet/)
    expect(result.sketched).toEqual({
      sketchId: result.sketched.sketchId,
      startSec: 4,
      durationSec: 4,
      endSec: 8,
      at: 'bar 3',
      length: '2 bars',
      row: 0,
      rows: 2,
      shape: 'swells and fades',
      levels: SWELL,
      words: 'a distant bell',
      state: 'asking',
      drawnBy: 'Claude Code',
    })
    expect(openIds(host)).toEqual([result.sketched.sketchId])

    // Not painted, not a mixer strip, not an undo step.
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.sounds).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    // The session says it is there.
    const state = await call(host, 'get_state')
    expect(state.timeline.sketches).toBe(1)
    expect(state.hints.join(' ')).toMatch(/1 sketch is on the field.*list_sketches, fill_sketch/)
  })

  it('snaps to the grid, stays inside the loop and finds a free row', async () => {
    const host = createTestHost()
    const first = (await call(host, 'sketch_sound', { startSec: 4.1, durationSec: 3.8 })).sketched
    expect(first).toMatchObject({ startSec: 4, durationSec: 4, row: 0, rows: 2, shape: 'steady', levels: [] })
    // Over the first one: the next free rows.
    const second = (await call(host, 'sketch_sound', { startSec: 6, durationSec: 4, rows: 3 })).sketched
    expect(second).toMatchObject({ row: 2, rows: 3 })
    // Off the grid when asked, and cut at the end of the loop (16 bars at 120 bpm: 32 s).
    const last = (await call(host, 'sketch_sound', { startSec: 30.3, durationSec: 5, snap: false, row: 9 })).sketched
    expect(last.startSec).toBe(30.3)
    expect(last.endSec).toBe(32)
    expect(last.row).toBe(9)
  })

  it('says the grid it snaps to: the beat, which is half a second at one tempo only', async () => {
    const host = createTestHost()
    const { snap } = agentTool('sketch_sound')!.input.properties as Record<string, { description: string }>
    expect(snap.description).toBe('Snap the start and the length to the beat (default true).')
    // At 60 bpm a beat is a second: 2.5 s is between two, and is not left there.
    host.arrangement.setTempo(60)
    const { sketched } = await call(host, 'sketch_sound', { startSec: 2.5, durationSec: 2 })
    expect(sketched.startSec).toBe(3)
    host.arrangement.setTempo(120)
  })

  it('refuses a start off the grid with no room left for the shortest sound, as it refuses the end itself', async () => {
    const host = createTestHost()
    // The length a call may give is at least the shortest stroke; the cut at the end of the loop keeps to that too.
    const { minimum } = (agentTool('sketch_sound')!.input.properties as Record<string, { minimum: number }>).durationSec
    expect(await refusal(host, 'sketch_sound', { startSec: 31.99, durationSec: 4, snap: false })).toMatch(
      /at the end of the loop/,
    )
    expect(openIds(host)).toEqual([])
    const near = (await call(host, 'sketch_sound', { startSec: 31.9, durationSec: 4, snap: false })).sketched
    expect(near.startSec).toBe(31.9)
    expect(near.durationSec).toBeGreaterThanOrEqual(minimum)
  })

  it('refuses a line it cannot draw, a place past the loop and a full field', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'sketch_sound', { startSec: 0, durationSec: 4, levels: [[0.5, 1], [0.2, 0]] })).toMatch(
      /ascending order/,
    )
    expect(await refusal(host, 'sketch_sound', { startSec: 0, durationSec: 4, levels: [[0, 1]] })).toMatch(/two points/)
    expect(await refusal(host, 'sketch_sound', { startSec: 40, durationSec: 4 })).toMatch(/past the end of the loop/)
    expect(await refusal(host, 'sketch_sound', { startSec: 32, durationSec: 4 })).toMatch(/at the end of the loop/)
    expect(openIds(host)).toEqual([])
    for (let index = 0; index < MAX_SKETCHES; index += 1) await call(host, 'sketch_sound', { startSec: index, durationSec: 1 })
    expect(await refusal(host, 'sketch_sound', { startSec: 0, durationSec: 4 })).toMatch(/it is full.*fill_sketch.*drop_sketches/)
  })
})

describe('list_sketches', () => {
  it('reads the sketches as they stand, the person\'s and an agent\'s', async () => {
    const host = createTestHost()
    expect(await call(host, 'list_sketches')).toEqual({ sketches: [], room: MAX_SKETCHES })
    const drawn = host.sketches.add({ startSec: 2, durationSec: 1, row: 4, rows: 2, levels: [] })!
    host.sketches.ask(drawn.id, 'rain')
    await call(host, 'sketch_sound', { startSec: 8, durationSec: 8, levels: [[0, 0], [1, 1]] }, 'window')
    const { sketches, room } = await call(host, 'list_sketches')
    expect(room).toBe(MAX_SKETCHES - 2)
    expect(sketches).toMatchObject([
      { sketchId: drawn.id, at: 'bar 2', length: '2 beats', words: 'rain', state: 'waiting', drawnBy: 'You', shape: 'steady' },
      { at: 'bar 5', length: '4 bars', words: '', state: 'asking', drawnBy: 'The agent', shape: 'swells' },
    ])
  })
})

describe('fill_sketch', () => {
  it('makes the sketch a stroke of the sound, with the drawn line as its level, in one undo step', async () => {
    const host = createTestHost()
    const { sketched } = await call(host, 'sketch_sound', { startSec: 4, durationSec: 4, row: 3, rows: 3, levels: SWELL })
    // A pad: it comes round, so the stroke is as long as the sketch.
    const sound = await call(host, 'generate_sound', { kind: 'pad', seed: 5, chord: 1 })
    const result = await call(host, 'fill_sketch', { sketchId: sketched.sketchId, soundId: sound.soundId })

    expect(result.sketches).toBe(0)
    expect(result.total).toBe(1)
    expect(result.note).toBeUndefined()
    expect(result.filled).toMatchObject({
      strokeId: sketched.sketchId,
      soundId: sound.soundId,
      name: sound.name,
      startSec: 4,
      durationSec: 4,
      row: 3,
      rows: 3,
    })
    expect(openIds(host)).toEqual([])
    const [stroke] = host.arrangement.snapshot.strokes
    expect(stroke).toMatchObject({ id: sketched.sketchId, sampleId: sound.soundId, automation: SWELL, fixedLength: true })
    // The stroke is the one selected, and its sound has a strip.
    expect(host.page.selectedId).toBe(stroke.id)
    expect(host.arrangement.snapshot.sounds.map((entry) => entry.sampleId)).toEqual([sound.soundId])

    // One step: undo takes the stroke, and the sketch does not come back.
    host.arrangement.undo()
    expect(host.arrangement.snapshot.strokes).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    expect(openIds(host)).toEqual([])
  })

  it('fills with a variant of a factory sound as far as Vary says, and with a made sound as it is', async () => {
    const host = createTestHost()
    const { sounds } = await call(host, 'list_sounds', { source: 'factory' })
    const pad = (sounds as Row[]).find((sound) => sound.durationSec >= 8)!
    const sketch = async (startSec: number) => (await call(host, 'sketch_sound', { startSec, durationSec: 4 })).sketched.sketchId
    const fill = async (sketchId: string, soundId: number) => (await call(host, 'fill_sketch', { sketchId, soundId })).filled

    // Every kind at 0: the sound as listed.
    expect((await fill(await sketch(0), pad.soundId)).variant).toBeUndefined()

    await call(host, 'set_brush', { vary: { chords: 20, touch: 30 } })
    const first = await fill(await sketch(8), pad.soundId)
    const second = await fill(await sketch(16), pad.soundId)
    expect(first.variant).toMatchObject({ chords: 20, speed: 0, pattern: 0, touch: 30 })
    expect(second.variant.seed).not.toBe(first.variant.seed)
    const held = host.arrangement.snapshot.strokes.find((stroke) => stroke.id === first.strokeId)!
    expect(held.sampleId).toBe(pad.soundId)
    expect(held.variant).toBeDefined()

    // A made sound is audio, not a recipe.
    const made = await call(host, 'generate_sound', { kind: 'pad', seed: 5, chord: 1 })
    expect((await fill(await sketch(24), made.soundId)).variant).toBeUndefined()
  })

  it('fills what a shorter piece has left of the sketch, and nothing of one past its end', async () => {
    const host = createTestHost()
    const across = await call(host, 'sketch_sound', { startSec: 4, durationSec: 8, levels: [[0, 0], [1, 1]] })
    const past = await call(host, 'sketch_sound', { startSec: 20, durationSec: 4 })
    const sound = await call(host, 'generate_sound', { kind: 'pad', seed: 5, chord: 1 })
    // Four bars at 120 bpm: 8 s. The first sketch runs over the new end, the second starts past it.
    host.arrangement.setBars(4)
    const { sketches } = await call(host, 'list_sketches')
    expect(sketches).toMatchObject([
      { sketchId: across.sketched.sketchId, startSec: 4, durationSec: 4, endSec: 8, levels: [[0, 0], [1, 0.5]] },
      { sketchId: past.sketched.sketchId, startSec: 20, pastEnd: expect.stringMatching(/not on the field.*set_length/) },
    ])
    expect(sketches[0].pastEnd).toBeUndefined()

    expect(await refusal(host, 'fill_sketch', { sketchId: past.sketched.sketchId, soundId: sound.soundId })).toMatch(
      /past the end of the piece, which is 8 s long now: nothing was put on the field.*set_length.*drop_sketches/,
    )
    expect(openIds(host)).toContain(past.sketched.sketchId)

    const { filled } = await call(host, 'fill_sketch', { sketchId: across.sketched.sketchId, soundId: sound.soundId })
    expect(filled).toMatchObject({ startSec: 4, durationSec: 4 })
    const [stroke] = host.arrangement.snapshot.strokes
    // No stroke past the end of the piece, and the line as far as it was drawn up to there.
    expect(stroke).toMatchObject({ startSec: 4, durationSec: 4, automation: [[0, 0], [1, 0.5]] })

    // Long again, the piece has the other sketch as it was drawn.
    host.arrangement.setBars(16)
    const again = await call(host, 'fill_sketch', { sketchId: past.sketched.sketchId, soundId: sound.soundId })
    expect(again.filled).toMatchObject({ startSec: 20, durationSec: 4 })
  })

  it('fills the sketch as it stands once the sound is measured, not as it was when asked', async () => {
    const host = createTestHost()
    const { sketched } = await call(host, 'sketch_sound', { startSec: 4, durationSec: 4, levels: SWELL })
    const sound = await call(host, 'generate_sound', { kind: 'pad', seed: 5, chord: 1 })
    const filling = fillSketchWith(host, sketched.sketchId, sound.soundId)
    // While the sound is measured the sketch is retimed: eight beats in, eight long, at half the tempo.
    host.sketches.tempoChanged(120, 60)
    await filling
    expect(host.arrangement.snapshot.strokes).toMatchObject([{ id: sketched.sketchId, startSec: 8, durationSec: 8 }])
  })

  it('says of a sketch that another call filled while its sound was measured that it was filled, not let go', async () => {
    const host = createTestHost()
    const { sketched } = await call(host, 'sketch_sound', { startSec: 4, durationSec: 4 })
    const sound = await call(host, 'generate_sound', { kind: 'pad', seed: 5, chord: 1 })
    const fill = { sketchId: sketched.sketchId, soundId: sound.soundId }
    // Asked for twice at once, as two agents on one sketch do, or an agent and the sketch's own Make.
    const [first, second] = await Promise.all([
      runTool(host, 'fill_sketch', fill, 'script'),
      runTool(host, 'fill_sketch', fill, 'script'),
    ])
    expect(first.ok).toBe(true)
    expect(second).toEqual({
      ok: false,
      error: `Sketch "${sketched.sketchId}" was filled meanwhile and is a stroke under the same id: nothing more was put on the field.`,
    })
    expect(host.arrangement.snapshot.strokes).toHaveLength(1)
  })

  it('ends the stroke with a sound that ends before the sketch does, and says so', async () => {
    const host = createTestHost()
    const { sketched } = await call(host, 'sketch_sound', { startSec: 0, durationSec: 30, levels: [[0, 1], [1, 0]] })
    const hit = await call(host, 'generate_sound', { kind: 'oneshot', seed: 3, chord: 1 })
    expect(hit.durationSec).toBeLessThan(30)
    const result = await call(host, 'fill_sketch', { sketchId: sketched.sketchId, soundId: hit.soundId })
    expect(result.filled.durationSec).toBeCloseTo(hit.durationSec, 1)
    expect(result.note).toMatch(/ends after .* s and the sketch was 30 s, so the stroke ends with the sound/)
    // The part of the line drawn over it: from full, down to where the sound ends.
    const [stroke] = host.arrangement.snapshot.strokes
    expect(stroke.automation[0]).toEqual([0, 1])
    expect(stroke.automation[stroke.automation.length - 1][0]).toBe(1)
    expect(stroke.automation[stroke.automation.length - 1][1]).toBeGreaterThan(0.5)
  })

  it('ends the stroke with a factory sound that keeps time and ends, though its kind is no single hit, and fills it with a loop', async () => {
    const host = createTestHost()
    const banked = (number: number) => FACTORY_SAMPLES.find((sample) => sample.sound.number === number)!
    // A rise of two bars, which is a texture by its kind, and a groove of two bars that comes round.
    const [rise, groove] = [472, 401].map(banked)
    const first = (await call(host, 'sketch_sound', { startSec: 0, durationSec: 16, levels: [[0, 1], [1, 0]] })).sketched
    const risen = await call(host, 'fill_sketch', { sketchId: first.sketchId, soundId: rise.id })
    expect(risen.filled).toMatchObject({ startSec: 0, durationSec: 4 })
    expect(risen.filled.repeats).toBeUndefined()
    expect(risen.note).toMatch(/ends after 4 s and the sketch was 16 s, so the stroke ends with the sound/)
    // The quarter of the line drawn over it: from full down to three quarters.
    const stroke = host.arrangement.snapshot.strokes.find((entry) => entry.id === first.sketchId)!
    expect(stroke.automation).toEqual([[0, 1], [1, 0.75]])
    const second = (await call(host, 'sketch_sound', { startSec: 0, durationSec: 16 })).sketched
    const round = await call(host, 'fill_sketch', { sketchId: second.sketchId, soundId: groove.id })
    expect(round.filled).toMatchObject({ durationSec: 16, repeats: true })
    expect(round.note).toBeUndefined()
  })

  it('fills the sketch with a loop that keeps time though the page measured it as a single hit', async () => {
    const host = createTestHost()
    // A bar of hats that comes round: read alone it is taken for a hit, and it is a loop all the same.
    const hats = FACTORY_SAMPLES.find((sample) => sample.sound.number === 423)!
    expect(hats.sound.loopCrossfadeSec).toBeGreaterThan(0)
    host.page.sampleInfo = new Map([
      [hats.id, { peaks: null, durationSec: hats.sound.durationSec, analysis: { kind: 'oneshot', onsetsSec: [0], tempo: null, loop: false } }],
    ])
    const { sketched } = await call(host, 'sketch_sound', { startSec: 0, durationSec: 16 })
    const result = await call(host, 'fill_sketch', { sketchId: sketched.sketchId, soundId: hats.id })
    expect(result.filled).toMatchObject({ durationSec: 16, repeats: true })
    expect(result.note).toBeUndefined()
  })

  it('takes a sound made as long as the sketch is listed for one that fills it', async () => {
    const host = createTestHost()
    // Four beats at 72 bpm are 3.3333… s, and the tools hand seconds over to three places.
    const { sketched } = await call(host, 'sketch_sound', { startSec: 0, durationSec: 10 / 3, snap: false })
    expect(sketched.durationSec).toBe(3.333)
    const sound = await call(host, 'create_sound', {
      name: 'Two sines',
      durationSec: sketched.durationSec,
      instrument: { deviceId: 'sine' },
      notes: [{ note: 60, atSec: 0, durSec: 1 }],
    })
    const result = await call(host, 'fill_sketch', { sketchId: sketched.sketchId, soundId: sound.soundId })
    // A third of a millisecond is the rounding, not a sound that ended early: nothing is said of it.
    expect(result.note).toBeUndefined()
    expect(result.filled.durationSec).toBe(3.333)
  })

  it('refuses a sketch that is not there and a sound that is not', async () => {
    const host = createTestHost()
    const { sketched } = await call(host, 'sketch_sound', { startSec: 0, durationSec: 4 })
    expect(await refusal(host, 'fill_sketch', { sketchId: 'nope', soundId: 1 })).toMatch(/No sketch "nope".*list_sketches/)
    expect(await refusal(host, 'fill_sketch', { sketchId: sketched.sketchId, soundId: 987_654 })).toMatch(/987654/)
    // Refused, the sketch still waits.
    expect(openIds(host)).toEqual([sketched.sketchId])
    expect(host.arrangement.snapshot.strokes).toEqual([])
  })
})

describe('drop_sketches', () => {
  it('lets the named sketches go, or every one, and leaves nothing to undo', async () => {
    const host = createTestHost()
    const one = (await call(host, 'sketch_sound', { startSec: 0, durationSec: 4 })).sketched.sketchId
    const two = (await call(host, 'sketch_sound', { startSec: 8, durationSec: 4 })).sketched.sketchId
    const three = (await call(host, 'sketch_sound', { startSec: 16, durationSec: 4 })).sketched.sketchId
    expect(await call(host, 'drop_sketches', { sketchIds: [two] })).toEqual({ dropped: 1, sketches: 2 })
    expect(openIds(host)).toEqual([one, three])
    expect(await refusal(host, 'drop_sketches', { sketchIds: [two] })).toMatch(/No sketch/)
    expect(await call(host, 'drop_sketches')).toEqual({ dropped: 2, sketches: 0 })
    expect(await refusal(host, 'drop_sketches')).toMatch(/No sketches are on the field/)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('counts a sketch that is named twice once', async () => {
    const host = createTestHost()
    const one = (await call(host, 'sketch_sound', { startSec: 0, durationSec: 4 })).sketched.sketchId
    await call(host, 'sketch_sound', { startSec: 8, durationSec: 4 })
    expect(await call(host, 'drop_sketches', { sketchIds: [one, one] })).toEqual({ dropped: 1, sketches: 1 })
  })
})

describe('the Sketch tool', () => {
  it('is picked as the other tools are', async () => {
    const host = createTestHost()
    await call(host, 'set_paint_tool', { tool: 'sketch' })
    expect(host.page.tool).toBe('sketch')
  })
})
