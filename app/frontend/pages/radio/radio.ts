import type { Mix } from './mix'
import { createOrder } from './order'
import type { RadioPiece } from './piece'

/** How long one piece takes to give way to the next: both sound, one going down as the other comes up. */
export const CROSSFADE_SECONDS = 16
/** The same, when the next piece was asked for with Skip. */
export const SKIP_SECONDS = 3
/** How long before a crossfade the next piece is asked of the server, so it is there when it is to sound. */
export const CUE_SECONDS = 20
/** A crossfade takes a quarter of a piece at most, so a short piece is not all fade. */
const PART_OF_A_PIECE = 4

/**
 * What the radio asks of an audio element. The page hands it the two in its markup
 * (show.tsx), and a test hands it stand-ins.
 */
export interface Sound {
  src: string
  preload: string
  currentTime: number
  readonly duration: number
  readonly ended: boolean
  play(): Promise<void>
  pause(): void
  addEventListener(type: string, heard: () => void): void
  removeEventListener(type: string, heard: () => void): void
}

/** `off` is before the first press, and after the radio gave up. `loading` is from a press until the sound comes. */
export type Status = 'off' | 'loading' | 'playing' | 'paused'

/** What the page draws of the radio. It changes with a press or a word from an element, never by the second. */
export interface OnAir {
  /** The piece that plays: nothing until the first press. */
  now: RadioPiece | null
  /** The piece that follows it. */
  next: RadioPiece | null
  status: Status
  /** Every piece was tried and none could be played: the server cannot be reached, or the pieces are gone. */
  failed: boolean
  /** How many pieces the radio has to play. */
  count: number
}

interface Options {
  random?: () => number
  /** Calls back after so many seconds. What comes back takes the call back. */
  later?: (then: () => void, seconds: number) => () => void
}

const timeout: NonNullable<Options['later']> = (then, seconds) => {
  const timer = setTimeout(then, seconds * 1000)
  return () => clearTimeout(timer)
}

export type Radio = ReturnType<typeof createRadio>

/**
 * The radio: every published piece, one into the next, without end. It plays through two
 * decks, an audio element each. While one plays the other is handed the next piece ahead of
 * time, and as the playing one nears its end the other starts under it and the mix
 * (mix.ts) crosses them. The deck that came up is then the one that plays, and so on round.
 *
 * What moves it is the playing element's own word of where it stands, which a browser goes
 * on giving in a tab nobody is looking at, and never a frame or a timer of the page's: those
 * are slowed down there, and a radio is mostly not looked at.
 *
 * Where a piece stands by the second is the element's own clock, read with `seconds()` and
 * never kept here.
 */
