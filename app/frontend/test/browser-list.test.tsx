// @vitest-environment jsdom
//
// What the browser's four lists share (browser-list.tsx): the head a group
// folds under, which stays at the top of the list, and the keys a list takes
// while it has the focus.
//
// jsdom lays nothing out, so nothing here scrolls: these read what the lists
// ask the browser for: the mark on a head, the stylesheet's rule for a list
// that holds one, and the row handed to `scrollIntoView`.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useRef, useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Patch, SoundKind } from '@kieranklaassen/live-mix'

import { useListKeys } from '@/pages/live/browser-list'
import PatchBrowser, { type PatchRow } from '@/pages/live/patch-browser'
import { resetPickPrefs, soundKey } from '@/pages/live/pick-prefs'
import SampleBrowser, { type FactorySampleItem } from '@/pages/live/sample-browser'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  window.localStorage.clear()
  resetPickPrefs()
})

const CATEGORIES = [
  { id: 'pad', label: 'Pads' },
  { id: 'keys', label: 'Keys' },
]

const PATCHES: PatchRow<Patch>[] = ['Felt upright', 'Warm pad', 'Glass pad', 'Low pad'].map((name, at) => ({
  patch: { id: `patch-${at}`, name, category: at === 0 ? 'keys' : 'pad', description: `${name} described.`, effects: [] },
}))

function patches() {
  render(
    <PatchBrowser
      noun="preset"
      pickKey={soundKey}
      rows={PATCHES}
      categories={CATEGORIES}
      enabled
      loadedOn={new Map()}
      loadingId={null}
      previewingId={null}
      renderingId={null}
      onLoad={() => {}}
      onPreview={() => {}}
      onStopPreview={() => {}}
      loadLabel="Load onto Keys"
      loadHint="Puts it on Keys"
    />,
  )
  return screen.getByTestId('preset-list')
}

const KINDS: SoundKind[] = ['drone', 'pad', 'texture']
const SOUNDS: FactorySampleItem[] = Array.from({ length: 9 }, (_, at) => ({
  id: 1_000_000_000 + at,
  name: `Sound ${at + 1}`,
  url: `factory:test-${at}`,
  kind: KINDS[at % KINDS.length],
  durationSec: 8,
  description: `Sound ${at + 1}: as it sounds.`,
}))

function samples() {
  render(
    <SampleBrowser
      samples={[]}
      factorySamples={SOUNDS}
      soundPacks={[]}
      localSamples={[]}
      localFolderName={null}
      enabled
      playingSampleId={null}
      onPlay={() => {}}
      onStop={() => {}}
      onLocalSamplesChange={() => {}}
      brushSampleId={null}
      onPickBrush={() => {}}
      brushColours={new Map()}
      sampleInfo={new Map()}
    />,
  )
  return screen.getByTestId('sample-keys')
}

/** The heads that stay at the top of a list while its rows scroll under them. */
const pinnedHeads = (list: HTMLElement) => [...list.querySelectorAll<HTMLElement>('[data-pinned-head]')]
const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../entrypoints/application.css'), 'utf8')

