// @vitest-environment jsdom
//
// The bottom bar's two pickers: the Add effect cell at the end of a chain and
// the Instrument block's instrument and preset picker. They run on the real
// engine over the library's recording mocks, with small stand-in devices in
// its registry, so adding and loading go the way they do in the page: through
// the arrangement's document where the chain is in it.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, createEvent, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import type { DeviceChangeListener, DeviceDescriptor } from '@kieranklaassen/live-mix'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { DEVICE_SKINS, LiveMixProvider, findInfo } from '@kieranklaassen/live-mix/react'
import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'

import { standInFor } from '@/agent/testing-engine'
import { MASTER_LIMITER, MASTER_REVERB_DEVICE } from '@/audio/arrangement-score'
import type { LiveEngine } from '@/audio/live-engine'
import type { DeviceChannel } from '@/pages/live/device-strip'
import { EFFECT_DRAG_MIME, type EffectDragPayload } from '@/pages/live/effect-drag'
import EffectChain, { CHANNEL_FITS, pressSwapCell } from '@/pages/live/effect-picker'
import type { EffectPreview } from '@/pages/live/effect-presets'
import type { PresetPreview } from '@/pages/live/instrument-picker'
import InstrumentRack from '@/pages/live/instrument-rack'
import { MadeLibrary } from '@/pages/live/made-library'
import { RECENT_STORAGE_KEY, STARRED_STORAGE_KEY, resetPickPrefs } from '@/pages/live/pick-prefs'
import { tabStops } from '@/pages/live/picker'
import { SavedEffectPresetsProvider } from '@/pages/live/saved-effect-presets'

import { undescribedControls } from './info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(() => {
  cleanup()
  window.localStorage.clear()
  resetPickPrefs()
})

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, '../audio/engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
})

async function buildEngine() {
  const { LiveEngine } = await import('@/audio/live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
    // Every arrangement has the master's limiter, and node cannot load its module.
    register: (devices) => standInFor(devices, MASTER_LIMITER),
  })
  return { ctx, live }
}

const AMOUNT = { id: 0, name: 'Amount', min: 0, max: 1, default: 0.5, taper: 'linear', unit: '' } as const

/** A registry device that needs no module: a gain node with one knob, which tells when the knob moves. */
function registerFake(
  live: LiveEngine,
  ctx: MockAudioContext,
  id: string,
  name: string,
  category: DeviceDescriptor['category'],
  extra: Partial<DeviceDescriptor> = {},
) {
  // The engines of a test file share the library's registry.
  if (live.engine.devices.has(id)) live.engine.devices.unregister(id)
  live.engine.devices.register({
    id,
    name,
    kind: 'wasm',
    category,
    version: 1,
    params: { amount: AMOUNT },
    ...extra,
    create: async (_context, options) => {
      const node = ctx.createGain() as unknown as AudioNode
      let amount = options.params?.amount ?? AMOUNT.default
      const listeners = new Set<DeviceChangeListener>()
      return {
        id,
        input: node,
        output: node,
        params: { amount: AMOUNT },
        setParam: (_name: string, value: number) => {
          amount = value
          for (const listener of listeners) listener({ type: 'param', name: 'amount', value })
        },
        getParam: () => amount,
        onChange: (listener: DeviceChangeListener) => {
          listeners.add(listener)
          return () => listeners.delete(listener)
        },
        bypass: false,
        latencySec: 0,
        dispose: vi.fn(),
        noteOn: vi.fn(),
        noteOff: vi.fn(),
      }
    },
  })
}

const search = () => screen.getByTestId('pick-search') as HTMLInputElement
const type = (field: HTMLElement, value: string) => fireEvent.change(field, { target: { value } })
const press = (field: HTMLElement, key: string, shiftKey = false) =>
  act(async () => {
    fireEvent.keyDown(field, { key, shiftKey })
  })
/** The effect picker's rows, top to bottom, by registry id. */
const rows = () =>
  [...screen.getByTestId('pick-list').querySelectorAll('[role="option"]')].map((row) =>
    row.getAttribute('data-testid')!.replace('pick-row-', ''),
  )
const cursorRow = () =>
  screen.getByTestId('pick-list').querySelector('[role="option"][aria-selected="true"]')?.getAttribute('data-testid')
/** The rows under a group's head. */
const groupRows = (key: string) =>
  [...screen.getByTestId(`pick-group-${key}`).parentElement!.querySelectorAll('[role="option"]')].map((row) =>
    row.getAttribute('data-testid')!.replace('pick-row-', ''),
  )

/** What a list is asked to bring into view while `run` goes on. jsdom has no scrollIntoView and lays nothing out: this is the asking. */
function askedIntoView(run: () => void): Element[] {
  const asked: Element[] = []
  const before = Element.prototype.scrollIntoView
  Element.prototype.scrollIntoView = function (this: Element) {
    asked.push(this)
  }
  try {
    run()
  } finally {
    Element.prototype.scrollIntoView = before
  }
  return asked
}
/** The heads pinned at a list's top that the list keeps no room under when a row is brought into view: the stylesheet gives that room to `.al-pick__list` holding a head that says it is pinned. */
const headsWithNoRoom = (list: HTMLElement) =>
  [...list.querySelectorAll<HTMLElement>('.sticky')]
    .filter((head) => !head.hasAttribute('data-pinned-head') || !list.classList.contains('al-pick__list'))
    .map((head) => head.textContent)
/** Where the cursor is among a list's rows. */
const cursorAt = (list: HTMLElement) =>
  [...list.querySelectorAll('[role="option"]')].findIndex((row) => row.getAttribute('aria-selected') === 'true')

const CHAINS = {
  instrument: { label: 'Keys', after: 'Sine' },
  master: { label: 'Master', after: undefined },
  input: { label: 'Mic', after: undefined },
} as const

/** A channel's chain with its Add effect cell, as the device strip draws it; with `made`, as the page that keeps saved presets does. */
function Chain({
  live,
  channel,
  preview = null,
  made,
}: {
  live: LiveEngine
  channel: keyof typeof CHAINS
  preview?: EffectPreview | null
  made?: MadeLibrary
}) {
  const effects = (
    <EffectChain
      // The master is drawn as its effects alone, its plate the first of them: nothing is pinned in front.
      strip={channel === 'master' ? live.masterEffects : channel === 'input' ? live.input : live.synth}
      live={live}
      channel={channel satisfies DeviceChannel}
      channelLabel={CHAINS[channel].label}
      after={CHAINS[channel].after}
      preview={preview}
      data-testid={`${channel}-chain`}
    />
  )
  // The kit tells the master's chain by the engine's own master, so that chain is handed the engine whose master is its effects.
  const chain =
    channel === 'master' ? (
      <LiveMixProvider engine={live.effectsEngine} arbiter={live.arbiter}>
        {effects}
      </LiveMixProvider>
    ) : (
      effects
    )
  return (
    <LiveMixProvider engine={live.engine} arbiter={live.arbiter}>
      {made ? (
        // The effects here are the test engine's own, some under an id the app has an effect of another make for.
        <SavedEffectPresetsProvider made={made} describe={(id) => live.engine.devices.get(id)}>
          {chain}
        </SavedEffectPresetsProvider>
      ) : (
        chain
      )}
    </LiveMixProvider>
  )
}

/** The engine with three effects of its own kinds, one of them with presets and a description. */
async function withEffects() {
  const made = await buildEngine()
  registerFake(made.live, made.ctx, 'repeat', 'Repeat', 'delay', {
    description: 'Repeats what it is given.',
    presets: { Slap: { amount: 0.2 }, Dub: { amount: 0.8 } },
  })
  registerFake(made.live, made.ctx, 'qwert', 'Qwert', 'dynamics')
  registerFake(made.live, made.ctx, 'fuzz', 'Fuzz', 'drive')
  return made
}

const insertable = (live: LiveEngine) =>
  live.engine.devices.list().filter((d) => d.category !== 'instrument' && !d.unavailable)

