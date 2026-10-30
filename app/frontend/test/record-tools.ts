// The Record panel's tools as a test hands them in: each way of recording at
// rest, with a spy on everything it can be asked to do.

import { vi } from 'vitest'

import type { InstrumentTools } from '@/pages/live/record-instrument'
import type { RecordModeId } from '@/pages/live/record-modes'
import type { RecordTools } from '@/pages/live/record-panel'
import type { AnswerTools } from '@/pages/live/record-answer'
import type { FreezeTools } from '@/pages/live/record-freeze'
import type { GrainsTools } from '@/pages/live/record-grains'
import type { PlayThisTools } from '@/pages/live/record-play'
import { makePrompt } from '@/audio/prompts'
import type { SingTools } from '@/pages/live/record-sing'
import type { TapeTools } from '@/pages/live/record-tape'
import { createValueStore } from '@/pages/live/value-store'

export function singTools(change: Partial<SingTools> = {}): SingTools {
  return {
    on: false,
    busy: false,
    mode: 'voice',
    pitch: 'key',
    pull: 1,
    grid: 0,
    hitGrid: 4,
    tight: 1,
    feel: 'even',
    dynamics: 0.5,
    notes: true,
    voice: false,
    vowelFrom: 'oh',
    vowelTo: 'ah',
    learning: null,
    moves: [],
    picking: null,
    note: null,
    keeping: false,
    keyName: 'D minor',
    view: { read: () => null },
    onChange: vi.fn(),
    onSet: vi.fn(),
    onKeep: vi.fn(),
    onNoteDismiss: vi.fn(),
    onLearn: vi.fn(),
    onLearnCancel: vi.fn(),
    onPick: vi.fn(),
    onRange: vi.fn(),
    onUnmove: vi.fn(),
    onFilter: vi.fn(),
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

export function grainsTools(change: Partial<GrainsTools> = {}): GrainsTools {
  return {
    sound: null,
    openable: null,
    busy: false,
    sounding: false,
    pitch: 60,
    size: 180,
    spray: 0.15,
    density: 8,
    hold: false,
    scrub: false,
    note: null,
    keeping: false,
    view: { read: () => ({ cloud: null, sec: 0, spot: null }) },
    onOpen: vi.fn(),
    onPress: vi.fn(),
    onMove: vi.fn(),
    onRelease: vi.fn(),
    onHoldChange: vi.fn(),
    onScrubChange: vi.fn(),
    onSet: vi.fn(),
    onKeep: vi.fn(),
    onInstrument: vi.fn(),
    onNoteDismiss: vi.fn(),
    ...change,
  }
}

export function answerTools(change: Partial<AnswerTools> = {}): AnswerTools {
  return {
    on: false,
    phase: null,
    round: 0,
    from: 'key',
    beats: 4,
    lead: false,
    note: null,
    keeping: false,
    keyName: 'D minor',
    chordName: null,
    strokeName: null,
    view: { read: () => null },
    onChange: vi.fn(),
    onFromChange: vi.fn(),
    onBeatsChange: vi.fn(),
    onLeadChange: vi.fn(),
    onKeep: vi.fn(),
    onNoteDismiss: vi.fn(),
    ...change,
  }
}

export function playTools(change: Partial<PlayThisTools> = {}): PlayThisTools {
  return {
    prompt: makePrompt('chord', 0, { root: 2, scale: 'minor' }, 0),
    keyName: 'D minor',
    chordName: null,
    keeping: false,
    onKindChange: vi.fn(),
    onAnother: vi.fn(),
    onKeep: vi.fn(),
    ...change,
  }
}

export function tapeTools(change: Partial<TapeTools> = {}): TapeTools {
  return {
    recording: false,
    playing: false,
    reel: null,
    busy: false,
    from: 'keys',
    fast: false,
    speed: createValueStore(1),
    wobble: 0,
    shadow: false,
    after: 4,
    kind: 'half',
    keeps: 'reel',
    note: null,
    keeping: false,
    view: { read: () => ({ reelSec: 0, headSec: 0, recordingSec: 0 }) },
    onRecord: vi.fn(),
    onPlay: vi.fn(),
    onSpeed: vi.fn(),
    onPace: vi.fn(),
    onReverse: vi.fn(),
    onWobble: vi.fn(),
    onFromChange: vi.fn(),
    onFastChange: vi.fn(),
    onShadowChange: vi.fn(),
    onAfterChange: vi.fn(),
    onKindChange: vi.fn(),
    onKeepsChange: vi.fn(),
    onKeep: vi.fn(),
    onNoteDismiss: vi.fn(),
    ...change,
  }
}

export function instrumentTools(change: Partial<InstrumentTools> = {}): InstrumentTools {
  return {
    recording: false,
    busy: false,
    again: 'replace',
    name: '',
    keys: [],
    last: null,
    asked: null,
    usedBytes: 0,
    budgetBytes: 64_000_000,
    skipped: 0,
    note: null,
    onRecord: vi.fn(),
    onStop: vi.fn(),
    onAgainChange: vi.fn(),
    onNameChange: vi.fn(),
    onNext: vi.fn(),
    onDropLast: vi.fn(),
    onNoteDismiss: vi.fn(),
    ...change,
  }
}

/** The panel inside `mode`, its controls shown, every way at rest unless `change` says otherwise. */
export function recordTools(mode: RecordModeId = 'sing', change: Partial<RecordTools> = {}): RecordTools {
  return {
    mode,
    inside: true,
    onModeChange: vi.fn(),
    onList: vi.fn(),
    running: [],
    sing: singTools(),
    freeze: freezeTools(),
    grains: grainsTools(),
    answer: answerTools(),
    play: playTools(),
    tape: tapeTools(),
    instrument: instrumentTools(),
    ...change,
  }
}
