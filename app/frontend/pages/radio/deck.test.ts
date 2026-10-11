// One of the page's two decks, against stand-ins for its audio element, for the mix and for
// a playable piece on its stage: what it passes on of the element while it plays a file, and
// what it says in the element's place while it plays a piece live.

import { describe, expect, it } from 'vitest'

import type { Stage } from '@/player/stage'

import { createDeck, HUSH_SECONDS } from './deck'
import type { LivePiece, LivePieces } from './live'
import type { Stand } from './mix'
import type { RadioPiece } from './piece'

const town: RadioPiece = { slug: 'town', title: 'Town', by: 'Ada', durationSec: 32, path: '/square/town', audio: null, file: '/square/town/piece', cover: null, coverSmall: null }

/** An audio element as far as a deck asks of one: it keeps what it was told. */
class Element extends EventTarget {
  src = ''
  preload = 'none'
  currentTime = 0
  duration = NaN
  ended = false
  paused = true
  plays = 0
  loads = 0
  play() {
    this.plays += 1
    this.paused = false
    return Promise.resolve()
  }
  pause() {
    this.paused = true
  }
  getAttribute(name: string) {
    return name === 'src' && this.src !== '' ? this.src : null
  }
  removeAttribute(name: string) {
    if (name === 'src') this.src = ''
  }
  load() {
    this.loads += 1
  }
  says(event: string) {
    this.dispatchEvent(new Event(event))
  }
}

/** A piece on its stage: it plays and stops when told, and a test says when a beat falls or the piece runs out. */
function staged() {
  const listeners = new Set<() => void>()
  const beats = new Set<() => void>()
  const state = { playing: false }
  const seen = { plays: 0, stops: 0, closed: 0, starts: true }
  const changed = () => {
    for (const listener of [...listeners]) listener()
  }
  const stage = {
    state,
    async play() {
      seen.plays += 1
      state.playing = seen.starts
      changed()
    },
    async stop() {
      seen.stops += 1
      state.playing = false
      changed()
    },
    subscribe(listener: () => void) {
      listeners.add(listener)
      return () => void listeners.delete(listener)
    },
    onBeat(listener: () => void) {
      beats.add(listener)
      return () => void beats.delete(listener)
    },
    async close() {
      seen.closed += 1
    },
  } as unknown as Stage
  return {
    stage,
    seen,
    beat: () => [...beats].forEach((beat) => beat()),
    /** The piece has played through: its loop is off. */
    runsOut() {
      state.playing = false
      changed()
    },
    heard: () => listeners.size + beats.size,
  }
}

/** The deck, its element, the mix's clock and levels, and the piece its `claim` hands over. */
function rig(at = 1) {
  const element = new Element()
  const clock = { currentTime: 100 }
  const inputs = [{ name: 'first level' }, { name: 'second level' }]
  const stand: Stand = { context: () => clock as unknown as AudioContext, input: (deck) => inputs[deck] as unknown as AudioNode }
  const made = staged()
  let open: (stage: Stage) => void = () => {}
  let fail: (why: Error) => void = () => {}
  /** The piece's own level: it writes down where it was sent, and by when. */
  const output = {
    into: [] as unknown[],
    connect: (node: unknown) => void output.into.push(node),
    sent: [] as [to: number, by: number][],
    /** Where each move began: the deck says so itself, and does not ask the level where it stands. */
    from: [] as number[],
    gain: {
      get value(): number {
        throw new Error('a level on its way is not asked where it stands')
      },
      cancelScheduledValues() {},
      setValueAtTime(from: number) {
        output.from.push(from)
      },
      linearRampToValueAtTime(to: number, by: number) {
        output.sent.push([to, by])
      },
    },
  }
  const live = {
    piece: town,
    output: output as unknown as GainNode,
    stage: new Promise<Stage>((resolve, reject) => {
      open = resolve
      fail = reject
    }),
    state: 'opening' as const,
    closed: 0,
    close() {
      live.closed += 1
    },
  }
  const claimed: RadioPiece[] = []
  const pieces = {
    here: true,
    want() {},
    state: () => 'opening' as const,
    on() {},
    claim(piece: RadioPiece): LivePiece | null {
      claimed.push(piece)
      return pieces.here ? live : null
    },
  } satisfies LivePieces & { here: boolean }
  const deck = createDeck(element as unknown as HTMLAudioElement, at, pieces, stand)
  const said: string[] = []
  for (const event of ['timeupdate', 'playing', 'pause', 'ended', 'error']) deck.addEventListener(event, () => void said.push(event))
  return { deck, element, clock, inputs, live, output, claimed, pieces, said, opens: () => open(made.stage), fails: () => fail(new Error('no')), ...made }
}

