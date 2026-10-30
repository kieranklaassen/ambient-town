// The hand's tools: what the bar of focus mode does, done by an agent. Read
// the hand, deal it, pick a slot or Any, hold, fill a slot, throw it.

import { describe, expect, it } from 'vitest'

import { HAND_KINDS } from '@/pages/live/focus-hand'
import { LOOP_LENGTH_SEC, ROOM_ROWS } from '@/pages/live/timeline-model'

import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'

// A tool's result is plain JSON; a test reads into it where it asserts.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

const ids = (hand: Row): (number | null)[] => hand.slots.map((slot: Row) => slot.soundId)

describe('get_hand', () => {
  it('reads five slots, one of each kind, each with a factory sound of that kind', async () => {
    const host = createTestHost()
    const hand = await call(host, 'get_hand')
    expect(hand.slots.map((slot: Row) => slot.slot)).toEqual([...HAND_KINDS])
    expect(hand.slots.map((slot: Row) => slot.label)).toEqual(['Drone', 'Pad', 'Texture', 'Hit', 'Phrase'])
    const sounds = host.state().sounds
    for (const slot of hand.slots) {
      const sound = sounds.find((entry) => entry.id === slot.soundId)
      expect(sound?.kind, slot.slot).toBe(slot.slot)
      expect(slot.name).toBe(sound?.name)
      expect(slot.held).toBe(false)
      // A sound of the slot's own kind says no more about its kind.
      expect(slot.soundKind).toBeUndefined()
    }
    // Any is the brush to begin with: the next stroke takes one of the five, and then another.
    expect(hand.pick).toBe('any')
    expect(ids(hand)).toContain(hand.next.soundId)
    expect(hand.then.soundId).not.toBe(hand.next.soundId)
    // The person does not see it until focus mode is on, and the answer says so.
    expect(hand.focusMode).toBe(false)
    expect(hand.note).toContain('set_layout')
    await call(host, 'set_layout', { focus: true })
    const shown = await call(host, 'get_hand')
    expect(shown.focusMode).toBe(true)
    expect(shown.note).toBeUndefined()
    // With the perform bar up in its place the hand is not seen either, and the answer says how to show it.
    await call(host, 'set_layout', { focusBar: 'perform' })
    const covered = await call(host, 'get_hand')
    expect(covered.focusMode).toBe(true)
    expect(covered.note).toContain('The perform bar is up')
    expect(covered.note).toContain('focusBar "hand"')
    await call(host, 'set_layout', { focusBar: 'hand' })
    expect((await call(host, 'get_hand')).note).toBeUndefined()
    // Reading it changed nothing.
    expect(ids(shown)).toEqual(ids(hand))
    expect(host.arrangement.strokes).toEqual([])
  })
})

describe('deal_hand', () => {
  it('gives every slot another sound of its kind, and no undo step', async () => {
    const host = createTestHost()
    const before = await call(host, 'get_hand')
    const dealt = await call(host, 'deal_hand')
    for (const [slot, id] of ids(dealt).entries()) {
      expect(id, HAND_KINDS[slot]).not.toBe(ids(before)[slot])
      expect(host.state().sounds.find((entry) => entry.id === id)?.kind).toBe(HAND_KINDS[slot])
    }
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    expect(host.arrangement.strokes).toEqual([])
  })

  it('goes through every sound of a kind before one comes round again', async () => {
    const host = createTestHost()
    const drones = host.state().sounds.filter((sound) => sound.kind === 'drone').length
    expect(drones).toBeGreaterThan(3)
    const seen = [(await call(host, 'get_hand')).slots[0].soundId]
    for (let deal = 1; deal < drones; deal += 1) seen.push((await call(host, 'deal_hand')).slots[0].soundId)
    expect(new Set(seen).size).toBe(drones)
    // And the round starts again where it began.
    expect((await call(host, 'deal_hand')).slots[0].soundId).toBe(seen[0])
  })

  it('leaves a held slot as it is', async () => {
    const host = createTestHost()
    const before = await call(host, 'set_hand', { slot: 'pad', held: true })
    expect(before.slots[1].held).toBe(true)
    const dealt = await call(host, 'deal_hand')
    expect(dealt.slots[1].soundId).toBe(before.slots[1].soundId)
    expect(dealt.slots[1].held).toBe(true)
    expect(dealt.slots[0].soundId).not.toBe(before.slots[0].soundId)
    // Let go, it is dealt again.
    await call(host, 'set_hand', { slot: 'pad', held: false })
    expect((await call(host, 'deal_hand')).slots[1].soundId).not.toBe(before.slots[1].soundId)
  })
})

