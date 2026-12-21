// @vitest-environment jsdom
//
// The browser's Effects list: every effect under its kind, each with its own
// presets on rows under it once its row is opened. A row is heard first, and
// Return, a double-click or the cell at the foot adds it to the channel lit
// in Onto; dragged, it carries what the chain in the bottom bar needs to
// put it at a place.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { DeviceDescriptor, DeviceRegistry } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { resolveInfo } from '@kieranklaassen/live-mix/react'

import type { DeviceChannel } from '@/pages/live/device-strip'
import EffectBrowser, { effectBrowserRows, effectRowId } from '@/pages/live/effect-browser'
import {
  EFFECT_DRAG_MIME,
  parseEffectDrag,
  readEffectDragData,
  setEffectDragData,
  type EffectDragPayload,
} from '@/pages/live/effect-drag'
import { effectRows } from '@/pages/live/effect-picker'
import { effectPresetPreviewId } from '@/pages/live/effect-presets'
import { MadeLibrary, type MadeEffectPreset } from '@/pages/live/made-library'
import { STARRED_STORAGE_KEY, deviceKey, presetKey, resetPickPrefs } from '@/pages/live/pick-prefs'
import { SavedEffectPresetsProvider } from '@/pages/live/saved-effect-presets'
import type { FactoryPreview } from '@/pages/live/use-factory-preview'

import { undescribedControls } from './info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  window.localStorage.clear()
  resetPickPrefs()
})

const IDLE_PREVIEW: FactoryPreview = {
  previewingId: null,
  renderingId: null,
  durationSec: null,
  error: null,
  play: async () => {},
  stop: () => {},
}

const TAPE_ECHO = STOCK_WASM_DEVICES.find((device) => device.id === 'tape-echo')!
const TAPE_ECHO_PRESETS = Object.keys(TAPE_ECHO.presets ?? {})
const EFFECTS = STOCK_WASM_DEVICES.filter((device) => device.category !== 'instrument')

/** The list as the page draws it; with `made`, on a page that keeps the presets the person saved. */
function draw(props: Partial<Parameters<typeof EffectBrowser>[0]> = {}, made?: MadeLibrary) {
  const onAdd = vi.fn()
  const onPreview = vi.fn()
  const onChannelChange = vi.fn()
  const list = (
    <EffectBrowser
      enabled
      registry={null}
      channel={'instrument' as DeviceChannel}
      onChannelChange={onChannelChange}
      sound={null}
      onChannel={[]}
      preview={IDLE_PREVIEW}
      error={null}
      onAdd={onAdd}
      onPreview={onPreview}
      {...props}
    />
  )
  const view = render(made ? <SavedEffectPresetsProvider made={made}>{list}</SavedEffectPresetsProvider> : list)
  return { ...view, onAdd, onPreview, onChannelChange }
}

const rowOf = (id: string) =>
  screen.getAllByTestId('effect-row').find((row) => row.getAttribute('data-patch-id') === id) ?? null
const names = () => screen.getAllByTestId('effect-row').map((row) => within(row).getByTestId('effect-pick').textContent)
const infoOf = (element: Element) => resolveInfo(element)

describe('effectBrowserRows', () => {
  it('lists each effect and then its own presets under it, keyed as the pickers key them', () => {
    const { rows, keys } = effectBrowserRows(effectRows([TAPE_ECHO]))
    expect(rows).toHaveLength(1 + TAPE_ECHO_PRESETS.length)
    expect(rows[0]).toMatchObject({
      patch: { id: effectRowId('tape-echo'), name: TAPE_ECHO.name, effects: [{ deviceId: 'tape-echo' }] },
      plate: { deviceId: 'tape-echo', shape: 'effect' },
    })
    // How many presets it has is counted from the rows under it, beside the arrow that opens them.
    expect(rows[0].detail).toBeUndefined()
    expect(rows[0].under).toBeUndefined()
    const first = TAPE_ECHO_PRESETS[0]
    expect(rows[1]).toMatchObject({
      patch: {
        id: effectPresetPreviewId('tape-echo', first),
        name: first,
        effects: [{ deviceId: 'tape-echo', preset: first }],
      },
      under: effectRowId('tape-echo'),
      detail: TAPE_ECHO.name,
    })
    // A star given here is the star the Add effect list and the preset cell show, and the other way round.
    expect(keys.get(rows[0].patch.id)).toBe(deviceKey('tape-echo'))
    expect(keys.get(rows[1].patch.id)).toBe(presetKey('tape-echo', first))
  })
})

