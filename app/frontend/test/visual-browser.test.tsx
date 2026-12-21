// @vitest-environment jsdom
//
// The browser's Visuals tab (`pages/live/visual-browser.tsx`): the picture at its top with what it shows, Full and
// Screen over it, then In piece, the visuals the piece has with their knobs, or Styles, every style and bend there is. A
// picked row of Styles is tried, Add puts it in the piece, and a row of either list is carried to the timeline.
//
// The tab is drawn on a small page of its own that keeps the visuals in a store as the arrangement does, and what
// is selected, tried and shown as the live page does.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page, and `entrypoints/` files are
// Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { useMemo, useState, useSyncExternalStore } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { emptyPerformSet, type Device } from '@kieranklaassen/live-mix'
import {
  addVisual,
  emptyVisualSet,
  layPedal,
  linkVisual,
  loadPresetWords,
  loadVisualPresets,
  PEDAL_FIRST_SIZE,
  PEDAL_MOST_TURN,
  STYLE_KNOBS,
  VISUAL_BENDS,
  VISUAL_GROUPS,
  VISUAL_MAX,
  VISUAL_PALETTES,
  VISUAL_PEDALS_MAX,
  VISUAL_SOURCES,
  VISUAL_STYLES,
  VisualDesk,
  type VisualSet,
  type VisualLook,
  visualsFromJson,
  visualStyle,
} from '@kieranklaassen/live-mix/visuals'

import { BEHIND_FIRST, type BehindSettings } from '@/pages/live/visual-behind'
import { VisualLive } from '@/pages/live/visual-live'
import { styleStill } from '@/pages/live/visual-stills'
import { MadeLibrary } from '@/pages/live/made-library'
import { PerformRig, soundTrack } from '@/pages/live/perform'
import { performPicture, pictureWords } from '@/pages/live/perform-picture'
import VisualBrowser, { followInfo, visualWhere } from '@/pages/live/visual-browser'
import { VISUAL_DRAG_MIME, type VisualDragPayload } from '@/pages/live/visual-drag'
import { pickPrefs } from '@/pages/live/pick-prefs'
import { useVisualLooks } from '@/pages/live/use-visual-looks'
import { laidPedals, type PedalDevice } from '@/pages/live/visual-pedals'
import { PEDALS_FULL_NOTE, VISUALS_FULL_NOTE, visualEdits, type TriedVisual, type VisualsControl, type VisualsStore } from '@/pages/live/visuals-control'

import { undescribedControls } from './info-coverage'
import { drawn, handSets, sliderPart } from './pro-hand'


afterEach(cleanup)

const NO_EFFECTS: readonly PedalDevice[] = []

/** An effect of the piece as the tab lists it: the tab draws no plate, so nothing of the effect itself is read. */
function effectOf(id: string, name: string, where = 'Master', index = 0): PedalDevice {
  return { id, device: {} as Device, channel: 'master', sampleId: null, index, source: null, name, where }
}

/** The visuals as the arrangement keeps them, with what was written and every gesture that was opened and closed. */
interface TestStore extends VisualsStore {
  visuals: VisualSet
  labels: string[]
  gestures: string[]
  subscribe(listener: () => void): () => void
}