/** Lets what was promised be heard. */
const settle = () => new Promise<void>((done) => setTimeout(done))

describe('a deck that plays a file', () => {
  it('is its audio element: what it is handed, where it stands and what it says', async () => {
    const { deck, element, said } = rig()

    deck.preload = 'auto'
    deck.src = '/square/fog/audio'
    expect([element.src, element.preload]).toEqual(['/square/fog/audio', 'auto'])
    expect(deck.src).toBe('/square/fog/audio')

    await deck.play()
    expect(element.plays).toBe(1)
    element.duration = 64
    element.currentTime = 12
    expect([deck.currentTime, deck.duration, deck.ended]).toEqual([12, 64, false])
    deck.currentTime = 0
    expect(element.currentTime).toBe(0)

    for (const event of ['playing', 'timeupdate', 'pause', 'ended', 'error']) element.says(event)
    expect(said).toEqual(['playing', 'timeupdate', 'pause', 'ended', 'error'])

    deck.pause()
    expect(element.paused).toBe(true)
  })

  it('stops passing on what a listener was taken off', () => {
    const { deck, element } = rig()
    let heard = 0
    const hear = () => void (heard += 1)
    deck.addEventListener('timeupdate', hear)

    element.says('timeupdate')
    deck.removeEventListener('timeupdate', hear)
    element.says('timeupdate')
    expect(heard).toBe(1)
  })
})

