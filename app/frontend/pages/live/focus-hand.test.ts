import { describe, expect, it } from 'vitest'

import {
  HAND_KINDS,
  HAND_SIZE,
  HAND_STORAGE_KEY,
  Hand,
  anySlot,
  bagOf,
  brushSlot,
  dealHand,
  emptyHand,
  fillHand,
  parseHand,
  type HandSound,
} from './focus-hand'

/** `each` sounds of every kind the hand holds, and two beats it has no slot for. */
function library(each = 4): HandSound[] {
  const sounds: HandSound[] = []
  HAND_KINDS.forEach((kind, slot) => {
    for (let index = 0; index < each; index += 1) {
      const id = (slot + 1) * 100 + index
      sounds.push({ id, name: `${kind} ${index + 1}`, url: `factory:${id}`, kind })
    }
  })
  sounds.push({ id: 901, name: 'beat 1', url: 'factory:901', kind: 'beat' }, { id: 902, name: 'beat 2', url: 'factory:902', kind: 'beat' })
  return sounds
}

function memory(initial: Record<string, string> = {}) {
  const kept = new Map(Object.entries(initial))
  return {
    kept,
    getItem: (key: string) => kept.get(key) ?? null,
    setItem: (key: string, value: string) => void kept.set(key, value),
    removeItem: (key: string) => void kept.delete(key),
  }
}

describe('the hand as it is dealt', () => {
  it('holds one sound of each kind, in the order of its slots', () => {
    const sounds = library()
    const hand = fillHand(emptyHand(7), sounds)
    expect(hand.ids).toHaveLength(HAND_SIZE)
    hand.ids.forEach((id, slot) => {
      expect(sounds.find((sound) => sound.id === id)?.kind).toBe(HAND_KINDS[slot])
    })
  })

  it('is the same hand for the same seed, however the sounds are listed', () => {
    const sounds = library()
    expect(fillHand(emptyHand(7), sounds).ids).toEqual(fillHand(emptyHand(7), [...sounds].reverse()).ids)
  })

  it('goes through every sound of a kind before one comes round again', () => {
    const sounds = library(6)
    let hand = fillHand(emptyHand(11), sounds)
    const seen = [hand.ids[0]]
    for (let deal = 1; deal < 6; deal += 1) {
      hand = dealHand(hand, sounds)
      seen.push(hand.ids[0])
    }
    expect(new Set(seen).size).toBe(6)
    // The seventh is the first again.
    expect(dealHand(hand, sounds).ids[0]).toBe(seen[0])
  })

  it('changes every slot on a deal, and none that is held', () => {
    const sounds = library()
    const first = { ...fillHand(emptyHand(3), sounds), held: [false, true, false, false, true] }
    const next = dealHand(first, sounds)
    next.ids.forEach((id, slot) => {
      if (first.held[slot]) expect(id).toBe(first.ids[slot])
      else expect(id).not.toBe(first.ids[slot])
    })
  })

  it('leaves a slot empty when there is no sound of its kind, and keeps the only one there is', () => {
    const sounds = library(1).filter((sound) => sound.kind !== 'texture')
    const hand = fillHand(emptyHand(5), sounds)
    expect(hand.ids[2]).toBeNull()
    const next = dealHand(hand, sounds)
    expect(next.ids[2]).toBeNull()
    expect(next.ids[0]).toBe(hand.ids[0])
  })

  it('gives a slot another sound when its own is no longer listed, and leaves the rest', () => {
    const sounds = library()
    const hand = fillHand(emptyHand(9), sounds)
    const without = sounds.filter((sound) => sound.id !== hand.ids[1])
    const next = fillHand(hand, without)
    expect(next.ids[1]).not.toBe(hand.ids[1])
    expect(without.find((sound) => sound.id === next.ids[1])?.kind).toBe('pad')
    expect(next.ids.filter((_, slot) => slot !== 1)).toEqual(hand.ids.filter((_, slot) => slot !== 1))
    // Nothing gone: the very same hand, so nothing is stored or drawn again.
    expect(fillHand(hand, sounds)).toBe(hand)
  })

  it('does not deal a sound put in the slot by hand straight back into it', () => {
    const sounds = library()
    const hand = fillHand(emptyHand(4), sounds)
    const bag = bagOf(sounds, 0, hand.seed)
    // The sound the next deal would bring is put there now.
    const put = { ...hand, ids: hand.ids.map((id, slot) => (slot === 0 ? bag[1].id : id)) }
    expect(dealHand(put, sounds).ids[0]).toBe(bag[2].id)
  })
})

