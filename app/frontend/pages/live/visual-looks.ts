// Looks of the visual styles that are no preset's: the ones made by chance, the ones the person saved, and the stars.
//
// A look (live-mix's `VisualLook`) is a style's variation, its world and where Size, Glow and Colour stand. A visual
// carries its look by value, so a piece never names one and opens the same where none of them are kept. A look that
// was saved is in the browser's storage with what else was made in the app (`made-library.ts`). One made by chance is
// kept for this visit, so that the one before the last press can be gone back to.

import {
  addVisual,
  cleanWorld,
  emptyVisualSet,
  loadVisualPresets,
  LOOK_NAME_MAX,
  lookFrom,
  lookNamed,
  newLook,
  paints,
  presetName,
  setVisualPreset,
  type Visual,
  visualById,
  visualPresetNow,
  type VisualLook,
  type VisualPreset,
  type VisualSet,
  type VisualWorld,
} from '@kieranklaassen/live-mix/visuals'

/** A look the person saved. */
export interface MadeVisualLook {
  id: string
  /** The style it is a look of. */
  kind: string
  name: string
  look: VisualLook
}

/** What a style is drawn in: a preset by its id, a look by value, or neither, as it draws itself. */
export interface WornLook {
  kind: string
  variation: 0 | 1
  preset: string | null
  look: VisualLook | null
}

/** A look made by chance in this visit, and what it is a variation of. */
export interface FreshLook {
  /** What it goes by in this visit: "made-3". */
  id: string
  kind: string
  look: VisualLook
  base: VisualPreset | VisualLook | null
}

const LOOK_ID = /^look-[a-z0-9-]{1,60}$/

/** A saved look as it was read back from storage; null where it is none. */
export function madeVisualLook(value: unknown): MadeVisualLook | null {
  if (typeof value !== 'object' || value === null) return null
  const { id, kind, name, look } = value as Record<string, unknown>
  if (typeof id !== 'string' || !LOOK_ID.test(id) || typeof kind !== 'string' || kind === '' || kind.length > 40 || typeof name !== 'string') return null
  const called = lookNamed(name)
  const read = lookFrom(look)
  return read === null || called === '' ? null : { id, kind, name: called, look: { ...read, called } }
}

const asText = (world: VisualWorld): string => JSON.stringify(cleanWorld(world))

/** Whether two worlds are the same picture. */
export const sameWorld = (a: VisualWorld, b: VisualWorld): boolean => a === b || asText(a) === asText(b)

/** Two names of looks of one style are the same name whatever their case. */
export const sameLookName = (a: string, b: string): boolean => lookNamed(a).toLowerCase() === lookNamed(b).toLowerCase()

/** The saved look a world is, among those of a style; the one of that name first, where two saved looks are one picture. */
export function savedLookOf(all: readonly MadeVisualLook[], kind: string, look: Pick<VisualLook, 'world' | 'called'>): MadeVisualLook | null {
  const same = all.filter((made) => made.kind === kind && sameWorld(made.look.world, look.world))
  return same.find((made) => look.called !== undefined && sameLookName(made.name, look.called)) ?? same[0] ?? null
}

/** What a visual of the piece is drawn in. */
export const wornBy = (visual: Visual): WornLook => ({
  kind: visual.kind,
  variation: visual.variation,
  preset: visual.world === undefined ? (visual.preset ?? null) : null,
  look:
    visual.world === undefined
      ? null
      : {
          variation: visual.variation,
          world: visual.world,
          ...(visual.called === undefined ? {} : { called: visual.called }),
          ...(visual.preset === undefined ? {} : { from: visual.preset }),
        },
})

/** What a look or a preset is called after its style: null where the style is as it draws itself. */
export function wornName(worn: Pick<WornLook, 'preset' | 'look'>): string | null {
  if (worn.look) return worn.look.called ?? 'a look of its own'
  return worn.preset === null ? null : presetName(worn.preset)
}

/** A name for a look that no saved look of its style has: the name itself, or with a number after it. */
export function freeLookName(all: readonly MadeVisualLook[], kind: string, name: string): string {
  const wanted = lookNamed(name) || 'Look'
  const taken = (entry: string) => all.some((made) => made.kind === kind && sameLookName(made.name, entry))
  if (!taken(wanted)) return wanted
  const stem = wanted.slice(0, LOOK_NAME_MAX - 4).trim()
  for (let count = 2; ; count++) if (!taken(`${stem} ${count}`)) return `${stem} ${count}`
}

// Made in this visit --------------------------------------------------------------

/** How many looks made by chance are kept for the visit. */
export const FRESH_KEPT = 24

export interface FreshLooks {
  getSnapshot(): readonly FreshLook[]
  subscribe(listener: () => void): () => void
  add(made: Omit<FreshLook, 'id'>): FreshLook
}

