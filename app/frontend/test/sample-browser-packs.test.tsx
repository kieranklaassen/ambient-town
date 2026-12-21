// @vitest-environment jsdom
//
// The Factory tab of the browser's samples once there are packs of sounds:
// the Pack bar that narrows the list to one pack, a list of thousands drawn a
// part at a time, and rows that are not drawn over for nothing and still act
// on the pane as it is.
//
// The packs and their sounds here are the test's own: what the library's
// packs hold is the library's to change.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState, type ComponentProps } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import type { SoundKind } from '@kieranklaassen/live-mix'
import type { FactoryPack } from '@kieranklaassen/live-mix/dsp'
import { findInfo } from '@kieranklaassen/live-mix/react'

import { ROWS_AT_A_TIME, ROWS_FOUND_AT_FIRST } from '@/pages/live/patch-browser'
import SampleBrowser, { type FactorySampleItem } from '@/pages/live/sample-browser'
import { ALL_SOUND_PACKS, BANK_ONLY, SOUND_PACK_STORAGE_KEY, inSoundPack, storedSoundPack } from '@/pages/live/sound-pack-bar'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)
beforeEach(() => window.localStorage.clear())

const KINDS: SoundKind[] = ['drone', 'pad', 'texture', 'oneshot', 'melodic']

const HARBOUR: FactoryPack = { id: 'harbour', name: 'Harbour at Night', description: 'Horns far off, rope and slow water.', count: 100, sounds: 500 }
const ATTIC: FactoryPack = { id: 'attic', name: 'Attic Tapes', description: 'Dust, hiss and a piano two rooms away.', count: 100, sounds: 4 }
const PACKS = [HARBOUR, ATTIC]

const sound = (number: number, name: string, kind: SoundKind, pack?: string): FactorySampleItem => ({
  id: 1_000_000_000 + number,
  name,
  url: `factory:test-${number}`,
  kind,
  durationSec: 8 + (number % 5),
  description: `${name}: as it sounds.`,
  ...(pack === undefined ? {} : { pack }),
})

const BANK = Array.from({ length: 6 }, (_, n) => sound(101 + n, `Bank sound ${n + 1}`, KINDS[n % KINDS.length]))
const OF_HARBOUR = Array.from({ length: HARBOUR.sounds }, (_, n) => sound(1001 + n, `Quay ${n + 1}`, n < 250 ? 'drone' : 'pad', HARBOUR.id))
const OF_ATTIC = Array.from({ length: ATTIC.sounds }, (_, n) => sound(2001 + n, `Rafter ${n + 1}`, 'texture', ATTIC.id))
const EVERY = [...BANK, ...OF_HARBOUR, ...OF_ATTIC]

type Props = ComponentProps<typeof SampleBrowser>

function propsOf(overrides: Partial<Props> = {}) {
  return {
    samples: [],
    factorySamples: EVERY,
    soundPacks: PACKS,
    onFetchSoundPacks: vi.fn(() => Promise.resolve()),
    localSamples: [],
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    ...overrides,
  } satisfies Props
}

function show(overrides: Partial<Props> = {}) {
  const props = propsOf(overrides)
  const view = render(<SampleBrowser {...props} />)
  return { props, ...view }
}

const rows = () => screen.queryAllByTestId('sample-row')
const names = () => rows().map((row) => row.querySelector('.al-row__name')!.textContent)
const bar = () => screen.getByTestId('sound-pack') as HTMLSelectElement
const choose = (pack: string) => fireEvent.change(bar(), { target: { value: pack } })
const count = () => screen.getByTestId('sample-count').textContent

