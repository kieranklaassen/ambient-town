// @vitest-environment jsdom
//
// The transport's row of the top bar in named groups: which group holds what,
// what goes behind More as the bar has less room, and in which order.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import KeyControl from '@/pages/live/key-control'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import { TOP_BAR_RANKS } from '@/pages/live/top-bar-ranks'
import Transport, { type LinkCell } from '@/pages/live/transport'
import { createValueStore } from '@/pages/live/value-store'
import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const OFF: LinkCell = { status: 'off', peers: 0, waiting: false, unfollowedBpm: null, offsetBeats: 0 }

function renderBar(menu = false) {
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
        menu={menu}
      />
      <KeyControl scale={{ root: 0, scale: 'major' }} onScaleChange={vi.fn()} tuning="equal" onTuningChange={vi.fn()} />
    </>,
  )
}

const GROUPS: Record<string, string[]> = {
  Play: ['transport-play-pause', 'transport-stop', 'transport-loop', 'transport-record'],
  Playhead: ['playhead-readout'],
  Keep: ['transport-keep', 'transport-keep-source', 'open-window'],
  Marker: ['marker-previous', 'marker-next'],
  Pass: ['pass-back', 'pass-readout', 'pass-forward'],
  'In time with': ['transport-link', 'transport-link-menu'],
  Key: ['master-key-root', 'master-key-scale'],
  Tuning: ['master-key-tuning'],
}

const parts = (within: ParentNode, selector: string) => [...within.querySelectorAll<HTMLElement>(selector)].map((part) => part.dataset.testid)

describe('the transport in named groups', () => {
  it('holds every control in the group that names what it is for, each described for the info view', () => {
    const { container } = renderBar()
    for (const [name, ids] of Object.entries(GROUPS)) {
      expect(parts(screen.getByRole('group', { name }), '[data-testid]'), name).toEqual(ids)
    }
    const key = within(screen.getByTestId('master-key'))
    expect(key.getAllByRole('group')).toEqual([key.getByRole('group', { name: 'Key' }), key.getByRole('group', { name: 'Tuning' })])
    expect(undescribedControls(container)).toEqual([])
  })

  it('puts Play, Stop, Loop and Record in one frame, first, with the time after it', () => {
    renderBar()
    const play = screen.getByRole('group', { name: 'Play' })
    expect(play.className).toContain('lm-joined')
    expect(play.previousElementSibling).toBeNull()
    expect(play.nextElementSibling).toBe(screen.getByRole('group', { name: 'Playhead' }))
  })

  it('says Loop, Record, Keep and Long listen in words, and keeps what each is called for a reader', () => {
    renderBar()
    expect(screen.getByTestId('transport-loop').textContent).toBe('Loop')
    expect(screen.getByTestId('transport-record').textContent).toBe('Record')
    expect(screen.getByTestId('transport-keep').textContent).toBe('Keep')
    expect(screen.getByTestId('open-window').textContent).toBe('Long listen')
    expect(screen.getByRole('button', { name: 'Loop' })).toBe(screen.getByTestId('transport-loop'))
    expect(screen.getByRole('button', { name: 'Record' })).toBe(screen.getByTestId('transport-record'))
    expect(screen.getByRole('button', { name: 'Keep what was just played' })).toBe(screen.getByTestId('transport-keep'))
    expect(screen.getByRole('button', { name: 'Long listen: the open window' })).toBe(screen.getByTestId('open-window'))
  })

  it('leaves the names that say nothing its controls do not to More, and keeps those of Pass and Key', () => {
    renderBar()
    const says = (name: string) => !screen.getByRole('group', { name }).classList.contains('al-says-itself')
    expect(['Marker', 'Pass', 'In time with', 'Key', 'Tuning'].filter(says)).toEqual(['Pass', 'Key'])
  })

  it('keeps Keep beside what it keeps', () => {
    renderBar()
    const picker = screen.getByTestId('transport-keep-source')
    expect(screen.getByTestId('transport-keep').nextElementSibling?.contains(picker)).toBe(true)
  })
})

describe('what of the transport and the key goes behind More', () => {
  /** What goes at each rank, by the ids of the controls in it; a rank that holds none is the words on the buttons. */
  const byRank = (container: HTMLElement) =>
    [...container.querySelectorAll<HTMLElement>('[data-rank]')]
      .map((el) => [Number(el.dataset.rank), el.dataset.testid ?? (parts(el, '[data-testid]').join(' ') || el.textContent)] as const)
      .sort(([a], [b]) => a - b)

  it('goes in one order: the markers first, what is played with last', () => {
    const { container } = renderBar()
    expect(byRank(container)).toEqual([
      [TOP_BAR_RANKS.markers, 'marker-previous marker-next'],
      [TOP_BAR_RANKS.longListen, 'open-window'],
      [TOP_BAR_RANKS.pass, 'pass-back pass-readout pass-forward'],
      [TOP_BAR_RANKS.link, 'transport-link transport-link-menu'],
      [TOP_BAR_RANKS.tuning, 'master-key-tuning'],
      [TOP_BAR_RANKS.words, 'Loop'],
      [TOP_BAR_RANKS.words, 'Record'],
      [TOP_BAR_RANKS.keepSource, 'transport-keep-source'],
      [TOP_BAR_RANKS.key, 'master-key-root master-key-scale'],
      [TOP_BAR_RANKS.keep, 'transport-keep'],
    ])
  })

  it('gives each rank to one thing, so no two leave together', () => {
    const ranks = Object.values(TOP_BAR_RANKS)
    expect(new Set(ranks).size).toBe(ranks.length)
    expect([...ranks].sort((a, b) => a - b)).toEqual(ranks.map((_, index) => index + 1))
  })

  it('never takes Play, Stop, Loop, Record or the time out of the row', () => {
    renderBar()
    for (const id of [...GROUPS.Play, ...GROUPS.Playhead]) {
      expect(screen.getByTestId(id).closest('[data-rank]'), id).toBeNull()
    }
  })
})

describe('the transport in the menu bar of a small screen', () => {
  it('is cells one by one, with no names and no words, and says the same to a reader', () => {
    const { container } = renderBar(true)
    for (const name of ['Play', 'Keep', 'Marker', 'In time with']) {
      expect(screen.getByRole('group', { name }).hasAttribute('data-bare'), name).toBe(true)
    }
    expect(screen.getByRole('group', { name: 'Pass' }).hasAttribute('data-bare')).toBe(false)
    for (const id of ['transport-loop', 'transport-record', 'transport-keep', 'open-window']) {
      const button = screen.getByTestId(id)
      expect(button.textContent, id).toBe('')
      expect(button.hasAttribute('data-alone'), id).toBe(true)
    }
    expect(screen.getByRole('button', { name: 'Open window' })).toBe(screen.getByTestId('open-window'))
    expect(undescribedControls(container)).toEqual([])
  })

  it('has Play, Stop, Record and Keep as cells of their own, to lead the bar\'s one row', () => {
    const { container } = renderBar(true)
    for (const [name, ids] of [['Play', GROUPS.Play], ['Keep', ['transport-keep', 'transport-keep-source']]] as const) {
      for (const id of ids) expect(screen.getByTestId(id).closest('.lm-joined'), `${name} ${id}`).toBeNull()
    }
    expect(parts(container, '[data-lead]')).toEqual(['transport-play-pause', 'transport-stop', 'transport-record', 'transport-keep'])
  })
})
