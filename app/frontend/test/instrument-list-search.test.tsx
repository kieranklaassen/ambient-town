// @vitest-environment jsdom
//
// The instrument picker's search, drawn alone over stand-in instruments:
// where the cursor starts when a name is typed in full, and what Return then
// loads. The rows themselves stay in the order the picker lists them.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { DeviceRegistry, type Device, type DeviceChangeListener } from '@kieranklaassen/live-mix'
import { findInfo } from '@kieranklaassen/live-mix/react'

import InstrumentBlock from '@/pages/live/instrument-picker'
import type { InstrumentChoice } from '@/pages/live/instrument-rack'
import { resetPickPrefs } from '@/pages/live/pick-prefs'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  window.localStorage.clear()
  resetPickPrefs()
})

const AMOUNT = { id: 0, name: 'Amount', min: 0, max: 1, default: 0.5, taper: 'linear', unit: '' } as const

/** An instrument with one knob, which tells when the knob moves. */
function instrument(id: string): Device {
  let amount: number = AMOUNT.default
  const listeners = new Set<DeviceChangeListener>()
  const node = {} as AudioNode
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
  } as unknown as Device
}

// In the order the picker lists them: the one that only has the word comes before the one named by it.
const LISTED: readonly (InstrumentChoice & { presets: Record<string, { amount: number }> })[] = [
  { id: 'pad', name: 'Pad', description: 'Pad.', presets: { Soft: { amount: 0.3 } } },
  { id: 'chord-harp', name: 'Chord Harp', description: 'Chord Harp.', presets: { 'Open fifths': { amount: 0.4 } } },
  { id: 'harp', name: 'Harp', description: 'Harp.', presets: { Nylon: { amount: 0.6 } } },
  {
    id: 'strings',
    name: 'Chamber Strings',
    description: 'Chamber Strings.',
    presets: { 'Slow dark bows': { amount: 0.1 }, 'Slow swell': { amount: 0.2 } },
  },
  {
    id: 'dust',
    name: 'Dust',
    description: 'Dust.',
    presets: { 'Slow strings wide': { amount: 0.7 }, 'Slow strings': { amount: 0.9 } },
  },
]

/** The Instrument block with Pad playing (or `playing`), and what it asks to load. */
function draw(playing = 'pad', listed: typeof LISTED = LISTED) {
  const registry = new DeviceRegistry()
  for (const { id, name, presets } of listed) {
    registry.register({
      id,
      name,
      kind: 'wasm',
      category: 'instrument',
      version: 1,
      params: { amount: AMOUNT },
      presets,
      create: async () => instrument(id),
    })
  }
  const onInstrumentChange = vi.fn()
  render(
    <InstrumentBlock
      device={instrument(playing)}
      registry={registry}
      choices={listed}
      name={listed.find((choice) => choice.id === playing)!.name}
      loadingId={null}
      onInstrumentChange={onInstrumentChange}
    />,
  )
  fireEvent.click(screen.getByTestId('instrument-name'))
  return { onInstrumentChange }
}

const field = () => screen.getByTestId('sound-search') as HTMLInputElement
const type = (value: string) => fireEvent.change(field(), { target: { value } })
const press = (key: string) =>
  act(async () => {
    fireEvent.keyDown(field(), { key })
  })
const action = () => screen.getByTestId('sound-action').textContent
const instruments = () =>
  within(screen.getByTestId('instrument-list'))
    .getAllByRole('option')
    .map((row) => row.getAttribute('data-testid')!.replace('instrument-', ''))
const presets = () =>
  within(screen.getByTestId('preset-list'))
    .getAllByRole('option')
    .map((row) => row.getAttribute('data-testid')!.replace('preset-row-', ''))

