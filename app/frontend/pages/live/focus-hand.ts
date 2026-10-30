// The hand: five sounds to draw with in focus mode, one of each kind, dealt
// by lot from the sounds the page can make by itself (the factory sounds in
// the key of the piece, and whatever has been made). It is what there is to
// see of the sounds while the browser is put away: few enough to take in,
// and one press deals five others.
//
// Each kind goes through every sound it has before one comes round again (a
// ring per kind, in an order drawn by the hand's seed), so pressing Deal is a
// walk through the whole library and not the same few favourites of chance.
// A sound's place in the ring is its own lot, so a sound that is made later
// takes a place among the others and moves none of them. A slot that is held
// keeps its sound while the others are dealt.
//
// The hand belongs to this browser, as the brush does: it is no part of the
// piece, it is not saved with it and it is no undo step.

import type { SoundKind, StorageLike } from '@kieranklaassen/live-mix'
import { seededRandom } from '@kieranklaassen/live-mix'

/** The kinds the hand holds one sound of, in the order of its slots: the bed first, then what stands on it. */
export const HAND_KINDS = ['drone', 'pad', 'texture', 'oneshot', 'melodic'] as const satisfies readonly SoundKind[]
export type HandKind = (typeof HAND_KINDS)[number]
export const HAND_SIZE = HAND_KINDS.length

/** A sound the page lists, as the hand knows it. */
export interface HandSound {
  id: number
  name: string
  url: string
  /**
   * What kind it is, for the sounds that are dealt: the factory sounds and
   * what has been made. Null for any other (an uploaded sample, a take): it
   * is never dealt, and stays in a slot it was put in.
   */
  kind: SoundKind | null
  /** Its length where that is known before it is rendered. */
  durationSec?: number
  description?: string
}

/** What the brush is in focus mode: one slot's sound, or `any`, each stroke the next sound of a round. */
export type HandPick = number | 'any'

export interface HandState {
  /** What the lots are drawn by. A new seed is a new order for every kind. */
  seed: number
  /** The sound each slot was last dealt, by id: where the slot stands in its kind's ring. Null before its first. */
  dealt: readonly (number | null)[]
  /** The sound in each slot, by id; null where there is no sound of its kind. */
  ids: readonly (number | null)[]
  /** The slots Deal leaves alone. */
  held: readonly boolean[]
  pick: HandPick
  /** How many strokes Any has laid: where its round stands. */
  strokes: number
}

export const HAND_STORAGE_KEY = 'ambient-live.hand'

const NONE: readonly null[] = HAND_KINDS.map(() => null)

export function emptyHand(seed: number): HandState {
  return {
    seed: seed >>> 0,
    dealt: NONE,
    ids: NONE,
    held: HAND_KINDS.map(() => false),
    pick: 'any',
    strokes: 0,
  }
}

/** A list in the order its lots fall for `seed` and `parts`: the same every time. */
function drawn<T>(list: readonly T[], seed: number, ...parts: (string | number)[]): T[] {
  const random = seededRandom(seed, ...parts)
  const order = [...list]
  for (let last = order.length - 1; last > 0; last -= 1) {
    const other = Math.floor(random() * (last + 1))
    ;[order[last], order[other]] = [order[other], order[last]]
  }
  return order
}

/** A sound's lot among its kind: where it stands in the ring, whatever else is in it. */
function lot(seed: number, kind: HandKind, id: number): number {
  return seededRandom(seed, 'hand', kind, id)()
}

/** Whether lot `a` of sound `aId` comes after lot `b` of sound `bId` in the ring. */
const after = (a: number, aId: number, b: number, bId: number): boolean => a > b || (a === b && aId > bId)

/**
 * The sounds of one slot's kind, in the order that slot is dealt them: by
 * each sound's own lot, so the order is the same however the page happened to
 * list them, and a sound added later stands among the others and moves none.
 */
export function bagOf(sounds: readonly HandSound[], slot: number, seed: number): HandSound[] {
  const kind = HAND_KINDS[slot]
  return sounds
    .filter((sound) => sound.kind === kind)
    .map((sound) => ({ sound, at: lot(seed, kind, sound.id) }))
    .sort((a, b) => (after(a.at, a.sound.id, b.at, b.sound.id) ? 1 : -1))
    .map((entry) => entry.sound)
}