describe('the Pack bar of the Factory tab', () => {
  it('offers every pack, the bank alone and each pack that has sounds, by name', () => {
    const { container } = show()
    expect([...bar().options].map((option) => [option.value, option.textContent])).toEqual([
      [ALL_SOUND_PACKS, 'All packs'],
      [BANK_ONLY, 'Factory'],
      [HARBOUR.id, HARBOUR.name],
      [ATTIC.id, ATTIC.name],
    ])
    expect(bar().value).toBe(ALL_SOUND_PACKS)
    expect(findInfo(bar(), document.body)?.entry.text).toContain(`${EVERY.length} in all`)
    expect(undescribedControls(container)).toEqual([])
  })

  it('narrows the list to one pack and says what the pack is, or to the bank alone', () => {
    const { container } = show()
    choose(ATTIC.id)
    expect(names()).toEqual(OF_ATTIC.map((item) => item.name))
    expect(screen.getByTestId('sample-filter').getAttribute('placeholder')).toBe('Search 4 samples')
    expect(screen.getByTestId('sound-pack-note').textContent).toBe(ATTIC.description)
    expect(findInfo(bar(), document.body)?.entry.text).toContain(ATTIC.name)
    expect(undescribedControls(container)).toEqual([])

    choose(BANK_ONLY)
    expect(names().sort()).toEqual(BANK.map((item) => item.name).sort())
    expect(screen.queryByTestId('sound-pack-note')).toBeNull()

    // On one pack or the bank alone, a cell with the whole count goes back to every sound.
    expect(screen.getByTestId('sound-pack-all').textContent).toBe(`All ${EVERY.length}`)
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(screen.getByTestId('sound-pack-all'))
    expect(bar().value).toBe(ALL_SOUND_PACKS)
    expect(screen.queryByTestId('sound-pack-all')).toBeNull()
    expect(screen.getByTestId('sample-filter').getAttribute('placeholder')).toBe(`Search ${EVERY.length} samples`)

    choose(ATTIC.id)
    choose(ALL_SOUND_PACKS)
    expect(screen.getByTestId('sample-filter').getAttribute('placeholder')).toBe(`Search ${EVERY.length} samples`)
  })

  it('remembers the pack for the next visit, and goes back to every pack when that one has no sounds any more', () => {
    const first = show()
    choose(ATTIC.id)
    expect(window.localStorage.getItem(SOUND_PACK_STORAGE_KEY)).toBe(ATTIC.id)
    first.unmount()

    const second = show()
    expect(bar().value).toBe(ATTIC.id)
    expect(rows()).toHaveLength(ATTIC.sounds)
    second.unmount()

    expect(storedSoundPack([HARBOUR])).toBe(ALL_SOUND_PACKS)
    window.localStorage.setItem(SOUND_PACK_STORAGE_KEY, BANK_ONLY)
    expect(storedSoundPack(PACKS)).toBe(BANK_ONLY)
    // All packs is what a list starts on: nothing is kept for it.
    show()
    choose(ALL_SOUND_PACKS)
    expect(window.localStorage.getItem(SOUND_PACK_STORAGE_KEY)).toBeNull()
  })

  it('is not there where no pack has sounds: the tab is as it was', () => {
    show({ soundPacks: [], factorySamples: BANK })
    expect(screen.queryByTestId('sound-packs')).toBeNull()
    expect(rows()).toHaveLength(BANK.length)
    expect(storedSoundPack([])).toBe(ALL_SOUND_PACKS)
  })

  it('is on the Factory tab alone', () => {
    show({ madeSamples: [] })
    expect(screen.getByTestId('sound-packs')).toBeTruthy()
    fireEvent.click(screen.getByTestId('browser-tab-made'))
    expect(screen.queryByTestId('sound-packs')).toBeNull()
    fireEvent.click(screen.getByTestId('browser-tab-library'))
    expect(screen.queryByTestId('sound-packs')).toBeNull()
  })

  it('says the packs are being fetched until their sounds are here, asks for them, and offers to ask again after a failure', async () => {
    const waiting = show({ factorySamples: BANK })
    expect(waiting.props.onFetchSoundPacks).toHaveBeenCalledTimes(1)
    expect(screen.getByTestId('sound-packs-waiting').textContent).toBe('Fetching the packs…')
    // The bank is listed meanwhile; inside a pack there is nothing yet, and the list says so.
    expect(rows()).toHaveLength(BANK.length)
    // The search counts what is here: every pack's list is the bank alone.
    expect((screen.getByTestId('sample-filter') as HTMLInputElement).placeholder).toBe(`Search ${BANK.length} samples`)
    expect(findInfo(bar(), document.body)?.entry.text).toContain(`They have not arrived yet, so the list holds the ${BANK.length} of the factory bank; with them it holds ${EVERY.length}.`)
    choose(ATTIC.id)
    expect(rows()).toHaveLength(0)
    expect(screen.getByTestId('sample-keys').textContent).toContain('Not here yet.')
    expect(findInfo(bar(), document.body)?.entry.text).toContain(`The list will hold the ${ATTIC.sounds} sounds of ${ATTIC.name} once the packs have arrived: `)
    expect(undescribedControls(waiting.container)).toEqual([])
    // With the bank alone nothing is waited for.
    choose(BANK_ONLY)
    expect(screen.queryByTestId('sound-packs-waiting')).toBeNull()
    // They arrive: the page hands the list their sounds.
    choose(ATTIC.id)
    waiting.rerender(<SampleBrowser {...propsOf()} />)
    expect(screen.queryByTestId('sound-packs-waiting')).toBeNull()
    expect(rows()).toHaveLength(ATTIC.sounds)
    expect(findInfo(bar(), document.body)?.entry.text).toContain(`The list holds the ${ATTIC.sounds} sounds of ${ATTIC.name}: `)
    waiting.unmount()

    const fetch = vi.fn(() => Promise.reject(new Error('offline')))
    const failed = show({ factorySamples: BANK, onFetchSoundPacks: fetch })
    const retry = await screen.findByTestId('sound-packs-retry')
    expect(retry.textContent).toBe('The packs did not arrive. Press to fetch them again.')
    // After a fetch that failed the field still says what is to come, and not that it is here.
    expect(findInfo(bar(), document.body)?.entry.text).toContain(`The list will hold the ${ATTIC.sounds} sounds of ${ATTIC.name} once the packs have arrived`)
    // The words say what a press does, so they are not cut to one row: in a narrow pane they take a second.
    expect(retry.querySelector('.truncate')).toBeNull()
    expect(retry.className).toBe('al-head__retry')
    expect(undescribedControls(failed.container)).toEqual([])
    // Offline, a press is what there is to try: it asks again, and the line stays one to press.
    const online = vi.spyOn(navigator, 'onLine', 'get').mockReturnValue(false)
    fireEvent.click(retry)
    expect(fetch).toHaveBeenCalledTimes(2)
    expect((await screen.findByTestId('sound-packs-retry')).textContent).toBe('The packs did not arrive. Press to fetch them again.')
    expect(screen.queryByTestId('sound-packs-reload')).toBeNull()
    // Online, a press that fails too is a browser that does not ask twice for a file that failed: the line
    // says what does fetch them, and offers no press that does nothing.
    online.mockReturnValue(true)
    fireEvent.click(screen.getByTestId('sound-packs-retry'))
    expect(fetch).toHaveBeenCalledTimes(3)
    expect((await screen.findByTestId('sound-packs-reload')).textContent).toBe('The packs did not arrive. Reload the page to fetch them.')
    expect(screen.queryByTestId('sound-packs-retry')).toBeNull()
    expect(undescribedControls(failed.container)).toEqual([])
    online.mockRestore()
  })

  it('ends a pack and its count in dots where the field is too narrow for them', () => {
    show()
    // Cut plainly at the field's edge, "· 100" read "· 10" in a phone's drawer.
    expect(bar().classList.contains('lm-dropdown')).toBe(true)
  })

  it('does not ask for the packs again once their sounds are listed', () => {
    const { props } = show()
    expect(props.onFetchSoundPacks).not.toHaveBeenCalled()
  })
})