describe('set_hand', () => {
  it('makes one slot the brush, and Any again', async () => {
    const host = createTestHost()
    const picked = await call(host, 'set_hand', { pick: 'texture' })
    expect(picked.pick).toBe('texture')
    expect(picked.next).toEqual({ slot: 'texture', soundId: picked.slots[2].soundId, name: picked.slots[2].name })
    expect(picked.then).toBeUndefined()
    const any = await call(host, 'set_hand', { pick: 'any' })
    expect(any.pick).toBe('any')
    expect(any.then).toBeDefined()
  })

  it('skips the sound Any has come to, and only with Any', async () => {
    const host = createTestHost()
    const before = await call(host, 'get_hand')
    const skipped = await call(host, 'set_hand', { skip: true })
    expect(skipped.next).toEqual(before.then)
    await call(host, 'set_hand', { pick: 'drone' })
    expect(await refusal(host, 'set_hand', { skip: true })).toContain('needs pick "any"')
    // Named together, Any is picked and one sound passed over.
    const together = await call(host, 'set_hand', { pick: 'any', skip: true })
    expect(together.pick).toBe('any')
    expect(together.next).not.toEqual(skipped.next)
  })

  it('puts a sound in a slot, whatever its kind, and can make it the brush in the same call', async () => {
    const host = createTestHost()
    const bell = host.state().sounds.find((sound) => sound.kind === 'oneshot')!
    const hand = await call(host, 'set_hand', { slot: 'drone', soundId: bell.id, pick: 'drone' })
    expect(hand.slots[0]).toMatchObject({ slot: 'drone', soundId: bell.id, name: bell.name, soundKind: 'oneshot' })
    expect(hand.pick).toBe('drone')
    expect(hand.next.soundId).toBe(bell.id)
    // What was put there by hand goes when the slot is dealt again.
    expect((await call(host, 'deal_hand')).slots[0].soundKind).toBeUndefined()
  })

  it('takes a sound that was just made: what New on the bar does', async () => {
    const host = createTestHost()
    const made = await call(host, 'generate_sound', { kind: 'pad', seed: 11 })
    const hand = await call(host, 'set_hand', { slot: 'pad', soundId: made.soundId })
    expect(hand.slots[1].soundId).toBe(made.soundId)
    expect(hand.slots[1].soundKind).toBeUndefined()
  })

  it('says what is missing, and changes nothing then', async () => {
    const host = createTestHost()
    const before = await call(host, 'get_hand')
    expect(await refusal(host, 'set_hand', { held: true })).toContain('give slot with them')
    expect(await refusal(host, 'set_hand', { soundId: before.slots[0].soundId })).toContain('give slot with them')
    expect(await refusal(host, 'set_hand', { slot: 'pad' })).toContain('give one of them')
    expect(await refusal(host, 'set_hand', { slot: 'pad', soundId: 12 })).toContain('There is no sound 12')
    expect(await refusal(host, 'set_hand', { pick: 'bell' })).toContain('do not fit set_hand')
    expect(await call(host, 'get_hand')).toEqual(before)
  })

  it('refuses a skip that is not about Any before it holds, fills or picks', async () => {
    const host = createTestHost()
    await call(host, 'set_hand', { pick: 'pad' })
    const before = await call(host, 'get_hand')
    const hit = host.state().sounds.find((sound) => sound.kind === 'oneshot')!
    expect(await refusal(host, 'set_hand', { slot: 'drone', held: true, skip: true })).toContain('Nothing was changed')
    expect(await refusal(host, 'set_hand', { pick: 'texture', skip: true })).toContain('Nothing was changed')
    expect(await refusal(host, 'set_hand', { slot: 'melodic', soundId: hit.id, skip: true })).toContain('Nothing was changed')
    expect(await call(host, 'get_hand')).toEqual(before)
    // With Any named in the same call it is a skip: the sound that was next is passed over.
    const any = await call(host, 'set_hand', { pick: 'any' })
    const skipped = await call(host, 'set_hand', { pick: 'any', skip: true })
    expect(skipped.next).toEqual(any.then)
  })
})

