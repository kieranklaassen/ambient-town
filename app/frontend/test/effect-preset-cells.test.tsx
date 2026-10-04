// @vitest-environment jsdom
//
// The two cells an effect carries for its presets, drawn alone over a small
// stand-in effect: the list its preset name opens, and the panel its save
// cell opens. What a search that finds nothing leaves Return to do, and what
// Save says when the browser does not keep the preset.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { DeviceRegistry, type Device, type DeviceChangeListener, type StorageLike } from '@kieranklaassen/live-mix'
import { findInfo } from '@kieranklaassen/live-mix/react'

import SavePresetCell from '@/pages/live/effect-preset-save'
import EffectPresets from '@/pages/live/effect-presets'
import { MADE_LIBRARY_KEY, MadeLibrary } from '@/pages/live/made-library'
import { resetPickPrefs } from '@/pages/live/pick-prefs'
import { SavedEffectPresetsProvider } from '@/pages/live/saved-effect-presets'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  window.localStorage.clear()
  resetPickPrefs()
})

const AMOUNT = { id: 0, name: 'Amount', min: 0, max: 1, default: 0.5, taper: 'linear', unit: '' } as const
const CELL = 'cell'
const SAVE = 'save'

/** An effect with one knob that tells when the knob moves, and a registry that has it with three presets. */
function repeat() {
  let amount: number = AMOUNT.default
  const listeners = new Set<DeviceChangeListener>()
  const node = {} as AudioNode
  const device = {
    id: 'repeat',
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
  } as unknown as Device
  const registry = new DeviceRegistry()
  registry.register({
    id: 'repeat',
    name: 'Repeat',
    kind: 'wasm',
    category: 'delay',
    version: 1,
    params: { amount: AMOUNT },
    presets: { Slap: { amount: 0.2 }, Dub: { amount: 0.8 }, 'Long trail': { amount: 0.6 } },
    create: async () => device,
  })
  return { device, registry, amount: () => amount }
}

/** The effect's preset cell and its save cell, on a page that keeps saved presets in `made`. */
function draw(made = new MadeLibrary()) {
  const effect = repeat()
  const view = render(
    <SavedEffectPresetsProvider made={made} describe={(id) => effect.registry.get(id)}>
      <EffectPresets device={effect.device} registry={effect.registry} channelLabel="Mic" testId={CELL} />
      <SavePresetCell device={effect.device} registry={effect.registry} channelLabel="Mic" testId={SAVE} />
    </SavedEffectPresetsProvider>,
  )
  return { ...effect, ...view, made }
}

const type = (field: HTMLElement, value: string) => fireEvent.change(field, { target: { value } })
const press = (field: HTMLElement, key: string) =>
  act(async () => {
    fireEvent.keyDown(field, { key })
  })

