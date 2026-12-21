// @vitest-environment jsdom
//
// An LFO on a knob of an effect, from the knob's right-click menu: the menu's
// rows, the small panel of settings, and what each writes to the arrangement.
// On the real engine over the library's recording mocks, with stand-ins for
// the effects: one of the app's own, which moves its parameters by itself,
// and one as a plug-in host would add it, which does not.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { Knob, LiveMixProvider, findInfo } from '@kieranklaassen/live-mix/react'
import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'

import { registerStandIn, standIn, standInFor } from '@/agent/testing-engine'
import { MASTER_LIMITER, MASTER_REVERB, MASTER_REVERB_DEVICE } from '@/audio/arrangement-score'
import { knobLfoOf, knobLfos, setKnobLfoOp } from '@/audio/knob-lfo'
import type { LiveEngine } from '@/audio/live-engine'
import EffectChain from '@/pages/live/effect-picker'
import { OtherKnobMenu, PANEL_HEIGHT } from '@/pages/live/knob-lfo-menu'
import { resetPickPrefs } from '@/pages/live/pick-prefs'
import { inHand } from '@/pro/inner'

import { undescribedControls } from './info-coverage'
import { drawn, handSets, pulls, sliderPart } from './pro-hand'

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

/** The engine with a tape echo on the master after its plate, and after the echo an effect a plug-in host found. */
async function build() {
  const { LiveEngine } = await import('@/audio/live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
    // Every arrangement has the master's limiter, and node cannot load its module.
    register: (devices) => standInFor(devices, MASTER_LIMITER),
  })
  const echoes = standIn(live, ctx, 'tape-echo')
  registerStandIn(live, ctx, {
    id: 'native:test-verb',
    name: 'Test Verb',
    kind: 'native',
    category: 'plugin',
    description: 'A plug-in the host found.',
    version: 1,
    params: { size: { id: 0, name: 'Size', min: 0, max: 1, default: 0.5 } },
  })
  await live.addEffect('master', { deviceId: 'tape-echo' })
  await live.addEffect('master', { deviceId: 'native:test-verb' })
  await live.whenRendered()
  const id = live.arbiter.deviceIdFor(echoes[0].device)!
  return { live, echo: echoes[0], id }
}

/** The master's chain as the device strip draws it: the master as its effects alone, on the engine whose master that is. */
function Chain({ live }: { live: LiveEngine }) {
  return (
    <LiveMixProvider engine={live.effectsEngine} arbiter={live.arbiter}>
      <EffectChain
        strip={live.masterEffects}
        live={live}
        channel="master"
        channelLabel="Master"
        data-testid="master-chain"
      />
    </LiveMixProvider>
  )
}

/** The master's plate is the first effect of its chain: the two added here come after it. */
const ADDED_AT = 1

/** The knob of an effect added to the master's chain, counted among the ones added here. */
function knob(index: number, param: string): HTMLElement {
  const found = document.querySelector<HTMLElement>(
    `[data-lm-insert="${ADDED_AT + index}"] [data-lm-param="${param}"]`,
  )
  if (!found) throw new Error(`no knob "${param}" on effect ${index}`)
  return found
}

function rightClick(element: HTMLElement) {
  fireEvent.contextMenu(element, { clientX: 400, clientY: 300 })
}

const infoOf = (element: Element) => findInfo(element, document.body)?.entry

const menu = () => screen.getByTestId('knob-menu')
const panel = () => screen.getByTestId('knob-lfo-panel')

