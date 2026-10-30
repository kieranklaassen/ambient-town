import type { Mix } from './mix'
import { createOrder } from './order'
import { playedLive, type RadioPiece } from './piece'

/** How long one piece takes to give way to the next: both sound, one going down as the other comes up. */
export const CROSSFADE_SECONDS = 16
/** The same, when the next piece was asked for with Skip. */
export const SKIP_SECONDS = 3
/** How long before a crossfade the next piece is asked of the server, so it is there when it is to sound. */
export const CUE_SECONDS = 20
/** A crossfade takes a quarter of a piece at most, so a short piece is not all fade. */
const PART_OF_A_PIECE = 4
/**
 * How long a piece is on the air: its turn, drawn anew for each piece between these two. A
 * piece that is longer gives way when its turn is out, and one that is shorter is begun
 * again, crossed into itself, until it is.
 */
export const TURN_SECONDS = { shortest: 180, longest: 360 }
/**
 * A turn gives by this much either way, so that it ends with the piece's own end where
 * that is near: a piece is not cut off within a minute of its end, and is not begun again
 * with less than a minute of its turn to come. A piece shorter than two minutes is begun
 * again for as little as half its own length, so that its turn ends near where it was drawn.
 */
export const SPARE_SECONDS = 60
/**
 * How long a playable piece that could not be opened twice running is left alone before
 * it is asked of the server again.
 */
export const RETRY_SECONDS = 60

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
  /**
   * Hands the deck a playable piece, to be played live in place of a file. The page's own
   * decks can (deck.ts), and a radio is handed such pieces only where it was given what
   * makes them ready (`Options.opener`).
   */
  open?(piece: RadioPiece): void
  /** The deck is done with what it holds: a piece played live is closed. A file just stays. */
  letGo?(): void
  /**
   * Told inside the first press of a deck that plays no file in it: one that plays a piece
   * live, or has nothing to be handed yet. Its element is started and stopped there all the
   * same, so it may play a file later with no press, where a browser asks that of each element.
   */
  pressed?(): void
}

/** How far a playable piece has come towards sounding: on its way, there, or not to be had. */
export type Readiness = 'opening' | 'ready' | 'gone'

/**
 * What makes playable pieces ready, apart from the decks (live.ts). A deck is handed a
 * file twenty seconds before it is to sound. A playable piece takes longer: its file is
 * fetched and every sound in it is rendered. So the one that comes up soonest is made
 * ready from the moment the piece before it goes on the air, on no deck, and a deck takes
 * it over when it is to sound.
 */