function createStore(visuals: VisualSet): TestStore {
  const listeners = new Set<() => void>()
  const store: TestStore = {
    visuals,
    labels: [],
    gestures: [],
    setVisuals(set, label) {
      store.visuals = set
      store.labels.push(label)
      for (const listener of listeners) listener()
    },
    beginGesture: () => void store.gestures.push('begin'),
    endGesture: () => void store.gestures.push('end'),
    subscribe(listener) {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
  }
  return store
}

/** What the page keeps beside the visuals, as it stands after the last draw, and its own way to select. */
interface Kept {
  selectedId: string | null
  tried: TriedVisual | null
  sectionShown: boolean
  full: boolean
  screen: boolean
  syncShown: boolean
  perform: boolean
  behind: BehindSettings
  tiles: boolean
  pickedPedal: string | null
  select(id: string | null): void
  pickPedal(device: string | null): void
}

interface HarnessProps {
  store: TestStore
  kept: { now: Kept }
  /** What each stroke is called; a stroke that is not named here is gone. */
  strokes?: Record<string, string>
  selectedStrokeId?: string | null
  beatsPerBar?: number
  drawn?: boolean
  selectedId?: string | null
  tried?: TriedVisual | null
  /** Another tab is shown in its place. */
  away?: boolean
  /** The browser lets no window open. */
  windowsRefused?: boolean
  /** The effects the piece has, as far as the tab lists them. */
  effects?: readonly PedalDevice[]
  /** The styles as rows; as tiles unless it is said. */
  rows?: boolean
  /** What the performance is doing to the picture now, in a sentence; none while it does nothing. */
  performSays?: string | null
  onDragChange?: (dragged: VisualDragPayload | null) => void
  /** What the browser keeps of what was made. */
  made?: MadeLibrary
}

const NOTHING_MADE = new MadeLibrary(null)

/** What the music does, for the meters: silence, and no stroke sounding. */
const SILENCE = new VisualLive(
  () => new VisualDesk(() => ({ set: emptyVisualSet(), playheadSec: 0, pieceSec: 16, beatSec: 0.5, playing: false, strokes: [], heard: null, energy: 0.5, space: 0.5, tone: 0.5, input: 0 })).sample(VISUAL_STYLES[0].id, 0, 0).signals,
  () => ({ beat: 0, strokeLevel: () => 0 }),
)

/** The tab on a page that keeps what the live page keeps, and draws again whenever the visuals change. */
function Harness({ store, kept, strokes = {}, selectedStrokeId = null, beatsPerBar = 4, drawn = true, selectedId: selectedAtFirst = null, tried: triedAtFirst = null, away = false, windowsRefused = false, effects = NO_EFFECTS, rows = false, performSays = null, onDragChange, made = NOTHING_MADE }: HarnessProps) {
  const set = useSyncExternalStore(store.subscribe, () => store.visuals)
  const [selectedId, select] = useState<string | null>(selectedAtFirst)
  const [tried, setTried] = useState<TriedVisual | null>(triedAtFirst)
  const [sectionShown, setSectionShown] = useState(false)
  const [full, setFull] = useState(false)
  // The window for the picture, as far as the tab knows of it: open or not.
  const [screenOpen, setScreenOpen] = useState(false)
  const [screenRefused, setScreenRefused] = useState(false)
  const [syncShown, setSyncShown] = useState(false)
  // On until it is switched off, as the page keeps it.
  const [perform, setPerform] = useState(true)
  const [behind, setBehindNow] = useState<BehindSettings>({ on: true, stays: false, strength: BEHIND_FIRST })
  const [tiles, setTiles] = useState(!rows)
  const [pickedPedal, pickPedal] = useState<string | null>(null)
  const edits = useMemo(() => visualEdits(store), [store])
  const looks = useVisualLooks(made)
  const control: VisualsControl = {
    ...edits,
    set,
    selectedId,
    select,
    tried,
    setTried,
    sectionShown,
    setSectionShown,
    full,
    setFull,
    screen: screenOpen,
    screenRefused,
    openScreen: () => {
      setScreenRefused(windowsRefused)
      setScreenOpen(!windowsRefused)
      return !windowsRefused
    },
    closeScreen: () => setScreenOpen(false),
    syncShown,
    setSyncShown,
    perform,
    setPerform,
    // The page has a sentence only while the link is on.
    performSays: perform ? performSays : null,
    behind,
    setBehind: (next) => setBehindNow((was) => ({ ...was, ...next })),
    tiles,
    setTiles,
    live: SILENCE,
    drawn,
    effects,
    laid: laidPedals(set, effects),
    pickedPedal,
    pickPedal,
  }
  kept.now = { selectedId, tried, sectionShown, full, screen: screenOpen, syncShown, perform, behind, tiles, pickedPedal, select, pickPedal }
  if (away) return null
  return (
    <VisualBrowser
      control={control}
      looks={looks}
      picture={<div data-testid="picture" />}
      sync={<div data-testid="sync-strip" />}
      strokeName={(id) => strokes[id] ?? null}
      selectedStrokeId={selectedStrokeId}
      beatsPerBar={beatsPerBar}
      onDragChange={onDragChange}
    />
  )
}

function draw(visuals: VisualSet = emptyVisualSet(), props: Omit<HarnessProps, 'store' | 'kept'> = {}) {
  const store = createStore(visuals)
  const kept = { now: null as unknown as Kept }
  const onDragChange = vi.fn<(dragged: VisualDragPayload | null) => void>()
  const view = render(<Harness store={store} kept={kept} onDragChange={onDragChange} {...props} />)
  return { ...view, store, kept, onDragChange }
}

/** A piece's visuals, made as the page makes them: each of a kind, then put where it is asked to be. */
function pieceOf(...visuals: { kind: string; variation?: 0 | 1; stroke?: string; lane?: number; beat?: number; beats?: number | null }[]): VisualSet {
  let set = emptyVisualSet()
  for (const { kind, variation = 0, stroke, ...place } of visuals) {
    const edit = addVisual(set, kind, place, variation)
    set = stroke === undefined ? edit.set : linkVisual(edit.set, edit.visual!.id, stroke)
  }
  return set
}

const part = (id: 'piece' | 'styles' | 'pedals') => screen.getByTestId(`visual-part-${id}`)
const partShown = () => screen.getByTestId('visual-browser').getAttribute('data-part')
const styleRows = () => screen.queryAllByTestId('visual-style-row')
const styleRow = (id: string) => styleRows().find((row) => row.getAttribute('data-row-key') === id)!
const pieceRows = () => screen.queryAllByTestId('visual-row')
const follows = (knob: string) => screen.getByTestId(`visual-follows-${knob}`) as HTMLSelectElement
const optionsOf = (select: HTMLSelectElement) => [...select.options].map((option) => option.textContent)
/** What the style that is shown can be drawn in, as the strip has it. */
const presetTiles = () => screen.queryAllByTestId('visual-preset-tile')
const presetTile = (choice: string) => presetTiles().find((tile) => tile.getAttribute('data-choice') === choice)!
/** The choice that is on. */
const chosen = () => presetTiles().find((tile) => tile.getAttribute('aria-pressed') === 'true')?.getAttribute('data-choice')
const choices = () => presetTiles().map((tile) => tile.getAttribute('data-choice'))
/** What leads the groups of the strip: the person's own looks, and those just made. */
const leads = () => [...screen.getByTestId('visual-presets').querySelectorAll('.al-strip-lead')].map((lead) => lead.textContent)
const infoOf = (element: Element) => resolveInfo(element)

/** A drag's own data, as far as a row writes it. */
function carry() {
  const carried = new Map<string, string>()
  const dataTransfer = { setData: (type: string, value: string) => carried.set(type, value), effectAllowed: '' }
  return { dataTransfer, payload: () => JSON.parse(carried.get(VISUAL_DRAG_MIME)!) as VisualDragPayload, plain: () => carried.get('text/plain') }
}

/** Every control has its own entry, and every entry fits the box of the info view. */
function expectDescribed(container: Element) {
  expect(undescribedControls(container)).toEqual([])
  for (const element of container.querySelectorAll('[data-lm-info]')) {
    const text = element.getAttribute('data-lm-info')!
    expect(text.length, text).toBeLessThanOrEqual(300)
  }
}

describe('the Visuals tab', () => {
  it('gives the picture its place at the top, a box of sixteen to nine, and says what it shows', () => {
    draw()
    const box = screen.getByTestId('visual-picture-box')
    expect(within(box).getByTestId('picture')).toBeTruthy()
    expect(box.classList.contains('al-vpicture')).toBe(true)
    expect(screen.getByTestId('visual-shows').textContent).toBe('Piece')
  })

  it('starts on Styles for a piece with no visuals and on In piece for one that has some', () => {
    draw()
    expect(partShown()).toBe('styles')
    expect(part('styles').getAttribute('aria-selected')).toBe('true')
    expect(part('piece').getAttribute('aria-selected')).toBe('false')
    cleanup()

    draw(pieceOf({ kind: 'dot-screen' }))
    expect(partShown()).toBe('piece')
    expect(part('piece').getAttribute('aria-selected')).toBe('true')
    expect(pieceRows()).toHaveLength(1)
  })

  it('opens the picture in a window of its own, and says that it shows there', () => {
    const { kept } = draw()
    const cell = screen.getByTestId('visual-screen')
    expect(cell.getAttribute('aria-label')).toBe('Screen')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(infoOf(cell)?.title).toBe('Screen')
    expect(infoOf(cell)?.text).toContain('a second screen')

    fireEvent.click(cell)
    expect(kept.now.screen).toBe(true)
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(infoOf(cell)?.text).toContain('brings that window forward')
    // A press on it while the window is open asks for the window again, and never closes it.
    fireEvent.click(cell)
    expect(kept.now.screen).toBe(true)
  })

  it('says so where the browser lets no window open', () => {
    const { kept } = draw(emptyVisualSet(), { windowsRefused: true })
    const cell = screen.getByTestId('visual-screen')
    expect(infoOf(cell)?.text).not.toContain('did not let a window open')
    fireEvent.click(cell)
    expect(kept.now.screen).toBe(false)
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(infoOf(cell)?.text).toMatch(/^The browser did not let a window open here\. Opens the picture/)
  })

  it('turns Full and Section on and off', () => {
    const { kept } = draw()
    const full = screen.getByTestId('visual-full')
    const section = screen.getByTestId('visual-section')
    expect(full.getAttribute('aria-pressed')).toBe('false')
    expect(section.getAttribute('aria-pressed')).toBe('false')

    fireEvent.click(full)
    expect(kept.now.full).toBe(true)
    expect(full.getAttribute('aria-pressed')).toBe('true')
    expect(infoOf(full)?.text).toContain('Escape or a click on the picture brings the page back')
    fireEvent.click(full)
    expect(kept.now.full).toBe(false)

    fireEvent.click(section)
    expect(kept.now.sectionShown).toBe(true)
    expect(section.getAttribute('aria-pressed')).toBe('true')
    expect(infoOf(section)?.text).toContain('under the ruler')
    fireEvent.click(section)
    expect(kept.now.sectionShown).toBe(false)
  })

  it('turns Sync on and off, and shows what it measures under the picture while it is on', () => {
    const { kept, container } = draw()
    const sync = screen.getByTestId('visual-sync')
    expect(sync.getAttribute('aria-pressed')).toBe('false')
    expect(screen.queryByTestId('sync-strip')).toBeNull()
    expect(infoOf(sync)?.text).toContain('It is off now.')

    fireEvent.click(sync)
    expect(kept.now.syncShown).toBe(true)
    expect(sync.getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('sync-strip')).toBeTruthy()
    expect(infoOf(sync)?.text).toContain('how far the picture is behind the sound')
    expect(infoOf(sync)?.text).toContain('a press puts it away')
    expectDescribed(container)

    fireEvent.click(sync)
    expect(kept.now.syncShown).toBe(false)
    expect(screen.queryByTestId('sync-strip')).toBeNull()
  })

  it('has the picture follow the performance until Follow is switched off', () => {
    const { kept, container } = draw()
    const follow = screen.getByTestId('visual-perform')
    expect(follow.textContent).toBe('Follow')
    expect(follow.getAttribute('aria-pressed')).toBe('true')
    expect(infoOf(follow)?.title).toBe('Follow')
    expect(infoOf(follow)?.text).toContain('The picture follows the performance, with nothing to set up')
    expect(infoOf(follow)?.text).toContain('a press draws the picture as its visuals alone make it')
    // Nothing is performed: the dot is there, holding its room, no part of the cell's name, and the cell does not say it is lit.
    expect(follow.querySelector('.al-perform-dot--kept')?.getAttribute('aria-hidden')).toBe('true')
    expect(follow.textContent).toBe('Follow')
    expect(follow.hasAttribute('data-performing')).toBe(false)
    expectDescribed(container)

    fireEvent.click(follow)
    expect(kept.now.perform).toBe(false)
    expect(follow.getAttribute('aria-pressed')).toBe('false')
    expect(infoOf(follow)?.text).toContain('The picture is drawn as its visuals alone make it, whatever is performed.')
    expectDescribed(container)

    fireEvent.click(follow)
    expect(kept.now.perform).toBe(true)
    // The other cells are still there, each with its entry.
    for (const id of ['visual-full', 'visual-screen', 'visual-behind', 'visual-section', 'visual-sync']) expect(infoOf(screen.getByTestId(id))?.text).toBeTruthy()
  })

  it('marks Follow while the performance moves the picture, and says what is moved and the way back', () => {
    const says = 'Now the Energy dial has thinned it to 1 of its 3 visuals. Reset gives the picture back.'
    const { container } = draw(emptyVisualSet(), { performSays: says })
    const follow = screen.getByTestId('visual-perform')
    expect(follow.getAttribute('aria-pressed')).toBe('true')
    // What says the dot is lit is the cell, since the dot itself is drawn either way: the stylesheet shows it on `data-performing` alone.
    expect(follow.hasAttribute('data-performing')).toBe(true)
    expect(follow.textContent).toBe('Follow')
    expect(infoOf(follow)?.text).toBe(`The picture follows the performance, and the dot says it is moved now. ${says}`)
    expectDescribed(container)

    // Switched off, the picture is not moved: the dot is no longer lit, and its room stays so the row does not move.
    fireEvent.click(follow)
    expect(follow.hasAttribute('data-performing')).toBe(false)
    expect(follow.querySelector('.al-perform-dot--kept')).not.toBeNull()
    expect(infoOf(follow)?.text).toContain('whatever is performed')
  })

  it('keeps the entry within the info view’s box with the longest sentence a performance can make', () => {
    // Every cause at once, a scene whose name is cut, the most visuals a piece holds, and both dials at an end.
    const scene = { id: 'long', name: 'A scene with a name as long as they come', rides: { [soundTrack(2)]: 0 }, dials: {} }
    const set = { ...emptyPerformSet(), scenes: [scene] }
    const ladder = [1, 2, 3, 4].map(soundTrack)
    const rig = new PerformRig(set, { bpm: () => 120, seed: () => 1 })
    rig.setPiece(set, ladder)
    const state = { ...rig.snapshot, scene: 'long', rides: { [soundTrack(2)]: 0, [soundTrack(3)]: 0 }, dials: { energy: 0.4, tone: 1, space: 1 } }
    let visuals = emptyVisualSet()
    while (visuals.list.length < VISUAL_MAX) visuals = addVisual(visuals, 'dot-globe').set
    const says = pictureWords(performPicture(state, ladder, visuals, true))!
    expect(says).toContain('the Energy dial, the scene A scene with a name as… and sounds taken out by hand have thinned it to')
    expect(followInfo(true, says).length).toBeLessThanOrEqual(300)
    expect(followInfo(true, null).length).toBeLessThanOrEqual(300)
    expect(followInfo(false, null).length).toBeLessThanOrEqual(300)
  })

  it('says so at its very top where the browser cannot draw the picture', () => {
    const { container } = draw(emptyVisualSet(), { drawn: false })
    const note = screen.getByTestId('visual-not-drawn')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.textContent).toBe(
      'This browser cannot draw the picture (it needs WebGL 2). Visuals can still be added and are kept in the piece.',
    )
    expect(screen.getByTestId('visual-browser').firstElementChild).toBe(note)
    expectDescribed(container)
    cleanup()

    draw()
    expect(screen.queryByTestId('visual-not-drawn')).toBeNull()
  })

  it('keeps the dot on Follow out of sight at rest rather than out of the row', () => {
    // jsdom lays nothing out, so what keeps the cells still is read from the stylesheet itself.
    const here = dirname(fileURLToPath(import.meta.url))
    const css = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
    const from = css.indexOf('/* --- The Visuals row stands still when the dot comes (round twelve) --- */')
    expect(from).toBeGreaterThan(0)
    const round12 = css.slice(from)
    const at = round12.indexOf('\n.al-cell:not([data-performing]) > .al-perform-dot--kept {')
    expect(at).toBeGreaterThan(0)
    // Hidden, not undrawn: a dot that is laid out keeps the room the lit one takes.
    const declarations = round12.slice(at, round12.indexOf('}', at))
    expect(declarations).toContain('visibility: hidden;')
    expect(declarations).not.toContain('display: none')
  })
})

