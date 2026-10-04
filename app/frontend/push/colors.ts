// The app's colours on a Push: what its LEDs show and what its display is
// drawn in. The display is always the graphite theme, whatever the page
// wears: a lit screen on a dark stage. The LED colours are the theme's
// pushed towards what an LED shows well; they have not been tuned against a
// device.

import type { PushRgb } from '@kieranklaassen/live-mix'

/** Each gets an entry in the device's palette; pads and colour buttons are lit by these names. */
export const PUSH_LED_COLORS = {
  /** A pad on the key's root. */
  root: { r: 0, g: 220, b: 170 },
  /** A pad on another note of the key. */
  key: { r: 72, g: 72, b: 64 },
  /** A pad whose note sounds. */
  sounding: { r: 255, g: 255, b: 255 },
  /** A chord the key offers for a place. */
  chord: { r: 26, g: 30, b: 28 },
  /** A chord another place of the loop plays. */
  chordUsed: { r: 0, g: 70, b: 56 },
  /** The chord a place plays. */
  chordOn: { r: 0, g: 220, b: 170 },
  /** A switch that is on, a tab that is chosen. */
  on: { r: 255, g: 255, b: 255 },
  /** A button that does something here. */
  ready: { r: 48, g: 48, b: 48 },
  play: { r: 0, g: 255, b: 60 },
  /** A scene of the performance that is not the one in play: Play's green, dim. */
  scene: { r: 0, g: 56, b: 13 },
  record: { r: 255, g: 16, b: 16 },
  /** Record, while nothing is being recorded. */
  recordReady: { r: 56, g: 0, b: 0 },
  warm: { r: 255, g: 120, b: 0 },
  solo: { r: 0, g: 110, b: 255 },
  /** On the field: something played and not yet kept, waiting where Keep would lay it. */
  ghost: { r: 60, g: 28, b: 0 },
  /** On the field: the column the playhead is in, where nothing is painted. */
  cursor: { r: 16, g: 18, b: 17 },
  /** On the field: that column while a take is being recorded. */
  cursorRecord: { r: 40, g: 0, b: 0 },
  // The six brush colours, for the sounds on the field: one that is chosen, and the rest.
  brush1: { r: 0, g: 200, b: 170 },
  brush2: { r: 0, g: 110, b: 255 },
  brush3: { r: 190, g: 210, b: 0 },
  brush4: { r: 40, g: 200, b: 60 },
  brush5: { r: 255, g: 180, b: 0 },
  brush6: { r: 130, g: 140, b: 136 },
  brush1Dim: { r: 0, g: 44, b: 38 },
  brush2Dim: { r: 0, g: 24, b: 56 },
  brush3Dim: { r: 42, g: 46, b: 0 },
  brush4Dim: { r: 9, g: 44, b: 13 },
  brush5Dim: { r: 56, g: 40, b: 0 },
  brush6Dim: { r: 29, g: 31, b: 30 },
} as const satisfies Record<string, PushRgb>

export type PushLedColor = keyof typeof PUSH_LED_COLORS

/** The LED colour of a brush colour index (1 to 6); `dim` for a sound that is not the chosen one. */
export function brushLed(colour: number | null | undefined, dim = false): PushLedColor {
  const index = (((colour ?? 1) - 1) % 6 + 6) % 6
  return `brush${index + 1}${dim ? 'Dim' : ''}` as PushLedColor
}

/** The graphite theme, as the display is drawn. */
export const PUSH_SCREEN_COLORS = {
  bg: '#232826',
  panel: '#2a302d',
  border: '#141816',
  hairline: '#4a524e',
  text: '#e2e7e4',
  muted: '#a2aca7',
  dim: '#7d8782',
  accent: '#7fd0bd',
  danger: '#e07a6a',
  brush: ['#5fb3a6', '#5a9ac0', '#a9b060', '#6fa070', '#d0b860', '#8f9994'],
} as const

/** The display colour of a brush colour index (1 to 6). */
export function brushScreenColor(colour: number | null | undefined): string {
  const index = (((colour ?? 1) - 1) % 6 + 6) % 6
  return PUSH_SCREEN_COLORS.brush[index]
}
