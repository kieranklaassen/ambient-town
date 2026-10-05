/**
 * The page's icons, in the hand of the instrument's own glyphs: a thin square-ended line on a
 * grid twelve wide and ten high, drawn larger here. Where the instrument has a glyph for a
 * thing (its tools, its transport, Keep, undo, the keys, the microphone) the same shape is
 * used; the rest are drawn to sit beside them.
 */

import type { ReactNode } from 'react'

const dot = (cx: number, cy: number, r = 0.7) => <circle cx={cx} cy={cy} r={r} fill="currentColor" stroke="none" />
const solid = (d: string) => <path d={d} fill="currentColor" stroke="none" />

const GLYPHS = {
  // The instrument's own.
  select: <path d="M3 1V8.5L5 6.8L6.4 9.4L7.5 8.8L6.2 6.2H8.8Z" />,
  paint: <path d="M1.5 9L3 6L8.5 0.8L10.8 3L5.2 8.2Z M3 6L5.2 8.2" />,
  erase: <path d="M1.5 6.2L6 1.2L10.5 4.6L7 9H4Z M3.8 3.6L8.4 7.2" />,
  sketch: <path d="M1 8.5H11 M1.5 8.5V6 M10.5 8.5V4.5 M1.5 6L4.5 2.5L7.5 5L10.5 1.5" />,
  play: solid('M3 1L10 5L3 9Z'),
  stop: solid('M2.5 1.5H9.5V8.5H2.5Z'),
  record: dot(6, 5, 3.5),
  loop: (
    <>
      <path d="M2.5 6.5V4a1.5 1.5 0 0 1 1.5-1.5H9.5M8 1L9.5 2.5L8 4" />
      <path d="M9.5 3.5V6a1.5 1.5 0 0 1-1.5 1.5H2.5M4 9L2.5 7.5L4 6" />
    </>
  ),
  keep: (
    <>
      <path d="M1 3.5V1H3.5M8.5 1H11V3.5M11 6.5V9H8.5M3.5 9H1V6.5" />
      {dot(6, 5, 1.5)}
    </>
  ),
  undo: <path d="M4.5 1L2 3.5L4.5 6M2 3.5H7.5a2.5 2.5 0 0 1 0 5H5" />,
  find: (
    <>
      <circle cx="5.2" cy="4.2" r="2.9" />
      <path d="M7.4 6.4L10 9" />
    </>
  ),
  star: <path d="M6 0.9L7.25 3.6L10.2 3.95L8 5.95L8.6 8.9L6 7.4L3.4 8.9L4 5.95L1.8 3.95L4.75 3.6Z" />,
  swap: <path d="M2 3.5h7M7 1.5l2 2-2 2M10 6.5H3M5 4.5l-2 2 2 2" />,
  keys: (
    <>
      <path d="M0.75 0.75H11.25V9.25H0.75ZM4.25 5.5V9.25M7.75 5.5V9.25" />
      {solid('M2.9 1H5.6V5.5H2.9ZM6.4 1H9.1V5.5H6.4Z')}
    </>
  ),
  mic: <path d="M4.5 1H7.5V5H4.5ZM2.5 4V5a2 2 0 0 0 2 2H7.5a2 2 0 0 0 2-2V4M6 7V9.25M4 9.25H8" />,
  speaker: <path d="M1.5 3.5H3.5L6.5 1V9L3.5 6.5H1.5ZM8.5 3.5V6.5M10.5 2V8" />,
  mixer: (
    <>
      <path d="M2.5 1V9M6 1V9M9.5 1V9" />
      {solid('M1.5 5.5H3.5V7H1.5ZM5 2.5H7V4H5ZM8.5 4.5H10.5V6H8.5Z')}
    </>
  ),
  // Drawn to sit beside them.
  wave: <path d="M1 5L2.4 2.2L4.2 8L6 1.2L7.8 7.4L9.4 3.6L11 5" />,
  recipe: <path d="M2.5 0.75H7.5L9.5 2.75V9.25H2.5ZM7.5 0.75V2.75H9.5M4.25 5H7.75M4.25 7H7.75" />,
  dice: (
    <>
      <path d="M1.75 0.75H10.25V9.25H1.75Z" />
      {dot(4.2, 3)}
      {dot(7.8, 3)}
      {dot(6, 5)}
      {dot(4.2, 7)}
      {dot(7.8, 7)}
    </>
  ),
  depth: <path d="M1 1.5H11M1 4H8.5M1 6.5H6M1 9H3.5" />,
  seconds: (
    <>
      <circle cx="6" cy="5" r="4" />
      <path d="M6 2.5V5L8 6.2" />
    </>
  ),
  words: <path d="M1 0.75H11V7H6L3.5 9.25V7H1ZM3 3H9M3 5H7" />,
  folder: <path d="M1 1.75H4.5L5.5 3H11V8.75H1Z" />,
  note: (
    <>
      <path d="M4.75 7.5V1.5L10 0.75V6.5" />
      {dot(3.5, 7.75, 1.4)}
      {dot(8.75, 6.75, 1.4)}
    </>
  ),
  chords: (
    <>
      <path d="M1 0.75H5.5V4.5H1ZM6.5 5.5H11V9.25H6.5Z" />
      {solid('M6.5 0.75H11V4.5H6.5ZM1 5.5H5.5V9.25H1Z')}
    </>
  ),
  scale: <path d="M1 9H3V7H5V5H7V3H9V1H11" />,
  plate: (
    <>
      <path d="M1.5 0.75H10.5V9.25H1.5Z" />
      <circle cx="6" cy="4" r="1.9" />
      <path d="M6 4L7.2 2.6M4 7.5H8" />
    </>
  ),
  display: <path d="M1 0.75H11V9.25H1ZM1 7C3 7 3.6 2.75 6 2.75S9 5.5 11 5.5" />,
  chain: <path d="M0.75 3H3.75V7H0.75ZM4.5 3H7.5V7H4.5ZM8.25 3H11.25V7H8.25Z" />,
  layers: <path d="M6 0.9L11 3.2L6 5.5L1 3.2ZM1.6 5.3L6 7.4L10.4 5.3M1.6 7.3L6 9.4L10.4 7.3" />,
  measure: <path d="M1 9V5M3.5 9V2.5M6 9V6M8.5 9V1M11 9V4" />,
  pads: (
    <>
      <path d="M0.75 0.75H3.75V4.25H0.75ZM8.25 0.75H11.25V4.25H8.25ZM0.75 5.75H3.75V9.25H0.75ZM4.5 5.75H7.5V9.25H4.5Z" />
      {solid('M4.5 0.75H7.5V4.25H4.5ZM8.25 5.75H11.25V9.25H8.25Z')}
    </>
  ),
  link: (
    <>
      <circle cx="2.75" cy="5" r="1.75" />
      <circle cx="9.25" cy="5" r="1.75" />
      <path d="M4.5 5H7.5" />
    </>
  ),
  interface: (
    <>
      <path d="M0.75 2.5H11.25V7.5H0.75Z" />
      <circle cx="3.25" cy="5" r="1.1" />
      <circle cx="6.25" cy="5" r="1.1" />
      {dot(9.2, 5, 0.8)}
    </>
  ),
  midi: (
    <>
      <circle cx="6" cy="5" r="4.25" />
      {dot(3.6, 5, 0.6)}
      {dot(4.3, 3.2, 0.6)}
      {dot(6, 2.5, 0.6)}
      {dot(7.7, 3.2, 0.6)}
      {dot(8.4, 5, 0.6)}
      <path d="M5.2 9.2V7.8H6.8V9.2" />
    </>
  ),
  dial: (
    <>
      <circle cx="6" cy="5" r="4" />
      <path d="M6 5L8.3 2.9" />
    </>
  ),
  plug: <path d="M4 0.75V3M8 0.75V3M2.5 3H9.5V4.5a3.5 3.5 0 0 1-7 0ZM6 8V9.5" />,
  phone: <path d="M3.5 0.75H8.5V9.25H3.5ZM5.25 7.75H6.75" />,
  together: (
    <>
      <circle cx="3.75" cy="3" r="1.6" />
      <circle cx="8.25" cy="3" r="1.6" />
      <path d="M0.75 9.25V8a3 3 0 0 1 6 0M5.25 9.25V8a3 3 0 0 1 6 0" />
    </>
  ),
  scenes: (
    <>
      <path d="M0.75 2.5H3.25V7.5H0.75ZM6.25 2.5H8.75V7.5H6.25ZM9.25 2.5H11.75V7.5H9.25Z" />
      {solid('M3.5 2.5H6V7.5H3.5Z')}
    </>
  ),
  cue: (
    <>
      <path d="M1.5 0.75H10.5V9.25H1.5Z" />
      {solid('M4.5 2.75L8.5 5L4.5 7.25Z')}
    </>
  ),
  agent: <path d="M1 0.75H11V9.25H1ZM3 3.25L5.25 5L3 6.75M6.5 6.75H9" />,
  ghost: <path d="M3.5 2H8.5a3 3 0 0 1 0 6H3.5a3 3 0 0 1 0-6Z" strokeDasharray="1.6 1.4" />,
  key: (
    <>
      <circle cx="3.5" cy="5" r="2.25" />
      <path d="M5.75 5H11M9 5V7M10.9 5V6.5" />
    </>
  ),
  outside: <path d="M5 0.75H1V9.25H9.5V5.5M6.5 0.75H11V5M11 0.75L5.5 6" />,
  file: <path d="M2.5 0.75H7.5L9.5 2.75V9.25H2.5ZM7.5 0.75V2.75H9.5" />,
  export: <path d="M6 0.75V6.25M3.5 3.75L6 6.25L8.5 3.75M1.25 6.5V9.25H10.75V6.5" />,
  joined: (
    <>
      <circle cx="6" cy="5" r="3.75" />
      {solid('M6 0.25L8 1.5L6 2.75Z')}
    </>
  ),
  upload: <path d="M6 6.5V1M3.5 3.5L6 1L8.5 3.5M1.25 6.5V9.25H10.75V6.5" />,
  private: <path d="M2.75 4.5H9.25V9.25H2.75ZM4 4.5V3a2 2 0 0 1 4 0V4.5" />,
  browser: <path d="M0.75 0.75H11.25V9.25H0.75ZM0.75 3H11.25M2.25 1.9H2.3M3.9 1.9H3.95" />,
  mac: <path d="M2.25 1H9.75V6.75H2.25ZM0.5 8.75H11.5" />,
  focus: <path d="M0.75 0.75H11.25V9.25H0.75ZM2.5 6.75H9.5" />,
  pencil: <path d="M1.5 9.25L2.25 6.5L8 0.75L10.25 3L4.5 8.75ZM7 1.75L9.25 4" />,
  themes: (
    <>
      <path d="M1.25 0.75H10.75V9.25H1.25Z" />
      {solid('M10.75 0.75V9.25H1.25Z')}
    </>
  ),
  again: <path d="M9.9 6.2A4 4 0 1 1 9.5 3M9.75 0.75V3.25H7.25" />,
} satisfies Record<string, ReactNode>

export type IconName = keyof typeof GLYPHS

export const ICON_NAMES = Object.keys(GLYPHS) as IconName[]

export function Icon({ name, size = 24 }: { name: IconName; size?: number }) {
  return (
    <svg
      className="icon"
      viewBox="0 0 12 10"
      width={size}
      height={(size * 10) / 12}
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="0.85"
      strokeLinecap="square"
      strokeLinejoin="miter"
    >
      {GLYPHS[name]}
    </svg>
  )
}
