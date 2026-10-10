// @vitest-environment jsdom
//
// The instruments of the person's own in the browser's Presets: rows of the
// same list as the app's presets, under Made at its head. The play cell,
// the double press, the cross and its refusal, what the foot of the list
// holds for a picked one, the row that opens an instrument file and the line
// under the list, and what each says in the info view.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { PRESETS } from '@/audio/factory'
import { instrumentPatchId } from '@/audio/instrument-preview'
import { withEditedSounds, type MadeInstrument } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'
import { FACTORY_ONLY, PACK_CHOICE_STORAGE_KEY, PresetBrowser } from '@/pages/live/factory-browser'
import { resetPickPrefs } from '@/pages/live/pick-prefs'
import type { FactoryPreview } from '@/pages/live/use-factory-preview'
import { InstrumentActions, InstrumentFileRow, InstrumentNote, instrumentDeleted, instrumentInUse, instrumentRow } from '@/pages/live/your-instruments'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

beforeEach(() => window.localStorage.setItem(PACK_CHOICE_STORAGE_KEY, FACTORY_ONLY))

afterEach(() => {
  cleanup()
  window.localStorage.clear()
  resetPickPrefs()
})

const FELT: MadeInstrument = {
  kind: 'instrument',
  id: 'felt',
  name: 'Felt',
  from: 'played',
  take: takeSampleId(4),
  sounds: [{ name: 'C3', start: 0, frames: 480000, channels: 1 }],
  zones: [{ sample: 'C3', rootKey: 48, loKey: 0, hiKey: 127 }],
  createdAt: 1,
}
const GLASS: MadeInstrument = { ...FELT, id: 'glass', name: 'Glass', from: 'imported' }
const MADE_PRESET = { ...PRESETS[0]!, id: 'made-1', name: 'Slow glass' }

const IDLE: FactoryPreview = { previewingId: null, renderingId: null, durationSec: null, error: null, play: async () => {}, stop: () => {} }

type Props = Parameters<typeof PresetBrowser>[0]

function browser(change: Partial<Props> = {}) {
  const props = {
    enabled: true,
    loadedId: null,
    loadingId: null,
    preview: IDLE,
    error: null,
    onLoad: vi.fn(),
    onPreview: vi.fn(),
    made: [MADE_PRESET],
    onDelete: vi.fn(),
    instruments: [FELT, GLASS],
    onLoadInstrument: vi.fn(),
    onPreviewInstrument: vi.fn(),
    onDeleteInstrument: vi.fn(),
    ...change,
  } satisfies Props
  return { props, ...render(<div data-lm-theme="graphite"><PresetBrowser {...props} /></div>) }
}

const rowOf = (id: string) => document.querySelector<HTMLElement>(`[data-patch-id="${id}"]`)!
const text = (element: Element) => resolveInfo(element as HTMLElement)?.text ?? ''