describe('The Add effect picker', () => {
  it('opens from the cell as a dialog with the search focused, and counts every effect', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    const cell = screen.getByTestId('instrument-chain-add')
    expect(cell.getAttribute('title')).toContain('Keys')
    fireEvent.click(cell)
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    const panel = screen.getByRole('dialog', { name: 'Add an effect to Keys' })
    expect(panel.id).toBe(cell.getAttribute('aria-controls'))
    expect(document.activeElement).toBe(search())
    expect(search().getAttribute('placeholder')).toBe('Search effects')
    // Every effect of the registry, counted there and not written down.
    const total = insertable(live).length
    expect(rows()).toHaveLength(total)
    expect(screen.getByTestId('pick-search-count').textContent).toBe(String(total))
    expect(screen.getByTestId('instrument-chain-add-context-all').textContent).toBe('All')
    // The results are a listbox the search field drives.
    const list = screen.getByRole('listbox', { name: 'Effects' })
    expect(search().getAttribute('aria-controls')).toBe(list.id)
    expect(search().getAttribute('aria-activedescendant')).toBe(list.querySelector('[aria-selected="true"]')!.id)
    // Nothing of a plug-in host here, so no chips for it.
    expect(screen.queryByTestId('instrument-chain-add-context-builtin')).toBeNull()
  })

  it('narrows as a name is typed, lights the letters it found and counts what is left', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    type(search(), 'qwe')
    expect(rows()).toEqual(['qwert'])
    expect(screen.getByTestId('pick-search-count').textContent).toBe(`1 of ${insertable(live).length}`)
    const found = screen.getByTestId('pick-row-qwert').querySelector('mark')!
    expect(found.textContent).toBe('Qwe')
    // The kinds count what the search leaves; one with nothing cannot be pressed.
    const kind = (name: string) => screen.getByTestId(`instrument-chain-add-kind-${name}`) as HTMLButtonElement
    expect(kind('dynamics').textContent).toBe('Dynamics1')
    expect(kind('dynamics').disabled).toBe(false)
    expect(kind('delay').textContent).toBe('Delay0')
    expect(kind('delay').disabled).toBe(true)
  })

  it('narrows to a kind with its chip, and clears it with a second click', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const all = rows().length
    const drive = screen.getByTestId('instrument-chain-add-kind-drive')
    const drives = insertable(live).filter((d) => d.category === 'drive').map((d) => d.id)
    expect(drive.textContent).toBe(`Drive${drives.length}`)
    fireEvent.click(drive)
    expect(drive.getAttribute('aria-pressed')).toBe('true')
    expect(rows().sort()).toEqual([...drives].sort())
    fireEvent.click(drive)
    expect(drive.getAttribute('aria-pressed')).toBe('false')
    expect(rows()).toHaveLength(all)
  })

  it('marks the kind of the row in hand beside the list, which is not one the list is narrowed to', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const marked = () => [...document.querySelectorAll<HTMLElement>('.al-pick__rail > [data-here]')].map((chip) => chip.dataset.testid)
    fireEvent.click(screen.getByTestId('pick-row-qwert'))
    expect(marked()).toEqual(['instrument-chain-add-kind-dynamics'])
    expect(screen.getByTestId('instrument-chain-add-kind-dynamics').getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(screen.getByTestId('pick-row-repeat'))
    expect(marked()).toEqual(['instrument-chain-add-kind-delay'])
    // Narrowed to a kind, that one is on, and no other mark is needed.
    fireEvent.click(screen.getByTestId('instrument-chain-add-kind-delay'))
    expect(marked()).toEqual([])
    expect(screen.getByTestId('instrument-chain-add-kind-delay').getAttribute('aria-pressed')).toBe('true')
  })

  it('puts the kinds that suit the channel first and the others under them, until the tick is taken off', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="master" />)
    fireEvent.click(screen.getByTestId('master-chain-add'))
    const chip = screen.getByTestId('master-chain-add-for')
    expect(chip.textContent).toBe('Fits a master first')
    expect(chip.getAttribute('aria-pressed')).toBe('true')
    // It sorts and hides nothing: a tick at the end of the row, apart from the chips that narrow the list.
    expect(chip.classList.contains('lm-tick')).toBe(true)
    expect(screen.getByRole('button', { name: 'All' }).classList.contains('lm-tick')).toBe(false)
    expect(chip.parentElement!.classList.contains('al-pick__chips-end')).toBe(true)
    const fits = new Set<string>(CHANNEL_FITS.master)
    const all = insertable(live)
    // The dynamics suit a master, the delay does not: both are listed, each under its own kind, the one that suits first.
    expect(groupRows('kind:Dynamics')).toContain('qwert')
    expect(groupRows('kind:Delay')).toContain('repeat')
    const suits = rows().map((id) => fits.has(all.find((d) => d.id === id)!.category))
    expect(suits).toEqual([...suits].sort((a, b) => Number(b) - Number(a)))
    expect(rows()).toHaveLength(all.length)
    // Under the name of its kind a row has its own name alone.
    expect(screen.getByTestId('pick-row-qwert').textContent).not.toContain('Dynamics')
    // Off, the kinds are in their plain order.
    const before = rows()
    fireEvent.click(chip)
    expect(groupRows('kind:Delay')).toContain('repeat')
    expect(rows()).not.toEqual(before)
    expect(rows()).toHaveLength(all.length)
  })

  it('keeps the picked effect\'s name and the cell that adds it under the list on a narrow panel', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="master" />)
    fireEvent.click(screen.getByTestId('master-chain-add'))
    type(search(), 'repeat')
    const detail = screen.getByTestId('pick-detail')
    // A phone's panel has no room for the list and the detail side by side, and a finger has no return key:
    // the detail goes under the list and keeps its first row (the name) and its last (the action).
    const sheet = await readFile(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/over.css'), 'utf8')
    const start = sheet.indexOf('@container (max-width: 479px) {')
    const narrow = sheet.slice(start, sheet.indexOf('\n}\n', start))
    expect(detail.parentElement?.className).toBe('al-pick__body')
    expect(narrow).toMatch(/\.al-pick__body:not\(\.al-pick__body--two\) \{\s*flex-direction: column;/)
    expect(detail.className).toBe('al-pick__detail')
    expect(narrow).toMatch(/\.al-pick__detail > :not\(:first-child, :last-child\),[^{}]*\{\s*display: none;/)
    expect(detail.firstElementChild?.textContent).toContain('Repeat')
    expect(detail.lastElementChild?.contains(screen.getByTestId('pick-action'))).toBe(true)
    // The line about Shift and Return is for a keyboard.
    const hint = [...detail.querySelectorAll('p')].find((line) => line.textContent?.includes('adds and stays open'))
    expect(hint?.parentElement?.className).toBe('al-pick__does')
    expect(narrow).toMatch(/\.al-pick__does > :not\(\.al-pick__action\) \{\s*display: none;/)
  })

  it('shows the row under the cursor: kind, description where there is one, controls and presets', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="master" />)
    fireEvent.click(screen.getByTestId('master-chain-add'))
    type(search(), 'repeat')
    const detail = screen.getByTestId('pick-detail')
    expect(detail.textContent).toContain('Repeat')
    expect(detail.textContent).toContain('Delay · built in')
    expect(detail.textContent).toContain('Repeats what it is given.')
    expect(detail.textContent).toContain('ControlsAmount')
    expect(detail.textContent).toContain('Presets2')
    expect(within(detail).getAllByRole('listitem').map((item) => item.textContent)).toEqual(['Slap', 'Dub'])
    // One with no description and no presets shows neither, and nothing made up in their place.
    type(search(), 'qwert')
    expect(detail.textContent).toContain('Dynamics · built in')
    expect(detail.textContent).not.toContain('Presets')
    expect(detail.querySelector('ul')).toBeNull()
    // The action says where the effect goes: on the master, in front of the limiter.
    expect(screen.getByTestId('pick-action').textContent).toBe('Add before Ambient Limiter')
    // The info view says the same, where a chain with no limiter says "the end of the chain".
    expect(findInfo(screen.getByTestId('pick-action'))?.entry.text).toContain(
      'in front of Ambient Limiter, which stays the last thing the sound passes',
    )
    expect(findInfo(screen.getByTestId('master-chain-add'))?.entry.text).not.toContain('the end of the Master chain')
    expect(detail.textContent).toContain('adds and stays open')
  })

  it('shows an effect\'s plate colour on its row and on the head of what is picked', async () => {
    const { live, ctx } = await withEffects()
    // An effect the library has a look for, by its id.
    registerFake(live, ctx, 'shimmer', 'Shimmer', 'reverb')
    render(<Chain live={live} channel="master" />)
    fireEvent.click(screen.getByTestId('master-chain-add'))
    const plate = DEVICE_SKINS.shimmer.plate
    const painted = (el: HTMLElement) => el.style.background !== ''
    expect(painted(screen.getByTestId('pick-plate-shimmer'))).toBe(true)
    // One without a look of its own keeps an empty square, so the names stay in one line.
    expect(painted(screen.getByTestId('pick-plate-qwert'))).toBe(false)
    type(search(), 'shimmer')
    const head = screen.getByTestId('pick-detail-head')
    expect(painted(head)).toBe(true)
    expect(plate).toMatch(/^#[0-9a-f]{6}$/)
    type(search(), 'qwert')
    expect(painted(screen.getByTestId('pick-detail-head'))).toBe(false)
  })

  it('finds an effect by a control of its own, and says which', async () => {
    const { live, ctx } = await withEffects()
    registerFake(live, ctx, 'wobble', 'Wobble', 'modulation', {
      params: { amount: { ...AMOUNT, name: 'Flutter depth' } },
    })
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    type(search(), 'flutter')
    expect(groupRows('deep')).toContain('wobble')
    expect(screen.getByTestId('pick-group-deep').textContent).toContain('Found in a control')
    expect(screen.getByTestId('pick-found-wobble').textContent).toContain('Flutter depth')
    expect(screen.getByTestId('pick-found-wobble').querySelector('mark')!.textContent).toBe('Flutter')
  })

  it('walks the rows with the arrows, and return adds the one under the cursor and closes', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    const cell = screen.getByTestId('instrument-chain-add')
    fireEvent.click(cell)
    const order = rows()
    expect(cursorRow()).toBe(`pick-row-${order[0]}`)
    await press(search(), 'ArrowDown')
    await press(search(), 'ArrowDown')
    expect(cursorRow()).toBe(`pick-row-${order[2]}`)
    await press(search(), 'ArrowUp')
    expect(cursorRow()).toBe(`pick-row-${order[1]}`)
    expect(search().getAttribute('aria-activedescendant')).toBe(screen.getByTestId(`pick-row-${order[1]}`).id)
    // At the top the cursor stays.
    await press(search(), 'ArrowUp')
    await press(search(), 'ArrowUp')
    expect(cursorRow()).toBe(`pick-row-${order[0]}`)

    type(search(), 'repeat')
    await press(search(), 'Enter')
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    expect(document.activeElement).toBe(cell)
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat']))
    // In the arrangement, so saved, and one undo takes it off.
    const saved = () => live.document.score.tracks.find((track) => track.id === 'synth')!.strip.inserts
    expect(saved().map((device) => device.deviceId)).toEqual(['repeat'])
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(live.synth.strip.inserts).toEqual([])
  })

  it('keeps the panel open on shift and return, to add one after another', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    type(search(), 'repeat')
    await press(search(), 'Enter', true)
    expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat']))
    // The action now names the effect that was just added.
    type(search(), 'fuzz')
    expect(screen.getByTestId('pick-action').textContent).toBe('Add after Repeat')
    await press(search(), 'Enter', true)
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat', 'fuzz']))
    expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
  })

  it('adds on a double-click and on the action, and names an empty chain plainly', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    expect(screen.getByTestId('pick-action').textContent).toBe('Add to Mic')
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId('pick-row-qwert'))
    })
    expect(screen.queryByTestId('input-chain-add-panel')).toBeNull()
    // The mic's chain is in the arrangement, like every other: the engine makes the device from it.
    await waitFor(() => expect(live.input.strip.inserts.map((d) => d.id)).toEqual(['qwert']))
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-repeat'))
    expect(cursorRow()).toBe('pick-row-repeat')
    expect(live.input.strip.inserts).toHaveLength(1)
    await act(async () => {
      fireEvent.click(screen.getByTestId('pick-action'))
    })
    await waitFor(() => expect(live.input.strip.inserts.map((d) => d.id)).toEqual(['qwert', 'repeat']))
  })

  it('says so when an effect cannot be made, and leaves the chain as it was', async () => {
    const { live, ctx } = await withEffects()
    registerFake(live, ctx, 'broken', 'Broken', 'drive')
    const broken = live.engine.devices.describe('broken')
    live.engine.devices.register(
      { ...broken, create: () => Promise.reject(new Error('no module')) },
      { replace: true },
    )
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    type(search(), 'broken')
    await press(search(), 'Enter')
    await waitFor(() =>
      expect(screen.getByTestId('input-chain-add-error').textContent).toBe(
        'Broken could not be loaded here, so it makes no sound. Undo takes it out of the piece.',
      ),
    )
    expect(live.input.strip.inserts).toEqual([])
    expect((screen.getByTestId('input-chain-add') as HTMLButtonElement).disabled).toBe(false)
    // It is written in the arrangement all the same, and undo takes it out.
    expect(live.document.canUndo).toBe(true)
    live.document.undo()
    await live.whenRendered()
    expect(live.document.canUndo).toBe(false)
  })

  it('says nothing of an effect that was undone before the engine had made it', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    type(search(), 'repeat')
    // Return, and undo while the effect is still being made: the piece no longer holds it once the chain is drawn.
    await act(async () => {
      fireEvent.keyDown(search(), { key: 'Enter' })
      live.document.undo()
      await live.whenRendered()
    })
    expect(live.input.strip.inserts).toEqual([])
    expect(live.document.score.tracks.find((track) => track.id === 'input')!.strip.inserts).toEqual([])
    expect(screen.queryByTestId('input-chain-add-error')).toBeNull()
  })

  it('does not say an effect could not be made because another left the chain as it was added', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    type(search(), 'qwert')
    await press(search(), 'Enter')
    await waitFor(() => expect(live.input.strip.inserts.map((d) => d.id)).toEqual(['qwert']))
    fireEvent.click(screen.getByTestId('input-chain-add'))
    type(search(), 'repeat')
    // Qwert is taken back and the graph has not caught up when Repeat is added (it may be seconds
    // behind, making a plug-in on another channel): the chain is no longer after than it was, and has the effect.
    await act(async () => {
      live.document.undo()
      fireEvent.keyDown(search(), { key: 'Enter' })
      await live.whenRendered()
    })
    expect(live.input.strip.inserts.map((d) => d.id)).toEqual(['repeat'])
    expect(screen.queryByTestId('input-chain-add-error')).toBeNull()
  })

  it('closes on escape with the focus back on the cell, and on a press outside', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    const cell = screen.getByTestId('instrument-chain-add')
    fireEvent.click(cell)
    await press(search(), 'Escape')
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    expect(cell.getAttribute('aria-expanded')).toBe('false')
    expect(document.activeElement).toBe(cell)
    fireEvent.click(cell)
    // A press inside keeps it.
    fireEvent.pointerDown(screen.getByTestId('pick-detail'))
    expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
    fireEvent.pointerDown(document.body)
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    expect(live.synth.strip.inserts).toEqual([])
  })

  it('sends a letter typed anywhere in the panel to the search field, and keeps the page’s keys out', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const pageKeys = vi.fn()
    window.addEventListener('keydown', pageKeys)
    try {
      const chip = screen.getByTestId('instrument-chain-add-context-all')
      // All is no narrowing: it is lifted where a chip that narrows the list is filled.
      expect(chip.hasAttribute('data-neutral')).toBe(true)
      chip.focus()
      expect(document.activeElement).toBe(chip)
      fireEvent.keyDown(chip, { key: 'e' })
      expect(document.activeElement).toBe(search())
      // The letter the chip took starts the query: none of it is lost.
      expect(search().value).toBe('e')
      // Space on a chip presses the chip; return there is the chip's too.
      chip.focus()
      fireEvent.keyDown(chip, { key: ' ' })
      expect(document.activeElement).toBe(chip)
      await press(chip, 'Enter')
      expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
      expect(live.synth.strip.inserts).toEqual([])
      expect(pageKeys).not.toHaveBeenCalled()
    } finally {
      window.removeEventListener('keydown', pageKeys)
    }
  })

  it('keeps Tab in the panel: past its last control to the first, and back from the first to the last', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const stops = tabStops(screen.getByTestId('instrument-chain-add-panel'))
    const first = stops[0]
    const last = stops[stops.length - 1]
    expect(stops.length).toBeGreaterThan(2)
    expect(stops).toContain(search())
    // Back from the first control: the browser would go to the page before the panel.
    const back = createEvent.keyDown(first, { key: 'Tab', shiftKey: true })
    fireEvent(first, back)
    expect(back.defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(last)
    // On from the last: the page after the panel.
    const on = createEvent.keyDown(last, { key: 'Tab' })
    fireEvent(last, on)
    expect(on.defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(first)
    // Between two controls of the panel Tab is the browser's own.
    const within = createEvent.keyDown(stops[1], { key: 'Tab' })
    fireEvent(stops[1], within)
    expect(within.defaultPrevented).toBe(false)
    expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
  })

  it('opens with the cursor’s row brought into view, clear of the pinned heads, and moves a page on the page keys', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    const asked = askedIntoView(() => fireEvent.click(screen.getByTestId('instrument-chain-add')))
    const list = screen.getByTestId('pick-list')
    const row = document.getElementById(search().getAttribute('aria-activedescendant')!)!
    expect(row.getAttribute('aria-selected')).toBe('true')
    expect(asked).toContain(row)
    expect(headsWithNoRoom(list)).toEqual([])
    // Nothing is laid out here, so a page is ten rows; the cursor stops at both ends.
    const last = rows().length - 1
    expect(cursorAt(list)).toBe(0)
    await press(search(), 'PageDown')
    expect(cursorAt(list)).toBe(Math.min(10, last))
    for (let pages = 0; pages * 10 < last; pages++) await press(search(), 'PageDown')
    expect(cursorAt(list)).toBe(last)
    await press(screen.getByTestId('pick-action'), 'PageUp')
    expect(cursorAt(list)).toBe(Math.max(0, last - 10))
  })

  it('goes on with Tab from its list to the control after it, and back to the one before it', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const panel = screen.getByTestId('instrument-chain-add-panel')
    const list = screen.getByTestId('pick-list')
    const stops = tabStops(panel)
    // The list is no stop of its own. A browser that makes one of it sends the key from there.
    expect(stops).not.toContain(list)
    const after = stops.findIndex((stop) => list.compareDocumentPosition(stop) & Node.DOCUMENT_POSITION_FOLLOWING)
    expect(after).toBeGreaterThan(0)
    const on = createEvent.keyDown(list, { key: 'Tab' })
    fireEvent(list, on)
    expect(on.defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(stops[after])
    const back = createEvent.keyDown(list, { key: 'Tab', shiftKey: true })
    fireEvent(list, back)
    expect(back.defaultPrevented).toBe(true)
    expect(document.activeElement).toBe(stops[after - 1])
    // The controls after the list are reached: the action at the foot is the last of them.
    expect(stops[stops.length - 1]).toBe(screen.getByTestId('pick-action'))
    expect(list.compareDocumentPosition(stops[stops.length - 1]) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
  })

  it('keeps the keys when a star taken off under Starred takes the focused row out of the list', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    fireEvent.click(screen.getByTestId('pick-star-fuzz'))
    fireEvent.click(screen.getByTestId('instrument-chain-add-context-starred'))
    expect(rows()).toEqual(['fuzz'])
    // The press is on the star, which takes the focus and keeps the click to itself.
    const star = screen.getByTestId('pick-star-fuzz')
    star.focus()
    fireEvent.click(star)
    expect(rows()).toEqual([])
    expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
    expect(document.activeElement).toBe(search())
  })

  it('stars a row without picking it, lists it under Starred, and remembers it', async () => {
    const { live } = await withEffects()
    const { unmount } = render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const star = () => screen.getByTestId('pick-star-repeat')
    expect(star().getAttribute('aria-pressed')).toBe('false')
    expect(star().getAttribute('title')).toContain('Star Repeat')
    fireEvent.click(star())
    expect(star().getAttribute('aria-pressed')).toBe('true')
    // The star did not add the effect or close the panel.
    expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
    expect(live.synth.strip.inserts).toEqual([])
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toEqual(['device:repeat'])

    const starred = screen.getByTestId('instrument-chain-add-context-starred')
    expect(starred.textContent).toBe('Starred1')
    fireEvent.click(starred)
    expect(starred.getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('instrument-chain-add-context-all').getAttribute('aria-pressed')).toBe('false')
    expect(rows()).toEqual(['repeat'])
    expect(screen.getByTestId('pick-search-count').textContent).toBe(`1 of ${insertable(live).length}`)
    // The star in the detail is the same star: off there, the row leaves Starred.
    fireEvent.click(screen.getByTestId('pick-detail-star'))
    expect(rows()).toEqual([])
    expect(screen.getByTestId('pick-empty').textContent).toContain('Nothing starred yet')
    // Pressing the chip again goes back to everything.
    fireEvent.click(starred)
    expect(screen.getByTestId('instrument-chain-add-context-all').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(star())

    // A new visit reads the star back from the browser's storage.
    unmount()
    resetPickPrefs()
    render(<Chain live={live} channel="master" />)
    fireEvent.click(screen.getByTestId('master-chain-add'))
    expect(star().getAttribute('aria-pressed')).toBe('true')
  })

  it('lists what was added lately under Recent, and what the piece already uses under In this piece', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const piece = () => screen.getByTestId('instrument-chain-add-context-piece')
    // The plate and the limiter on the master are in every piece from the start.
    expect(piece().textContent).toBe('In this piece2')
    expect(screen.getByTestId('instrument-chain-add-context-recent').textContent).toBe('Recent')
    type(search(), 'repeat')
    await press(search(), 'Enter')
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat']))
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual(['device:repeat'])

    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    expect(piece().textContent).toBe('In this piece3')
    fireEvent.click(piece())
    // What suits the keys first, a reverb before a delay, then the rest.
    expect(rows()).toEqual([MASTER_REVERB_DEVICE, 'repeat', 'ambient-limiter'])
    const recent = screen.getByTestId('instrument-chain-add-context-recent')
    expect(recent.textContent).toBe('Recent1')
    fireEvent.click(recent)
    // One filter at a time.
    expect(piece().getAttribute('aria-pressed')).toBe('false')
    expect(rows()).toEqual(['repeat'])
  })

  it('offers the built-in ones and the plug-ins apart once a plug-in is registered', async () => {
    const { live, ctx } = await withEffects()
    registerFake(live, ctx, 'native:VST3-Hall-1', 'Hall of Fakes', 'plugin')
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    const total = insertable(live).length
    expect(screen.getByTestId('instrument-chain-add-context-builtin').textContent).toBe(`Built in${total - 1}`)
    fireEvent.click(screen.getByTestId('instrument-chain-add-context-format:Plug-ins'))
    expect(rows()).toEqual(['native:VST3-Hall-1'])
    expect(screen.getByTestId('pick-detail').textContent).toContain('Plug-in')
    expect(screen.getByTestId('pick-detail').textContent).not.toContain('built in')
  })
})

// The swap cell and what is dragged in ------------------------------------------------

/** The Keys chain with these effects on it, in this order. */
async function keysWith(...ids: string[]) {
  const made = await withEffects()
  for (const deviceId of ids) await made.live.addEffect('instrument', { deviceId })
  return made
}

const keysChain = (live: LiveEngine) => live.synth.strip.inserts.map((device) => device.id)
const swapCell = (index: number, chain = 'instrument') =>
  screen.getByTestId(`${chain}-chain-swap-${index}`) as HTMLButtonElement

