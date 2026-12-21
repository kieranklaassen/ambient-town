import { DEVICE_SKINS, type DeviceSkin } from '@kieranklaassen/live-mix/react'

import { BUILT_IN_INSTRUMENT } from '@/audio/live-engine'
import { SINE_SKIN } from './sine-display'

/** The library's skins and the sine core's own (`sine-display.ts`): the first thing a new piece plays is a plate like the rest, and has a colour of its own in the picker. */
export const INSTRUMENT_SKINS: Readonly<Record<string, DeviceSkin>> = {
  ...DEVICE_SKINS,
  [BUILT_IN_INSTRUMENT]: SINE_SKIN,
}
