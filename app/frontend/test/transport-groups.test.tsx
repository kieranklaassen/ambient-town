// @vitest-environment jsdom
//
// The transport's row of the top bar in named groups: which group holds what,
// and which names and words go as the bar has less room for them.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import KeyControl from '@/pages/live/key-control'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Transport, { roomWith, type LinkCell, type TransportRoom } from '@/pages/live/transport'
import { createValueStore } from '@/pages/live/value-store'
import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const OFF: LinkCell = { status: 'off', peers: 0, waiting: false, unfollowedBpm: null, offsetBeats: 0 }

function renderBar(room?: TransportRoom) {
  return render(
    <>
      <Transport
        transport="stopped"
        playhead={createPlayheadStore(0)}
        loopEnabled
        onTransportChange={vi.fn()}
        onLoopEnabledChange={vi.fn()}
        recording="idle"
        recordEnabled
        onRecordToggle={vi.fn()}
        keep={{ state: 'idle', source: 'played', heldSec: createValueStore(0) }}
        keepEnabled
        onKeep={vi.fn()}
        onKeepSourceChange={vi.fn()}
        openWindow={{
          listening: false,
          sinceMs: null,
          moments: [],
          standOut: 12,
          hearing: null,
          busy: false,
          keeping: false,
          note: null,
          onListeningChange: vi.fn(),
          onStandOutChange: vi.fn(),
          onHear: vi.fn(),
          onKeep: vi.fn(),
          onDrop: vi.fn(),
          onToGrains: vi.fn(),
          onClear: vi.fn(),
        }}
        pass={0}
        onPassChange={vi.fn()}
        markers={{ count: 2, onPrevious: vi.fn(), onNext: vi.fn() }}
        link={OFF}
        onLinkToggle={vi.fn()}
        room={room}
      />
      <KeyControl scale={{ root: 0, scale: 'major' }} onScaleChange={vi.fn()} />
    </>,
  )
}

const GROUPS: Record<string, string[]> = {
  Play: ['transport-play-pause', 'transport-stop', 'transport-loop'],
  Record: ['transport-record', 'transport-keep', 'transport-keep-source', 'open-window'],
  Playhead: ['playhead-readout'],
  Marker: ['marker-previous', 'marker-next'],
  Pass: ['pass-back', 'pass-readout', 'pass-forward'],
  'In time with': ['transport-link', 'transport-link-menu'],
  Key: ['master-key-root', 'master-key-scale'],
}

const drawn = (name: string) => !screen.getByRole('group', { name }).hasAttribute('data-bare')

describe('the transport in named groups', () => {
  it('holds every control in the group that names what it is for, each described for the info view', () => {
    const { container } = renderBar()
    for (const [name, ids] of Object.entries(GROUPS)) {
      const group = screen.getByRole('group', { name })
      expect(
        [...group.querySelectorAll<HTMLElement>('[data-testid]')].map((part) => part.dataset.testid),
        name,
      ).toEqual(ids)
      expect(drawn(name), name).toBe(true)
    }
    expect(screen.getByRole('group', { name: 'Key' })).toBe(screen.getByTestId('master-key'))
    expect(undescribedControls(container)).toEqual([])
  })

  it('says Loop, Keep and Long listen in words where there is room, and keeps what each is called for a reader', () => {
    renderBar('wide')
    expect(screen.getByTestId('transport-loop').textContent).toBe('Loop')
    expect(screen.getByTestId('transport-keep').textContent).toBe('Keep')
    expect(screen.getByTestId('open-window').textContent).toBe('Long listen')
    expect(screen.getByRole('button', { name: 'Loop' })).toBe(screen.getByTestId('transport-loop'))
    expect(screen.getByRole('button', { name: 'Keep what was just played' })).toBe(screen.getByTestId('transport-keep'))
    expect(screen.getByRole('button', { name: 'Long listen: the open window' })).toBe(screen.getByTestId('open-window'))
    cleanup()
    renderBar('tight')
    expect(screen.getByRole('button', { name: 'Open window' })).toBe(screen.getByTestId('open-window'))
  })

  it('gives up the names first, but for Pass and Key, and then the words on the buttons', () => {
    renderBar('mid')
    expect(Object.keys(GROUPS).filter(drawn)).toEqual(['Pass', 'Key'])
    expect(screen.getByTestId('transport-loop').textContent).toBe('Loop')
    cleanup()
    renderBar('tight')
    expect(Object.keys(GROUPS).filter(drawn)).toEqual(['Pass', 'Key'])
    for (const id of ['transport-loop', 'transport-keep', 'open-window']) {
      const button = screen.getByTestId(id)
      expect(button.textContent, id).toBe('')
      expect(button.hasAttribute('data-alone'), id).toBe(true)
    }
  })

  it('joins Keep to what it keeps, and lets Keep lead a small screen\'s row by itself', () => {
    renderBar('tight')
    const keep = screen.getByTestId('transport-keep')
    expect(keep.parentElement!.className).toContain('lm-joined')
    expect(keep.nextElementSibling).toBe(screen.getByTestId('transport-keep-source'))
    cleanup()
    renderBar('menu')
    const group = screen.getByRole('group', { name: 'Record' })
    for (const id of ['transport-record', 'transport-keep', 'transport-keep-source']) {
      expect(within(group).getByTestId(id).parentElement, id).toBe(group)
    }
    // The leading four are marked, and the bar's menu puts them in its first row.
    expect([...document.querySelectorAll<HTMLElement>('[data-lead]')].map((part) => part.dataset.testid)).toEqual([
      'transport-play-pause',
      'transport-stop',
      'transport-record',
      'transport-keep',
    ])
  })
})

describe('the room the transport has', () => {
  it('is given while the row has what the words take and some to spare', () => {
    expect(roomWith('tight', 0)).toBe('tight')
    expect(roomWith('tight', 190)).toBe('tight')
    expect(roomWith('tight', 191)).toBe('mid')
    expect(roomWith('tight', 438)).toBe('mid')
    expect(roomWith('tight', 439)).toBe('wide')
  })

  it('is kept until the row has next to nothing to spare, so it is not given and given up in turn', () => {
    expect(roomWith('wide', 430)).toBe('wide')
    expect(roomWith('wide', 423)).toBe('wide')
    expect(roomWith('wide', 422)).toBe('mid')
    expect(roomWith('mid', 175)).toBe('mid')
    expect(roomWith('mid', 174)).toBe('tight')
    expect(roomWith('wide', 100)).toBe('tight')
    // A row that wrapped has less than nothing.
    expect(roomWith('mid', -60)).toBe('tight')
  })
})