const SLOW_TAPE: MadeEffectPreset = {
  name: 'Slow tape',
  deviceId: 'tape-echo',
  deviceVersion: TAPE_ECHO.version,
  params: { mix: 0.3, time: 0.42 },
}

describe('the presets the person saved, in the Effects list', () => {
  const slowTape = effectPresetPreviewId('tape-echo', 'Slow tape')
  const withSlowTape = () => {
    const made = new MadeLibrary()
    made.saveEffectPreset(SLOW_TAPE)
    return made
  }

  it('lead the rows of their effect, by their knob values, and are counted with its presets', () => {
    const { rows, keys } = effectBrowserRows(effectRows([TAPE_ECHO], [SLOW_TAPE]), [SLOW_TAPE])
    expect(rows).toHaveLength(2 + TAPE_ECHO_PRESETS.length)
    expect(rows.filter((row) => row.under === rows[0].patch.id)).toHaveLength(TAPE_ECHO_PRESETS.length + 1)
    expect(rows[1]).toMatchObject({
      patch: { id: slowTape, name: 'Slow tape', effects: [{ deviceId: 'tape-echo', params: { mix: 0.3, time: 0.42 } }] },
      under: effectRowId('tape-echo'),
      detail: `yours · ${TAPE_ECHO.name}`,
      own: true,
    })
    // A piece never names it: nothing of the row says `preset`.
    expect(rows[1].patch.effects[0].preset).toBeUndefined()
    expect(keys.get(slowTape)).toBe(presetKey('tape-echo', 'Slow tape'))
    // The ones the effect came with follow, by name as before.
    expect(rows[2]).toMatchObject({
      patch: { effects: [{ deviceId: 'tape-echo', preset: TAPE_ECHO_PRESETS[0] }] },
      detail: TAPE_ECHO.name,
    })
    expect(rows[2].own).toBeUndefined()
    // A preset saved for another effect is not this one's.
    const other = effectBrowserRows(effectRows([TAPE_ECHO], [{ ...SLOW_TAPE, deviceId: 'plate-reverb' }]), [
      { ...SLOW_TAPE, deviceId: 'plate-reverb' },
    ])
    expect(other.rows).toHaveLength(1 + TAPE_ECHO_PRESETS.length)
  })

  it('are listed first under the opened effect, and Return adds the effect with every knob where it stood', () => {
    const { onAdd, container } = draw({}, withSlowTape())
    const row = rowOf(effectRowId('tape-echo'))!
    // How many it has stands beside the arrow that opens them.
    expect(within(row).getByTestId('effect-fold').textContent).toBe(String(TAPE_ECHO_PRESETS.length + 1))
    fireEvent.click(within(row).getByTestId('effect-fold'))
    const at = names().findIndex((name) => name?.startsWith(TAPE_ECHO.name))
    expect(names()[at + 1]).toContain('Slow tape')
    expect(names()[at + 1]).toContain('yours')
    const mine = rowOf(slowTape)!
    fireEvent.click(within(mine).getByTestId('effect-pick'))
    fireEvent.keyDown(screen.getByTestId('effect-list'), { key: 'Enter' })
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'tape-echo', params: { mix: 0.3, time: 0.42 } })
    expect(undescribedControls(container)).toEqual([])
  })

  it('are heard by their values, and carried by them when the row is dragged onto a chain', () => {
    const { onPreview } = draw({}, withSlowTape())
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-fold'))
    fireEvent.click(within(rowOf(slowTape)!).getByTestId('effect-play'))
    expect(onPreview.mock.calls[0][0]).toMatchObject({
      id: slowTape,
      effects: [{ deviceId: 'tape-echo', params: { mix: 0.3, time: 0.42 } }],
    })
    const carried = new Map<string, string>()
    const dataTransfer = { setData: (type: string, value: string) => carried.set(type, value), effectAllowed: '' }
    fireEvent.dragStart(rowOf(slowTape)!, { dataTransfer })
    expect(JSON.parse(carried.get(EFFECT_DRAG_MIME)!)).toEqual({
      deviceId: 'tape-echo',
      params: { mix: 0.3, time: 0.42 },
      name: 'Slow tape',
    })
  })

  it('can be deleted from their row, which the presets an effect came with cannot', () => {
    const made = withSlowTape()
    draw({}, made)
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-fold'))
    expect(within(rowOf(effectPresetPreviewId('tape-echo', TAPE_ECHO_PRESETS[0]))!).queryByTestId('effect-delete')).toBeNull()
    expect(within(rowOf(effectRowId('tape-echo'))!).queryByTestId('effect-delete')).toBeNull()
    const cross = within(rowOf(slowTape)!).getByTestId('effect-delete')
    expect(cross.getAttribute('aria-label')).toBe('Delete Slow tape')
    expect(infoOf(cross)?.text).toContain('undo does not bring it back')
    fireEvent.click(cross)
    expect(made.snapshot.effects).toEqual([])
    expect(rowOf(slowTape)).toBeNull()
    expect(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-fold').textContent).toBe(`${TAPE_ECHO_PRESETS.length}presets`)
  })

  it('show as soon as one is saved, and are found by name while their effect is folded', () => {
    const made = new MadeLibrary()
    draw({}, made)
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'Slow tape' } })
    expect(rowOf(slowTape)).toBeNull()
    act(() => made.saveEffectPreset(SLOW_TAPE))
    expect(within(rowOf(slowTape)!).getByTestId('effect-pick').textContent).toContain(`yours · ${TAPE_ECHO.name}`)
  })

  it('are not there where the page keeps none', () => {
    draw()
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-fold'))
    expect(screen.queryByTestId('effect-delete')).toBeNull()
    expect(screen.getAllByTestId('effect-row')).toHaveLength(EFFECTS.length + TAPE_ECHO_PRESETS.length)
  })
})