describe('a deck handed a playable piece', () => {
  it('empties its element, takes the piece over and leads its sound into its own level of the mix', () => {
    const { deck, element, claimed, output, inputs } = rig(1)
    deck.src = '/square/fog/audio'
    void deck.play()

    deck.open?.(town)
    expect([element.src, element.paused, element.loads]).toEqual(['', true, 1])
    expect(claimed).toEqual([town])
    expect(output.into).toEqual([inputs[1]])
    expect([deck.src, deck.duration, deck.currentTime, deck.ended]).toEqual(['', Infinity, 0, false])
  })

  it('starts the piece once it is open, says that it plays, and stands where the audio clock says it has sounded to', async () => {
    const { deck, clock, said, seen, opens } = rig()
    deck.open?.(town)

    let played = false
    void deck.play().then(() => (played = true))
    await settle()
    expect([seen.plays, played, said]).toEqual([0, false, []])

    opens()
    await settle()
    expect([seen.plays, played, said]).toEqual([1, true, ['playing']])

    clock.currentTime = 112.5
    expect(deck.currentTime).toBe(12.5)
  })

  it('starts a piece that was open already at once', async () => {
    const { deck, said, seen, opens } = rig()
    deck.open?.(town)
    opens()
    await settle()
    expect(seen.plays).toBe(0)

    await deck.play()
    expect([seen.plays, said]).toEqual([1, ['playing']])
  })

  it('says where it stands on each beat while it sounds, and on none while it does not', async () => {
    const { deck, said, opens, beat } = rig()
    deck.open?.(town)
    opens()
    await settle()

    beat()
    expect(said).toEqual([])

    await deck.play()
    beat()
    beat()
    expect(said).toEqual(['playing', 'timeupdate', 'timeupdate'])

    deck.pause()
    await settle()
    beat()
    expect(said).toEqual(['playing', 'timeupdate', 'timeupdate'])
  })

  it('stops the piece at a pause and keeps its place in its turn, and begins it again at a play', async () => {
    const { deck, clock, said, seen, opens } = rig()
    deck.open?.(town)
    opens()
    await deck.play()

    clock.currentTime = 130
    deck.pause()
    await settle()
    expect(seen.stops).toBe(1)
    // Stopped by the deck: nothing has ended.
    expect([deck.ended, said]).toEqual([false, ['playing']])

    clock.currentTime = 500
    expect(deck.currentTime).toBe(30)

    await deck.play()
    expect(seen.plays).toBe(2)
    clock.currentTime = 504
    expect(deck.currentTime).toBe(34)
  })

  it('is quiet at a pause as a file is: the piece\'s own level goes down under what rings on, and comes back at the play', async () => {
    const { deck, clock, output, opens } = rig()
    deck.open?.(town)
    opens()
    await deck.play()
    // Up from where it stood, which is where a piece is opened: nothing to hear in that.
    expect(output.sent).toEqual([[1, 100 + HUSH_SECONDS]])

    clock.currentTime = 130
    deck.pause()
    expect(output.sent.at(-1)).toEqual([0, 130 + HUSH_SECONDS])

    clock.currentTime = 131
    await deck.play()
    expect(output.sent.at(-1)).toEqual([1, 131 + HUSH_SECONDS])
    // Each move began where the one before it had ended.
    expect(output.from).toEqual([1, 1, 0])
  })

  it('brings the level back from where it stood when a play comes before the pause has gone all the way down', async () => {
    const { deck, clock, output, opens } = rig()
    deck.open?.(town)
    opens()
    await deck.play()

    clock.currentTime = 130
    deck.pause()
    clock.currentTime = 130 + HUSH_SECONDS / 4
    await deck.play()
    expect(output.from.at(-1)).toBeCloseTo(0.75)
    expect(output.sent.at(-1)).toEqual([1, 130 + HUSH_SECONDS / 4 + HUSH_SECONDS])
  })

  it('is heard when it is played again before the play that a pause cut short has started it', async () => {
    const { deck, clock, output, said, seen, opens } = rig()
    deck.open?.(town)
    opens()
    await settle()
    const first = deck.play().catch((refusal: Error) => refusal.name)
    clock.currentTime = 101
    deck.pause()
    clock.currentTime = 102
    await deck.play()

    expect(await first).toBe('AbortError')
    // The pause stopped what the first play had started, so it was started once more, and nothing failed.
    expect([seen.plays, seen.stops, said]).toEqual([2, 1, ['playing']])
    expect(output.sent.at(-1)).toEqual([1, 102 + HUSH_SECONDS])
  })

  it('does not start a piece that was paused before it had opened', async () => {
    const { deck, said, seen, opens } = rig()
    deck.open?.(town)
    const refused = deck.play().catch((refusal: Error) => refusal.name)
    deck.pause()

    opens()
    await settle()
    expect([seen.plays, said]).toEqual([0, []])
    expect(await refused).toBe('AbortError')
  })

  it('says nothing of its element while it plays a piece live', async () => {
    const { deck, element, said, opens } = rig()
    deck.src = '/square/fog/audio'
    deck.open?.(town)
    opens()
    await deck.play()

    // An element that was just emptied still says that it paused.
    for (const event of ['pause', 'timeupdate', 'ended', 'error']) element.says(event)
    expect(said).toEqual(['playing'])
  })

  it('says it has ended when the piece plays through by itself, and begins it again at the next play', async () => {
    const { deck, clock, said, seen, opens, runsOut } = rig()
    deck.open?.(town)
    opens()
    await deck.play()

    clock.currentTime = 140
    runsOut()
    expect(said).toEqual(['playing', 'ended'])
    expect([deck.ended, deck.currentTime]).toEqual([true, 40])

    // The radio begins it again where it is: its count starts over, and the turn is the radio's to keep.
    deck.currentTime = 0
    await deck.play()
    expect([seen.plays, deck.ended, deck.currentTime]).toEqual([2, false, 0])
  })

  it('says the piece cannot be played when it cannot be opened, and its play is no refusal of the browser\'s', async () => {
    const { deck, said, fails } = rig()
    deck.open?.(town)
    const refused = deck.play().catch((refusal: Error) => refusal.name)

    fails()
    await settle()
    expect(said).toEqual(['error'])
    expect(await refused).toBe('AbortError')
  })

  it('says so too when the piece would not start', async () => {
    const { deck, said, seen, opens } = rig()
    seen.starts = false
    deck.open?.(town)
    opens()
    const refused = deck.play().catch((refusal: Error) => refusal.name)

    await settle()
    expect(said).toEqual(['error'])
    expect(await refused).toBe('AbortError')
  })

  it('says so, once the radio has done what it was doing, where nothing can be played live', async () => {
    const { deck, pieces, said, output } = rig()
    pieces.here = false

    deck.open?.(town)
    const refused = deck.play().catch((refusal: Error) => refusal.name)
    expect(said).toEqual([])

    await settle()
    expect(said).toEqual(['error'])
    expect(await refused).toBe('AbortError')
    expect(output.into).toEqual([])
  })
})

