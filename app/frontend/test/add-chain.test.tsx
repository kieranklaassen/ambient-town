// @vitest-environment jsdom
//
// The other thing the end of a chain adds: a whole chain. The Add chain cell
// under Add effect opens a list of every chain, a row at the head of either
// list goes over to the other, and the chain picked is added after the
// effects the channel has, as one edit of the arrangement. It runs on the
// real engine over the library's recording mocks, with stand-ins for the
// effects the chains here are made of.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import { FACTORY_CHAIN_CATEGORIES, type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { LiveMixProvider, findInfo } from '@kieranklaassen/live-mix/react'
import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'

import { standInFor } from '@/agent/testing-engine'
import { MASTER_LIMITER, MASTER_REVERB_DEVICE } from '@/audio/arrangement-score'
import { CHAINS } from '@/audio/factory'
import { PACK_CHAIN_COUNT, loadPackChains, packChains } from '@/audio/factory-packs'
import type { LiveEngine } from '@/audio/live-engine'
import type { DeviceChannel } from '@/pages/live/device-strip'
import { CHAIN_GROUPS_FOR } from '@/pages/live/chain-rows'
import EffectChain from '@/pages/live/effect-picker'
import type { EffectPreview } from '@/pages/live/effect-presets'
import { MadeLibrary } from '@/pages/live/made-library'
import { RECENT_STORAGE_KEY, STARRED_STORAGE_KEY, resetPickPrefs } from '@/pages/live/pick-prefs'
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
  // The packs' chains are fetched after the page is up: the list here has them from the start.
  await loadPackChains()
})

/** The effects the chains of these tests are made of: node cannot load their modules. */
const STOOD_IN = [MASTER_LIMITER, 'tape-echo', 'fdn-reverb', 'plate-reverb', 'chorus'] as const

async function buildEngine() {
  const { LiveEngine } = await import('@/audio/live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
    // The engines of a test file share the library's registry: each starts from stand-ins that can be made.
    register: (devices) => {
      for (const id of STOOD_IN) standInFor(devices, id)
    },
  })
  return { ctx, live }
}

const LABELS = { instrument: 'Keys', master: 'Master', input: 'Mic' } as const

/** A channel's chain with its two cells, as the device strip draws it; with `made`, as the page that keeps made chains does. */
function Chain({
  live,
  channel,
  preview = null,
  made,
}: {
  live: LiveEngine
  channel: keyof typeof LABELS
  preview?: EffectPreview | null
  made?: MadeLibrary
}) {
  const effects = (
    <EffectChain
      // The master is drawn as its effects alone, its plate the first of them: nothing is pinned in front.
      strip={channel === 'master' ? live.masterEffects : channel === 'input' ? live.input : live.synth}
      live={live}
      channel={channel satisfies DeviceChannel}
      channelLabel={LABELS[channel]}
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
      {made ? <SavedEffectPresetsProvider made={made}>{chain}</SavedEffectPresetsProvider> : chain}
    </LiveMixProvider>
  )
}

const search = () => screen.getByTestId('pick-chain-search') as HTMLInputElement
const type = (field: HTMLElement, value: string) => fireEvent.change(field, { target: { value } })
const press = (field: HTMLElement, key: string, shiftKey = false) =>
  act(async () => {
    fireEvent.keyDown(field, { key, shiftKey })
  })
/** The list's rows as they are drawn, top to bottom, by the chain's id. */
const rows = () =>
  [...screen.getByTestId('pick-chain-list').querySelectorAll('[role="option"]')].map((row) =>
    row.getAttribute('data-testid')!.replace('pick-chain-row-', ''),
  )
const cursorRow = () =>
  screen
    .getByTestId('pick-chain-list')
    .querySelector('[role="option"][aria-selected="true"]')
    ?.getAttribute('data-testid')
    ?.replace('pick-chain-row-', '')
/** What the arrangement keeps on a strip, by the effects' kinds. */
const saved = (live: LiveEngine, owner: 'synth' | 'input' | 'master') =>
  (owner === 'master'
    ? live.document.score.master.inserts
    : live.document.score.tracks.find((track) => track.id === owner)!.strip.inserts
  ).map((device) => device.deviceId)