describe('The swap cell on an effect', () => {
  it('stands among each effect\'s tools, and opens the list aimed at that effect', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    const cell = swapCell(0)
    expect(cell.getAttribute('aria-label')).toBe('Swap Repeat for another effect')
    expect(cell.getAttribute('title')).toBe('Swap Repeat for another effect (Q)')
    expect(swapCell(1).getAttribute('aria-label')).toBe('Swap Fuzz for another effect')
    // Among the tools of its plate, in front of the cell that takes the effect off.
    expect(cell.closest('.lm-plate__tools')).not.toBeNull()
    expect(findInfo(cell)?.entry.title).toBe('Swap effect')
    expect(findInfo(cell)?.entry.text).toContain('takes its place in the Keys chain')
    expect(findInfo(cell)?.entry.text).toContain('Q')

    fireEvent.click(cell)
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    expect(swapCell(1).getAttribute('aria-expanded')).toBe('false')
    // The Add effect cell is not what opened it.
    expect(screen.getByTestId('instrument-chain-add').getAttribute('aria-expanded')).toBe('false')
    expect(screen.getByRole('dialog', { name: 'Swap Repeat for another effect' })).toBeTruthy()
    expect(document.activeElement).toBe(search())
    type(search(), 'qwert')
    expect(screen.getByTestId('pick-action').textContent).toBe('Swap in for Repeat')
    expect(findInfo(screen.getByTestId('pick-action'))?.entry.text).toContain('in the place of Repeat')
    // One place, so nothing to keep the list open for: no line about Shift and Return.
    expect(screen.getByTestId('pick-detail').textContent).not.toContain('keeps this open')
  })

  it('puts the picked effect in that place on Return, and one undo brings the old one back as it was', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    // A knob turned, as the kit writes it: into the piece.
    await act(async () => {
      live.arbiter.apply({
        type: 'device.setParams',
        device: live.arbiter.deviceIdFor(live.synth.strip.inserts[0])!,
        params: { amount: 0.9 },
      })
      await live.whenRendered()
    })
    expect(live.synth.strip.inserts[0].getParam('amount')).toBe(0.9)
    fireEvent.click(swapCell(0))
    type(search(), 'qwert')
    await press(search(), 'Enter')
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    await waitFor(() => expect(keysChain(live)).toEqual(['qwert', 'fuzz']))
    const saved = () =>
      live.document.score.tracks.find((track) => track.id === 'synth')!.strip.inserts.map((device) => device.deviceId)
    expect(saved()).toEqual(['qwert', 'fuzz'])
    // The cell of the effect now there is not lit: the list is closed.
    expect(swapCell(0).getAttribute('aria-label')).toBe('Swap Qwert for another effect')
    expect(swapCell(0).getAttribute('aria-expanded')).toBe('false')
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(keysChain(live)).toEqual(['repeat', 'fuzz'])
    expect(live.synth.strip.inserts[0].getParam('amount')).toBe(0.9)
  })

  it('leaves the keys on the swap cell of the effect that came in, not on the page', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    const old = swapCell(0)
    old.focus()
    fireEvent.click(old)
    type(search(), 'qwert')
    await press(search(), 'Enter')
    await waitFor(() => expect(keysChain(live)).toEqual(['qwert', 'fuzz']))
    // The cell the list hung off went with the old effect.
    await waitFor(() => expect(old.isConnected).toBe(false))
    await waitFor(() => expect(document.activeElement).toBe(swapCell(0)))
    expect(swapCell(0).closest('[data-lm-refocus]')).toBeNull()
  })

  it('leaves the keys in the chain when the cross is pressed by keys: on the next cross, at last on the cell that adds', async () => {
    const { live } = await keysWith('repeat', 'fuzz', 'qwert')
    render(<Chain live={live} channel="instrument" />)
    const crosses = () => [...screen.getByTestId('instrument-chain').querySelectorAll<HTMLElement>('.lm-device__remove')]
    const names = () => crosses().map((cross) => cross.getAttribute('aria-label'))
    const before = names()
    expect(before).toHaveLength(3)
    // The middle one, by keys: a click no pointer made.
    const middle = crosses()[1]
    middle.focus()
    await act(async () => fireEvent.click(middle))
    await waitFor(() => expect(keysChain(live)).toEqual(['repeat', 'qwert']))
    await waitFor(() => expect(middle.isConnected).toBe(false))
    // The effect that moved into its place.
    await waitFor(() => expect(document.activeElement?.getAttribute('aria-label')).toBe(before[2]))
    expect(document.activeElement?.closest('[data-lm-refocus]')).toBeNull()
    // The last of the chain: the one before it.
    await act(async () => fireEvent.click(document.activeElement as HTMLElement))
    await waitFor(() => expect(keysChain(live)).toEqual(['repeat']))
    await waitFor(() => expect(document.activeElement?.getAttribute('aria-label')).toBe(before[0]))
    // The only one: the cell that adds.
    await act(async () => fireEvent.click(document.activeElement as HTMLElement))
    await waitFor(() => expect(keysChain(live)).toEqual([]))
    await waitFor(() => expect(document.activeElement).toBe(screen.getByTestId('instrument-chain-add')))
  })

  it('leaves the keys on the next cross also after a move cell was pressed where it moved nothing', async () => {
    const { live } = await keysWith('repeat', 'fuzz', 'qwert')
    render(<Chain live={live} channel="instrument" />)
    const still = { detail: 1, clientX: 40, clientY: 10 }
    const later = () => screen.getByTestId('instrument-chain-later-0')
    const step = async () => {
      await act(async () => {
        fireEvent.click(later(), still)
        await live.whenRendered()
      })
    }
    // Repeat is stepped to the chain's end by two presses where the pointer is.
    await step()
    await waitFor(() => expect(keysChain(live)).toEqual(['fuzz', 'repeat', 'qwert']))
    await step()
    await waitFor(() => expect(keysChain(live)).toEqual(['fuzz', 'qwert', 'repeat']))
    // A third press there, with the keys on the cell under the pointer: nothing moves.
    later().focus()
    await step()
    expect(keysChain(live)).toEqual(['fuzz', 'qwert', 'repeat'])
    // Later the cross of the middle effect, by keys: the kit has no move cell left to hand the keys to.
    const crosses = () => [...screen.getByTestId('instrument-chain').querySelectorAll<HTMLElement>('.lm-device__remove')]
    const last = crosses()[2].getAttribute('aria-label')
    const middle = crosses()[1]
    middle.focus()
    await act(async () => fireEvent.click(middle))
    await waitFor(() => expect(keysChain(live)).toEqual(['fuzz', 'repeat']))
    await waitFor(() => expect(middle.isConnected).toBe(false))
    await waitFor(() => expect(document.activeElement?.getAttribute('aria-label')).toBe(last))
  })

  it('leaves the focus alone when the cross is pressed by the pointer', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    const cross = screen.getByTestId('instrument-chain').querySelector<HTMLElement>('.lm-device__remove')!
    cross.focus()
    await act(async () => fireEvent.click(cross, { detail: 1 }))
    await waitFor(() => expect(keysChain(live)).toEqual(['fuzz']))
    await waitFor(() => expect(cross.isConnected).toBe(false))
    await act(async () => new Promise((done) => setTimeout(done, 80)))
    expect(document.activeElement).toBe(document.body)
  })

  it('takes Return held on a cell of the chain for one press, the kit’s own cells too', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    const cells = [swapCell(1), ...screen.getByTestId('instrument-chain').querySelectorAll<HTMLElement>('button')]
    expect(cells.length).toBeGreaterThan(3)
    for (const cell of cells) {
      // The first is the cell's own press; a repeat is kept from pressing it again.
      expect(fireEvent.keyDown(cell, { key: 'Enter', repeat: true }), cell.getAttribute('aria-label') ?? cell.className).toBe(false)
    }
    expect(fireEvent.keyDown(swapCell(1), { key: 'Enter' }), 'first').toBe(true)
    // Space is pressed when it comes up, so a held one is one press already.
    expect(fireEvent.keyDown(swapCell(1), { key: ' ', repeat: true }), 'space').toBe(true)
    expect(keysChain(live)).toEqual(['repeat', 'fuzz'])
  })

  it('says nothing of a swap that was undone before the engine had made the new effect', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(swapCell(0))
    type(search(), 'qwert')
    await act(async () => {
      fireEvent.keyDown(search(), { key: 'Enter' })
      live.document.undo()
      await live.whenRendered()
    })
    // Repeat is back where it was, and nothing failed to load.
    expect(keysChain(live)).toEqual(['repeat', 'fuzz'])
    expect(screen.queryByTestId('instrument-chain-add-error')).toBeNull()
  })

  it('does not say a swapped-in effect could not be made because another left the chain in front of it', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(swapCell(1))
    type(search(), 'qwert')
    // Repeat is taken off and the graph has not caught up when Fuzz is swapped: Qwert ends one place up.
    await act(async () => {
      live.document.apply({
        type: 'device.remove',
        id: live.arbiter.deviceIdFor(live.synth.strip.inserts[0])!,
      })
      fireEvent.keyDown(search(), { key: 'Enter' })
      await live.whenRendered()
    })
    expect(keysChain(live)).toEqual(['qwert'])
    expect(screen.queryByTestId('instrument-chain-add-error')).toBeNull()
  })

  it('swaps in on a preset picked for it, by the action or a double-click', async () => {
    const { live } = await keysWith('fuzz', 'qwert')
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(swapCell(1))
    type(search(), 'repeat')
    fireEvent.click(screen.getByTestId('pick-preset-dub'))
    expect(screen.getByTestId('pick-action').textContent).toBe('Swap in on Dub for Qwert')
    await act(async () => {
      fireEvent.click(screen.getByTestId('pick-action'))
    })
    await waitFor(() => expect(keysChain(live)).toEqual(['fuzz', 'repeat']))
    expect(live.synth.strip.inserts[1].getParam('amount')).toBe(0.8)
    // A double-click on a row swaps it in as it starts.
    fireEvent.click(swapCell(0))
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId('pick-row-qwert'))
    })
    await waitFor(() => expect(keysChain(live)).toEqual(['qwert', 'repeat']))
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
  })

  it('leaves the effect where it is on Escape, on a press outside and on a second press of the cell', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    const cell = swapCell(1)
    fireEvent.click(cell)
    await press(search(), 'Escape')
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    expect(cell.getAttribute('aria-expanded')).toBe('false')
    expect(document.activeElement).toBe(cell)
    fireEvent.click(cell)
    fireEvent.pointerDown(document.body)
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    fireEvent.click(cell)
    expect(cell.getAttribute('title')).toBe('Leave Fuzz where it is')
    fireEvent.click(cell)
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    // From one effect's list to another's, with no close between: the list is aimed at the second.
    fireEvent.click(swapCell(0))
    fireEvent.click(swapCell(1))
    expect(screen.getByRole('dialog', { name: 'Swap Fuzz for another effect' })).toBeTruthy()
    expect(swapCell(0).getAttribute('aria-expanded')).toBe('false')
    await press(search(), 'Escape')
    expect(keysChain(live)).toEqual(['repeat', 'fuzz'])
    expect(live.document.canUndo).toBe(true)
    // Nothing but the two adds is in the history.
    live.document.undo()
    live.document.undo()
    expect(live.document.canUndo).toBe(false)
  })

  it('hangs the list off the effect a second swap is aimed at', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    // A page wide enough for the list to stand over either cell, and the two cells apart on it.
    Object.defineProperty(document.documentElement, 'clientWidth', { configurable: true, value: 1440 })
    const at = (cell: HTMLElement, left: number) => {
      cell.getBoundingClientRect = () => ({ left, right: left + 20, top: 700, bottom: 720, width: 20, height: 20 }) as DOMRect
    }
    at(swapCell(0), 300)
    at(swapCell(1), 700)
    try {
      const panel = () => screen.getByTestId('instrument-chain-add-panel')
      fireEvent.click(swapCell(0))
      const first = panel().style.left
      fireEvent.click(swapCell(1))
      expect(screen.getByRole('dialog', { name: 'Swap Fuzz for another effect' })).toBeTruthy()
      // The list is over the effect it will write over, 400 pixels on.
      expect(parseFloat(panel().style.left) - parseFloat(first)).toBe(400)
      // And back, with the key or the cell.
      fireEvent.click(swapCell(0))
      expect(panel().style.left).toBe(first)
    } finally {
      delete (document.documentElement as { clientWidth?: number }).clientWidth
    }
  })

  it('closes when the effect it is aimed at leaves the chain', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(swapCell(1))
    expect(screen.getByTestId('instrument-chain-add-panel')).toBeTruthy()
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(keysChain(live)).toEqual(['repeat'])
    await waitFor(() => expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull())
  })

  it('goes with the key to the effect the focus is in, else to the last, and not to the master\'s limiter', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    const { unmount } = render(<Chain live={live} channel="instrument" />)
    await act(async () => {
      expect(pressSwapCell()).toBe(true)
    })
    expect(screen.getByRole('dialog', { name: 'Swap Fuzz for another effect' })).toBeTruthy()
    await press(search(), 'Escape')
    // With the focus on a control of the first effect, the key is for that one.
    const first = screen.getByTestId('instrument-chain-item-0')
    const knob = first.querySelector<HTMLElement>('[tabindex="0"], button, input')!
    knob.focus()
    expect(first.contains(document.activeElement)).toBe(true)
    await act(async () => {
      pressSwapCell()
    })
    expect(screen.getByRole('dialog', { name: 'Swap Repeat for another effect' })).toBeTruthy()
    unmount()

    // On the master the limiter is last, and the key takes the effect in front of it.
    await act(async () => {
      await live.addEffect('master', { deviceId: 'qwert' })
    })
    render(<Chain live={live} channel="master" />)
    const ids = live.masterEffects.inserts.map((device) => device.id)
    expect(ids).toEqual([MASTER_REVERB_DEVICE, 'qwert', MASTER_LIMITER])
    expect(swapCell(2, 'master').dataset.effectSwap).toBe('limiter')
    await act(async () => {
      pressSwapCell()
    })
    expect(screen.getByRole('dialog', { name: 'Swap Qwert for another effect' })).toBeTruthy()
    await press(search(), 'Escape')
    // Its own cell still swaps the limiter, for whoever means to.
    fireEvent.click(swapCell(2, 'master'))
    expect(screen.getByRole('dialog', { name: 'Swap Ambient Limiter for another effect' })).toBeTruthy()
  })

  it('leaves an effect that is not drawn to the key: the bar folded, or under the mix', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    // A browser says whether a block is drawn; here the second is not, as under a folded bar.
    const drawn = new Map([
      [screen.getByTestId('instrument-chain-item-0'), true],
      [screen.getByTestId('instrument-chain-item-1'), false],
    ])
    for (const [item, shown] of drawn) item.checkVisibility = () => shown
    await act(async () => {
      expect(pressSwapCell()).toBe(true)
    })
    // The last one that is drawn, not the last of the chain.
    expect(screen.getByRole('dialog', { name: 'Swap Repeat for another effect' })).toBeTruthy()
    await press(search(), 'Escape')
    // With none drawn the key has no cell to press, and says so: the page then brings the chain up.
    for (const item of drawn.keys()) item.checkVisibility = () => false
    expect(pressSwapCell()).toBe(false)
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
  })

  it('does nothing on the key where no chain with an effect shows', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    expect(pressSwapCell()).toBe(false)
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
  })

  it('describes every control of the chain and of the list it opens', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    const { container } = render(<Chain live={live} channel="instrument" />)
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(swapCell(0))
    type(search(), 'repeat')
    expect(undescribedControls(document.body)).toEqual([])
  })
})

/** What a drag out of the browser's Effects tab carries, as the page reads it while the drag is over it and when it is let go. */
function carrying(payload: EffectDragPayload | null, type = EFFECT_DRAG_MIME) {
  return {
    types: [type, 'text/plain'],
    getData: (asked: string) => (asked === type && payload ? JSON.stringify(payload) : asked === 'text/plain' ? 'x' : ''),
    dropEffect: 'none',
  }
}

/** A drag event at a point over an element: jsdom has no DragEvent, so the point is put on the event by hand. */
function drag(
  kind: 'dragOver' | 'dragLeave' | 'drop',
  target: Element,
  dataTransfer: ReturnType<typeof carrying>,
  clientX = 0,
  relatedTarget: Element | null = null,
) {
  const event = createEvent[kind](target, { dataTransfer })
  Object.defineProperty(event, 'clientX', { value: clientX })
  Object.defineProperty(event, 'relatedTarget', { value: relatedTarget })
  let let_through = true
  act(() => {
    let_through = fireEvent(target, event)
  })
  // False when the page took the event: a chain that takes a drag says so by preventing its default.
  return !let_through
}

