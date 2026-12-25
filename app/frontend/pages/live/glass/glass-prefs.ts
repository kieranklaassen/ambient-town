// How the glass is laid and how it is played: this browser's own choices, and nothing of the piece
// (docs/fingers.md). A store of its own, so the page, the agent's tools and the surface read one thing.

import type { ReadableValue } from '../value-store'

/** The grid of the piece's scale, the grid of every semitone, or one long row of semitones. */
export type GlassLayout = 'scale' | 'semitones' | 'ribbon'
export const GLASS_LAYOUTS: readonly GlassLayout[] = ['scale', 'semitones', 'ribbon']
/** What the Keys chain shows to play on: the small keyboard, or the glass. */
export type PlayedOn = 'keys' | 'glass'

export const GLASS_OCTAVES = 3
export const GLASS_ROWS_MAX = 6
export const GLASS_STORAGE_KEY = 'ambient-live.glass'
/** The glass in focus mode, in px: never too low for a row of keys, never the whole screen. */
export const GLASS_HEIGHT_MIN = 120

export interface GlassPrefs {
  playedOn: PlayedOn
  layout: GlassLayout
  /** Octaves up or down from where the glass starts. */
  octave: number
  /** Rows of keys in a grid; null is as many as the height has good room for. */
  rows: number | null
  /** A finger that slid and then rests glides onto the note of the key it lies on. */
  settle: boolean
  /** Moving up the key is the press; null is by itself: on until this screen has felt a finger. */
  byMoving: boolean | null
  /** How tall the glass stands in focus mode; null is by itself. */
  height: number | null
  /** A finger's size or pressure was told by this screen once. */
  felt: boolean
}

export const DEFAULT_GLASS: GlassPrefs = {
  playedOn: 'keys',
  layout: 'scale',
  octave: 0,
  rows: null,
  settle: true,
  byMoving: null,
  height: null,
  felt: false,
}

const whole = (value: unknown, least: number, most: number): number | null =>
  typeof value === 'number' && Number.isFinite(value) ? Math.min(most, Math.max(least, Math.round(value))) : null

/** What was kept, as far as it is a choice there is; the rest is as the glass starts. */
export function glassPrefsFrom(value: unknown): GlassPrefs {
  if (typeof value !== 'object' || value === null) return DEFAULT_GLASS
  const kept = value as Record<string, unknown>
  return {
    playedOn: kept.playedOn === 'glass' ? 'glass' : 'keys',
    layout: GLASS_LAYOUTS.find((layout) => layout === kept.layout) ?? DEFAULT_GLASS.layout,
    octave: whole(kept.octave, -GLASS_OCTAVES, GLASS_OCTAVES) ?? 0,
    rows: whole(kept.rows, 1, GLASS_ROWS_MAX),
    settle: typeof kept.settle === 'boolean' ? kept.settle : DEFAULT_GLASS.settle,
    byMoving: typeof kept.byMoving === 'boolean' ? kept.byMoving : null,
    height: whole(kept.height, GLASS_HEIGHT_MIN, 4000),
    felt: kept.felt === true,
  }
}

/** Whether moving up the key is the press on this screen now. */
export const pressesByMoving = ({ byMoving, felt }: Pick<GlassPrefs, 'byMoving' | 'felt'>): boolean => byMoving ?? !felt

type Storage = Pick<globalThis.Storage, 'getItem' | 'setItem'>

export class GlassPrefsStore implements ReadableValue<GlassPrefs> {
  private value: GlassPrefs
  private readonly listeners = new Set<() => void>()

  constructor(private readonly storage: Storage | null) {
    this.value = glassPrefsFrom(read(storage))
  }

  readonly get = (): GlassPrefs => this.value

  readonly subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  readonly change = (patch: Partial<GlassPrefs>): void => {
    const next = glassPrefsFrom({ ...this.value, ...patch })
    if ((Object.keys(next) as (keyof GlassPrefs)[]).every((key) => next[key] === this.value[key])) return
    this.value = next
    try {
      this.storage?.setItem(GLASS_STORAGE_KEY, JSON.stringify(next))
    } catch {
      // No room, or no storage in a private window: the choice holds for this visit.
    }
    for (const listener of [...this.listeners]) listener()
  }
}

function read(storage: Storage | null): unknown {
  try {
    return JSON.parse(storage?.getItem(GLASS_STORAGE_KEY) ?? 'null')
  } catch {
    return null
  }
}