describe('EffectBrowser', () => {
  it('lists every effect under its kind, with its presets folded away until its row is opened', () => {
    const { container } = draw()
    expect(screen.getAllByTestId('effect-row')).toHaveLength(EFFECTS.length)
    const row = rowOf(effectRowId('tape-echo'))!
    expect(within(row).getByTestId('effect-pick').textContent).toContain(TAPE_ECHO.name)
    expect(within(row).getByTestId('effect-fold').textContent).toBe(String(TAPE_ECHO_PRESETS.length))
    expect(rowOf(effectPresetPreviewId('tape-echo', TAPE_ECHO_PRESETS[0]))).toBeNull()

    const fold = within(row).getByTestId('effect-fold')
    expect(fold.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(fold)
    expect(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-fold').getAttribute('aria-expanded')).toBe('true')
    expect(screen.getAllByTestId('effect-row')).toHaveLength(EFFECTS.length + TAPE_ECHO_PRESETS.length)
    // Its presets stand right under it, in the order its panel steps through them, each set in a step.
    const at = names().findIndex((name) => name?.startsWith(TAPE_ECHO.name))
    expect(names().slice(at + 1, at + 1 + TAPE_ECHO_PRESETS.length).map((name) => name?.replace(TAPE_ECHO.name, ''))).toEqual(
      TAPE_ECHO_PRESETS,
    )
    expect(rowOf(effectPresetPreviewId('tape-echo', TAPE_ECHO_PRESETS[0]))!.hasAttribute('data-nested')).toBe(true)

    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-fold'))
    expect(screen.getAllByTestId('effect-row')).toHaveLength(EFFECTS.length)
    expect(undescribedControls(container)).toEqual([])
  })

  it('adds the picked effect as it starts on Return, a double-click and the cell at the foot', () => {
    const { onAdd } = draw()
    const row = rowOf(effectRowId('tape-echo'))!
    fireEvent.click(within(row).getByTestId('effect-pick'))
    expect(screen.getByTestId('effect-load').textContent).toBe('Add to Keys')
    fireEvent.keyDown(screen.getByTestId('effect-list'), { key: 'Enter' })
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'tape-echo' })
    fireEvent.doubleClick(within(row).getByTestId('effect-pick'))
    fireEvent.click(screen.getByTestId('effect-load'))
    expect(onAdd).toHaveBeenCalledTimes(3)
    expect(onAdd.mock.calls.every(([effect]) => effect.deviceId === 'tape-echo' && effect.preset === undefined)).toBe(true)
  })

  it('opens the picked effect with Right, walks into its presets, adds one on Return, and goes back up with Left', () => {
    const { onAdd } = draw()
    const list = screen.getByTestId('effect-list')
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick'))
    fireEvent.keyDown(list, { key: 'ArrowRight' })
    expect(screen.getAllByTestId('effect-row')).toHaveLength(EFFECTS.length + TAPE_ECHO_PRESETS.length)
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    const second = effectPresetPreviewId('tape-echo', TAPE_ECHO_PRESETS[1])
    expect(rowOf(second)!.hasAttribute('data-picked')).toBe(true)
    fireEvent.keyDown(list, { key: 'Enter' })
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'tape-echo', preset: TAPE_ECHO_PRESETS[1] })

    // Left from a preset is its effect; Left there folds the presets away.
    fireEvent.keyDown(list, { key: 'ArrowLeft' })
    expect(rowOf(effectRowId('tape-echo'))!.hasAttribute('data-picked')).toBe(true)
    expect(screen.getAllByTestId('effect-row')).toHaveLength(EFFECTS.length + TAPE_ECHO_PRESETS.length)
    fireEvent.keyDown(list, { key: 'ArrowLeft' })
    expect(screen.getAllByTestId('effect-row')).toHaveLength(EFFECTS.length)
  })

  it('keeps Left and Right while it has the keys, with nothing to open or fold as well', () => {
    const page = vi.fn()
    window.addEventListener('keydown', page)
    try {
      draw()
      const list = screen.getByTestId('effect-list')
      const shown = () => screen.getAllByTestId('effect-row').length
      fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick'))
      // Left on an effect that is folded.
      expect(fireEvent.keyDown(list, { key: 'ArrowLeft' })).toBe(false)
      expect(shown()).toBe(EFFECTS.length)
      fireEvent.keyDown(list, { key: 'ArrowRight' })
      // Right on an effect that is open already.
      expect(fireEvent.keyDown(list, { key: 'ArrowRight' })).toBe(false)
      expect(shown()).toBe(EFFECTS.length + TAPE_ECHO_PRESETS.length)
      // Right on one of its presets, which holds no rows.
      fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(fireEvent.keyDown(list, { key: 'ArrowRight' })).toBe(false)
      expect(rowOf(effectPresetPreviewId('tape-echo', TAPE_ECHO_PRESETS[0]))!.hasAttribute('data-picked')).toBe(true)
      // A search is one flat list with nothing to open: the two keys are the list's all the same.
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: TAPE_ECHO_PRESETS[0] } })
      expect(fireEvent.keyDown(list, { key: 'ArrowRight' })).toBe(false)
      // None of them went on to nudge a stroke or the playhead.
      expect(page).not.toHaveBeenCalled()
      // With a modifier the key is someone else's, as ever.
      expect(fireEvent.keyDown(list, { key: 'ArrowRight', shiftKey: true })).toBe(true)
      expect(page).toHaveBeenCalledTimes(1)
    } finally {
      window.removeEventListener('keydown', page)
    }
  })

  it('finds a preset by its name while its effect is folded, and says which effect it is of', () => {
    draw()
    const preset = TAPE_ECHO_PRESETS[0]
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: preset } })
    const found = rowOf(effectPresetPreviewId('tape-echo', preset))!
    expect(within(found).getByTestId('effect-pick').textContent).toContain(TAPE_ECHO.name)
    // A search is one flat list: nothing is set in a step and no row has a fold cell.
    expect(found.hasAttribute('data-nested')).toBe(false)
    expect(screen.queryByTestId('effect-fold')).toBeNull()
  })

  it('plays an effect of the app beside the session, and Return then adds what is heard', () => {
    const { onPreview, onAdd } = draw()
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-play'))
    expect(onPreview).toHaveBeenCalledTimes(1)
    expect(onPreview.mock.calls[0][0]).toMatchObject({ id: effectRowId('tape-echo'), effects: [{ deviceId: 'tape-echo' }] })
    // What is heard is what is picked.
    expect(rowOf(effectRowId('tape-echo'))!.hasAttribute('data-picked')).toBe(true)
    fireEvent.keyDown(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-play'), { key: 'Enter' })
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'tape-echo' })
  })

  it('lists what the running engine has, a plug-in too, and says why a device a preview cannot render is not heard', () => {
    const plugin = { id: 'vst3:far-room', name: 'Far Room', category: 'plugin', params: {} } as unknown as DeviceDescriptor
    const registry = {
      list: () => [TAPE_ECHO, plugin],
      get: (id: string) => [TAPE_ECHO, plugin].find((device) => device.id === id),
      onChange: () => () => {},
    } as unknown as DeviceRegistry
    const stop = vi.fn()
    const { onPreview, onAdd } = draw({ registry, preview: { ...IDLE_PREVIEW, stop } })
    expect(screen.getAllByTestId('effect-row')).toHaveLength(2)
    const row = rowOf(effectRowId('vst3:far-room'))!
    expect(within(row).queryByTestId('effect-fold')).toBeNull()
    fireEvent.click(within(row).getByTestId('effect-play'))
    expect(onPreview).not.toHaveBeenCalled()
    expect(stop).toHaveBeenCalled()
    expect(screen.getByTestId('patch-error').textContent).toBe(
      "Far Room cannot be previewed: a preview renders the app's own effects only. Add it and listen there.",
    )
    // It is added like any other, and the note goes.
    fireEvent.doubleClick(within(row).getByTestId('effect-pick'))
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'vst3:far-room' })
    expect(screen.queryByTestId('patch-error')).toBeNull()
  })

  it('takes a double press as the row its first press was on, wherever the second lands', () => {
    // With Preview on, as the page starts: a press on a row is heard too.
    const { onAdd, onPreview } = draw({ previewMode: true, onPreviewModeChange: vi.fn() })
    const echo = within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick')
    const other = within(rowOf(effectRowId('phaser'))!).getByTestId('effect-pick')
    // On another row, as when the rows moved under the pointer after the first press.
    fireEvent.click(echo, { detail: 1 })
    fireEvent.click(other, { detail: 2 })
    fireEvent.doubleClick(other, { detail: 2 })
    expect(onAdd).toHaveBeenCalledTimes(1)
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'tape-echo' })
    // The other row was not pressed: it is neither picked nor heard.
    expect(rowOf(effectRowId('phaser'))!.hasAttribute('data-picked')).toBe(false)
    expect(rowOf(effectRowId('tape-echo'))!.hasAttribute('data-picked')).toBe(true)
    expect(onPreview).toHaveBeenCalledTimes(1)

    // On the foot, which the first press opens over the last rows in sight: its cell is not pressed either.
    fireEvent.click(echo, { detail: 1 })
    const audition = screen.getByTestId('effect-audition')
    fireEvent.click(audition, { detail: 2 })
    fireEvent.doubleClick(audition, { detail: 2 })
    expect(onAdd).toHaveBeenCalledTimes(2)
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'tape-echo' })
    expect(onPreview).toHaveBeenCalledTimes(2)

    // On the row itself, as ever: added once.
    fireEvent.click(other, { detail: 1 })
    fireEvent.click(other, { detail: 2 })
    fireEvent.doubleClick(other, { detail: 2 })
    expect(onAdd).toHaveBeenCalledTimes(3)
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'phaser' })
  })

  it('takes two presses with a press of something else between them as no double press of a row', () => {
    const { onAdd } = draw()
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick'), { detail: 1 })
    // The foot's own cell, pressed twice: it starts and stops what is heard.
    const audition = screen.getByTestId('effect-audition')
    fireEvent.click(audition, { detail: 1 })
    fireEvent.click(audition, { detail: 2 })
    fireEvent.doubleClick(audition, { detail: 2 })
    expect(onAdd).not.toHaveBeenCalled()
    // A click with no count (a key on the row's name, a script) starts none: the double click is the row's it is on.
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick'))
    fireEvent.doubleClick(within(rowOf(effectRowId('phaser'))!).getByTestId('effect-pick'))
    expect(onAdd).toHaveBeenCalledTimes(1)
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'phaser' })
  })

  it('says what cannot be previewed under the list, where no row moves for it, and still adds on the double press', () => {
    const plugin = { id: 'vst3:far-room', name: 'Far Room', category: 'plugin', params: {} } as unknown as DeviceDescriptor
    const registry = {
      list: () => [TAPE_ECHO, plugin],
      get: (id: string) => [TAPE_ECHO, plugin].find((device) => device.id === id),
      onChange: () => () => {},
    } as unknown as DeviceRegistry
    const { onAdd } = draw({ registry, previewMode: true, onPreviewModeChange: vi.fn() })
    const pick = within(rowOf(effectRowId('vst3:far-room'))!).getByTestId('effect-pick')
    // With Preview on, the first press of the two asks to hear it, and the line comes up.
    fireEvent.click(pick, { detail: 1 })
    const line = screen.getByTestId('patch-error')
    const list = screen.getByTestId('effect-list')
    expect(list.compareDocumentPosition(line) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(line.compareDocumentPosition(screen.getByTestId('effect-footer')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    // The second press lands on the line, over a row at the list's end: the effect is added all the same.
    fireEvent.click(line, { detail: 2 })
    fireEvent.doubleClick(line, { detail: 2 })
    expect(onAdd).toHaveBeenCalledTimes(1)
    expect(onAdd).toHaveBeenLastCalledWith({ deviceId: 'vst3:far-room' })
    expect(screen.queryByTestId('patch-error')).toBeNull()
  })

  it('says that it searches both the effects and their presets, and no number that would be of neither', () => {
    draw()
    const search = screen.getByTestId('patch-filter') as HTMLInputElement
    expect(search.placeholder).toBe('Search effects and presets')
    expect(search.getAttribute('aria-label')).toBe('Search effects and presets')
  })

  it('counts the effects of a kind, not the presets under them', () => {
    draw()
    const all = effectRows(EFFECTS)
    const counted = [...screen.getByTestId('effect-jump').querySelectorAll('[data-testid^="effect-jump-"]')]
      .map((chip) => Number(/\d+$/.exec(chip.textContent ?? '')?.[0]))
      .filter((count) => !Number.isNaN(count))
    expect(counted.length).toBeGreaterThan(3)
    // Every effect is of one kind. With its presets one kind alone held more than there are effects.
    expect(Math.max(...counted)).toBeLessThan(all.length)
    expect(counted.reduce((sum, count) => sum + count, 0)).toBe(all.length)
  })

  it('marks the effects that are on the channel now, and aims at the channel picked in Onto', () => {
    const { onChannelChange } = draw({ channel: 'master', onChannel: ['tape-echo'] })
    expect(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-where').textContent).toBe('on Master')
    // The channel stands after the name, before the arrow with the count of its presets; a row that is on no channel names none.
    const line = rowOf(effectRowId('tape-echo'))!.querySelector('.al-row__line')!
    expect([...line.children].map((part) => part.classList[0])).toEqual(['al-row__name', 'al-row__where'])
    expect(screen.getAllByTestId('effect-row').filter((row) => row.querySelector('.al-row__where'))).toHaveLength(1)
    expect(screen.getByTestId('effect-target').getAttribute('data-channel')).toBe('master')
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick'))
    expect(screen.getByTestId('effect-load').textContent).toBe('Add to Master')
    fireEvent.click(screen.getByTestId('effect-target-input'))
    expect(onChannelChange).toHaveBeenCalledWith('input')
  })

  it('marks a plug-in that is on the channel, whose id has its two-word name in it', () => {
    const id = 'native:VST3-Far Room-0a0b-0c0d'
    const plugin = { id, name: 'Far Room', category: 'plugin', params: {} } as unknown as DeviceDescriptor
    const registry = {
      list: () => [TAPE_ECHO, plugin],
      get: (asked: string) => [TAPE_ECHO, plugin].find((device) => device.id === asked),
      onChange: () => () => {},
    } as unknown as DeviceRegistry
    draw({ registry, channel: 'input', onChannel: [id, 'tape-echo'] })
    expect(within(rowOf(effectRowId(id))!).getByTestId('effect-where').textContent).toBe('on Mic')
    expect(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-where').textContent).toBe('on Mic')
  })

  it('holds the add while Strokes has no sound to put an effect on', () => {
    const { onAdd } = draw({ channel: 'sound' })
    expect(screen.getByTestId('effect-needs-sound')).toBeTruthy()
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick'))
    fireEvent.keyDown(screen.getByTestId('effect-list'), { key: 'Enter' })
    expect((screen.getByTestId('effect-load') as HTMLButtonElement).disabled).toBe(true)
    expect(onAdd).not.toHaveBeenCalled()
  })

  it('carries the effect, and the preset whose row it is, when a row is dragged out of the list', async () => {
    draw()
    const carried = new Map<string, string>()
    const dataTransfer = { setData: (type: string, value: string) => carried.set(type, value), effectAllowed: '' }
    fireEvent.dragStart(rowOf(effectRowId('tape-echo'))!, { dataTransfer })
    expect(JSON.parse(carried.get(EFFECT_DRAG_MIME)!)).toEqual({ deviceId: 'tape-echo', name: TAPE_ECHO.name })
    expect(dataTransfer.effectAllowed).toBe('copy')
    // As the carry begins nothing in the list moves: the foot, which opens over the last rows in sight
    // when a row is picked, would take the row from under the pointer, and the browser would call the carry off.
    expect(rowOf(effectRowId('tape-echo'))!.hasAttribute('data-picked')).toBe(false)
    // The row carried is the row picked, a moment on: the foot of the list says what is on its way.
    await waitFor(() => expect(rowOf(effectRowId('tape-echo'))!.hasAttribute('data-picked')).toBe(true))

    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-fold'))
    const preset = TAPE_ECHO_PRESETS[2]
    fireEvent.dragStart(rowOf(effectPresetPreviewId('tape-echo', preset))!, { dataTransfer })
    expect(JSON.parse(carried.get(EFFECT_DRAG_MIME)!)).toEqual({ deviceId: 'tape-echo', preset, name: preset })
    expect(infoOf(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-pick'))?.text).toContain(
      'Drag it onto the chain in the bottom bar',
    )
  })

  it('keeps a star under the key the Add effect list knows the effect by', () => {
    draw()
    fireEvent.click(within(rowOf(effectRowId('tape-echo'))!).getByTestId('effect-star'))
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toContain(deviceKey('tape-echo'))
  })
})

describe('what a dragged effect carries', () => {
  const data = () => {
    const held = new Map<string, string>()
    return {
      setData: (type: string, value: string) => void held.set(type, value),
      getData: (type: string) => held.get(type) ?? '',
      effectAllowed: 'none',
    } as unknown as DataTransfer
  }

  it('is read back as it was written, and only from its own type', () => {
    const payload: EffectDragPayload = { deviceId: 'tape-echo', preset: 'Three heads', params: { mix: 0.4 }, name: 'Three heads' }
    const dataTransfer = data()
    setEffectDragData(dataTransfer, payload)
    expect(readEffectDragData(dataTransfer)).toEqual(payload)
    // Plain text is what any page can put on a drag: it is never read as an effect.
    const forged = data()
    forged.setData('text/plain', JSON.stringify(payload))
    expect(readEffectDragData(forged)).toBeNull()
  })

  it('refuses what is not an effect', () => {
    expect(parseEffectDrag(null)).toBeNull()
    expect(parseEffectDrag('')).toBeNull()
    expect(parseEffectDrag('not json')).toBeNull()
    expect(parseEffectDrag(JSON.stringify({ name: 'No id' }))).toBeNull()
    expect(parseEffectDrag(JSON.stringify({ deviceId: '', name: 'Empty' }))).toBeNull()
    expect(parseEffectDrag(JSON.stringify({ deviceId: 'tape-echo', name: 'x', preset: 3 }))).toBeNull()
    expect(parseEffectDrag(JSON.stringify({ deviceId: 'tape-echo', name: 'x', params: { mix: 'loud' } }))).toBeNull()
    expect(parseEffectDrag(JSON.stringify({ deviceId: 'tape-echo', name: 'x', params: [1] }))).toBeNull()
    expect(parseEffectDrag(JSON.stringify({ deviceId: 'tape-echo', name: 'Tape Echo', extra: true }))).toEqual({
      deviceId: 'tape-echo',
      name: 'Tape Echo',
    })
  })
})
