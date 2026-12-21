// @vitest-environment jsdom
//
// Keep, as the info view reads it: the button and its channel in the transport
// bar, and on the field the sections that were played and are not kept yet.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { KeepGhost, keepGhostInfo } from '@/pages/live/keep-ghost'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import { playedAt } from '@/pages/live/timeline'
import Transport, { keepInfo, type KeepStatus } from '@/pages/live/transport'
import { KEEP_SOURCES, type KeepGhostStroke } from '@/pages/live/use-keep'
import { createValueStore } from '@/pages/live/value-store'
import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const idle: KeepStatus = { state: 'idle', source: 'keys', heldSec: 0 }

function renderBar(keep: KeepStatus, enabled = true) {
  return render(
    <Transport
      transport="playing"
      playhead={createPlayheadStore(3.5)}
      loopEnabled
      onTransportChange={vi.fn()}
      onLoopEnabledChange={vi.fn()}
      keep={{ ...keep, heldSec: createValueStore(keep.heldSec) }}
      keepEnabled={enabled}
      onKeep={vi.fn()}
      onKeepSourceChange={vi.fn()}
    />,
  )
}

function entryOf(testId: string) {
  return resolveInfo(screen.getByTestId(testId))
}

const piece: KeepGhostStroke = {
  key: '3-0',
  section: 3,
  from: 'keys',
  colour: 2,
  row: 4,
  rows: 2,
  startSec: 8,
  durationSec: 2.5,
  peaks: { min: new Float32Array(4), max: new Float32Array(4) } as KeepGhostStroke['peaks'],
  notes: [
    { pitch: 60, startSec: 0, durationSec: 1, gain: 0.8 },
    { pitch: 64, startSec: 1, durationSec: 1, gain: 0.8 },
  ],
  pitches: [60, 64],
  newest: true,
  landing: false,
}

describe('Keep in the info view', () => {
  it('describes the button and its channel in every state', () => {
    const states: Array<[KeepStatus, boolean]> = [
      [idle, false],
      [idle, true],
      [{ ...idle, heldSec: 6.2 }, true],
      [{ ...idle, state: 'keeping', heldSec: 6.2 }, true],
      ...KEEP_SOURCES.map((source): [KeepStatus, boolean] => [{ ...idle, source, heldSec: 3 }, true]),
    ]
    for (const [keep, enabled] of states) {
      const { container, unmount } = renderBar(keep, enabled)
      expect(undescribedControls(container)).toEqual([])
      expect(entryOf('transport-keep')?.title).toBe('Keep')
      expect(entryOf('transport-keep-source')?.title).toBe('Keep from')
      unmount()
    }
  })

  it('says what the button would keep, and where it goes', () => {
    expect(keepInfo(idle, false)).toMatch(/listens once the sound is on/)
    expect(keepInfo(idle, true)).toMatch(/^Nothing to keep yet\. Play, and what Keys sounds shows on the field/)
    expect(keepInfo({ ...idle, heldSec: 6.2 }, true)).toMatch(/6 s of Keys, as strokes where it shows/)
    expect(keepInfo({ ...idle, source: 'mix', heldSec: 6.2 }, true)).toMatch(/the last 6 s of Mix as a new brush under Takes/)
    expect(keepInfo({ ...idle, source: 'strokes' }, true)).toMatch(/It keeps the last pass of Sounds as a new brush under Takes/)
    expect(keepInfo({ ...idle, state: 'keeping' }, true)).toMatch(/^Keeping: it waits for the sound to die away/)
    // The keys that keep, wherever there is something a key could do.
    expect(keepInfo(idle, true)).toMatch(/Key: .*Shift.*C\./)
    expect(keepInfo(idle, true)).toMatch(/middle or left pedal/)
  })

  it('names the channel it listens to', () => {
    renderBar({ ...idle, source: 'input' })
    expect(entryOf('transport-keep-source')?.text).toMatch(/^What Keep listens to, the mic now\. The live input/)
  })

  it('describes a section that was played, and its corner, with any tool', () => {
    for (const pressable of [true, false]) {
      const { container, unmount } = render(
        <KeepGhost ghost={piece} pxPerSec={40} rowPx={20} pressable={pressable} onKeep={vi.fn()} />,
      )
      expect(undescribedControls(container)).toEqual([])
      const ghost = entryOf('keep-ghost')
      expect(ghost?.title).toBe('Played, not kept')
      expect(ghost?.text).toMatch(/^2\.5 s and 2 notes you just played/)
      expect(ghost?.text).toMatch(pressable ? /Press it to keep this section/ : /Its corner keeps this section/)
      expect(entryOf('keep-ghost-keep')?.title).toBe('Keep this section')
      unmount()
    }
  })

  it('says a section on its way onto the field is being kept', () => {
    const landing = { ...piece, landing: true }
    expect(keepGhostInfo(landing, true).text).toMatch(/It is being kept/)
    render(<KeepGhost ghost={landing} pxPerSec={40} rowPx={20} pressable={false} onKeep={vi.fn()} />)
    expect(entryOf('keep-ghost-keep')?.text).toMatch(/^This section is being kept/)
  })

  it('counts one note as one note, and sound alone as its length', () => {
    expect(keepGhostInfo({ ...piece, notes: piece.notes.slice(0, 1) }, true).text).toMatch(/^2\.5 s and 1 note you/)
    expect(keepGhostInfo({ ...piece, notes: [] }, true).text).toMatch(/^2\.5 s you just played/)
  })

  it('finds the piece under a point of the field, the newest first', () => {
    const older = { ...piece, key: '2-0', section: 2, startSec: 7, durationSec: 3 }
    expect(playedAt([older, piece], 9, 4)).toBe('3-0')
    expect(playedAt([older, piece], 7.5, 5)).toBe('2-0')
    expect(playedAt([older, piece], 9, 6)).toBeNull()
    expect(playedAt([older, piece], 11, 4)).toBeNull()
    expect(playedAt([], 9, 4)).toBeNull()
  })
})
