import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, FACTORY_SAMPLE_ID_BASE, variantSampleId } from './factory-sounds'
import {
  TAKE_SAMPLE_ID_BASE,
  TAKE_SAMPLE_ID_END,
  isTakeSampleId,
  isTakeUrl,
  nextTakeSampleId,
  takeName,
  takeNumber,
  takeSampleId,
  takeSampleIdFromUrl,
  takeUrl,
} from './takes'

describe('take sample ids', () => {
  it('sit above every server, local and factory sample', () => {
    expect(TAKE_SAMPLE_ID_BASE).toBeGreaterThan(FACTORY_SAMPLE_ID_BASE + 1_000_000)
    expect(takeSampleId(1)).toBe(TAKE_SAMPLE_ID_BASE + 1)
    expect(takeNumber(takeSampleId(7))).toBe(7)
  })

  it('tell a take from any other sample', () => {
    expect(isTakeSampleId(takeSampleId(3))).toBe(true)
    for (const other of [1, 42, -1, FACTORY_SAMPLE_ID_BASE + 5, TAKE_SAMPLE_ID_BASE]) {
      expect(isTakeSampleId(other)).toBe(false)
      expect(takeNumber(other)).toBeNull()
    }
  })

  it('end where the takes end: a variant of a factory sound, far above, is not one', () => {
    expect(isTakeSampleId(TAKE_SAMPLE_ID_END - 1)).toBe(true)
    for (const other of [TAKE_SAMPLE_ID_END, variantSampleId(FACTORY_SAMPLES[0].sound, 1, { touch: 25 })]) {
      expect(isTakeSampleId(other)).toBe(false)
      expect(takeNumber(other)).toBeNull()
    }
  })

  it('name a take by its number', () => {
    expect(takeName(takeSampleId(12))).toBe('Take 12')
  })

  it('count on from the highest take in use, never back into a gap', () => {
    expect(nextTakeSampleId([])).toBe(takeSampleId(1))
    expect(nextTakeSampleId([takeSampleId(1), takeSampleId(4), 9, -2])).toBe(takeSampleId(5))
  })
})

describe('take urls', () => {
  it('round-trip the sample id', () => {
    const url = takeUrl(takeSampleId(8))
    expect(url).toBe('take:8')
    expect(isTakeUrl(url)).toBe(true)
    expect(takeSampleIdFromUrl(url)).toBe(takeSampleId(8))
  })

  it('name nothing unless the number is a plain positive one', () => {
    for (const url of ['take:', 'take:0', 'take:-1', 'take:1.5', 'take:1e3', 'take: 2', 'factory:pad', '/samples/1']) {
      expect(takeSampleIdFromUrl(url)).toBeNull()
    }
  })
})