/**
 * The sound that follows `from` in a slot's ring: the first whose lot comes
 * after its lot, and round to the first of all. `from` need not be in the
 * ring any more (a made sound that was deleted): its lot still says where the
 * slot stood. With no `from`, the ring's first.
 */
function following(bag: readonly HandSound[], slot: number, seed: number, from: number | null): HandSound | null {
  if (bag.length === 0) return null
  if (from === null) return bag[0]
  const kind = HAND_KINDS[slot]
  const stood = lot(seed, kind, from)
  return bag.find((sound) => after(lot(seed, kind, sound.id), sound.id, stood, from)) ?? bag[0]
}

/**
 * The hand with every slot that has no sound, or whose sound is no longer
 * listed, given the next of its ring. Slots that have a sound keep it:
 * this is what the page calls whenever its sounds change.
 */
export function fillHand(state: HandState, sounds: readonly HandSound[]): HandState {
  const listed = new Set(sounds.map((sound) => sound.id))
  let changed = false
  const dealt = [...state.dealt]
  const ids = state.ids.map((id, slot) => {
    if (id !== null && listed.has(id)) return id
    const next = following(bagOf(sounds, slot, state.seed), slot, state.seed, dealt[slot])?.id ?? null
    if (next !== null) dealt[slot] = next
    if (next !== id) changed = true
    return next
  })
  return changed ? { ...state, dealt, ids } : state
}

/**
 * The next hand: every slot that is not held gets the next sound of its
 * kind. A kind with one sound keeps it, and one with none stays empty.
 */
export function dealHand(state: HandState, sounds: readonly HandSound[]): HandState {
  const dealt = [...state.dealt]
  const ids = [...state.ids]
  for (let slot = 0; slot < HAND_SIZE; slot += 1) {
    if (state.held[slot]) continue
    const bag = bagOf(sounds, slot, state.seed)
    if (bag.length === 0) {
      ids[slot] = null
      continue
    }
    let next = following(bag, slot, state.seed, dealt[slot])
    // A sound put in the slot by hand may be the very one the ring comes to: the one after it, then.
    if (next && bag.length > 1 && next.id === ids[slot]) next = following(bag, slot, state.seed, next.id)
    dealt[slot] = ids[slot] = next?.id ?? null
  }
  return { ...state, dealt, ids }
}

/** The slots that have a sound. */
export function filledSlots(state: HandState): number[] {
  return state.ids.flatMap((id, slot) => (id === null ? [] : [slot]))
}

/**
 * The slot Any's stroke number `stroke` takes: the filled slots in rounds,
 * each round in an order of its own, and never the same slot twice running
 * where there are two to choose from.
 */
export function anySlot(state: HandState, stroke: number = state.strokes): number | null {
  const filled = filledSlots(state)
  if (filled.length === 0) return null
  if (filled.length === 1) return filled[0]
  const order = (index: number) => drawn(filled, state.seed, 'any', index)
  // Two slots take turns: any other order of a round would play one of them twice running.
  if (filled.length === 2) return order(0)[stroke % 2]
  const round = Math.floor(stroke / filled.length)
  const now = order(round)
  if (round > 0) {
    const before = order(round - 1)
    // The round before ended on the slot this one would start with: this one starts with its second.
    // (That swap is of a round's first two, so with three slots or more it never moves a round's last.)
    if (before[before.length - 1] === now[0]) [now[0], now[1]] = [now[1], now[0]]
  }
  return now[stroke % filled.length]
}

/** The slot whose sound is the brush now: the picked one, or the one Any has come to. Null with nothing in the hand. */
export function brushSlot(state: HandState): number | null {
  if (state.pick === 'any') return anySlot(state)
  return state.ids[state.pick] === null ? null : state.pick
}

function isPick(value: unknown): value is HandPick {
  return value === 'any' || (typeof value === 'number' && Number.isInteger(value) && value >= 0 && value < HAND_SIZE)
}