describe('The instrument picker’s search, on a name typed in full', () => {
  it('puts the cursor on the instrument of that name, under the one that only has the word', async () => {
    const { onInstrumentChange } = draw()
    type('harp')
    // The rows are where they were: the cursor is on the second of the two.
    expect(instruments().slice(0, 2)).toEqual(['chord-harp', 'harp'])
    expect(screen.getByTestId('instrument-harp').getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId('instrument-chord-harp').getAttribute('aria-selected')).toBe('false')
    expect(field().getAttribute('aria-activedescendant')).toBe(screen.getByTestId('instrument-harp').id)
    expect(presets()).toEqual(['harp-nylon'])
    expect(action()).toBe('Load Harp onto Keys')
    expect(findInfo(field())?.entry.text).toContain('one named just as typed before the others')
    expect(undescribedControls(document.body)).toEqual([])
    await press('Enter')
    expect(onInstrumentChange).toHaveBeenCalledTimes(1)
    expect(onInstrumentChange).toHaveBeenCalledWith('harp')
  })

  it('stays on the first instrument found while the name is only part typed', () => {
    draw()
    type('har')
    expect(screen.getByTestId('instrument-chord-harp').getAttribute('aria-selected')).toBe('true')
    expect(action()).toBe('Load Chord Harp onto Keys')
  })

  it('starts the list of instruments from its top again, however far it was scrolled by hand', () => {
    draw()
    const list = screen.getByTestId('instrument-list')
    list.scrollTop = 240
    // What answers the search leads the list: left where it was, the list would show the tail of what did not.
    type('har')
    expect(list.scrollTop).toBe(0)
    // A chip that leaves the same instruments in the same order is the same list: it stays where it is.
    list.scrollTop = 240
    fireEvent.click(screen.getByRole('button', { name: /^Instruments/ }))
    expect(instruments().slice(0, 2)).toEqual(['chord-harp', 'harp'])
    expect(list.scrollTop).toBe(240)
    // Another search is another order.
    type('slow')
    expect(list.scrollTop).toBe(0)
  })

  it('leaves the list where it is when a row goes from under the chip that is lit', () => {
    draw()
    fireEvent.click(screen.getByTestId('instrument-star-harp'))
    fireEvent.click(screen.getByTestId('instrument-star-dust'))
    const list = screen.getByTestId('instrument-list')
    list.scrollTop = 240
    // The chip leaves other rows: that is another list, from its top.
    fireEvent.click(screen.getByRole('button', { name: /^Starred/ }))
    expect(instruments()).toEqual(['harp', 'dust'])
    expect(list.scrollTop).toBe(0)
    // A star taken off under it takes one row away, and the person is not moved from where they read.
    list.scrollTop = 240
    fireEvent.click(screen.getByTestId('instrument-star-dust'))
    expect(instruments()).toEqual(['harp'])
    expect(list.scrollTop).toBe(240)
  })

  it('puts the cursor on the preset of that name, and Return loads that one', async () => {
    const { onInstrumentChange } = draw()
    type('Slow strings')
    // Chamber Strings has the most presets found and leads the instruments; none of them goes by the name typed.
    expect(instruments().slice(0, 2)).toEqual(['strings', 'dust'])
    // Dust is shown for its preset of that name, which is second of its two: the cursor is on it.
    expect(presets()).toEqual(['dust-slow-strings-wide', 'dust-slow-strings', 'strings-slow-dark-bows', 'strings-slow-swell'])
    const row = screen.getByTestId('preset-row-dust-slow-strings')
    expect(row.getAttribute('aria-selected')).toBe('true')
    expect(field().getAttribute('aria-activedescendant')).toBe(row.id)
    expect(action()).toBe('Load Dust · Slow strings onto Keys')
    await press('Enter')
    expect(onInstrumentChange).toHaveBeenCalledTimes(1)
    expect(onInstrumentChange).toHaveBeenCalledWith('dust', { amount: 0.9 })
  })

  it('goes to the first preset found where none goes by the name typed', () => {
    draw()
    type('slow')
    expect(screen.getByTestId('preset-row-strings-slow-dark-bows').getAttribute('aria-selected')).toBe('true')
    expect(action()).toBe('Load Chamber Strings · Slow dark bows onto Keys')
  })
})

