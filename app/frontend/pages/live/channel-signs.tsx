/** The small signs of the channels that are no painted sound: at the head of a strip and on a tab of the bottom bar. */
export const SIGN = {
  width: 10,
  height: 10,
  viewBox: '0 0 10 10',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1,
  'aria-hidden': true,
  className: 'shrink-0',
} as const

export function KeysIcon() {
  return (
    <svg {...SIGN}>
      <path d="M0.5 2.5H9.5V7.5H0.5ZM3.5 2.5V7.5M6.5 2.5V7.5" />
    </svg>
  )
}

export function MicIcon() {
  return (
    <svg {...SIGN}>
      <path d="M3.5 2A1.5 1.5 0 0 1 6.5 2V4.5A1.5 1.5 0 0 1 3.5 4.5ZM1.5 4.5A3.5 3.5 0 0 0 8.5 4.5M5 8V9.5" />
    </svg>
  )
}

export function SpeakerIcon() {
  return (
    <svg {...SIGN}>
      <path d="M0.5 3.5H2.5L5.5 1V9L2.5 6.5H0.5ZM7.5 3.5V6.5M9.5 2V8" />
    </svg>
  )
}