/** The styles and the bends the module has: the list shows a row for each, however many there are. */
const EVERY_KIND = VISUAL_STYLES.length + VISUAL_BENDS.length

describe('Styles', () => {
  it('lists the groups with their styles, then the bends: a row for each', () => {
    const { container } = draw()
    const groups = [...container.querySelectorAll('section[data-group]')]
    expect(groups.map((group) => group.getAttribute('aria-label'))).toEqual([...VISUAL_GROUPS.map((group) => group.name), 'Bends'])
    expect(styleRows()).toHaveLength(EVERY_KIND)
    expect(styleRows().map((row) => row.getAttribute('data-row-key'))).toEqual([
      ...VISUAL_GROUPS.flatMap((group) => VISUAL_STYLES.filter((style) => style.group === group.id).map((style) => style.id)),
      ...VISUAL_BENDS.map((bend) => bend.id),
    ])
    for (const group of groups) {
      const rows = within(group as HTMLElement).getAllByTestId('visual-style-row')
      expect(within(group as HTMLElement).getByTestId('group-count').textContent).toBe(String(rows.length))
    }
    expect(within(groups[VISUAL_GROUPS.length] as HTMLElement).getAllByTestId('visual-style-row').map((row) => row.textContent)).toEqual(
      VISUAL_BENDS.map((bend) => bend.name),
    )
    // Nothing is picked: the foot says what a click does.
    expect(screen.queryByTestId('visual-footer')).toBeNull()
    expect(screen.getByTestId('visual-footer-hint').textContent).toBe('A click shows it alone, a double-click adds it.')
    // Styles with nothing picked.
    expectDescribed(container)
  })

  it('folds a group under its header', () => {
    draw()
    const header = screen.getAllByTestId('visual-group')[VISUAL_GROUPS.length]
    fireEvent.click(header)
    expect(header.getAttribute('aria-expanded')).toBe('false')
    expect(styleRows()).toHaveLength(VISUAL_STYLES.length)
    fireEvent.click(header)
    expect(styleRows()).toHaveLength(EVERY_KIND)
  })

  it('narrows to what a search finds: by name, by a variation, by the group, by what it is', () => {
    const { container } = draw(undefined, { rows: true })
    const field = screen.getByTestId('visual-filter')
    expect(field.getAttribute('aria-label')).toBe('Search visuals')

    fireEvent.change(field, { target: { value: 'trails' } })
    // The bend of that name leads, and the styles with the word in a variation follow.
    expect(styleRows().map((row) => row.getAttribute('data-row-key')).slice(0, 2)).toEqual(['trails', 'star-wheel'])
    expect(screen.getByTestId('visual-count').textContent).toBe(`${styleRows().length} of ${EVERY_KIND}`)
    // A search is one list: no group stands over the rows.
    expect(container.querySelectorAll('section[data-group]')).toHaveLength(0)
    expectDescribed(container)

    // A variation's name finds its style, among the few that have those words, and says in the row which group it is of.
    fireEvent.change(field, { target: { value: 'evening birds' } })
    expect(styleRows()[0].getAttribute('data-row-key')).toBe('flock')
    expect(styleRows().length).toBeLessThan(5)
    expect(styleRows()[0].textContent).toBe('FlockEarth and sky')

    fireEvent.change(field, { target: { value: 'bends' } })
    // The bends by their group, among the styles that say the word.
    expect(styleRows().map((row) => row.getAttribute('data-row-key'))).toEqual(expect.arrayContaining(VISUAL_BENDS.map((bend) => bend.id)))

    // Every word has to be there: a name leads what only says the word.
    fireEvent.change(field, { target: { value: 'dot wall' } })
    expect(styleRows()[0].getAttribute('data-row-key')).toBe('dot-wall')
    expect(styleRows().length).toBeLessThan(EVERY_KIND)

    fireEvent.change(field, { target: { value: 'no such picture' } })
    expect(styleRows()).toHaveLength(0)
    expect(screen.getByText('No “no such picture” in the styles.')).toBeTruthy()
    expect(screen.queryByTestId('visual-footer-hint')).toBeNull()

    // The one thing to do about it: the search is emptied.
    fireEvent.click(screen.getByTestId('empty-list-way'))
    expect((field as HTMLInputElement).value).toBe('')
    expect(styleRows()).toHaveLength(EVERY_KIND)
  })

  it('tries the row that is picked: the picture shows it alone, and the foot says what it is', () => {
    const { container, kept } = draw()
    const style = visualStyle('dot-wall')!
    fireEvent.click(styleRow('dot-wall'))
    expect(kept.now.tried).toEqual({ kind: 'dot-wall', variation: 0 })
    expect(screen.getByTestId('visual-shows').textContent).toBe('Trying: Dot wall')
    expect(styleRow('dot-wall').getAttribute('aria-pressed')).toBe('true')

    const foot = screen.getByTestId('visual-footer')
    expect(screen.queryByTestId('visual-footer-hint')).toBeNull()
    expect(foot.querySelector('.al-list-foot__name')?.textContent).toBe('Dot wall')
    // What moves it is said: what it looks like is seen.
    expect(within(foot).getByText(style.follows)).toBeTruthy()
    expect(presetTile('drawn:0').getAttribute('aria-label')).toBe(style.variations[0])
    expect(presetTile('drawn:1').getAttribute('aria-label')).toBe(style.variations[1])
    // Styles with a style picked.
    expectDescribed(container)

    // A bend is tried too. It has no variations, and follows nothing of its own.
    fireEvent.click(styleRow('mirror'))
    expect(kept.now.tried).toEqual({ kind: 'mirror', variation: 0 })
    expect(screen.getByTestId('visual-shows').textContent).toBe('Trying: Mirror')
    expect(screen.queryByTestId('visual-presets')).toBeNull()
    expectDescribed(container)
  })

  it('tries the other variation from the strip, and starts another row on its first again', () => {
    const { kept } = draw()
    fireEvent.click(styleRow('dot-screen'))
    expect(chosen()).toBe('drawn:0')
    fireEvent.click(presetTile('drawn:1'))
    expect(kept.now.tried).toEqual({ kind: 'dot-screen', variation: 1 })
    expect(chosen()).toBe('drawn:1')
    expect(presetTile('drawn:0').getAttribute('aria-pressed')).toBe('false')

    // The row it is on keeps it under another click; another row is tried in its first.
    fireEvent.click(styleRow('dot-screen'))
    expect(kept.now.tried).toEqual({ kind: 'dot-screen', variation: 1 })
    fireEvent.click(styleRow('dot-wall'))
    expect(kept.now.tried).toEqual({ kind: 'dot-wall', variation: 0 })
  })

  it('ends the try when the tab is left for another', () => {
    const { store, kept, onDragChange, rerender } = draw()
    fireEvent.click(styleRow('dot-screen'))
    expect(kept.now.tried).toEqual({ kind: 'dot-screen', variation: 0 })

    rerender(<Harness store={store} kept={kept} onDragChange={onDragChange} away />)

    expect(kept.now.tried).toBeNull()
  })

  it('adds the picked row for the whole piece, selects it, turns to In piece and ends the try', () => {
    const { store, kept } = draw()
    fireEvent.click(styleRow('dot-screen'))
    fireEvent.click(presetTile('drawn:1'))
    fireEvent.click(screen.getByTestId('visual-add'))

    expect(store.visuals.list).toHaveLength(1)
    const [made] = store.visuals.list
    expect(made).toMatchObject({ kind: 'dot-screen', variation: 1, stroke: null, beat: 0, beats: null })
    expect(store.labels).toEqual(['Add Dot screen b'])
    expect(kept.now.selectedId).toBe(made.id)
    expect(kept.now.tried).toBeNull()
    expect(partShown()).toBe('piece')
    expect(screen.getByTestId('visual-shows').textContent).toBe('Piece')
    expect(pieceRows()).toHaveLength(1)
    expect(pieceRows()[0].getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('visual-knobs')).toBeTruthy()
  })

  it('adds on a double-click and on Return, and walks the rows with the arrow keys', () => {
    const { store, kept } = draw()
    fireEvent.doubleClick(styleRow('trails'))
    expect(store.visuals.list.map((visual) => visual.kind)).toEqual(['trails'])
    expect(partShown()).toBe('piece')

    fireEvent.click(part('styles'))
    const list = screen.getByTestId('visual-style-list')
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(kept.now.tried).toEqual({ kind: styleRows()[0].getAttribute('data-row-key'), variation: 0 })
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    const second = styleRows()[1].getAttribute('data-row-key')!
    expect(kept.now.tried).toEqual({ kind: second, variation: 0 })
    fireEvent.keyDown(list, { key: 'Enter' })
    expect(store.visuals.list.map((visual) => visual.kind)).toEqual(['trails', second])
    expect(kept.now.selectedId).toBe(store.visuals.list[1].id)
    expect(partShown()).toBe('piece')
  })

  it('adds once on a double press, the row the first press was on', () => {
    const { store } = draw()
    // As a browser counts them: a first press, a second, then the double-click the two make.
    fireEvent.click(styleRow('dot-wall'), { detail: 1 })
    fireEvent.click(styleRow('dot-wall'), { detail: 2 })
    fireEvent.doubleClick(styleRow('dot-wall'), { detail: 2 })
    expect(store.visuals.list.map((visual) => visual.kind)).toEqual(['dot-wall'])
    expect(partShown()).toBe('piece')
  })

  it('goes from the search into the list on Return, onto the best match', () => {
    const { kept } = draw()
    const field = screen.getByTestId('visual-filter')
    fireEvent.change(field, { target: { value: 'mirror' } })
    fireEvent.keyDown(field, { key: 'Enter' })
    expect(kept.now.tried).toEqual({ kind: 'mirror', variation: 0 })
  })

  it('leaves Space on the list to the transport: nothing here is heard', () => {
    const { kept } = draw()
    fireEvent.click(styleRow('dot-screen'))
    // The key is not taken: it goes on to the page, which starts and stops the music with it.
    expect(fireEvent.keyDown(screen.getByTestId('visual-style-list'), { key: ' ' })).toBe(true)
    expect(kept.now.tried).toEqual({ kind: 'dot-screen', variation: 0 })
  })

  it('says the piece is full where it holds all it can, and adds nothing', () => {
    let set = emptyVisualSet()
    for (let count = 0; count < VISUAL_MAX; count++) set = addVisual(set, 'dot-screen').set
    const { container, store, kept } = draw(set)
    fireEvent.click(part('styles'))
    fireEvent.click(styleRow('prism'))
    expect(screen.queryByTestId('visual-full-note')).toBeNull()

    fireEvent.click(screen.getByTestId('visual-add'))
    const note = screen.getByTestId('visual-full-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.textContent).toBe(VISUALS_FULL_NOTE)
    expect(store.visuals.list).toHaveLength(VISUAL_MAX)
    expect(store.labels).toEqual([])
    // Nothing was added, so the tab stays where it is, on the row that is tried.
    expect(partShown()).toBe('styles')
    expect(kept.now.tried).toEqual({ kind: 'prism', variation: 0 })
    expectDescribed(container)

    // Another pick takes the line away.
    fireEvent.click(styleRow('trails'))
    expect(screen.queryByTestId('visual-full-note')).toBeNull()
  })

  it('ends the try when Styles is left, and starts with nothing picked when it is come back to', () => {
    const { kept } = draw(pieceOf({ kind: 'dot-screen' }))
    fireEvent.click(part('styles'))
    fireEvent.change(screen.getByTestId('visual-filter'), { target: { value: 'dot' } })
    fireEvent.click(styleRow('dot-wall'))
    expect(kept.now.tried).toEqual({ kind: 'dot-wall', variation: 0 })

    fireEvent.click(part('piece'))
    expect(kept.now.tried).toBeNull()
    expect(partShown()).toBe('piece')

    fireEvent.click(part('styles'))
    expect(kept.now.tried).toBeNull()
    expect(screen.getByTestId('visual-footer-hint')).toBeTruthy()
    // What was typed is still there.
    expect((screen.getByTestId('visual-filter') as HTMLInputElement).value).toBe('dot')
  })

  it('turns to In piece when a visual is picked elsewhere, and ends the try', () => {
    const set = pieceOf({ kind: 'dot-screen' }, { kind: 'trails' })
    const { kept } = draw(set)
    fireEvent.click(part('styles'))
    fireEvent.click(styleRow('prism'))
    expect(partShown()).toBe('styles')

    // Picked in the timeline.
    act(() => kept.now.select(set.list[1].id))
    expect(partShown()).toBe('piece')
    expect(kept.now.tried).toBeNull()
    expect(pieceRows()[1].getAttribute('aria-pressed')).toBe('true')

    // What stays picked does not turn the tab back from Styles.
    fireEvent.click(part('styles'))
    expect(partShown()).toBe('styles')
    // Letting go of it turns nothing either.
    act(() => kept.now.select(null))
    expect(partShown()).toBe('styles')
  })

  it('comes back on the row that is still tried', () => {
    draw(pieceOf({ kind: 'dot-screen' }), { tried: { kind: 'dot-wall', variation: 1 } })
    expect(partShown()).toBe('styles')
    expect(styleRow('dot-wall').getAttribute('aria-pressed')).toBe('true')
    expect(chosen()).toBe('drawn:1')
    expect(screen.getByTestId('visual-shows').textContent).toBe('Trying: Dot wall')
  })

  it('carries the kind and the variation of a row that is dragged out, and picks it a moment on', async () => {
    const { kept, onDragChange } = draw()
    const { dataTransfer, payload, plain } = carry()
    fireEvent.dragStart(styleRow('dot-wall'), { dataTransfer })
    expect(payload()).toEqual({ kind: 'dot-wall', variation: 0, name: 'Dot wall' })
    expect(plain()).toBe('Dot wall')
    expect(dataTransfer.effectAllowed).toBe('copy')
    expect(onDragChange).toHaveBeenLastCalledWith({ kind: 'dot-wall', variation: 0, name: 'Dot wall' })
    expect(styleRow('dot-wall').draggable).toBe(true)
    // As the carry begins nothing in the list moves: the foot would open over the last rows in sight.
    expect(kept.now.tried).toBeNull()
    await waitFor(() => expect(kept.now.tried).toEqual({ kind: 'dot-wall', variation: 0 }))

    fireEvent.dragEnd(styleRow('dot-wall'))
    expect(onDragChange).toHaveBeenLastCalledWith(null)

    // The picked row is carried in the variation the strip is on; a bend has none.
    fireEvent.click(presetTile('drawn:1'))
    fireEvent.dragStart(styleRow('dot-wall'), { dataTransfer })
    expect(payload()).toEqual({ kind: 'dot-wall', variation: 1, name: 'Dot wall b' })
    fireEvent.dragStart(styleRow('spin'), { dataTransfer })
    expect(payload()).toEqual({ kind: 'spin', variation: 0, name: 'Spin' })
    await waitFor(() => expect(kept.now.tried).toEqual({ kind: 'spin', variation: 0 }))
  })
})

describe('Presets', () => {
  const next = () => screen.getByTestId('visual-preset-next') as HTMLButtonElement
  const previous = () => screen.getByTestId('visual-preset-previous') as HTMLButtonElement
  const foot = () => screen.getByTestId('visual-footer')
  const presetsIn = async () => {
    const presets = await loadVisualPresets('melt')
    await waitFor(() => expect(choices()).toContain(presets[0].id))
    return presets
  }
  const pickMelt = async () => {
    fireEvent.click(styleRow('melt'))
    return presetsIn()
  }

  it('go through the worlds of the picked style at the foot: as drawn first, and round from the last', async () => {
    const { container, kept } = draw()
    const presets = await pickMelt()
    // The style as it draws itself leads, once for each of its two variations.
    expect(choices()).toEqual(['drawn:0', 'drawn:1', ...presets.map((preset) => preset.id)])
    expect(presetTiles().slice(2).map((tile) => tile.textContent)).toEqual(presets.map((preset) => preset.name))
    expect(chosen()).toBe('drawn:0')
    expectDescribed(container)

    fireEvent.click(next())
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: 1 })
    fireEvent.click(next())
    const [first] = presets
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: first.variation, preset: first.id })
    expect(chosen()).toBe(first.id)
    expect(foot().textContent).toContain(`Melt: ${first.name}`)
    expect(foot().textContent).toContain(first.what)
    expect(screen.getByTestId('visual-shows').textContent).toBe(`Trying: Melt: ${first.name}`)
    expect(infoOf(next())?.text).toContain(presets[1].name)
    expectDescribed(container)

    fireEvent.click(previous())
    fireEvent.click(previous())
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: 0 })
    fireEvent.click(previous())
    const last = presets[presets.length - 1]
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: last.variation, preset: last.id })
    fireEvent.click(next())
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: 0 })

    fireEvent.click(presetTile(presets[3].id))
    expect(kept.now.tried).toMatchObject({ preset: presets[3].id })
  })

  it('go through them with left and right on the list of rows', async () => {
    const { kept } = draw(undefined, { rows: true })
    const [first, second] = await pickMelt()
    const list = screen.getByTestId('visual-style-list')
    fireEvent.keyDown(list, { key: 'ArrowRight' })
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: 1 })
    fireEvent.keyDown(list, { key: 'ArrowRight' })
    expect(kept.now.tried).toMatchObject({ preset: first.id })
    fireEvent.keyDown(list, { key: 'ArrowRight' })
    expect(kept.now.tried).toMatchObject({ preset: second.id })
    for (let press = 0; press < 3; press++) fireEvent.keyDown(list, { key: 'ArrowLeft' })
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: 0 })
  })

  it('go through them with Shift among the tiles, where the arrows alone go from tile to tile', async () => {
    const { kept } = draw()
    const [first] = await pickMelt()
    const list = screen.getByTestId('visual-style-list')
    const keys = styleRows().map((row) => row.getAttribute('data-row-key'))
    for (let press = 0; press < 2; press++) fireEvent.keyDown(list, { key: 'ArrowRight', shiftKey: true })
    expect(kept.now.tried).toMatchObject({ kind: 'melt', preset: first.id })
    fireEvent.keyDown(list, { key: 'ArrowRight' })
    expect(kept.now.tried?.kind).toBe(keys[keys.indexOf('melt') + 1])
    fireEvent.keyDown(list, { key: 'ArrowLeft' })
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: 0 })
  })

  it('come off with the style as it draws itself, and with another row', async () => {
    const { kept } = draw()
    const presets = await pickMelt()
    fireEvent.click(presetTile(presets[0].id))
    fireEvent.click(presetTile('drawn:1'))
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: 1 })
    fireEvent.click(next())
    fireEvent.click(styleRow('dot-wall'))
    expect(kept.now.tried).toEqual({ kind: 'dot-wall', variation: 0 })
  })

  it('are none for a bend', () => {
    draw()
    fireEvent.click(styleRow('mirror'))
    expect(screen.queryByTestId('visual-presets')).toBeNull()
  })

  it('are added with the style, its knobs where the preset has them', async () => {
    const { store } = draw()
    const presets = await pickMelt()
    const preset = presets.find((entry) => typeof entry.size === 'number') ?? presets[0]
    fireEvent.click(presetTile(preset.id))
    fireEvent.click(screen.getByTestId('visual-add'))
    expect(store.visuals.list).toHaveLength(1)
    expect(store.visuals.list[0]).toMatchObject({ kind: 'melt', preset: preset.id, variation: preset.variation })
    if (typeof preset.size === 'number') expect(store.visuals.list[0].knobs.size.value).toBe(preset.size)
    expect(store.labels).toEqual([`Add Melt: ${preset.name}`])
    expect(pieceRows()[0].textContent).toContain(`Melt: ${preset.name}`)
  })

  it('are carried with the row that is dragged out', async () => {
    const { onDragChange } = draw()
    const [first] = await pickMelt()
    fireEvent.click(presetTile(first.id))
    const { dataTransfer, payload } = carry()
    fireEvent.dragStart(styleRow('melt'), { dataTransfer })
    expect(payload()).toEqual({ kind: 'melt', variation: first.variation, preset: first.id, name: `Melt: ${first.name}` })
    expect(onDragChange).toHaveBeenLastCalledWith(payload())
  })

  it('are found by the search, under the style they are of, and added from there', async () => {
    const { container, store, kept } = draw()
    const words = (await loadPresetWords()).filter((entry) => entry.style === 'melt')
    const { id, name } = words[words.length - 1]
    fireEvent.change(screen.getByTestId('visual-filter'), { target: { value: name } })
    await waitFor(() => expect(styleRow(`melt/${id}`)).toBeDefined())
    const row = styleRow(`melt/${id}`)
    expect(row.textContent).toContain('Melt')
    expectDescribed(container)
    fireEvent.click(row)
    expect(kept.now.tried).toMatchObject({ kind: 'melt', preset: id })
    expect(row.getAttribute('aria-pressed')).toBe('true')
    await presetsIn()
    expect(chosen()).toBe(id)
    fireEvent.doubleClick(row)
    await waitFor(() => expect(store.visuals.list).toHaveLength(1))
    expect(store.visuals.list[0].preset).toBe(id)
  })

  it('are added by the foot as it shows them, in a search too', async () => {
    const { store } = draw()
    const { id, name } = (await loadPresetWords()).filter((entry) => entry.style === 'melt')[0]
    fireEvent.change(screen.getByTestId('visual-filter'), { target: { value: name } })
    await waitFor(() => expect(styleRow(`melt/${id}`)).toBeDefined())
    fireEvent.click(styleRow(`melt/${id}`))
    await presetsIn()
    fireEvent.click(screen.getByTestId('visual-add'))
    await waitFor(() => expect(store.visuals.list).toHaveLength(1))
    expect(store.visuals.list[0]).toMatchObject({ kind: 'melt', preset: id })
  })

  it('lists a style before the presets it has, where both answer', async () => {
    draw()
    await loadPresetWords()
    fireEvent.change(screen.getByTestId('visual-filter'), { target: { value: 'melt' } })
    await waitFor(() => expect(styleRows().length).toBeGreaterThan(2))
    expect(styleRows()[0].getAttribute('data-row-key')).toBe('melt')
    expect(styleRows().some((row) => row.getAttribute('data-row-key')!.startsWith('melt/'))).toBe(true)
  })

  it('change a visual the piece has, in one step, and come off again', async () => {
    const set = pieceOf({ kind: 'melt' })
    const { container, store } = draw(set, { selectedId: set.list[0].id })
    const presets = await presetsIn()
    fireEvent.click(next())
    expect(store.visuals.list[0]).toMatchObject({ preset: presets[0].id, variation: presets[0].variation })
    expect(store.visuals.list[0].knobs.level).toEqual(set.list[0].knobs.level)
    expect(store.labels).toHaveLength(1)
    expect(chosen()).toBe(presets[0].id)
    expect(infoOf(presetTile(presets[0].id))?.text).toContain(presets[0].what)
    expectDescribed(container)
    fireEvent.click(presetTile(`drawn:${presets[0].variation}`))
    expect(store.visuals.list[0].preset).toBeUndefined()
    expect(store.visuals.list[0].knobs.size).toEqual(set.list[0].knobs.size)
  })

  it('keeps a preset this version does not have, and says so', async () => {
    const set = visualsFromJson({ list: [{ id: 'v1', kind: 'melt', preset: 'of-a-later-day', knobs: {} }] })
    const { container, store } = draw(set, { selectedId: 'v1' })
    await presetsIn()
    expect(chosen()).toBe('of-a-later-day')
    expect(presetTile('of-a-later-day').textContent).toBe('Of a later day')
    expect(infoOf(presetTile('of-a-later-day'))?.text).toContain('This version does not have this preset.')
    expect(store.visuals.list[0].preset).toBe('of-a-later-day')
    expectDescribed(container)
  })
})

