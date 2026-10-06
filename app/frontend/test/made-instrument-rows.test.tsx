// @vitest-environment jsdom
//
// The made instruments at the head of the browser's Presets: the rows, what
// each cell does, and what each says in the info view.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import type { MadeInstrument } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'
import MadeInstrumentRows, { type MadeInstrumentRowsProps } from '@/pages/live/made-instrument-rows'
import { undescribedControls } from './info-coverage'

afterEach(cleanup)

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

function rows(change: Partial<MadeInstrumentRowsProps> = {}) {
  const props: MadeInstrumentRowsProps = {
    enabled: true,
    instruments: [FELT, GLASS],
    playingId: null,
    onLoad: vi.fn(),
    onRename: vi.fn(),
    onDelete: vi.fn(),
    onExport: vi.fn(),
    onImport: vi.fn(),
    ...change,
  }
  return { props, ...render(<div data-lm-theme="graphite"><MadeInstrumentRows {...props} /></div>) }
}

describe('the made instruments in the browser', () => {
  it('says what every control does, in each state', () => {
    for (const change of [{}, { enabled: false }, { playingId: 'felt' }, { note: 'It needs 81.2 MB.', onThin: vi.fn(), onDismissNote: vi.fn() }, { onDelete: undefined, onExport: undefined, onImport: undefined }]) {
      const { container } = rows(change)
      expect(undescribedControls(container)).toEqual([])
      cleanup()
    }
  })

  it('lists each instrument with its keys and size, and a press puts it under the keys', () => {
    const { props } = rows()
    const listed = screen.getAllByTestId('made-instrument-row')
    expect(listed.map((row) => row.getAttribute('data-instrument-id'))).toEqual(['felt', 'glass'])
    expect(listed[0]!.textContent).toContain('Felt')
    expect(listed[0]!.textContent).toContain('1 key, 1.8 MB')
    fireEvent.click(screen.getAllByTestId('made-instrument-load')[1]!)
    expect(props.onLoad).toHaveBeenCalledWith('glass')
    expect(resolveInfo(screen.getAllByTestId('made-instrument-load')[1]!)?.text).toMatch(/It was imported/)
  })

  it('marks the instrument the piece plays, and holds its delete', () => {
    rows({ playingId: 'felt' })
    const [felt, glass] = screen.getAllByTestId('made-instrument-row')
    expect(felt!.getAttribute('aria-current')).toBe('true')
    expect(glass!.getAttribute('aria-current')).toBeNull()
    const [feltDelete, glassDelete] = screen.getAllByTestId('made-instrument-delete') as HTMLButtonElement[]
    expect(feltDelete!.disabled).toBe(true)
    expect(glassDelete!.disabled).toBe(false)
    expect(resolveInfo(feltDelete!)?.text).toMatch(/Held while this piece plays/)
  })

  it('renames with the pencil: Enter keeps the name, Esc leaves it', () => {
    const { props } = rows()
    fireEvent.click(screen.getAllByTestId('made-instrument-rename')[0]!)
    const field = screen.getByTestId('made-instrument-name') as HTMLInputElement
    expect(field.value).toBe('Felt')
    fireEvent.change(field, { target: { value: 'Felt piano' } })
    fireEvent.keyDown(field, { key: 'Enter' })
    expect(props.onRename).toHaveBeenCalledWith('felt', 'Felt piano')
    fireEvent.click(screen.getAllByTestId('made-instrument-rename')[0]!)
    fireEvent.change(screen.getByTestId('made-instrument-name'), { target: { value: 'Other' } })
    fireEvent.keyDown(screen.getByTestId('made-instrument-name'), { key: 'Escape' })
    expect(props.onRename).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('made-instrument-name')).toBeNull()
  })

  it('exports as either file kind, and deletes', () => {
    const { props } = rows()
    fireEvent.click(screen.getAllByTestId('made-instrument-export-sfz')[0]!)
    fireEvent.click(screen.getAllByTestId('made-instrument-export-dspreset')[1]!)
    expect(props.onExport).toHaveBeenNthCalledWith(1, 'felt', 'sfz')
    expect(props.onExport).toHaveBeenNthCalledWith(2, 'glass', 'dspreset')
    fireEvent.click(screen.getAllByTestId('made-instrument-delete')[1]!)
    expect(props.onDelete).toHaveBeenCalledWith('glass')
  })

  it('hands the files that were picked to the import, and shows what it said', () => {
    const onThin = vi.fn()
    const onDismissNote = vi.fn()
    const { props } = rows({ note: 'Glass needs 81.2 MB of sample memory and the budget is 61.0 MB.', onThin, onDismissNote })
    const input = screen.getByTestId('instrument-import-files') as HTMLInputElement
    const file = new File(['<region> sample=a.wav'], 'glass.sfz')
    Object.defineProperty(input, 'files', { value: [file], configurable: true })
    fireEvent.change(input)
    expect(props.onImport).toHaveBeenCalledWith([file])
    expect(screen.getByTestId('instrument-note').textContent).toContain('81.2 MB')
    fireEvent.click(screen.getByTestId('instrument-thin'))
    expect(onThin).toHaveBeenCalled()
    fireEvent.click(screen.getByTestId('instrument-note-dismiss'))
    expect(onDismissNote).toHaveBeenCalled()
  })

  it('draws nothing where there is nothing to list and nothing to open', () => {
    const { container } = rows({ instruments: [], onImport: undefined })
    expect(container.querySelector('[data-testid="made-instruments"]')).toBeNull()
  })
})