describe('a deck that is done with its piece', () => {
  it('closes it when it is let go of, hears no more of it, and refuses the play that waited for it', async () => {
    const { deck, live, said, opens, beat, heard } = rig()
    deck.open?.(town)
    opens()
    await deck.play()
    expect(heard()).toBe(2)

    deck.letGo?.()
    expect(live.closed).toBe(1)
    expect(heard()).toBe(0)
    beat()
    expect(said).toEqual(['playing'])
    expect(await deck.play().catch((refusal: Error) => refusal.name)).toBe('AbortError')
  })

  it('closes it when it is handed a file, and is its element again', async () => {
    const { deck, element, live, said, opens } = rig()
    deck.open?.(town)
    opens()
    await deck.play()

    deck.src = '/square/fog/audio'
    expect(live.closed).toBe(1)
    expect(element.src).toBe('/square/fog/audio')
    element.says('timeupdate')
    expect(said).toEqual(['playing', 'timeupdate'])
  })

  it('never starts a piece that opened after it was let go of', async () => {
    const { deck, live, said, seen, opens } = rig()
    deck.open?.(town)
    const refused = deck.play().catch((refusal: Error) => refusal.name)

    deck.letGo?.()
    opens()
    await settle()
    expect([seen.plays, live.closed, said]).toEqual([0, 1, []])
    expect(await refused).toBe('AbortError')
  })

  it('lets go of nothing while it plays a file', () => {
    const { deck, element } = rig()
    deck.src = '/square/fog/audio'

    deck.letGo?.()
    expect(element.src).toBe('/square/fog/audio')
  })
})

describe('a deck in the first press', () => {
  /** What the element was handed is a WAV file of so many frames of silence. */
  function silenceOf(src: string) {
    const [head, body] = src.split(',')
    const bytes = Uint8Array.from(atob(body!), (letter) => letter.charCodeAt(0))
    const text = (at: number) => String.fromCharCode(...bytes.slice(at, at + 4))
    return { head, marks: [text(0), text(8), text(36)], frames: bytes.length - 44, sound: new Set(bytes.slice(44)) }
  }

  it('plays a moment of silence where it plays a piece live, and stops: its element has then played in the press', async () => {
    const { deck, element, said, opens, seen } = rig()
    deck.open(town)
    void deck.play()
    opens()
    await settle()
    said.length = 0

    deck.pressed?.()
    expect(silenceOf(element.src)).toEqual({ head: 'data:audio/wav;base64', marks: ['RIFF', 'WAVE', 'data'], frames: 400, sound: new Set([128]) })
    expect(element.plays).toBe(1)
    await settle()
    expect(element.paused).toBe(true)

    // The radio hears nothing of it, and the piece plays on.
    for (const event of ['playing', 'timeupdate', 'pause', 'ended']) element.says(event)
    expect(said).toEqual([])
    expect([deck.src, deck.duration, seen.stops]).toEqual(['', Infinity, 0])
  })

  it('plays it where it has nothing to play yet, says nothing of it, and is its element again once it is handed a file', async () => {
    const { deck, element, said } = rig()

    deck.pressed?.()
    expect(element.src.startsWith('data:audio/wav;base64,')).toBe(true)
    expect(element.plays).toBe(1)
    expect(deck.src).toBe('')
    await settle()
    expect(element.paused).toBe(true)
    for (const event of ['playing', 'pause', 'ended']) element.says(event)
    expect(said).toEqual([])

    deck.src = '/square/fog/audio'
    expect([element.src, deck.src]).toEqual(['/square/fog/audio', '/square/fog/audio'])
    element.says('playing')
    expect(said).toEqual(['playing'])
  })

  it('does nothing where it holds a file: the radio plays that one in the press itself', () => {
    const { deck, element } = rig()
    deck.src = '/square/fog/audio'

    deck.pressed?.()
    expect([element.src, element.plays]).toEqual(['/square/fog/audio', 0])
  })

  it('leaves a file alone that it was handed before the silence had started', async () => {
    const { deck, element } = rig()

    deck.pressed?.()
    deck.src = '/square/fog/audio'
    void deck.play()
    await settle()
    expect([element.src, element.paused]).toEqual(['/square/fog/audio', false])
  })
})