/** jsdom lays nothing out: each effect of the chain is given 100 px in a row from the chain's left edge. */
function layOutChain(chain: string) {
  const items = [...screen.getByTestId(`${chain}-chain`).querySelectorAll<HTMLElement>('.lm-chain__item')]
  items.forEach((item, index) => {
    item.getBoundingClientRect = () =>
      ({ left: index * 100, right: (index + 1) * 100, top: 0, bottom: 40, width: 100, height: 40 }) as DOMRect
  })
  return items
}

describe('An effect dragged onto a chain', () => {
  it('marks the gap it is over and lands there, as one step undo takes back', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    const [first, second] = layOutChain('instrument')
    const zone = screen.getByTestId('instrument-chain-zone')
    const carried = carrying({ deviceId: 'qwert', name: 'Qwert' })
    expect(screen.queryByTestId('instrument-chain-marker')).toBeNull()
    // Past the middle of the first effect: the gap between the two.
    expect(drag('dragOver', first, carried, 60)).toBe(true)
    expect(carried.dropEffect).toBe('copy')
    expect(zone.dataset.receiving).toBe('true')
    expect(screen.getByTestId('instrument-chain-marker').style.left).toBe('100px')
    // Short of it: in front of the first.
    drag('dragOver', first, carried, 40)
    expect(screen.getByTestId('instrument-chain-marker').style.left).toBe('0px')
    drag('dragOver', second, carried, 110)
    expect(drag('drop', second, carried, 110)).toBe(true)
    expect(screen.queryByTestId('instrument-chain-marker')).toBeNull()
    expect(zone.dataset.receiving).toBeUndefined()
    await waitFor(() => expect(keysChain(live)).toEqual(['repeat', 'qwert', 'fuzz']))
    // It is what was added last, for the Recent chip of the lists.
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual(['device:qwert'])
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(keysChain(live)).toEqual(['repeat', 'fuzz'])
  })

  it('lands on the preset its row was, or on the knob values it carries', async () => {
    const { live } = await keysWith('fuzz')
    render(<Chain live={live} channel="instrument" />)
    const [only] = layOutChain('instrument')
    drag('drop', only, carrying({ deviceId: 'repeat', preset: 'Dub', name: 'Dub' }), 10)
    await waitFor(() => expect(keysChain(live)).toEqual(['repeat', 'fuzz']))
    expect(live.synth.strip.inserts[0].getParam('amount')).toBe(0.8)
    layOutChain('instrument')
    drag('drop', screen.getByTestId('instrument-chain-item-1'), carrying({ deviceId: 'qwert', params: { amount: 0.3 }, name: 'Mine' }), 190)
    await waitFor(() => expect(keysChain(live)).toEqual(['repeat', 'fuzz', 'qwert']))
    expect(live.synth.strip.inserts[2].getParam('amount')).toBe(0.3)
    // Either way the preset is among the recent picks, as picking its row from the list leaves it.
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual(
      expect.arrayContaining(['preset:repeat:Dub', 'preset:qwert:Mine']),
    )
  })

  it('lights the Add effect cell, which takes it at the end, and takes it anywhere on an empty chain', async () => {
    const { live } = await keysWith('repeat')
    const { unmount } = render(<Chain live={live} channel="instrument" />)
    layOutChain('instrument')
    const block = screen.getByTestId('instrument-chain-add-block')
    const carried = carrying({ deviceId: 'fuzz', name: 'Fuzz' })
    expect(drag('dragOver', screen.getByTestId('instrument-chain-add'), carried, 5)).toBe(true)
    expect(block.dataset.receiving).toBe('true')
    // The cell says where it lands: no marker in the chain.
    expect(screen.queryByTestId('instrument-chain-marker')).toBeNull()
    drag('drop', screen.getByTestId('instrument-chain-add'), carried, 5)
    expect(block.dataset.receiving).toBeUndefined()
    await waitFor(() => expect(keysChain(live)).toEqual(['repeat', 'fuzz']))
    unmount()

    render(<Chain live={live} channel="input" />)
    const empty = screen.getByTestId('input-chain-zone')
    expect(drag('dragOver', screen.getByTestId('input-chain'), carried, 0)).toBe(true)
    expect(screen.getByTestId('input-chain-add-block').dataset.receiving).toBe('true')
    drag('drop', screen.getByTestId('input-chain'), carried, 0)
    await waitFor(() => expect(live.input.strip.inserts.map((device) => device.id)).toEqual(['fuzz']))
    expect(empty.dataset.receiving).toBeUndefined()
  })

  it('lands in front of the master\'s limiter when let go after it', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="master" />)
    // The plate comes first and the limiter after it.
    const [, limiter] = layOutChain('master')
    const carried = carrying({ deviceId: 'qwert', name: 'Qwert' })
    // Past the limiter's middle would be after it: the marker stays in front.
    drag('dragOver', limiter, carried, 190)
    expect(screen.getByTestId('master-chain-marker').style.left).toBe('100px')
    drag('drop', limiter, carried, 190)
    const shown = () => live.masterEffects.inserts.map((device) => device.id)
    await waitFor(() => expect(shown()).toEqual([MASTER_REVERB_DEVICE, 'qwert', MASTER_LIMITER]))
  })

  it('takes nothing that is not an effect of its list, and lets other drags pass', async () => {
    const { live, ctx } = await keysWith('repeat')
    registerFake(live, ctx, 'pad', 'Pad', 'instrument')
    render(<Chain live={live} channel="instrument" />)
    const [only] = layOutChain('instrument')
    const zone = screen.getByTestId('instrument-chain-zone')
    // A sample on its way to the field is not for the chain: no marker, and the event is left alone.
    const sample = carrying(null, 'application/x-ambient-sample')
    expect(drag('dragOver', only, sample, 60)).toBe(false)
    expect(zone.dataset.receiving).toBeUndefined()
    expect(drag('drop', only, sample, 60)).toBe(false)
    // An instrument, a device the registry does not know, and text that is no effect land nowhere.
    drag('drop', only, carrying({ deviceId: 'pad', name: 'Pad' }), 60)
    drag('drop', only, carrying({ deviceId: 'no-such-thing', name: 'Nothing' }), 60)
    drag('drop', only, carrying(null), 60)
    await act(async () => {
      await live.whenRendered()
    })
    expect(keysChain(live)).toEqual(['repeat'])
    expect(screen.queryByTestId('instrument-chain-add-error')).toBeNull()
  })

  it('takes nothing on a preset the effect does not have, and leaves out a knob it does not have', async () => {
    const { live } = await keysWith('fuzz')
    render(<Chain live={live} channel="instrument" />)
    const [only] = layOutChain('instrument')
    const written = () => live.document.score.tracks[0].strip.inserts.map((device) => [device.deviceId, device.params])
    // A row dragged out of another build of the app can name what this one does not have: written, the piece would not render.
    drag('drop', only, carrying({ deviceId: 'repeat', preset: 'No such preset', name: 'No such preset' }), 10)
    await act(async () => {
      await live.whenRendered()
    })
    expect(written()).toEqual([['fuzz', {}]])
    expect(screen.queryByTestId('instrument-chain-add-error')).toBeNull()
    drag('drop', only, carrying({ deviceId: 'qwert', params: { amount: 0.3, bogus: 1, constructor: 2 }, name: 'Mine' }), 10)
    await waitFor(() => expect(keysChain(live)).toEqual(['qwert', 'fuzz']))
    expect(written()).toEqual([
      ['qwert', { amount: 0.3 }],
      ['fuzz', {}],
    ])
    expect(live.synth.strip.inserts[0].getParam('amount')).toBe(0.3)
    expect(screen.queryByTestId('instrument-chain-add-error')).toBeNull()
  })

  it('lets the place go when the drag leaves the chain or is called off', async () => {
    const { live } = await keysWith('repeat', 'fuzz')
    render(<Chain live={live} channel="instrument" />)
    const [first, second] = layOutChain('instrument')
    const zone = screen.getByTestId('instrument-chain-zone')
    const carried = carrying({ deviceId: 'qwert', name: 'Qwert' })
    drag('dragOver', first, carried, 60)
    // From one effect of the chain to the next is no leave.
    drag('dragLeave', first, carried, 100, second)
    expect(zone.dataset.receiving).toBe('true')
    drag('dragLeave', second, carried, 300, document.body)
    expect(zone.dataset.receiving).toBeUndefined()
    expect(screen.queryByTestId('instrument-chain-marker')).toBeNull()
    // Escape during the drag sends no leave: the drag's end anywhere clears the place.
    drag('dragOver', first, carried, 60)
    expect(zone.dataset.receiving).toBe('true')
    act(() => {
      window.dispatchEvent(new Event('dragend'))
    })
    expect(zone.dataset.receiving).toBeUndefined()
    expect(keysChain(live)).toEqual(['repeat', 'fuzz'])
  })
})

// The instrument and preset picker -------------------------------------------------

const PAD_PRESETS = { Soft: { amount: 0.2 }, Loud: { amount: 0.9 }, Quux: { amount: 0.6 } }
const BELL_PRESETS = { Glassy: { amount: 0.75 }, Dark: { amount: 0.1 } }

/** The Keys channel's rack with the page's wiring: a pick swaps the engine's instrument, then the page hears of it. */
function Keys({
  live,
  preview = null,
  onPick,
}: {
  live: LiveEngine
  preview?: PresetPreview | null
  onPick?: (id: string) => void
}) {
  const [instrumentId, setInstrumentId] = useState(live.instrumentId)
  const [loadingId, setLoadingId] = useState<string | null>(null)
  return (
    <LiveMixProvider engine={live.engine} arbiter={live.arbiter}>
      <InstrumentRack
        live={live}
        instrumentId={instrumentId}
        loadingId={loadingId}
        error={null}
        preview={preview}
        onInstrumentChange={(id, params) => {
          onPick?.(id)
          setLoadingId(id)
          void live.setInstrument(id, params).then(() => {
            setInstrumentId(live.instrumentId)
            setLoadingId(null)
          })
        }}
      />
    </LiveMixProvider>
  )
}

/** The engine with two instruments that have presets, the first of them playing. */
async function withInstruments() {
  const made = await buildEngine()
  registerFake(made.live, made.ctx, 'pad', 'Pad', 'instrument', { presets: PAD_PRESETS })
  registerFake(made.live, made.ctx, 'bell', 'Bell', 'instrument', { presets: BELL_PRESETS })
  await made.live.setInstrument('pad')
  return made
}

const soundSearch = () => screen.getByTestId('sound-search') as HTMLInputElement
const amount = (live: LiveEngine) => live.synth.device.getParam('amount')
const presetOptions = () =>
  within(screen.getByTestId('preset-list'))
    .getAllByRole('option')
    .map((row) => row.getAttribute('data-testid')!.replace('preset-row-', ''))

