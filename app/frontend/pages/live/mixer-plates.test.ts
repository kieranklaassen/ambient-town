import type { Device } from '@kieranklaassen/live-mix'
import { DEVICE_SKINS } from '@kieranklaassen/live-mix/react'
import { describe, expect, it } from 'vitest'

import { platesOf, READING_FLOOR_DB, readingText } from './mixer'

const device = (id: string, extra: Partial<Device> = {}) => ({ id, ...extra }) as Device

describe('the plate colours a strip shows on its Chain row', () => {
  it('gives each effect with a look of its own its plate, in chain order', () => {
    expect(platesOf([device('shimmer'), device('glitch')])).toEqual([DEVICE_SKINS.shimmer.plate, DEVICE_SKINS.glitch.plate])
  })

  it('gives the mixer\'s own EQ, compressor and limiter their plates', () => {
    expect(platesOf([device('ambient-eq'), device('ambient-comp'), device('ambient-limiter')])).toEqual([
      DEVICE_SKINS['ambient-eq'].plate,
      DEVICE_SKINS['ambient-comp'].plate,
      DEVICE_SKINS['ambient-limiter'].plate,
    ])
  })

  it('gives the master\'s plate reverb its own, in front of the limiter\'s: it is an effect of the chain like the rest', () => {
    expect(platesOf([device('plate-reverb'), device('ambient-limiter')])).toEqual([
      DEVICE_SKINS['plate-reverb'].plate,
      DEVICE_SKINS['ambient-limiter'].plate,
    ])
    expect(DEVICE_SKINS['plate-reverb'].plate).toMatch(/^#[0-9a-f]{6}$/)
  })

  it('gives none to an effect on the quiet plate, or to one drawn as a plain panel', () => {
    expect(platesOf([device('a-plug-in'), device('shimmer', { notice: 'Not loaded' }), device('tape-echo')])).toEqual([
      null,
      null,
      DEVICE_SKINS['tape-echo'].plate,
    ])
  })
})

describe('a meter reading as a number', () => {
  it('is the dB to one decimal', () => {
    expect(readingText(-11.56)).toBe('−11.6')
    expect(readingText(0)).toBe('0.0')
  })

  it('is −∞ for silence and for a tail too quiet to hear', () => {
    expect(readingText(-Infinity)).toBe('−∞')
    expect(readingText(NaN)).toBe('−∞')
    expect(readingText(-226.7)).toBe('−∞')
    expect(readingText(READING_FLOOR_DB)).toBe('−∞')
    expect(readingText(READING_FLOOR_DB + 0.5)).toBe('−89.5')
  })
})