describe('An effect’s preset list when the search finds nothing', () => {
  const field = () => screen.getByTestId(`${CELL}-search`)
  const action = () => screen.getByTestId(`${CELL}-action`) as HTMLButtonElement
  const cursorRow = () =>
    within(screen.getByTestId(`${CELL}-list`))
      .getAllByRole('option')
      .find((row) => row.getAttribute('aria-selected') === 'true')
      ?.getAttribute('data-testid')

  it('has no row for Return to load, and the foot says there is nothing to load', async () => {
    const { amount } = draw()
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    type(field(), 'qqzz')
    expect(screen.getByTestId(`${CELL}-search-count`).textContent).toBe('0 of 3')
    // The presets stay listed, dimmed, and none of them is the cursor.
    expect(within(screen.getByTestId(`${CELL}-list`)).getAllByRole('option')).toHaveLength(3)
    expect(cursorRow()).toBeUndefined()
    expect(field().hasAttribute('aria-activedescendant')).toBe(false)
    expect(action().textContent).toBe('Nothing to load')
    expect(action().disabled).toBe(true)
    expect(findInfo(action())?.entry.text).toContain('The search found no preset of Repeat')
    await press(field(), 'Enter')
    expect(amount()).toBeCloseTo(0.5)
    expect(screen.getByTestId(`${CELL}-picker`)).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('loads none of your own presets either, though they lead the list', async () => {
    const made = new MadeLibrary()
    made.saveEffectPreset({ name: 'Soft slap', deviceId: 'repeat', deviceVersion: 1, params: { amount: 0.33 } })
    const { amount } = draw(made)
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    type(field(), 'qqzz')
    expect(cursorRow()).toBeUndefined()
    await press(field(), 'Enter')
    expect(amount()).toBeCloseTo(0.5)
  })

  it('still lets Down and Up put the cursor on a dimmed row, which Return then loads', async () => {
    const { amount } = draw()
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    type(field(), 'qqzz')
    // Down takes the first of them, Up the last.
    await press(field(), 'ArrowUp')
    expect(cursorRow()).toBe(`${CELL}-row-long-trail`)
    type(field(), 'qqz')
    expect(cursorRow()).toBeUndefined()
    await press(field(), 'ArrowDown')
    expect(cursorRow()).toBe(`${CELL}-row-slap`)
    expect(action().textContent).toBe('Load Slap')
    expect(action().disabled).toBe(false)
    await press(field(), 'Enter')
    expect(amount()).toBeCloseTo(0.2)
    expect(screen.queryByTestId(`${CELL}-picker`)).toBeNull()
  })

  it('goes to the first preset found as soon as the search finds one', () => {
    draw()
    fireEvent.click(screen.getByTestId(`${CELL}-name`))
    type(field(), 'qqzz')
    type(field(), 'trail')
    expect(cursorRow()).toBe(`${CELL}-row-long-trail`)
    expect(action().textContent).toBe('Load Long trail')
  })
})

/** Storage that takes nothing for what is made, as a full or blocked one does. */
function refusing(): StorageLike {
  return {
    getItem: () => null,
    setItem: (key) => {
      if (key === MADE_LIBRARY_KEY) throw new Error('QuotaExceededError')
    },
    removeItem: () => {},
  }
}

describe('Saving a preset in a browser that does not keep it', () => {
  const field = () => screen.getByTestId(`${SAVE}-name`) as HTMLInputElement
  const note = () => screen.getByTestId(`${SAVE}-note`)
  const action = () => screen.getByTestId(`${SAVE}-action`) as HTMLButtonElement

  async function saveAs(name: string) {
    fireEvent.click(screen.getByTestId(SAVE))
    type(field(), name)
    await press(field(), 'Enter')
  }

  it('says so at once, with the panel left open on it', async () => {
    const { made } = draw(new MadeLibrary(refusing()))
    await saveAs('Soft slap')
    // The preset is there for this visit, and the plate names it.
    expect(made.saved).toBe(false)
    expect(made.effectPresets('repeat').map((preset) => preset.name)).toEqual(['Soft slap'])
    expect(screen.getByTestId(`${CELL}-name`).textContent).toBe('Soft slap')
    // The panel did not close: it says what became of the preset, as an alert.
    expect(screen.getByTestId(`${SAVE}-panel`)).toBeTruthy()
    expect(note().getAttribute('role')).toBe('alert')
    expect(note().textContent).toContain('Soft slap is saved, but this browser is not keeping what is made')
    expect(note().textContent).toContain('until the page closes')
    expect(action().textContent).toBe('Close')
    expect(action().disabled).toBe(false)
    expect(findInfo(action())?.entry.text).toContain('Soft slap')
    expect(undescribedControls(document.body)).toEqual([])
    // A second Return closes it, and saves nothing more.
    await press(field(), 'Enter')
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()
    expect(made.effectPresets('repeat')).toHaveLength(1)
  })

  it('closes on Escape as well, with the focus back on the save cell', async () => {
    draw(new MadeLibrary(refusing()))
    await saveAs('Soft slap')
    await press(field(), 'Escape')
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()
    expect(document.activeElement).toBe(screen.getByTestId(SAVE))
  })

  it('goes back to saving when the name is changed, and closes on that Return: the note said so beforehand', async () => {
    const { made } = draw(new MadeLibrary(refusing()))
    await saveAs('Soft slap')
    type(field(), 'Softer')
    // The field is a name to save under again, and the note says beforehand what the browser does.
    expect(note().getAttribute('role')).toBeNull()
    expect(note().textContent).toContain('This browser is not keeping what is made')
    expect(action().textContent).toBe('Save Softer')
    await press(field(), 'Enter')
    expect(made.effectPresets('repeat').map((preset) => preset.name)).toEqual(['Soft slap', 'Softer'])
    // Nothing new to say, so the panel does not stay open a second time.
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()
    expect(document.activeElement).toBe(screen.getByTestId(SAVE))
  })

  it('closes on Return as before where the browser keeps the preset', async () => {
    const { made } = draw()
    await saveAs('Soft slap')
    expect(made.saved).toBe(true)
    expect(screen.queryByTestId(`${SAVE}-panel`)).toBeNull()
    expect(document.activeElement).toBe(screen.getByTestId(SAVE))
    expect(made.effectPresets('repeat').map((preset) => preset.name)).toEqual(['Soft slap'])
  })
})
