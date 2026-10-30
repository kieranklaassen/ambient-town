// @vitest-environment jsdom
//
// Edit sounds: the window that opens the sounds of an instrument of the
// person's own. The list of its sounds, the wave with its ends and its top
// corners, the fields under it, Hear, Fades to all, Reset, and what each
// says in the info view. And the hook behind it: an edit kept in the
// library, read back in seconds, heard as it is edited. While the open
// piece plays the instrument an edit stays in the piece, and reaches the
// library's instrument only by Save to instrument or Save as new.

import { act, cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { resolveInfo } from '@kieranklaassen/live-mix/react'

import type { LiveEngine } from '@/audio/live-engine'
import { soundEdit, withEditedSounds, type MadeInstrument, type MadeInstrumentRef } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'
import InstrumentEditorWindow, { scopeLine, secondsField, type InstrumentEditorTools } from '@/pages/live/instrument-editor'
import { MadeLibrary } from '@/pages/live/made-library'
import { editFromSeconds, soundTimes, useInstrumentEditor } from '@/pages/live/use-instrument-editor'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const RATE = 1000

/** Two sounds, one second and two, back to back in one take of three seconds. */
const FELT: MadeInstrument = {
  kind: 'instrument',
  id: 'felt',
  name: 'Felt',
  from: 'played',
  take: takeSampleId(4),
  sounds: [
    { name: 'C3', start: 0, frames: 1000, channels: 1 },
    { name: 'C4', start: 1000, frames: 2000, channels: 1 },
  ],
  zones: [
    { sample: 'C3', rootKey: 48, loKey: 0, hiKey: 53 },
    { sample: 'C4', rootKey: 60, loKey: 54, hiKey: 127 },
  ],
  createdAt: 1,
}

const TAKE: PlanarAudio = { sampleRate: RATE, channels: [Float32Array.from({ length: 3000 }, (_, index) => (index < 1000 ? 0.5 : 0.25))] }

function tools(change: Partial<InstrumentEditorTools> = {}, instrument: MadeInstrument = FELT): InstrumentEditorTools {
  return {
    instrument,
    take: TAKE,
    sound: instrument.sounds[0]!,
    hearing: null,
    note: null,
    where: 'library',
    own: false,
    differs: 0,
    onPick: vi.fn(),
    onEdit: vi.fn(),
    onSave: vi.fn(),
    onSaveAs: vi.fn(),
    onRevert: vi.fn(),
    onHear: vi.fn(),
    onClose: vi.fn(),
    ...change,
  }
}

const show = (editor: InstrumentEditorTools, enabled = true) => render(<div data-lm-theme="graphite"><InstrumentEditorWindow enabled={enabled} editor={editor} /></div>)
const text = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''
const field = (testId: string) => screen.getByTestId(testId) as HTMLInputElement

/** The wave is 1000 px wide here, so a pointer's x is the sound's frame at 1×. */
function widen() {
  const wave = screen.getByTestId('instrument-editor-wave')
  wave.getBoundingClientRect = () => ({ left: 0, top: 0, width: 1000, height: 180, right: 1000, bottom: 180, x: 0, y: 0, toJSON: () => ({}) })
  return wave
}

function drag(testId: string, toX: number) {
  const handle = screen.getByTestId(testId)
  fireEvent.pointerDown(handle, { button: 0, pointerId: 1, clientX: 0 })
  fireEvent.pointerMove(handle, { pointerId: 1, clientX: toX })
  return handle
}

describe('the Edit sounds window', () => {
  it('says what every control does, in each of its states', () => {
    const edited = withEditedSounds(FELT, 'C3', { start: 100, end: 800, fadeIn: 50, fadeOut: 200, gainDb: -3 })
    for (const editor of [
      tools(),
      tools({ hearing: 'C3', where: 'piece' }),
      tools({ where: 'piece', own: true, differs: 1 }, edited),
      tools({ where: 'piece', own: true, differs: 0 }, edited),
      tools({ note: '“C3” is not whole in the recording that holds it.' }),
      tools({}, edited),
      tools({}, { ...FELT, sounds: [FELT.sounds[0]!], zones: [FELT.zones[0]!] }),
    ]) {
      const { container, unmount } = show(editor)
      expect(undescribedControls(container)).toEqual([])
      unmount()
    }
    const { container, unmount } = show(tools(), false)
    expect(undescribedControls(container)).toEqual([])
    unmount()
    // And while a name is typed for Save as new.
    const naming = show(tools({ where: 'piece', own: true, differs: 1 }, edited))
    fireEvent.click(screen.getByTestId('instrument-editor-save-new'))
    expect(undescribedControls(naming.container)).toEqual([])
  })

  it('says where an edit goes: to this piece while it plays the instrument, else to the library', () => {
    expect(scopeLine('library', false, 0, 2)).toBe('Edits go to your library · this piece does not play it')
    expect(scopeLine('piece', false, 0, 2)).toBe('Edits stay in this piece · it plays as your library has it')
    expect(scopeLine('piece', true, 0, 2)).toBe('Edits stay in this piece · the same as your library now')
    expect(scopeLine('piece', true, 1, 2)).toBe('Edits stay in this piece · 1 of 2 sounds differ from your library')
    expect(scopeLine('piece', true, 1, 1)).toBe('Edits stay in this piece · 1 of 1 sound differs from your library')

    const library = show(tools())
    expect(screen.getByTestId('instrument-editor-scope').dataset.where).toBe('library')
    expect(screen.getByTestId('instrument-editor-where').textContent).toBe('Edits go to your library · this piece does not play it')
    expect(text('instrument-editor-where')).toMatch(/goes to the instrument in your library/)
    // The library's instrument has nothing to save to, and nothing to go back to.
    expect(screen.queryByTestId('instrument-editor-save')).toBeNull()
    expect(screen.queryByTestId('instrument-editor-save-new')).toBeNull()
    expect(screen.queryByTestId('instrument-editor-revert')).toBeNull()
    library.unmount()

    const follows = show(tools({ where: 'piece' }))
    expect(screen.getByTestId('instrument-editor-where').textContent).toBe('Edits stay in this piece · it plays as your library has it')
    expect(text('instrument-editor-where')).toMatch(/stays in this piece, as a device's settings stay in a set/)
    expect(text('instrument-editor-where')).toMatch(/No edit has been made in this piece yet/)
    expect((screen.getByTestId('instrument-editor-save') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('instrument-editor-revert') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('instrument-editor-save-new') as HTMLButtonElement).disabled).toBe(false)
    expect(text('instrument-editor')).toMatch(/an edit stays in this piece/)
    follows.unmount()

    const same = show(tools({ where: 'piece', own: true, differs: 0 }))
    expect(screen.getByTestId('instrument-editor-where').textContent).toBe('Edits stay in this piece · the same as your library now')
    expect((screen.getByTestId('instrument-editor-save') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('instrument-editor-revert') as HTMLButtonElement).disabled).toBe(false)
    same.unmount()
  })

  it('saves the piece\'s edits to the instrument, or lets go of them, at a press', () => {
    const editor = tools({ where: 'piece', own: true, differs: 1 }, withEditedSounds(FELT, 'C3', { end: 500 }))
    show(editor)
    const scope = screen.getByTestId('instrument-editor-scope')
    expect(scope.dataset).toMatchObject({ where: 'piece', own: 'true', differs: '1' })
    expect(screen.getByTestId('instrument-editor-where').textContent).toBe('Edits stay in this piece · 1 of 2 sounds differ from your library')
    expect(text('instrument-editor-save')).toMatch(/Writes this piece's edits over the ones “Felt” has in your library: 1 sound changes there/)
    expect(text('instrument-editor-revert')).toMatch(/plays “Felt” as your library has it again/)
    fireEvent.click(screen.getByTestId('instrument-editor-save'))
    expect(editor.onSave).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('instrument-editor-revert'))
    expect(editor.onRevert).toHaveBeenCalledTimes(1)
    expect(editor.onEdit).not.toHaveBeenCalled()
  })

  it('asks for a name before Save as new: Return or Save keeps it, Esc or Cancel lets go and the window stays', () => {
    const editor = tools({ where: 'piece', own: true, differs: 1 })
    show(editor)
    fireEvent.click(screen.getByTestId('instrument-editor-save-new'))
    const name = field('instrument-editor-new-name')
    expect(name.value).toBe('Felt')
    expect(document.activeElement).toBe(name)
    expect(screen.queryByTestId('instrument-editor-save')).toBeNull()
    fireEvent.keyDown(name, { key: 'Escape' })
    expect(screen.queryByTestId('instrument-editor-new-name')).toBeNull()
    expect(editor.onSaveAs).not.toHaveBeenCalled()
    expect(editor.onClose).not.toHaveBeenCalled()

    fireEvent.click(screen.getByTestId('instrument-editor-save-new'))
    fireEvent.change(field('instrument-editor-new-name'), { target: { value: 'Felt, short' } })
    fireEvent.keyDown(field('instrument-editor-new-name'), { key: 'Enter' })
    expect(editor.onSaveAs).toHaveBeenLastCalledWith('Felt, short')
    expect(screen.queryByTestId('instrument-editor-new-name')).toBeNull()

    fireEvent.click(screen.getByTestId('instrument-editor-save-new'))
    fireEvent.click(screen.getByTestId('instrument-editor-new-cancel'))
    expect(editor.onSaveAs).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('instrument-editor-save-new'))
    fireEvent.change(field('instrument-editor-new-name'), { target: { value: 'Glass' } })
    fireEvent.click(screen.getByTestId('instrument-editor-new-save'))
    expect(editor.onSaveAs).toHaveBeenLastCalledWith('Glass')
  })

  it('draws nothing with no instrument open', () => {
    const { container } = show(tools({ instrument: null, sound: null }))
    expect(container.querySelector('[data-testid="instrument-editor"]')).toBeNull()
  })

  it('lists the sounds with how long each plays, marks the edited ones, and a press picks one', () => {
    const edited = withEditedSounds(FELT, 'C4', { end: 500 })
    const editor = tools({}, edited)
    show(editor)
    expect(screen.getByTestId('instrument-editor-title').textContent).toBe('Edit sounds · Felt · 2 sounds')
    const [c3, c4] = screen.getAllByTestId('instrument-editor-sound')
    expect(c3!.textContent).toBe('C31 s')
    expect(c4!.textContent).toBe('C40.5 s')
    expect(c3!.dataset.edited).toBeUndefined()
    expect(c4!.dataset.edited).toBe('true')
    expect(c3!.getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(c4!)
    expect(editor.onPick).toHaveBeenCalledWith('C4')
    expect(resolveInfo(c4!)?.text).toMatch(/It plays 0\.5 s of the 2 s it was made with, on F♯3 to G9/)
  })

  it('shows the picked sound in figures, and says what plays', () => {
    const edited = withEditedSounds(FELT, 'C3', { start: 100, end: 800, fadeIn: 50, fadeOut: 200, gainDb: -3 })
    show(tools({ where: 'piece' }, edited))
    expect(field('instrument-editor-start').value).toBe('0.1')
    expect(field('instrument-editor-end').value).toBe('0.8')
    expect(field('instrument-editor-fade-in-field').value).toBe('0.05')
    expect(field('instrument-editor-fade-out-field').value).toBe('0.2')
    expect(field('instrument-editor-level').value).toBe('-3')
    expect(screen.getByTestId('instrument-editor-readout').textContent).toBe('C-1 to F3 · 0.7 s of 1 s · 1 edited')
    expect(text('instrument-editor-readout')).toMatch(/This piece plays the instrument/)
    expect(screen.getByTestId('instrument-editor-title').textContent).toContain('on Keys now')
    // What a trim leaves out is dimmed on either side, and the line over the wave is its shape.
    expect(screen.getByTestId('instrument-editor-cut-start').style.width).toBe('10%')
    expect(screen.getByTestId('instrument-editor-cut-end').style.left).toBe('80%')
    expect(screen.getByTestId('instrument-editor-shape').getAttribute('d')).toBe('M10 100L15 0L60 0L80 100')
  })

  it('has five figures in its foot, which share its first row where it is two rows', () => {
    show(tools())
    // `.al-sounds__figure` is a fifth of the row in application.css between a phone and the window at its full width: a sixth figure changes that share with it.
    const figures = [...screen.getByTestId('instrument-editor-foot').querySelectorAll('.al-sounds__figure')]
    expect(figures.map((one) => one.querySelector('input')?.getAttribute('data-testid'))).toEqual(['instrument-editor-start', 'instrument-editor-end', 'instrument-editor-fade-in-field', 'instrument-editor-fade-out-field', 'instrument-editor-level'])
    // They head the foot, in that order, so the row that follows them begins with what plays.
    expect([...screen.getByTestId('instrument-editor-foot').children].slice(0, 6)).toEqual([...figures, screen.getByTestId('instrument-editor-readout')])
  })

  it('keeps a figure at Return and when the field is left, steps with the arrow keys, and Esc leaves it', () => {
    const editor = tools()
    show(editor)
    fireEvent.change(field('instrument-editor-start'), { target: { value: '0.25' } })
    expect(editor.onEdit).not.toHaveBeenCalled()
    fireEvent.keyDown(field('instrument-editor-start'), { key: 'Enter' })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { start: 250 })

    fireEvent.change(field('instrument-editor-fade-out-field'), { target: { value: '0,1' } })
    fireEvent.blur(field('instrument-editor-fade-out-field'))
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeOut: 100 })

    fireEvent.keyDown(field('instrument-editor-fade-in-field'), { key: 'ArrowUp' })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeIn: 10 })
    fireEvent.keyDown(field('instrument-editor-level'), { key: 'ArrowDown' })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { gainDb: -1 })

    const calls = vi.mocked(editor.onEdit).mock.calls.length
    fireEvent.change(field('instrument-editor-end'), { target: { value: '0.5' } })
    fireEvent.keyDown(field('instrument-editor-end'), { key: 'Escape' })
    fireEvent.blur(field('instrument-editor-end'))
    expect(editor.onEdit).toHaveBeenCalledTimes(calls)
    expect(field('instrument-editor-end').value).toBe('1')
  })

  it('holds a typed figure inside what the sound has room for', () => {
    const editor = tools()
    show(editor)
    fireEvent.change(field('instrument-editor-end'), { target: { value: '9' } })
    fireEvent.keyDown(field('instrument-editor-end'), { key: 'Enter' })
    // The end as it was made is where it already is: nothing is asked.
    expect(editor.onEdit).not.toHaveBeenCalled()
    fireEvent.change(field('instrument-editor-level'), { target: { value: '40' } })
    fireEvent.keyDown(field('instrument-editor-level'), { key: 'Enter' })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { gainDb: 12 })
  })

  it('trims with a drag of an end: shown as it moves, kept when it is let go', () => {
    const editor = tools()
    show(editor)
    const wave = widen()
    const start = drag('instrument-editor-trim-start', 300)
    expect(wave.dataset.start).toBe('300')
    expect(editor.onEdit).not.toHaveBeenCalled()
    fireEvent.pointerUp(start, { pointerId: 1, clientX: 300 })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { start: 300 })

    const end = drag('instrument-editor-trim-end', 700)
    expect(wave.dataset.end).toBe('700')
    fireEvent.pointerUp(end, { pointerId: 1, clientX: 700 })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { end: 700 })
  })

  it('never drags an end past the other: the sound keeps a length', () => {
    const edited = withEditedSounds(FELT, 'C3', { start: 400, end: 600 })
    const editor = tools({}, edited)
    show(editor)
    widen()
    fireEvent.pointerUp(drag('instrument-editor-trim-start', 900), { pointerId: 1 })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { start: 584 })
    fireEvent.pointerUp(drag('instrument-editor-trim-end', 100), { pointerId: 1 })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { end: 416 })
  })

  it('fades with a drag of a top corner, measured from where the sound starts and stops', () => {
    const edited = withEditedSounds(FELT, 'C3', { start: 100, end: 900 })
    const editor = tools({}, edited)
    show(editor)
    const wave = widen()
    const fadeIn = drag('instrument-editor-fade-in', 250)
    expect(wave.dataset.fadeIn).toBe('150')
    fireEvent.pointerUp(fadeIn, { pointerId: 1 })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeIn: 150 })
    fireEvent.pointerUp(drag('instrument-editor-fade-out', 600), { pointerId: 1 })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeOut: 300 })
  })

  it('stops a fade where the other begins, on the wave as it is dragged and in what is kept', () => {
    const edited = withEditedSounds(FELT, 'C3', { start: 100, end: 900, fadeOut: 300 })
    const editor = tools({}, edited)
    show(editor)
    const wave = widen()
    const fadeIn = drag('instrument-editor-fade-in', 800)
    expect([wave.dataset.fadeIn, wave.dataset.fadeOut]).toEqual(['500', '300'])
    // The line over the wave rises, holds and falls: it never runs back on itself.
    expect(screen.getByTestId('instrument-editor-shape').getAttribute('d')).toBe('M10 100L60 0L60 0L90 100')
    fireEvent.pointerUp(fadeIn, { pointerId: 1 })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeIn: 500 })
    cleanup()

    const other = tools({}, withEditedSounds(FELT, 'C3', { start: 100, end: 900, fadeIn: 200 }))
    show(other)
    widen()
    fireEvent.pointerUp(drag('instrument-editor-fade-out', 150), { pointerId: 1 })
    expect(other.onEdit).toHaveBeenLastCalledWith('C3', { fadeOut: 600 })
  })

  it('lets go of a drag the window was shut under: it is not painted when the window opens again', () => {
    const editor = tools()
    const view = show(editor)
    const page = (now: InstrumentEditorTools) => <div data-lm-theme="graphite"><InstrumentEditorWindow enabled editor={now} /></div>
    drag('instrument-editor-fade-in', 250)
    widen()
    fireEvent.pointerMove(screen.getByTestId('instrument-editor-fade-in'), { pointerId: 1, clientX: 250 })
    expect(screen.getByTestId('instrument-editor-wave').dataset.fadeIn).toBe('250')
    view.rerender(page({ ...editor, instrument: null, take: null, sound: null }))
    expect(screen.queryByTestId('instrument-editor')).toBeNull()
    view.rerender(page(editor))
    expect(screen.getByTestId('instrument-editor-wave').dataset.fadeIn).toBe('0')
  })

  it('gives the focus back to what it was opened from when it shuts, unless something else has it', () => {
    const editor = tools()
    const page = (now: InstrumentEditorTools) => (
      <div data-lm-theme="graphite">
        <button type="button" data-testid="opener">Edit sounds</button>
        <button type="button" data-testid="other">Rename</button>
        <InstrumentEditorWindow enabled editor={now} />
      </div>
    )
    const shut = { ...editor, instrument: null, take: null, sound: null }
    const view = render(page(shut))
    screen.getByTestId('opener').focus()
    view.rerender(page(editor))
    // A figure of the window has the focus when it shuts, and the focus goes with the window.
    screen.getByTestId('instrument-editor-start').focus()
    view.rerender(page(shut))
    expect(document.activeElement).toBe(screen.getByTestId('opener'))
    // The focus is left where it is when it has gone somewhere else by the time the window shuts.
    view.rerender(page(editor))
    screen.getByTestId('other').focus()
    view.rerender(page(shut))
    expect(document.activeElement).toBe(screen.getByTestId('other'))
  })

  it('puts an end or a fade back with a double-click, and nudges with the arrow keys', () => {
    const edited = withEditedSounds(FELT, 'C3', { start: 100, end: 900, fadeIn: 50, fadeOut: 60 })
    const editor = tools({}, edited)
    show(editor)
    fireEvent.doubleClick(screen.getByTestId('instrument-editor-trim-start'))
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { start: 0 })
    fireEvent.doubleClick(screen.getByTestId('instrument-editor-trim-end'))
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { end: 0 })
    fireEvent.doubleClick(screen.getByTestId('instrument-editor-fade-in'))
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeIn: 0 })
    fireEvent.doubleClick(screen.getByTestId('instrument-editor-fade-out'))
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeOut: 0 })

    fireEvent.keyDown(screen.getByTestId('instrument-editor-trim-start'), { key: 'ArrowRight' })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { start: 101 })
    fireEvent.keyDown(screen.getByTestId('instrument-editor-trim-end'), { key: 'ArrowLeft', shiftKey: true })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { end: 890 })
    fireEvent.keyDown(screen.getByTestId('instrument-editor-fade-in'), { key: 'ArrowRight', shiftKey: true })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeIn: 60 })
    fireEvent.keyDown(screen.getByTestId('instrument-editor-fade-out'), { key: 'ArrowLeft' })
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', { fadeOut: 61 })
  })

  it('hears the picked sound and stops it, gives its fades to all, and resets', () => {
    const edited = withEditedSounds(FELT, 'C3', { fadeIn: 20, fadeOut: 300 })
    const editor = tools({}, edited)
    const { unmount } = show(editor)
    fireEvent.click(screen.getByTestId('instrument-editor-hear'))
    expect(editor.onHear).toHaveBeenLastCalledWith('C3')
    fireEvent.click(screen.getByTestId('instrument-editor-fades-to-all'))
    expect(editor.onEdit).toHaveBeenLastCalledWith(null, { fadeIn: 20, fadeOut: 300 })
    fireEvent.click(screen.getByTestId('instrument-editor-reset'))
    expect(editor.onEdit).toHaveBeenLastCalledWith('C3', null)
    fireEvent.click(screen.getByTestId('instrument-editor-reset-all'))
    expect(editor.onEdit).toHaveBeenLastCalledWith(null, null)
    unmount()

    const hearing = tools({ hearing: 'C3' })
    show(hearing)
    expect(screen.getByTestId('instrument-editor-hear').textContent).toBe('Stop')
    fireEvent.click(screen.getByTestId('instrument-editor-hear'))
    expect(hearing.onHear).toHaveBeenLastCalledWith(null)
    // Nothing is edited: there is nothing to put back.
    expect((screen.getByTestId('instrument-editor-reset') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('instrument-editor-reset-all') as HTMLButtonElement).disabled).toBe(true)
  })

  it('zooms the wave, and closes at Close and at a press on the dimmed page', () => {
    const editor = tools()
    show(editor)
    expect(screen.getByTestId('instrument-editor-wave').style.width).toBe('100%')
    fireEvent.click(screen.getByTestId('instrument-editor-zoom-4'))
    expect(screen.getByTestId('instrument-editor-wave').style.width).toBe('400%')
    fireEvent.click(screen.getByTestId('instrument-editor-close'))
    fireEvent.mouseDown(screen.getByTestId('instrument-editor-backdrop'))
    expect(editor.onClose).toHaveBeenCalledTimes(2)
    // A press inside the window is not one on the page behind it.
    fireEvent.mouseDown(screen.getByTestId('instrument-editor'))
    expect(editor.onClose).toHaveBeenCalledTimes(2)
  })

  it('writes seconds to a thousandth, with no trailing zeros', () => {
    expect([0, 0.5, 0.0456, 1.2004, 2].map(secondsField)).toEqual(['0', '0.5', '0.046', '1.2', '2'])
  })
})