const everything = CHAINS.length + PACK_CHAIN_COUNT

describe('The Add chain cell at the end of a chain', () => {
  it('stands under Add effect, and opens a list of every chain with the search focused', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="instrument" />)
    const cell = screen.getByTestId('instrument-chain-add-chain')
    expect(cell.textContent).toBe('Add chain')
    expect(cell.getAttribute('title')).toContain('Keys')
    // After the cell that adds one effect, in the same block.
    const block = screen.getByTestId('instrument-chain-add-block')
    expect([...block.querySelectorAll('button')].map((button) => button.getAttribute('data-testid'))).toEqual([
      'instrument-chain-add',
      'instrument-chain-add-chain',
    ])
    fireEvent.click(cell)
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByTestId('instrument-chain-add').getAttribute('aria-expanded')).toBe('false')
    const panel = screen.getByRole('dialog', { name: 'Add a chain to Keys' })
    expect(panel.id).toBe(cell.getAttribute('aria-controls'))
    expect(document.activeElement).toBe(search())
    // Every chain is counted and searched; the list draws its first rows and the rest as they are neared.
    expect(screen.getByTestId('pick-chain-search-count').textContent).toBe(String(everything))
    expect(screen.getByTestId('instrument-chain-add-chain-context-all').textContent).toBe('All')
    expect(rows()).toHaveLength(120)
    expect(screen.getByTestId('pick-chain-rest').textContent).toBe(`${everything - 120} more belowShow more`)
    fireEvent.click(screen.getByTestId('pick-chain-rest'))
    expect(rows()).toHaveLength(240)
    // The results are a listbox the search field drives.
    const list = screen.getByRole('listbox', { name: 'Chains' })
    expect(search().getAttribute('aria-controls')).toBe(list.id)
    expect(search().getAttribute('aria-activedescendant')).toBe(list.querySelector('[aria-selected="true"]')!.id)
    // The groups that suit the channel lead, and the chips beside the list have the list's own order.
    const lead = FACTORY_CHAIN_CATEGORIES.find((category) => category.id === CHAIN_GROUPS_FOR.instrument[0])!
    expect(list.querySelector('[role="group"]')?.getAttribute('aria-label')).toBe(lead.label)
    expect(within(screen.getByRole('group', { name: 'Group of chains' })).getAllByRole('button')[0].getAttribute('data-testid')).toBe(`instrument-chain-add-chain-kind-${lead.id}`)
  })

  it('adds the chain under the cursor after the effects there on Return, as one step undo takes back', async () => {
    const { live } = await buildEngine()
    await act(async () => {
      await live.addEffect('instrument', { deviceId: 'plate-reverb', params: { mix: 0.2 } })
    })
    render(<Chain live={live} channel="instrument" />)
    const cell = screen.getByTestId('instrument-chain-add-chain')
    fireEvent.click(cell)
    type(search(), 'tape echo wash')
    expect(cursorRow()).toBe('tape-echo-wash')
    expect(screen.getByTestId('pick-chain-detail-head').textContent).toContain('Tape echo wash')
    expect(screen.getByTestId('pick-chain-steps').textContent).toBe('Tape EchoTides FDN Reverb')
    expect(screen.getByTestId('pick-chain-says').textContent).toBe('Adds 2 effects after the ones here.')
    expect(screen.getByTestId('pick-chain-action').textContent).toBe('Add after Plate Reverb')
    await press(search(), 'Enter')
    expect(screen.queryByTestId('instrument-chain-add-chain-panel')).toBeNull()
    expect(document.activeElement).toBe(cell)
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['plate-reverb', 'tape-echo', 'fdn-reverb']))
    // In the arrangement, so saved: what was there as it was, the chain's effects as the chain sets them.
    const kept = live.document.score.tracks.find((track) => track.id === 'synth')!.strip.inserts
    expect(kept[0].params).toEqual({ mix: 0.2 })
    expect(kept[1].params).toMatchObject({ feedback: 0.72, mix: 0.4 })
    // One undo takes the whole chain out, and leaves the effect that was there.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(saved(live, 'synth')).toEqual(['plate-reverb'])
    expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['plate-reverb'])
  })

  it('adds on a double-click and on the action, and keeps the list open on shift and return', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add-chain'))
    type(search(), 'long plate')
    expect(screen.getByTestId('pick-chain-action').textContent).toBe('Add to Mic')
    await act(async () => {
      fireEvent.doubleClick(screen.getByTestId('pick-chain-row-long-plate'))
    })
    expect(screen.queryByTestId('input-chain-add-chain-panel')).toBeNull()
    await waitFor(() => expect(saved(live, 'input')).toEqual(['plate-reverb']))

    fireEvent.click(screen.getByTestId('input-chain-add-chain'))
    // Each opening starts from the whole list.
    expect(search().value).toBe('')
    type(search(), 'tape echo wash')
    await press(search(), 'Enter', true)
    expect(screen.getByTestId('input-chain-add-chain-panel')).toBeTruthy()
    await waitFor(() => expect(saved(live, 'input')).toEqual(['plate-reverb', 'tape-echo', 'fdn-reverb']))
    // The action names the effect the next one lands after.
    expect(screen.getByTestId('pick-chain-action').textContent).toBe('Add after Tides FDN Reverb')
    type(search(), 'long plate')
    await act(async () => {
      fireEvent.click(screen.getByTestId('pick-chain-action'))
    })
    await waitFor(() => expect(saved(live, 'input')).toEqual(['plate-reverb', 'tape-echo', 'fdn-reverb', 'plate-reverb']))
    expect(screen.queryByTestId('input-chain-add-chain-panel')).toBeNull()
  })

  it('goes from the effects to the chains and back at the head of the list', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="instrument" />)
    const effectCell = screen.getByTestId('instrument-chain-add')
    const chainCell = screen.getByTestId('instrument-chain-add-chain')
    fireEvent.click(effectCell)
    expect(screen.getByRole('dialog', { name: 'Add an effect to Keys' })).toBeTruthy()
    const toChains = () => screen.getByTestId('instrument-chain-add-mode-chain')
    const toEffects = () => screen.getByTestId('instrument-chain-add-mode-effect')
    expect(toEffects().getAttribute('aria-checked') ?? toEffects().getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(toChains())
    expect(screen.getByRole('dialog', { name: 'Add a chain to Keys' })).toBeTruthy()
    expect(screen.queryByRole('dialog', { name: 'Add an effect to Keys' })).toBeNull()
    expect(chainCell.getAttribute('aria-expanded')).toBe('true')
    expect(effectCell.getAttribute('aria-expanded')).toBe('false')
    expect(screen.getByText('The chain lands here.')).toBeTruthy()
    fireEvent.click(toEffects())
    expect(screen.getByRole('dialog', { name: 'Add an effect to Keys' })).toBeTruthy()
    expect(effectCell.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByText('The effect lands here.')).toBeTruthy()
    // A second press of the cell whose list is open closes it; the other cell's goes over to its list.
    fireEvent.click(chainCell)
    expect(screen.getByRole('dialog', { name: 'Add a chain to Keys' })).toBeTruthy()
    fireEvent.click(chainCell)
    expect(screen.queryByRole('dialog')).toBeNull()
  })

  it('gives the keys back to the cell of the list that was open last, whichever cell opened it', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="instrument" />)
    const effectCell = screen.getByTestId('instrument-chain-add')
    const chainCell = screen.getByTestId('instrument-chain-add-chain')
    effectCell.focus()
    fireEvent.click(effectCell)
    // The press is a pointer's: the panel hands the keys to the search of the list that is up.
    fireEvent.click(screen.getByTestId('instrument-chain-add-mode-chain'), { detail: 1 })
    expect(document.activeElement).toBe(search())
    type(search(), 'long plate')
    await press(search(), 'Enter')
    await waitFor(() => expect(saved(live, 'synth')).toEqual(['plate-reverb']))
    expect(document.activeElement).toBe(chainCell)
    // And the other way: opened on the chains, closed on the effects.
    fireEvent.click(chainCell)
    fireEvent.click(screen.getByTestId('instrument-chain-add-mode-effect'), { detail: 1 })
    expect(document.activeElement).toBe(screen.getByTestId('pick-search'))
    await press(screen.getByTestId('pick-search'), 'Escape')
    expect(document.activeElement).toBe(effectCell)
  })

  it('closes on escape with the focus back on the cell, adding nothing', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="instrument" />)
    const cell = screen.getByTestId('instrument-chain-add-chain')
    fireEvent.click(cell)
    await press(search(), 'ArrowDown')
    await press(search(), 'Escape')
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(document.activeElement).toBe(cell)
    expect(saved(live, 'synth')).toEqual([])
    expect(live.document.canUndo).toBe(false)
  })

  it('adds to the master in front of the limiter, and leaves out the limiter a chain ends in', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="master" />)
    // Every piece starts with the plate and the limiter there.
    expect(saved(live, 'master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    const [plate, limiter] = live.document.score.master.inserts.map((device) => ({ ...device }))
    fireEvent.click(screen.getByTestId('master-chain-add-chain'))
    type(search(), 'twin rate ensemble')
    expect(cursorRow()).toBe('twin-rate-ensemble')
    // Two choruses and a limiter: the limiter is struck through, and the sentence says what goes in.
    const steps = [...screen.getByTestId('pick-chain-steps').querySelectorAll('.al-step')]
    expect(steps.map((step) => [step.textContent, step.hasAttribute('data-left-out')])).toEqual([
      ['Chorus', false],
      ['Chorus', false],
      ['Ambient Limiter', true],
    ])
    expect(screen.getByTestId('pick-chain-says').textContent).toBe(
      'Adds 2 effects before Ambient Limiter; the Master keeps its own limiter.',
    )
    expect(screen.getByTestId('pick-chain-action').textContent).toBe('Add before Ambient Limiter')
    // A chain with no limiter of its own goes in whole, and the line says on which side of the limiter.
    type(search(), 'long plate')
    expect(cursorRow()).toBe('long-plate')
    expect(screen.getByTestId('pick-chain-says').textContent).toBe('Adds 1 effect before Ambient Limiter.')
    type(search(), 'twin rate ensemble')
    await press(search(), 'Enter')
    await waitFor(() => expect(saved(live, 'master')).toEqual([MASTER_REVERB_DEVICE, 'chorus', 'chorus', MASTER_LIMITER]))
    // The piece's plate and its limiter are the ones it had, as they were set.
    expect(live.document.score.master.inserts[0]).toEqual(plate)
    expect(live.document.score.master.inserts[3]).toEqual(limiter)
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(saved(live, 'master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
  })

  it('names the chains added lately at the end of the chain, a press each', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="instrument" />)
    expect(screen.queryByTestId('instrument-chain-add-chains')).toBeNull()
    fireEvent.click(screen.getByTestId('instrument-chain-add-chain'))
    type(search(), 'long plate')
    await press(search(), 'Enter')
    await waitFor(() => expect(saved(live, 'synth')).toEqual(['plate-reverb']))
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual(['chain:long-plate'])
    const chip = screen.getByTestId('instrument-chain-add-quick-chain-long-plate')
    expect(chip.textContent).toBe('Long plate')
    await act(async () => {
      fireEvent.click(chip)
    })
    await waitFor(() => expect(saved(live, 'synth')).toEqual(['plate-reverb', 'plate-reverb']))
    // The list has it under Recent.
    fireEvent.click(screen.getByTestId('instrument-chain-add-chain'))
    const recent = screen.getByTestId('instrument-chain-add-chain-context-recent')
    expect(recent.textContent).toBe('Recent1')
    fireEvent.click(recent)
    expect(rows()).toEqual(['long-plate'])
  })

  it('stars a chain without adding it, and lists the starred ones alone', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add-chain'))
    type(search(), 'long plate')
    const star = () => screen.getByTestId('pick-chain-star-long-plate')
    fireEvent.click(star())
    expect(star().getAttribute('aria-pressed')).toBe('true')
    expect(saved(live, 'synth')).toEqual([])
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toEqual(['chain:long-plate'])
    type(search(), '')
    const starred = screen.getByTestId('instrument-chain-add-chain-context-starred')
    expect(starred.textContent).toBe('Starred1')
    fireEvent.click(starred)
    expect(rows()).toEqual(['long-plate'])
    // The star in the detail is the same star: off there, the row leaves Starred.
    fireEvent.click(screen.getByTestId('pick-chain-detail-star'))
    expect(rows()).toEqual([])
    expect(screen.getByTestId('pick-chain-empty').textContent).toContain('Nothing starred yet')
  })

  it('narrows to a group with its chip, and lists the groups in the bank\'s order once For is off', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="instrument" />)
    fireEvent.click(screen.getByTestId('instrument-chain-add-chain'))
    const heads = () =>
      [...screen.getByTestId('pick-chain-list').querySelectorAll('[role="group"]')].map((group) => group.getAttribute('aria-label'))
    const [first, , third] = FACTORY_CHAIN_CATEGORIES
    // On, the groups that suit the channel lead, in the chips beside the list as in the list; off, both have the bank's order.
    const chips = () => within(screen.getByRole('group', { name: 'Group of chains' })).getAllByRole('button').map((each) => each.getAttribute('data-testid')!.replace('instrument-chain-add-chain-kind-', ''))
    const bank = FACTORY_CHAIN_CATEGORIES.map((category) => category.id).filter((id) => chips().includes(id))
    const lead = CHAIN_GROUPS_FOR.instrument
    expect(chips()).toEqual([...lead, ...bank.filter((id) => !lead.includes(id))])
    expect(heads()[0]).toBe(FACTORY_CHAIN_CATEGORIES.find((category) => category.id === lead[0])!.label)
    fireEvent.click(screen.getByTestId('instrument-chain-add-chain-for'))
    expect(chips()).toEqual(bank)
    expect(chips()).not.toEqual([...lead, ...bank.filter((id) => !lead.includes(id))])
    expect(heads()).toEqual([first.label])
    const chip = screen.getByTestId(`instrument-chain-add-chain-kind-${third.id}`)
    const ofThird = [...CHAINS, ...packChains()].filter((chain) => chain.category === third.id).length
    expect(chip.textContent).toBe(`${third.label}${ofThird}`)
    fireEvent.click(chip)
    expect(chip.getAttribute('aria-pressed')).toBe('true')
    expect(heads()).toEqual([third.label])
    expect(screen.getByTestId('pick-chain-search-count').textContent).toBe(`${ofThird} of ${everything}`)
    fireEvent.click(chip)
    expect(heads()).toEqual([first.label])
    // A search is one list, best match first: the name typed leads, whatever group it is in.
    // The list starts from its top again, where the row under the cursor is, however far down it was left.
    const list = screen.getByTestId('pick-chain-list')
    list.scrollTop = 900
    type(search(), 'long plate')
    expect(heads()).toEqual(['Found'])
    expect(cursorRow()).toBe('long-plate')
    expect(list.scrollTop).toBe(0)
    list.scrollTop = 300
    fireEvent.click(screen.getByTestId('instrument-chain-add-chain-for'))
    expect(list.scrollTop).toBe(0)
    // What nothing answers says so.
    type(search(), 'zzzzqqqq')
    expect(screen.getByTestId('pick-chain-empty').textContent).toBe('No chain answers “zzzzqqqq”.')
    expect((screen.getByTestId('pick-chain-action') as HTMLButtonElement).disabled).toBe(true)
  })

  it('lists the chains made in the app first, and adds one as it was saved', async () => {
    const { live } = await buildEngine()
    const made = new MadeLibrary()
    made.savePatch({
      id: 'made-dub-wash',
      name: 'Dub wash',
      description: 'Dark repeats into a plate.',
      category: 'delay',
      effects: [{ deviceId: 'tape-echo', params: { mix: 0.5 } }, { deviceId: 'plate-reverb', params: { mix: 0.3 }, bypass: true }],
    })
    const [chain] = made.snapshot.chains
    render(<Chain live={live} channel="input" made={made} />)
    fireEvent.click(screen.getByTestId('input-chain-add-chain'))
    expect(screen.getByTestId('pick-chain-search-count').textContent).toBe(String(everything + 1))
    expect(rows()[0]).toBe(chain.id)
    expect(screen.getByTestId('pick-chain-from').textContent).toBe('Made here')
    await press(search(), 'Enter')
    await waitFor(() => expect(saved(live, 'input')).toEqual(['tape-echo', 'plate-reverb']))
    expect(live.document.score.tracks.find((track) => track.id === 'input')!.strip.inserts[1]).toMatchObject({
      params: { mix: 0.3 },
      bypass: true,
    })
  })

  it('says so when an effect of the chain cannot be made, and undo takes the chain out', async () => {
    const { live } = await buildEngine()
    const reverb = live.engine.devices.describe('fdn-reverb')
    live.engine.devices.register({ ...reverb, create: () => Promise.reject(new Error('no module')) }, { replace: true })
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add-chain'))
    type(search(), 'tape echo wash')
    await press(search(), 'Enter')
    await waitFor(() =>
      expect(screen.getByTestId('input-chain-add-error').textContent).toBe(
        `${reverb.name} of "Tape echo wash" could not be loaded here, so it makes no sound. Undo takes the chain out of the piece.`,
      ),
    )
    // The one that could be made is in, and the whole chain is written in the arrangement: one undo takes it out.
    expect(saved(live, 'input')).toEqual(['tape-echo', 'fdn-reverb'])
    expect((screen.getByTestId('input-chain-add-chain') as HTMLButtonElement).disabled).toBe(false)
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(saved(live, 'input')).toEqual([])
    expect(live.document.canUndo).toBe(false)
  })

  it('says nothing of a chain that was undone before the engine had made it', async () => {
    const { live } = await buildEngine()
    render(<Chain live={live} channel="input" />)
    fireEvent.click(screen.getByTestId('input-chain-add-chain'))
    type(search(), 'tape echo wash')
    await act(async () => {
      fireEvent.keyDown(search(), { key: 'Enter' })
      live.document.undo()
      await live.whenRendered()
    })
    expect(live.input.strip.inserts).toEqual([])
    expect(saved(live, 'input')).toEqual([])
    expect(screen.queryByTestId('input-chain-add-error')).toBeNull()
  })

  it('plays the picked chain before it is added, where the page offers a preview', async () => {
    const { live } = await buildEngine()
    const preview: EffectPreview = { playingId: null, renderingId: null, play: vi.fn(), stop: vi.fn() }
    render(<Chain live={live} channel="instrument" preview={preview} />)
    fireEvent.click(screen.getByTestId('instrument-chain-add-chain'))
    type(search(), 'long plate')
    fireEvent.click(screen.getByTestId('pick-chain-play'))
    expect(preview.play).toHaveBeenCalledWith(CHAINS.find((chain) => chain.id === 'long-plate'))
    expect(saved(live, 'synth')).toEqual([])
    // Adding it stops what is playing.
    await press(search(), 'Enter')
    expect(preview.stop).toHaveBeenCalled()
  })

  it('describes the cell, the row at the head of both lists and every control of the list of chains', async () => {
    const { live } = await buildEngine()
    const { container } = render(<Chain live={live} channel="master" />)
    expect(undescribedControls(container)).toEqual([])
    const cell = screen.getByTestId('master-chain-add-chain')
    expect(findInfo(cell, container)?.entry.title).toBe('Add chain')
    fireEvent.click(screen.getByTestId('master-chain-add'))
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.click(cell)
    type(search(), 'twin rate ensemble')
    expect(undescribedControls(document.body)).toEqual([])
    expect(findInfo(screen.getByTestId('pick-chain-action'), document.body)?.entry.text).toContain(
      'The limiter the chain ends in is left out',
    )
  })
})
