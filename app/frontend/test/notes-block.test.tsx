// @vitest-environment jsdom
//
// The Notes block of the Keys chain: which note maker stands in front of the
// instrument, its controls, its voices' instruments, and the picture of what
// it writes.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { NOTE_MAKERS, describeMaker, listPresets, type PatchMaker } from '@kieranklaassen/live-mix'

import { makerFrom } from '@/audio/note-maker'
import type { ScaleLock } from '@/audio/play-tools'
import NotesBlock from '@/pages/live/notes-block'

import { undescribedControls } from './info-coverage'

const C_MAJOR: ScaleLock = { root: 0, scale: 'major' }
const INSTRUMENTS = [
  { id: 'sine', name: 'Sine', description: '' },
  { id: 'choir', name: 'Choir', description: '' },
  { id: 'sampler', name: 'Sampler', description: '' },
]

afterEach(cleanup)

function Block({ start = null, kit = false, scale = C_MAJOR, said }: { start?: PatchMaker | null; kit?: boolean; scale?: ScaleLock; said: ReturnType<typeof vi.fn> }) {
  const [maker, setMaker] = useState<PatchMaker | null>(start)
  return (
    <NotesBlock
      maker={maker}
      scale={scale}
      kit={kit}
      instruments={INSTRUMENTS}
      onChange={(next, label, drag) => {
        said(next, label, drag)
        setMaker(makerFrom(next))
      }}
    />
  )
}

function show(props: Omit<Parameters<typeof Block>[0], 'said'> = {}) {
  const said = vi.fn()
  const view = render(<Block {...props} said={said} />)
  return { ...view, said, last: () => said.mock.calls.at(-1) as [PatchMaker | null, string, string | undefined] }
}

const pick = (testId: string, value: string) => fireEvent.change(screen.getByTestId(testId), { target: { value } })
/** The notes the picture has in it, written ones. */
const drawn = () => [...document.querySelectorAll('[data-written]')].map((bar) => `${bar.getAttribute('x')} ${bar.getAttribute('data-note')}`)

describe('the Notes block', () => {
  it('lists every maker, and shows nothing more while there is none', () => {
    const { container } = show()
    const options = within(screen.getByTestId('notes-maker')).getAllByRole('option').map((option) => option.textContent)
    expect(options).toEqual(['None', ...NOTE_MAKERS.map(({ name }) => name)])
    expect(screen.queryByTestId('notes-panel')).toBeNull()
    expect(undescribedControls(container)).toEqual([])
  })

  it('puts each maker in, with its panel, its voices and a picture of it', () => {
    const { container, last } = show()
    for (const maker of NOTE_MAKERS) {
      pick('notes-maker', maker.id)
      expect(last().slice(0, 2)).toEqual([{ makerId: maker.id }, `Notes by ${maker.name}`])
      for (const part of maker.parts) expect(screen.getByTestId(`notes-part-${part.id}`)).toBeTruthy()
      expect(drawn().length, maker.id).toBeGreaterThan(0)
      expect(document.querySelectorAll('[data-played]').length).toBeGreaterThan(0)
      expect(undescribedControls(container), maker.id).toEqual([])
    }
    fireEvent.click(screen.getByTestId('notes-remove'))
    expect(last().slice(0, 2)).toEqual([null, 'Notes as they are played'])
    expect(screen.queryByTestId('notes-panel')).toBeNull()
  })

  it('takes it out from the list too', () => {
    const { last } = show({ start: { makerId: 'mirror-on-d' } })
    pick('notes-maker', '')
    expect(last().slice(0, 2)).toEqual([null, 'Notes as they are played'])
  })

  it('sets a preset, and the controls and the picture follow it', () => {
    const { last } = show({ start: { makerId: 'mirror-on-d', params: { level: 0.1 } } })
    const before = drawn()
    const names = listPresets(describeMaker('mirror-on-d')!).map(({ name }) => name)
    pick('notes-preset', names[1])
    expect(last().slice(0, 2)).toEqual([{ makerId: 'mirror-on-d', preset: names[1] }, `Mirror on D: ${names[1]}`])
    expect(drawn()).not.toEqual(before)
  })

  it('turns a control as one step from press to release, over what it wrote a moment before', () => {
    const { last, said } = show({ start: { makerId: 'mirror-on-d' } })
    const knob = screen.getByTestId('notes-controls').querySelector('[role="slider"]') as HTMLElement
    const name = knob.getAttribute('aria-label')
    expect(name).toBeTruthy()
    act(() => knob.focus())
    fireEvent.keyDown(knob, { key: 'ArrowUp' })
    fireEvent.keyDown(knob, { key: 'ArrowUp' })
    expect(said).toHaveBeenCalled()
    expect(last()[0]?.makerId).toBe('mirror-on-d')
    expect(Object.keys(last()[0]?.params ?? {})).toHaveLength(1)
    expect(knob.getAttribute('aria-valuenow')).toBe(String(Object.values(last()[0]!.params!)[0]))
  })

  it('switches it off and on, and follows a piece that changed under it', () => {
    const said = vi.fn()
    const block = (maker: PatchMaker) => <NotesBlock maker={maker} scale={C_MAJOR} kit={false} instruments={INSTRUMENTS} onChange={said} />
    const { rerender } = render(block({ makerId: 'mirror-on-d' }))
    const power = screen.getByTestId('notes-power')
    fireEvent.click(power)
    expect(said.mock.calls.at(-1)?.[0]).toEqual({ makerId: 'mirror-on-d', bypass: true })
    rerender(block({ makerId: 'mirror-on-d', bypass: true }))
    fireEvent.click(power)
    expect(said.mock.calls.at(-1)?.[0]).toEqual({ makerId: 'mirror-on-d' })
  })

  it('gives a voice an instrument that can play one, and takes it back', () => {
    const { last } = show({ start: { makerId: 'mirror-on-d' } })
    const voice = screen.getByTestId('notes-part-mirror')
    expect(within(voice).getAllByRole('option').map((option) => option.textContent)).toEqual(["The Keys' instrument", 'Sine', 'Choir'])
    pick('notes-part-mirror', 'choir')
    expect(last()[0]).toEqual({ makerId: 'mirror-on-d', parts: { mirror: { deviceId: 'choir' } } })
    expect(document.querySelectorAll('.al-notes-picture__part').length).toBeGreaterThan(0)
    pick('notes-part-mirror', '')
    expect(makerFrom(last()[0])?.parts ?? {}).toEqual({})
  })

  it('draws the key of the piece', () => {
    const view = show({ start: { makerId: 'companion-voice' } })
    const major = drawn()
    view.unmount()
    show({ start: { makerId: 'companion-voice' }, scale: { root: 9, scale: 'minor' } })
    expect(drawn()).not.toEqual(major)
  })

  it('says that a kit plays its keys as they are, and that a maker is not in this build', () => {
    const kit = show({ start: { makerId: 'mirror-on-d' }, kit: true })
    expect(kit.container.textContent).toContain('A kit plays the keys as they are.')
    expect(undescribedControls(kit.container)).toEqual([])
    kit.unmount()
    const later = show({ start: { makerId: 'a-later-one' } })
    expect(later.container.textContent).toContain('This build does not have it')
    expect((screen.getByTestId('notes-maker') as HTMLSelectElement).value).toBe('a-later-one')
    expect(screen.queryByTestId('notes-panel')).toBeNull()
    expect(undescribedControls(later.container)).toEqual([])
  })
})