describe('a sound that is made later', () => {
  it('takes a place in its kind\'s ring and moves none of the others', () => {
    for (const seed of [1, 7, 21, 44]) {
      const sounds = library(8)
      let hand = fillHand(emptyHand(seed), sounds)
      const heard = [hand.ids[1]]
      for (let deal = 0; deal < 3; deal += 1) heard.push((hand = dealHand(hand, sounds)).ids[1])
      // A ninth pad, as New or a sketch with words makes one.
      const more = [...sounds, { id: 777, name: 'pad 9', url: 'made:777', kind: 'pad' as const }]
      hand = fillHand(hand, more)
      expect(hand.ids[1], `seed ${seed}`).toBe(heard[3])
      const order = (list: readonly HandSound[]) => bagOf(list, 1, seed).map((sound) => sound.id)
      expect(order(more).filter((id) => id !== 777)).toEqual(order(sounds))
      // Dealing on reaches every pad that was not heard yet before one that was comes round again. The new one
      // is met where its lot stands: on the way, or behind the slot, and then on the next time round.
      const rest: (number | null)[] = []
      while ((hand = dealHand(hand, more)).ids[1] !== heard[0] && rest.length < 20) rest.push(hand.ids[1])
      expect(new Set(rest).size, `seed ${seed}`).toBe(rest.length)
      expect(rest.filter((id) => heard.includes(id))).toEqual(heard.filter((id) => id === 777))
      expect(rest.filter((id) => id !== 777)).toHaveLength(4)
      // And the round after that is all nine.
      const round = [hand.ids[1]]
      for (let deal = 0; deal < 8; deal += 1) round.push((hand = dealHand(hand, more)).ids[1])
      expect(new Set(round).size, `seed ${seed}`).toBe(9)
    }
  })

  it('leaves the slot standing where it was when its sound is deleted', () => {
    const sounds = library(5)
    let hand = fillHand(emptyHand(3), sounds)
    hand = dealHand(hand, sounds)
    const bag = bagOf(sounds, 2, hand.seed).map((sound) => sound.id)
    const stood = bag.indexOf(hand.ids[2]!)
    const fewer = sounds.filter((sound) => sound.id !== hand.ids[2])
    // The slot gets the one that came after it, and the walk goes on from there.
    expect(fillHand(hand, fewer).ids[2]).toBe(bag[(stood + 1) % bag.length])
  })
})

describe('Any', () => {
  it('takes two slots in turn, never one twice running, whatever the lots', () => {
    const sounds = library().filter((sound) => sound.kind === 'pad' || sound.kind === 'drone')
    for (let seed = 1; seed <= 12; seed += 1) {
      const hand = fillHand(emptyHand(seed), sounds)
      const slots = Array.from({ length: 24 }, (_, stroke) => anySlot(hand, stroke))
      slots.forEach((slot, index) => {
        if (index > 0) expect(slot, `seed ${seed}, stroke ${index}`).not.toBe(slots[index - 1])
      })
    }
  })

  it('takes every slot once a round, and never the same one twice running', () => {
    const hand = fillHand(emptyHand(21), library())
    const slots = Array.from({ length: 50 }, (_, stroke) => anySlot(hand, stroke))
    for (let round = 0; round < 10; round += 1) {
      expect([...slots.slice(round * 5, round * 5 + 5)].sort()).toEqual([0, 1, 2, 3, 4])
    }
    slots.forEach((slot, index) => {
      if (index > 0) expect(slot).not.toBe(slots[index - 1])
    })
  })

  it('goes round the slots that have a sound', () => {
    const sounds = library().filter((sound) => sound.kind === 'pad' || sound.kind === 'drone')
    const hand = fillHand(emptyHand(2), sounds)
    const slots = new Set(Array.from({ length: 12 }, (_, stroke) => anySlot(hand, stroke)))
    expect([...slots].sort()).toEqual([0, 1])
    expect(anySlot(fillHand(emptyHand(2), []))).toBeNull()
  })

  it('is the brush while it is picked, and a picked slot is while it is', () => {
    const hand = fillHand(emptyHand(8), library())
    expect(brushSlot(hand)).toBe(anySlot(hand))
    expect(brushSlot({ ...hand, pick: 3 })).toBe(3)
    expect(brushSlot({ ...hand, pick: 3, ids: hand.ids.map((id, slot) => (slot === 3 ? null : id)) })).toBeNull()
  })
})

