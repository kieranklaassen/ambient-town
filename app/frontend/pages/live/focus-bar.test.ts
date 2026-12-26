import { describe, expect, it } from 'vitest'

import { FOCUS_BAR_STORAGE_KEY, readFocusBar, storeFocusBar } from './focus-bar'
import { FOCUS_PERFORM_STORAGE_KEY } from './perform-strip'

function storage() {
  const held = new Map<string, string>()
  return { held, getItem: (key: string) => held.get(key) ?? null, setItem: (key: string, value: string) => void held.set(key, value), removeItem: (key: string) => void held.delete(key) }
}

describe('the bar focus mode has under the field', () => {
  it('is the hand to begin with, and each of the three is found again', () => {
    const kept = storage()
    expect(readFocusBar(kept)).toBe('hand')
    for (const bar of ['play', 'perform', 'hand'] as const) {
      storeFocusBar(kept, bar)
      expect(readFocusBar(kept)).toBe(bar)
    }
    expect(readFocusBar(null)).toBe('hand')
  })

  it('is read from the switch an earlier page wrote', () => {
    const kept = storage()
    storeFocusBar(kept, 'perform')
    kept.held.delete(FOCUS_BAR_STORAGE_KEY)
    expect(readFocusBar(kept)).toBe('perform')
    // The glass was open, and then an earlier page was performed on.
    storeFocusBar(kept, 'perform')
    const on = kept.held.get(FOCUS_PERFORM_STORAGE_KEY)!
    storeFocusBar(kept, 'play')
    kept.held.set(FOCUS_PERFORM_STORAGE_KEY, on)
    expect(readFocusBar(kept)).toBe('perform')
  })
})