describe('Adding an effect on one of its presets', () => {
  const mic = (live: LiveEngine) => live.input.strip.inserts

  it('picks a preset beside the list, and the effect goes into the chain on it', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    type(search(), 'repeat')
    // The line beside their name says how one is picked, and that one is only once it was.
    expect(screen.queryByTestId('pick-preset-picked')).toBeNull()
    const dub = screen.getByTestId('pick-preset-dub')
    expect(dub.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(dub)
    expect(dub.getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('pick-preset-picked').textContent).toBe('picked, not added yet')
    expect(screen.getByTestId('pick-action').textContent).toBe('Add on Dub to Mic')
    // Picking added nothing.
    expect(mic(live)).toHaveLength(0)
    await press(search(), 'Enter')
    await waitFor(() => expect(mic(live).map((d) => d.id)).toEqual(['repeat']))
    expect(mic(live)[0].getParam('amount')).toBeCloseTo(0.8)
    // The cell on the effect names the preset it came in on, and the preset is among the recent picks.
    expect(screen.getByTestId('input-chain-device-0-presets-name').textContent).toBe('Dub')
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual(
      expect.arrayContaining(['device:repeat', 'preset:repeat:Dub']),
    )
    // One edit of the arrangement: one undo takes the effect off again, preset and all.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(mic(live)).toHaveLength(0)
  })

  it('lets the preset go with a second press, and adds on one at once with a double-click', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    type(search(), 'repeat')
    fireEvent.click(screen.getByTestId('pick-preset-dub'))
    fireEvent.click(screen.getByTestId('pick-preset-dub'))
    expect(screen.getByTestId('pick-preset-dub').getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByTestId('pick-action').textContent).toBe('Add to Mic')
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId('pick-preset-slap'))
    })
    expect(screen.queryByTestId('input-chain-add-panel')).toBeNull()
    await waitFor(() => expect(mic(live).map((d) => d.id)).toEqual(['repeat']))
    expect(mic(live)[0].getParam('amount')).toBeCloseTo(0.2)
  })

  it('adds on return with the focus on a preset, where a click left it', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    type(search(), 'repeat')
    const dub = screen.getByTestId('pick-preset-dub')
    fireEvent.click(dub)
    dub.focus()
    // Return adds on it and does not press the preset a second time, which would let it go.
    await press(dub, 'Enter')
    expect(screen.queryByTestId('input-chain-add-panel')).toBeNull()
    await waitFor(() => expect(mic(live).map((d) => d.id)).toEqual(['repeat']))
    expect(mic(live)[0].getParam('amount')).toBeCloseTo(0.8)
  })

  it('keeps a picked preset to its own effect', async () => {
    const { live, ctx } = await withEffects()
    registerFake(live, ctx, 'again', 'Again', 'delay', { presets: { Dub: { amount: 0.1 } } })
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-repeat'))
    fireEvent.click(screen.getByTestId('pick-preset-dub'))
    // Another effect with a preset of the same name starts with none picked.
    fireEvent.click(screen.getByTestId('pick-row-again'))
    expect(screen.getByTestId('pick-preset-dub').getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByTestId('pick-action').textContent).toBe('Add to Mic')
    await act(async () => {
      fireEvent.click(screen.getByTestId('pick-action'))
    })
    await waitFor(() => expect(mic(live).map((d) => d.id)).toEqual(['again']))
    expect(mic(live)[0].getParam('amount')).toBeCloseTo(0.5)
  })

  it('plays the picked preset before the effect is added, where the page offers a preview', async () => {
    const { live, ctx } = await withEffects()
    // A preview renders the library's own effects: this one goes by the id of one of them.
    registerFake(live, ctx, 'tape-echo', 'Tape Echo', 'delay', { presets: { Slap: { amount: 0.2 } } })
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    const { rerender } = render(<Chain live={live} channel="input" preview={preview} />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-tape-echo'))
    const play = () => screen.getByTestId('pick-preset-play') as HTMLButtonElement
    expect(play().disabled).toBe(true)
    fireEvent.click(screen.getByTestId('pick-preset-slap'))
    expect(play().disabled).toBe(false)
    fireEvent.click(play())
    expect(preview.play).toHaveBeenCalledWith(
      expect.objectContaining({
        id: 'effect-preset:tape-echo:Slap',
        effects: [{ deviceId: 'tape-echo', preset: 'Slap' }],
      }),
    )
    expect(mic(live)).toHaveLength(0)
    rerender(
      <Chain live={live} channel="input" preview={{ ...preview, playingId: 'effect-preset:tape-echo:Slap' }} />,
    )
    expect(play().getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(play())
    expect(preview.stop).toHaveBeenCalledTimes(1)
    // Adding stops what sounds.
    await press(search(), 'Enter')
    expect(preview.stop).toHaveBeenCalledTimes(2)
    // An effect a preview cannot render has no play cell.
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-repeat'))
    expect(screen.queryByTestId('pick-preset-play')).toBeNull()
  })

  it('adds the effect on the preset being heard when return is pressed on its play cell', async () => {
    const { live, ctx } = await withEffects()
    registerFake(live, ctx, 'tape-echo', 'Tape Echo', 'delay', { presets: { Slap: { amount: 0.2 } } })
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    render(<Chain live={live} channel="input" preview={preview} />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-tape-echo'))
    fireEvent.click(screen.getByTestId('pick-preset-slap'))
    const play = screen.getByTestId('pick-preset-play')
    // A press with the mouse leaves the focus on the cell.
    play.focus()
    fireEvent.click(play)
    expect(preview.play).toHaveBeenCalledTimes(1)
    // Return is the picker's there, not a second press of the cell.
    await act(async () => {
      expect(fireEvent.keyDown(play, { key: 'Enter' })).toBe(false)
    })
    expect(preview.play).toHaveBeenCalledTimes(1)
    await waitFor(() => expect(mic(live).map((d) => d.id)).toEqual(['tape-echo']))
    expect(mic(live)[0].getParam('amount')).toBeCloseTo(0.2)
    expect(screen.queryByTestId('input-chain-add-panel')).toBeNull()
  })
})

describe('The preset cell on an effect', () => {
  const CELL = 'input-chain-device-0-presets'
  const label = () => screen.getByTestId(`${CELL}-name`).textContent
  const amountOf = (live: LiveEngine) => live.input.strip.inserts[0].getParam('amount')
  const options = () =>
    within(screen.getByTestId(`${CELL}-list`))
      .getAllByRole('option')
      .map((row) => row.getAttribute('data-testid')!.replace(`${CELL}-row-`, ''))

  /** The mic's chain with one effect on it that has three presets, added the way the picker adds it. */
  async function withEffectOnMic(preview: EffectPreview | null = null, id = 'repeat') {
    const made = await buildEngine()
    registerFake(made.live, made.ctx, id, 'Repeat', 'delay', {
      presets: { Slap: { amount: 0.2 }, Dub: { amount: 0.8 }, 'Long trail': { amount: 0.6 } },
    })
    registerFake(made.live, made.ctx, 'qwert', 'Qwert', 'dynamics')
    const view = render(<Chain live={made.live} channel="input" preview={preview} />)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId(`pick-row-${id}`))
    })
    await waitFor(() => expect(made.live.input.strip.inserts).toHaveLength(1))
    return { ...made, ...view }
  }

  it('names the preset the effect is on, and steps through them without opening anything', async () => {
    const { live } = await withEffectOnMic()
    // Fresh from the list the knobs are where the effect starts them.
    expect(label()).toBe('Default')
    // The kit's own list of names is not there beside it.
    expect(within(screen.getByTestId('input-chain')).queryByRole('combobox')).toBeNull()
    const next = screen.getByTestId(`${CELL}-next`)
    const previous = screen.getByTestId(`${CELL}-previous`)
    await act(async () => fireEvent.click(next))
    await waitFor(() => expect(label()).toBe('Slap'))
    expect(amountOf(live)).toBeCloseTo(0.2)
    expect(screen.getByTestId(`${CELL}-name`).getAttribute('title')).toContain('1 of 3')
    await act(async () => fireEvent.click(next))
    await waitFor(() => expect(label()).toBe('Dub'))
    // Round the ends.
    await act(async () => fireEvent.click(next))
    await act(async () => fireEvent.click(next))
    await waitFor(() => expect(label()).toBe('Slap'))
    await act(async () => fireEvent.click(previous))
    await waitFor(() => expect(label()).toBe('Long trail'))
    expect(amountOf(live)).toBeCloseTo(0.6)
    expect(screen.queryByTestId(`${CELL}-picker`)).toBeNull()
    // What was stepped to is among the recent picks.
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toContain('preset:repeat:Long trail')
  })

  it('says no preset once a knob has left the preset', async () => {
    const { live } = await withEffectOnMic()
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await waitFor(() => expect(label()).toBe('Slap'))
    act(() => live.input.strip.inserts[0].setParam('amount', 0.33))
    await waitFor(() => expect(label()).toBe('No preset'))
  })

  it('has no cell on an effect with no presets of its own', async () => {
    const { live } = await withEffectOnMic()
    fireEvent.click(screen.getByTestId('input-chain-add'))
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId('pick-row-qwert'))
    })
    await waitFor(() => expect(live.input.strip.inserts).toHaveLength(2))
    expect(screen.getByTestId(`${CELL}-name`)).toBeTruthy()
    expect(screen.queryByTestId('input-chain-device-1-presets')).toBeNull()
  })

  it('opens a list of the presets on the one that is on, and return loads the one under the cursor', async () => {
    const { live } = await withEffectOnMic()
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await waitFor(() => expect(label()).toBe('Slap'))
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    const panel = screen.getByTestId(`${CELL}-picker`)
    expect(panel.getAttribute('role')).toBe('dialog')
    const field = screen.getByTestId(`${CELL}-search`) as HTMLInputElement
    await waitFor(() => expect(document.activeElement).toBe(field))
    expect(options()).toEqual(['slap', 'dub', 'long-trail'])
    expect(screen.getByTestId(`${CELL}-row-slap`).getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId(`${CELL}-row-slap`).textContent).toContain('on now')
    expect(screen.getByTestId(`${CELL}-action`).textContent).toBe('On Slap')
    expect((screen.getByTestId(`${CELL}-action`) as HTMLButtonElement).disabled).toBe(true)
    // The arrows move the cursor and load nothing.
    await press(field, 'ArrowDown')
    expect(screen.getByTestId(`${CELL}-row-dub`).getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId(`${CELL}-action`).textContent).toBe('Load Dub')
    expect(amountOf(live)).toBeCloseTo(0.2)
    // Shift and return loads and keeps the list, to try one after another.
    await press(field, 'Enter', true)
    await waitFor(() => expect(amountOf(live)).toBeCloseTo(0.8))
    expect(screen.getByTestId(`${CELL}-picker`)).toBeTruthy()
    expect(label()).toBe('Dub')
    await press(field, 'ArrowDown')
    await press(field, 'Enter')
    await waitFor(() => expect(amountOf(live)).toBeCloseTo(0.6))
    expect(screen.queryByTestId(`${CELL}-picker`)).toBeNull()
    expect(label()).toBe('Long trail')
  })

  it('is back on the preset that is on when a search is emptied again, and return loads nothing over it', async () => {
    const { live } = await withEffectOnMic()
    // On Dub, the second of the three.
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await waitFor(() => expect(label()).toBe('Dub'))
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    const field = screen.getByTestId(`${CELL}-search`) as HTMLInputElement
    expect(screen.getByTestId(`${CELL}-row-dub`).getAttribute('aria-selected')).toBe('true')
    // A word nothing has leaves no row under the cursor; one that finds a preset puts it there.
    type(field, 'x')
    expect(screen.getByTestId(`${CELL}-row-dub`).getAttribute('aria-selected')).toBe('false')
    type(field, 'trail')
    expect(screen.getByTestId(`${CELL}-row-long-trail`).getAttribute('aria-selected')).toBe('true')
    // Emptied, the list is as it opened: not on its first row, which return would load.
    type(field, '')
    expect(options()[0]).toBe('slap')
    expect(screen.getByTestId(`${CELL}-row-slap`).getAttribute('aria-selected')).toBe('false')
    expect(screen.getByTestId(`${CELL}-row-dub`).getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId(`${CELL}-action`).textContent).toBe('On Dub')
    await press(field, 'Enter')
    expect(label()).toBe('Dub')
    expect(amountOf(live)).toBeCloseTo(0.8)
  })

  it('finds a preset as it is typed, with the rest dimmed under it, and loads on a double-click', async () => {
    const { live } = await withEffectOnMic()
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    const field = screen.getByTestId(`${CELL}-search`) as HTMLInputElement
    type(field, 'trail')
    expect(options()).toEqual(['long-trail', 'slap', 'dub'])
    expect(screen.getByTestId(`${CELL}-row-long-trail`).getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId(`${CELL}-row-long-trail`).querySelector('mark, .al-match')?.textContent).toBe('trail')
    expect(screen.getByTestId(`${CELL}-search-count`).textContent).toBe('1 of 3')
    // A click moves the cursor; a double-click loads and closes.
    fireEvent.click(screen.getByTestId(`${CELL}-row-dub`))
    expect(screen.getByTestId(`${CELL}-row-dub`).getAttribute('aria-selected')).toBe('true')
    expect(amountOf(live)).toBeCloseTo(0.5)
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId(`${CELL}-row-dub`))
    })
    await waitFor(() => expect(amountOf(live)).toBeCloseTo(0.8))
    expect(screen.queryByTestId(`${CELL}-picker`)).toBeNull()
    // One undo takes the preset off again.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    await waitFor(() => expect(label()).toBe('Default'))
    expect(amountOf(live)).toBeCloseTo(0.5)
  })

  it('stars presets and lists the starred and the recent ones alone', async () => {
    const { live } = await withEffectOnMic()
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    fireEvent.click(screen.getByTestId(`${CELL}-star-dub`))
    expect(screen.getByTestId(`${CELL}-star-dub`).getAttribute('aria-pressed')).toBe('true')
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toEqual(['preset:repeat:Dub'])
    // Starring loaded nothing.
    expect(amountOf(live)).toBeCloseTo(0.5)
    const starred = screen.getByTestId(`${CELL}-filter-starred`)
    expect(starred.textContent).toBe('Starred1')
    fireEvent.click(starred)
    expect(options()).toEqual(['dub'])
    // Nothing was loaded from here yet.
    fireEvent.click(screen.getByTestId(`${CELL}-filter-recent`))
    expect(screen.getByTestId(`${CELL}-empty`).textContent).toContain('Nothing loaded yet')
    fireEvent.click(screen.getByTestId(`${CELL}-filter-recent`))
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId(`${CELL}-row-slap`))
    })
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    fireEvent.click(screen.getByTestId(`${CELL}-filter-recent`))
    expect(options()).toEqual(['slap'])
  })

  it('plays a preset from its row without loading it, and loading stops what plays', async () => {
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    // A preview renders the library's own effects: this one goes by the id of one of them.
    const { live, rerender } = await withEffectOnMic(preview, 'tape-echo')
    // Adding the effect stopped whatever played; what follows counts from here.
    vi.mocked(preview.stop).mockClear()
    const cell = 'input-chain-device-0-presets'
    fireEvent.click(screen.getByTestId(`${cell}-name`))
    const play = screen.getByTestId(`${cell}-play-dub`)
    expect(play.getAttribute('title')).toContain('without loading it')
    fireEvent.click(play)
    expect(preview.play).toHaveBeenCalledWith(
      expect.objectContaining({
        id: 'effect-preset:tape-echo:Dub',
        name: 'Repeat · Dub',
        effects: [{ deviceId: 'tape-echo', preset: 'Dub' }],
      }),
    )
    expect(amountOf(live)).toBeCloseTo(0.5)
    expect(screen.getByTestId(`${cell}-picker`)).toBeTruthy()
    rerender(
      <Chain live={live} channel="input" preview={{ ...preview, playingId: 'effect-preset:tape-echo:Dub' }} />,
    )
    expect(screen.getByTestId(`${cell}-play-dub`).getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId(`${cell}-play-dub`))
    expect(preview.stop).toHaveBeenCalledTimes(1)
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId(`${cell}-row-slap`))
    })
    expect(preview.stop).toHaveBeenCalledTimes(2)
  })

  it('puts the cursor on the preset whose play cell is pressed, and return there loads what is heard', async () => {
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    const { live } = await withEffectOnMic(preview, 'tape-echo')
    const cell = 'input-chain-device-0-presets'
    fireEvent.click(screen.getByTestId(`${cell}-name`))
    expect(screen.getByTestId(`${cell}-row-dub`).getAttribute('aria-selected')).toBe('false')
    const play = screen.getByTestId(`${cell}-play-dub`)
    play.focus()
    fireEvent.click(play)
    expect(screen.getByTestId(`${cell}-row-dub`).getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId(`${cell}-action`).textContent).toBe('Load Dub')
    expect(amountOf(live)).toBeCloseTo(0.5)
    // Return on the cell is the list's: it loads, and does not press the cell a second time.
    vi.mocked(preview.stop).mockClear()
    await act(async () => {
      expect(fireEvent.keyDown(play, { key: 'Enter' })).toBe(false)
    })
    await waitFor(() => expect(amountOf(live)).toBeCloseTo(0.8))
    expect(preview.play).toHaveBeenCalledTimes(1)
    expect(preview.stop).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId(`${cell}-picker`)).toBeNull()
    expect(label()).toBe('Dub')
  })

  it('leaves return on a star or a chip of the list to that cell', async () => {
    const { live } = await withEffectOnMic()
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    expect(fireEvent.keyDown(screen.getByTestId(`${CELL}-star-dub`), { key: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(screen.getByTestId(`${CELL}-filter-starred`), { key: 'Enter' })).toBe(true)
    expect(amountOf(live)).toBeCloseTo(0.5)
    expect(screen.getByTestId(`${CELL}-picker`)).toBeTruthy()
  })

  it('has no play cells where there is no preview, or for an effect a preview cannot render', async () => {
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    await withEffectOnMic(preview)
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    expect(screen.getByTestId(`${CELL}-row-dub`)).toBeTruthy()
    expect(screen.queryByTestId(`${CELL}-play-dub`)).toBeNull()
  })

  it('opens with the row of the preset that is on brought into view, and moves a page on the page keys', async () => {
    await withEffectOnMic()
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await waitFor(() => expect(label()).toBe('Dub'))
    const asked = askedIntoView(() => fireEvent.click(screen.getByTestId(`${CELL}-name`)))
    const list = screen.getByTestId(`${CELL}-list`)
    expect(screen.getByTestId(`${CELL}-row-dub`).getAttribute('aria-selected')).toBe('true')
    expect(asked).toContain(screen.getByTestId(`${CELL}-row-dub`))
    expect(headsWithNoRoom(list)).toEqual([])
    const field = screen.getByTestId(`${CELL}-search`)
    await press(field, 'PageDown')
    expect(cursorAt(list)).toBe(2)
    await press(field, 'PageUp')
    expect(cursorAt(list)).toBe(0)
  })

  it('closes on escape with the focus back on the name', async () => {
    await withEffectOnMic()
    const name = screen.getByTestId(`${CELL}-name`)
    // A press puts the focus on the cell; until then it is on the Add cell, where the effect came from.
    name.focus()
    fireEvent.click(name)
    await press(screen.getByTestId(`${CELL}-search`), 'Escape')
    expect(screen.queryByTestId(`${CELL}-picker`)).toBeNull()
    expect(document.activeElement).toBe(name)
  })
})