export interface Opener {
  /**
   * The playable piece that comes up soonest, to be made ready from now on. With none, or
   * with another, a piece that was being made ready and that no deck took is let go.
   */
  want(piece: RadioPiece | null): void
  /** How far a piece has come. `opening` too of one that nobody has asked for yet. */
  state(piece: RadioPiece): Readiness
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
  /** A piece's turn in seconds, asked for as each piece goes on the air. With none, a piece plays once, whole. */
  turn?: () => number | null
  /** Calls back after so many seconds. What comes back takes the call back. */
  later?: (then: () => void, seconds: number) => () => void
  /** What makes playable pieces ready. With none, the radio plays the pieces there is audio of and no others. */
  opener?: Opener
  /** The time in seconds, from wherever it is counted. */
  clock?: () => number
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
 * A piece is on the air for its turn (TURN_SECONDS), and not for its own length: a long
 * piece gives way to the next when its turn is out, and a short one is begun again on the
 * other deck and crossed into itself until it is.
 *
 * A playable piece with no audio beside it is played live (`playedLive`): a deck is handed
 * the piece itself, and plays it with the instrument's engine into the same mix. It has no
 * end, so it plays for its turn and gives way as a long piece does. It takes a while to be
 * made ready, which is done ahead of time and apart from the decks (`Opener`).
 *
 * Where a piece stands by the second is the element's own clock, read with `seconds()` and
 * never kept here.
 */
export function createRadio(pieces: RadioPiece[], options: Options = {}) {
  const { random = Math.random, later = timeout, opener, clock = () => Date.now() / 1000 } = options
  const drawn = options.turn ?? (() => Math.round(TURN_SECONDS.shortest + random() * (TURN_SECONDS.longest - TURN_SECONDS.shortest)))
  /** With nothing to make a playable piece ready, the radio is the pieces there is audio of. */
  const playable = (list: RadioPiece[]) => (opener ? list : list.filter((piece) => !playedLive(piece)))
  const order = createOrder(playable(pieces), random)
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
  /**
   * The line: the pieces another piece went past on its way on the air, as they stood. They
   * come up before what the order has. Nothing in it changes place, a piece stands in it
   * once, and it leaves when it goes on the air.
   */
  const held: RadioPiece[] = []
  /** The pieces in the line that a later place has been given up for: each has been waited for past a round of its own. */
  const late = new Set<string>()
  /**
   * This browser plays only a deck that a press started, so the deck that was pressed plays
   * every piece, each when the one before it has ended, and nothing crosses.
   */
  let alone = false
  /** How many pieces in a row were put on the air and could not be played, with none that played between them. */
  let misses = 0
  /** The turn of the piece that plays, in seconds. With none, it plays once, whole. */
  let turn: number | null = null
  /** How much of the turn was over when each deck began the pass it plays. */
  const began = [0, 0]
  /** The pass that plays is the piece's last, whatever is left of its turn: it could not be begun again. */
  let last = false
  /** Takes back the call that puts the leaving deck to rest. */
  let unrest: (() => void) | null = null
  /**
   * A Skip was pressed for a playable piece that is not ready, with nothing that could go
   * before it: the piece on the air plays on, and gives way as soon as that one is ready.
   * Until then every look for what follows is a Skip's, for another piece.
   */
  let hurried = false
  /**
   * The pieces that could not be opened or played, each with when that was last found,
   * whether it has been asked for again since, and whether that failed too. A playable
   * piece that fails once is opened anew at once. One that fails then too is left alone
   * for RETRY_SECONDS from then, however often the radio looks at what comes next and
   * however far apart its looks are. A recording whose file a deck could not play is left
   * alone for as long from the first time: until then it does not count as a piece that
   * can sound. A piece that plays after all is not kept here, and nor is one that has left
   * the list.
   */
  const unopened = new Map<string, { at: number; again: boolean; twice: boolean }>()
  /** The playable piece that is being made ready. */
  let making: RadioPiece | null = null
  /** The piece on the air has said that it plays, at least once since it came on. */
  let sounded = false
  /** There is a piece on the list that is played live. With none, nothing is looked for ahead of its time. */
  let lives = playable(pieces).some(playedLive)

  let state: OnAir = { now: null, next: order.peek(), status: 'off', failed: false, count: order.size() }
  const listening = new Set<() => void>()

  const other = (deck: number) => 1 - deck
  /** The list is read anew while the radio plays, so a piece is known by its address and not by the object. */
  const is = (piece: RadioPiece | null, one: RadioPiece | null) => piece !== null && piece.slug === one?.slug
  /** The piece that stands at a place: in the line, or so many places past its end in the order. */
  const standing = (at: number) => (at < held.length ? held[at] : order.at(at - held.length))
  /** How far on anything is looked for. Every piece stands once in a round: the line and two rounds hold them all. */
  const places = () => held.length + 2 * order.size()
  /**
   * The playable piece to be made ready: the one that comes up soonest after the piece on
   * the air, with no file before it, which can sound without it. A piece that is being made
   * ready is kept to for as long as it still comes up, whatever has come to stand before
   * it: one that takes long is not begun anew for a piece that could not be opened before.
   */
  function coming(): RadioPiece | null {
    if (!lives) return null
    let soonest: RadioPiece | null = null
    let files = false
    for (let at = 0; at < places(); at += 1) {
      const piece = standing(at)
      if (!piece) break
      if (is(piece, state.now)) continue
      if (!playedLive(piece)) {
        // A recording that could not be played just now stands in nobody's way.
        if (lost(piece)) continue
        if (!making) break
        files = true
      } else if (!lost(piece)) {
        if (is(piece, making)) return piece
        if (!files && !soonest) soonest = piece
      }
    }
    return soonest
  }

  const set = (change: Partial<OnAir>) => {
    const after = { ...state, ...change }
    const same = (Object.keys(after) as (keyof OnAir)[]).every((key) => after[key] === state[key])
    if (!same) state = after
    // Asked for whether or not anything the page draws has changed. Nothing is made ready while the radio is off.
    const wanted = state.now ? coming() : null
    making = wanted
    opener?.want(wanted)
    const found = wanted && unopened.get(wanted.slug)
    if (found) found.again = true
    if (same) return
    for (const changed of listening) changed()
  }

  /** The element's own length once it has one. Until then, and for a stream with none, the server's. A piece played live has no end. */
  const known = (deck: number) => Number.isFinite(decks[deck]?.duration) && decks[deck].duration > 0
  const length = (deck = live) => {
    const piece = holds[deck]
    if (piece && playedLive(piece)) return Infinity
    return known(deck) ? decks[deck].duration : (piece?.durationSec ?? 0)
  }
  const crossfade = (seconds: number) => Math.min(CROSSFADE_SECONDS, seconds / PART_OF_A_PIECE)
  const sounding = () => state.status === 'playing' || state.status === 'loading'

  /**
   * Where in a pass the piece gives way to the next, for a pass that began so far into the
   * turn: at the turn's end, or at the pass's own end where the turn ends within the spare
   * of it. Nothing where the pass runs out with more of the turn to come than that: the
   * piece is then begun again.
   */
  function closes(from: number, whole: number): number | null {
    if (turn === null || last) return whole
    const over = turn - from
    if (over - whole >= Math.min(SPARE_SECONDS, whole / 2)) return null
    return over > whole - SPARE_SECONDS ? whole : Math.max(over, 0)
  }

  /** A new piece goes on the air: its turn is drawn, and none of it is over. */
  function takesTurn(deck: number) {
    turn = drawn()
    began[deck] = 0
    last = false
    sounded = false
  }

  /**
   * How long the piece that plays is on the air in all, and how long from now until it
   * begins to give way: the passes still to come are counted through to the one it ends in.
   */
  function ahead(): { whole: number; until: number } | null {
    const pass = length()
    if (!(pass > 0) || decks.length === 0) return null
    const step = alone ? pass : pass - crossfade(pass)
    const fade = alone ? 0 : crossfade(pass)
    let from = began[live]
    for (let passes = 0; passes < 1000; passes += 1) {
      const stop = closes(from, pass)
      if (stop !== null) {
        const whole = from + stop
        return { whole, until: Math.max(0, whole - fade - (began[live] + decks[live].currentTime)) }
      }
      from += step
    }
    return null
  }

  /** Hands a deck what a piece is played from: its audio, or the piece itself where it is played live. */
  function hand(deck: number, piece: RadioPiece) {
    const sound = decks[deck]
    sound.preload = 'auto'
    if (piece.audio !== null) sound.src = piece.audio
    else sound.open?.(piece)
  }

  /** Hands a deck a piece, unless it holds that piece from the start already. */
  function put(deck: number, piece: RadioPiece) {
    const sound = decks[deck]
    if (is(holds[deck], piece) && is(cued, piece)) {
      if (sound.currentTime > 0) sound.currentTime = 0
    } else {
      hand(deck, piece)
    }
    holds[deck] = piece
  }

  /** A piece that is left alone for now: a playable one that could not be opened twice running, or a recording a deck could not play. */
  function lost(piece: RadioPiece) {
    const found = unopened.get(piece.slug)
    // Only the time it is left alone runs out. A first failure waits for its second look, however late that comes.
    if (found?.twice && clock() - found.at >= RETRY_SECONDS) unopened.delete(piece.slug)
    return unopened.get(piece.slug)?.twice ?? false
  }

  /** A deck could not play a recording: it is left alone for now, and until then nothing looks to it as a piece that can sound. */
  function unplayed(piece: RadioPiece | null) {
    if (piece && !playedLive(piece)) unopened.set(piece.slug, { at: clock(), again: true, twice: true })
  }

  /**
   * How far a playable piece has come. One that could not be opened is let go of here, so
   * that it is opened anew the next time it is asked for, and counts as on its way once
   * more. One that could not be opened then either is gone, for as long as it is left alone.
   */
  function readiness(piece: RadioPiece): Readiness | undefined {
    if (lost(piece)) return 'gone'
    const how = opener?.state(piece)
    // One that opened after all takes its turn as if nothing had happened.
    if (how === 'ready') unopened.delete(piece.slug)
    if (how !== 'gone') return how
    const found = unopened.get(piece.slug)
    if (found?.again) {
      found.twice = true
      found.at = clock()
      return 'gone'
    }
    if (!found) unopened.set(piece.slug, { at: clock(), again: false, twice: false })
    opener?.want(null)
    return 'opening'
  }
  /** A piece that can sound at once: there is audio of it, or it is ready. */
  const sounds = (piece: RadioPiece) => !playedLive(piece) || readiness(piece) === 'ready'

  /**
   * Looks along the line, and on into the order, for what can follow the piece on the air.
   * It says where three things stand, each -1 where there is none: the first piece that can
   * sound at once (`can`), the first that is still being made ready (`waiting`), and the
   * piece on the air itself where it stands aside (`own`). Nothing is taken and nothing
   * changes place for a look: however often the radio looks, it finds the same.
   *
   * The piece on the air stands aside where a piece ahead of it could not sound, one still
   * being made ready or one that could not be opened: it plays on until that one is ready,
   * and is not begun again while another piece can sound. With `apart`, which is a Skip, it
   * stands aside for any other piece. And a piece played live always does: it plays on
   * where a file would follow itself.
   */
  function look(apart = hurried, on: RadioPiece | null = state.now) {
    const found = { can: -1, waiting: -1, own: -1 }
    /** The pieces gone past. Once that is every piece there is, nothing further on can sound. */
    const passed = new Set<string>()
    /** A piece was gone past that could not sound. */
    let over = false
    for (let at = 0; at < places() && passed.size < order.size(); at += 1) {
      const piece = standing(at)
      if (!piece) break
      // A piece is looked at where it stands first.
      if (passed.has(piece.slug)) continue
      passed.add(piece.slug)
      const aside = is(piece, on) && (apart || over || playedLive(piece))
      const how = lost(piece) ? 'gone' : aside ? 'own' : playedLive(piece) ? (readiness(piece) ?? 'opening') : 'ready'
      if (how === 'ready') {
        found.can = at
        break
      }
      if (how === 'own') {
        found.own = at
        continue
      }
      over = true
      if (how === 'opening' && found.waiting < 0) found.waiting = at
    }
    return found
  }

  /**
   * Where the piece stands that sounds next: the first that can sound at once. With none,
   * one that is waited for, or the piece on the air again, whichever is named first. With
   * neither, whatever the order has.
   */
  function spot({ apart = hurried, ownFirst = false } = {}): number {
    const { can, waiting, own } = look(apart)
    if (can >= 0) return can
    const [one, other] = ownFirst ? [own, waiting] : [waiting, own]
    return one >= 0 ? one : other >= 0 ? other : held.length
  }

  /** The piece that sounds next as things stand now, left where it stands: what is settled as a piece is about to give way. */
  const follows = () => standing(spot())
  /**
   * The piece that comes up next, as the page says it while nothing is to be settled yet:
   * the first in line, whether it can sound at once or is still being made ready, which
   * it most often is in time.
   */
  function peek(on: RadioPiece | null = state.now) {
    const { can, waiting, own } = look(hurried, on)
    return standing(waiting >= 0 ? waiting : can >= 0 ? can : own >= 0 ? own : held.length)
  }

  /**
   * Takes the piece at a place, to go on the air. What it goes past stays in line, as it
   * stood, with two kinds of place given up: that of a playable piece that could not be
   * opened, twice, and a second place of a piece that stands in line already. So a piece
   * that is waited for stands in line once, however long that is, and a round stays whole
   * whatever goes before what.
   *
   * Where the piece itself stands right behind its place, it is not heard twice running:
   * see `once()`.
   */
  function take(at: number): RadioPiece | null {
    const piece = standing(at)
    if (!piece) return null
    const before: RadioPiece[] = []
    for (let place = 0; place < at; place += 1) {
      const one = standing(place)
      if (!one || is(one, piece) || lost(one)) continue
      if (before.some((stands) => is(stands, one))) late.add(one.slug)
      else before.push(one)
    }
    const ordered = at + 1 - held.length
    held.splice(0, at + 1)
    for (let taken = 0; taken < ordered; taken += 1) order.take()
    held.unshift(...before)
    once(piece, before.length)
    return piece
  }

  /**
   * The piece that is on the air, or goes on it, is not heard twice running: where it
   * stands at a place, it does not stay there. At the head of a round that is whole it goes
   * one place on in that round, which so stays whole: a round whose pieces were heard out
   * of their order may end on the piece the next begins with, and so may one that a piece
   * joined or left. That place is given up instead where the piece was waited for past a
   * round of its own, or where the round it heads is under way: it has had its turn late,
   * and is heard once for the two.
   */
  function once(piece: RadioPiece, place: number) {
    while (order.size() > 1 && is(standing(place), piece)) {
      if (place < held.length) held.splice(place, 1)
      else if (late.has(piece.slug) || !order.later()) order.take()
    }
    for (const slug of [...late]) if (!held.some((one) => one.slug === slug)) late.delete(slug)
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
    decks[deck]?.letGo?.()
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
      // The piece begun again under itself is on the air already: nothing waits to sound.
      const back = holds[deck]
      if (back && !is(back, holds[leaving])) held.splice(0, held.length, back, ...held.filter((one) => !is(one, back)))
      holds[deck] = null
      mix?.fade(deck, 0, 0)
      live = leaving
      leaving = null
      sounded = true
      mix?.fade(live, 1, 1)
      // It sounded when the other came up, whatever the page said since of a piece that was still to be made ready.
      const plays = state.status === 'loading' && decks[live].currentTime > 0
      set({ now: holds[live], next: peek(holds[live]), ...(plays ? { status: 'playing' as const } : {}) })
    } else {
      set({ status: state.now && state.status !== 'off' ? 'paused' : 'off' })
    }
  }