/** A hand as it was stored, or null when what is there is not one. */
export function parseHand(raw: string | null | undefined): HandState | null {
  if (!raw) return null
  try {
    const stored: unknown = JSON.parse(raw)
    if (typeof stored !== 'object' || stored === null) return null
    const { seed, dealt, ids, held, pick, strokes } = stored as Record<string, unknown>
    const whole = (value: unknown): value is number => typeof value === 'number' && Number.isInteger(value) && value >= 0
    if (!whole(seed)) return null
    // A sound's id may be below zero: a file of a local folder counts down from minus one.
    const slots = (value: unknown): value is (number | null)[] =>
      Array.isArray(value) &&
      value.length === HAND_SIZE &&
      value.every((id) => id === null || (typeof id === 'number' && Number.isInteger(id)))
    if (!slots(ids)) return null
    // A hand kept before the rings were: each slot stands where its sound is.
    if (dealt !== undefined && !slots(dealt)) return null
    if (!Array.isArray(held) || held.length !== HAND_SIZE || !held.every((each) => typeof each === 'boolean')) return null
    return {
      seed,
      dealt: dealt ?? ids,
      ids,
      held: held as boolean[],
      pick: isPick(pick) ? pick : 'any',
      strokes: whole(strokes) ? strokes : 0,
    }
  } catch {
    return null
  }
}

function freshSeed(): number {
  return Math.floor(Math.random() * 0x1_0000_0000) >>> 0
}

/**
 * The hand as the page holds it: the state, the sounds it is dealt from, and
 * who is listening. It lives outside React, so an agent's tool that has just
 * dealt reads the new hand without waiting for the page to be drawn again.
 */
export class Hand {
  private current: HandState
  private sounds: readonly HandSound[] = []
  private readonly listeners = new Set<() => void>()

  constructor(
    private readonly storage: StorageLike | null = null,
    seed: () => number = freshSeed,
  ) {
    let stored: HandState | null = null
    try {
      stored = parseHand(storage?.getItem(HAND_STORAGE_KEY))
    } catch {
      // Storage blocked: the hand is this visit's.
    }
    this.current = stored ?? emptyHand(seed())
  }

  get snapshot(): HandState {
    return this.current
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => this.listeners.delete(listener)
  }

  /** The sounds there are to deal from, as the page lists them now. A slot whose sound is gone gets another. */
  setSounds(sounds: readonly HandSound[]): void {
    this.sounds = sounds
    this.set(fillHand(this.current, sounds))
  }

  /** The sound in a slot, as it is listed now; null for an empty slot. */
  sound(slot: number): HandSound | null {
    const id = this.current.ids[slot]
    if (id == null) return null
    return this.sounds.find((sound) => sound.id === id) ?? null
  }

  /** The five slots' sounds, in order. */
  hand(): (HandSound | null)[] {
    return HAND_KINDS.map((_, slot) => this.sound(slot))
  }

  /** The sound a stroke painted now would be of. */
  brush(): HandSound | null {
    const slot = brushSlot(this.current)
    return slot === null ? null : this.sound(slot)
  }

  deal(): void {
    this.set(dealHand(this.current, this.sounds))
  }

  /** Makes one slot the brush, or Any. A slot with no sound is not picked. */
  pick(pick: HandPick): void {
    if (pick !== 'any' && this.current.ids[pick] == null) return
    this.set({ ...this.current, pick })
  }

  hold(slot: number, held: boolean): void {
    if (slot < 0 || slot >= HAND_SIZE || this.current.held[slot] === held) return
    this.set({ ...this.current, held: this.current.held.map((each, index) => (index === slot ? held : each)) })
  }

  /** Puts a sound in a slot, whatever its kind: a new one made for it, or one an agent chose. */
  put(slot: number, soundId: number): boolean {
    if (slot < 0 || slot >= HAND_SIZE || !this.sounds.some((sound) => sound.id === soundId)) return false
    this.set({ ...this.current, ids: this.current.ids.map((id, index) => (index === slot ? soundId : id)) })
    return true
  }

  /** A stroke was laid with Any: its round moves on. `by` -1 takes that back, for a stroke that turned out to be none. */
  turn(by: 1 | -1 = 1): void {
    const strokes = Math.max(0, this.current.strokes + by)
    if (strokes !== this.current.strokes) this.set({ ...this.current, strokes })
  }

  private set(next: HandState): void {
    if (next === this.current) return
    this.current = next
    try {
      this.storage?.setItem(HAND_STORAGE_KEY, JSON.stringify(next))
    } catch {
      // Storage full or blocked: the hand holds for this visit only.
    }
    for (const listener of this.listeners) listener()
  }
}
