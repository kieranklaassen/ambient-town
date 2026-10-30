// The radio, against stand-ins for its two audio elements and for the mix: a deck keeps its
// source, its time and whether it is paused, and says what an element says only when a test
// tells it to. The mix writes down the fades it is asked for.

import { describe, expect, it } from 'vitest'

import type { RadioPiece } from './piece'
import {
  createRadio,
  CROSSFADE_SECONDS,
  CUE_SECONDS,
  RETRY_SECONDS,
  SKIP_SECONDS,
  SPARE_SECONDS,
  TURN_SECONDS,
  type Opener,
  type Readiness,
} from './radio'

class Deck extends EventTarget {
  currentTime = 0
  duration = NaN
  paused = true
  ended = false
  preload = 'none'
  /** How many times it was told to play. */
  plays = 0
  /** What the browser would refuse a play with. */
  refusal: Error | null = null
  /** The playable piece it was handed to play live, in place of a file. */
  opened: RadioPiece | null = null
  /** How many times it was told it is done with what it holds. */
  letGone = 0
  /** How many times it was told of a press in which it has no file to play. */
  presses = 0
  #src = ''

  get src() {
    return this.#src
  }

  /** A new source starts paused at its beginning, as an element's does. */
  set src(source: string) {
    this.#src = source
    this.opened = null
    this.paused = true
    this.ended = false
    this.currentTime = 0
    this.duration = NaN
  }

  /** A piece played live starts stopped too, has no file and has no end. */
  open(piece: RadioPiece) {
    this.src = ''
    this.opened = piece
    this.duration = Infinity
  }

  letGo() {
    this.letGone += 1
    this.opened = null
  }

  pressed() {
    this.presses += 1
  }

  play(): Promise<void> {
    this.plays += 1
    if (this.refusal) return Promise.reject(this.refusal)
    this.paused = false
    return Promise.resolve()
  }

  pause() {
    this.paused = true
  }

  says(event: string) {
    this.dispatchEvent(new Event(event))
  }

  /** The element has read its file, which is so long, and stands here in it. */
  stands(at: number, of: number) {
    this.duration = of
    this.currentTime = at
    this.says('timeupdate')
  }

  /** It has played to its end. */
  ends() {
    this.currentTime = this.duration
    this.ended = true
    this.says('ended')
  }
}

function piece(slug: string, durationSec = 200): RadioPiece {
  return { slug, title: slug, by: 'Ada', durationSec, path: `/square/${slug}`, audio: `/square/${slug}/audio`, cover: null, coverSmall: null }
}

/** A playable piece published with no audio beside it: the radio plays the piece itself. */
function playable(slug: string): RadioPiece {
  return { ...piece(slug), audio: null, file: `/square/${slug}/piece` }
}

/**
 * A stand-in for what makes playable pieces ready: it writes down which piece it was last
 * asked for, and says of each piece what a test told it to. A piece nobody spoke of is
 * still on its way, and so is one that was let go of and asked for again: it is opened
 * anew, until a test says how that went.
 */
function wings(states: Record<string, Readiness> = {}) {
  const says = new Map(Object.entries(states))
  const wanted: (string | null)[] = []
  const opener: Opener = {
    want(piece) {
      const slug = piece?.slug ?? null
      if (wanted.length === 0 ? slug === null : wanted.at(-1) === slug) return
      if (slug !== null && wanted.at(-1) === null && wanted.at(-2) === slug) says.delete(slug)
      wanted.push(slug)
    },
    state: (piece) => says.get(piece.slug) ?? 'opening',
  }
  return { opener, says, wanted }
}

const [first, second, third] = [piece('first'), piece('second'), piece('third')]
const list = [first, second, third]

/** A lot that leaves every round in the order of the list. */
const inOrder = () => 0.9999

/** A lot from a seed: the same rounds each time it is drawn, and other rounds for another seed. */
function lot(seed: number) {
  let at = seed
  return () => {
    at = (at + 0x6d2b79f5) | 0
    let mixed = Math.imul(at ^ (at >>> 15), 1 | at)
    mixed = (mixed + Math.imul(mixed ^ (mixed >>> 7), 61 | mixed)) ^ mixed
    return ((mixed ^ (mixed >>> 14)) >>> 0) / 4294967296
  }
}

/**
 * A radio with stand-ins for its decks and its mix. With no turn named, a piece plays once,
 * whole, which is what everything but the turn's own tests is about.
 */
function rig(
  pieces: RadioPiece[] = list,
  {
    exact = true,
    turn = null as number | null,
    opener = undefined as Opener | undefined,
    clock = undefined as (() => number) | undefined,
    random = inOrder,
  } = {},
) {
  const decks = [new Deck(), new Deck()]
  const fades: [deck: number, to: number, seconds: number][] = []
  const mix = {
    woken: 0,
    wake() {
      this.woken += 1
      return exact
    },
    fade: (deck: number, to: number, seconds: number) => void fades.push([deck, to, seconds]),
  }
  /** What was asked to be called back, and has not been taken back. */
  const due = new Set<{ then: () => void; seconds: number }>()
  const later = (then: () => void, seconds: number) => {
    const call = { then, seconds }
    due.add(call)
    return () => void due.delete(call)
  }
  const radio = createRadio(pieces, { random, later, turn: () => turn, ...(opener ? { opener } : {}), ...(clock ? { clock } : {}) })
  radio.attach(decks, mix)
  /** Where each deck's level was last sent. */
  const levels = () => [0, 1].map((deck) => fades.findLast((fade) => fade[0] === deck)?.[1])
  const passes = () => {
    for (const call of [...due]) {
      due.delete(call)
      call.then()
    }
  }
  return { radio, decks, mix, fades, due, levels, passes }
}

/** Lets the answers to `play()` be heard. */
const settle = () => new Promise<void>((done) => setTimeout(done))

/** Tuned in, with the first piece sounding on the first deck. */
function tuned(
  pieces?: RadioPiece[],
  options?: { exact?: boolean; turn?: number | null; opener?: Opener; clock?: () => number; random?: () => number },
) {
  const made = rig(pieces, options)
  made.radio.play()
  made.decks[0].says('playing')
  return made
}

describe('tuning in', () => {
  it('asks nothing of the server until the press', () => {
    const { radio, decks, mix } = rig()

    expect(decks.map((deck) => deck.src)).toEqual(['', ''])
    expect(mix.woken).toBe(0)
    expect(radio.onAir()).toEqual({ now: null, next: first, status: 'off', failed: false, count: 3 })
  })

  it('plays the first piece at full level, and is loading until the element says it plays', () => {
    const { radio, decks, mix, levels } = rig()

    radio.play()
    expect(mix.woken).toBe(1)
    expect(decks[0].src).toBe(first.audio)
    expect(decks[0].paused).toBe(false)
    expect(levels()).toEqual([1, 0])
    expect(radio.onAir()).toEqual({ now: first, next: second, status: 'loading', failed: false, count: 3 })

    decks[0].says('playing')
    expect(radio.onAir().status).toBe('playing')
  })

  it('hands the other deck the next piece in the same press, plays it silent and stops it, so it may play later without one', async () => {
    const { radio, decks } = rig()

    radio.play()
    expect(decks[1].src).toBe(second.audio)
    expect(decks[1].preload).toBe('auto')
    expect(decks[1].plays).toBe(1)

    await settle()
    expect(decks[1].paused).toBe(true)
    expect(radio.onAir().now).toBe(first)
  })

  it('does nothing where nothing is published', () => {
    const { radio, decks } = rig([])

    radio.play()
    expect(decks[0].src).toBe('')
    expect(radio.onAir()).toEqual({ now: null, next: null, status: 'off', failed: false, count: 0 })
  })

  it('tells whoever listens of a change, and of nothing that changes nothing', () => {
    const { radio, decks } = rig()
    let told = 0
    const stop = radio.subscribe(() => (told += 1))

    radio.play()
    decks[0].says('playing')
    decks[0].says('playing')
    expect(told).toBe(2)

    stop()
    radio.pause()
    expect(told).toBe(2)
  })
})