describe('your instruments in the preset list', () => {
  it('lists them in the same list as the presets: first under Made, ahead of the made presets and of the factory groups', () => {
    browser()
    const made = screen.getByTestId('preset-made')
    expect(within(made).getAllByTestId('preset-row').map((row) => row.dataset.patchId)).toEqual([instrumentPatchId('felt'), instrumentPatchId('glass'), 'made-1'])
    // The group is the first of the list, and there is no block of their own any more.
    expect(document.querySelector('[data-group]')).toBe(made)
    expect(screen.queryByTestId('made-instruments')).toBeNull()
    expect(rowOf(instrumentPatchId('felt')).textContent).toContain('Felt')
    expect(rowOf(instrumentPatchId('felt')).textContent).toContain('1 key, 1.8 MB')
    expect(text(within(made).getByTestId('preset-group'))).toMatch(/your own instruments/)
  })

  it('finds one by its name in the search, among the presets', () => {
    browser()
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'felt' } })
    expect(screen.getAllByTestId('preset-row')[0]!.dataset.patchId).toBe(instrumentPatchId('felt'))
  })

  it('previews one from its play cell, and a preset from its own, each through its own path', () => {
    const { props } = browser()
    fireEvent.click(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-play'))
    expect(props.onPreviewInstrument).toHaveBeenCalledWith('glass')
    expect(props.onPreview).not.toHaveBeenCalled()
    expect(text(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-play'))).toMatch(/sampled keys one after the other/)
    fireEvent.click(within(rowOf('made-1')).getByTestId('preset-play'))
    expect(props.onPreview).toHaveBeenCalledWith(expect.objectContaining({ id: 'made-1' }))
    expect(props.onPreviewInstrument).toHaveBeenCalledTimes(1)
    // Audition at the foot of the list, for the picked instrument.
    fireEvent.click(within(rowOf(instrumentPatchId('felt'))).getByTestId('preset-pick'))
    fireEvent.click(screen.getByTestId('preset-audition'))
    expect(props.onPreviewInstrument).toHaveBeenLastCalledWith('felt')
  })

  it('shows the preview that sounds on the instrument\'s row', () => {
    browser({ preview: { ...IDLE, previewingId: instrumentPatchId('felt'), durationSec: 4 } })
    expect(within(rowOf(instrumentPatchId('felt'))).getByTestId('preset-play').getAttribute('aria-label')).toBe('Stop Felt')
    expect(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-play').getAttribute('aria-label')).toBe('Play Glass')
  })

  it('loads one with a double press or from the foot of the list, and never as a preset', () => {
    const { props } = browser()
    fireEvent.doubleClick(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-pick'))
    expect(props.onLoadInstrument).toHaveBeenCalledWith('glass')
    fireEvent.click(within(rowOf(instrumentPatchId('felt'))).getByTestId('preset-pick'))
    fireEvent.click(screen.getByTestId('preset-load'))
    expect(props.onLoadInstrument).toHaveBeenLastCalledWith('felt')
    expect(props.onLoad).not.toHaveBeenCalled()
    expect(text(screen.getByTestId('preset-load'))).toMatch(/It was played into the live input/)
  })

  it('marks the one the piece plays as the loaded row, and a preset loaded since in its place', () => {
    const { unmount } = browser({ playingInstrumentId: 'felt' })
    expect(rowOf(instrumentPatchId('felt')).getAttribute('aria-current')).toBe('true')
    expect(within(rowOf(instrumentPatchId('felt'))).getByTestId('preset-where').textContent).toBe('on Keys')
    expect(rowOf(instrumentPatchId('glass')).getAttribute('aria-current')).toBeNull()
    unmount()
    browser({ playingInstrumentId: 'felt', loadedId: 'made-1' })
    expect(rowOf(instrumentPatchId('felt')).getAttribute('aria-current')).toBeNull()
    expect(rowOf('made-1').getAttribute('aria-current')).toBe('true')
  })

  it('deletes one with the cross on its row, and a made preset with its own', () => {
    const { props } = browser({ playingInstrumentId: 'felt' })
    fireEvent.click(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-delete'))
    expect(props.onDeleteInstrument).toHaveBeenCalledWith('glass')
    expect(props.onDelete).not.toHaveBeenCalled()
    fireEvent.click(within(rowOf('made-1')).getByTestId('preset-delete'))
    expect(props.onDelete).toHaveBeenCalledWith(expect.objectContaining({ id: 'made-1' }))
    // What the cross says of each, before it is pressed.
    expect(text(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-delete'))).toMatch(/for good.*stays under Takes.*brings it back/s)
    expect(text(within(rowOf(instrumentPatchId('felt'))).getByTestId('preset-delete'))).toMatch(/Held while this piece plays the instrument/)
    expect(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-delete').getAttribute('title')).toBe('Delete this instrument')
  })

  it('leaves the cross off where nothing of the person\'s own is deleted', () => {
    browser({ onDeleteInstrument: undefined })
    expect(within(rowOf(instrumentPatchId('felt'))).queryByTestId('preset-delete')).toBeNull()
    expect(within(rowOf('made-1')).getByTestId('preset-delete')).toBeTruthy()
  })

  it('holds a picked instrument\'s own actions at the foot of the list, and none for a preset', () => {
    const actions = vi.fn((instrument: MadeInstrument) => <div data-testid="its-actions">{instrument.name}</div>)
    browser({ instrumentActions: actions })
    expect(screen.queryByTestId('its-actions')).toBeNull()
    fireEvent.click(within(rowOf(instrumentPatchId('glass'))).getByTestId('preset-pick'))
    expect(screen.getByTestId('its-actions').textContent).toBe('Glass')
    expect(screen.getByTestId('preset-footer').textContent).toContain('Your instrument')
    expect(screen.getByTestId('preset-footer').textContent).toContain('opened from an instrument file')
    fireEvent.click(within(rowOf('made-1')).getByTestId('preset-pick'))
    expect(screen.queryByTestId('its-actions')).toBeNull()
  })

  it('says what every control does, in each state', () => {
    for (const change of [{}, { enabled: false }, { playingInstrumentId: 'felt' }, { onDeleteInstrument: undefined }, { instruments: [], made: [] }, { note: <InstrumentNote note="It needs 81.2 MB." onThin={() => {}} onDismiss={() => {}} /> }] as Partial<Props>[]) {
      const { container, unmount } = browser({
        instrumentActions: (instrument) => <InstrumentActions instrument={instrument} enabled onEdit={() => {}} onRename={() => {}} onExport={() => {}} />,
        make: <InstrumentFileRow enabled onImport={() => {}} />,
        ...change,
      })
      const first = container.querySelector('[data-testid="preset-pick"]')
      if (first) fireEvent.click(first)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
  })
})

describe('a row made of an instrument', () => {
  it('is the instrument dressed as a preset, and says what it is', () => {
    const row = instrumentRow(FELT)
    expect(row.patch.id).toBe(instrumentPatchId('felt'))
    expect(row.patch.name).toBe('Felt')
    expect(row.detail).toBe('1 key, 1.8 MB')
    expect(row.what).toBe('instrument')
    expect(row.own).toBe(true)
    expect(row.fixed).toBe(false)
    expect(instrumentRow(FELT, { fixed: true }).fixed).toBe(true)
  })

  it('counts a trimmed sound as the memory it then takes', () => {
    const trimmed = withEditedSounds(FELT, 'C3', { end: 240000 })
    expect(instrumentRow(trimmed).detail).toBe('1 key, 0.9 MB')
  })

  it('words a refused delete and a done one', () => {
    expect(instrumentInUse('Felt')).toBe('This piece plays “Felt”, so it was not deleted. Pick another instrument for the keys first; it can go then.')
    expect(instrumentDeleted('Felt')).toBe('“Felt” was deleted. The recording that holds its sounds is still under Takes.')
  })
})

describe('what a picked instrument has at the foot of the list', () => {
  const actions = (change: Partial<Parameters<typeof InstrumentActions>[0]> = {}) => {
    const props = { instrument: FELT, enabled: true, onEdit: vi.fn(), onRename: vi.fn(), onExport: vi.fn(), ...change }
    return { props, ...render(<div data-lm-theme="graphite"><InstrumentActions {...props} /></div>) }
  }

  it('opens its sounds, and writes it out as either kind of file', () => {
    const { props } = actions()
    fireEvent.click(screen.getByTestId('instrument-edit'))
    expect(props.onEdit).toHaveBeenCalledWith('felt')
    fireEvent.click(screen.getByTestId('instrument-export-sfz'))
    fireEvent.click(screen.getByTestId('instrument-export-dspreset'))
    expect(props.onExport.mock.calls).toEqual([['felt', 'sfz'], ['felt', 'dspreset']])
    expect(text(screen.getByTestId('instrument-edit'))).toMatch(/recording itself is never changed/)
  })

  it('renames in place: Enter keeps the name, Esc leaves it', () => {
    const { props } = actions()
    fireEvent.click(screen.getByTestId('instrument-rename'))
    const field = screen.getByTestId('instrument-name') as HTMLInputElement
    expect(field.value).toBe('Felt')
    fireEvent.change(field, { target: { value: 'Felt, soft' } })
    fireEvent.keyDown(field, { key: 'Enter' })
    expect(props.onRename).toHaveBeenCalledWith('felt', 'Felt, soft')
    expect(screen.queryByTestId('instrument-name')).toBeNull()

    fireEvent.click(screen.getByTestId('instrument-rename'))
    fireEvent.change(screen.getByTestId('instrument-name'), { target: { value: 'Other' } })
    fireEvent.keyDown(screen.getByTestId('instrument-name'), { key: 'Escape' })
    expect(props.onRename).toHaveBeenCalledTimes(1)
  })

  it('has no Edit and no export where they are left out, and waits for audio', () => {
    const { unmount } = actions({ onEdit: undefined, onExport: undefined })
    expect(screen.queryByTestId('instrument-edit')).toBeNull()
    expect(screen.queryByTestId('instrument-export-sfz')).toBeNull()
    expect(screen.getByTestId('instrument-rename')).toBeTruthy()
    unmount()
    const { container } = actions({ enabled: false })
    expect((screen.getByTestId('instrument-edit') as HTMLButtonElement).disabled).toBe(true)
    expect(text(screen.getByTestId('instrument-edit'))).toMatch(/Waits for the audio engine/)
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('the row that opens an instrument file, and the line under the list', () => {
  it('hands over the files that were picked, loose or as a folder', () => {
    const onImport = vi.fn()
    const { container } = render(<div data-lm-theme="graphite"><InstrumentFileRow enabled onImport={onImport} /></div>)
    const file = new File(['<group>'], 'felt.sfz')
    fireEvent.change(screen.getByTestId('instrument-import-files'), { target: { files: [file] } })
    expect(onImport).toHaveBeenCalledWith([file])
    fireEvent.change(screen.getByTestId('instrument-import-folder'), { target: { files: [file] } })
    expect(onImport).toHaveBeenCalledTimes(2)
    expect(undescribedControls(container)).toEqual([])
    expect(text(screen.getByTestId('instrument-import'))).toMatch(/\.sfz or \.dspreset file and its samples together/)
  })

  it('waits for audio', () => {
    render(<div data-lm-theme="graphite"><InstrumentFileRow enabled={false} onImport={() => {}} /></div>)
    expect((screen.getByTestId('instrument-import') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('instrument-import-folder-cell') as HTMLButtonElement).disabled).toBe(true)
  })

  it('says what there is to say, offers Load less where an instrument waits, and is put away with the cross', () => {
    const onThin = vi.fn()
    const onDismiss = vi.fn()
    const { container, rerender } = render(<div data-lm-theme="graphite"><InstrumentNote note={'It needs 81.2 MB.\nLoad less loads it thinned.'} onThin={onThin} onDismiss={onDismiss} /></div>)
    expect(screen.getByTestId('instrument-note').textContent).toContain('It needs 81.2 MB.')
    fireEvent.click(screen.getByTestId('instrument-thin'))
    fireEvent.click(screen.getByTestId('instrument-note-dismiss'))
    expect(onThin).toHaveBeenCalledTimes(1)
    expect(onDismiss).toHaveBeenCalledTimes(1)
    expect(undescribedControls(container)).toEqual([])
    rerender(<div data-lm-theme="graphite"><InstrumentNote note={instrumentInUse('Felt')} onDismiss={onDismiss} /></div>)
    expect(screen.queryByTestId('instrument-thin')).toBeNull()
    rerender(<div data-lm-theme="graphite"><InstrumentNote note={null} /></div>)
    expect(screen.queryByTestId('instrument-note')).toBeNull()
  })
})