export function createRadio(pieces: RadioPiece[], { random = Math.random, later = timeout }: Options = {}) {
  const order = createOrder(pieces, random)
  let decks: Sound[] = []
  let mix: Mix | null = null
  /** The piece each deck holds. */
  const holds: (RadioPiece | null)[] = [null, null]
  /** The deck that plays `now`. */
  let live = 0
  /** The deck of the piece that is going down under it, while two sound. */
  let leaving: number | null = null
  /** The piece the idle deck was handed ahead of time. */
  let cued: RadioPiece | null = null
  /** A piece that was taken and has not sounded. It plays before the order is asked again. */
  let held: RadioPiece | null = null
  /**
   * This browser plays only a deck that a press started, so the deck that was pressed plays
   * every piece, each when the one before it has ended, and nothing crosses.
   */
  let alone = false
  /** How many pieces in a row could not be played. */
  let misses = 0
  /** Takes back the call that puts the leaving deck to rest. */
  let unrest: (() => void) | null = null

  let state: OnAir = { now: null, next: order.peek(), status: 'off', failed: false, count: order.size() }
  const listening = new Set<() => void>()

  const set = (change: Partial<OnAir>) => {
    const after = { ...state, ...change }
    if ((Object.keys(after) as (keyof OnAir)[]).every((key) => after[key] === state[key])) return
    state = after
    for (const changed of listening) changed()
  }

  const other = (deck: number) => 1 - deck
  /** The list is read anew while the radio plays, so a piece is known by its address and not by the object. */
  const is = (piece: RadioPiece | null, one: RadioPiece | null) => piece !== null && piece.slug === one?.slug
  const peek = () => held ?? order.peek()
  const take = () => {
    const piece = held ?? order.take()
    held = null
    return piece
  }

  /** The element's own length once it has one. Until then, and for a stream with none, the server's. */
  const known = (deck: number) => Number.isFinite(decks[deck]?.duration) && decks[deck].duration > 0
  const length = (deck = live) => (known(deck) ? decks[deck].duration : (holds[deck]?.durationSec ?? 0))
  const crossfade = (seconds: number) => Math.min(CROSSFADE_SECONDS, seconds / PART_OF_A_PIECE)
  const sounding = () => state.status === 'playing' || state.status === 'loading'

  /** Hands a deck a piece, unless it holds that piece from the start already. */
  function put(deck: number, piece: RadioPiece) {
    const sound = decks[deck]
    if (is(holds[deck], piece) && is(cued, piece)) {
      if (sound.currentTime > 0) sound.currentTime = 0
    } else {
      sound.preload = 'auto'
      sound.src = piece.audio
    }
    holds[deck] = piece
  }

  /** Plays a deck. A play that another piece overtook is refused too, and that one is no news. */
  function start(deck: number) {
    const piece = holds[deck]
    decks[deck].play().catch((refusal: unknown) => {
      const overtaken = refusal instanceof Error && refusal.name === 'AbortError'
      if (!overtaken && holds[deck] === piece) refused(deck)
    })
  }

  /** Stops a deck that is not to be heard any more. */
  function rest(deck: number) {
    decks[deck]?.pause()
    mix?.fade(deck, 0, 0)
    if (leaving === deck) leaving = null
  }

  /**
   * A browser would not play a deck. One that came up under another without a press is a
   * browser that plays only what was pressed: the piece that was going down comes back up
   * and plays to its end, the piece that was refused follows it there, and from then on the
   * one deck plays everything. A deck that was pressed and still refused waits for a press.
   */
  function refused(deck: number) {
    if (deck !== live) return
    if (leaving !== null) {
      unrest?.()
      alone = true
      held = holds[deck]
      holds[deck] = null
      live = leaving
      leaving = null
      mix?.fade(live, 1, 1)
      set({ now: holds[live], next: held })
    } else {
      set({ status: state.now && state.status !== 'off' ? 'paused' : 'off' })
    }
  }

  /**
   * On to the next piece, which comes up over so many seconds while the playing one goes
   * down: none, where it is to sound at once. `same` puts it on the deck that plays, in
   * place of a piece that would not.
   */
  function follow(seconds: number, same = alone) {
    const piece = take()
    if (!piece) return quiet(false)

    if (same) {
      // A piece that is going down under this deck goes on down, and is stopped when it has.
      put(live, piece)
      if (leaving === null) mix?.fade(live, 1, 0)
    } else {
      // Two decks, so two pieces at most: a third cuts the one that was going down.
      unrest?.()
      if (leaving !== null) rest(leaving)
      const from = live
      live = other(from)
      put(live, piece)
      mix?.fade(live, 0, 0)
      mix?.fade(live, 1, seconds)
      mix?.fade(from, 0, seconds)
      if (seconds > 0 && sounding()) {
        leaving = from
        // A piece that was skipped does not end by itself: it is stopped when it has gone down.
        unrest = later(() => leaving === from && rest(from), seconds)
      } else {
        rest(from)
      }
    }
    cued = null
    set({ now: piece, next: peek(), status: leaving === null ? 'loading' : state.status, failed: false })
    start(live)
  }

  /** Nothing plays: the list is empty, or every piece was tried and none would play. */
  function quiet(failed: boolean) {
    unrest?.()
    for (const deck of [0, 1]) rest(deck)
    cued = null
    misses = 0
    set({ now: null, next: peek(), status: 'off', failed })
  }

  /** A piece could not be played. The next is tried in its place, until every piece has been. */
  function missed() {
    misses += 1
    if (misses >= Math.max(order.size(), 1)) quiet(true)
    else follow(0, true)
  }

  /** Hands the idle deck the next piece ahead of time, so the server has sent its start when it is to sound. */
  function cue() {
    const piece = peek()
    const idle = other(live)
    if (!piece || alone || leaving !== null || misses >= order.size()) return
    decks[idle].preload = 'auto'
    decks[idle].src = piece.audio
    holds[idle] = piece
    cued = piece
  }

  /** Reads where the playing piece stands: near its end the next is handed over, and then crossed in. */
  function watch() {
    if (!state.now || !sounding() || alone) return
    const left = length() - decks[live].currentTime
    const cross = crossfade(length())
    if (!cued && left <= cross + CUE_SECONDS) cue()
    // With nothing to follow it, a piece plays to its end.
    if (left <= cross && peek()) follow(Math.max(left, 0))
  }

  const heard = (deck: number): Record<string, () => void> => ({
    timeupdate: () => {
      if (deck === live) watch()
    },
    playing: () => {
      if (deck !== live || !sounding()) return
      misses = 0
      set({ status: 'playing' })
    },
    // Paused by something other than the page: a headset taken off, a call, the system's own control.
    pause: () => {
      if (deck === live && sounding() && !decks[deck].ended) set({ status: 'paused' })
    },
    ended: () => {
      if (deck === leaving) rest(deck)
      // No crossfade was begun: the piece was too short to be told of, or nothing crosses here.
      else if (deck === live && sounding()) follow(0)
    },
    error: () => {
      if (deck === live && state.now && state.status !== 'off') return missed()
      if (deck === leaving || !is(cued, holds[deck])) return
      // The piece that was handed over ahead of time is not there: it is passed over.
      if (is(cued, peek())) take()
      cued = null
      misses += 1
      set({ next: peek() })
    },
  })

  /** Starts the radio at a press: the first piece, and the deck beside it made ready. */
  function begin() {
    const piece = take()
    if (!piece) return set({ failed: false })
    misses = 0
    put(live, piece)
    mix?.fade(live, 1, 0)
    mix?.fade(other(live), 0, 0)
    set({ now: piece, next: peek(), status: 'loading', failed: false })
    start(live)
    cue()
    // A deck that has played once in a press may play again without one, where a browser
    // asks that of each element. It is silent in the mix, and stopped as soon as it runs.
    const idle = other(live)
    if (cued) void decks[idle].play().then(() => idle !== live && idle !== leaving && decks[idle].pause()).catch(() => {})
  }

  /** Play: the radio starts, or goes on where it was paused. Every call is a press, which is what lets sound start. */
  function play() {
    if (decks.length === 0 || sounding()) return
    const exact = mix?.wake() ?? false
    if (state.status === 'off') {
      // Without an audio context a deck's level is the element's own volume, which a phone does not let a page set.
      alone = alone || !exact
      return begin()
    }
    set({ status: 'loading' })
    start(live)
    if (leaving !== null) start(leaving)
  }

  function pause() {
    if (!sounding()) return
    set({ status: 'paused' })
    decks[live].pause()
    if (leaving !== null) decks[leaving].pause()
  }

  /** The next piece, now. It comes up quickly over the one that plays. */
  function skip() {
    if (decks.length === 0) return
    if (state.status === 'off') return play()
    mix?.wake()
    if (state.status === 'paused') {
      if (leaving !== null) rest(leaving)
      set({ status: 'loading' })
      return follow(0, true)
    }
    follow(alone ? 0 : SKIP_SECONDS)
  }

  return {
    /** Takes the two audio elements and the mix they sound through. What comes back lets go of them. */
    attach(elements: Sound[], through: Mix): () => void {
      decks = elements
      mix = through
      const hearing = elements.map((_, deck) => heard(deck))
      elements.forEach((element, deck) => {
        for (const [event, hear] of Object.entries(hearing[deck])) element.addEventListener(event, hear)
      })
      return () => {
        elements.forEach((element, deck) => {
          for (const [event, hear] of Object.entries(hearing[deck])) element.removeEventListener(event, hear)
        })
        unrest?.()
        if (decks === elements) decks = []
      }
    },

    subscribe(changed: () => void): () => void {
      listening.add(changed)
      return () => {
        listening.delete(changed)
      }
    },

    /** The same object until something changes, so React can hold it. */
    onAir: (): OnAir => state,

    play,
    pause,
    skip,

    /** Play where the radio is off or paused, pause where it sounds. */
    toggle: () => (sounding() ? pause() : play()),

    /** The list as the server has it now: a piece published since joins the round, one taken down leaves it. */
    update(list: RadioPiece[]) {
      order.update(list)
      set({ next: peek(), count: order.size() })
    },

    /** Where the playing piece stands and how long it is, by its element's clock. */
    seconds: (): number => decks[live]?.currentTime ?? 0,
    length: (): number => length(),

    /** How many seconds until the next piece begins to come up. Nothing while nothing plays. */
    untilNext(): number | null {
      if (!state.now || !state.next || decks.length === 0) return null
      const left = length() - decks[live].currentTime
      return Math.max(0, alone ? left : left - crossfade(length()))
    },
  }
}