describe('one piece into the next', () => {
  it('starts the next piece under the playing one as it nears its end, and crosses them over what is left', async () => {
    const { radio, decks, fades, levels } = tuned()
    await settle()
    fades.length = 0

    decks[0].stands(150, 200)
    expect(radio.onAir().now).toBe(first)

    decks[0].stands(200 - CROSSFADE_SECONDS + 0.5, 200)
    expect(decks[1].src).toBe(second.audio)
    expect(decks[1].paused).toBe(false)
    expect(decks[0].paused).toBe(false)
    expect(fades).toEqual([
      [1, 0, 0],
      [1, 1, CROSSFADE_SECONDS - 0.5],
      [0, 0, CROSSFADE_SECONDS - 0.5],
    ])
    expect(levels()).toEqual([0, 1])
    expect(radio.onAir()).toEqual({ now: second, next: third, status: 'playing', failed: false, count: 3 })
  })

  it('goes on from deck to deck, round after round', async () => {
    const { radio, decks } = tuned()
    await settle()

    const heard = [radio.onAir().now?.slug]
    for (let turn = 0; turn < 5; turn += 1) {
      const live = decks[turn % 2]
      live.stands(190, 200)
      decks[(turn + 1) % 2].says('playing')
      live.ends()
      heard.push(radio.onAir().now?.slug)
    }

    expect(heard).toEqual(['first', 'second', 'third', 'first', 'second', 'third'])
    expect(radio.onAir().status).toBe('playing')
  })

  it('stops the piece that went down when it ends, and leaves the one that came up alone', async () => {
    const { radio, decks, levels, passes } = tuned()
    await settle()
    decks[0].stands(190, 200)

    decks[0].ends()
    passes()
    expect(decks[0].paused).toBe(true)
    expect(decks[1].paused).toBe(false)
    expect(levels()).toEqual([0, 1])
    expect(radio.onAir().now).toBe(second)
  })

  it('hands the idle deck the piece after that only as the playing one nears its own crossfade', async () => {
    const { decks } = tuned()
    await settle()
    decks[0].stands(190, 200)
    decks[1].says('playing')
    decks[0].ends()

    decks[1].stands(200 - CROSSFADE_SECONDS - CUE_SECONDS - 5, 200)
    expect(decks[0].src).toBe(first.audio)

    decks[1].stands(200 - CROSSFADE_SECONDS - CUE_SECONDS + 1, 200)
    expect(decks[0].src).toBe(third.audio)
    expect(decks[0].paused).toBe(true)
  })

  it('takes a quarter of a short piece for its crossfade, and goes by the length the element reads over the server\'s', async () => {
    const { radio, decks } = tuned([piece('short', 500), second])
    await settle()

    decks[0].stands(14, 20)
    expect(radio.onAir().now?.slug).toBe('short')

    decks[0].stands(15.2, 20)
    expect(radio.onAir().now).toBe(second)
  })

  it('plays the next piece at once and at full level when a piece ends that was never told of its end coming', async () => {
    const { radio, decks, levels } = tuned()
    await settle()

    decks[0].duration = 200
    decks[0].ends()
    expect(decks[1].src).toBe(second.audio)
    expect(decks[1].paused).toBe(false)
    expect(decks[0].paused).toBe(true)
    expect(levels()).toEqual([0, 1])
    expect(radio.onAir()).toMatchObject({ now: second, status: 'loading' })
  })

  it('crosses a single piece into itself', async () => {
    const { radio, decks } = tuned([first])
    await settle()

    decks[0].stands(190, 200)
    expect(decks[1].src).toBe(first.audio)
    expect(decks[1].paused).toBe(false)
    expect(radio.onAir()).toMatchObject({ now: first, next: first })
  })

  it('says how long until the next piece begins to come up', async () => {
    const { radio, decks } = tuned()
    expect(radio.untilNext()).toBe(200 - CROSSFADE_SECONDS)

    await settle()
    decks[0].stands(100, 240)
    expect(radio.untilNext()).toBe(240 - CROSSFADE_SECONDS - 100)
    expect(radio.seconds()).toBe(100)
    expect(radio.length()).toBe(240)
  })
})

describe('a turn on the air', () => {
  const long = piece('long', 600)
  const short = piece('short', 60)

  it('is drawn for each piece between three minutes and six', () => {
    expect(TURN_SECONDS).toEqual({ shortest: 180, longest: 360 })

    for (const [lot, turn] of [
      [0, 180],
      [0.5, 270],
      [0.25, 225],
    ]) {
      const decks = [new Deck(), new Deck()]
      const radio = createRadio([long], { random: () => lot })
      radio.attach(decks, { wake: () => true, fade: () => {} })
      radio.play()

      // A piece of ten minutes is on the air for its turn.
      expect(radio.length()).toBe(turn)
    }
  })

  it('is drawn anew for the piece that follows, by itself or at a Skip', async () => {
    const turns = [200, 300, 250]
    const decks = [new Deck(), new Deck()]
    const radio = createRadio([long, piece('other', 900), piece('third', 900)], { random: inOrder, turn: () => turns.shift()! })
    radio.attach(decks, { wake: () => true, fade: () => {} })
    radio.play()
    decks[0].says('playing')
    await settle()
    expect(radio.length()).toBe(200)

    decks[0].stands(190, 600)
    expect(radio.onAir().now?.slug).toBe('other')
    decks[1].stands(5, 900)
    expect(radio.length()).toBe(300)

    radio.skip()
    expect(radio.onAir().now?.slug).toBe('third')
    decks[0].stands(1, 900)
    expect(radio.length()).toBe(250)
    expect(radio.seconds()).toBe(1)
  })

  it('ends a piece that is longer than its turn there: the next comes up under it as the turn runs out', async () => {
    const { radio, decks, fades, levels, passes } = tuned([long, second], { turn: 200 })
    await settle()
    fades.length = 0

    decks[0].stands(200 - CROSSFADE_SECONDS - CUE_SECONDS - 5, 600)
    expect(decks[1].src).toBe(second.audio)
    expect(decks[1].paused).toBe(true)

    decks[0].stands(200 - CROSSFADE_SECONDS - 1, 600)
    expect(radio.onAir().now).toBe(long)
    expect(fades).toEqual([])

    decks[0].stands(200 - CROSSFADE_SECONDS + 0.5, 600)
    expect(radio.onAir().now).toBe(second)
    expect(decks[1].paused).toBe(false)
    expect(fades).toEqual([
      [1, 0, 0],
      [1, 1, CROSSFADE_SECONDS - 0.5],
      [0, 0, CROSSFADE_SECONDS - 0.5],
    ])

    // It does not come to its own end: it is stopped when it has gone down.
    passes()
    expect(decks[0].paused).toBe(true)
    expect(levels()).toEqual([0, 1])
  })

  it('begins a piece that is shorter than its turn again, crossed into itself, until the turn is out', async () => {
    const { radio, decks, fades, levels } = tuned([short, second], { turn: 160 })
    const told: unknown[] = []
    radio.subscribe(() => told.push(radio.onAir()))
    await settle()

    // In the press the other deck was handed the piece itself, which is what sounds on it first.
    expect(decks[1].src).toBe(short.audio)
    // Three passes, each begun a crossfade before the last one's end: 45 seconds apart, and the third runs out.
    expect(radio.length()).toBe(150)
    expect(radio.untilNext()).toBe(150 - 15)

    fades.length = 0
    decks[0].stands(45, 60)
    expect(decks[1].src).toBe(short.audio)
    expect(decks[1].paused).toBe(false)
    expect(fades).toEqual([
      [1, 0, 0],
      [1, 1, 15],
      [0, 0, 15],
    ])
    // Nothing a listener is told of has changed: the same piece plays, and the same one is next.
    expect(told).toEqual([])
    expect(radio.onAir()).toMatchObject({ now: short, next: second, status: 'playing' })
    // The turn goes on from where the first pass stood.
    expect(radio.seconds()).toBe(45)

    decks[1].says('playing')
    decks[0].ends()
    expect(decks[0].paused).toBe(true)
    expect(levels()).toEqual([0, 1])

    decks[1].stands(30, 60)
    expect(radio.seconds()).toBe(75)
    expect(radio.untilNext()).toBe(135 - 75)

    decks[1].stands(45, 60)
    expect(decks[0].src).toBe(short.audio)
    expect(decks[0].paused).toBe(false)
    expect(radio.onAir().now).toBe(short)
    expect(radio.seconds()).toBe(90)
    decks[0].says('playing')
    decks[1].ends()

    // The third pass ends ten seconds short of the turn, too little to begin again for: the next piece is handed over, and crossed in at its end.
    decks[0].stands(20, 60)
    expect(decks[1].src).toBe(short.audio)
    decks[0].stands(30, 60)
    expect(decks[1].src).toBe(second.audio)
    decks[0].stands(44, 60)
    expect(radio.onAir().now).toBe(short)
    decks[0].stands(45, 60)
    expect(radio.onAir().now).toBe(second)
    expect(radio.seconds()).toBe(0)
  })

  it('gives by a minute either way, so that a turn ends with the piece where its end is near', async () => {
    expect(SPARE_SECONDS).toBe(60)

    // Fifty seconds past its turn: it plays to its end, and is not cut.
    const over = tuned([piece('over', 250), second], { turn: 200 })
    await settle()
    over.decks[0].stands(200, 250)
    expect(over.radio.onAir().now?.slug).toBe('over')
    expect(over.radio.length()).toBe(250)
    over.decks[0].stands(250 - CROSSFADE_SECONDS, 250)
    expect(over.radio.onAir().now).toBe(second)

    // Seventy past: it gives way at its turn.
    const cut = tuned([piece('cut', 270), second], { turn: 200 })
    await settle()
    expect(cut.radio.length()).toBe(200)
    cut.decks[0].stands(200 - CROSSFADE_SECONDS, 270)
    expect(cut.radio.onAir().now).toBe(second)

    // Fifty seconds short of its turn: it is not begun again for those.
    const under = tuned([piece('under', 150), second], { turn: 200 })
    await settle()
    expect(under.radio.length()).toBe(150)
    under.decks[0].stands(150 - CROSSFADE_SECONDS, 150)
    expect(under.radio.onAir().now).toBe(second)
    expect(under.decks[1].src).toBe(second.audio)

    // Seventy short: it is, and the turn then ends with that second pass.
    const twice = tuned([piece('twice', 130), second], { turn: 200 })
    await settle()
    twice.decks[0].stands(130 - CROSSFADE_SECONDS, 130)
    expect(twice.radio.onAir().now?.slug).toBe('twice')
    expect(twice.decks[1].src).toBe(twice.radio.onAir().now?.audio)
    expect(twice.radio.length()).toBe(130 - CROSSFADE_SECONDS + 130)
  })

  it('begins a piece shorter than two minutes again for as little as half its length, so that its turn ends near where it was drawn', async () => {
    // A minute long, in passes 45 seconds apart: the third ends at 150, the fourth at 195.
    const near = tuned([short, second], { turn: 180 })
    await settle()
    expect(near.radio.length()).toBe(195)

    const far = tuned([short, second], { turn: 179 })
    await settle()
    expect(far.radio.length()).toBe(150)

    // So a turn of three minutes is not two and a half of them.
    const least = tuned([short, second], { turn: TURN_SECONDS.shortest })
    await settle()
    expect(least.radio.length()).toBeGreaterThanOrEqual(TURN_SECONDS.shortest)
  })

  it('plays a piece that is shorter than its turn again at its end when it was never told of its end coming', async () => {
    const { radio, decks, levels } = tuned([short, second], { turn: 200 })
    await settle()

    decks[0].duration = 60
    decks[0].ends()
    expect(decks[1].src).toBe(short.audio)
    expect(decks[1].paused).toBe(false)
    expect(decks[0].paused).toBe(true)
    expect(levels()).toEqual([0, 1])
    expect(radio.onAir().now).toBe(short)
    expect(radio.seconds()).toBe(60)
  })

  it('plays a piece out when it cannot be begun again, and goes on to the next at its end', async () => {
    const { radio, decks } = tuned([short, second], { turn: 200 })
    await settle()
    expect(decks[1].src).toBe(short.audio)

    // The other deck could not load the piece a second time.
    decks[1].says('error')
    decks[0].stands(30, 60)
    expect(decks[1].src).toBe(second.audio)
    expect(radio.length()).toBe(60)

    decks[0].stands(45, 60)
    expect(radio.onAir().now).toBe(second)
  })

  it('keeps to the turn on one deck, where nothing crosses: a long piece is cut for the next, a short one starts over', async () => {
    const cut = tuned([long, second], { exact: false, turn: 200 })
    await settle()
    cut.decks[0].stands(199, 600)
    expect(cut.radio.onAir().now).toBe(long)
    expect(cut.radio.untilNext()).toBe(1)
    cut.decks[0].stands(200.2, 600)
    expect(cut.radio.onAir().now).toBe(second)
    expect(cut.decks[0].src).toBe(second.audio)
    expect(cut.decks[1].src).toBe('')

    const over = tuned([short, second], { exact: false, turn: 200 })
    await settle()
    // Passes end to end here, a minute apart: three of them, and the fourth would be for twenty seconds.
    over.decks[0].stands(10, 60)
    expect(over.radio.length()).toBe(180)

    const plays = over.decks[0].plays
    over.decks[0].ends()
    expect(over.radio.onAir().now).toBe(short)
    expect(over.decks[0].src).toBe(short.audio)
    expect(over.decks[0].currentTime).toBe(0)
    expect(over.decks[0].plays).toBe(plays + 1)
    expect(over.radio.seconds()).toBe(60)

    over.decks[0].ends()
    expect(over.radio.onAir().now).toBe(short)
    expect(over.radio.seconds()).toBe(120)

    over.decks[0].ends()
    expect(over.radio.onAir().now).toBe(second)
  })

  it('goes on with the pass that plays when the browser refuses the deck it was begun again on, and starts over there from then on', async () => {
    const { radio, decks, levels } = tuned([short, second], { turn: 200 })
    await settle()

    decks[1].refusal = new Error('not allowed')
    decks[0].stands(45, 60)
    await settle()
    expect(radio.onAir()).toMatchObject({ now: short, next: second, status: 'playing' })
    expect(levels()).toEqual([1, 0])
    expect(radio.seconds()).toBe(45)

    decks[0].ends()
    expect(radio.onAir().now).toBe(short)
    expect(decks[0].currentTime).toBe(0)
    expect(radio.seconds()).toBe(60)
  })

  it('lets a piece play to its end when nothing is there to follow it', async () => {
    const { radio, decks } = tuned([long], { turn: 200 })
    await settle()
    radio.update([])

    decks[0].stands(300, 600)
    expect(radio.onAir().now?.slug).toBe('long')
    expect(decks[0].paused).toBe(false)
  })
})