describe('the head of a group, which stays at the top of its list', () => {
  it('has the stylesheet stop a row a head\u2019s height short of the top, in a list that holds a head', () => {
    // Room at the list's top, not a margin on each row: a browser brings a row to the top's edge whatever margin the row has.
    expect(css).toMatch(
      /\.al-list:has\(\[data-pinned-head\]\),\s*\.al-pick__list:has\(\[data-pinned-head\]\) \{\s*scroll-padding-block-start: 20px;/,
    )
  })

  for (const [name, draw, filter] of [
    ['the presets, chains and effects', patches, 'patch-filter'],
    ['the samples', samples, 'sample-filter'],
  ] as const) {
    it(`keeps a row brought into view below it, not under it: ${name}`, () => {
      const list = draw()
      const heads = pinnedHeads(list)
      expect(heads.length).toBeGreaterThan(1)
      // Every head that stays at the top says so, is one row high, and is in a list the stylesheet's rule is for.
      expect([...list.querySelectorAll('.sticky')]).toEqual(heads)
      for (const head of heads) expect(head.className.split(/\s+/)).toEqual(expect.arrayContaining(['sticky', 'top-0', 'h-5']))
      expect(list.classList.contains('al-list')).toBe(true)
      expect(list.querySelectorAll('[data-row-key]').length).toBeGreaterThan(0)
    })

    it(`leaves no gap over a row where no head is pinned, in a search: ${name}`, () => {
      const list = draw()
      fireEvent.change(screen.getByTestId(filter), { target: { value: 'a' } })
      expect(list.querySelectorAll('[data-row-key]').length).toBeGreaterThan(0)
      expect(pinnedHeads(list)).toEqual([])
      expect(list.querySelectorAll('.sticky')).toHaveLength(0)
    })
  }
})

describe('the page keys of a list that has the keys', () => {
  /** A bare list of `count` rows on the shared keys; a move picks the row, as the lists do. */
  function Rows({ count, moves, near }: { count: number; moves: string[]; near?: (string | null)[] }) {
    const container = useRef<HTMLDivElement>(null)
    const [current, setCurrent] = useState<string | null>(null)
    const rows = Array.from({ length: count }, (_, at) => `row-${at}`)
    const keys = useListKeys({
      container,
      rows,
      keyOf: (row: string) => row,
      current,
      onMove: (row) => {
        moves.push(row)
        setCurrent(row)
      },
      onNearEnd: near && (() => near.push(current)),
      onToggle: () => {},
    })
    return (
      <div ref={container} {...keys.props} data-testid="rows">
        {rows.map((row) => (
          <div key={row} data-row-key={row} aria-current={row === current ? 'true' : undefined} />
        ))}
      </div>
    )
  }

  /** Draws the list, with the page listening behind it and each row brought into view noted. */
  function rowsOf(count: number, near?: (string | null)[]) {
    const moves: string[] = []
    const shown: (string | undefined)[] = []
    const page = vi.fn()
    const before = Element.prototype.scrollIntoView
    Element.prototype.scrollIntoView = function (this: HTMLElement) {
      shown.push(this.dataset.rowKey)
    }
    window.addEventListener('keydown', page)
    render(<Rows count={count} moves={moves} near={near} />)
    const list = screen.getByTestId('rows')
    return {
      list,
      moves,
      shown,
      page,
      /** True when the list took the key: it did not go on to the browser or the page. */
      press: (key: string, more: KeyboardEventInit = {}) => !fireEvent.keyDown(list, { key, ...more }),
      at: () => list.querySelector<HTMLElement>('[aria-current="true"]')?.dataset.rowKey ?? null,
      restore: () => {
        Element.prototype.scrollIntoView = before
        window.removeEventListener('keydown', page)
      },
    }
  }

  it('says when a step down or a page down comes within a page of the last row, and at no other key', () => {
    // Each entry is the row the pick was on when the key said so.
    const near: (string | null)[] = []
    const { press, at, restore } = rowsOf(25, near)
    try {
      // Fifteen rows in, the last is still more than a page off.
      for (let step = 0; step < 15; step++) press('ArrowDown')
      expect(at()).toBe('row-14')
      expect(near).toEqual([])
      // The step onto the tenth row from the end says so, and each one after it.
      press('ArrowDown')
      expect(at()).toBe('row-15')
      expect(near).toEqual(['row-14'])
      press('ArrowUp')
      press('PageUp')
      press('Home')
      expect(near).toEqual(['row-14'])
      // A page down that lands within a page of the last row says so too.
      press('PageDown')
      expect(at()).toBe('row-10')
      expect(near).toEqual(['row-14'])
      press('PageDown')
      expect(at()).toBe('row-20')
      expect(near).toEqual(['row-14', 'row-10'])
      // End has the rest drawn by its own means, and on the last row Down still asks: more may be waiting under it.
      press('End')
      expect(near).toEqual(['row-14', 'row-10'])
      press('ArrowDown')
      expect(at()).toBe('row-24')
      expect(near).toEqual(['row-14', 'row-10', 'row-24'])
    } finally {
      restore()
    }
  })

  it('moves the pick a page of rows, to the first row and to the last, each picked as Down picks and brought into view', () => {
    const { moves, shown, page, press, at, restore } = rowsOf(35)
    try {
      press('ArrowDown')
      expect(at()).toBe('row-0')
      // Where the list cannot be measured a page is ten rows.
      expect(press('PageDown')).toBe(true)
      expect(at()).toBe('row-10')
      expect(press('PageDown')).toBe(true)
      expect(press('PageUp')).toBe(true)
      expect(at()).toBe('row-10')
      expect(press('End')).toBe(true)
      expect(at()).toBe('row-34')
      // The end is the end: a page further stays there and picks nothing again.
      expect(press('PageDown')).toBe(true)
      expect(press('End')).toBe(true)
      expect(press('PageUp')).toBe(true)
      expect(at()).toBe('row-24')
      expect(press('Home')).toBe(true)
      expect(at()).toBe('row-0')
      expect(press('PageUp')).toBe(true)
      expect(press('Home')).toBe(true)
      expect(moves).toEqual(['row-0', 'row-10', 'row-20', 'row-10', 'row-34', 'row-24', 'row-0'])
      // Every row landed on is asked into view.
      expect(shown).toEqual(moves)
      // None went on to the page, where Home puts the playhead at the start.
      expect(page).not.toHaveBeenCalled()
    } finally {
      restore()
    }
  })

  it('takes a page as the rows that fit in the list, less one', () => {
    const { list, press, at, restore } = rowsOf(60)
    try {
      Object.defineProperty(list, 'clientHeight', { value: 205, configurable: true })
      for (const row of list.children) Object.defineProperty(row, 'offsetHeight', { value: 20, configurable: true })
      press('Home')
      press('PageDown')
      expect(at()).toBe('row-9')
      press('PageDown')
      press('PageUp')
      expect(at()).toBe('row-9')
    } finally {
      restore()
    }
  })

  it('starts where Down and Up start while nothing is picked, and holds the keys in an empty list', () => {
    const first = rowsOf(35)
    try {
      first.press('PageDown')
      expect(first.at()).toBe('row-0')
    } finally {
      first.restore()
      cleanup()
    }
    const second = rowsOf(35)
    try {
      second.press('PageUp')
      expect(second.at()).toBe('row-34')
    } finally {
      second.restore()
      cleanup()
    }
    const none = rowsOf(0)
    try {
      for (const key of ['PageDown', 'PageUp', 'Home', 'End']) expect(none.press(key)).toBe(true)
      expect(none.moves).toEqual([])
      expect(none.page).not.toHaveBeenCalled()
    } finally {
      none.restore()
    }
  })

  it('leaves them to whoever has them with a modifier held', () => {
    const { moves, page, press, restore } = rowsOf(35)
    try {
      expect(press('Home', { ctrlKey: true })).toBe(false)
      expect(press('End', { shiftKey: true })).toBe(false)
      expect(press('PageDown', { altKey: true })).toBe(false)
      expect(press('PageUp', { metaKey: true })).toBe(false)
      expect(moves).toEqual([])
      expect(page).toHaveBeenCalledTimes(4)
    } finally {
      restore()
    }
  })
})

describe('Return in the search, which hands the keys to the list', () => {
  it('brings the row the keys start from into view: the picked one where the search left it in, else the best match', () => {
    const shown: (string | undefined)[] = []
    const before = Element.prototype.scrollIntoView
    Element.prototype.scrollIntoView = function (this: HTMLElement) {
      shown.push(this.dataset.rowKey)
    }
    try {
      const list = patches()
      const search = screen.getByTestId('patch-filter')
      const picked = () => list.querySelector<HTMLElement>('[data-picked]')?.dataset.rowKey
      fireEvent.click(list.querySelector<HTMLElement>('[data-row-key="patch-3"] [data-row-name]')!)
      // A click is already on its row: nothing is asked into view for it.
      expect(shown).toEqual([])
      fireEvent.change(search, { target: { value: 'pad' } })
      fireEvent.keyDown(search, { key: 'Enter' })
      expect(document.activeElement).toBe(list)
      expect(picked()).toBe('patch-3')
      expect(shown).toEqual(['patch-3'])
      // A search that leaves the picked row out: the best match is picked, and shown.
      fireEvent.change(search, { target: { value: 'felt' } })
      fireEvent.keyDown(search, { key: 'Enter' })
      expect(picked()).toBe('patch-0')
      expect(shown).toEqual(['patch-3', 'patch-0'])
    } finally {
      Element.prototype.scrollIntoView = before
    }
  })
})
