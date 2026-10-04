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

/** The Instrument block with Pad playing, and what it asks to load. */
function draw() {
  const registry = new DeviceRegistry()
  for (const { id, name, presets } of LISTED) {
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
      device={instrument('pad')}
      registry={registry}
      choices={LISTED}
      name="Pad"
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