describe('The instrument picker’s search, emptied again', () => {
  const selected = (id: string) => screen.getByTestId(`instrument-${id}`).getAttribute('aria-selected')

  it('is the list as it opened: the cursor on what plays, and Return loads nothing', async () => {
    const { onInstrumentChange } = draw('harp')
    const opened = action()
    expect(selected('harp')).toBe('true')
    // Chord Harp is the first row (the two harps are of a family the bank knows, so they lead the stand-ins that have none)
    // and answers "cho"; with the letters taken out it is the first row still.
    type('cho')
    expect(selected('chord-harp')).toBe('true')
    type('')
    expect(instruments()[0]).toBe('chord-harp')
    expect(selected('harp')).toBe('true')
    expect(selected('chord-harp')).toBe('false')
    expect(action()).toBe(opened)
    // The same after a word nothing has.
    type('qqzz')
    type('')
    expect(selected('harp')).toBe('true')
    await press('Enter')
    expect(onInstrumentChange).not.toHaveBeenCalled()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is back among the presets when the picker opened on the preset', () => {
    draw('strings')
    // Out, and in again from the preset's own cell.
    fireEvent.click(screen.getByTestId('instrument-name'))
    fireEvent.click(screen.getByTestId('instrument-preset'))
    const opened = { action: action(), at: field().getAttribute('aria-activedescendant') }
    type('nylon')
    expect(screen.getByTestId('preset-row-harp-nylon').getAttribute('aria-selected')).toBe('true')
    type('')
    expect(selected('strings')).toBe('true')
    expect(action()).toBe(opened.action)
    expect(field().getAttribute('aria-activedescendant')).toBe(opened.at)
  })

  it('under a chip that leaves the search nothing, Return loads nothing the search had found before', async () => {
    const { onInstrumentChange } = draw('harp')
    // Dust is starred; its presets are not.
    fireEvent.click(screen.getByTestId('instrument-star-dust'))
    type('slow strings')
    expect(action()).toBe('Load Dust · Slow strings onto Keys')
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    // Nothing starred answers the words: the cursor is not left on Dust for Return to load.
    expect(selected('dust')).toBe('false')
    await press('Enter')
    expect(onInstrumentChange).not.toHaveBeenCalled()
    // The chip put out, the search finds its preset again.
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    expect(action()).toBe('Load Dust · Slow strings onto Keys')
  })

  it('emptied under a chip and the chip then put out, the cursor is on what plays', () => {
    draw('harp')
    fireEvent.click(screen.getByTestId('instrument-star-dust'))
    type('du')
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    type('')
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    expect(selected('harp')).toBe('true')
    expect(selected('dust')).toBe('false')
  })

  it('under a chip that leaves the preset that plays out, the cursor is on what plays and Return loads nothing', async () => {
    const { onInstrumentChange } = draw('strings')
    // Out, onto a preset of its own, and in again from the preset's own cell.
    fireEvent.click(screen.getByTestId('instrument-name'))
    fireEvent.click(screen.getByTestId('preset-next'))
    fireEvent.click(screen.getByTestId('instrument-preset'))
    expect(screen.getByTestId('preset-row-strings-slow-dark-bows').getAttribute('aria-selected')).toBe('true')
    // Chamber Strings is starred and a preset of Dust is; the preset that plays is not.
    fireEvent.click(screen.getByTestId('instrument-star-strings'))
    fireEvent.click(screen.getByTestId('instrument-dust'))
    fireEvent.click(screen.getByTestId('preset-star-dust-slow-strings'))
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    type('du')
    type('')
    // The starred preset of Dust is the only one listed: the cursor is not on it for Return to load.
    expect(selected('strings')).toBe('true')
    expect(presets()).toEqual(['dust-slow-strings'])
    expect(screen.getByTestId('preset-row-dust-slow-strings').getAttribute('aria-selected')).toBe('false')
    expect(action()).toBe('Chamber Strings is on Keys')
    await press('Enter')
    expect(onInstrumentChange).not.toHaveBeenCalled()
  })

  it('keeps the cursor under a chip on a row that still answers the search', () => {
    draw('harp')
    fireEvent.click(screen.getByTestId('instrument-star-dust'))
    type('du')
    expect(selected('dust')).toBe('true')
    fireEvent.click(screen.getByTestId('sound-filter-starred'))
    expect(selected('dust')).toBe('true')
    expect(action()).toBe('Load Dust onto Keys')
  })
})

describe('The instrument picker’s search, on a word a family goes by', () => {
  // The two kits are of the Drums family, which "beat" finds; one has a preset of just that name.
  const KITS: typeof LISTED = [
    ...LISTED,
    { id: 'drum-kit', name: 'Drum Kit', description: 'Drum Kit.', presets: { 'Felt kit': { amount: 0.2 }, Beat: { amount: 0.5 } } },
    { id: 'glitch-kit', name: 'Glitch Kit', description: 'Glitch Kit.', presets: { Faults: { amount: 0.8 } } },
  ]

  it('puts the cursor on an instrument of the family, and Return loads it', async () => {
    const { onInstrumentChange } = draw('pad', KITS)
    type('drums')
    expect(instruments().slice(0, 2)).toEqual(['drum-kit', 'glitch-kit'])
    expect(screen.getByTestId('instrument-drum-kit').getAttribute('aria-selected')).toBe('true')
    expect(action()).toBe('Load Drum Kit onto Keys')
    await press('Enter')
    expect(onInstrumentChange).toHaveBeenCalledWith('drum-kit')
  })

  it('is on the next of the family when the first is what plays', () => {
    draw('drum-kit', KITS)
    type('drum')
    // The Drum Kit is named by the word and plays: the cursor is on it, as on any instrument found by name.
    expect(action()).toBe('Drum Kit is on Keys')
    // "percussion" names neither: of the two it finds, the one that does not play yet.
    type('percussion')
    expect(instruments().slice(0, 2)).toEqual(['drum-kit', 'glitch-kit'])
    expect(action()).toBe('Load Glitch Kit onto Keys')
  })

  it('is on a preset named just as typed, and a chip that leaves no preset puts it back on the instrument', async () => {
    const { onInstrumentChange } = draw('pad', KITS)
    type('beat')
    // The kits lead the instruments, found by their family; the preset named Beat is where the cursor is.
    expect(instruments().slice(0, 2)).toEqual(['drum-kit', 'glitch-kit'])
    expect(action()).toBe('Load Drum Kit · Beat onto Keys')
    // Under Instruments no preset is searched for: the cursor is not left on one for Return to load.
    fireEvent.click(screen.getByRole('button', { name: /^Instruments/ }))
    expect(action()).toBe('Load Drum Kit onto Keys')
    expect(screen.getByTestId('instrument-drum-kit').getAttribute('aria-selected')).toBe('true')
    await press('Enter')
    expect(onInstrumentChange).toHaveBeenCalledTimes(1)
    expect(onInstrumentChange).toHaveBeenCalledWith('drum-kit')
  })
})
