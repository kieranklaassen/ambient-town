import { useCallback, useLayoutEffect, useMemo, useState } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

/**
 * How large the page is drawn on a touch screen. The module is 20px a row,
 * right for a pointer and small for a finger, so a phone draws it larger:
 * the browser scales the whole page (the viewport is told a scale and lays
 * the page out in fewer, larger pixels), and every measure in the page stays
 * in its own pixels. Nothing in the app has to know.
 *
 * Only a page that is the whole tab on a touch screen can be scaled this
 * way: a desktop browser takes no notice of the viewport, and a page shown
 * inside another page has none of its own. Inside another page something
 * else has to draw it larger: a display host (below), where there is one.
 */
export const DISPLAY_SIZES = [100, 125, 150] as const
export type DisplaySize = (typeof DISPLAY_SIZES)[number]

export const DISPLAY_SIZE_STORAGE_KEY = 'ambient-live.display-size'

/** A screen whose short side is under this is a phone, and starts larger. */
export const PHONE_SHORT_SIDE_PX = 600

export function isDisplaySize(value: unknown): value is DisplaySize {
  return DISPLAY_SIZES.some((size) => size === value)
}

/** The size the person chose, or null until they choose: each kind of screen then starts its own way. */
export function readStoredDisplaySize(storage: StorageLike | null): DisplaySize | null {
  try {
    const stored = Number(storage?.getItem(DISPLAY_SIZE_STORAGE_KEY))
    return isDisplaySize(stored) ? stored : null
  } catch {
    return null
  }
}

export function storeDisplaySize(storage: StorageLike | null, size: DisplaySize): void {
  try {
    storage?.setItem(DISPLAY_SIZE_STORAGE_KEY, String(size))
  } catch {
    // Storage full or blocked: the size holds for this visit only.
  }
}

/**
 * What draws the page larger where the viewport cannot: the static build,
 * shown inside another page, shows the app in a frame of its own and scales
 * that frame (`standalone/display-host.ts`). Inside the frame the page is
 * laid out in fewer, larger pixels, just as under a scaled viewport, so
 * nothing in the app has to know here either.
 */
export interface DisplayHost {
  /** Draws the page at this size. */
  setSize: (size: DisplaySize) => void
  /** A size above 100 starts the page again, inside the host's frame: true until it has. */
  restarts?: boolean
  /** The size the host draws at already: what the page starts from where no storage holds the choice. */
  size?: DisplaySize
}

/** Where a host leaves itself for the page to find, on the page's own window. */
export const DISPLAY_HOST_KEY = '__ambientTownDisplayHost'

type HostWindow = Window & { [DISPLAY_HOST_KEY]?: DisplayHost }

export function findDisplayHost(win: Window = window): DisplayHost | null {
  return (win as HostWindow)[DISPLAY_HOST_KEY] ?? null
}

/** What decides whether the page can be scaled, and what it starts at. */
export interface ScreenFacts {
  /** The screen is worked with a finger: its main pointer is coarse. */
  coarse: boolean
  /** The page is shown inside another page. */
  embedded: boolean
  /** A display host draws this page, so it can be scaled though it is inside another page. */
  hosted?: boolean
  /** The screen's short side, in its own pixels. */
  shortSidePx: number
}

/** Whether a size other than 100 does anything here. */
export function displaySizeApplies(facts: ScreenFacts): boolean {
  return facts.coarse && (!facts.embedded || facts.hosted === true)
}

/**
 * A phone starts at 125: a row is 25px, which a finger finds. An iPad has the
 * room and the pencil, and starts at 100. So does a page inside another page:
 * its host starts it again to draw it larger, which is for the person to ask for.
 */
export function defaultDisplaySize(facts: ScreenFacts): DisplaySize {
  return displaySizeApplies(facts) && !facts.embedded && facts.shortSidePx < PHONE_SHORT_SIDE_PX ? 125 : 100
}

/**
 * The viewport for a size. At 100 the page is as wide as the screen. Larger,
 * only the scale is given, and held: the browser then lays the page out
 * `100 / size` as wide as the screen, upright and on its side alike. Either
 * way the page reaches the screen's edges (the shell pads itself by the safe
 * areas), and a field's focus does not zoom it.
 */
export function viewportContent(size: DisplaySize): string {
  if (size === 100) return 'width=device-width,initial-scale=1,maximum-scale=1,viewport-fit=cover'
  const scale = size / 100
  return `initial-scale=${scale},minimum-scale=${scale},maximum-scale=${scale},viewport-fit=cover`
}

export function screenFacts(win: Window = window): ScreenFacts {
  let embedded = true
  try {
    embedded = win.self !== win.top
  } catch {
    // A page inside one from elsewhere may not look at its top: it is embedded.
  }
  return {
    coarse: win.matchMedia?.('(pointer: coarse)').matches ?? false,
    embedded,
    hosted: findDisplayHost(win) !== null,
    shortSidePx: Math.min(win.screen?.width ?? Infinity, win.screen?.height ?? Infinity),
  }
}

/** Tells the browser the size. False when the page has no viewport to tell it by. */
export function applyDisplaySize(doc: Document, size: DisplaySize): boolean {
  const meta = doc.querySelector<HTMLMetaElement>('meta[name="viewport"]')
  if (!meta) return false
  const content = viewportContent(size)
  if (meta.getAttribute('content') !== content) meta.setAttribute('content', content)
  return true
}

export interface DisplaySizeState {
  /** The size the page is drawn at: 100 wherever it cannot be scaled. */
  size: DisplaySize
  /** Whether the size can be changed here: the settings show their Size row only then. */
  applies: boolean
  /** A size above 100 starts the page again here, to draw it inside a frame that can be scaled. */
  restarts: boolean
  setSize: (size: DisplaySize) => void
}

/** The page's size on this screen: the person's choice, or what the screen starts at. */
export function useDisplaySize(storage: StorageLike | null): DisplaySizeState {
  const facts = useMemo(() => (typeof window === 'undefined' ? null : screenFacts()), [])
  const host = useMemo(() => (typeof window === 'undefined' ? null : findDisplayHost()), [])
  const applies = facts !== null && displaySizeApplies(facts)
  const [chosen, setChosen] = useState<DisplaySize | null>(() => readStoredDisplaySize(storage) ?? host?.size ?? null)
  const size: DisplaySize = applies ? (chosen ?? defaultDisplaySize(facts)) : 100

  // Before the first paint, so a phone is not drawn small and then again larger.
  useLayoutEffect(() => {
    if (!applies) return
    if (host) host.setSize(size)
    else applyDisplaySize(document, size)
  }, [applies, host, size])

  const setSize = useCallback(
    (next: DisplaySize) => {
      setChosen(next)
      storeDisplaySize(storage, next)
    },
    [storage],
  )

  return { size, applies, restarts: applies && host?.restarts === true, setSize }
}