describe('The right-click menu of a knob', () => {
  it('offers Add LFO on a knob of one of the app\'s own effects, and nothing is written until it is picked', async () => {
    const { live, id } = await build()
    render(<Chain live={live} />)
    rightClick(knob(0, 'feedback'))
    expect(menu().getAttribute('role')).toBe('menu')
    expect(menu().getAttribute('aria-label')).toBe('Tape Echo Feedback menu')
    const rows = within(menu()).getAllByRole('menuitem')
    expect(rows.map((row) => row.textContent)).toEqual(['Add LFO'])
    // The keys are the menu's while it is open.
    expect(menu().contains(document.activeElement)).toBe(true)
    expect(infoOf(rows[0])).toMatchObject({ title: 'Add LFO' })
    expect(infoOf(rows[0])!.text).toContain('sine, 4.0 s, ±15%')
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toBeNull()
    expect(undescribedControls(document.body)).toEqual([])
    // Escape leaves it, and the keys go back to the knob.
    fireEvent.keyDown(menu(), { key: 'Escape' })
    expect(screen.queryByTestId('knob-menu')).toBeNull()
    expect(knobLfos(live.arbiter.score)).toEqual([])
  })

  it('adds the LFO in one undo step and opens its settings at once', async () => {
    const { live, echo, id } = await build()
    render(<Chain live={live} />)
    rightClick(knob(0, 'feedback'))
    fireEvent.click(screen.getByTestId('knob-menu-add-lfo'))
    expect(screen.queryByTestId('knob-menu')).toBeNull()
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toMatchObject({ shape: 'sine', rateHz: 0.25, depth: 0.15 })
    expect(panel().getAttribute('role')).toBe('dialog')
    expect(panel().getAttribute('aria-label')).toBe('LFO on Tape Echo Feedback')
    expect(screen.getByTestId('knob-lfo-shape-sine').getAttribute('aria-pressed')).toBe('true')
    await drawn()
    expect(sliderPart(screen.getByTestId('knob-lfo-rate')).getAttribute('aria-valuetext')).toBe('4.0 s')
    expect(sliderPart(screen.getByTestId('knob-lfo-depth')).getAttribute('aria-valuetext')).toBe('±15%')
    expect(undescribedControls(document.body)).toEqual([])
    // The effect itself has it, to work out on the audio thread, and the knob shows it.
    await act(async () => {
      await live.whenRendered()
    })
    expect(echo.modulations.feedback.routes).toHaveLength(1)
    expect(knob(0, 'feedback').querySelector('.lm-knob--modulated, .lm-knob__modulation-now')).not.toBeNull()
    // One step: an undo takes it off again, and with nothing left to set the panel goes.
    act(() => {
      live.arbiter.undo()
    })
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toBeNull()
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()
  })

  it('holds its row once the effect has left the piece while the menu is open, and writes nothing', async () => {
    const { live, id } = await build()
    render(<Chain live={live} />)
    rightClick(knob(0, 'feedback'))
    // Something else takes the effect out: an agent, or an undo from the keyboard.
    await act(async () => {
      live.arbiter.apply({ type: 'device.remove', id }, { label: 'Remove effect' })
      await live.whenRendered()
    })
    const row = screen.getByTestId('knob-menu-add-lfo') as HTMLButtonElement
    expect(row.disabled).toBe(true)
    expect(infoOf(row)?.text).toMatch(/not kept with the piece/)
    fireEvent.click(row)
    expect(live.arbiter.score.modulators).toEqual([])
    expect(live.arbiter.score.routes).toEqual([])
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()
  })

  it('names the LFO of a knob that has one, and opens its settings or takes it off', async () => {
    const { live, id } = await build()
    render(<Chain live={live} />)
    rightClick(knob(0, 'time'))
    fireEvent.click(screen.getByTestId('knob-menu-add-lfo'))
    fireEvent.keyDown(panel(), { key: 'Escape' })
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()

    rightClick(knob(0, 'time'))
    expect(within(menu()).getAllByRole('menuitem').map((row) => row.textContent)).toEqual([
      'LFO: Sine, 4.0 s, ±15%',
      'Remove LFO',
    ])
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.click(screen.getByTestId('knob-menu-lfo-settings'))
    expect(panel().getAttribute('aria-label')).toBe('LFO on Tape Echo Time')
    fireEvent.keyDown(panel(), { key: 'Escape' })

    rightClick(knob(0, 'time'))
    fireEvent.click(screen.getByTestId('knob-menu-remove-lfo'))
    expect(knobLfoOf(live.arbiter.score, id, 'time')).toBeNull()
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()
    // Its own step: undo brings it back.
    act(() => {
      live.arbiter.undo()
    })
    expect(knobLfoOf(live.arbiter.score, id, 'time')).toMatchObject({ shape: 'sine' })
  })

  it('offers one on a knob of the master’s plate, which is an effect of the chain like the others', async () => {
    const { live } = await build()
    render(<Chain live={live} />)
    const decay = document.querySelector<HTMLElement>(
      `[data-lm-insert="0"] [data-lm-device="${MASTER_REVERB_DEVICE}"] [data-lm-param="decay"]`,
    )!
    expect(infoOf(decay)!.text).toContain('Right-click to put an LFO on it.')
    rightClick(decay)
    expect(menu().getAttribute('aria-label')).toBe('Plate Reverb Decay menu')
    const row = screen.getByTestId('knob-menu-add-lfo') as HTMLButtonElement
    expect(row.disabled).toBe(false)
    fireEvent.click(row)
    // Kept with the piece under the plate's own id, the one the Reverb controls turn.
    expect(knobLfoOf(live.arbiter.score, MASTER_REVERB, 'decay')).toMatchObject({ shape: 'sine', rateHz: 0.25, depth: 0.15 })
    expect(panel().getAttribute('aria-label')).toBe('LFO on Plate Reverb Decay')
    // One step, as on any effect: an undo takes it off again.
    act(() => {
      live.arbiter.undo()
    })
    expect(knobLfoOf(live.arbiter.score, MASTER_REVERB, 'decay')).toBeNull()
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()
  })

  it('says why a plug-in\'s knob cannot take one, on a row that cannot be pressed', async () => {
    const { live } = await build()
    render(<Chain live={live} />)
    rightClick(knob(1, 'size'))
    const row = screen.getByTestId('knob-menu-add-lfo') as HTMLButtonElement
    expect(row.disabled).toBe(true)
    expect(infoOf(row)!.text).toContain('This effect cannot take an LFO yet')
    expect(undescribedControls(document.body)).toEqual([])
    expect(knobLfos(live.arbiter.score)).toEqual([])
  })

  it('opens at the knob when it is asked for by the menu key, which has no pointer', async () => {
    const { live } = await build()
    render(<Chain live={live} />)
    fireEvent.contextMenu(knob(0, 'feedback'), { clientX: 0, clientY: 0 })
    expect(within(menu()).getAllByRole('menuitem')).toHaveLength(1)
  })

  it('leaves a right-click that is not on a knob alone', async () => {
    const { live } = await build()
    render(<Chain live={live} />)
    const item = document.querySelector<HTMLElement>(`[data-lm-insert="${ADDED_AT}"]`)!
    const event = fireEvent.contextMenu(item, { clientX: 10, clientY: 10 })
    // Not prevented: the browser's own menu, as before.
    expect(event).toBe(true)
    expect(screen.queryByTestId('knob-menu')).toBeNull()
  })

  it('tells in the knob\'s own info what a right-click does, and what moves it once something does', async () => {
    const { live } = await build()
    render(<Chain live={live} />)
    expect(infoOf(knob(0, 'feedback'))!.text).toContain('Right-click to put an LFO on it.')
    // A plug-in's knob says nothing of it.
    expect(infoOf(knob(1, 'size'))!.text).not.toContain('LFO')
    rightClick(knob(0, 'feedback'))
    fireEvent.click(screen.getByTestId('knob-menu-add-lfo'))
    expect(infoOf(knob(0, 'feedback'))!.text).toContain('An LFO moves it: Sine, 4.0 s, ±15%.')
  })
})

