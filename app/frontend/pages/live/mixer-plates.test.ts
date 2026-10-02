import type { Device } from '@kieranklaassen/live-mix'
import { DEVICE_SKINS } from '@kieranklaassen/live-mix/react'
import { describe, expect, it } from 'vitest'

import { platesOf } from './mixer'

const device = (id: string, extra: Partial<Device> = {}) => ({ id, ...extra }) as Device

describe('the plate colours a strip shows on its Chain row', () => {
  it('gives each effect with a look of its own its plate, in chain order', () => {
    expect(platesOf([device('shimmer'), device('glitch')])).toEqual([DEVICE_SKINS.shimmer.plate, DEVICE_SKINS.glitch.plate])
  })

  it('gives none to an effect on the quiet plate, or to one drawn as a plain panel', () => {
    expect(platesOf([device('ambient-eq'), device('shimmer', { notice: 'Not loaded' }), device('tape-echo')])).toEqual([
      null,
      null,
      DEVICE_SKINS['tape-echo'].plate,
    ])
  })
})