describe('skip', () => {
  it('brings the next piece up quickly over the one that plays, and stops that one when it has gone down', async () => {
    const { radio, decks, fades, due, passes } = tuned()
    await settle()
    decks[0].stands(30, 200)
    fades.length = 0

    radio.skip()
    expect(decks[1].paused).toBe(false)
    expect(decks[0].paused).toBe(false)
    expect(fades).toEqual([
      [1, 0, 0],
      [1, 1, SKIP_SECONDS],
      [0, 0, SKIP_SECONDS],
    ])
    expect([...due].map((call) => call.seconds)).toEqual([SKIP_SECONDS])
    expect(radio.onAir()).toMatchObject({ now: second, next: third, status: 'playing' })

    passes()
    expect(decks[0].paused).toBe(true)
    expect(decks[1].paused).toBe(false)
  })

  it('cuts the piece that was going down when it is pressed again before that one has gone', async () => {
    const { radio, decks, levels, passes } = tuned()
    await settle()

    radio.skip()
    radio.skip()
    expect(decks[0].src).toBe(third.audio)
    expect(decks[0].paused).toBe(false)
    expect(decks[1].src).toBe(second.audio)
    expect(levels()).toEqual([1, 0])
    expect(radio.onAir()).toMatchObject({ now: third, next: first })

    // The call that would have stopped the first skip's deck was taken back: that deck plays the third piece now.
    passes()
    expect(decks[0].paused).toBe(false)
    expect(decks[1].paused).toBe(true)
  })

  it('tunes in where the radio is off, and plays the next piece from its start where it is paused', async () => {
    const { radio, decks, levels } = rig()

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: first, status: 'loading' })
    decks[0].says('playing')
    await settle()

    radio.pause()
    radio.skip()
    expect(decks[0].src).toBe(second.audio)
    expect(decks[0].paused).toBe(false)
    expect(levels()[0]).toBe(1)
    expect(radio.onAir()).toMatchObject({ now: second, status: 'loading' })
  })
})

describe('pause', () => {
  it('pauses and goes on where it was, both pieces of a crossfade with it', async () => {
    const { radio, decks, mix } = tuned()
    await settle()
    decks[0].stands(190, 200)

    radio.pause()
    expect(decks.map((deck) => deck.paused)).toEqual([true, true])
    expect(radio.onAir().status).toBe('paused')

    radio.toggle()
    expect(decks.map((deck) => deck.paused)).toEqual([false, false])
    expect(decks[1].src).toBe(second.audio)
    expect(mix.woken).toBe(2)
    expect(radio.onAir().status).toBe('loading')

    decks[1].says('playing')
    expect(radio.onAir().status).toBe('playing')
  })

  it('shows as paused when something outside the page paused the element, and not when a piece only reached its end', async () => {
    const { radio, decks } = tuned()
    await settle()

    decks[0].pause()
    decks[0].says('pause')
    expect(radio.onAir().status).toBe('paused')

    radio.play()
    decks[0].says('playing')
    decks[0].duration = 200
    decks[0].ended = true
    decks[0].says('pause')
    expect(radio.onAir().status).toBe('playing')
  })

  it('does not cross while it is paused', async () => {
    const { radio, decks } = tuned()
    await settle()

    radio.pause()
    decks[0].stands(195, 200)
    expect(radio.onAir().now).toBe(first)
    expect(decks[1].paused).toBe(true)
  })
})

describe('a piece that cannot be played', () => {
  it('is passed over: the next plays in its place on the same deck', async () => {
    const { radio, decks } = rig()
    radio.play()
    await settle()

    decks[0].says('error')
    expect(decks[0].src).toBe(second.audio)
    expect(decks[0].paused).toBe(false)
    expect(radio.onAir()).toMatchObject({ now: second, next: third, status: 'loading', failed: false })

    decks[0].says('playing')
    expect(radio.onAir().status).toBe('playing')
  })

  it('gives up when every piece has been tried, says so, and tries again at a press', async () => {
    const { radio, decks } = rig()
    radio.play()
    await settle()

    decks[0].says('error')
    decks[0].says('error')
    decks[0].says('error')
    expect(radio.onAir()).toMatchObject({ now: null, status: 'off', failed: true })
    expect(decks.map((deck) => deck.paused)).toEqual([true, true])

    radio.play()
    expect(radio.onAir()).toMatchObject({ status: 'loading', failed: false })
    expect(radio.onAir().now).not.toBeNull()
  })

  it('is passed over ahead of time when it is the piece that was handed to the idle deck', async () => {
    const { radio, decks } = tuned()
    await settle()

    decks[1].says('error')
    expect(radio.onAir()).toMatchObject({ now: first, next: third, status: 'playing' })

    decks[0].stands(190, 200)
    expect(decks[1].src).toBe(third.audio)
    expect(radio.onAir().now).toBe(third)
  })

  it('keeps the piece that was going down when the one coming up fails, and puts the next under it instead', async () => {
    const { radio, decks } = tuned()
    await settle()
    decks[0].stands(190, 200)

    decks[1].says('error')
    expect(decks[0].paused).toBe(false)
    expect(decks[1].src).toBe(third.audio)
    expect(radio.onAir()).toMatchObject({ now: third, status: 'playing' })
  })

  it('still stops a skipped piece once it has gone down, when the piece skipped to failed', async () => {
    const { radio, decks, passes } = tuned()
    await settle()

    radio.skip()
    decks[1].says('error')
    expect(decks[1].src).toBe(third.audio)
    expect(decks[0].paused).toBe(false)

    passes()
    expect(decks[0].paused).toBe(true)
    expect(decks[1].paused).toBe(false)
  })
})