describe('The right-click menu of a knob that is not an effect\'s', () => {
  /** A knob outside every chain, as an instrument draws one, on a page with the master's chain. */
  function Page({ live }: { live: LiveEngine }) {
    return (
      <>
        <OtherKnobMenu />
        <Knob
          label="Decay"
          value={2}
          defaultValue={2}
          min={0}
          max={10}
          info="How long the sound rings."
          onChange={() => {}}
          data-testid="other-knob"
        />
        <Chain live={live} />
      </>
    )
  }

  it('opens with one note that says where LFOs go, and nothing to press', async () => {
    const { live } = await build()
    render(<Page live={live} />)
    const event = fireEvent.contextMenu(screen.getByTestId('other-knob'), { clientX: 400, clientY: 300 })
    // Prevented: the app's menu, not the browser's.
    expect(event).toBe(false)
    expect(menu().getAttribute('role')).toBe('menu')
    expect(menu().getAttribute('aria-label')).toBe('Decay menu')
    expect(screen.getByTestId('knob-menu-no-lfo').textContent).toBe(
      'Decay takes no LFO. LFOs go on the knobs of effects.',
    )
    expect(within(menu()).queryAllByRole('menuitem')).toEqual([])
    expect(menu().contains(document.activeElement)).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
    expect(knobLfos(live.arbiter.score)).toEqual([])
    fireEvent.keyDown(menu(), { key: 'Escape' })
    expect(screen.queryByTestId('knob-menu')).toBeNull()
  })

  it('opens from the knob\'s own button too, and for the menu key', async () => {
    const { live } = await build()
    render(<Page live={live} />)
    fireEvent.contextMenu(within(screen.getByTestId('other-knob')).getByRole('slider'), { clientX: 0, clientY: 0 })
    expect(screen.getByTestId('knob-menu-no-lfo').textContent).toContain('Decay takes no LFO')
  })

  it('leaves a knob of an effect to its own menu', async () => {
    const { live } = await build()
    render(<Page live={live} />)
    rightClick(knob(0, 'feedback'))
    expect(screen.getAllByTestId('knob-menu')).toHaveLength(1)
    expect(within(menu()).getAllByRole('menuitem').map((row) => row.textContent)).toEqual(['Add LFO'])
    expect(screen.queryByTestId('knob-menu-no-lfo')).toBeNull()
    // A plug-in's knob keeps its held row, with its own reason.
    rightClick(knob(1, 'size'))
    expect(screen.getAllByTestId('knob-menu')).toHaveLength(1)
    expect((screen.getByTestId('knob-menu-add-lfo') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.queryByTestId('knob-menu-no-lfo')).toBeNull()
  })

  it('takes the place of an effect knob\'s menu, and gives it back', async () => {
    const { live } = await build()
    render(<Page live={live} />)
    rightClick(knob(0, 'feedback'))
    rightClick(screen.getByTestId('other-knob'))
    expect(screen.getAllByTestId('knob-menu')).toHaveLength(1)
    expect(screen.getByTestId('knob-menu-no-lfo')).toBeTruthy()
    rightClick(knob(0, 'feedback'))
    expect(screen.getAllByTestId('knob-menu')).toHaveLength(1)
    expect(screen.queryByTestId('knob-menu-no-lfo')).toBeNull()
    expect(screen.getByTestId('knob-menu-add-lfo')).toBeTruthy()
  })

  it('leaves a right-click that is on no knob alone', async () => {
    const { live } = await build()
    render(<Page live={live} />)
    const item = document.querySelector<HTMLElement>(`[data-lm-insert="${ADDED_AT}"]`)!
    expect(fireEvent.contextMenu(item, { clientX: 10, clientY: 10 })).toBe(true)
    expect(fireEvent.contextMenu(document.body, { clientX: 10, clientY: 10 })).toBe(true)
    expect(screen.queryByTestId('knob-menu')).toBeNull()
  })
})

describe('The LFO panel', () => {
  async function opened(param = 'feedback') {
    const built = await build()
    render(<Chain live={built.live} />)
    rightClick(knob(0, param))
    fireEvent.click(screen.getByTestId('knob-menu-add-lfo'))
    return built
  }

  it('sets the shape at a press, each press a step of its own', async () => {
    const { live, id } = await opened()
    for (const shape of ['triangle', 'rampUp', 'rampDown', 'square', 'steps', 'drift', 'sine'] as const) {
      fireEvent.click(screen.getByTestId(`knob-lfo-shape-${shape}`))
      expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toMatchObject({ shape, rateHz: 0.25, depth: 0.15 })
      expect(screen.getByTestId(`knob-lfo-shape-${shape}`).getAttribute('aria-pressed')).toBe('true')
      expect(panel().querySelectorAll('[data-lfo-shape][aria-pressed="true"]')).toHaveLength(1)
    }
    // One LFO all along: nothing gathers in the piece.
    expect(live.arbiter.score.modulators).toHaveLength(1)
    expect(live.arbiter.score.routes).toHaveLength(1)
    act(() => {
      live.arbiter.undo()
    })
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toMatchObject({ shape: 'drift' })
  })

  it('steps through the shapes with Left and Right', async () => {
    await opened()
    const cell = (shape: string) => screen.getByTestId(`knob-lfo-shape-${shape}`)
    expect(document.activeElement).toBe(cell('sine'))
    fireEvent.keyDown(cell('sine'), { key: 'ArrowRight' })
    expect(document.activeElement).toBe(cell('triangle'))
    fireEvent.keyDown(cell('triangle'), { key: 'ArrowLeft' })
    fireEvent.keyDown(cell('sine'), { key: 'ArrowLeft' })
    expect(document.activeElement).toBe(cell('sine'))
  })

  it('sets the rate and the depth with their sliders, and shows each as it is', async () => {
    const { live, id } = await opened()
    await drawn()
    const rate = sliderPart(screen.getByTestId('knob-lfo-rate'))
    const depth = sliderPart(screen.getByTestId('knob-lfo-depth'))
    fireEvent.keyDown(rate, { key: 'ArrowUp' })
    fireEvent.keyUp(rate, { key: 'ArrowUp' })
    const faster = knobLfoOf(live.arbiter.score, id, 'feedback')!
    expect(faster.rateHz).toBeGreaterThan(0.25)
    expect(faster.depth).toBe(0.15)
    fireEvent.keyDown(depth, { key: 'ArrowUp' })
    fireEvent.keyUp(depth, { key: 'ArrowUp' })
    const deeper = knobLfoOf(live.arbiter.score, id, 'feedback')!
    expect(deeper.depth).toBeGreaterThan(0.15)
    expect(deeper.rateHz).toBe(faster.rateHz)
    await drawn()
    expect(depth.getAttribute('aria-valuetext')).toBe(`±${Math.round(deeper.depth * 100)}%`)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('makes one step of undo of a drag', async () => {
    const { live, id } = await opened()
    await drawn()
    await handSets(screen.getByTestId('knob-lfo-depth'), 40)
    await handSets(screen.getByTestId('knob-lfo-depth'), 60)
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toMatchObject({ depth: 0.6 })
    act(() => void live.arbiter.undo())
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toMatchObject({ depth: 0.4 })
  })

  /** Opens the figure of a slider with the keyboard, writes in it what is given, and shuts it with Enter. */
  async function types(host: HTMLElement, text?: string) {
    act(() => sliderPart(host).focus())
    fireEvent.keyDown(sliderPart(host), { key: 'Enter' })
    await drawn()
    const box = inHand(host.shadowRoot!.activeElement) as HTMLInputElement
    const stood = box.value
    if (text !== undefined) box.value = text
    await act(async () => void fireEvent.keyDown(box, { key: 'Enter' }))
    await drawn()
    return stood
  }

  it('reads a typed rate as it is written there: seconds for a cycle, or how many a second', async () => {
    const { live, id } = await opened()
    await drawn()
    const host = screen.getByTestId('knob-lfo-rate')
    // A bare figure is of the kind that stands there.
    for (const [typed, rateHz] of [['8 s', 0.125], ['5', 0.2], ['2 Hz', 2], ['5', 5]] as const) {
      await types(host, typed)
      expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.rateHz, typed).toBeCloseTo(rateHz)
    }
  })

  it('leaves the rate as it is when its figure is opened and nothing is typed', async () => {
    const { live, id } = await opened()
    await drawn()
    const host = screen.getByTestId('knob-lfo-rate')
    // Between two figures the slider writes: `8.1 s` and `12.3 Hz` are not quite these.
    for (const [rateHz, written] of [[0.123, '8.1 s'], [12.345, '12.3 Hz']] as const) {
      await handSets(host, rateHz)
      const set = knobLfoOf(live.arbiter.score, id, 'feedback')!.rateHz
      await drawn()
      const before = live.arbiter.score
      expect(await types(host)).toBe(written)
      expect(live.arbiter.score, written).toBe(before)
      expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.rateHz).toBe(set)
    }
  })

  it('reads a depth with the sign it is written with, and without', async () => {
    const { live, id } = await opened()
    await drawn()
    const host = screen.getByTestId('knob-lfo-depth')
    expect(await types(host, '±65%')).toBe('±15%')
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.depth).toBe(0.65)
    await types(host, '40')
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.depth).toBe(0.4)
    await types(host, '± 25')
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.depth).toBe(0.25)
    // Opened and left, it is what it was.
    const before = live.arbiter.score
    await types(host)
    expect(live.arbiter.score).toBe(before)
  })

  it('has the very depth it had when a drag is called off, one between two of its percents too', async () => {
    const { live, id } = await opened()
    act(() => void live.arbiter.apply(setKnobLfoOp(live.arbiter.score, id, 'feedback', { depth: 0.157 })!))
    await drawn()
    const { score } = live.arbiter
    const host = screen.getByTestId('knob-lfo-depth')
    act(() => pulls(host, { x: 40 }))
    await drawn()
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.depth).not.toBe(0.157)
    act(() => sliderPart(host).focus())
    await act(async () => void fireEvent.keyDown(sliderPart(host), { key: 'Escape' }))
    fireEvent.pointerUp(window, { pointerId: 1, pointerType: 'mouse', isPrimary: true })
    expect(live.arbiter.score).toEqual(score)
  })

  it('puts a slider back with Delete after a drag of it, when the panel has the keyboard', async () => {
    const { live, id } = await opened()
    await drawn()
    const host = screen.getByTestId('knob-lfo-depth')
    const drags = async () => {
      pulls(host, { x: 40 })
      act(() => sliderPart(host).focus())
      fireEvent.pointerUp(sliderPart(host), { pointerId: 1, pointerType: 'mouse', isPrimary: true })
      await drawn()
      await drawn()
      expect(document.activeElement).toBe(panel())
      expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.depth).not.toBe(0.15)
    }
    for (const key of ['Delete', 'Backspace']) {
      await drags()
      await act(async () => void fireEvent.keyDown(panel(), { key }))
      expect(knobLfoOf(live.arbiter.score, id, 'feedback')?.depth, key).toBe(0.15)
    }
    await drags()
    fireEvent.keyDown(panel(), { key: 'Shift' })
    const set = live.arbiter.score
    await act(async () => void fireEvent.keyDown(panel(), { key: 'Delete' }))
    expect(live.arbiter.score).toBe(set)
  })

  it('takes the keyboard back when a slider gives it up, so Escape still closes it', async () => {
    await opened()
    await drawn()
    const rate = sliderPart(screen.getByTestId('knob-lfo-rate'))
    act(() => rate.focus())
    act(() => rate.blur())
    await drawn()
    expect(document.activeElement).toBe(panel())
  })

  it('takes the LFO off with Remove LFO and closes', async () => {
    const { live, echo, id } = await opened()
    await act(async () => {
      await live.whenRendered()
    })
    expect(Object.keys(echo.modulations)).toEqual(['feedback'])
    fireEvent.click(screen.getByTestId('knob-lfo-remove'))
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toBeNull()
    expect(live.arbiter.score.modulators).toEqual([])
    await act(async () => {
      await live.whenRendered()
    })
    expect(echo.modulations).toEqual({})
  })

  it('closes at Escape and at a press outside it, keeping what was set', async () => {
    const { live, id } = await opened()
    fireEvent.click(screen.getByTestId('knob-lfo-shape-square'))
    fireEvent.keyDown(panel(), { key: 'Escape' })
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()
    expect(knobLfoOf(live.arbiter.score, id, 'feedback')).toMatchObject({ shape: 'square' })

    rightClick(knob(0, 'feedback'))
    fireEvent.click(screen.getByTestId('knob-menu-lfo-settings'))
    expect(panel()).toBeTruthy()
    fireEvent.pointerDown(document.body)
    expect(screen.queryByTestId('knob-lfo-panel')).toBeNull()
  })

  it('keeps Tab inside it', async () => {
    await opened()
    const stops = [...panel().querySelectorAll<HTMLElement>('button, [role="slider"]')].filter((stop) => stop.tabIndex >= 0)
    stops.at(-1)!.focus()
    fireEvent.keyDown(stops.at(-1)!, { key: 'Tab' })
    expect(panel().contains(document.activeElement)).toBe(true)
  })

  it('is placed by the height its parts are drawn at', async () => {
    const css = await readFile(join(here, '../pro/look/over.css'), 'utf8')
    /** The px `property` has in the rule of `selector`, read by `length`. */
    const px = (selector: string, length: RegExp) => {
      const at = css.indexOf(`\n.workstation-shell.sg-grid ${selector} {`)
      expect(at, selector).toBeGreaterThan(0)
      return Number(length.exec(css.slice(at, css.indexOf('}', at)))?.[1])
    }
    const high = /flex: 0 0 (\d+)px;/
    const shapes = px('.al-lfo__shapes', high) + px('.al-lfo__shapes', /margin: 0 \S+ (\d+)px;/)
    // The rate and the depth each have a row, and Remove has its own.
    const rows = 2 * px('.al-lfo__row', high) + px('.al-pick.al-lfo > .al-channel-panel__row', high)
    const foot = 8
    expect(PANEL_HEIGHT).toBe(px('.al-lfo > .al-channel-panel__head', high) + shapes + rows + foot)
  })
})
