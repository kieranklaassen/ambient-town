// @vitest-environment jsdom
//
// The line a station says in passing: it shows, and goes by itself.

import { act, renderHook } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { PASSING_LINE_MS, usePassingLine } from '@/pages/live/use-passing-line'

describe('usePassingLine', () => {
  beforeEach(() => {
    vi.useFakeTimers()
  })
  afterEach(() => {
    vi.useRealTimers()
  })

  it('shows a line that was said, and lets it go after its time', () => {
    const { result } = renderHook(() => usePassingLine())
    expect(result.current.line).toBeNull()
    act(() => result.current.say('Not sent: the line is down.'))
    expect(result.current.line).toBe('Not sent: the line is down.')
    act(() => void vi.advanceTimersByTime(PASSING_LINE_MS - 1))
    expect(result.current.line).toBe('Not sent: the line is down.')
    act(() => void vi.advanceTimersByTime(1))
    expect(result.current.line).toBeNull()
  })

  it('gives a second line the place of the first, and its own time', () => {
    const { result } = renderHook(() => usePassingLine())
    act(() => result.current.say('first'))
    act(() => void vi.advanceTimersByTime(PASSING_LINE_MS - 100))
    act(() => result.current.say('second'))
    act(() => void vi.advanceTimersByTime(200))
    expect(result.current.line).toBe('second')
    act(() => void vi.advanceTimersByTime(PASSING_LINE_MS))
    expect(result.current.line).toBeNull()
  })
})
