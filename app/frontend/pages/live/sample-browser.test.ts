import { describe, expect, it } from 'vitest'

import { formatLength } from './sample-browser'

describe('formatLength', () => {
  it('reads seconds as m:ss', () => {
    expect(formatLength(0)).toBe('0:00')
    expect(formatLength(7)).toBe('0:07')
    expect(formatLength(42)).toBe('0:42')
    expect(formatLength(60)).toBe('1:00')
    expect(formatLength(75)).toBe('1:15')
    expect(formatLength(605)).toBe('10:05')
  })

  it('rounds to the nearest second, carrying into the minute', () => {
    expect(formatLength(7.4)).toBe('0:07')
    expect(formatLength(7.5)).toBe('0:08')
    expect(formatLength(59.4)).toBe('0:59')
    expect(formatLength(59.6)).toBe('1:00')
    expect(formatLength(0.2)).toBe('0:00')
  })

  it('keeps counting minutes past the hour', () => {
    expect(formatLength(3600)).toBe('60:00')
    expect(formatLength(3725)).toBe('62:05')
  })

  it('never reads below zero', () => {
    expect(formatLength(-3)).toBe('0:00')
  })
})