describe('Looks', () => {
  const previous = () => screen.getByTestId('visual-preset-previous') as HTMLButtonElement
  const randomize = () => screen.getByTestId('visual-randomize')
  const save = () => screen.getByTestId('visual-save') as HTMLButtonElement
  const star = () => screen.getByTestId('visual-star')
  const copper = (light = 0.4): VisualLook => ({ variation: 1, size: 0.2, world: { light } })

  afterEach(() => {
    for (const key of pickPrefs().getSnapshot().starred) pickPrefs().setStarred(key, false)
  })

  it('makes a new look of the style that is tried, again and again, and goes back to the one before', async () => {
    const { container, kept, store } = draw()
    fireEvent.click(styleRow('melt'))
    expect(save().disabled).toBe(true)
    fireEvent.click(randomize())
    expect(randomize().textContent).toBe('Making')
    await waitFor(() => expect(kept.now.tried?.look).toBeDefined())
    const first = kept.now.tried!.look!
    expect(screen.getByTestId('visual-shows').textContent).toBe(`Trying: Melt: ${first.called}`)
    expect(leads()).toContain('New')
    expect(save().disabled).toBe(false)
    expectDescribed(container)
    fireEvent.click(randomize())
    await waitFor(() => expect(kept.now.tried?.look).not.toBe(first))
    fireEvent.click(previous())
    expect(kept.now.tried?.look).toBe(first)
    fireEvent.click(screen.getByTestId('visual-add'))
    await waitFor(() => expect(store.visuals.list).toHaveLength(1))
    expect(store.visuals.list[0]).toMatchObject({ kind: 'melt', called: first.called, variation: first.variation })
    expect(store.visuals.list[0].world).toBeDefined()
  })

  it('shows a style by chance in a look by chance while nothing is picked', async () => {
    const { kept, container } = draw()
    expectDescribed(container)
    fireEvent.click(screen.getByTestId('visual-surprise'))
    await waitFor(() => expect(kept.now.tried?.look).toBeDefined(), { timeout: 5000 })
    expect(visualStyle(kept.now.tried!.kind)).toBeTruthy()
  })

  it('leaves another row that was picked meanwhile as it is', async () => {
    const { kept } = draw()
    fireEvent.click(styleRow('melt'))
    fireEvent.click(randomize())
    fireEvent.click(styleRow('dot-wall'))
    await act(async () => {
      await new Promise((resolve) => setTimeout(resolve, 300))
    })
    expect(kept.now.tried).toEqual({ kind: 'dot-wall', variation: 0 })
  })

  it('saves what is shown under a name, and lists it under Yours and in the strip', async () => {
    const made = new MadeLibrary(null)
    const { container, kept } = draw(undefined, { made })
    fireEvent.click(styleRow('melt'))
    fireEvent.click(randomize())
    await waitFor(() => expect(kept.now.tried?.look).toBeDefined())
    fireEvent.click(save())
    const field = screen.getByTestId('visual-save-name') as HTMLInputElement
    expect(field.value).toBe(kept.now.tried!.look!.called)
    expectDescribed(container)
    fireEvent.change(field, { target: { value: 'Copper dusk' } })
    fireEvent.click(screen.getByTestId('visual-save-action'))
    const [look] = made.snapshot.looks
    expect(look).toMatchObject({ kind: 'melt', name: 'Copper dusk' })
    expect(save().textContent).toBe('Saved')
    expect(leads()).toContain('Yours')
    expect(chosen()).toBe(`visual-look:${look.id}`)
    expect(screen.getByTestId('visual-shows').textContent).toBe('Trying: Melt: Copper dusk')
    const row = styleRow(`visual-look:${look.id}`)
    expect(row.textContent).toContain('Copper dusk')
    expectDescribed(container)
    fireEvent.click(screen.getByTestId('visual-look-delete'))
    expect(made.snapshot.looks).toEqual([])
    expect(kept.now.tried?.look?.called).toBe('Copper dusk')
  })

  it('stars a look that is not saved by saving it first, and lists what is starred at the top', async () => {
    const made = new MadeLibrary(null)
    const { container, kept } = draw(undefined, { made })
    fireEvent.click(styleRow('melt'))
    fireEvent.click(star())
    expect(styleRows()[0].getAttribute('data-row-key')).toBe('starred:melt')
    fireEvent.click(randomize())
    await waitFor(() => expect(kept.now.tried?.look).toBeDefined())
    fireEvent.click(star())
    const [look] = made.snapshot.looks
    expect(look.name).toBe(kept.now.tried!.look!.called)
    expect(pickPrefs().getSnapshot().starred.has(`visual-look:${look.id}`)).toBe(true)
    expect(styleRows().map((row) => row.getAttribute('data-row-key')).slice(0, 3)).toEqual(['starred:melt', `starred:visual-look:${look.id}`, `visual-look:${look.id}`])
    expectDescribed(container)
    // A look that is deleted takes its star with it.
    act(() => void made.removeLook(look.id))
    expect(pickPrefs().getSnapshot().starred.has(`visual-look:${look.id}`)).toBe(false)
  })

  it('stars a preset from the bar and a style from its row, and a starred preset is tried from the top of the list', async () => {
    const presets = await loadVisualPresets('melt')
    const { kept } = draw()
    fireEvent.click(styleRow('melt'))
    await waitFor(() => expect(choices()).toContain(presets[2].id))
    fireEvent.click(presetTile(presets[2].id))
    fireEvent.click(star())
    expect(pickPrefs().getSnapshot().starred.has(`visual-preset:melt/${presets[2].id}`)).toBe(true)
    expect(presetTile(presets[2].id).getAttribute('aria-label')).toBe(`${presets[2].name}, starred`)
    fireEvent.click(styleRow('dot-wall'))
    await waitFor(() => expect(styleRow(`starred:melt/${presets[2].id}`)).toBeTruthy())
    fireEvent.click(styleRow(`starred:melt/${presets[2].id}`))
    expect(kept.now.tried).toEqual({ kind: 'melt', variation: presets[2].variation, preset: presets[2].id })
  })

  it('finds a saved look by its name and its style, and adds and carries it', async () => {
    const made = new MadeLibrary(null)
    const look = made.saveLook('melt', 'Copper dusk', copper())
    const { store, container } = draw(undefined, { made })
    fireEvent.change(screen.getByTestId('visual-filter'), { target: { value: 'copper' } })
    const row = styleRow(`visual-look:${look.id}`)
    expect(row.textContent).toContain('Melt')
    expectDescribed(container)
    const { dataTransfer, payload } = carry()
    fireEvent.dragStart(row, { dataTransfer })
    expect(payload()).toEqual({ kind: 'melt', variation: 1, look: look.look, name: 'Melt: Copper dusk' })
    fireEvent.doubleClick(styleRow(`visual-look:${look.id}`))
    await waitFor(() => expect(store.visuals.list).toHaveLength(1))
    expect(store.visuals.list[0]).toMatchObject({ kind: 'melt', variation: 1, called: 'Copper dusk' })
    expect(store.visuals.list[0].knobs.size.value).toBe(0.2)
  })

  it('randomizes a visual the piece has in one step, and saves and names it', async () => {
    const made = new MadeLibrary(null)
    const set = pieceOf({ kind: 'melt' })
    const { container, store } = draw(set, { made, selectedId: set.list[0].id })
    fireEvent.click(randomize())
    await waitFor(() => expect(store.visuals.list[0].world).toBeDefined())
    expect(store.labels).toHaveLength(1)
    expect(store.labels[0]).toMatch(/^Randomize /)
    expect(store.visuals.list[0].knobs.level).toEqual(set.list[0].knobs.level)
    expectDescribed(container)
    fireEvent.click(save())
    fireEvent.change(screen.getByTestId('visual-save-name'), { target: { value: 'Mine' } })
    fireEvent.click(screen.getByTestId('visual-save-action'))
    expect(store.visuals.list[0].called).toBe('Mine')
    expect(made.snapshot.looks[0].name).toBe('Mine')
    expect(store.labels).toHaveLength(2)
  })

  it('names a look this browser does not keep as the piece has it, and leaves a bend without the cells', async () => {
    const edit = addVisual(emptyVisualSet(), 'melt', {}, 0, { ...copper(0.37), called: 'From elsewhere' })
    const { container } = draw(edit.set, { selectedId: edit.visual!.id })
    await waitFor(() => expect(choices().length).toBeGreaterThan(2))
    expect(presetTile(chosen()!).textContent).toBe('From elsewhere')
    expectDescribed(container)
    cleanup()
    const bend = pieceOf({ kind: 'trails' })
    draw(bend, { selectedId: bend.list[0].id })
    expect(screen.queryByTestId('visual-look')).toBeNull()
  })
})

