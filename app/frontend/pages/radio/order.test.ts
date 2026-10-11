// The order the radio plays in: rounds drawn by lot, and a list that changes under them.

import { describe, expect, it } from 'vitest'

import { createOrder } from './order'
import type { RadioPiece } from './piece'

function piece(slug: string, more: Partial<RadioPiece> = {}): RadioPiece {
  return { slug, title: slug, by: 'Ada', durationSec: 200, path: `/square/${slug}`, audio: `/square/${slug}/audio`, cover: null, coverSmall: null, ...more }
}

/** The same lot every time a test runs: a small generator, good enough to shuffle with. */
function lot(seed: number) {
  let state = seed
  return () => {
    state = (state * 1664525 + 1013904223) % 4294967296
    return state / 4294967296
  }
}

const names = (pieces: (RadioPiece | null)[]) => pieces.map((one) => one?.slug)
const five = ['a', 'b', 'c', 'd', 'e'].map((slug) => piece(slug))

describe('a round', () => {
  it('is every piece once, in an order that differs from one round to the next', () => {
    const order = createOrder(five, lot(7))
    const rounds = Array.from({ length: 6 }, () => names(five.map(() => order.take())))

    for (const round of rounds) expect([...round].sort()).toEqual(['a', 'b', 'c', 'd', 'e'])
    expect(new Set(rounds.map((round) => round.join(''))).size).toBeGreaterThan(1)
  })

  it('never begins with the piece the round before it ended on', () => {
    for (let seed = 1; seed <= 200; seed += 1) {
      const order = createOrder(five.slice(0, 3), lot(seed))
      let before: string | undefined
      for (let taken = 0; taken < 30; taken += 1) {
        const slug = order.take()?.slug
        expect(slug).not.toBe(before)
        before = slug
      }
    }
  })

  it('shows the piece that is next without taking it, across the end of a round too', () => {
    const order = createOrder(five.slice(0, 2), lot(3))
    for (let taken = 0; taken < 7; taken += 1) {
      const next = order.peek()
      expect(order.peek()).toBe(next)
      expect(order.take()).toBe(next)
    }
  })

  it('shows what comes up as far ahead as is asked, into the rounds after, and takes nothing for it', () => {
    for (let seed = 1; seed <= 50; seed += 1) {
      const order = createOrder(five.slice(0, 3), lot(seed))
      const ahead = Array.from({ length: 9 }, (_, place) => order.at(place))

      for (const from of [0, 3, 6]) expect(names(ahead.slice(from, from + 3)).sort()).toEqual(['a', 'b', 'c'])
      // A round that was looked into does not begin with the piece the one before it ends on either.
      ahead.slice(1).forEach((one, place) => expect(one).not.toBe(ahead[place]))
      expect(Array.from({ length: 9 }, (_, place) => order.at(place))).toEqual(ahead)
      expect(order.peek()).toBe(ahead[0])
      expect(Array.from({ length: 9 }, () => order.take())).toEqual(ahead)
    }
  })

  it('puts the piece at the head of a round one place on in it, and only where the round is whole', () => {
    const order = createOrder(five.slice(0, 3), lot(3))
    const round = names([0, 1, 2].map((place) => order.at(place)))

    expect(order.later()).toBe(true)
    expect(names([0, 1, 2].map((place) => order.at(place)))).toEqual([round[1], round[0], round[2]])

    // A round that is under way is left as it is, and the round after is not reached into.
    order.take()
    const left = names([0, 1].map((place) => order.at(place)))
    expect(order.later()).toBe(false)
    expect(names([0, 1].map((place) => order.at(place)))).toEqual(left)

    // The round after it is whole again, drawn or not.
    order.take()
    order.take()
    expect(order.later()).toBe(true)

    expect(createOrder([], lot(3)).later()).toBe(false)
    expect(createOrder(five.slice(0, 1), lot(3)).later()).toBe(false)
  })

  it('plays one piece again and again when there is only the one, and nothing when there is none', () => {
    const one = createOrder([five[0]], lot(1))
    expect(names([one.take(), one.take(), one.peek()])).toEqual(['a', 'a', 'a'])

    const none = createOrder([], lot(1))
    expect(none.peek()).toBeNull()
    expect(none.take()).toBeNull()
    expect(none.size()).toBe(0)
  })
})

describe('a list that changes while the radio plays', () => {
  it('takes a piece that was taken down out of what is left of the round', () => {
    const order = createOrder(five, lot(5))
    const first = order.take()!
    const gone = order.peek()!
    order.update(five.filter((one) => one.slug !== gone.slug))

    const rest = names([order.take(), order.take(), order.take()])
    expect(rest).not.toContain(gone.slug)
    expect([first.slug, ...rest].sort()).toEqual(five.map((one) => one.slug).filter((slug) => slug !== gone.slug).sort())
    expect(order.size()).toBe(4)
  })

  it('puts a piece published since into the round that is under way, so it is heard before the round is out', () => {
    for (let seed = 1; seed <= 50; seed += 1) {
      const order = createOrder(five, lot(seed))
      order.take()
      order.take()
      order.update([piece('new'), ...five])

      expect(names([order.take(), order.take(), order.take(), order.take()])).toContain('new')
    }
  })

  it('puts a piece published since into every round that was looked into, and takes one that was taken down out of each', () => {
    for (let seed = 1; seed <= 50; seed += 1) {
      const order = createOrder(five.slice(0, 3), lot(seed))
      const first = order.take()!
      order.at(4)
      order.update([five[0], five[2], five[3]])

      // What is left of the round under way: one or two pieces, and the new one among them.
      const left = first.slug === 'b' ? 3 : 2
      const ahead = names(Array.from({ length: left + 3 }, (_, place) => order.at(place)))
      expect(ahead).not.toContain('b')
      expect(ahead.slice(0, left)).toContain('d')
      expect(ahead.slice(left).sort()).toEqual(['a', 'c', 'd'])
    }
  })

  it('takes a piece that stays by its address, with the words it has now', () => {
    const order = createOrder(five.slice(0, 2), () => 0.9999)
    order.update([piece('a', { title: 'A new title' }), five[1]])

    expect(order.take()?.title).toBe('A new title')
  })

  it('draws a round of the new list whole when the old round was out', () => {
    const order = createOrder(five.slice(0, 2), lot(2))
    order.take()
    order.take()
    order.update(five)

    expect(names(five.map(() => order.take())).sort()).toEqual(['a', 'b', 'c', 'd', 'e'])
  })

  it('has nothing to play once every piece was taken down', () => {
    const order = createOrder(five, lot(2))
    order.take()
    order.update([])

    expect(order.peek()).toBeNull()
  })
})