describe('the stored hand', () => {
  it('comes back as it was', () => {
    const hand = { ...fillHand(emptyHand(6), library()), pick: 2 as const, strokes: 9, held: [true, false, false, false, false] }
    expect(parseHand(JSON.stringify(hand))).toEqual(hand)
  })

  it('is not taken from anything else', () => {
    expect(parseHand(null)).toBeNull()
    expect(parseHand('nonsense')).toBeNull()
    expect(parseHand(JSON.stringify({ seed: 1, turns: [0], ids: [], held: [] }))).toBeNull()
    expect(parseHand(JSON.stringify({ ...emptyHand(1), ids: [1, 2, 'x', 4, 5] }))).toBeNull()
    expect(parseHand(JSON.stringify({ ...emptyHand(1), dealt: [1, 2] }))).toBeNull()
    // A hand kept before the rings were stands where its sounds are.
    const { dealt: _dealt, ...older } = { ...emptyHand(1), ids: [1, 2, 3, 4, 5] }
    expect(parseHand(JSON.stringify(older))?.dealt).toEqual([1, 2, 3, 4, 5])
    // A pick that names no slot is Any.
    expect(parseHand(JSON.stringify({ ...emptyHand(1), pick: 12 }))?.pick).toBe('any')
  })

  it('is taken with a file of a local folder in a slot: its id is below zero', () => {
    const hand = { ...fillHand(emptyHand(6), library()), held: [false, true, false, false, false] }
    const put = { ...hand, ids: hand.ids.map((id, slot) => (slot === 4 ? -1 : id)) }
    expect(parseHand(JSON.stringify(put))).toEqual(put)
    // Still a whole number, and still nothing else.
    expect(parseHand(JSON.stringify({ ...put, ids: put.ids.map((id) => (id === -1 ? -1.5 : id)) }))).toBeNull()
    expect(parseHand(JSON.stringify({ ...put, seed: -1 }))).toBeNull()
  })
})

describe('Hand', () => {
  it('fills from the sounds it is given, tells who listens, and keeps itself', () => {
    const storage = memory()
    const hand = new Hand(storage, () => 5)
    let told = 0
    hand.onChange(() => (told += 1))
    hand.setSounds(library())
    expect(told).toBe(1)
    expect(hand.hand().map((sound) => sound?.kind)).toEqual([...HAND_KINDS])
    expect(parseHand(storage.kept.get(HAND_STORAGE_KEY))).toEqual(hand.snapshot)

    // The next visit finds the same hand.
    const again = new Hand(storage, () => 99)
    again.setSounds(library())
    expect(again.snapshot).toEqual(hand.snapshot)
  })

  it('picks a slot, holds it through a deal, and takes a sound put in it', () => {
    const hand = new Hand(null, () => 5)
    hand.setSounds(library())
    hand.pick(1)
    expect(hand.brush()?.kind).toBe('pad')
    hand.hold(1, true)
    const held = hand.sound(1)
    hand.deal()
    expect(hand.sound(1)).toBe(held)
    expect(hand.put(4, 901)).toBe(true)
    expect(hand.sound(4)?.name).toBe('beat 1')
    expect(hand.put(4, 12345)).toBe(false)
  })

  it('keeps the rest of the hand over a visit when one slot holds a file of a local folder', () => {
    const storage = memory()
    const hand = new Hand(storage, () => 5)
    // A file of a local folder is listed with no kind, under an id that counts down from minus one.
    hand.setSounds([...library(), { id: -1, name: 'field', url: 'blob:field', kind: null }])
    hand.hold(1, true)
    hand.pick(2)
    expect(hand.put(4, -1)).toBe(true)

    // The next visit has no folder open: that one slot is dealt again, and the others stand as they were.
    const again = new Hand(storage, () => 99)
    again.setSounds(library())
    expect(again.snapshot.seed).toBe(5)
    expect(again.snapshot.ids.slice(0, 4)).toEqual(hand.snapshot.ids.slice(0, 4))
    expect(again.snapshot.held).toEqual([false, true, false, false, false])
    expect(again.snapshot.pick).toBe(2)
  })

  it('moves Any on with each stroke, and does not pick an empty slot', () => {
    const hand = new Hand(null, () => 5)
    hand.setSounds(library().filter((sound) => sound.kind !== 'drone'))
    hand.pick(0)
    expect(hand.snapshot.pick).toBe('any')
    const first = hand.brush()
    hand.turn()
    expect(hand.brush()).not.toBe(first)
  })
})