describe('In piece', () => {
  const STROKES = { s1: 'Warm pad' }

  /** One of each place a visual can be in: on a stroke, on one that is gone, the whole piece, a stretch, a short one. */
  const everywhere = () =>
    pieceOf(
      { kind: 'dot-screen', stroke: 's1' },
      { kind: 'prism', variation: 1, stroke: 's9' },
      { kind: 'trails' },
      { kind: 'dot-wall', lane: 1, beat: 8, beats: 16 },
      { kind: 'mirror', lane: 2, beat: 6, beats: 2 },
    )

  it('says there are none yet in a piece that has none', () => {
    const { container } = draw()
    fireEvent.click(part('piece'))
    expect(within(screen.getByTestId('visual-none')).getByText('No visuals yet. Pick a style and add it, or drag it onto the timeline.')).toBeTruthy()
    expect(pieceRows()).toHaveLength(0)
    expect(screen.queryByTestId('visual-knobs')).toBeNull()
    // Piece, empty.
    expectDescribed(container)
  })

  it('lists the visuals by number, each with where it is', () => {
    const { container } = draw(everywhere(), { strokes: STROKES })
    expect(pieceRows().map((row) => row.getAttribute('aria-label'))).toEqual([
      '1 Dot screen, on Warm pad',
      '2 Prism b, on a stroke that is gone',
      '3 Trails, whole piece',
      '4 Dot wall, bar 3, 4 bars',
      '5 Mirror, bar 2, 2 beats',
    ])
    expect(pieceRows().map((row) => row.textContent)).toEqual([
      '1Dot screenon Warm pad',
      '2Prism bon a stroke that is gone',
      '3Trailswhole piece',
      '4Dot wallbar 3, 4 bars',
      '5Mirrorbar 2, 2 beats',
    ])
    expect(infoOf(pieceRows()[3])?.text).toContain('Drawn from bar 3 for 4 bars, in row 2 of the Visuals section.')
    expect(infoOf(pieceRows()[2])?.text).toContain('Drawn for the whole piece, in row 1 of the Visuals section.')
    expectDescribed(container)
  })

  it('counts bars from the first, in the bar the piece has, and says a short stretch in beats', () => {
    const [visual] = pieceOf({ kind: 'dot-screen', beat: 9, beats: 4.5 }).list
    const none = () => null
    expect(visualWhere(visual, none, 4)).toBe('bar 3, 1.13 bars')
    expect(visualWhere(visual, none, 3)).toBe('bar 4, 1.5 bars')
    expect(visualWhere({ ...visual, beats: 3 }, none, 3)).toBe('bar 4, 1 bar')
    expect(visualWhere({ ...visual, beat: 0, beats: 1 }, none, 4)).toBe('bar 1, 1 beat')
    expect(visualWhere({ ...visual, beat: 0, beats: 0.25 }, none, 4)).toBe('bar 1, 0.25 beats')
  })

  it('selects a row on a click, shows its knobs under the list, and lets go on another click', () => {
    const set = pieceOf({ kind: 'dot-screen', variation: 1 })
    const { container, store, kept } = draw(set)
    const id = set.list[0].id
    // The first is selected as the tab opens.
    expect(kept.now.selectedId).toBe(id)
    fireEvent.click(pieceRows()[0])
    expect(screen.queryByTestId('visual-knobs')).toBeNull()

    fireEvent.click(pieceRows()[0])
    expect(kept.now.selectedId).toBe(id)
    expect(pieceRows()[0].getAttribute('aria-pressed')).toBe('true')
    const block = screen.getByTestId('visual-knobs')
    expect(infoOf(pieceRows()[0])?.text).toContain('Drawn for the whole piece, in row 1 of the Visuals section.')
    for (const spec of STYLE_KNOBS) {
      const knob = within(block).getByTestId(`visual-knob-${spec.id}`)
      expect(within(knob).getByRole('slider').getAttribute('aria-label')).toBe(spec.name)
      expect(within(knob).getByRole('slider').getAttribute('aria-valuenow')).toBe(String(spec.first * 100))
      expect(infoOf(knob)?.text).toContain(spec.what)
    }
    expect(infoOf(screen.getByTestId('visual-knob-glow'))?.text).toContain('It follows Energy dial now.')
    expect(infoOf(screen.getByTestId('visual-knob-level'))?.text).toContain('It follows nothing now.')
    // Piece, with a style selected.
    expectDescribed(container)

    // The switch is on the variation it is drawn in, and draws it in the other.
    const style = visualStyle('dot-screen')!
    expect(screen.getByTestId('visual-variation-b').textContent).toBe(style.variations[1])
    expect(screen.getByTestId('visual-variation-b').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('visual-variation-a'))
    expect(store.visuals.list[0].variation).toBe(0)
    expect(pieceRows()[0].textContent).toContain('Dot screen')
    expect(pieceRows()[0].textContent).not.toContain('Dot screen b')

    fireEvent.click(pieceRows()[0])
    expect(kept.now.selectedId).toBeNull()
    expect(screen.queryByTestId('visual-knobs')).toBeNull()
  })

  it('walks the rows with the arrow keys, and leaves Space to the transport', () => {
    const set = everywhere()
    const { kept } = draw(set, { strokes: STROKES })
    const list = screen.getByTestId('visual-list')
    act(() => kept.now.select(null))
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(kept.now.selectedId).toBe(set.list[0].id)
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(kept.now.selectedId).toBe(set.list[1].id)
    expect(fireEvent.keyDown(list, { key: ' ' })).toBe(true)
  })

  it('turns a knob as one gesture, and sets what a knob follows', () => {
    const set = pieceOf({ kind: 'dot-screen' })
    const { store } = draw(set, { selectedId: set.list[0].id })

    // A key on the knob is a turn of its own: it is opened, written and closed.
    const size = within(screen.getByTestId('visual-knob-size')).getByRole('slider')
    fireEvent.keyDown(size, { key: 'ArrowUp' })
    expect(store.gestures[0]).toBe('begin')
    expect(store.visuals.list[0].knobs.size.value).toBeGreaterThan(0.5)
    expect(store.visuals.list[0].knobs.size.value).toBeLessThanOrEqual(1)
    expect(store.labels).toContain('Change Dot screen')

    expect(follows('glow').value).toBe('energy')
    expect(follows('level').value).toBe('')
    fireEvent.change(follows('level'), { target: { value: 'low' } })
    expect(store.visuals.list[0].knobs.level).toEqual({ value: 0.9, follows: 'low' })
    expect(follows('level').value).toBe('low')
    expect(infoOf(follows('level'))?.text).toContain('Level follows Low now: the low part of what is heard.')
    expect(infoOf(screen.getByTestId('visual-knob-level'))?.text).toContain('It follows Low now.')

    fireEvent.change(follows('glow'), { target: { value: '' } })
    expect(store.visuals.list[0].knobs.glow).toEqual({ value: 0.7, follows: null })
    expect(infoOf(follows('glow'))?.text).toContain('where the knob stands says how far')
  })

  it('offers a visual its own stroke to follow only while it is linked to one', () => {
    const set = pieceOf({ kind: 'dot-screen', stroke: 's1' }, { kind: 'dot-screen' })
    const { store } = draw(set, { strokes: STROKES, selectedId: set.list[0].id })
    const names = VISUAL_SOURCES.map((source) => source.name)
    expect(optionsOf(follows('level'))).toEqual(['Nothing', ...names])

    fireEvent.click(pieceRows()[1])
    expect(optionsOf(follows('level'))).toEqual(['Nothing', ...names.filter((name) => name !== 'Its stroke')])

    // A knob that follows its stroke goes on saying so once its visual is unlinked.
    fireEvent.click(pieceRows()[0])
    fireEvent.change(follows('size'), { target: { value: 'stroke' } })
    fireEvent.click(screen.getByTestId('visual-unlink'))
    expect(store.visuals.list[0].stroke).toBeNull()
    expect(follows('size').value).toBe('stroke')
    expect(optionsOf(follows('level'))).not.toContain('Its stroke')
  })

  it('shows a bend with the knobs it has and no variations', () => {
    const set = pieceOf({ kind: 'trails' })
    const { container, store } = draw(set, { selectedId: set.list[0].id })
    const block = screen.getByTestId('visual-knobs')
    expect(within(block).getAllByRole('slider').map((slider) => slider.getAttribute('aria-label'))).toEqual(['Length', 'Push'])
    expect(screen.queryByTestId('visual-variation-a')).toBeNull()
    fireEvent.change(follows('push'), { target: { value: 'hits' } })
    expect(store.visuals.list[0].knobs.push.follows).toBe('hits')
    // Piece, with a bend selected.
    expectDescribed(container)
  })

  it('holds Link until a stroke is selected on the field, then links to it', () => {
    const set = pieceOf({ kind: 'dot-screen' })
    const id = set.list[0].id
    const { store } = draw(set, { selectedId: id })
    const held = screen.getByTestId('visual-link') as HTMLButtonElement
    expect(held.disabled).toBe(true)
    expect(infoOf(held)?.text).toContain('Select a stroke on the field first')
    fireEvent.click(held)
    expect(store.labels).toEqual([])
    cleanup()

    const linking = draw(set, { selectedId: id, strokes: STROKES, selectedStrokeId: 's1' })
    const link = screen.getByTestId('visual-link') as HTMLButtonElement
    expect(link.disabled).toBe(false)
    expect(infoOf(link)?.text).toContain('Warm pad')
    fireEvent.click(link)
    expect(linking.store.visuals.list[0].stroke).toBe('s1')
    expect(linking.store.labels).toEqual(['Link Dot screen'])
    expect(pieceRows()[0].textContent).toContain('on Warm pad')
    expect(infoOf(pieceRows()[0])?.text).toContain('Linked to Warm pad: it shows while that stroke sounds.')
    // Piece, with a linked visual selected.
    expectDescribed(linking.container)
  })

  it('unlinks a linked one into the Visuals section, where it has no Unlink', () => {
    const set = pieceOf({ kind: 'dot-screen', stroke: 's1' })
    const { store } = draw(set, { strokes: STROKES, selectedId: set.list[0].id })
    expect(screen.queryByTestId('visual-whole')).toBeNull()
    fireEvent.click(screen.getByTestId('visual-unlink'))
    expect(store.visuals.list[0]).toMatchObject({ stroke: null, beats: null })
    expect(store.labels).toEqual(['Move Dot screen'])
    expect(pieceRows()[0].textContent).toContain('whole piece')
    expect(screen.queryByTestId('visual-unlink')).toBeNull()
  })

  it('draws one that has a stretch for the whole piece, where it has no Whole piece', () => {
    const set = pieceOf({ kind: 'dot-screen', lane: 2, beat: 8, beats: 16 })
    const { container, store } = draw(set, { selectedId: set.list[0].id })
    expect(screen.queryByTestId('visual-unlink')).toBeNull()
    expectDescribed(container)
    fireEvent.click(screen.getByTestId('visual-whole'))
    expect(store.visuals.list[0]).toMatchObject({ stroke: null, lane: 2, beat: 0, beats: null })
    expect(pieceRows()[0].textContent).toContain('whole piece')
    expect(screen.queryByTestId('visual-whole')).toBeNull()
  })

  it('removes the selected one', () => {
    const set = pieceOf({ kind: 'dot-screen' }, { kind: 'trails' })
    const { store } = draw(set, { selectedId: set.list[0].id })
    fireEvent.click(screen.getByTestId('visual-remove'))
    expect(store.visuals.list.map((visual) => visual.kind)).toEqual(['trails'])
    expect(store.labels).toEqual(['Remove Dot screen'])
    expect(pieceRows().map((row) => row.getAttribute('aria-label'))).toEqual(['1 Trails, whole piece'])
    expect(screen.queryByTestId('visual-knobs')).toBeNull()
  })

  it('keeps a visual of a kind this version does not have, by its id, with Remove alone', () => {
    const set = visualsFromJson({ list: [{ id: 'later', kind: 'later-kind', knobs: { depth: { value: 0.4 } } }] })
    const { container, store } = draw(set, { selectedId: 'later', strokes: STROKES, selectedStrokeId: 's1' })
    expect(pieceRows()[0].getAttribute('aria-label')).toBe('1 later-kind, whole piece')
    const block = screen.getByTestId('visual-knobs')
    expect(screen.getByTestId('visual-unknown').textContent).toContain('This version of the app cannot draw it.')
    expect(within(block).queryAllByRole('slider')).toHaveLength(0)
    expect(within(block).getAllByRole('button').map((button) => button.getAttribute('data-testid'))).toEqual(['visual-remove'])
    expectDescribed(container)
    fireEvent.click(screen.getByTestId('visual-remove'))
    expect(store.visuals.list).toHaveLength(0)
  })

  it('sets the palette that lies over every visual, and the grain as one gesture', async () => {
    const { store } = draw(pieceOf({ kind: 'dot-screen' }))
    const palette = screen.getByTestId('visual-palette') as HTMLSelectElement
    expect(optionsOf(palette)).toEqual(VISUAL_PALETTES.map((entry) => entry.name))
    expect(palette.value).toBe('soft')
    expect(infoOf(palette)?.text).toContain('A palette lies over every visual alike')

    fireEvent.change(palette, { target: { value: 'sea' } })
    expect(store.visuals.palette).toBe('sea')
    expect(store.labels).toEqual(['Change palette'])
    expect(palette.value).toBe('sea')
    expect(infoOf(palette)?.text).toContain('The piece is in Sea now.')

    await drawn()
    const grain = screen.getByTestId('visual-grain')
    expect(sliderPart(grain).getAttribute('aria-valuenow')).toBe('50')
    await handSets(grain, 62)
    expect(store.gestures).toEqual(['begin', 'end'])
    expect(store.visuals.grain).toBeCloseTo(0.62)
    expect(store.labels).toContain('Change grain')
    await drawn()
    expect(sliderPart(grain).getAttribute('aria-valuenow')).toBe('62')
  })

  it('carries a visual the piece has by its id when its row is dragged out', () => {
    const set = pieceOf({ kind: 'dot-screen', variation: 1 })
    const { onDragChange } = draw(set)
    const { dataTransfer, payload, plain } = carry()
    expect(pieceRows()[0].draggable).toBe(true)
    fireEvent.dragStart(pieceRows()[0], { dataTransfer })
    expect(payload()).toEqual({ visualId: set.list[0].id, name: 'Dot screen b' })
    expect(plain()).toBe('Dot screen b')
    expect(onDragChange).toHaveBeenLastCalledWith({ visualId: set.list[0].id, name: 'Dot screen b' })
    fireEvent.dragEnd(pieceRows()[0])
    expect(onDragChange).toHaveBeenLastCalledWith(null)
  })
})

