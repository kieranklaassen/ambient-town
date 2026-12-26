// Which instruments hear a finger that stays on its key, by what each says of itself.

import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'

const HEARS: ReadonlySet<string> = new Set([BUILT_IN_INSTRUMENT, ...STOCK_WASM_DEVICES.filter(({ fingers }) => fingers === true).map(({ id }) => id)])

/** Whether a finger bends, presses and slides one note of the instrument: where no engine runs here to be asked. */
export const hearsFingers = (instrumentId: string): boolean => HEARS.has(instrumentId)