describe('an edit in seconds', () => {
  it('is frames at the rate of the recording, and only the fields that were given', () => {
    expect(editFromSeconds({ startSec: 0.25, fadeOutSec: 0.1 }, 48000)).toEqual({ start: 12000, fadeOut: 4800 })
    expect(editFromSeconds({ endSec: 0, gainDb: 40 }, 48000)).toEqual({ end: 0, gainDb: 12 })
    expect(editFromSeconds({}, 48000)).toEqual({})
  })

  it('reads a sound back in seconds', () => {
    const edited = withEditedSounds(FELT, 'C4', { start: 500, fadeIn: 20, gainDb: 2 })
    expect(soundTimes(edited.sounds[1]!, RATE)).toEqual({ name: 'C4', madeSec: 2, startSec: 0.5, endSec: 2, fadeInSec: 0.02, fadeOutSec: 0, gainDb: 2, edited: true })
    expect(soundTimes(FELT.sounds[0]!, RATE).edited).toBe(false)
  })
})

describe('the hook behind the window', () => {
  /** An engine that records what it is asked to play. */
  function engine() {
    const played: PlanarAudio[] = []
    let ended: (() => void) | undefined
    const live = {
      playPreview: (audio: PlanarAudio, onEnded?: () => void) => {
        played.push(audio)
        ended = onEnded
      },
      stopPreview: vi.fn(),
    } as unknown as LiveEngine
    return { live, played, end: () => ended?.() }
  }

  /** The library with Felt in it, and a piece that plays `playing` (nothing, unless it is given). */
  function editor(takeAudio: (sampleId: number) => Promise<PlanarAudio | null> = async () => TAKE, playing: MadeInstrumentRef | null = null) {
    const made = new MadeLibrary(null)
    made.saveInstrument(FELT)
    const { live, played, end } = engine()
    const onHear = vi.fn()
    // What the piece says of its instrument, and every write of it: the undo steps a real piece would have.
    const piece = { playing, written: [] as { instrument: MadeInstrumentRef; label: string; author?: unknown }[], held: false }
    const namePlaying = (instrument: MadeInstrumentRef, label: string, author?: unknown) => {
      if (piece.playing === null) return false
      if (piece.held && author) throw new Error('The person is working that control.')
      piece.playing = instrument
      piece.written.push({ instrument, label, ...(author ? { author } : {}) })
      return true
    }
    const props = () => ({ instruments: made.snapshot.instruments, playing: piece.playing })
    const hook = renderHook(
      ({ instruments, playing }) => useInstrumentEditor({ engineRef: { current: live }, made, instruments, playing, playingNow: () => piece.playing, namePlaying, takeAudio, onHear }),
      { initialProps: props() },
    )
    const again = () => hook.rerender(props())
    return { made, hook, again, played, end, onHear, live, piece }
  }

  /** A piece that plays Felt as the library has it. */
  const playingFelt = () => editor(undefined, { id: 'felt', name: 'Felt' })

  it('opens an instrument on its first sound, or on the one named, and shuts', async () => {
    const { hook } = editor()
    expect(hook.result.current.instrument).toBeNull()
    await act(async () => expect(await hook.result.current.open('felt')).toBeNull())
    expect(hook.result.current.instrument?.id).toBe('felt')
    expect(hook.result.current.sound?.name).toBe('C3')
    expect(hook.result.current.take).toBe(TAKE)
    await act(async () => expect(await hook.result.current.open('felt', 'C4')).toBeNull())
    expect(hook.result.current.sound?.name).toBe('C4')
    act(() => hook.result.current.close())
    expect(hook.result.current.instrument).toBeNull()
  })

  it('says why an instrument cannot be opened, and opens nothing', async () => {
    const gone = editor(async () => null)
    await act(async () => expect(await gone.hook.result.current.open('felt')).toMatch(/recording that holds the sounds of “Felt” is not in this browser/))
    expect(gone.hook.result.current.instrument).toBeNull()
    const { hook } = editor()
    await act(async () => expect(await hook.result.current.open('nothing')).toBe('That instrument is not in the library.'))
    await act(async () => expect(await hook.result.current.open('felt', 'D9')).toMatch(/has no sound called “D9”: it has “C3”, “C4”/))
    expect(hook.result.current.instrument).toBeNull()
  })

  it('keeps an edit in the library as it is made, and shows it', async () => {
    const { made, hook, again } = editor()
    await act(async () => void (await hook.result.current.open('felt')))
    act(() => expect(hook.result.current.edit('C3', { start: 100, fadeOut: 200 })).toBe(true))
    again()
    expect(soundEdit(made.instrument('felt')!.sounds[0]!)).toMatchObject({ start: 100, end: 1000, fadeOut: 200 })
    expect(hook.result.current.sound?.edit).toEqual({ start: 100, fadeOut: 200 })
    expect(made.instrument('felt')!.editedAt).toBeGreaterThan(0)
    // Every sound at once, and back as made.
    act(() => void hook.result.current.edit(null, { fadeIn: 10 }))
    expect(made.instrument('felt')!.sounds.map((sound) => sound.edit?.fadeIn)).toEqual([10, 10])
    act(() => void hook.result.current.edit(null, null))
    expect(made.instrument('felt')!.sounds.some((sound) => sound.edit)).toBe(false)
  })

  it('hears a sound as it is edited: cut, faded and at its level, and says when it ends', async () => {
    const { hook, again, played, end, onHear } = editor()
    await act(async () => void (await hook.result.current.open('felt')))
    act(() => void hook.result.current.edit('C3', { start: 500, fadeIn: 100, gainDb: -6 }))
    again()
    act(() => expect(hook.result.current.hear('C3')).toBeNull())
    expect(onHear).toHaveBeenCalledTimes(1)
    expect(hook.result.current.hearing).toBe('C3')
    const [audio] = played
    expect(audio!.channels[0]!.length).toBe(500)
    expect(audio!.channels[0]![0]).toBe(0)
    expect(audio!.channels[0]![499]).toBeCloseTo(0.5 * 10 ** (-6 / 20), 5)
    act(() => end())
    expect(hook.result.current.hearing).toBeNull()
  })

  it('shuts when the open instrument is deleted from under it', async () => {
    const { made, hook, again } = editor()
    await act(async () => void (await hook.result.current.open('felt')))
    act(() => void made.removeInstrument('felt'))
    again()
    expect(hook.result.current.instrument).toBeNull()
  })

  it('edits in seconds with the window shut, as a tool does, and reads the sounds back', async () => {
    const { made, hook } = editor()
    let outcome = await hook.result.current.editInSeconds('felt', 'C4', { startSec: 0.5, fadeOutSec: 0.25 })
    expect(outcome.refused).toBeUndefined()
    expect(made.instrument('felt')!.sounds[1]!.edit).toEqual({ start: 500, fadeOut: 250 })
    outcome = await hook.result.current.sounds('felt')
    expect(outcome).toMatchObject({ sampleRate: RATE })
    expect((await hook.result.current.editInSeconds('felt', 'D9', { startSec: 1 })).refused).toMatch(/has no sound called “D9”/)
    expect((await hook.result.current.editInSeconds('nothing', null, null)).refused).toBe('That instrument is not in the library.')
    await hook.result.current.editInSeconds('felt', null, null)
    expect(made.instrument('felt')!.sounds.some((sound) => sound.edit)).toBe(false)
  })

  it('keeps an edit in the piece that plays the instrument: the library\'s is left as it is', async () => {
    const { made, hook, again, piece } = playingFelt()
    await act(async () => void (await hook.result.current.open('felt')))
    expect(hook.result.current).toMatchObject({ where: 'piece', own: false, differs: 0 })
    act(() => expect(hook.result.current.edit('C3', { start: 100, fadeOut: 200 })).toBe(true))
    again()
    // One write of the piece, which is one undo step, and nothing in the library.
    expect(piece.written).toEqual([{ instrument: { id: 'felt', name: 'Felt', edits: [{ sound: 'C3', start: 100, fadeOut: 200 }] }, label: 'Edit “C3” of Felt' }])
    expect(made.instrument('felt')).toEqual(FELT)
    expect(hook.result.current).toMatchObject({ where: 'piece', own: true, differs: 1 })
    expect(hook.result.current.sound?.edit).toEqual({ start: 100, fadeOut: 200 })
    // A later edit is laid over the piece's own, every sound at once too.
    act(() => void hook.result.current.edit(null, { fadeIn: 10 }))
    again()
    expect(piece.playing?.edits).toEqual([
      { sound: 'C3', start: 100, fadeIn: 10, fadeOut: 200 },
      { sound: 'C4', fadeIn: 10 },
    ])
    expect(hook.result.current.differs).toBe(2)
    // An edit that changes nothing writes nothing.
    act(() => void hook.result.current.edit('C4', { fadeIn: 10 }))
    expect(piece.written).toHaveLength(2)
    // Reset all puts the piece's sounds back as made: it still keeps its own, and they are the library's again.
    act(() => void hook.result.current.edit(null, null))
    again()
    expect(piece.playing).toEqual({ id: 'felt', name: 'Felt', edits: [] })
    expect(piece.written[2]!.label).toBe('Reset the sounds of Felt')
    expect(hook.result.current).toMatchObject({ where: 'piece', own: true, differs: 0 })
    expect(made.instrument('felt')).toEqual(FELT)
  })

  it('hears a sound as the piece has it', async () => {
    const { hook, again, played } = playingFelt()
    await act(async () => void (await hook.result.current.open('felt')))
    act(() => void hook.result.current.edit('C3', { start: 500 }))
    again()
    act(() => expect(hook.result.current.hear('C3')).toBeNull())
    expect(played[0]!.channels[0]!.length).toBe(500)
    // The library's is whole, and is heard so when it is asked for.
    await act(async () => expect(await hook.result.current.hearSound('felt', 'C3', 'library')).toBeNull())
    expect(played[1]!.channels[0]!.length).toBe(1000)
  })

  it('saves the piece\'s edits to the instrument when asked: the library\'s then plays so, and the piece keeps its own', async () => {
    const { made, hook, again, piece } = playingFelt()
    await act(async () => void (await hook.result.current.open('felt')))
    // With no edits of its own there is nothing to save, and it is said.
    act(() => expect(hook.result.current.save()).toBe(false))
    expect(hook.result.current.note).toBe('This piece keeps no edits of its own for “Felt”: it plays it as the library has it.')
    act(() => void hook.result.current.edit('C4', { end: 1500, gainDb: -3 }))
    again()
    expect(hook.result.current.note).toBeNull()
    act(() => expect(hook.result.current.save()).toBe(true))
    again()
    expect(made.instrument('felt')!.sounds[1]!.edit).toEqual({ end: 1500, gainDb: -3 })
    expect(made.instrument('felt')!.editedAt).toBeGreaterThan(0)
    // Nothing of the piece was written for the save: no undo step, and its edits stay its own.
    expect(piece.written).toHaveLength(1)
    expect(piece.playing?.edits).toEqual([{ sound: 'C4', end: 1500, gainDb: -3 }])
    expect(hook.result.current).toMatchObject({ where: 'piece', own: true, differs: 0 })
  })

  it('saves the piece\'s edits as a new instrument: the piece plays that one, and the window goes with it', async () => {
    const { made, hook, again, piece } = playingFelt()
    await act(async () => void (await hook.result.current.open('felt', 'C4')))
    act(() => void hook.result.current.edit('C4', { start: 250 }))
    again()
    act(() => expect(hook.result.current.saveNew('  Felt, short ')).toBe(true))
    again()
    const fresh = made.snapshot.instruments.find((one) => one.name === 'Felt, short')!
    expect(fresh).toMatchObject({ take: FELT.take, zones: FELT.zones, from: 'played' })
    expect(fresh.id).not.toBe('felt')
    expect(fresh.sounds[1]!.edit).toEqual({ start: 250 })
    expect(fresh.editedAt).toBe(fresh.createdAt)
    expect(made.instrument('felt')).toEqual(FELT)
    expect(piece.playing).toEqual({ id: fresh.id, name: 'Felt, short' })
    expect(piece.written[1]!.label).toBe('Play Felt, short')
    expect(hook.result.current.instrument?.id).toBe(fresh.id)
    expect(hook.result.current.sound?.name).toBe('C4')
    expect(hook.result.current).toMatchObject({ where: 'piece', own: false, differs: 0 })
    // A name that is taken is given a number.
    act(() => void hook.result.current.saveNew('Felt'))
    expect(made.snapshot.instruments.map((one) => one.name)).toEqual(['Felt', 'Felt, short', 'Felt 2'])
  })

  it('goes with the piece when Save as new is undone and done again, so the next edit is still the piece\'s', async () => {
    const { made, hook, again, piece } = playingFelt()
    await act(async () => void (await hook.result.current.open('felt', 'C4')))
    act(() => void hook.result.current.edit('C4', { start: 250 }))
    again()
    const before = piece.playing
    act(() => void hook.result.current.saveNew('Felt, short'))
    again()
    const fresh = made.snapshot.instruments.find((one) => one.name === 'Felt, short')!
    const after = piece.playing
    expect(hook.result.current.instrument?.id).toBe(fresh.id)
    // Undo: the piece plays Felt with its own edit again, and the window is on Felt, in the piece.
    piece.playing = before
    again()
    expect(hook.result.current.instrument?.id).toBe('felt')
    expect(hook.result.current.sound?.name).toBe('C4')
    expect(hook.result.current).toMatchObject({ where: 'piece', own: true, differs: 1 })
    act(() => void hook.result.current.edit('C4', { fadeIn: 50 }))
    again()
    expect(piece.playing?.edits).toEqual([{ sound: 'C4', start: 250, fadeIn: 50 }])
    expect(made.instrument(fresh.id)!.sounds[1]!.edit).toEqual({ start: 250 })
    expect(made.instrument('felt')).toEqual(FELT)
    // Redo: it plays the new one again, and the window is on that.
    piece.playing = after
    again()
    expect(hook.result.current.instrument?.id).toBe(fresh.id)
    expect(hook.result.current).toMatchObject({ where: 'piece', own: false, differs: 0 })
  })

  it('stays on its instrument when the piece comes to play one on another recording: the edits are the library\'s then', async () => {
    const { made, hook, again, piece } = playingFelt()
    made.saveInstrument({ ...FELT, id: 'glass', name: 'Glass', take: FELT.take + 1 })
    await act(async () => void (await hook.result.current.open('felt')))
    piece.playing = { id: 'glass', name: 'Glass' }
    again()
    expect(hook.result.current.instrument?.id).toBe('felt')
    expect(hook.result.current).toMatchObject({ where: 'library', own: false, differs: 0 })
  })

  it('reverts the piece to the instrument as the library has it', async () => {
    const { made, hook, again, piece } = playingFelt()
    await act(async () => void (await hook.result.current.open('felt')))
    act(() => void hook.result.current.edit('C3', { fadeIn: 50 }))
    again()
    act(() => expect(hook.result.current.revert()).toBe(true))
    again()
    expect(piece.playing).toEqual({ id: 'felt', name: 'Felt' })
    expect(piece.written[1]!.label).toBe('Play Felt as the library has it')
    expect(hook.result.current).toMatchObject({ where: 'piece', own: false, differs: 0 })
    expect(hook.result.current.sound?.edit).toBeUndefined()
    expect(made.instrument('felt')).toEqual(FELT)
    // With none of its own there is nothing to let go of: nothing is written, and it is said.
    act(() => expect(hook.result.current.revert()).toBe(false))
    expect(piece.written).toHaveLength(2)
    expect(hook.result.current.note).toBe('This piece keeps no edits of its own for “Felt”: it plays it as the library has it.')
    expect(hook.result.current.revertSounds('felt').refused).toBe('This piece keeps no edits of its own for “Felt”: it plays it as the library has it.')
  })

  it('edits the piece\'s or the library\'s as a tool asks, in the tool\'s name, and says when it is held off', async () => {
    const { made, hook, piece } = playingFelt()
    const agent = { kind: 'agent' } as never
    // Left to itself it is the piece's, since the piece plays it.
    let outcome = await hook.result.current.editInSeconds('felt', 'C4', { startSec: 0.5 }, undefined, agent)
    expect(outcome).toMatchObject({ where: 'piece', playing: true, own: true, differs: 1, sampleRate: RATE })
    expect(piece.written[0]).toMatchObject({ label: 'Edit “C4” of Felt', author: agent })
    expect(made.instrument('felt')).toEqual(FELT)
    // Two edits one after the other, before the page has drawn: the second is laid over the first.
    await hook.result.current.editInSeconds('felt', 'C4', { fadeOutSec: 0.1 }, undefined, agent)
    expect(piece.playing?.edits).toEqual([{ sound: 'C4', start: 500, fadeOut: 100 }])
    // The library's when it is asked for; the piece's own stay.
    outcome = await hook.result.current.editInSeconds('felt', 'C3', { gainDb: 6 }, 'library', agent)
    expect(outcome).toMatchObject({ where: 'library', playing: true, own: true, differs: 2 })
    expect(made.instrument('felt')!.sounds[0]!.edit).toEqual({ gainDb: 6 })
    expect(piece.written).toHaveLength(2)
    expect((await hook.result.current.sounds('felt')).refused).toBeUndefined()
    expect(await hook.result.current.sounds('felt', 'library')).toMatchObject({ where: 'library' })
    // Held off by a person at the control: nothing is written, nothing is left in the library, and why is said.
    piece.held = true
    expect((await hook.result.current.editInSeconds('felt', 'C3', { startSec: 0.1 }, 'piece', agent)).refused).toBe('The person is working that control.')
    expect(hook.result.current.saveAsNew('felt', 'Glass', agent).refused).toBe('The person is working that control.')
    expect(hook.result.current.revertSounds('felt', agent).refused).toBe('The person is working that control.')
    expect(made.snapshot.instruments).toHaveLength(1)
    expect(piece.written).toHaveLength(2)
  })

  it('refuses the piece\'s for an instrument the piece does not play', async () => {
    const { made, hook } = editor()
    const refused = 'This piece does not play “Felt”, so it keeps no edits of its own for it. Load it onto the keys first, or edit the instrument in the library.'
    expect((await hook.result.current.editInSeconds('felt', 'C3', { startSec: 0.1 }, 'piece')).refused).toBe(refused)
    expect((await hook.result.current.sounds('felt', 'piece')).refused).toBe(refused)
    expect(hook.result.current.saveToInstrument('felt').refused).toBe(refused)
    expect(hook.result.current.saveAsNew('felt').refused).toBe(refused)
    expect(hook.result.current.revertSounds('felt').refused).toBe(refused)
    expect(made.snapshot.instruments).toEqual([FELT])
    // And an instrument it does not play is edited in the library, as it always was.
    expect(await hook.result.current.editInSeconds('felt', 'C3', { startSec: 0.1 })).toMatchObject({ where: 'library', playing: false, own: false, differs: 0 })
  })

  it('hears a sound by name with the window shut', async () => {
    const { hook, played } = editor()
    await act(async () => expect(await hook.result.current.hearSound('felt', 'C4')).toBeNull())
    expect(played[0]!.channels[0]!.length).toBe(2000)
    await act(async () => expect(await hook.result.current.hearSound('felt', 'D9')).toMatch(/has no sound called “D9”/))
  })

  it('stops a sound heard with the window shut when the instrument is edited: what sounds on is never the sound as it was', async () => {
    const { hook, live, end } = editor()
    await act(async () => void (await hook.result.current.hearSound('felt', 'C4')))
    expect(live.stopPreview).not.toHaveBeenCalled()
    await act(async () => void (await hook.result.current.editInSeconds('felt', 'C4', { startSec: 0.5 })))
    expect(live.stopPreview).toHaveBeenCalledTimes(1)
    // Once a sound has ended by itself there is nothing left to stop.
    await act(async () => void (await hook.result.current.hearSound('felt', 'C4')))
    act(() => end())
    await act(async () => void (await hook.result.current.editInSeconds('felt', 'C4', { startSec: 0 })))
    expect(live.stopPreview).toHaveBeenCalledTimes(1)
  })
})