describe('Behind the strokes', () => {
  it('is on until it is switched off, and has its strength and Stay under it while it is on', async () => {
    const { container, kept } = draw()
    const behind = screen.getByTestId('visual-behind')
    expect(behind.getAttribute('aria-pressed')).toBe('true')
    expect(infoOf(behind)?.text).toContain('for as long as this tab is open')
    await drawn()
    const strength = screen.getByTestId('visual-behind-strength')
    expect(sliderPart(strength).getAttribute('aria-valuenow')).toBe(String(BEHIND_FIRST * 100))
    await handSets(strength, 40)
    expect(kept.now.behind.strength).toBeCloseTo(0.4)
    await drawn()
    expect(sliderPart(strength).getAttribute('aria-valuenow')).toBe('40')
    expect(sliderPart(strength).getAttribute('aria-valuetext')).toMatch(/^40\s?%$/)

    fireEvent.click(screen.getByTestId('visual-behind-stays'))
    expect(kept.now.behind.stays).toBe(true)
    expect(infoOf(behind)?.text).toContain('stays when this tab is put away')
    expectDescribed(container)

    fireEvent.click(behind)
    expect(kept.now.behind).toMatchObject({ on: false, stays: true })
    expect(infoOf(behind)?.text).toContain('It is off now.')
    expect(screen.queryByTestId('visual-behind-row')).toBeNull()
    expectDescribed(container)
  })
})

