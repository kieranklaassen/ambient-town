// The Record panel's tools as a test hands them in: each way of recording at
// rest, with a spy on everything it can be asked to do.

import { vi } from 'vitest'

import type { RecordModeId } from '@/pages/live/record-modes'
import type { RecordTools } from '@/pages/live/record-panel'
import type { FreezeTools } from '@/pages/live/record-freeze'
import type { SingTools } from '@/pages/live/record-sing'

export function singTools(change: Partial<SingTools> = {}): SingTools {
  return {
    on: false,
    busy: false,
    mode: 'voice',
    snap: true,
    voice: false,
    note: null,
    keeping: false,
    keyName: 'D minor',
    gridSec: 0.125,
    view: { read: () => null },
    onChange: vi.fn(),
    onModeChange: vi.fn(),
    onSnapChange: vi.fn(),
    onVoiceChange: vi.fn(),
    onKeep: vi.fn(),
    onNoteDismiss: vi.fn(),
    ...change,
  }
}

export function freezeTools(change: Partial<FreezeTools> = {}): FreezeTools {
  return {
    held: false,
    latch: false,
    note: null,
    keeping: false,
    inputOn: false,
    view: { read: () => false },
    onPress: vi.fn(),
    onLatchChange: vi.fn(),
    onKeep: vi.fn(),
    onNoteDismiss: vi.fn(),
    ...change,
  }
}

/** The panel showing `mode`, every way at rest unless `change` says otherwise. */
export function recordTools(mode: RecordModeId = 'sing', change: Partial<RecordTools> = {}): RecordTools {
  return {
    mode,
    onModeChange: vi.fn(),
    running: [],
    sing: singTools(),
    freeze: freezeTools(),
    ...change,
  }
}