describe('Saving an effect as a preset of your own', () => {
  const CELL = 'input-chain-device-0-presets'
  const SAVE = 'input-chain-save-0'
  const label = () => screen.getByTestId(`${CELL}-name`).textContent
  const mic = (live: LiveEngine) => live.input.strip.inserts
  const amountOf = (live: LiveEngine) => mic(live)[0].getParam('amount')
  const nameField = () => screen.getByTestId(`${SAVE}-name`) as HTMLInputElement
  const options = () =>
    within(screen.getByTestId(`${CELL}-list`))
      .getAllByRole('option')
      .map((row) => row.getAttribute('data-testid')!.replace(`${CELL}-row-`, ''))
  const heads = () =>
    [...screen.getByTestId(`${CELL}-list`).querySelectorAll('[data-testid^="pick-group-"], .al-pick__group')].map(
      (head) => head.textContent,
    )

  /** The mic's chain on a page that keeps saved presets, with Repeat (three presets of its own) on it. */
  async function withRepeatOnMic(made = new MadeLibrary(), preview: EffectPreview | null = null, id = 'repeat') {
    const built = await buildEngine()
    registerFake(built.live, built.ctx, id, 'Repeat', 'delay', {
      presets: { Slap: { amount: 0.2 }, Dub: { amount: 0.8 }, 'Long trail': { amount: 0.6 } },
      retiredPresets: { 'Old dub': { amount: 0.7 } },
      formerPresets: { Slapback: 'Slap' },
    })
    registerFake(built.live, built.ctx, 'qwert', 'Qwert', 'dynamics')
    await built.live.addEffect('input', { deviceId: id })
    const view = render(<Chain live={built.live} channel="input" preview={preview} made={made} />)
    await waitFor(() => expect(screen.getByTestId(SAVE)).toBeTruthy())
    return { ...built, ...view, made }
  }

  /**
   * Turns the knob, as a hand on it does: through the arrangement, and a while
   * ago, so what follows is an undo step of its own (edits of one knob within
   * half a second are one step, and this effect has the one knob).
   */
  async function turn(live: LiveEngine, value: number, index = 0) {
    await act(async () => {
      live.arbiter.apply(
        { type: 'device.setParams', device: live.arbiter.deviceIdFor(mic(live)[index])!, params: { amount: value } },
        { atMs: Date.now() - 2000 },
      )
      await live.whenRendered()
    })
  }

  /** Saves the effect as it is set under a name, the way the cell does it. */
  async function saveAs(name: string, cell = SAVE) {
    fireEvent.click(screen.getByTestId(cell))
    type(screen.getByTestId(`${cell}-name`), name)
    await press(screen.getByTestId(`${cell}-name`), 'Enter')
  }

  it('has no save cell where the page keeps no saved presets', async () => {
    const { live } = await withEffects()
    await live.addEffect('input', { deviceId: 'repeat' })
    render(<Chain live={live} channel="input" />)
    await waitFor(() => expect(screen.getByTestId('input-chain-swap-0')).toBeTruthy())
    expect(screen.queryByTestId(SAVE)).toBeNull()
  })

  it('stands among the effect\'s tools beside the swap cell, and asks for a name', async () => {
    await withRepeatOnMic()
    const cell = screen.getByTestId(SAVE)
    expect(cell.getAttribute('aria-label')).toBe('Save Repeat as a preset')
    expect(cell.closest('.lm-plate__tools')).toBe(screen.getByTestId('input-chain-swap-0').closest('.lm-plate__tools'))
    expect(findInfo(cell)?.entry.title).toBe('Save preset')
    expect(findInfo(cell)?.entry.text).toContain('every knob where it stands')
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()

    fireEvent.click(cell)
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByRole('dialog', { name: 'Save Repeat as a preset' })).toBeTruthy()
    await waitFor(() => expect(document.activeElement).toBe(nameField()))
    // A name to start from, free of the effect's own and of what was saved.
    expect(nameField().value).toBe('My Repeat')
    expect(nameField().maxLength).toBe(32)
    expect(screen.getByTestId(`${SAVE}-action`).textContent).toBe('Save My Repeat')
    // Escape saves nothing and gives the focus back.
    await press(nameField(), 'Escape')
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()
    expect(document.activeElement).toBe(cell)
  })

  it('keeps every knob where it stands under the name on return, and the effect is on it', async () => {
    const { live, made } = await withRepeatOnMic()
    await turn(live, 0.33)
    await waitFor(() => expect(label()).toBe('No preset'))
    const before = JSON.stringify(live.arbiter.score)
    await saveAs('  Soft slap ')
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()
    expect(made.snapshot.effects).toEqual([
      { name: 'Soft slap', deviceId: 'repeat', deviceVersion: 1, params: { amount: 0.33 } },
    ])
    // The cell on the effect names it, first of four now.
    await waitFor(() => expect(label()).toBe('Soft slap'))
    expect(screen.getByTestId(`${CELL}-name`).getAttribute('title')).toContain('1 of 4')
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toContain('preset:repeat:Soft slap')
    // Saving is not an edit of the piece: it holds what it held, and nothing of the name.
    expect(JSON.stringify(live.arbiter.score)).toBe(before)
    expect(before).not.toContain('Soft slap')
    expect(amountOf(live)).toBeCloseTo(0.33)
  })

  it('starts the name from the preset the knobs are on, with a number', async () => {
    const { live, made } = await withRepeatOnMic()
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await waitFor(() => expect(label()).toBe('Slap'))
    fireEvent.click(screen.getByTestId(SAVE))
    expect(nameField().value).toBe('Slap 2')
    await press(nameField(), 'Enter')
    expect(made.effectPresets('repeat').map((preset) => preset.name)).toEqual(['Slap 2'])
    // And the next one from it counts on.
    fireEvent.click(screen.getByTestId(SAVE))
    expect(nameField().value).toBe('Slap 2')
    await press(nameField(), 'Escape')
    // With the knobs on none, the effect's name.
    await turn(live, 0.25)
    await waitFor(() => expect(label()).toBe('No preset'))
    fireEvent.click(screen.getByTestId(SAVE))
    expect(nameField().value).toBe('My Repeat')
    await press(nameField(), 'Enter')
    // Saved again from one of your own, it keeps its name: return puts the new settings in its place.
    fireEvent.click(screen.getByTestId(SAVE))
    expect(nameField().value).toBe('My Repeat')
    expect(screen.getByTestId(`${SAVE}-action`).textContent).toBe('Replace My Repeat')
  })

  it('does not take a name the effect has for one of its own presets, which loads what it came with', async () => {
    const { live, made } = await withRepeatOnMic()
    await turn(live, 0.33)
    fireEvent.click(screen.getByTestId(SAVE))
    const action = () => screen.getByTestId(`${SAVE}-action`) as HTMLButtonElement
    // One it ships (whatever the case), one it shipped once and one it shipped under: all stay the effect's.
    for (const [typed, own] of [['dub', 'Dub'], ['Old dub', 'Old dub'], [' slapback ', 'Slapback']]) {
      type(nameField(), typed)
      expect(action().disabled, typed).toBe(true)
      expect(action().textContent).toBe('Not saved')
      expect(nameField().getAttribute('aria-invalid')).toBe('true')
      expect(screen.getByRole('alert').textContent).toBe(`"${own}" is one of this effect's own presets: pick another name.`)
      await press(nameField(), 'Enter')
      expect(screen.getByTestId(`${SAVE}-panel`)).toBeTruthy()
    }
    // Nor no name at all, nor what the cell says with no preset on.
    for (const typed of ['', '   ', 'Default', 'no preset']) {
      type(nameField(), typed)
      expect(action().disabled, typed).toBe(true)
      await press(nameField(), 'Enter')
    }
    expect(made.snapshot.effects).toEqual([])
    await press(nameField(), 'Escape')
    // Dub is still what Repeat came with.
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId(`${CELL}-row-dub`))
    })
    await waitFor(() => expect(amountOf(live)).toBeCloseTo(0.8))
    expect(label()).toBe('Dub')
  })

  it('lists what was saved first, under Yours, and loads it by its values in one step that one undo takes back', async () => {
    const { live } = await withRepeatOnMic()
    await turn(live, 0.33)
    await saveAs('Soft slap')
    await turn(live, 0.9)
    await waitFor(() => expect(label()).toBe('No preset'))
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    expect(options()).toEqual(['soft-slap', 'slap', 'dub', 'long-trail'])
    const list = screen.getByTestId(`${CELL}-list`)
    expect(list.textContent).toMatch(/^Yours1.*Soft slap.*Repeat3.*Slap.*Dub.*Long trail/)
    expect(screen.getByTestId(`${CELL}-row-soft-slap`).getAttribute('title')).toContain('a preset you saved')
    expect(screen.queryByTestId(`${CELL}-delete-dub`)).toBeNull()
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId(`${CELL}-row-soft-slap`))
    })
    await waitFor(() => expect(amountOf(live)).toBeCloseTo(0.33))
    expect(label()).toBe('Soft slap')
    // The piece carries the knob values and never the name, so it opens the same where the preset is not.
    const score = JSON.stringify(live.arbiter.score)
    expect(score).not.toContain('Soft slap')
    expect(score).toContain('"amount":0.33')
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(amountOf(live)).toBeCloseTo(0.9)
    // The cells step through it with the rest: back from the first of the effect's own.
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await waitFor(() => expect(label()).toBe('Soft slap'))
    await act(async () => fireEvent.click(screen.getByTestId(`${CELL}-next`)))
    await waitFor(() => expect(label()).toBe('Slap'))
    // Searched, the list is one again, and the saved one says whose it is.
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    type(screen.getByTestId(`${CELL}-search`), 'sla')
    expect(options()).toEqual(['soft-slap', 'slap', 'dub', 'long-trail'])
    expect(screen.getByTestId(`${CELL}-row-soft-slap`).textContent).toContain('yours')
    expect(screen.getByTestId(`${CELL}-list`).textContent).not.toContain('Yours')
  })

  it('puts a preset saved again under its name in the place of the one before', async () => {
    const { live, made } = await withRepeatOnMic()
    await turn(live, 0.33)
    await saveAs('Soft slap')
    await turn(live, 0.44)
    fireEvent.click(screen.getByTestId(SAVE))
    type(nameField(), 'soft SLAP')
    expect(screen.getByTestId(`${SAVE}-note`).textContent).toBe('Puts these settings in the place of your preset Soft slap.')
    expect(screen.getByTestId(`${SAVE}-action`).textContent).toBe('Replace Soft slap')
    await act(async () => fireEvent.click(screen.getByTestId(`${SAVE}-action`)))
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()
    expect(made.snapshot.effects).toEqual([
      { name: 'Soft slap', deviceId: 'repeat', deviceVersion: 1, params: { amount: 0.44 } },
    ])
  })

  it('deletes a saved preset from its row, and leaves the effect as it is set', async () => {
    const { live, made } = await withRepeatOnMic()
    await turn(live, 0.33)
    await saveAs('Soft slap')
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    const cross = screen.getByTestId(`${CELL}-delete-soft-slap`)
    expect(cross.getAttribute('aria-label')).toBe('Delete your preset Soft slap')
    expect(findInfo(cross)?.entry.text).toContain('undo does not bring it back')
    await act(async () => fireEvent.click(cross))
    expect(made.snapshot.effects).toEqual([])
    expect(options()).toEqual(['slap', 'dub', 'long-trail'])
    expect(screen.getByTestId(`${CELL}-list`).textContent).not.toContain('Yours')
    expect(amountOf(live)).toBeCloseTo(0.33)
    await waitFor(() => expect(label()).toBe('No preset'))
  })

  it('gives an effect with no presets of its own a preset cell once one is saved', async () => {
    const { live, made } = await withRepeatOnMic()
    await act(async () => {
      await live.addEffect('input', { deviceId: 'qwert' })
    })
    await waitFor(() => expect(screen.getByTestId('input-chain-save-1')).toBeTruthy())
    expect(screen.queryByTestId('input-chain-device-1-presets')).toBeNull()
    await turn(live, 0.7, 1)
    await saveAs('Tight', 'input-chain-save-1')
    expect(made.effectPresets('qwert')).toEqual([
      { name: 'Tight', deviceId: 'qwert', deviceVersion: 1, params: { amount: 0.7 } },
    ])
    await waitFor(() => expect(screen.getByTestId('input-chain-device-1-presets-name').textContent).toBe('Tight'))
    // Repeat's list is not where it went.
    expect(made.effectPresets('repeat')).toEqual([])
    expect(screen.getByTestId(`${CELL}-name`).getAttribute('title')).toContain('of 3')
  })

  it('adds an effect on a saved preset from the Add effect list, by its values', async () => {
    const made = new MadeLibrary()
    made.saveEffectPreset({ name: 'Soft slap', deviceId: 'repeat', deviceVersion: 1, params: { amount: 0.33 } })
    const { live } = await withRepeatOnMic(made)
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-repeat'))
    const mine = screen.getByTestId('pick-preset-soft-slap')
    expect(mine.hasAttribute('data-yours')).toBe(true)
    expect(screen.getByTestId('pick-preset-dub').hasAttribute('data-yours')).toBe(false)
    // The saved one leads the names.
    expect(mine.compareDocumentPosition(screen.getByTestId('pick-preset-slap')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    fireEvent.click(mine)
    expect(screen.getByTestId('pick-action').textContent).toBe('Add on Soft slap to Mic')
    await press(search(), 'Enter')
    await waitFor(() => expect(mic(live).map((d) => d.id)).toEqual(['repeat', 'repeat']))
    expect(mic(live)[1].getParam('amount')).toBeCloseTo(0.33)
    expect(screen.getByTestId('input-chain-device-1-presets-name').textContent).toBe('Soft slap')
    expect(JSON.stringify(live.arbiter.score)).not.toContain('Soft slap')
    // One undo takes the effect off again.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(mic(live)).toHaveLength(1)
  })

  it('swaps an effect for another on a preset that was saved for it', async () => {
    const made = new MadeLibrary()
    made.saveEffectPreset({ name: 'Tight', deviceId: 'qwert', deviceVersion: 1, params: { amount: 0.7 } })
    const { live } = await withRepeatOnMic(made)
    fireEvent.click(screen.getByTestId('input-chain-swap-0'))
    type(search(), 'qwert')
    fireEvent.click(screen.getByTestId('pick-preset-tight'))
    await press(search(), 'Enter')
    await waitFor(() => expect(mic(live).map((d) => d.id)).toEqual(['qwert']))
    expect(amountOf(live)).toBeCloseTo(0.7)
    expect(JSON.stringify(live.arbiter.score)).not.toContain('Tight')
  })

  it('plays a saved preset by its values, in the list and before the effect is added', async () => {
    const made = new MadeLibrary()
    made.saveEffectPreset({ name: 'Soft slap', deviceId: 'tape-echo', deviceVersion: 1, params: { amount: 0.33 } })
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    // A preview renders the library's own effects: this one goes by the id of one of them.
    await withRepeatOnMic(made, preview, 'tape-echo')
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    fireEvent.click(screen.getByTestId(`${CELL}-play-soft-slap`))
    const heard = expect.objectContaining({
      id: 'effect-preset:tape-echo:Soft slap',
      name: 'Repeat · Soft slap',
      effects: [{ deviceId: 'tape-echo', params: { amount: 0.33 } }],
    })
    expect(preview.play).toHaveBeenLastCalledWith(heard)
    await press(screen.getByTestId(`${CELL}-search`), 'Escape')
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-tape-echo'))
    fireEvent.click(screen.getByTestId('pick-preset-soft-slap'))
    fireEvent.click(screen.getByTestId('pick-preset-play'))
    expect(preview.play).toHaveBeenCalledTimes(2)
    expect(preview.play).toHaveBeenLastCalledWith(heard)
  })

  it('says what the save cell, its field and a saved row do', async () => {
    const missing = () => undescribedControls(document.body)
    const said = (testId: string) =>
      screen.getByTestId(testId).closest('[data-lm-info]')?.getAttribute('data-lm-info') ?? ''
    const { live } = await withRepeatOnMic()
    expect(missing()).toEqual([])
    fireEvent.click(screen.getByTestId(SAVE))
    expect(missing()).toEqual([])
    expect(said(`${SAVE}-name`)).toMatch(/always load what they came with/)
    expect(said(`${SAVE}-action`)).toMatch(/Key: Enter\./)
    type(nameField(), 'Dub')
    expect(missing()).toEqual([])
    expect(said(`${SAVE}-action`)).toMatch(/^Held/)
    expect(said(`${SAVE}-action`)).not.toMatch(/Key: Enter/)
    await turn(live, 0.33)
    type(nameField(), 'Soft slap')
    await press(nameField(), 'Enter')
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    expect(missing()).toEqual([])
    expect(said(`${CELL}-row-soft-slap`)).toMatch(/You saved this one/)
    expect(said(`${CELL}-delete-soft-slap`)).toMatch(/for good/)
    type(screen.getByTestId(`${CELL}-search`), 'soft')
    expect(missing()).toEqual([])
  })
})

describe('The Instrument block', () => {
  it('names the instrument and its preset, and steps through the presets without opening anything', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    expect(screen.getByTestId('instrument-name').textContent).toBe('Pad')
    // Fresh from the list the knobs are where the device starts them: no preset is on.
    expect(screen.getByTestId('instrument-preset').textContent).toBe('Default')
    expect(screen.getByTestId('preset-position').textContent).toBe('– of 3')
    const next = screen.getByTestId('preset-next')
    const previous = screen.getByTestId('preset-previous')
    expect(next.getAttribute('title')).toContain('next preset')

    await act(async () => fireEvent.click(next))
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Soft'))
    expect(amount(live)).toBeCloseTo(0.2)
    expect(screen.getByTestId('preset-position').textContent).toBe('1 of 3')
    await act(async () => fireEvent.click(next))
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Loud'))
    expect(amount(live)).toBeCloseTo(0.9)
    expect(screen.getByTestId('preset-position').textContent).toBe('2 of 3')
    // Round the ends.
    await act(async () => fireEvent.click(next))
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Quux'))
    await act(async () => fireEvent.click(next))
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Soft'))
    await act(async () => fireEvent.click(previous))
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Quux'))
    expect(amount(live)).toBeCloseTo(0.6)
    expect(screen.queryByTestId('sound-picker')).toBeNull()
    // A preset is knob values in the arrangement, so undo takes it off again;
    // steps made one right after another are one step of the history, as the turns of a knob are.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Default'))
    expect(amount(live)).toBeCloseTo(0.5)
  })

  it('says no preset once a knob has left the preset', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    await act(async () => fireEvent.click(screen.getByTestId('preset-next')))
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Soft'))
    act(() => live.synth.device.setParam('amount', 0.33))
    expect(screen.getByTestId('instrument-preset').textContent).toBe('No preset')
    expect(screen.getByTestId('preset-position').textContent).toBe('– of 3')
  })

  it('has no presets to step through on the sine', async () => {
    const { live } = await buildEngine()
    render(<Keys live={live} />)
    expect(screen.getByTestId('instrument-name').textContent).toBe('Sine')
    expect(screen.getByTestId('instrument-preset').textContent).toBe('No presets')
    expect(screen.getByTestId('preset-position').textContent).toBe('none')
    expect((screen.getByTestId('preset-next') as HTMLButtonElement).disabled).toBe(true)
    // The panel beside it no longer carries a preset list of its own.
    expect(within(screen.getByTestId('instrument-panel')).queryByRole('combobox')).toBeNull()
  })
})