describe('Tiles and rows', () => {
  it('lists each style with a still of it, as tiles until it is said otherwise', () => {
    const { container, kept } = draw()
    const list = screen.getByTestId('visual-style-list')
    expect(list.hasAttribute('data-tiles')).toBe(true)
    // Every style of this version that was drawn beforehand has its still; a bend paints nothing and has a mark.
    expect(styleRow('dot-wall').querySelector('img')?.getAttribute('src')).toBe(styleStill('dot-wall', 0))
    expect(styleRow('mirror').querySelector('svg')).not.toBeNull()
    expectDescribed(container)

    fireEvent.click(screen.getByTestId('visual-tiles'))
    expect(kept.now.tiles).toBe(false)
    expect(list.hasAttribute('data-tiles')).toBe(false)
    expect(styleRows()).toHaveLength(EVERY_KIND)
    expect(styleRow('dot-wall').querySelector('img')).not.toBeNull()
    expectDescribed(container)
  })

  it('lists one group alone, and a search looks there alone and says what is elsewhere', () => {
    const { container } = draw()
    const pickGroup = (value: string) => fireEvent.change(screen.getByTestId('visual-group-pick'), { target: { value } })
    pickGroup('bends')
    expect(styleRows().map((row) => row.getAttribute('data-row-key'))).toEqual(VISUAL_BENDS.map((bend) => bend.id))
    expectDescribed(container)

    fireEvent.change(screen.getByTestId('visual-filter'), { target: { value: 'trails' } })
    expect(styleRows().map((row) => row.getAttribute('data-row-key'))).toEqual(['trails'])
    expectDescribed(container)
    fireEvent.click(within(screen.getByTestId('visual-found-elsewhere')).queryByRole('button') ?? screen.getByTestId('visual-found-elsewhere'))
    expect(styleRows().length).toBeGreaterThan(1)

    fireEvent.click(screen.getByTestId('visual-filter-clear'))
    expect(styleRows()).toHaveLength(EVERY_KIND)
  })

  it('lists all of them again once the group that was listed is gone', () => {
    const made = new MadeLibrary(null)
    const look = made.saveLook('melt', 'Copper dusk', { variation: 1, world: { light: 0.4 } })
    draw(undefined, { made })
    fireEvent.change(screen.getByTestId('visual-group-pick'), { target: { value: 'yours' } })
    expect(styleRows()).toHaveLength(1)
    act(() => void made.removeLook(look.id))
    expect(styleRows()).toHaveLength(EVERY_KIND)
  })

  it('is one stop of Tab: the list, a head, and the star of the picked style', () => {
    draw()
    const list = screen.getByTestId('visual-style-list')
    const stops = () => [...list.querySelectorAll<HTMLElement>('button')].filter((cell) => cell.tabIndex >= 0).map((cell) => cell.dataset.testid)
    expect(list.tabIndex).toBe(0)
    expect(stops()).toEqual(['visual-group'])
    fireEvent.click(styleRow('dot-wall'))
    expect(stops()).toEqual(['visual-group', 'visual-row-star'])
    // The same in rows.
    fireEvent.click(screen.getByTestId('visual-tiles'))
    expect(stops()).toEqual(['visual-group', 'visual-row-star'])
  })

  it('goes down and up by a tile where nothing is laid out, and takes a first press of an arrow to the first one', () => {
    const { kept } = draw()
    const list = screen.getByTestId('visual-style-list')
    fireEvent.keyDown(list, { key: 'ArrowRight' })
    expect(kept.now.tried?.kind).toBe(styleRows()[0].getAttribute('data-row-key'))
  })

  it('goes to the tile under the picked one as they stand on screen', () => {
    const { kept } = draw()
    const list = screen.getByTestId('visual-style-list')
    // Three tiles to a line.
    const place = vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const at = styleRows().indexOf(this)
      return new DOMRect((at % 3) * 100, Math.floor(at / 3) * 60, 90, 50)
    })
    try {
      const keys = styleRows().map((row) => row.getAttribute('data-row-key'))
      fireEvent.click(styleRows()[1])
      fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(kept.now.tried?.kind).toBe(keys[4])
      fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(kept.now.tried?.kind).toBe(keys[7])
      fireEvent.keyDown(list, { key: 'ArrowUp' })
      expect(kept.now.tried?.kind).toBe(keys[4])
      // With the system's own key held it is not the list's.
      fireEvent.keyDown(list, { key: 'ArrowDown', metaKey: true })
      expect(kept.now.tried?.kind).toBe(keys[4])
    } finally {
      place.mockRestore()
    }
  })
})