export function createFreshLooks(): FreshLooks {
  let all: readonly FreshLook[] = []
  let count = 0
  const listeners = new Set<() => void>()
  return {
    getSnapshot: () => all,
    subscribe: (listener) => {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
    add: (made) => {
      count += 1
      const entry = { id: `made-${count}`, ...made }
      all = [...all, entry].slice(-FRESH_KEPT)
      for (const listener of [...listeners]) listener()
      return entry
    },
  }
}

let page: FreshLooks | null = null

/** The looks made by chance in this visit, the latest last: the Visuals tab's and the agent's alike. */
export const freshLooks = (): FreshLooks => (page ??= createFreshLooks())

/** The look made in this visit a style is drawn in. */
export function freshLookOf(all: readonly FreshLook[], kind: string, look: Pick<VisualLook, 'world'>): FreshLook | null {
  return all.find((made) => made.kind === kind && sameWorld(made.look.world, look.world)) ?? null
}

/** The preset something is drawn in, fetched where it is not here yet; null where there is none or it cannot be had. */
export async function presetWorn(worn: Pick<WornLook, 'kind' | 'preset'>): Promise<VisualPreset | null> {
  if (worn.preset === null) return null
  const presets = await loadVisualPresets(worn.kind).catch((): readonly VisualPreset[] => [])
  return presets.find((preset) => preset.id === worn.preset) ?? null
}

/**
 * Makes a new look of a style by chance: a variation of what it is drawn in. A look that was made this way and not
 * saved is passed over for what it came from, so press after press is another variation of the same thing and not of
 * the last one; one that was saved is varied itself. Null for what is no style.
 */
export async function randomLook(
  worn: WornLook,
  saved: readonly MadeVisualLook[],
  fresh: FreshLooks = freshLooks(),
  make: typeof newLook = newLook,
): Promise<VisualLook | null> {
  if (!paints(worn.kind)) return null
  let base: VisualPreset | VisualLook | null
  if (worn.look) {
    const kept = savedLookOf(saved, worn.kind, worn.look)
    const made = kept ? null : freshLookOf(fresh.getSnapshot(), worn.kind, worn.look)
    base = kept ? kept.look : made ? made.base : worn.look
  } else base = await presetWorn(worn)
  const look = await make({ kind: worn.kind, base, variation: worn.variation })
  if (look) fresh.add({ kind: worn.kind, look, base })
  return look
}

const KNOBS = ['size', 'glow', 'colour'] as const

/**
 * Draws a visual in a new look, with the knobs the person turned left where they are: Size, Glow and Colour go where
 * the look has them only where they still stand as what it was drawn in had put them.
 */
export function withRandomLook(set: VisualSet, id: string, look: VisualLook, fresh: readonly FreshLook[], saved: readonly MadeVisualLook[]): VisualSet {
  const visual = visualById(set, id)
  if (!visual) return set
  const worn = wornBy(visual)
  const put = worn.look
    ? (savedLookOf(saved, visual.kind, worn.look)?.look ?? freshLookOf(fresh, visual.kind, worn.look)?.look)
    : worn.preset === null
      ? null
      : (visualPresetNow(visual.kind, worn.preset) ?? undefined)
  // Where the knobs stand on a new visual drawn in the same; unknown where what it is drawn in is, and then all stay.
  const had = put === undefined ? null : addVisual(emptyVisualSet(), visual.kind, {}, visual.variation, put).visual
  const next = setVisualPreset(set, id, look)
  return {
    ...next,
    list: next.list.map((entry) => {
      if (entry.id !== id) return entry
      const knobs = { ...entry.knobs }
      for (const name of KNOBS) {
        const now = visual.knobs[name]
        const was = had?.knobs[name]
        if (now && !(was && was.value === now.value && was.follows === now.follows)) knobs[name] = now
      }
      return { ...entry, knobs }
    }),
  }
}

/** A visual as one that is in a look under a name: what it shows and its knobs stay. */
export function namedLook(set: VisualSet, id: string, look: VisualLook): VisualSet {
  return {
    ...set,
    list: set.list.map((visual) =>
      visual.id === id
        ? { ...visual, world: look.world, ...(look.called === undefined ? {} : { called: look.called }) }
        : visual,
    ),
  }
}

// Stars ---------------------------------------------------------------------------

/** The key of a style's or a bend's star, of a preset's, and of a saved look's (`pick-prefs.ts`). */
export const visualKey = (kind: string): string => `visual:${kind}`
export const visualPresetKey = (kind: string, preset: string): string => `visual-preset:${kind}/${preset}`
export const visualLookKey = (id: string): string => `visual-look:${id}`