describe('a browser that plays only what was pressed', () => {
  it('brings the piece that was going down back up, plays the refused one after it on the same deck, and crosses nothing from then on', async () => {
    const { radio, decks, levels } = tuned()
    await settle()
    decks[1].refusal = new DOMException('no press', 'NotAllowedError')

    decks[0].stands(190, 200)
    await settle()
    expect(levels()[0]).toBe(1)
    expect(radio.onAir()).toMatchObject({ now: first, next: second, status: 'playing' })

    decks[0].stands(199, 200)
    expect(radio.onAir().now).toBe(first)

    decks[0].ends()
    expect(decks[0].src).toBe(second.audio)
    expect(decks[0].paused).toBe(false)
    expect(radio.onAir()).toMatchObject({ now: second, next: third })

    decks[0].says('playing')
    decks[0].stands(199, 200)
    decks[0].ends()
    expect(decks[0].src).toBe(third.audio)
  })

  it('waits for a press when even the deck that was pressed is refused', async () => {
    const { radio, decks } = rig()
    decks[0].refusal = new DOMException('no press', 'NotAllowedError')

    radio.play()
    await settle()
    expect(radio.onAir()).toMatchObject({ now: first, status: 'paused' })

    decks[0].refusal = null
    radio.play()
    expect(decks[0].paused).toBe(false)
    expect(radio.onAir().status).toBe('loading')
  })

  it('takes a play that another piece overtook for no refusal', async () => {
    const { radio, decks } = rig()
    decks[0].refusal = new DOMException('overtaken', 'AbortError')

    radio.play()
    await settle()
    expect(radio.onAir().status).toBe('loading')
  })

  it('plays one piece after another on the one deck where the browser has no audio context to set levels in', async () => {
    const { radio, decks } = tuned(list, { exact: false })
    await settle()
    expect(decks[1].src).toBe('')

    decks[0].stands(195, 200)
    expect(radio.onAir().now).toBe(first)
    expect(radio.untilNext()).toBe(5)

    decks[0].ends()
    expect(decks[0].src).toBe(second.audio)
    expect(decks[1].src).toBe('')
    expect(radio.onAir().now).toBe(second)

    radio.skip()
    expect(decks[0].src).toBe(third.audio)
  })
})

describe('the list, read again while the radio plays', () => {
  it('shows a new next piece and a new count, and leaves what plays alone', async () => {
    const { radio, decks } = tuned()
    await settle()

    radio.update([first, third])
    expect(decks[0].src).toBe(first.audio)
    expect(radio.onAir()).toMatchObject({ now: first, next: third, count: 2, status: 'playing' })
  })

  it('plays what the list now says is next, though the idle deck was handed another piece', async () => {
    const { radio, decks } = tuned()
    await settle()
    expect(decks[1].src).toBe(second.audio)

    radio.update([first, third])
    decks[0].stands(190, 200)
    expect(decks[1].src).toBe(third.audio)
    expect(radio.onAir().now).toBe(third)
  })

  it('goes quiet when the last piece was taken down and the one that plays has ended', async () => {
    const { radio, decks } = tuned()
    await settle()

    radio.update([])
    decks[0].stands(190, 200)
    expect(radio.onAir()).toMatchObject({ now: first, next: null, status: 'playing', count: 0 })

    decks[0].ends()
    expect(radio.onAir()).toEqual({ now: null, next: null, status: 'off', failed: false, count: 0 })
    expect(decks.map((deck) => deck.paused)).toEqual([true, true])
  })

  it('does not begin the piece on the air again where the piece that stood before its next place was taken down', async () => {
    // The second round is drawn first, third, second: a round of three takes two lots.
    const lots = [0.9999, 0.9999, 0.5, 0.9999]
    const { radio, decks, passes } = tuned(list, { random: () => lots.shift() ?? 0.9999 })
    await settle()
    radio.skip()
    passes()
    decks[1].says('playing')
    radio.skip()
    passes()
    decks[0].says('playing')
    expect(radio.onAir()).toMatchObject({ now: third, next: first })

    // With the first taken down the third would follow itself: it goes one place on in the round.
    radio.update([second, third])
    expect(radio.onAir()).toMatchObject({ now: third, next: second })
    decks[0].stands(190, 200)
    expect(decks[1].src).toBe(second.audio)
    expect(radio.onAir()).toMatchObject({ now: second, next: third })
  })

  it('never begins the piece on the air again while another is listed, whatever goes down and comes back, whatever the lot', async () => {
    const every = [first, second, third, piece('fourth')]
    for (let seed = 1; seed <= 40; seed += 1) {
      const dice = lot(seed + 1000)
      const { radio, decks, passes } = tuned(every, { random: lot(seed) })
      await settle()
      let listed = every
      let live = 0
      for (let turn = 0; turn < 30; turn += 1) {
        // One piece goes down or comes back: never the one on the air, and two stay.
        const one = every[Math.floor(dice() * every.length)]
        const changed = listed.includes(one) ? listed.filter((other) => other !== one) : [...listed, one]
        if (changed.length >= 2 && one !== radio.onAir().now) radio.update((listed = changed))

        const before = radio.onAir().now
        decks[live].stands(190, 200)
        live = 1 - live
        passes()
        decks[live].says('playing')
        expect(radio.onAir().now, `lot ${seed}, turn ${turn}`).not.toBe(before)
      }
    }
  })

  it('draws no round ahead of its time where every piece is a file: a new piece is put into the one round that is drawn', async () => {
    let lots = 0
    const random = () => {
      lots += 1
      return inOrder()
    }
    const { radio } = tuned([first], { random })
    await settle()
    expect(radio.onAir()).toMatchObject({ now: first, next: first })

    // One lot, for its place in the round the next piece is read from. Nothing was looked for past that.
    lots = 0
    radio.update([first, second])
    expect(lots).toBe(1)
  })
})