describe('The layers and the music', () => {
  it('selects the first visual when the tab opens on In piece, or is turned to it, with none selected', () => {
    const set = pieceOf({ kind: 'dot-screen' }, { kind: 'trails' })
    const { kept } = draw(set)
    expect(kept.now.selectedId).toBe(set.list[0].id)
    fireEvent.click(part('styles'))
    act(() => kept.now.select(null))
    expect(kept.now.selectedId).toBeNull()
    fireEvent.click(part('piece'))
    expect(kept.now.selectedId).toBe(set.list[0].id)
    expect(part('piece').textContent).toBe('In piece2')
  })

  it('takes a visual out from its row', () => {
    const { store, container } = draw(pieceOf({ kind: 'dot-screen' }, { kind: 'trails' }))
    expectDescribed(container)
    fireEvent.click(screen.getAllByTestId('visual-row-remove')[1])
    expect(store.visuals.list.map((visual) => visual.kind)).toEqual(['dot-screen'])
    expect(store.labels).toEqual(['Remove Trails'])
  })

  it('opens the bars of the music into a list that says which knobs follow each', () => {
    const { container } = draw(pieceOf({ kind: 'dot-screen' }))
    expect(screen.queryByTestId('visual-music-list')).toBeNull()
    fireEvent.click(screen.getByTestId('visual-music-open'))
    const list = screen.getByTestId('visual-music-list')
    // Every thing the music has that a knob can follow; a visual's own stroke is read beside its knobs.
    const names = VISUAL_SOURCES.filter(({ id }) => id !== 'stroke').map(({ name }) => name)
    expect(within(list).getAllByRole('listitem').map((row) => row.textContent)).toEqual(names)
    const energy = within(list).getAllByRole('listitem')[names.indexOf('Energy dial')]
    expect(infoOf(energy)?.text).toContain('Followed by Dot screen: Glow.')
    expectDescribed(container)
    fireEvent.click(screen.getByTestId('visual-music-open'))
    expect(screen.queryByTestId('visual-music-list')).toBeNull()
  })

  it('reads the bars on frames: as long as what moves a knob is now', async () => {
    const reads = vi.spyOn(SILENCE, 'source').mockReturnValue(0.5)
    try {
      draw(pieceOf({ kind: 'dot-screen' }), { selectedId: 'v1' })
      const bar = screen.getByTestId('visual-music').querySelector<HTMLElement>('.al-live i')!
      await waitFor(() => expect(bar.style.transform).toBe('scaleY(0.500)'))
    } finally {
      reads.mockRestore()
    }
  })
})

describe('Pedals: the effects of the piece, and the ones that lie on the picture', () => {
  const ECHO = effectOf('echo-1', 'Tape Echo')
  const HALL = effectOf('hall-1', 'Hall', 'Rain', 0)
  const rows = () => screen.queryAllByTestId('pedal-row')
  const row = (id: string) => rows().find((each) => each.getAttribute('data-row-key') === id)!
  const pedalsOf = (store: TestStore) => store.visuals.pedals
  const knob = (id: string) => within(screen.getByTestId(`pedal-${id}`)).getByRole('slider')

  function drawPedals(visuals: VisualSet = emptyVisualSet(), effects: readonly PedalDevice[] = [ECHO, HALL]) {
    const view = draw(visuals, { effects })
    fireEvent.click(part('pedals'))
    return view
  }

  it('lists every effect with whose it is', () => {
    drawPedals()
    expect(partShown()).toBe('pedals')
    expect(rows().map((each) => each.textContent)).toEqual(['Tape EchoMaster', 'HallRain'])
    expect(rows().map((each) => each.getAttribute('aria-pressed'))).toEqual(['false', 'false'])
    expect(screen.queryByTestId('pedal-knobs')).toBeNull()
  })

  it('says so where the piece has no effect to lay', () => {
    drawPedals(emptyVisualSet(), [])
    expect(screen.getByTestId('pedal-none').textContent).toContain('No effects to lay yet')
    expect(rows()).toEqual([])
  })

  it('lays an effect on the picture at a press, in one step, and picks it', () => {
    const { store, kept } = drawPedals()
    fireEvent.click(row('hall-1'))
    expect(pedalsOf(store)).toEqual([{ device: 'hall-1', x: 0.2, y: 0.7, size: PEDAL_FIRST_SIZE, turn: -2 }])
    expect(store.labels).toEqual(['Lay pedal on the picture'])
    expect(kept.now.pickedPedal).toBe('hall-1')
    expect(row('hall-1').getAttribute('aria-pressed')).toBe('true')
    expect(row('hall-1').hasAttribute('data-on')).toBe(true)
    expect(within(screen.getByTestId('pedal-knobs')).getByText('Hall')).toBeTruthy()
  })

  it('picks the pedal that lies there at a press on its row, and lets go of it at the next', () => {
    const { store, kept } = drawPedals(layPedal(emptyVisualSet(), 'echo-1').set)
    fireEvent.click(row('echo-1'))
    expect(kept.now.pickedPedal).toBe('echo-1')
    fireEvent.click(row('echo-1'))
    expect(kept.now.pickedPedal).toBeNull()
    // Neither press is an edit of the piece.
    expect(store.labels).toEqual([])
  })

  it('takes the pedal of an effect that went from the piece off when another is laid', () => {
    const { store } = drawPedals(layPedal(emptyVisualSet(), 'gone-1').set)
    fireEvent.click(row('echo-1'))
    expect(pedalsOf(store).map((pedal) => pedal.device)).toEqual(['echo-1'])
    expect(store.labels).toHaveLength(1)
  })

  it('lays no more than a picture holds, and says why', () => {
    const many = Array.from({ length: VISUAL_PEDALS_MAX + 1 }, (_, index) => effectOf(`fx-${index}`, `Effect ${index}`, 'Master', index))
    let set = emptyVisualSet()
    for (const effect of many.slice(0, VISUAL_PEDALS_MAX)) set = layPedal(set, effect.id).set
    const { store } = drawPedals(set, many)
    const last = row(`fx-${VISUAL_PEDALS_MAX}`)
    expect(last.getAttribute('aria-disabled')).toBe('true')
    expect(infoOf(last)?.text).toBe(PEDALS_FULL_NOTE)
    fireEvent.click(last)
    expect(pedalsOf(store)).toHaveLength(VISUAL_PEDALS_MAX)
    expect(store.labels).toEqual([])
  })

  it('shows the picked pedal\'s place, size and turn, and takes it off the picture', () => {
    const { store } = drawPedals(layPedal(emptyVisualSet(), 'echo-1', { x: 0.25, y: 0.5, size: 0.5, turn: 10 }).set)
    fireEvent.click(row('echo-1'))
    expect(knob('across').getAttribute('aria-valuenow')).toBe('25')
    expect(knob('down').getAttribute('aria-valuenow')).toBe('50')
    expect(knob('size').getAttribute('aria-valuenow')).toBe('50')
    expect(knob('turn').getAttribute('aria-valuenow')).toBe('10')
    expect(knob('turn').getAttribute('aria-valuemax')).toBe(String(PEDAL_MOST_TURN))

    fireEvent.click(screen.getByTestId('pedal-lift'))
    expect(pedalsOf(store)).toEqual([])
    expect(store.labels).toEqual(['Take pedal off the picture'])
    // The effect is still listed, and nothing is picked under the list.
    expect(rows()).toHaveLength(2)
    expect(screen.queryByTestId('pedal-knobs')).toBeNull()
  })

  it('turns to Pedals when a pedal is picked elsewhere: on the picture, or by the agent', () => {
    const { kept } = draw(layPedal(pieceOf({ kind: VISUAL_STYLES[0].id }), 'echo-1').set, { effects: [ECHO, HALL] })
    expect(partShown()).toBe('piece')
    act(() => kept.now.pickPedal('echo-1'))
    expect(partShown()).toBe('pedals')
    expect(screen.getByTestId('pedal-knobs')).toBeTruthy()
  })

  it('describes every control of the part in the Info view', () => {
    const { container } = drawPedals(layPedal(emptyVisualSet(), 'echo-1').set)
    fireEvent.click(row('echo-1'))
    expect(undescribedControls(container)).toEqual([])
  })
})
