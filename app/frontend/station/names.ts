// What a station is called on the other stations: "iPhone", "iPad",
// "Mac app", "Chrome on Mac". Short enough for the station cell and for a
// line that names the main station, and made from what the browser says of
// itself, since nobody names a station by hand in this version.
//
// The name is said once, in `hello`, by the station itself. Two stations of
// the same make get the same name; the roster tells them apart by their ids.

/** What kind of thing a station runs on. The other stations draw it; nothing is decided by it. */
export type StationKind = 'phone' | 'tablet' | 'computer' | 'app'

export interface StationDescription {
  name: string
  kind: StationKind
}

/** What a page knows of where it runs. */
export interface StationSurroundings {
  userAgent: string
  /** `navigator.maxTouchPoints`. */
  touchPoints: number
  /** Whether the page is inside the desktop app's shell. */
  shell: boolean
}

/** The browser, by the word it adds to the user agent. The order matters: every one of them also says Safari, and most say Chrome. */
const BROWSERS: readonly (readonly [RegExp, string])[] = [
  [/\bEdg(e|A|iOS)?\//, 'Edge'],
  [/\bOPR\//, 'Opera'],
  [/\bFirefox\//, 'Firefox'],
  [/\bChrome\//, 'Chrome'],
  [/\bSafari\//, 'Safari'],
]

function computer(userAgent: string): string | null {
  if (/Macintosh|Mac OS X/.test(userAgent)) return 'Mac'
  if (/Windows/.test(userAgent)) return 'Windows'
  if (/CrOS/.test(userAgent)) return 'Chromebook'
  if (/Linux|X11/.test(userAgent)) return 'Linux'
  return null
}

/** The name and kind of the station a page is, from its user agent, its touch points and its shell. */
export function describeStation({ userAgent, touchPoints, shell }: StationSurroundings): StationDescription {
  const on = computer(userAgent)
  if (shell) return { name: on === 'Mac' ? 'Mac app' : 'Desktop app', kind: 'app' }
  if (/iPhone|iPod/.test(userAgent)) return { name: 'iPhone', kind: 'phone' }
  // An iPad's Safari says it is a Mac. No Mac has a touch screen.
  if (/iPad/.test(userAgent) || (on === 'Mac' && touchPoints > 1)) return { name: 'iPad', kind: 'tablet' }
  // An Android phone says Mobile and a tablet does not.
  if (/Android/.test(userAgent)) {
    return /Mobile/.test(userAgent) ? { name: 'Android phone', kind: 'phone' } : { name: 'Android tablet', kind: 'tablet' }
  }
  const browser = BROWSERS.find(([pattern]) => pattern.test(userAgent))?.[1] ?? 'Browser'
  return { name: on ? `${browser} on ${on}` : browser, kind: 'computer' }
}

/** This page's surroundings; a page with no `navigator` (a test) has none to speak of. */
export function stationSurroundings(): StationSurroundings {
  const here = typeof navigator === 'undefined' ? null : navigator
  return {
    userAgent: here?.userAgent ?? '',
    touchPoints: here?.maxTouchPoints ?? 0,
    shell: (globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop !== undefined,
  }
}