describe('the foot of the list', () => {
  it('says what a click does until there is a brush, or a sound that is heard', () => {
    const hint = () => screen.queryByTestId('sample-footer-hint')?.textContent
    const { props, rerender, container } = show({ previewMode: true })
    expect(hint()).toBe('A click plays it. Then paint it on the field.')
    expect(undescribedControls(container)).toEqual([])
    rerender(<SampleBrowser {...props} previewMode={false} />)
    expect(hint()).toBe('A click picks it. Then paint it on the field.')
    rerender(<SampleBrowser {...props} playingSampleId={BANK[0].id} />)
    expect(hint()).toBeUndefined()
    rerender(<SampleBrowser {...props} brushSampleId={BANK[0].id} />)
    expect(hint()).toBeUndefined()
    expect(screen.getByTestId('sample-footer').textContent).toContain(BANK[0].name)
    rerender(<SampleBrowser {...props} />)
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'no such sound' } })
    expect(hint()).toBeUndefined()
  })
})

describe('a sound that is on the field', () => {
  it('has a short stroke in its colour before its name, and says what that is', () => {
    const [painted, other] = BANK
    show({ factorySamples: BANK, brushColours: new Map([[painted.id, 3], [other.id, 4]]), inPiece: new Set([painted.id]) })
    const row = (item: FactorySampleItem) => rows().find((one) => one.textContent!.includes(item.name))!
    const says = (item: FactorySampleItem) => row(item).getAttribute('data-lm-info')
    expect(row(painted).hasAttribute('data-painted')).toBe(true)
    expect(row(painted).querySelector('.al-row__dot')).not.toBeNull()
    expect(says(painted)).toContain('the short stroke before its name is in the colour of its strokes there')
    expect(row(other).hasAttribute('data-painted')).toBe(false)
    expect(row(other).querySelector('.al-row__dot')).toBeNull()
    expect(says(other)).not.toContain('short stroke')
  })
})

