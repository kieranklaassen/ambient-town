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

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useRef, useState, type ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Patch, SoundKind } from '@kieranklaassen/live-mix'

import { ScopeChips, useListKeys } from '@/pages/live/browser-list'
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

function samples(overrides: Partial<ComponentProps<typeof SampleBrowser>> = {}) {
  render(
    <SampleBrowser
      samples={[]}
      factorySamples={SOUNDS}
      soundPacks={[]}
      localSamples={[]}
      enabled
      playingSampleId={null}
      onPlay={() => {}}
      onStop={() => {}}
      brushSampleId={null}
      onPickBrush={() => {}}
      brushColours={new Map()}
      sampleInfo={new Map()}
      {...overrides}
    />,
  )
  return screen.getByTestId('sample-keys')
}

/** The heads that stay at the top of a list while its rows scroll under them. */
const pinnedHeads = (list: HTMLElement) => [...list.querySelectorAll<HTMLElement>('[data-pinned-head]')]
const here = dirname(fileURLToPath(import.meta.url))
const look = readFileSync(join(here, '../pro/look/browser.css'), 'utf8')
const over = readFileSync(join(here, '../pro/look/over.css'), 'utf8')

describe('the head of a group, which stays at the top of its list', () => {
  it('has the stylesheet stop a row a head\u2019s height short of the top, in a list that holds a head', () => {
    // Room at the list's top, not a margin on each row: a browser brings a row to the top's edge whatever margin the row has.
    expect(over).toMatch(/\.al-pick__list:has\(\[data-pinned-head\]\) \{\s*scroll-padding-block-start: 26px;/)
    // The browser's heads are as high as its rows.
    expect(look).toMatch(/\.al-list:has\(\[data-pinned-head\]\) \{\s*scroll-padding-block-start: 24px;/)
    const head = /\.sg-grid \.al-group \{([^}]*)\}/.exec(look)?.[1]
    expect(head).toMatch(/position: sticky;/)
    expect(head).toMatch(/inset-block-start: 0;/)
    expect(head).toMatch(/block-size: 24px;/)
  })

  for (const [name, draw, filter] of [
    ['the presets, chains and effects', patches, 'patch-filter'],
    ['the samples', samples, 'sample-filter'],
  ] as const) {
    it(`keeps a row brought into view below it, not under it: ${name}`, () => {
      const list = draw()
      const heads = pinnedHeads(list)
      expect(heads.length).toBeGreaterThan(1)
      // Every head that stays at the top says so, and is in a list the stylesheet's rule is for.
      expect([...list.querySelectorAll('.al-group')]).toEqual(heads)
      expect(list.classList.contains('al-list')).toBe(true)
      expect(list.querySelectorAll('[data-row-key]').length).toBeGreaterThan(0)
    })

    it(`leaves no gap over a row where no head is pinned, in a search: ${name}`, () => {
      const list = draw()
      fireEvent.change(screen.getByTestId(filter), { target: { value: 'a' } })
      expect(list.querySelectorAll('[data-row-key]').length).toBeGreaterThan(0)
      expect(pinnedHeads(list)).toEqual([])
      expect(list.querySelectorAll('.al-group')).toHaveLength(0)
    })
  }
})

describe('a row of the browser', () => {
  /** The declarations of the first rule of the browser's sheet that one of its selectors, less the shell, begins. */
  const rule = (selector: string) => {
    const at = look.indexOf(`.workstation-shell.sg-grid ${selector}`)
    expect(at, selector).toBeGreaterThan(-1)
    return look.slice(look.indexOf('{', at) + 1, look.indexOf('}', at))
  }

  it('hides what it can do until it is in hand, where Tab still finds it', () => {
    // Not undrawn and not made invisible: either would take the cells out of the order of Tab.
    for (const cell of ['.al-row > .al-cell[data-row-play] {', '.al-row .al-row__cells > .al-cell {']) {
      expect(rule(cell)).toMatch(/opacity: 0;/)
      expect(rule(cell)).not.toMatch(/display: none|visibility: hidden/)
    }
    // In hand is under the pointer, or the keyboard's place: in the row, or the picked row of a list that has the keys.
    const shown = rule('.al-row:is(:hover, :focus-within) > .al-cell[data-row-play],')
    expect(shown).toMatch(/opacity: 1;/)
    const finger = look.slice(look.indexOf('@media (hover: none), (pointer: coarse) {'))
    expect(finger).toMatch(/\.al-row > \.al-cell\[data-row-play\] \{\s*opacity: 1;/)
  })

  it('gives up its length to the cells of a sound that can go, and to none on one that ships with the app', () => {
    const rows = (list: HTMLElement) => [...list.querySelectorAll<HTMLElement>('[data-row-key]')]
    // Its star has a place of its own at the row's end, and its menu is a right-click.
    expect(rows(samples({ onRowMenu: () => {} })).some((row) => row.hasAttribute('data-cells'))).toBe(false)
    cleanup()
    const made = samples({ madeSamples: SOUNDS, onDeleteMade: () => {}, view: { mode: 'samples', tab: 'made' } })
    expect(rows(made).length).toBeGreaterThan(0)
    expect(rows(made).every((row) => row.hasAttribute('data-cells'))).toBe(true)
  })

  it('carries the colour of its kind, for the play cell that has the glyph\u2019s place under a finger', () => {
    const row = samples().querySelector<HTMLElement>('[data-row-key]')!
    expect(row.style.getPropertyValue('--al-kind')).toBe('var(--al-kind-drone)')
  })

  it('says with a dot which sounds are in the piece, and which is the brush, in the colour they are painted in', () => {
    const [painted, brush, walked] = SOUNDS.filter((sound) => sound.kind === 'drone')
    const list = samples({ brushSampleId: brush.id, inPiece: new Set([painted.id]), brushColours: new Map([[painted.id, 3], [brush.id, 5], [walked.id, 7]]) })
    const dot = (id: number) => list.querySelector<HTMLElement>(`[data-row-key="${id}"] [data-testid="sample-dot"]`)
    expect(dot(painted.id)?.style.getPropertyValue('--al-dot')).toBe('var(--lm-brush-3)')
    expect(dot(brush.id)?.style.getPropertyValue('--al-dot')).toBe('var(--lm-brush-5)')
    // A sound the arrows only passed was given a colour, and shows none.
    expect(dot(walked.id)).toBeNull()
  })
})

describe('Tab in a list, which is one stop however long it is', () => {
  /** What Tab stops at among the rows and the heads, by test id, each with the row it is on. */
  const stops = (list: HTMLElement) =>
    [...list.querySelectorAll<HTMLElement>('button, a[href], input, select, [tabindex]')]
      .filter((element) => element.tabIndex >= 0)
      .map((element) => `${element.dataset.testid} ${element.closest('[data-row-key]')?.getAttribute('data-row-key') ?? ''}`.trim())

  it('has the list and one head, and none of its rows, while no sound is in hand', () => {
    const list = samples()
    expect(list.tabIndex).toBe(0)
    expect(stops(list)).toEqual(['sample-group'])
    // A press reaches what Tab goes past.
    expect(within(list).getAllByTestId('sample-play')).toHaveLength(SOUNDS.length)
  })

  it('has Play and Star of the brush after the head of its kind, and of no other row', () => {
    const pad = SOUNDS.find((sound) => sound.kind === 'pad')!
    const list = samples({ brushSampleId: pad.id })
    expect(stops(list)).toEqual(['sample-group', `sample-play ${pad.id}`, `sample-star ${pad.id}`])
    const head = [...list.querySelectorAll<HTMLElement>('[data-testid="sample-group"]')].find((element) => element.tabIndex >= 0)
    expect(head?.textContent).toContain('Pad')
  })

  it('keeps a folded head in reach, since only its own press opens it', () => {
    const list = samples()
    const heads = () => within(list).getAllByTestId('sample-group')
    fireEvent.click(heads()[2])
    expect(heads().map((head) => head.tabIndex)).toEqual([0, -1, 0])
  })

  it('is the same in the lists of presets: the picked one with what it has, and one head', () => {
    const list = patches()
    expect(stops(list)).toEqual(['preset-group'])
    const row = within(list).getAllByTestId('preset-row')[2]
    fireEvent.click(within(row).getByTestId('preset-pick'))
    const key = row.closest('[data-row-key]')?.getAttribute('data-row-key')
    expect(stops(list)).toEqual(['preset-group', `preset-play ${key}`, `preset-star ${key}`])
  })
})

describe('the row of kinds', () => {
  it('is at its start again when the kind that was on is let go', () => {
    samples()
    const line = screen.getByTestId('sample-kinds')
    const texture = screen.getByTestId('sample-kind-texture')
    fireEvent.click(texture)
    line.scrollTop = 52
    fireEvent.click(texture)
    expect(line.scrollTop).toBe(0)
    // And so it is when the list of every kind lets go of it.
    fireEvent.click(texture)
    line.scrollTop = 52
    fireEvent.change(screen.getByTestId('sample-kinds-menu'), { target: { value: '' } })
    expect(line.scrollTop).toBe(0)
  })
})

describe('the scopes beside the pack', () => {
  const chips = (label: string, short: string) => (
    <ScopeChips
      chips={[{ id: 'context', label, short, count: 3, title: 'The sounds made for it' }]}
      value="context"
      onChange={() => {}}
      label="Which presets show"
      testId="preset-scope"
    />
  )
  const chip = () => screen.getByTestId('preset-scope-context')
  /** What of its name is drawn, and not only read out. */
  const drawn = () => [...chip().querySelector('.al-scopes__name')!.childNodes].filter((part) => !(part instanceof Element && part.classList.contains('sr-only'))).map((part) => part.textContent).join('')

  it('end a name too long for the row in its short one, and say it whole all the same', () => {
    const { rerender } = render(chips('For Ember', 'Ember'))
    expect(drawn()).toBe('For Ember')
    rerender(chips('For Wavetable', 'Wavetable'))
    expect(drawn()).toBe('Wavetable')
    expect(chip().textContent).toBe('For Wavetable 3')
    expect(chip().getAttribute('data-lm-info-title')).toBe('For Wavetable')
  })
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

  it('takes a page as what is in sight where the list scrolls with what stands round it', () => {
    const { list, press, at, restore } = rowsOf(60)
    try {
      // It is as tall as all its rows, and what holds it shows ten of them.
      Object.defineProperty(list, 'clientHeight', { value: 1200, configurable: true })
      Object.defineProperty(list.parentElement!, 'clientHeight', { value: 205, configurable: true })
      for (const row of list.children) Object.defineProperty(row, 'offsetHeight', { value: 20, configurable: true })
      press('Home')
      press('PageDown')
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