  /**
   * On to the next piece, which comes up over so many seconds while the playing one goes
   * down: none, where it is to sound at once. `same` puts it on the deck that plays, in
   * place of a piece that would not. `at` is where the next piece stands, where the one
   * who asks has looked for it.
   */
  function follow(seconds: number, same = alone, at = spot()) {
    // A piece that would not play while the radio is paused has the next put in its place, and that one waits for Play too.
    const paused = state.status === 'paused'
    const piece = take(at)
    if (!piece) return quiet(false)
    // A Skip that waits goes on waiting where the piece on the air is begun again for want of another.
    hurried = hurried && is(piece, state.now)
    // Read before a deck takes it: from then on nothing says how far it has come.
    const there = sounds(piece)

    if (same) {
      // A piece that is going down under this deck goes on down, and is stopped when it has.
      put(live, piece)
      if (leaving === null) mix?.fade(live, 1, 0)
    } else {
      across(piece, seconds)
    }
    takesTurn(live)
    cued = null
    // Where a piece goes down under this one the radio sounds on, unless this one is still to be made ready.
    set({ now: piece, next: peek(piece), status: paused || (leaving !== null && there) ? state.status : 'loading', failed: false })
    if (!paused) start(live)
  }

  /** Puts a piece on the other deck, which comes up over so many seconds as the playing one goes down. */
  function across(piece: RadioPiece, seconds: number) {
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

  /**
   * The piece on the air gives way to the next over so many seconds, where it can. Where
   * nothing can sound in its place and a playable piece is still being made ready, it plays
   * on until that one is. Where it is all there is to play, a piece played live plays on
   * with another turn, and a file is begun again. With nothing at all to follow it, it
   * plays to its end.
   */
  function giveWay(seconds: number) {
    const { can, waiting, own } = look()
    if (can < 0 && waiting >= 0) return set({ next: peek() })
    if (can < 0 && own >= 0 && state.now && playedLive(state.now)) {
      take(own)
      const more = drawn()
      if (turn !== null && more !== null) {
        // From where it stands, where it has played on past its turn for a piece that was not ready.
        turn = Math.max(turn, began[live] + decks[live].currentTime) + more
      }
      return set({ next: peek() })
    }
    if (!follows()) return set({ next: null })
    follow(seconds)
  }

  /**
   * The piece that plays is begun again, with more of its turn to come than its own length:
   * on the other deck, crossed into itself over so many seconds, or from its start on the
   * one deck where nothing crosses. A piece played live is begun again where it is: it has
   * ended, and there is nothing of it to cross. Its turn goes on from where the pass before
   * it stood.
   */
  function again(seconds: number) {
    const piece = state.now
    if (!piece) return
    const over = began[live] + decks[live].currentTime
    if (alone || playedLive(piece)) {
      decks[live].currentTime = 0
    } else {
      across(piece, seconds)
      cued = null
    }
    began[live] = over
    start(live)
  }

  /** Nothing plays: the list is empty, or every piece was tried and none would play. */
  function quiet(failed: boolean) {
    unrest?.()
    for (const deck of [0, 1]) rest(deck)
    cued = null
    misses = 0
    hurried = false
    // A press tries every piece again.
    unopened.clear()
    set({ now: null, next: peek(null), status: 'off', failed })
  }

  /**
   * The piece that was going down comes back up, in place of one that came up over it and
   * could not be played, where nothing else can sound at once. It is open and it sounds, so
   * it is not stopped for a piece that is still to be made ready: it gives way as soon as
   * one is, as it does for a Skip that waits.
   */
  function comesBack(deck: number) {
    unrest?.()
    leaving = null
    rest(live)
    holds[live] = null
    live = deck
    cued = null
    sounded = true
    mix?.fade(live, 1, 1)
    hurried = true
    set({ now: holds[live], next: peek(holds[live]), status: 'playing' })
  }

  /** The piece going down on a deck can come back up: the radio sounds, the piece has been heard, and it is still on the list. */
  function returns(deck: number | null): deck is number {
    if (deck === null || !sounding()) return false
    const piece = holds[deck]
    return piece !== null && order.has(piece) && decks[deck].currentTime > 0
  }

  /**
   * The piece on the air could not be played. The next is tried in its place, until every
   * piece has been. Where it came up over a piece that still sounds and nothing else can
   * sound at once, that piece comes back up instead.
   */
  function missed() {
    unplayed(state.now)
    if (returns(leaving) && look().can < 0) return comesBack(leaving)
    misses += 1
    if (misses >= Math.max(order.size(), 1)) quiet(true)
    else follow(0, true)
  }

  /**
   * Hands the idle deck a piece ahead of time, the next one unless another is named, so the
   * server has sent its start when it is to sound. A piece played live is not handed over
   * ahead of time: it is made ready apart from the decks (`Opener`).
   */
  function cue(piece = peek()) {
    const idle = other(live)
    if (!piece || playedLive(piece) || alone || leaving !== null || misses >= order.size()) return
    hand(idle, piece)
    holds[idle] = piece
    cued = piece
  }

  /**
   * Reads where the playing piece stands. Near where it gives way the next piece is handed
   * over and then crossed in, and near the end of a pass that leaves more of the turn than
   * the piece's own length, the piece itself is.
   */
  function watch() {
    if (!state.now || !sounding()) return
    if (hurried) {
      const { can, waiting } = look()
      // Said again, and asked to be made ready: the piece that was waited for may not be there after all.
      set({ next: standing(spot()) })
      if (can >= 0) return follow(alone ? 0 : SKIP_SECONDS, alone, can)
      if (waiting < 0) hurried = false
    }
    const whole = length()
    const at = decks[live].currentTime
    const stop = closes(began[live], whole)
    if (alone) {
      // Nothing crosses here: a piece whose turn is out before its end is cut for the next. Its own end is heard as `ended`.
      if (stop !== null && stop < whole && at >= stop) giveWay(0)
      return
    }
    const cross = crossfade(whole)
    const left = (stop ?? whole) - at
    if (left > cross + CUE_SECONDS) return
    // What follows is looked for here, so that the deck beside this one is handed the piece that will sound.
    if (stop !== null) set({ next: follows() })
    const wanted = stop === null ? state.now : follows()
    if (wanted && !is(cued, wanted)) cue(wanted)
    if (left > cross) return
    if (stop === null) return again(Math.max(left, 0))
    // Past where it was to give way, it has played on for a piece that was not ready. It still goes down under that one, over what it has left.
    giveWay(left < 0 ? Math.min(cross, whole - at) : left)
  }

  /** The playing deck came to its end with nothing crossed in: the piece again where its turn has more to come, or the next. */
  function ended() {
    if (closes(began[live], decks[live].currentTime) === null) again(0)
    else follow(0, alone, spot({ ownFirst: true }))
  }

  const heard = (deck: number): Record<string, () => void> => ({
    timeupdate: () => {
      if (deck === live) watch()
    },
    playing: () => {
      if (deck !== live || !sounding()) return
      misses = 0
      sounded = true
      // It plays: whatever was held against it is let go of.
      if (state.now) unopened.delete(state.now.slug)
      set({ status: 'playing' })
    },
    // Paused by something other than the page: a headset taken off, a call, the system's own control.
    pause: () => {
      if (deck === live && sounding() && !decks[deck].ended) set({ status: 'paused' })
    },
    ended: () => {
      if (deck === leaving) rest(deck)
      // No crossfade was begun: the piece was too short to be told of, or nothing crosses here.
      else if (deck === live && sounding()) ended()
    },
    error: () => {
      if (deck === live && state.now && state.status !== 'off') return missed()
      if (deck === leaving || !is(cued, holds[deck])) return
      // The playing piece, handed over to be begun again, is not there a second time: this pass is its last.
      if (is(cued, state.now) && !is(cued, follows())) {
        cued = null
        last = true
        return
      }
      // The piece that was handed over ahead of time is not there: it is passed over, and left alone for now. The piece
      // on the air plays on, so this is no piece in a row that could not be played.
      if (is(cued, follows())) take(spot())
      unplayed(cued)
      cued = null
      set({ next: peek() })
    },
  })

  /**
   * Where the radio begins at a press: the first in line that can be played here, whether or
   * not it can sound at once. Nothing has been made ready at a press, so a playable piece is
   * opened by the deck it is handed, and is waited for. Were the first that can sound at once
   * taken, it would be a file every time, and where the list has one file the radio would
   * begin with it on every visit.
   */
  function head(): number {
    for (let at = 0; at < places(); at += 1) {
      const piece = standing(at)
      if (!piece) break
      if (!playedLive(piece) || opener?.state(piece) !== 'gone') return at
    }
    return held.length
  }

  /** Starts the radio at a press: the first piece, and the deck beside it made ready. */
  function begin() {
    const piece = take(head())
    if (!piece) return set({ failed: false })
    misses = 0
    put(live, piece)
    takesTurn(live)
    mix?.fade(live, 1, 0)
    mix?.fade(other(live), 0, 0)
    set({ now: piece, next: peek(piece), status: 'loading', failed: false })
    start(live)
    // The deck beside it is handed what sounds on it first: the next piece, or this one again.
    // A piece played live is never handed over ahead of time, so where one follows the deck
    // is handed this piece again: it too has then played in the press.
    const beside = closes(0, length()) === null ? piece : peek()
    cue(beside && playedLive(beside) ? piece : beside)
    // A deck that has played once in a press may play again without one, where a browser
    // asks that of each element. It is silent in the mix, and stopped as soon as it runs.
    const idle = other(live)
    if (cued) void decks[idle].play().then(() => idle !== live && idle !== leaving && decks[idle].pause()).catch(() => {})
    // A deck that plays no file in this press is told of the press, and does the same with a moment of silence.
    else if (!alone) decks[idle].pressed?.()
    if (playedLive(piece)) decks[live].pressed?.()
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
    // A press tries every piece again.
    misses = 0
    const { can, waiting, own } = look(true)
    // Nothing can sound in its place, and a Skip is not answered with silence: the piece that sounds plays on, and gives
    // way as soon as one that is being made ready is. A piece that was paused plays on for it too, and so does a file
    // that has not said yet that it plays. A piece played live that nothing has been heard of yet is not waited for,
    // paused or not: it may never open.
    const unheard = state.now !== null && playedLive(state.now) && !sounded
    if (can < 0 && waiting >= 0 && state.now && !unheard) {
      hurried = true
      set({ next: peek() })
      return play()
    }
    // A piece played live that is all there is to play plays on, whatever is pressed: from where it was paused too.
    if (can < 0 && waiting < 0 && own >= 0 && state.now && playedLive(state.now)) {
      set({ next: peek() })
      return play()
    }
    if (state.status === 'paused') {
      if (leaving !== null) rest(leaving)
      set({ status: 'loading' })
      return follow(0, true, spot({ apart: true }))
    }
    follow(alone ? 0 : SKIP_SECONDS, alone, spot({ apart: true }))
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
      const now = playable(list)
      order.update(now)
      lives = now.some(playedLive)
      // A piece that was taken and waits to sound leaves with the rest, and one that stays takes its new words.
      held.splice(0, held.length, ...held.flatMap((piece) => now.find((one) => is(one, piece)) ?? []))
      for (const slug of [...unopened.keys()]) if (!now.some((piece) => piece.slug === slug)) unopened.delete(slug)
      for (const slug of [...late]) if (!held.some((piece) => piece.slug === slug)) late.delete(slug)
      // A piece that left may have stood between the piece on the air and its next place.
      if (state.now) once(state.now, 0)
      set({ next: peek(), count: order.size() })
    },

    /** How long the playing piece has been on the air, by its element's clock, and how long it is on the air in all. */
    seconds: (): number => (decks[live] ? began[live] + decks[live].currentTime : 0),
    length: (): number => ahead()?.whole ?? length(),

    /** How many seconds until the next piece begins to come up. Nothing while nothing plays. */
    untilNext(): number | null {
      if (!state.now || !state.next) return null
      return ahead()?.until ?? null
    },
  }
}