describe('a pack’s sounds in the list', () => {
  it('are found by the name of their pack, and the foot says which pack the brush is from', () => {
    const picked = OF_ATTIC[1]
    show({ brushSampleId: picked.id })
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'attic' } })
    expect(names()).toEqual(OF_ATTIC.map((item) => item.name))
    const foot = screen.getByTestId('sample-footer')
    expect(foot.textContent).toContain(picked.name)
    expect(foot.textContent).toContain(ATTIC.name)
    // Inside the pack every row is from it: the foot need not say so.
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: '' } })
    choose(ATTIC.id)
    expect(screen.getByTestId('sample-footer').textContent).not.toContain(ATTIC.name)
  })

  it('are counted whole and drawn a part at a time: the first rows, and more on a press', () => {
    const { container } = show()
    expect(screen.getByTestId('sample-filter').getAttribute('placeholder')).toBe(`Search ${EVERY.length} samples`)
    expect(rows()).toHaveLength(ROWS_AT_A_TIME)
    const rest = screen.getByTestId('sample-rest')
    expect(rest.textContent).toContain(`${EVERY.length - ROWS_AT_A_TIME} more below`)
    expect(undescribedControls(container)).toEqual([])
    // The kinds the drawn rows have not reached wait with them: no header stands over nothing.
    const groups = () => screen.getAllByTestId('sample-group').map((header) => header.closest('section')!.dataset.group)
    expect(groups()).toEqual(['drone'])
    fireEvent.click(rest)
    expect(rows()).toHaveLength(ROWS_AT_A_TIME * 2)
    expect(groups()).toEqual(['drone', 'pad'])
    fireEvent.click(screen.getByTestId('sample-rest'))
    expect(rows()).toHaveLength(EVERY.length)
    expect(screen.queryByTestId('sample-rest')).toBeNull()
    expect(groups()).toEqual(['drone', 'pad', 'texture', 'oneshot', 'melodic'])
  })

  it('start from the first rows again when the search or the pack changes', () => {
    show()
    fireEvent.click(screen.getByTestId('sample-rest'))
    expect(rows()).toHaveLength(ROWS_AT_A_TIME * 2)
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'quay' } })
    // A search is one list, best match first, and every row of it is a new one: fewer are drawn at first.
    expect(count()).toBe(`${HARBOUR.sounds} of ${EVERY.length}`)
    expect(rows()).toHaveLength(ROWS_FOUND_AT_FIRST)
    expect(screen.getByTestId('sample-rest').textContent).toContain(`${HARBOUR.sounds - ROWS_FOUND_AT_FIRST} more below`)
    // A press on the last row draws a whole lot more, as at rest.
    fireEvent.click(screen.getByTestId('sample-rest'))
    expect(rows()).toHaveLength(ROWS_FOUND_AT_FIRST + ROWS_AT_A_TIME)
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: '' } })
    expect(rows()).toHaveLength(ROWS_AT_A_TIME)
    choose(HARBOUR.id)
    expect(rows()).toHaveLength(ROWS_AT_A_TIME)
  })

  it('walk with the arrow keys over the rows that are drawn', () => {
    const { props } = show({ brushSampleId: null })
    choose(ATTIC.id)
    fireEvent.keyDown(screen.getByTestId('sample-keys'), { key: 'ArrowDown' })
    expect(props.onPickBrush).toHaveBeenLastCalledWith(OF_ATTIC[0])
  })
})

