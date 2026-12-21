/**
 * The order in which the top bar's cells go behind More in a window with no room for all of them
 * (`pro/bar-row.tsx`): 1 goes first. What has no rank here is always in the row: the browser's switch, the
 * mark, File, Play, Stop, Loop, Record, the time, the agent and Export.
 */
export const TOP_BAR_RANKS = {
  /** The computer keyboard's switch, the mapping modes and the load, in a window whose status bar has no room for them. */
  maps: 1,
  markers: 2,
  longListen: 3,
  pass: 4,
  link: 5,
  tuning: 6,
  /** The words beside the signs of Loop and Record. They are dropped and not moved: the signs stay. */
  words: 7,
  keepSource: 8,
  /** The app's name beside its mark. Dropped too: the mark says it. */
  name: 9,
  meter: 10,
  station: 11,
  signIn: 12,
  key: 13,
  session: 14,
  keep: 15,
} as const

/**
 * What is on behind More is said by a dot on it: these are the ranks that can be on without being seen. Keep with
 * something held is one more. How long that is counts on with the sound and only its button hears of it, so the sheet
 * asks the button (`look/top.css`).
 */
export const LIT_RANKS = { longListen: TOP_BAR_RANKS.longListen, link: TOP_BAR_RANKS.link } as const