describe('scatter_hand', () => {
  it('throws the hand onto the field in one undo step and starts the loop', async () => {
    const host = createTestHost()
    const hand = await call(host, 'get_hand')
    const thrown = await call(host, 'scatter_hand', { throw: 3 })
    expect(thrown.scattered.length).toBeGreaterThanOrEqual(5)
    expect(thrown.total).toBe(thrown.scattered.length)
    expect(thrown.tookBackTheLast).toBe(false)
    expect(thrown.throw).toBe(3)
    expect(thrown.transport).toBe('playing')
    expect(thrown.note).toBeUndefined()
    // Every sound of the hand is on the field, and nothing else.
    expect(new Set(thrown.scattered.map((stroke: Row) => stroke.soundId))).toEqual(new Set(ids(hand)))
    for (const stroke of thrown.scattered) {
      expect(stroke.startSec).toBeGreaterThanOrEqual(0)
      expect(stroke.startSec + stroke.durationSec).toBeLessThanOrEqual(LOOP_LENGTH_SEC + 1e-6)
      expect(stroke.row + stroke.rows).toBeLessThanOrEqual(ROOM_ROWS)
    }
    // Each sound has its strip in the mix.
    expect(host.arrangement.snapshot.sounds.length).toBe(5)
    // One step takes all of it back.
    await call(host, 'undo')
    expect(host.arrangement.strokes).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('lays the same strokes for the same throw of the same hand', async () => {
    const places = async () => {
      const host = createTestHost()
      const thrown = await call(host, 'scatter_hand', { throw: 21 })
      return thrown.scattered.map((stroke: Row) => [stroke.soundId, stroke.startSec, stroke.durationSec, stroke.row, stroke.rows])
    }
    expect(await places()).toEqual(await places())
  })

  it('adds to what is there, and with again throws the last one another way in its place', async () => {
    const host = createTestHost()
    const first = await call(host, 'scatter_hand', { throw: 1 })
    const added = await call(host, 'scatter_hand', { throw: 2 })
    expect(added.tookBackTheLast).toBe(false)
    expect(added.total).toBe(first.scattered.length + added.scattered.length)

    const again = await call(host, 'scatter_hand', { throw: 4, again: true })
    expect(again.tookBackTheLast).toBe(true)
    expect(again.total).toBe(first.scattered.length + again.scattered.length)
    // The throw that was taken back is gone for good: undo goes to the first one, redo brings nothing of it.
    const firstIds = first.scattered.map((stroke: Row) => stroke.strokeId ?? stroke.id).sort()
    await call(host, 'undo')
    expect(host.arrangement.strokes.map((stroke) => stroke.id).sort()).toEqual(firstIds)

    // After anything else, again has nothing to take back and the throw adds.
    await call(host, 'redo')
    await call(host, 'set_tempo', { bpm: 90 })
    await call(host, 'remove_strokes', { strokeIds: [host.arrangement.strokes[0].id] })
    const later = await call(host, 'scatter_hand', { again: true })
    expect(later.tookBackTheLast).toBe(false)
  })

  // On a remote the throw before is the main station's to take back: the page answers at once with nothing laid and with the throw that follows.
  it('waits for the throw that follows a take-back made elsewhere, and answers with that one', async () => {
    const host = createTestHost()
    const own = host.scatterHand.bind(host)
    host.scatterHand = (options) => ({ laid: [], again: false, throw: 0, later: Promise.resolve().then(() => ({ ...own({ ...options, again: false }), again: true })) })
    const thrown = await call(host, 'scatter_hand', { throw: 5, again: true })
    expect(thrown.scattered.length).toBeGreaterThan(0)
    expect(thrown.throw).toBe(5)
    expect(thrown.tookBackTheLast).toBe(true)
    expect(thrown.note).toBeUndefined()
  })

  it('says so when the throw before was not taken back there, and lays nothing', async () => {
    const host = createTestHost()
    host.scatterHand = () => ({ laid: [], again: false, throw: 0, later: Promise.resolve(null) })
    expect(await refusal(host, 'scatter_hand', { again: true })).toMatch(/was not taken back/)
    expect(host.arrangement.strokes).toHaveLength(0)
  })

  it('takes back only its own throw: one that was undone leaves what came after it alone', async () => {
    const host = createTestHost()
    await call(host, 'scatter_hand', { throw: 1 })
    await call(host, 'undo')
    const sound = host.state().sounds[0]
    await call(host, 'add_strokes', { strokes: [{ soundId: sound.id, startSec: 0, durationSec: 2, row: 22, rows: 1 }] })
    const mine = host.arrangement.strokes.map((stroke) => stroke.id)
    expect(mine).toHaveLength(1)
    const again = await call(host, 'scatter_hand', { throw: 2, again: true })
    expect(again.tookBackTheLast).toBe(false)
    expect(host.arrangement.strokes.map((stroke) => stroke.id)).toContain(mine[0])
    expect(again.total).toBe(again.scattered.length + 1)
    // The throw itself is one step, and the stroke is still there under it.
    await call(host, 'undo')
    expect(host.arrangement.strokes.map((stroke) => stroke.id)).toEqual(mine)
  })

  it('lands on nothing that is there, and says so when the field has no room', async () => {
    const host = createTestHost()
    const sound = host.state().sounds[0]
    // The whole field, every row: three strokes four rows tall on each band of rows.
    const strokes = []
    for (let row = 0; row < ROOM_ROWS; row += 4) {
      strokes.push({ soundId: sound.id, startSec: 0, durationSec: LOOP_LENGTH_SEC, row, rows: 4 })
    }
    await call(host, 'add_strokes', { strokes })
    const thrown = await call(host, 'scatter_hand')
    expect(thrown.scattered).toEqual([])
    expect(thrown.note).toContain('no room left')
    expect(thrown.total).toBe(strokes.length)
  })
})