/** The pane with the brush kept as the page keeps it: a pick makes the row the brush. */
function Painting(props: Props) {
  const [brush, setBrush] = useState(props.brushSampleId)
  return <SampleBrowser {...props} brushSampleId={brush} onPickBrush={(sample) => { props.onPickBrush(sample); setBrush(sample.id) }} />
}

/** Draws that pane and notes each row the list asks the browser to bring into view. */
function painting(overrides: Partial<Props> = {}) {
  const shown: (string | undefined)[] = []
  const before = Element.prototype.scrollIntoView
  Element.prototype.scrollIntoView = function (this: HTMLElement) {
    shown.push(this.dataset.rowKey)
  }
  const props = propsOf(overrides)
  render(<Painting {...props} />)
  return { props, shown, restore: () => { Element.prototype.scrollIntoView = before } }
}

describe('a list that was scrolled', () => {
  it('goes back to its top when the search, the tab, the kind or the chip changes what it shows', () => {
    show()
    const list = screen.getByTestId('sample-keys')
    const scrolled = () => {
      list.scrollTop = 4575
      expect(list.scrollTop).toBe(4575)
    }
    scrolled()
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'quay' } })
    expect(list.scrollTop).toBe(0)
    scrolled()
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: '' } })
    expect(list.scrollTop).toBe(0)
    scrolled()
    fireEvent.click(screen.getByTestId('sample-kind-pad'))
    expect(list.scrollTop).toBe(0)
    fireEvent.click(screen.getByTestId('sample-kind-pad'))
    // Another tab is another list, and so is the one come back to.
    scrolled()
    fireEvent.click(screen.getByTestId('browser-tab-library'))
    expect(screen.getByTestId('sample-keys').scrollTop).toBe(0)
    screen.getByTestId('sample-keys').scrollTop = 4575
    fireEvent.click(screen.getByTestId('browser-tab-factory'))
    expect(screen.getByTestId('sample-keys')).toBe(list)
    expect(list.scrollTop).toBe(0)
    // A star alone changes no list: it stays where it was scrolled to.
    scrolled()
    fireEvent.click(within(rows()[0]).getByTestId('sample-star'))
    expect(list.scrollTop).toBe(4575)
    fireEvent.click(screen.getByTestId('sample-scope-starred'))
    expect(list.scrollTop).toBe(0)
  })

  it('shows the best match when Return in the search makes it the brush', () => {
    // The brush is a match too, but far down among them, where no row is drawn yet.
    const { props, shown, restore } = painting({ brushSampleId: OF_HARBOUR[300].id })
    try {
      const search = screen.getByTestId('sample-filter')
      fireEvent.change(search, { target: { value: 'quay' } })
      expect(rows()).toHaveLength(ROWS_FOUND_AT_FIRST)
      fireEvent.keyDown(search, { key: 'Enter' })
      expect(document.activeElement).toBe(screen.getByTestId('sample-keys'))
      expect(props.onPickBrush).toHaveBeenCalledExactlyOnceWith(OF_HARBOUR[0])
      expect(shown).toEqual([String(OF_HARBOUR[0].id)])
    } finally {
      restore()
    }
  })

  it('shows the brush when Return in the search finds it among the matches and picks nothing', () => {
    // Among the matches that are drawn, though not in the first view of them.
    const at = ROWS_FOUND_AT_FIRST - 20
    const { props, shown, restore } = painting({ brushSampleId: OF_HARBOUR[at].id })
    try {
      const search = screen.getByTestId('sample-filter')
      fireEvent.change(search, { target: { value: 'quay' } })
      fireEvent.keyDown(search, { key: 'Enter' })
      expect(props.onPickBrush).not.toHaveBeenCalled()
      expect(shown).toEqual([String(OF_HARBOUR[at].id)])
    } finally {
      restore()
    }
  })
})