describe('a playable piece, played live', () => {
  const town = playable('town')
  /** Where a piece of 200 seconds is when the deck beside it is handed what follows, and when that comes up. */
  const cueing = 200 - CROSSFADE_SECONDS - CUE_SECONDS + 1
  const crossing = 200 - CROSSFADE_SECONDS + 0.5

  it('is the radio\'s to play only where something can make it ready', () => {
    const { radio } = rig([first, town])
    expect(radio.onAir()).toMatchObject({ next: first, count: 1 })

    radio.update([town, first, second])
    expect(radio.onAir().count).toBe(2)

    expect(rig([first, town], wings()).radio.onAir().count).toBe(2)
  })

  it('is made ready from the moment the piece before it goes on the air, and not before the press', () => {
    const { opener, wanted } = wings()
    const { radio } = rig([first, town, second], { opener })
    expect(wanted).toEqual([])

    radio.play()
    expect(radio.onAir()).toMatchObject({ now: first, next: town })
    expect(wanted).toEqual(['town'])
  })

  it('goes first at the press where it heads the round, though nothing is ready yet: the deck it is handed opens it', () => {
    const { radio, decks } = rig([town, first, second], wings())

    radio.play()
    expect(radio.onAir()).toMatchObject({ now: town, status: 'loading' })
    expect(decks[0].opened).toBe(town)
  })

  it('does not go first at the press where it cannot be played here at all', () => {
    const { radio, decks } = rig([town, first, second], wings({ town: 'gone' }))

    radio.play()
    expect(radio.onAir().now).toBe(first)
    expect(decks[0].src).toBe(first.audio)
  })

  it('leaves the lot to say which piece the radio begins with, where most pieces are played live and one is a file', () => {
    const begun = new Set<string>()
    for (let seed = 1; seed <= 40; seed += 1) {
      const { radio } = rig([first, town, playable('other'), playable('third')], { ...wings(), random: lot(seed) })
      radio.play()
      begun.add(radio.onAir().now?.slug ?? '')
    }
    expect([...begun].sort()).toEqual(['first', 'other', 'third', 'town'])
  })

  it('is never handed to a deck ahead of time: at the press the deck beside is handed the playing piece again, so it has played in the press', async () => {
    const { radio, decks } = rig([first, town, second], wings())

    radio.play()
    expect(decks[1].opened).toBeNull()
    expect(decks[1].src).toBe(first.audio)
    expect(decks[1].plays).toBe(1)

    await settle()
    expect(decks[1].paused).toBe(true)
    // Both decks played a file in the press: neither is told of it.
    expect(decks.map((deck) => deck.presses)).toEqual([0, 0])
  })

  it('tells a deck of the first press where it plays no file in it, so its element may play one later: the deck that plays a piece live', async () => {
    const { radio, decks } = rig([town, first, second], wings({ town: 'ready' }))

    radio.play()
    expect(decks[0].opened).toBe(town)
    // The deck beside it is handed the next piece and plays it in the press, as ever.
    expect([decks[1].src, decks[1].plays]).toEqual([first.audio, 1])
    expect(decks.map((deck) => deck.presses)).toEqual([1, 0])
  })

  it('tells both decks of it where a playable piece is followed by another: neither has a file to play in the press', async () => {
    const { radio, decks } = rig([town, playable('other'), first], wings({ town: 'ready', other: 'ready' }))

    radio.play()
    expect(decks[0].opened).toBe(town)
    expect([decks[1].src, decks[1].opened, decks[1].plays]).toEqual(['', null, 0])
    expect(decks.map((deck) => deck.presses)).toEqual([1, 1])
  })

  it('tells no deck of a press after the first', async () => {
    const { radio, decks } = tuned([town, playable('other'), first], wings({ town: 'ready', other: 'ready' }))
    await settle()
    decks[0].says('playing')

    radio.pause()
    radio.play()
    radio.skip()
    expect(decks.map((deck) => deck.presses)).toEqual([1, 1])
  })

  it('comes up under the piece before it once it is ready: the deck is handed the piece itself, and the two are crossed as any two are', async () => {
    const { radio, decks, fades, levels } = tuned([first, town, second], wings({ town: 'ready' }))
    await settle()
    fades.length = 0

    decks[0].stands(cueing, 200)
    expect(decks[1].opened).toBeNull()

    decks[0].stands(crossing, 200)
    expect(decks[1].opened).toBe(town)
    expect(decks[1].src).toBe('')
    expect(decks[1].paused).toBe(false)
    expect(fades).toEqual([
      [1, 0, 0],
      [1, 1, CROSSFADE_SECONDS - 0.5],
      [0, 0, CROSSFADE_SECONDS - 0.5],
    ])
    expect(levels()).toEqual([0, 1])
    expect(radio.onAir()).toMatchObject({ now: town, next: second, status: 'playing' })
  })

  it('has no end: it plays for its turn and gives way as a piece longer than its turn does, and is let go of once it has gone down', async () => {
    const { radio, decks, passes, levels } = tuned([town, second], { ...wings({ town: 'ready' }), turn: 200 })
    await settle()
    expect(decks[0].opened).toBe(town)
    expect(radio.length()).toBe(200)

    decks[0].stands(100, Infinity)
    expect(radio.untilNext()).toBe(200 - CROSSFADE_SECONDS - 100)

    decks[0].stands(cueing, Infinity)
    expect(decks[1].src).toBe(second.audio)
    expect(radio.onAir().now).toBe(town)

    decks[0].stands(crossing, Infinity)
    expect(radio.onAir().now).toBe(second)
    expect(decks[1].paused).toBe(false)
    expect(decks[0].letGone).toBe(0)

    passes()
    expect(decks[0].letGone).toBe(1)
    expect(decks[0].paused).toBe(true)
    expect(levels()).toEqual([0, 1])
  })

  it('gives its place to the piece after it when it is not ready in time, and follows that one', async () => {
    const { opener, says, wanted } = wings()
    const { radio, decks } = tuned([first, town, second], { opener })
    await settle()

    decks[0].stands(cueing, 200)
    expect(radio.onAir()).toMatchObject({ now: first, next: second })
    expect(decks[1].src).toBe(second.audio)

    decks[0].stands(crossing, 200)
    expect(radio.onAir()).toMatchObject({ now: second, next: town })
    // It goes on being made ready all the while.
    expect(wanted).toEqual(['town'])

    says.set('town', 'ready')
    decks[1].stands(crossing, 200)
    expect(radio.onAir()).toMatchObject({ now: town, next: first })
    expect(decks[0].opened).toBe(town)
  })

  it('gives its place at a Skip, so it is not answered with silence', async () => {
    const { radio, decks } = rig([first, town, second], wings())

    radio.play()
    expect(decks[0].src).toBe(first.audio)
    expect(radio.onAir()).toMatchObject({ now: first, next: town })
    decks[0].says('playing')
    await settle()

    radio.skip()
    expect(decks[1].src).toBe(second.audio)
    expect(radio.onAir()).toMatchObject({ now: second, next: town })
  })

  it('is waited for where nothing can go before it: the piece on the air plays on until it is ready', async () => {
    const other = playable('other')
    const { opener, says } = wings({ town: 'ready' })
    const { radio, decks, fades } = tuned([town, other], { opener, turn: 200 })
    await settle()
    // A piece a deck took is no longer spoken for.
    says.delete('town')

    decks[0].stands(crossing, Infinity)
    expect(radio.onAir()).toMatchObject({ now: town, next: other, status: 'playing' })
    decks[0].stands(260, Infinity)
    expect(radio.onAir().now).toBe(town)
    expect(decks[1].opened).toBeNull()

    says.set('other', 'ready')
    fades.length = 0
    decks[0].stands(261, Infinity)
    expect(radio.onAir().now).toBe(other)
    expect(decks[1].opened).toBe(other)
    // It is crossed in as it would have been in time, and never cut to.
    expect(fades).toContainEqual([1, 1, CROSSFADE_SECONDS])
    expect(fades).toContainEqual([0, 0, CROSSFADE_SECONDS])
  })

  it('is waited for at a Skip too where nothing can go before it: the piece on the air plays on, and gives way quickly once it is ready', async () => {
    const other = playable('other')
    const { opener, says } = wings({ town: 'ready' })
    const { radio, decks, fades } = tuned([town, other], { opener })
    await settle()
    says.delete('town')
    fades.length = 0

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: town, next: other, status: 'playing' })
    expect([decks[0].opened, decks[0].paused, decks[0].letGone]).toEqual([town, false, 0])
    expect(decks[1].opened).toBeNull()
    expect(fades).toEqual([])

    // Still not ready on the piece's next beat.
    decks[0].stands(12, Infinity)
    expect(radio.onAir().now).toBe(town)
    expect(fades).toEqual([])

    says.set('other', 'ready')
    decks[0].stands(13, Infinity)
    expect(radio.onAir()).toMatchObject({ now: other, next: town })
    expect(decks[1].opened).toBe(other)
    expect(fades).toContainEqual([1, 1, SKIP_SECONDS])
    expect(fades).toContainEqual([0, 0, SKIP_SECONDS])

    // The Skip is spent: the piece that came up plays its turn.
    says.delete('other')
    fades.length = 0
    decks[1].stands(5, Infinity)
    expect(radio.onAir().now).toBe(other)
    expect(fades).toEqual([])
  })

  it('is not waited for at a Skip where nothing sounds yet: the piece on the air is still being made ready itself', () => {
    const other = playable('other')
    const { radio, decks } = rig([town, other], wings())

    radio.play()
    expect(radio.onAir()).toMatchObject({ now: town, status: 'loading' })

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: other, next: town, status: 'loading' })
    expect(decks[1].opened).toBe(other)
    expect(decks[1].paused).toBe(false)
  })

  it('is waited for no longer once it could not be opened, twice: the piece after it is asked for, and the Skip goes to that one', async () => {
    const [other, third] = [playable('other'), playable('third')]
    const { opener, says, wanted } = wings({ town: 'ready' })
    const { radio, decks } = tuned([town, other, third], { opener })
    await settle()
    says.delete('town')

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: town, next: other })
    expect(wanted).toEqual(['other'])

    // It is let go of and opened anew, once.
    says.set('other', 'gone')
    decks[0].stands(12, Infinity)
    expect(radio.onAir()).toMatchObject({ now: town, next: other, status: 'playing' })
    expect(wanted).toEqual(['other', null, 'other'])

    // And cannot be opened then either.
    says.set('other', 'gone')
    decks[0].stands(13, Infinity)
    expect(radio.onAir()).toMatchObject({ now: town, next: third, status: 'playing' })
    expect(wanted).toEqual(['other', null, 'other', 'third'])

    says.set('third', 'ready')
    decks[0].stands(14, Infinity)
    expect(radio.onAir()).toMatchObject({ now: third, next: town })
    expect(decks[1].opened).toBe(third)
  })

  it('is not what a Skip goes to while it is on the air and another piece is there, though it is first in line', async () => {
    const [other, third] = [playable('other'), playable('third')]
    const { opener, says } = wings({ town: 'ready' })
    const { radio, decks } = tuned([town, other], { opener, turn: 200 })
    await settle()
    says.delete('town')

    // Its turn runs out with the next piece not ready, and that one is then taken down for another.
    decks[0].stands(crossing, Infinity)
    radio.update([town, third])
    expect(radio.onAir()).toMatchObject({ now: town, next: third })

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: town, next: third, status: 'playing' })

    says.set('third', 'ready')
    decks[0].stands(crossing + 1, Infinity)
    expect(radio.onAir().now).toBe(third)
    expect(decks[1].opened).toBe(third)
  })

  it('does not have the file on the air begun again at a Skip while it is the only other piece and not ready: the file plays on', async () => {
    const { opener, says } = wings()
    const { radio, decks, fades } = tuned([first, town], { opener })
    await settle()
    fades.length = 0

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: first, next: town, status: 'playing' })
    expect([decks[0].src, decks[0].paused]).toEqual([first.audio, false])
    expect(fades).toEqual([])

    says.set('town', 'ready')
    decks[0].stands(12, 200)
    expect(radio.onAir()).toMatchObject({ now: town, next: first })
    expect(decks[1].opened).toBe(town)
    expect(fades).toContainEqual([1, 1, SKIP_SECONDS])
  })

  it('is not skipped to itself where it is the only piece: it plays on', async () => {
    const { opener, says } = wings({ town: 'ready' })
    const { radio, decks, fades } = tuned([town], { opener })
    await settle()
    // A piece a deck took is no longer spoken for.
    says.delete('town')
    fades.length = 0

    radio.skip()
    decks[0].stands(12, Infinity)
    expect(radio.onAir()).toMatchObject({ now: town, status: 'playing' })
    expect([decks[0].opened, decks[0].letGone, decks[1].opened]).toEqual([town, 0, null])
    expect(fades).toEqual([])
  })

  it('leaves the radio paused when it could not be opened during a pause: the next piece waits for Play in its place', async () => {
    const { radio, decks } = tuned([first, town, second], wings({ town: 'ready' }))
    await settle()
    radio.skip()
    decks[1].says('playing')
    expect(radio.onAir()).toMatchObject({ now: town, status: 'playing' })

    radio.pause()
    const plays = decks[1].plays
    decks[1].says('error')
    expect(radio.onAir()).toMatchObject({ now: second, status: 'paused' })
    expect([decks[1].src, decks[1].plays]).toEqual([second.audio, plays])

    radio.play()
    expect(radio.onAir()).toMatchObject({ now: second, status: 'loading' })
    expect(decks[1].plays).toBe(plays + 1)
  })

  it('is opened anew the next time it comes up after it could not be opened, on the one deck too', async () => {
    const { opener, says, wanted } = wings()
    const { radio, decks } = tuned([first, town], { opener, exact: false })
    await settle()
    expect(wanted).toEqual(['town'])

    says.set('town', 'gone')
    decks[0].ends()
    // Passed over and let go of, and wanted again as the piece that comes up after this one.
    expect(radio.onAir()).toMatchObject({ now: first, next: town })
    expect(wanted).toEqual(['town', null, 'town'])
  })

  it('is opened anew at once when it could not be opened, and left alone for a minute when it could not be opened then either', async () => {
    const { opener, says, wanted } = wings()
    let time = 0
    const { radio, decks } = tuned([first, town], { opener, clock: () => time })
    await settle()
    expect(wanted).toEqual(['town'])

    // Found gone as the file's end nears: let go of, and asked for again. It is waited for meanwhile.
    says.set('town', 'gone')
    for (const more of [0, 1, 2]) decks[0].stands(cueing + more, 200)
    expect(radio.onAir()).toMatchObject({ now: first, next: town })
    expect(wanted).toEqual(['town', null, 'town'])

    // Found gone a second time: passed over, and not asked for however often the radio looks. The file is begun again.
    says.set('town', 'gone')
    for (const more of [0, 0.1, 0.2]) decks[0].stands(crossing + more, 200)
    expect(decks[1].src).toBe(first.audio)
    expect(radio.onAir()).toMatchObject({ now: first, next: first })
    expect(wanted).toEqual(['town', null, 'town', null])
    for (const more of [0, 1, 2]) decks[1].stands(cueing + more, 200)
    expect(wanted).toEqual(['town', null, 'town', null])

    // A minute on it is asked for again, as the piece that comes up next.
    time = RETRY_SECONDS
    decks[1].stands(crossing, 200)
    expect(radio.onAir()).toMatchObject({ now: first, next: town })
    expect(wanted).toEqual(['town', null, 'town', null, 'town'])
  })

  it('is not asked for over and over where it is all that is left to play and cannot be opened: it is tried twice, and the radio gives up', async () => {
    const other = playable('other')
    // What makes pieces ready, as the page has it: a piece is opened when it is asked for, and anew when it is asked for again.
    const asked: string[] = []
    let wanted: string | null = null
    let how: Readiness = 'opening'
    const opener: Opener = {
      want(piece) {
        const slug = piece?.slug ?? null
        if (slug === wanted) return
        wanted = slug
        if (slug) asked.push(slug)
        how = 'opening'
      },
      state: (piece) => (piece.slug === wanted ? how : 'opening'),
    }
    const { radio, decks } = tuned([town, other], { opener, turn: 200 })
    await settle()
    expect(asked).toEqual(['other'])

    // The piece on the air is taken down, and the only one left cannot be opened, however often it is tried.
    radio.update([other])
    for (const more of [0, 1, 2, 3]) {
      how = 'gone'
      decks[0].stands(crossing + more, Infinity)
    }
    expect(asked).toEqual(['other', 'other'])
    expect(radio.onAir()).toMatchObject({ now: other, status: 'loading' })

    decks[1].says('error')
    expect(radio.onAir()).toMatchObject({ now: null, status: 'off', failed: true })
    expect(asked).toEqual(['other', 'other'])
  })

  it('has another turn counted from where it stands, where it played on past its turn for a piece that then left', async () => {
    const other = playable('other')
    const { opener, says } = wings({ town: 'ready' })
    const { radio, decks } = tuned([town, other], { opener, turn: 200 })
    await settle()
    says.delete('town')

    decks[0].stands(crossing, Infinity)
    decks[0].stands(500, Infinity)
    expect(radio.onAir()).toMatchObject({ now: town, next: other })

    radio.update([town])
    decks[0].stands(501, Infinity)
    expect(radio.onAir()).toMatchObject({ now: town, status: 'playing' })
    expect(radio.length()).toBe(701)
  })

  it('shows as loading where it is put under a piece that is going down and is still to be made ready', async () => {
    const [other, third] = [playable('other'), playable('third')]
    const { opener, says } = wings({ town: 'ready', other: 'ready' })
    const { radio, decks } = tuned([town, other, third], { opener })
    await settle()
    // A piece a deck took is no longer spoken for.
    says.delete('town')

    radio.skip()
    says.delete('other')
    expect(radio.onAir()).toMatchObject({ now: other, status: 'playing' })

    // The piece that came up cannot be played after all, and the one after it is not ready.
    decks[1].says('error')
    expect(radio.onAir()).toMatchObject({ now: third, status: 'loading' })
    expect(decks[1].opened).toBe(third)

    decks[1].says('playing')
    expect(radio.onAir().status).toBe('playing')
  })

  it('says that the piece going down plays, where the browser refuses a file that follows two pieces that would not play', async () => {
    const [other, third] = [playable('other'), playable('third')]
    const { opener, says } = wings({ town: 'ready', other: 'ready' })
    const { radio, decks, levels } = tuned([town, other, third], { opener })
    await settle()
    says.delete('town')
    decks[0].stands(30, Infinity)
    // The piece on the air is taken down, so it is not brought back up for a piece that will not play.
    radio.update([other, third])

    // The piece skipped to will not play, and the one after it is still to be made ready: the page says loading.
    radio.skip()
    says.delete('other')
    decks[1].says('error')
    expect(radio.onAir()).toMatchObject({ now: third, status: 'loading' })

    // A file is published, that piece will not play either, and a browser that plays only what was pressed refuses the
    // file its second deck. The piece that was going down sounds on the first all along.
    radio.update([other, third, first])
    decks[1].refusal = new DOMException('no press', 'NotAllowedError')
    decks[1].says('error')
    expect(decks[1].src).toBe(first.audio)
    await settle()
    expect(radio.onAir()).toMatchObject({ now: town, next: first, status: 'playing' })
    expect(levels()[0]).toBe(1)
  })

  it('lets the files take their turns while it never comes to be ready, and stands in line once however long that is', async () => {
    const { radio, decks } = tuned([first, second, town], wings())
    await settle()

    // Round after round the two files cross, and the piece that is still being made ready is the one shown as next.
    const heard: string[] = []
    for (let turn = 0; turn < 6; turn += 1) {
      const live = turn % 2
      decks[live].stands(cueing, 200)
      decks[live].stands(crossing, 200)
      decks[1 - live].says('playing')
      heard.push(radio.onAir().now?.slug ?? '')
      expect(radio.onAir().status).toBe('playing')
    }
    expect(heard).toEqual(['second', 'first', 'second', 'first', 'second', 'first'])
    expect(radio.onAir().next).toBe(town)
  })

  it('is heard once when it comes up after rounds of waiting, where the round at hand begins with it', async () => {
    const { opener, says } = wings()
    // The rounds as they are drawn: twice in the order of the list, then first, town, second, then town, first, second.
    const lots = [0.9999, 0.9999, 0.9999, 0.9999, 0.5, 0.9999, 0.5, 0]
    const { radio, decks } = tuned([first, second, town], { opener, random: () => lots.shift() ?? 0.9999 })
    await settle()

    const heard: string[] = []
    const turns = (count: number) => {
      for (let turn = 0; turn < count; turn += 1) {
        const live = heard.length % 2
        decks[live].stands(cueing, 200)
        decks[live].stands(crossing, 200)
        decks[1 - live].says('playing')
        heard.push(radio.onAir().now?.slug ?? '')
      }
    }
    // Three rounds go by without it: its place in the second and the third is given up, and it stands in line once.
    turns(5)
    expect(heard).toEqual(['second', 'first', 'second', 'first', 'second'])

    // It is ready, and the fourth round begins with it. It is not heard there a second time, with one piece between.
    says.set('town', 'ready')
    turns(1)
    for (let press = 0; press < 3; press += 1) {
      // Ready whenever it is asked for from here on: it would be heard again as soon as it stood next.
      says.set('town', 'ready')
      radio.skip()
      heard.push(radio.onAir().now?.slug ?? '')
    }
    expect(heard.slice(5)).toEqual(['town', 'first', 'second', 'first'])
  })

  it('does not cost the piece on the air its next turn when a Skip is pressed before anything is ready', async () => {
    const [other, third] = [playable('other'), playable('third')]
    const { opener, says } = wings()
    const { radio, decks } = tuned([first, town, other, third], { opener })
    await settle()
    decks[0].stands(1, 200)

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: first, next: town })

    // Each comes up as it is ready, in the order of the round, and the file has its place in the round after.
    const heard: string[] = []
    for (const [turn, slug] of ['town', 'other', 'third'].entries()) {
      says.set(slug, 'ready')
      if (turn === 0) decks[0].stands(2, 200)
      else radio.skip()
      says.delete(slug)
      heard.push(radio.onAir().now?.slug ?? '')
    }
    // The round after: the file's place in it is still there, before the three that are made ready in time again.
    says.set('town', 'ready')
    radio.skip()
    heard.push(radio.onAir().now?.slug ?? '')
    expect(heard).toEqual(['town', 'other', 'third', 'first'])
  })

  it('keeps every round whole where the first is heard out of its order, whatever the lot', async () => {
    const other = playable('other')
    for (let seed = 1; seed <= 40; seed += 1) {
      const { opener, says, wanted } = wings()
      const { radio, decks, passes } = tuned([first, town, other], { opener, random: lot(seed) })
      await settle()
      // The round's first goes on the air at the press, ready or not.
      const heard = [radio.onAir().now?.slug]
      let live = 0
      const comesUp = () => {
        const now = radio.onAir().now
        heard.push(now?.slug)
        if (now) says.delete(now.slug)
        live = 1 - live
        passes()
        decks[live].says('playing')
      }

      // A Skip a second in, before either playable piece is ready: it goes to the file, or the file plays on until one is.
      decks[0].stands(1, 200)
      radio.skip()
      expect(radio.onAir().now, `lot ${seed}`).toBe(first)
      says.set(wanted.at(-1) ?? '', 'ready')
      decks[0].stands(2, 200)
      comesUp()

      // From then on a Skip at a time, with the piece that was asked for ready by each.
      for (let press = 0; press < 10; press += 1) {
        const asked = wanted.at(-1)
        if (asked) says.set(asked, 'ready')
        radio.skip()
        comesUp()
      }
      // The piece the first round ended on, as it was heard, may head the round after: it is heard second there, not left out.
      for (let round = 0; round < 4; round += 1) {
        expect(heard.slice(round * 3, round * 3 + 3).sort(), `lot ${seed}: ${heard.join(' ')}`).toEqual(['first', 'other', 'town'])
      }
    }
  })

  it('goes to the file at a Skip from a pause, where the pieces before it cannot be opened, whatever the lot', async () => {
    const [other, third] = [playable('other'), playable('third')]
    let began = 0
    for (let seed = 1; seed <= 40; seed += 1) {
      const { opener, says, wanted } = wings()
      let time = 0
      const { radio, decks } = rig([first, other, third], { opener, clock: () => time, random: lot(seed) })
      radio.play()
      // A round that begins with the file: one that begins with a piece nobody can open is another test's.
      if (radio.onAir().now !== first) continue
      began += 1
      decks[0].says('playing')
      await settle()
      decks[0].stands(5, 200)

      // Neither can be opened, the second time either: the Skip that waited for them is over, and the file plays on.
      radio.skip()
      for (let beat = 0; beat < 8; beat += 1) {
        const asked = wanted.at(-1)
        if (asked) says.set(asked, 'gone')
        decks[0].stands(6 + beat, 200)
      }
      expect(radio.onAir(), `lot ${seed}`).toMatchObject({ now: first, next: first, status: 'playing' })

      // More than a minute on they are tried again. Each that is handed to the deck fails there, and the file follows.
      radio.pause()
      time = RETRY_SECONDS + 20
      radio.skip()
      for (let handed = 0; handed < 6 && decks[0].opened; handed += 1) decks[0].says('error')
      expect(radio.onAir(), `lot ${seed}`).toMatchObject({ now: first, failed: false })
      expect(radio.onAir().status, `lot ${seed}`).not.toBe('off')
      expect(decks[0].src, `lot ${seed}`).toBe(first.audio)
    }
    expect(began).toBeGreaterThan(5)
  })

  it('stands where it stood however often the radio looks, so a file published since is heard within the round', async () => {
    const other = playable('other')
    const { opener, says } = wings()
    let lots = 0
    const random = () => {
      lots += 1
      return inOrder()
    }
    const { radio, decks } = tuned([first, town, other], { opener, clock: () => 0, random })
    await settle()

    // The one cannot be opened, twice, and the other is still on its way: the file plays on, and the radio looks on every beat.
    for (const beat of [0, 1]) {
      says.set('town', 'gone')
      decks[0].stands(crossing + beat, 200)
    }
    const drawn = lots
    for (let beat = 2; beat < 300; beat += 1) decks[0].stands(crossing + beat / 100, 200)
    // A look draws no round that the looks before it had not drawn.
    expect(lots).toBe(drawn)
    expect(radio.onAir()).toMatchObject({ now: first, next: other, status: 'playing' })

    says.set('other', 'ready')
    decks[0].stands(crossing + 3, 200)
    decks[1].says('playing')
    expect(radio.onAir()).toMatchObject({ now: other, next: first })

    // All that looking took nothing into the line: the new file comes up in the round after, behind the file that was there.
    radio.update([first, town, other, second])
    const heard: string[] = []
    for (let skips = 0; skips < 2; skips += 1) {
      radio.skip()
      heard.push(radio.onAir().now?.slug ?? '')
    }
    expect(heard).toEqual(['first', 'second'])
  })

  it('stands in line once where two are waited for, round after round', async () => {
    const other = playable('other')
    const { opener, says } = wings()
    const { radio, decks } = tuned([first, second, town, other], { opener })
    await settle()

    for (let turn = 0; turn < 6; turn += 1) {
      const live = turn % 2
      decks[live].stands(crossing, 200)
      decks[1 - live].says('playing')
    }
    expect(radio.onAir()).toMatchObject({ now: first, next: town })

    // Both are there at last. Each is heard, and then the file whose turn it is: neither has a turn for every round it waited through.
    says.set('town', 'ready')
    says.set('other', 'ready')
    const heard: string[] = []
    for (let skips = 0; skips < 3; skips += 1) {
      radio.skip()
      heard.push(radio.onAir().now?.slug ?? '')
    }
    expect(heard).toEqual(['town', 'other', 'second'])
  })

  it('is waited for by a Skip where it was published beside the one file, which is on the air: what comes next is said once, and the file is not begun again', async () => {
    const { opener, says } = wings()
    const { radio, decks, fades } = tuned([first], { opener })
    await settle()
    decks[0].stands(10, 200)
    // The file stood next behind itself, as the only piece does: with another to play it goes one place on.
    radio.update([first, town])
    expect(radio.onAir()).toMatchObject({ now: first, next: town })

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: first, next: town, status: 'playing' })
    fades.length = 0

    // Through to where the file would give way, and past it: the piece is still what comes next, and the file plays on.
    const shown = new Set<string>()
    radio.subscribe(() => shown.add(radio.onAir().next?.slug ?? ''))
    for (const at of [cueing, cueing + 5, crossing, crossing + 1]) decks[0].stands(at, 200)
    expect([...shown]).toEqual([])
    expect(radio.onAir()).toMatchObject({ now: first, next: town, status: 'playing' })
    expect([decks[1].paused, decks[1].opened]).toEqual([true, null])
    expect(fades).toEqual([])

    says.set('town', 'ready')
    decks[0].stands(crossing + 2, 200)
    expect(radio.onAir().now).toBe(town)
    expect(decks[1].opened).toBe(town)
    expect(fades).toContainEqual([1, 1, SKIP_SECONDS])
  })

  it('is not begun anew for a piece before it that could not be opened, once that one is tried again', async () => {
    const other = playable('other')
    const { opener, says, wanted } = wings()
    let time = 0
    const { radio, decks } = tuned([first, town, other], { opener, clock: () => time })
    await settle()

    for (const beat of [0, 1]) {
      says.set('town', 'gone')
      decks[0].stands(crossing + beat, 200)
    }
    expect(wanted).toEqual(['town', null, 'town', 'other'])
    // A piece nobody is making ready is on its way for all anyone knows.
    says.delete('town')

    // The minute is over, and the one that could not be opened stands before it still. The one on its way is kept to.
    time = RETRY_SECONDS + 1
    decks[0].stands(crossing + 2, 200)
    expect(wanted).toEqual(['town', null, 'town', 'other'])
    expect(radio.onAir()).toMatchObject({ now: first, status: 'playing' })

    // Once it is on the air, the other is tried again.
    says.set('other', 'ready')
    decks[0].stands(crossing + 3, 200)
    expect(radio.onAir().now).toBe(other)
    expect(wanted.at(-1)).toBe('town')
  })

  it('does not have a file begun again where another file can sound, though a piece between them could not be opened', async () => {
    const { opener, says } = wings()
    const { radio, decks } = tuned([first, second, town], { opener, clock: () => 0, random: lot(2) })
    await settle()

    const heard: string[] = [radio.onAir().now?.slug ?? '']
    for (let turn = 0; turn < 12; turn += 1) {
      const live = turn % 2
      // Whenever it is asked for it cannot be opened.
      for (const beat of [0, 1, 2]) {
        says.set('town', 'gone')
        decks[live].stands(crossing + beat / 10, 200)
      }
      decks[1 - live].says('playing')
      heard.push(radio.onAir().now?.slug ?? '')
    }
    expect(heard.filter((slug, turn) => turn > 0 && slug === heard[turn - 1])).toEqual([])
    expect(heard).not.toContain('town')
  })

  it('has the piece that was paused play on at a Skip, where the only other piece is not ready', async () => {
    const { opener, says } = wings()
    const { radio, decks, fades } = tuned([first, town], { opener })
    await settle()
    decks[0].stands(10, 200)
    radio.pause()
    fades.length = 0

    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: first, next: town, status: 'loading' })
    expect([decks[0].src, decks[0].paused, decks[0].currentTime]).toEqual([first.audio, false, 10])
    expect(decks[1].opened).toBeNull()
    decks[0].says('playing')

    says.set('town', 'ready')
    decks[0].stands(12, 200)
    expect(radio.onAir().now).toBe(town)
    expect(decks[1].opened).toBe(town)
    expect(fades).toContainEqual([1, 1, SKIP_SECONDS])
  })

  it('has a file that has not said yet that it plays stay on at a Skip, where the only other piece is not ready', async () => {
    const { opener, says } = wings()
    const { radio, decks } = rig([first, town], { opener })

    radio.play()
    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: first, next: town, status: 'loading' })
    expect([decks[0].src, decks[0].paused]).toEqual([first.audio, false])
    expect(decks[1].opened).toBeNull()

    decks[0].says('playing')
    says.set('town', 'ready')
    decks[0].stands(3, 200)
    expect(radio.onAir().now).toBe(town)
  })

  it('is not given up on for two quick Skips past a piece that cannot be opened', async () => {
    const other = playable('other')
    const { radio, decks } = rig([town, other], wings())

    radio.play()
    for (let skips = 0; skips < 2; skips += 1) {
      // Each Skip goes to the other piece, which the deck cannot open, and the first is handed over once more.
      radio.skip()
      const live = decks.findIndex((deck) => deck.opened === other)
      decks[live].says('error')
      expect(radio.onAir()).toMatchObject({ now: town, status: 'loading', failed: false })
    }
  })

  it('is not waited for by a Skip from a pause either, where nothing has been heard of it yet', () => {
    const other = playable('other')
    const { radio, decks } = rig([town, other], wings())

    radio.play()
    radio.pause()
    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: other, status: 'loading' })
    expect(decks[0].opened).toBe(other)
  })

  it('is waited for where the recordings before it are not there: the radio does not go off for them', () => {
    const { radio, decks } = rig([first, second, town], wings())

    radio.play()
    decks[0].says('error')
    expect(radio.onAir()).toMatchObject({ now: second, failed: false })
    decks[0].says('error')
    expect(radio.onAir()).toMatchObject({ now: town, status: 'loading', failed: false })
    expect(decks[0].opened).toBe(town)
  })

  it('is waited for while a recording plays on, where the recording between them is not there: that one is asked for once, and the radio stays on', async () => {
    const { opener, says } = wings()
    const { radio, decks } = tuned([first, second, town], { opener, clock: () => 0 })
    await settle()

    // The deck beside the one that plays says so each time it is handed the file that is not there.
    let handed = 0
    const beat = (at: number) => {
      decks[0].stands(at, 200)
      if (decks[1].src !== second.audio || decks[1].currentTime !== 0) return
      handed += 1
      decks[1].currentTime = 1
      decks[1].says('error')
    }
    for (let more = 0; more < 60; more += 1) beat(cueing + more / 10)
    for (let more = 0; more < 60; more += 1) beat(crossing + more / 10)
    expect(handed).toBe(1)
    expect(radio.onAir()).toMatchObject({ now: first, next: town, status: 'playing', failed: false })

    says.set('town', 'ready')
    beat(crossing + 7)
    expect(radio.onAir().now).toBe(town)
  })

  it('comes back up where the recording that came up over it at a Skip is not there, and gives way once the next piece is ready', async () => {
    const other = playable('other')
    const { opener, says } = wings({ town: 'ready' })
    const { radio, decks, levels } = tuned([town, first, other], { opener })
    await settle()
    says.delete('town')
    decks[0].stands(30, Infinity)

    radio.skip()
    expect(radio.onAir().now).toBe(first)
    decks[1].says('error')
    expect(radio.onAir()).toMatchObject({ now: town, next: other, status: 'playing', failed: false })
    expect([decks[0].opened, decks[0].letGone]).toEqual([town, 0])
    expect(levels()[0]).toBe(1)

    says.set('other', 'ready')
    decks[0].stands(31, Infinity)
    expect(radio.onAir().now).toBe(other)
  })

  it('is left alone after its second failure however far apart the looks are, and the piece behind it is made ready', async () => {
    let now = 0
    const other = playable('other')
    const { opener, says, wanted } = wings()
    const { radio, decks } = tuned([first, town, other], { opener, clock: () => now })
    await settle()

    // It could not be opened, and is asked for anew. The next look comes more than the minute later, and finds the same.
    says.set('town', 'gone')
    decks[0].stands(cueing, 200)
    now = 100
    says.set('town', 'gone')
    decks[0].stands(cueing + 1, 200)
    expect(wanted.at(-1)).toBe('other')
    expect(radio.onAir().next).toBe(other)
  })

  it('is waited for in silence only where it is all there is to play', () => {
    const { radio, decks } = rig([town, playable('other')], wings())

    radio.play()
    expect(decks[0].opened).toBe(town)
    expect(decks[0].paused).toBe(false)
    expect(radio.onAir()).toMatchObject({ now: town, status: 'loading' })

    decks[0].says('playing')
    expect(radio.onAir().status).toBe('playing')
  })

  it('is passed over when it could not be opened, the second time too', async () => {
    const { opener, says } = wings()
    const { radio, decks } = tuned([first, town, second], { opener })
    await settle()

    // The first time it gives its place away, as a piece that is not ready does, and is opened anew.
    says.set('town', 'gone')
    decks[0].stands(cueing, 200)
    expect(radio.onAir()).toMatchObject({ now: first, next: second })
    expect(decks[1].src).toBe(second.audio)

    decks[0].stands(crossing, 200)
    expect(radio.onAir()).toMatchObject({ now: second, next: town })

    says.set('town', 'gone')
    decks[1].stands(cueing, 200)
    expect(radio.onAir()).toMatchObject({ now: second, next: first })
    decks[1].stands(crossing, 200)
    expect(radio.onAir().now).toBe(first)
    expect(decks.map((deck) => deck.opened)).toEqual([null, null])
  })

  it('is passed over when the deck that was handed it says it cannot be played', async () => {
    const { radio, decks } = tuned([first, town, second], wings({ town: 'ready' }))
    await settle()

    radio.skip()
    expect(decks[1].opened).toBe(town)

    decks[1].says('error')
    expect(decks[1].opened).toBeNull()
    expect(decks[1].src).toBe(second.audio)
    expect(radio.onAir()).toMatchObject({ now: second, failed: false })
  })

  it('plays on, turn after turn, where it is the only piece, and is not opened a second time', async () => {
    const { opener, wanted } = wings({ town: 'ready' })
    const { radio, decks } = tuned([town], { opener, turn: 200 })
    await settle()

    decks[0].stands(crossing, Infinity)
    expect(radio.onAir()).toMatchObject({ now: town, next: town, status: 'playing' })
    expect(radio.length()).toBe(400)
    expect(decks[0].opened).toBe(town)
    expect(decks[1].opened).toBeNull()
    expect(decks[0].letGone).toBe(0)
    expect(wanted).toEqual([])
  })

  it('plays on from a pause at a Skip where it is the only piece, and is not opened a second time', async () => {
    const { radio, decks } = tuned([town], wings({ town: 'ready' }))
    await settle()
    decks[0].stands(40, Infinity)

    radio.pause()
    radio.skip()
    expect(radio.onAir()).toMatchObject({ now: town, next: town, status: 'loading' })
    expect([decks[0].opened, decks[0].paused, decks[0].currentTime]).toEqual([town, false, 40])
    expect(decks[0].letGone).toBe(0)

    decks[0].says('playing')
    expect(radio.onAir().status).toBe('playing')
  })

  it('is begun again where it is when it ends by itself with more of its turn to come', async () => {
    const { radio, decks } = tuned([town, second], { ...wings({ town: 'ready' }), turn: 200 })
    await settle()

    // A piece whose loop is off plays through once.
    decks[0].currentTime = 40
    decks[0].ended = true
    decks[0].says('ended')
    expect(radio.onAir().now).toBe(town)
    expect(decks[0].opened).toBe(town)
    expect(decks[0].currentTime).toBe(0)
    expect(decks[0].plays).toBe(2)
    expect(decks[1].opened).toBeNull()

    decks[0].stands(10, Infinity)
    expect(radio.seconds()).toBe(50)
  })

  it('leaves with the list though it was waiting behind another piece: it is not played, nor made ready any more', async () => {
    const { opener, wanted } = wings()
    const { radio, decks } = tuned([first, town, second], { opener })
    await settle()
    decks[0].stands(cueing, 200)
    decks[0].stands(crossing, 200)
    expect(radio.onAir()).toMatchObject({ now: second, next: town, count: 3 })

    radio.update([first, second])
    expect(radio.onAir()).toMatchObject({ now: second, next: first, count: 2 })
    expect(wanted).toEqual(['town', null])
  })

  it('has nothing made ready once the radio has gone quiet', async () => {
    const { opener, wanted } = wings()
    const { radio, decks } = tuned([first, town], { opener })
    await settle()
    expect(wanted).toEqual(['town'])

    radio.update([])
    decks[0].ends()
    expect(radio.onAir()).toMatchObject({ now: null, status: 'off' })
    expect(wanted).toEqual(['town', null])
  })
})

describe('letting go', () => {
  it('hears nothing more from elements it has let go of', () => {
    const decks = [new Deck(), new Deck()]
    const radio = createRadio(list, { random: inOrder, turn: () => null })
    const letGo = radio.attach(decks, { wake: () => true, fade: () => {} })
    radio.play()

    letGo()
    decks[0].says('playing')
    expect(radio.onAir().status).toBe('loading')
  })
})