describe('The instrument and preset picker', () => {
  it('opens from either name, on what is loaded, and counts instruments and presets together', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    const name = screen.getByTestId('instrument-name')
    expect(name.getAttribute('aria-haspopup')).toBe('dialog')
    fireEvent.click(name)
    expect(name.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByRole('dialog', { name: 'Instrument and preset for Keys' })).toBeTruthy()
    expect(document.activeElement).toBe(soundSearch())
    expect(soundSearch().getAttribute('placeholder')).toBe('Search instruments and presets')
    const instruments = live.engine.devices.list().filter((d) => d.category === 'instrument')
    const presets = instruments.reduce((count, d) => count + Object.keys(d.presets ?? {}).length, 0)
    expect(screen.getByTestId('sound-search-count').textContent).toBe(String(instruments.length + presets))
    expect(screen.getByTestId('sound-filter-instruments').textContent).toBe(`Instruments${instruments.length}`)
    expect(screen.getByTestId('sound-filter-presets').textContent).toBe(`Presets${presets}`)
    // The loaded instrument is the one shown, marked, with its presets beside it.
    const pad = screen.getByTestId('instrument-pad')
    expect(pad.getAttribute('aria-selected')).toBe('true')
    expect(pad.textContent).toContain('on Keys')
    expect(pad.textContent).toContain('3')
    expect(presetOptions()).toEqual(['pad-soft', 'pad-loud', 'pad-quux'])
    expect(screen.getByTestId('sound-on-row').textContent).toContain('Pad')
    expect(screen.getByTestId('sound-action').textContent).toBe('Pad is on Keys')
    expect((screen.getByTestId('sound-action') as HTMLButtonElement).disabled).toBe(true)
    // Under the action, what Shift adds to Return, as under the action of the effect picker.
    expect(screen.getByTestId('sound-action').parentElement!.textContent).toBe('Pad is on Keysshift returnloads and stays open')
    await press(soundSearch(), 'Escape')
    expect(document.activeElement).toBe(name)

    // From the preset's name the cursor starts among the presets.
    fireEvent.click(screen.getByTestId('instrument-preset'))
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Pad · Soft')
    // The tick keeps what plays over the presets; off, the line is gone.
    expect(screen.getByTestId('sound-on-channel').classList.contains('lm-tick')).toBe(true)
    fireEvent.click(screen.getByTestId('sound-on-channel'))
    expect(screen.queryByTestId('sound-on-row')).toBeNull()
  })

  it('narrows to a family from the column beside the list, which counts each and marks the one the cursor is in', async () => {
    const { live, ctx } = await withInstruments()
    registerFake(live, ctx, 'drum-kit', 'Drum Kit', 'instrument', { presets: { Beat: { amount: 0.3 } } })
    render(<Keys live={live} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    const column = screen.getByRole('group', { name: 'Family of instruments' })
    const families = () => within(column).getAllByRole('button')
    const numberOn = (family: HTMLElement) => Number(family.textContent!.replace(/\D/g, ''))
    const listed = () => within(screen.getByTestId('instrument-list')).getAllByRole('option').length
    const all = listed()
    // Each family has its number, and together they are the whole list.
    expect(families().reduce((sum, family) => sum + numberOn(family), 0)).toBe(all)
    // The one the shown instrument is of has a mark, and none is pressed.
    expect(families().filter((family) => family.hasAttribute('data-here'))).toHaveLength(1)
    expect(families().every((family) => family.getAttribute('aria-pressed') === 'false')).toBe(true)
    const drums = screen.getByTestId('sound-family-drum')
    fireEvent.click(drums)
    expect(drums.getAttribute('aria-pressed')).toBe('true')
    expect(listed()).toBe(numberOn(drums))
    expect(screen.getByTestId('instrument-drum-kit')).toBeTruthy()
    expect(screen.queryByTestId('instrument-pad')).toBeNull()
    expect(undescribedControls(screen.getByTestId('sound-picker'))).toEqual([])
    // The search goes on inside it, and a second press lists every family again.
    type(soundSearch(), 'quux')
    expect(screen.getByTestId('sound-search-count').textContent).toMatch(/^0/)
    type(soundSearch(), '')
    fireEvent.click(drums)
    expect(listed()).toBe(all)
  })

  it('shows an instrument as the effect picker shows an effect: its square, its name on the colour of its plate, its star', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    expect(screen.getByTestId('instrument-plate-pad')).toBeTruthy()
    const detail = within(screen.getByTestId('sound-detail'))
    expect(detail.getByTestId('sound-detail-head').textContent).toContain('Pad')
    // Its presets do not say its name again.
    expect(detail.getByTestId('preset-row-pad-soft').textContent).not.toContain('Pad')
    fireEvent.click(detail.getByTestId('sound-detail-star'))
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    expect(within(screen.getByTestId('instrument-list')).getAllByRole('option').map((row) => row.getAttribute('data-testid'))).toEqual(['instrument-pad'])
    expect(undescribedControls(screen.getByTestId('sound-picker'))).toEqual([])
  })

  it('says in a few words what an instrument is, and on a preset found in another instrument whose it is', async () => {
    const { live, ctx } = await withInstruments()
    registerFake(live, ctx, 'bell', 'Bell', 'instrument', { presets: BELL_PRESETS, description: 'Struck glass: it rings on, and on.' })
    render(<Keys live={live} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    // Pad has no words of its own, so its family stands there.
    expect(screen.queryByTestId('sound-detail-says')).toBeNull()
    expect(screen.getByTestId('sound-detail').textContent).toContain('built in')
    fireEvent.click(screen.getByTestId('instrument-bell'))
    const says = screen.getByTestId('sound-detail-says')
    expect(says.textContent).toBe('Struck glass')
    // All of it is a hover away, and in the info view.
    expect(says.getAttribute('title')).toBe('Struck glass: it rings on, and on.')
    expect(findInfo(says, document.body)?.entry.text).toBe('Struck glass: it rings on, and on.')
    expect(undescribedControls(screen.getByTestId('sound-picker'))).toEqual([])

    type(soundSearch(), 'd')
    fireEvent.click(screen.getByTestId('instrument-pad'))
    const own = screen.getByTestId('preset-row-pad-loud')
    const other = screen.getByTestId('preset-row-bell-dark')
    expect(own.hasAttribute('data-elsewhere')).toBe(false)
    expect(own.textContent).not.toContain('Pad')
    expect(other.hasAttribute('data-elsewhere')).toBe(true)
    expect(other.textContent).toContain('Bell')
    expect(undescribedControls(screen.getByTestId('sound-picker'))).toEqual([])
  })

  it('opens with the row the cursor is on brought into view, in either column, and moves a page on the page keys', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    const instruments = () => screen.getByTestId('instrument-list')
    const presets = () => screen.getByTestId('preset-list')
    let asked = askedIntoView(() => fireEvent.click(screen.getByTestId('instrument-name')))
    expect(asked).toContain(screen.getByTestId('instrument-pad'))
    expect(headsWithNoRoom(instruments())).toEqual([])
    expect(headsWithNoRoom(presets())).toEqual([])
    // Nothing is laid out here, so a page is ten rows; the cursor stops at both ends.
    const last = within(instruments()).getAllByRole('option').length - 1
    const from = cursorAt(instruments())
    await press(soundSearch(), 'PageDown')
    expect(cursorAt(instruments())).toBe(Math.min(from + 10, last))
    await press(soundSearch(), 'PageUp')
    expect(cursorAt(instruments())).toBe(Math.max(0, Math.min(from + 10, last) - 10))
    await press(soundSearch(), 'Escape')
    // From the preset's name the cursor is among the presets.
    asked = askedIntoView(() => fireEvent.click(screen.getByTestId('instrument-preset')))
    const row = document.getElementById(soundSearch().getAttribute('aria-activedescendant')!)!
    expect(presets().contains(row)).toBe(true)
    expect(asked).toContain(row)
    await press(soundSearch(), 'PageDown')
    expect(cursorAt(presets())).toBe(within(presets()).getAllByRole('option').length - 1)
  })

  it('loads an instrument alone with return, as the list did', async () => {
    const { live } = await withInstruments()
    const onPick = vi.fn()
    render(<Keys live={live} onPick={onPick} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    type(soundSearch(), 'bell')
    // Found by its own name: the cursor is on the instrument, with its presets shown.
    expect(screen.getByTestId('instrument-bell').getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId('instrument-bell').querySelector('mark')!.textContent).toBe('Bell')
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Bell')
    await press(soundSearch(), 'Enter')
    expect(onPick).toHaveBeenCalledWith('bell')
    expect(screen.queryByTestId('sound-picker')).toBeNull()
    await waitFor(() => expect(screen.getByTestId('instrument-name').textContent).toBe('Bell'))
    // Loaded as it is: no preset was put on it.
    expect(amount(live)).toBeCloseTo(0.5)
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual(['device:bell'])
  })

  it('hands the keys back to the cell when the instrument picked has loaded, the cell being held as the panel shut', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    const cell = screen.getByTestId('instrument-name')
    cell.focus()
    fireEvent.click(cell)
    expect(document.activeElement).toBe(soundSearch())
    type(soundSearch(), 'bell')
    await press(soundSearch(), 'Enter')
    expect(screen.queryByTestId('sound-picker')).toBeNull()
    await waitFor(() => expect(screen.getByTestId('instrument-name').textContent).toBe('Bell'))
    expect((screen.getByTestId('instrument-name') as HTMLButtonElement).disabled).toBe(false)
    // The names are held from the pick until the instrument is ready, and a held cell takes no focus.
    expect(document.activeElement).toBe(screen.getByTestId('instrument-name'))

    // The same for a preset of another instrument, from the preset's own cell.
    const preset = screen.getByTestId('instrument-preset')
    preset.focus()
    fireEvent.click(preset)
    type(soundSearch(), 'loud')
    await press(soundSearch(), 'Enter')
    await waitFor(() => expect(screen.getByTestId('instrument-name').textContent).toBe('Pad'))
    expect(document.activeElement).toBe(screen.getByTestId('instrument-preset'))
  })

  it('leaves the focus where a press put it while the instrument picked was loading', async () => {
    const { live } = await withInstruments()
    render(
      <>
        <Keys live={live} />
        <button type="button" data-testid="elsewhere" />
      </>,
    )
    fireEvent.click(screen.getByTestId('instrument-name'))
    type(soundSearch(), 'bell')
    await press(soundSearch(), 'Enter')
    screen.getByTestId('elsewhere').focus()
    await waitFor(() => expect(screen.getByTestId('instrument-name').textContent).toBe('Bell'))
    expect(document.activeElement).toBe(screen.getByTestId('elsewhere'))
  })

  it('leaves the keys on the page when the field was pressed, or a key struck, while the instrument picked was loading', async () => {
    const { live } = await withInstruments()
    // The swap waits until the test lets it land, so the press falls while the cell is held.
    const swap = live.setInstrument.bind(live)
    let land = () => {}
    vi.spyOn(live, 'setInstrument').mockImplementation(async (...args) => {
      await new Promise<void>((resolve) => (land = resolve))
      return swap(...args)
    })
    render(
      <>
        <Keys live={live} />
        <div data-testid="field" />
      </>,
    )
    const cell = () => screen.getByTestId('instrument-name') as HTMLButtonElement
    const pickDuring = async (name: string, meanwhile: () => void) => {
      fireEvent.click(cell())
      type(soundSearch(), name)
      await press(soundSearch(), 'Enter')
      expect(cell().disabled).toBe(true)
      meanwhile()
      await act(async () => land())
      await waitFor(() => expect(cell().disabled).toBe(false))
    }
    // Left alone, the cell takes the keys when the instrument is ready.
    await pickDuring('bell', () => {})
    expect(cell().textContent).toBe('Bell')
    expect(document.activeElement).toBe(cell())
    cell().blur()
    // A press on the field puts the focus nowhere, which is where it already was: the cell is owed nothing.
    await pickDuring('pad', () => fireEvent.pointerDown(screen.getByTestId('field')))
    expect(cell().textContent).toBe('Pad')
    expect(document.activeElement).toBe(document.body)
    // A key struck on the page says the same.
    await pickDuring('bell', () => fireEvent.keyDown(document.body, { key: 'ArrowRight' }))
    expect(cell().textContent).toBe('Bell')
    expect(document.activeElement).toBe(document.body)
  })

  it('leaves the cursor on what plays when a search finds nothing, so return loads nothing', async () => {
    const { live } = await withInstruments()
    const onPick = vi.fn()
    render(<Keys live={live} onPick={onPick} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    type(soundSearch(), 'zzzz')
    // Nothing answers, so there is no best answer to go to: not the first instrument of the list.
    expect(screen.getByTestId('instrument-pad').getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId('instrument-sine').getAttribute('aria-selected')).toBe('false')
    expect(screen.getByTestId('sound-action').textContent).toBe('Pad is on Keys')
    await press(soundSearch(), 'Enter')
    expect(onPick).not.toHaveBeenCalled()
    expect(live.instrumentId).toBe('pad')
    // The rest stay listed under No match, and one of them can still be shown and loaded by hand.
    fireEvent.click(screen.getByTestId('instrument-bell'))
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Bell')
    await press(soundSearch(), 'Enter')
    expect(onPick).toHaveBeenCalledWith('bell')
  })

  it('loads nothing on return when a search finds nothing under a chip that leaves out what plays', async () => {
    const { live } = await withInstruments()
    const onPick = vi.fn()
    render(<Keys live={live} onPick={onPick} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    // Bell alone is starred: under Starred the list has no row for Pad, which plays.
    fireEvent.click(screen.getByTestId('instrument-star-bell'))
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    type(soundSearch(), 'zzzz')
    await press(soundSearch(), 'Enter')
    expect(onPick).not.toHaveBeenCalled()
    expect(live.instrumentId).toBe('pad')
    // Nothing answers, and what plays is not listed to go back to: the cursor is on no row, not on the first one under No match.
    expect(screen.getByTestId('instrument-bell').getAttribute('aria-selected')).toBe('false')
    expect(screen.getByTestId('sound-action').textContent).toBe('Nothing to load')
    expect((screen.getByTestId('sound-action') as HTMLButtonElement).disabled).toBe(true)
    // The same search typed first and the chip pressed after it.
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    expect(screen.getByTestId('instrument-pad').getAttribute('aria-selected')).toBe('true')
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    await press(soundSearch(), 'Enter')
    expect(onPick).not.toHaveBeenCalled()
    // Down puts the cursor on the first row under No match, and Return then loads it.
    await press(soundSearch(), 'ArrowDown')
    expect(screen.getByTestId('instrument-bell').getAttribute('aria-selected')).toBe('true')
    await press(soundSearch(), 'Enter')
    expect(onPick).toHaveBeenCalledWith('bell')
  })

  it('loads nothing on return when a chip pressed after a search that found a preset leaves the search with nothing', async () => {
    const { live } = await withInstruments()
    const onPick = vi.fn()
    render(<Keys live={live} onPick={onPick} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    fireEvent.click(screen.getByTestId('instrument-star-bell'))
    // Found among Bell's presets: the cursor is on the preset, at the right.
    type(soundSearch(), 'dark')
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Bell · Dark')
    // Instruments has the search look at instruments' names alone, and none is called that.
    fireEvent.click(screen.getByTestId('sound-filter-instruments'))
    expect(screen.getByTestId('sound-search-count').textContent).toMatch(/^0 of /)
    // The cursor is back on what plays, as when the same search is typed under the chip: not on Bell's first preset.
    expect(screen.getByTestId('sound-action').textContent).toBe('Pad is on Keys')
    expect(screen.getByTestId('instrument-pad').getAttribute('aria-selected')).toBe('true')
    await press(soundSearch(), 'Enter')
    expect(onPick).not.toHaveBeenCalled()
    expect(live.instrumentId).toBe('pad')
    // Starred lists Bell alone and no preset of it: the search that found Dark there finds nothing, and Bell is not loaded bare.
    fireEvent.click(screen.getByTestId('sound-filter-instruments'))
    type(soundSearch(), 'dar')
    type(soundSearch(), 'dark')
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Bell · Dark')
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    expect(screen.getByTestId('sound-action').textContent).toBe('Nothing to load')
    await press(soundSearch(), 'Enter')
    expect(onPick).not.toHaveBeenCalled()
    // A chip that leaves the search its answer leaves the cursor on it.
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    type(soundSearch(), 'dar')
    type(soundSearch(), 'dark')
    fireEvent.click(screen.getByTestId('sound-filter-presets'))
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Bell · Dark')
  })

  it('finds a preset in another instrument, and one return swaps the instrument and puts the preset on', async () => {
    const { live } = await withInstruments()
    const onPick = vi.fn()
    render(<Keys live={live} onPick={onPick} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    type(soundSearch(), 'glassy')
    // One preset in all, and the instrument that has it leads the list.
    const total = screen.getByTestId('sound-search-count').textContent!.split(' of ')[1]
    expect(screen.getByTestId('sound-search-count').textContent).toBe(`1 of ${total}`)
    expect(screen.getByTestId('sound-filter-instruments').textContent).toBe('Instruments0')
    expect(screen.getByTestId('sound-filter-presets').textContent).toBe('Presets1')
    const left = within(screen.getByTestId('instrument-list')).getAllByRole('option')
    expect(left[0].getAttribute('data-testid')).toBe('instrument-bell')
    expect(left[0].textContent).toContain('1 of 2')
    // The match leads its instrument's presets, the rest follow dimmed; the cursor is on the match.
    expect(presetOptions()).toEqual(['bell-glassy', 'bell-dark'])
    const row = screen.getByTestId('preset-row-bell-glassy')
    expect(row.getAttribute('aria-selected')).toBe('true')
    expect(row.querySelector('mark')!.textContent).toBe('Glassy')
    expect(soundSearch().getAttribute('aria-activedescendant')).toBe(row.id)
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Bell · Glassy')

    await press(soundSearch(), 'Enter')
    expect(onPick).toHaveBeenCalledWith('bell')
    expect(screen.queryByTestId('sound-picker')).toBeNull()
    await waitFor(() => expect(live.instrumentId).toBe('bell'))
    // The instrument starts on the preset: one edit, so one undo step takes both back.
    await waitFor(() => expect(amount(live)).toBeCloseTo(0.75))
    expect(screen.getByTestId('instrument-name').textContent).toBe('Bell')
    expect(screen.getByTestId('instrument-preset').textContent).toBe('Glassy')
    expect(screen.getByTestId('preset-position').textContent).toBe('1 of 2')
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)[0]).toBe('preset:bell:Glassy')
  })

  it('puts the preset on even when the block is gone before the instrument has loaded', async () => {
    const { live } = await withInstruments()
    const view = render(<Keys live={live} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    type(soundSearch(), 'glassy')
    await press(soundSearch(), 'Enter')
    // Another channel's tab, or the Mix view, takes the Keys chain off the screen while the swap runs.
    view.unmount()
    await waitFor(() => expect(live.instrumentId).toBe('bell'))
    expect(amount(live)).toBeCloseTo(0.75)
  })

  it('lists matches from other instruments under the shown one, and loads one with a double-click', async () => {
    const { live, ctx } = await withInstruments()
    registerFake(live, ctx, 'harp', 'Harp', 'instrument', { presets: { 'Quux pluck': { amount: 0.3 } } })
    render(<Keys live={live} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    // Shown alone, the presets of the instrument are under the line that names it, with no head to name it again.
    expect(screen.queryByTestId('preset-group-own')).toBeNull()
    type(soundSearch(), 'quux')
    // Two instruments have one. The one that plays is shown, its match first;
    // the other's is under "In other instruments", with its instrument's name.
    // The pane has the name of the shown one over both.
    expect(screen.getByTestId('sound-detail-head').textContent).toContain('Pad')
    expect(screen.getByTestId('preset-group-own').textContent).toBe('Presets3')
    expect(screen.getByTestId('preset-group-others').textContent).toBe('In other instruments1')
    expect(presetOptions()).toEqual(['pad-quux', 'pad-soft', 'pad-loud', 'harp-quux-pluck'])
    expect(screen.getByTestId('preset-row-harp-quux-pluck').textContent).toContain('Harp')
    expect(screen.getByTestId('preset-row-pad-quux').textContent).not.toContain('Pad')
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Pad · Quux')
    // Down walks from the shown instrument's presets into the others.
    await press(soundSearch(), 'ArrowDown')
    await press(soundSearch(), 'ArrowDown')
    await press(soundSearch(), 'ArrowDown')
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Harp · Quux pluck')
    // Left goes back to the instruments, right into the presets again.
    await press(soundSearch(), 'ArrowLeft')
    expect(screen.getByTestId('sound-action').textContent).toBe('Pad is on Keys')
    await press(soundSearch(), 'ArrowRight')
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Harp · Quux pluck')

    await act(async () => fireEvent.doubleClick(screen.getByTestId('preset-row-harp-quux-pluck')))
    await waitFor(() => expect(live.instrumentId).toBe('harp'))
    await waitFor(() => expect(amount(live)).toBeCloseTo(0.3))
    await waitFor(() => expect(screen.getByTestId('instrument-preset').textContent).toBe('Quux pluck'))
  })

  it('puts a preset of the loaded instrument on at once, and shift and return keeps the panel', async () => {
    const { live } = await withInstruments()
    const onPick = vi.fn()
    render(<Keys live={live} onPick={onPick} />)
    fireEvent.click(screen.getByTestId('instrument-preset'))
    type(soundSearch(), 'loud')
    expect(screen.getByTestId('sound-action').textContent).toBe('Load Pad · Loud')
    await press(soundSearch(), 'Enter', true)
    await waitFor(() => expect(amount(live)).toBeCloseTo(0.9))
    expect(onPick).not.toHaveBeenCalled()
    expect(screen.getByTestId('sound-picker')).toBeTruthy()
    // The row that is loaded is marked, and the row at the top says what plays.
    expect(screen.getByTestId('preset-row-pad-loud').textContent).toContain('on Keys')
    expect(screen.getByTestId('sound-on-row').textContent).toContain('Loud')
    expect(screen.getByTestId('instrument-preset').textContent).toBe('Loud')
  })

  it('stars instruments and presets, and lists only those under Starred', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    fireEvent.click(screen.getByTestId('preset-star-pad-loud'))
    fireEvent.click(screen.getByTestId('instrument-star-bell'))
    expect(screen.getByTestId('preset-star-pad-loud').getAttribute('aria-pressed')).toBe('true')
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toEqual([
      'preset:pad:Loud',
      'device:bell',
    ])
    // Starring loaded nothing.
    expect(amount(live)).toBeCloseTo(0.5)
    const starred = screen.getByTestId('sound-filter-starred')
    expect(starred.textContent).toBe('Starred2')
    fireEvent.click(starred)
    expect(
      within(screen.getByTestId('instrument-list'))
        .getAllByRole('option')
        .map((row) => row.getAttribute('data-testid')),
    ).toEqual(['instrument-bell', 'instrument-pad'])
    expect(screen.getByTestId('sound-search-count').textContent).toMatch(/^2 of \d+$/)
    fireEvent.click(screen.getByTestId('instrument-pad'))
    expect(presetOptions()).toEqual(['pad-loud'])
  })

  it('plays a preset from its row without loading it, where the page offers a preview', async () => {
    const { live } = await withInstruments()
    const preview: PresetPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    const { rerender } = render(<Keys live={live} preview={preview} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    const play = screen.getByTestId('preset-play-pad-loud')
    expect(play.getAttribute('title')).toContain('without loading it')
    fireEvent.click(play)
    expect(preview.play).toHaveBeenCalledWith(
      expect.objectContaining({
        id: 'device-preset:pad:Loud',
        instrument: { deviceId: 'pad', preset: 'Loud' },
        effects: [],
      }),
    )
    expect(amount(live)).toBeCloseTo(0.5)
    expect(screen.getByTestId('sound-picker')).toBeTruthy()
    // While it sounds the cell stops it.
    rerender(<Keys live={live} preview={{ ...preview, playingId: 'device-preset:pad:Loud' }} />)
    expect(screen.getByTestId('preset-play-pad-loud').getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(screen.getByTestId('preset-play-pad-loud'))
    expect(preview.stop).toHaveBeenCalled()
  })

  it('puts the cursor on the preset whose play cell is pressed, and return there loads what is heard', async () => {
    const { live } = await withInstruments()
    const preview: PresetPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    render(<Keys live={live} preview={preview} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    const play = screen.getByTestId('preset-play-pad-loud')
    play.focus()
    fireEvent.click(play)
    expect(screen.getByTestId('preset-row-pad-loud').getAttribute('aria-selected')).toBe('true')
    expect(amount(live)).toBeCloseTo(0.5)
    await act(async () => {
      expect(fireEvent.keyDown(play, { key: 'Enter' })).toBe(false)
    })
    // The preset is on, the preview is stopped and the panel is closed; the cell was not pressed again.
    await waitFor(() => expect(amount(live)).toBeCloseTo(0.9))
    expect(preview.play).toHaveBeenCalledTimes(1)
    expect(preview.stop).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('sound-picker')).toBeNull()
  })

  it('stops the preview when an instrument or a preset is loaded', async () => {
    const { live } = await withInstruments()
    const preview: PresetPreview = { playingId: 'device-preset:bell:Glassy', renderingId: null, play: vi.fn(), stop: vi.fn() }
    render(<Keys live={live} preview={preview} />)
    // A preset of the loaded instrument, with the panel kept open.
    fireEvent.click(screen.getByTestId('instrument-preset'))
    type(soundSearch(), 'loud')
    await press(soundSearch(), 'Enter', true)
    expect(preview.stop).toHaveBeenCalledTimes(1)
    // Another instrument.
    type(soundSearch(), 'bell')
    await press(soundSearch(), 'Enter')
    expect(preview.stop).toHaveBeenCalledTimes(2)
    await waitFor(() => expect(live.instrumentId).toBe('bell'))
  })

  it('has no play cells where there is no preview', async () => {
    const { live } = await withInstruments()
    render(<Keys live={live} />)
    fireEvent.click(screen.getByTestId('instrument-name'))
    expect(screen.queryByTestId('preset-play-pad-loud')).toBeNull()
  })
})

describe('The pickers in the info view', () => {
  /** What the info view would say with the pointer on the element with this test id. */
  const said = (testId: string) => screen.getByTestId(testId).closest('[data-lm-info]')?.getAttribute('data-lm-info') ?? ''
  // A picker hangs in the page, outside what opened it: the whole page is looked through.
  const missing = () => undescribedControls(document.body)

  it('says what every cell, chip and row of the Add effect picker does, as the list is narrowed', async () => {
    const { live } = await withEffects()
    render(<Chain live={live} channel="instrument" />)
    expect(missing()).toEqual([])
    expect(said('instrument-chain-add')).toMatch(/Opens/)
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    expect(missing()).toEqual([])
    expect(said('pick-search')).not.toBe('')
    expect(said('pick-row-repeat')).not.toBe('')
    expect(said('pick-action')).toMatch(/Key: Enter\./)

    // A row starred, the Starred chip on, and a search that finds nothing.
    fireEvent.click(screen.getByTestId('pick-star-repeat'))
    expect(said('pick-star-repeat')).toMatch(/starred/i)
    fireEvent.click(screen.getByTestId('instrument-chain-add-context-starred'))
    expect(missing()).toEqual([])
    type(search(), 'no effect is called this')
    expect(screen.getByTestId('pick-empty')).toBeTruthy()
    expect(missing()).toEqual([])
    expect(said('pick-empty')).not.toBe('')
    fireEvent.click(screen.getByTestId('instrument-chain-add-context-all'))
    type(search(), 'repeat')
    expect(missing()).toEqual([])
  })

  it('says what an effect\'s preset cell and every cell, chip and row of its list do', async () => {
    const { live, ctx } = await withEffects()
    registerFake(live, ctx, 'tape-echo', 'Tape Echo', 'delay', { presets: { Slap: { amount: 0.2 }, Dub: { amount: 0.8 } } })
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    render(<Chain live={live} channel="input" preview={preview} />)
    // The presets in the Add effect picker, with none picked and with one.
    fireEvent.click(screen.getByTestId('input-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-tape-echo'))
    expect(missing()).toEqual([])
    expect(said('pick-preset-play')).toMatch(/None is picked/)
    expect(said('pick-preset-dub')).toMatch(/picks Dub and adds nothing yet/)
    // The line over them says how one is picked, and then which one is.
    expect(screen.getByTestId('pick-detail').textContent).toContain('press to pick, twice to add')
    fireEvent.click(screen.getByTestId('pick-preset-dub'))
    expect(missing()).toEqual([])
    expect(screen.getByTestId('pick-detail').textContent).not.toContain('press to pick')
    expect(screen.getByTestId('pick-preset-picked').textContent).toBe('picked, not added yet')
    expect(said('pick-preset-dub')).toMatch(/^Picked/)
    expect(said('pick-preset-play')).toMatch(/without adding it/)
    expect(said('pick-action')).toContain('on its preset Dub')
    await press(search(), 'Enter')
    await waitFor(() => expect(live.input.strip.inserts).toHaveLength(1))

    // The cell on the effect, and its list.
    const cell = 'input-chain-device-0-presets'
    expect(missing()).toEqual([])
    for (const part of ['name', 'previous', 'next']) expect(said(`${cell}-${part}`), part).not.toBe('')
    fireEvent.click(screen.getByTestId(`${cell}-name`))
    expect(missing()).toEqual([])
    expect(said(`${cell}-search`)).not.toBe('')
    expect(said(`${cell}-row-dub`)).toMatch(/on Dub now/)
    expect(said(`${cell}-row-slap`)).toMatch(/one undo takes back/)
    expect(said(`${cell}-play-slap`)).toMatch(/without loading it/)
    expect(said(`${cell}-action`)).not.toBe('')
    for (const filter of ['starred', 'recent']) {
      fireEvent.click(screen.getByTestId(`${cell}-filter-${filter}`))
      expect(missing(), filter).toEqual([])
      fireEvent.click(screen.getByTestId(`${cell}-filter-${filter}`))
    }
    type(screen.getByTestId(`${cell}-search`), 'no preset is called this')
    expect(missing()).toEqual([])
  })

  it('says what the Instrument block and every cell, chip and row of its picker do', async () => {
    const { live } = await withInstruments()
    const preview: PresetPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    render(<Keys live={live} preview={preview} />)
    expect(missing()).toEqual([])
    for (const id of ['instrument-name', 'instrument-preset', 'preset-previous', 'preset-next']) {
      expect(said(id), id).not.toBe('')
    }

    fireEvent.click(screen.getByTestId('instrument-name'))
    expect(missing()).toEqual([])
    expect(said('sound-search')).not.toBe('')
    expect(said('instrument-pad')).not.toBe('')
    expect(said('preset-play-pad-loud')).toMatch(/without loading/)

    for (const filter of ['sound-filter-presets', 'sound-filter-starred', 'sound-filter-instruments']) {
      fireEvent.click(screen.getByTestId(filter))
      expect(missing(), filter).toEqual([])
    }
    type(soundSearch(), 'Glassy')
    expect(missing()).toEqual([])
    type(soundSearch(), 'no sound is called this')
    expect(missing()).toEqual([])
  })
})