describe('the page keys in a list drawn a part at a time', () => {
  it('End draws the rows that waited and makes the last one there is the brush, in sight', () => {
    const { props, shown, restore } = painting()
    try {
      const list = screen.getByTestId('sample-keys')
      expect(rows()).toHaveLength(ROWS_AT_A_TIME)
      expect(fireEvent.keyDown(list, { key: 'End' })).toBe(false)
      expect(rows()).toHaveLength(EVERY.length)
      expect(screen.queryByTestId('sample-rest')).toBeNull()
      // The kinds stand in the order the list first names them: the last row is the bank's one melodic sound.
      const last = BANK[4]
      expect(rows()[EVERY.length - 1].getAttribute('aria-current')).toBe('true')
      expect(props.onPickBrush).toHaveBeenCalledExactlyOnceWith(last)
      expect(shown).toEqual([String(last.id)])
    } finally {
      restore()
    }
  })

  it('End passes over a folded kind, and in a search goes to the last match', () => {
    const { props, restore } = painting({ factorySamples: [...BANK, ...OF_ATTIC], soundPacks: [ATTIC] })
    try {
      const list = screen.getByTestId('sample-keys')
      const heads = screen.getAllByTestId('sample-group')
      fireEvent.click(heads[heads.length - 1])
      fireEvent.keyDown(list, { key: 'End' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(BANK[3])
    } finally {
      restore()
      cleanup()
    }
    const found = painting()
    try {
      fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'quay' } })
      fireEvent.keyDown(screen.getByTestId('sample-keys'), { key: 'End' })
      expect(rows()).toHaveLength(HARBOUR.sounds)
      expect(found.props.onPickBrush).toHaveBeenLastCalledWith(OF_HARBOUR[HARBOUR.sounds - 1])
    } finally {
      found.restore()
    }
  })

  it('Page Down, Page Up and Home make the row they land on the brush, heard while Preview is on, and stay off the page', () => {
    const page = vi.fn()
    window.addEventListener('keydown', page)
    const { props, restore } = painting({ previewMode: true })
    try {
      const list = screen.getByTestId('sample-keys')
      const drones = EVERY.filter((sample) => sample.kind === 'drone')
      fireEvent.keyDown(list, { key: 'ArrowDown' })
      fireEvent.keyDown(list, { key: 'PageDown' })
      fireEvent.keyDown(list, { key: 'PageDown' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[20])
      expect(props.onPlay).toHaveBeenLastCalledWith(drones[20])
      fireEvent.keyDown(list, { key: 'PageUp' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[10])
      expect(fireEvent.keyDown(list, { key: 'Home' })).toBe(false)
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[0])
      expect(props.onPlay).toHaveBeenCalledTimes(5)
      expect(page).not.toHaveBeenCalled()
    } finally {
      restore()
      window.removeEventListener('keydown', page)
    }
  })

  it('Page Down within a page of the foot of what is drawn has the next lot drawn, so the next page goes on', () => {
    const { props, restore } = painting()
    try {
      const list = screen.getByTestId('sample-keys')
      const drones = EVERY.filter((sample) => sample.kind === 'drone')
      // With no brush, Up starts at the foot of what is drawn.
      fireEvent.keyDown(list, { key: 'ArrowUp' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[ROWS_AT_A_TIME - 1])
      fireEvent.keyDown(list, { key: 'PageUp' })
      fireEvent.keyDown(list, { key: 'PageUp' })
      for (let step = 0; step < 3; step++) fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[ROWS_AT_A_TIME - 18])
      // Going up, and down again more than a page from the foot, asks for nothing more.
      expect(rows()).toHaveLength(ROWS_AT_A_TIME)
      // A page on is still among the rows that are drawn, but within a page of their foot: the key itself
      // has the next lot drawn, and waits on no word from the view.
      fireEvent.keyDown(list, { key: 'PageDown' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[ROWS_AT_A_TIME - 8])
      expect(rows()).toHaveLength(ROWS_AT_A_TIME * 2)
      // So the next page goes on past where the first lot ended.
      fireEvent.keyDown(list, { key: 'PageDown' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[ROWS_AT_A_TIME + 2])
    } finally {
      restore()
    }
  })

  it('Page Down from the foot of a short kind stays on its last row', () => {
    const { props, restore } = painting({ factorySamples: [...BANK, ...OF_ATTIC], soundPacks: [ATTIC] })
    try {
      const list = screen.getByTestId('sample-keys')
      fireEvent.keyDown(list, { key: 'End' })
      const last = props.onPickBrush.mock.lastCall?.[0]
      const calls = props.onPickBrush.mock.calls.length
      // All of it is drawn and nothing waits: a page further picks nothing again and draws nothing.
      fireEvent.keyDown(list, { key: 'PageDown' })
      fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(props.onPickBrush.mock.calls).toHaveLength(calls)
      expect(props.onPickBrush.mock.lastCall?.[0]).toBe(last)
      expect(rows()).toHaveLength(BANK.length + OF_ATTIC.length)
    } finally {
      restore()
    }
  })

  it('Down walks on past the last row that is drawn, with no word from the view that its end is near', () => {
    const { props, restore } = painting()
    try {
      const list = screen.getByTestId('sample-keys')
      const drones = EVERY.filter((sample) => sample.kind === 'drone')
      expect(rows()).toHaveLength(ROWS_AT_A_TIME)
      // The first press lands on the first row; nothing here ever says the end of what is drawn is in view.
      for (let step = 0; step < ROWS_AT_A_TIME + 5; step++) fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(props.onPickBrush).toHaveBeenLastCalledWith(drones[ROWS_AT_A_TIME + 4])
      expect(props.onPickBrush).toHaveBeenCalledTimes(ROWS_AT_A_TIME + 5)
      // Up asks for nothing more: what is drawn is what was needed.
      const drawn = rows().length
      fireEvent.keyDown(list, { key: 'ArrowUp' })
      expect(rows()).toHaveLength(drawn)
    } finally {
      restore()
    }
  })
})

describe('a factory row', () => {
  it('is drawn again when what it shows changes: playing, the brush, its star', () => {
    const view = show({ factorySamples: OF_ATTIC, soundPacks: [ATTIC] })
    const row = () => rows()[0]
    expect(within(row()).getByTestId('sample-play').getAttribute('aria-label')).toBe('Play')
    view.rerender(<SampleBrowser {...propsOf({ factorySamples: OF_ATTIC, soundPacks: [ATTIC], playingSampleId: OF_ATTIC[0].id })} />)
    expect(within(row()).getByTestId('sample-play').getAttribute('aria-label')).toBe('Stop')
    view.rerender(<SampleBrowser {...propsOf({ factorySamples: OF_ATTIC, soundPacks: [ATTIC], brushSampleId: OF_ATTIC[0].id })} />)
    expect(row().getAttribute('aria-current')).toBe('true')
    expect(rows()[1].getAttribute('aria-current')).toBeNull()
    fireEvent.click(within(rows()[1]).getByTestId('sample-star'))
    expect(within(rows()[1]).getByTestId('sample-star').getAttribute('aria-pressed')).toBe('true')
  })

  it('acts on the pane as it is now, though the row itself was not drawn again', () => {
    const before = propsOf({ factorySamples: OF_ATTIC, soundPacks: [ATTIC] })
    const view = render(<SampleBrowser {...before} />)
    // The page hands the pane new functions with every draw of its own; nothing a row shows has changed.
    const after = propsOf({ factorySamples: OF_ATTIC, soundPacks: [ATTIC] })
    view.rerender(<SampleBrowser {...after} />)
    fireEvent.click(within(rows()[2]).getByTestId('sample-play'))
    expect(after.onPlay).toHaveBeenCalledWith(OF_ATTIC[2])
    expect(before.onPlay).not.toHaveBeenCalled()
    fireEvent.click(rows()[3])
    expect(after.onPickBrush).toHaveBeenCalledWith(OF_ATTIC[3])
    expect(before.onPickBrush).not.toHaveBeenCalled()
  })
})

describe('inSoundPack', () => {
  it('leaves every sound, the ones of no pack, or the ones of one pack', () => {
    const packOf = (item: FactorySampleItem) => item.pack
    expect(inSoundPack(EVERY, ALL_SOUND_PACKS, packOf)).toBe(EVERY)
    expect(inSoundPack(EVERY, BANK_ONLY, packOf)).toEqual(BANK)
    expect(inSoundPack(EVERY, ATTIC.id, packOf)).toEqual(OF_ATTIC)
    expect(inSoundPack(EVERY, 'no-such-pack', packOf)).toEqual([])
  })
})
