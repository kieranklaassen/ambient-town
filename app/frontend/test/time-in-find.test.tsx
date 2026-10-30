// @vitest-environment jsdom
//
// A piece's time, set in Find: whether it is read by time or by BPM, its time
// signature and the field's grid. The signature and the grid are typed after
// their names ("signature 3/4", "grid 1/16"), as the tempo is; the rows that
// read what is typed are in `pages/live/use-palette-commands.ts`. What Find
// itself does with a row is in command-palette.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { GRID_STEPS, type FieldGrid } from '@/audio/tempo'
import CommandPalette from '@/pages/live/command-palette'
import { palettePlaces, searchPalette, type PaletteCommand } from '@/pages/live/palette'
import {
  GRID_TYPED,
  SIGNATURE_TYPED,
  gridAnswer,
  signatureAnswer,
  typedGrid,
  typedSignature,
  usePaletteCommands,
  type PaletteActions,
  type PaletteTime,
} from '@/pages/live/use-palette-commands'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  document.body.replaceChildren()
})

const QUARTERS: FieldGrid = { step: '1/4', triplet: false, snap: true }
/** A piece as every piece starts, read by time; and one read by BPM, in four four on a grid of quarter notes. */
const BY_TIME: PaletteTime = { by: 'time', signature: { beats: 4, unit: 4 }, grid: QUARTERS }
const BY_BPM: PaletteTime = { by: 'bpm', signature: { beats: 4, unit: 4 }, grid: QUARTERS }

function actions(over: Partial<PaletteActions> = {}): PaletteActions {
  const nothing = vi.fn()
  return {
    onShortcut: nothing,
    onScheme: nothing,
    onVibe: nothing,
    onAge: nothing,
    onRealign: nothing,
    onBrushRows: nothing,
    onReseed: nothing,
    onExportPanel: nothing,
    onUploadPanel: nothing,
    onPublishPanel: nothing,
    onAgent: nothing,
    onStopAgent: nothing,
    onFocus: nothing,
    onDeal: nothing,
    onScatter: nothing,
    onNewInHand: nothing,
    onStrokeChords: nothing,
    onStrokeWay: nothing,
    onStrokeStay: nothing,
    soundInHand: null,
    onSoundWindow: nothing,
    onStripView: nothing,
    bpm: 120,
    onTempo: vi.fn(),
    time: BY_TIME,
    onTimeBase: vi.fn(),
    onSignature: vi.fn(),
    onGrid: vi.fn(),
    click: false,
    onClick: vi.fn(),
    loopEnabled: true,
    strokeSelected: false,
    oneStrokeSelected: false,
    agentBusy: false,
    ...over,
  }
}

/** Find as the page has it: every command and every row of the matrix. */
function find(page: PaletteActions = actions()) {
  const onClose = vi.fn()
  function Page() {
    return <CommandPalette open onClose={onClose} commands={usePaletteCommands(page)} places={palettePlaces()} />
  }
  const view = render(<Page />)
  return { ...view, onClose, page }
}

const field = () => screen.getByTestId<HTMLInputElement>('command-palette-input')
const rows = () => screen.queryAllByTestId('command-palette-row')
const lit = () => rows().filter((row) => row.getAttribute('aria-selected') === 'true')
const type = (text: string) => fireEvent.change(field(), { target: { value: text } })
const press = (key: string) => fireEvent.keyDown(field(), { key })
const titleOf = (row: HTMLElement) => row.querySelector('.al-palette__t')?.textContent

describe('the way a piece is read, set in Find', () => {
  const byId = (list: readonly PaletteCommand[], id: string) => list.find((entry) => entry.id === id)!

  it('has a row for each way, and each asks for its own', () => {
    const page = actions()
    const { result } = renderHook(() => usePaletteCommands(page))
    expect(byId(result.current, 'time.time')).toMatchObject({ title: 'Time based: read the piece in seconds', group: 'Piece' })
    expect(byId(result.current, 'time.bpm')).toMatchObject({
      title: 'BPM based: read the piece in bars and beats, on a grid',
      group: 'Piece',
    })
    byId(result.current, 'time.bpm').run()
    expect(page.onTimeBase).toHaveBeenLastCalledWith('bpm')
    byId(result.current, 'time.time').run()
    expect(page.onTimeBase).toHaveBeenLastCalledWith('time')
    expect(page.onTimeBase).toHaveBeenCalledTimes(2)
    // Neither is dimmed, whichever way the piece is read now.
    expect(byId(result.current, 'time.time').disabled).toBeUndefined()
    expect(byId(result.current, 'time.bpm').disabled).toBeUndefined()
  })

  it('is found by what each way is called, the one that was named first', () => {
    const { result } = renderHook(() => usePaletteCommands(actions()))
    const found = (typed: string) =>
      searchPalette(typed, result.current, []).map((entry) => (entry.kind === 'command' ? entry.command.id : entry.kind))
    expect(found('time based')).toEqual(['time.time', 'time.bpm'])
    expect(found('bpm based')).toEqual(['time.bpm', 'time.time'])
    expect(found('seconds')).toEqual(['time.time'])
    expect(found('bars and beats')).toEqual(['time.bpm'])
  })

  it('switches the piece to BPM on Enter for "bpm based"', () => {
    const { onClose, page, container } = find()
    type('bpm based')
    expect(lit().map(titleOf)).toEqual(['BPM based: read the piece in bars and beats, on a grid'])
    expect(undescribedControls(container)).toEqual([])
    press('Enter')
    expect(page.onTimeBase).toHaveBeenCalledTimes(1)
    expect(page.onTimeBase).toHaveBeenCalledWith('bpm')
    expect(onClose).toHaveBeenCalledTimes(1)
  })

  it('says the signature and the grid on their rows, and says them again when they change', () => {
    const { result, rerender } = renderHook((page: PaletteActions) => usePaletteCommands(page), { initialProps: actions() })
    expect(byId(result.current, 'signature.set')).toMatchObject({ title: 'Time signature: 4/4', fill: SIGNATURE_TYPED })
    // Read by time the field has no grid: its row says so, and writes nothing in the field.
    expect(byId(result.current, 'grid.set')).toMatchObject({ title: 'Grid: the piece is read by time, and has none', disabled: true })
    expect(byId(result.current, 'grid.set').fill).toBeUndefined()
    rerender(actions({ time: { by: 'bpm', signature: { beats: 7, unit: 8 }, grid: { step: '2 bars', triplet: true, snap: true } } }))
    expect(byId(result.current, 'signature.set').title).toBe('Time signature: 7/8')
    expect(byId(result.current, 'grid.set')).toMatchObject({ title: 'Grid: 2 bars', fill: GRID_TYPED, disabled: false })
  })
})

describe('the time signature, set in Find', () => {
  it('reads a signature typed in any of the ways one says it', () => {
    expect(typedSignature('signature 3/4')).toEqual({ beats: 3, unit: 4 })
    expect(typedSignature('time signature 6/8')).toEqual({ beats: 6, unit: 8 })
    expect(typedSignature('3/4 time')).toEqual({ beats: 3, unit: 4 })
    expect(typedSignature('7/8')).toEqual({ beats: 7, unit: 8 })
    expect(typedSignature('  Signature   12 / 8 ')).toEqual({ beats: 12, unit: 8 })
    expect(typedSignature('signature to 5/4')).toEqual({ beats: 5, unit: 4 })
    expect(typedSignature('signature=2/2')).toEqual({ beats: 2, unit: 2 })
    expect(typedSignature('meter 9/8')).toEqual({ beats: 9, unit: 8 })
    expect(typedSignature('metre 11/16')).toEqual({ beats: 11, unit: 16 })
    expect(typedSignature('5/4 signature')).toEqual({ beats: 5, unit: 4 })
    for (const text of ['signature', 'time signature', 'Meter', ' metre ']) expect(typedSignature(text), text).toBe('bare')
  })

  it('reads a fraction the piece cannot be in as none, and anything that is no fraction as nothing of its own', () => {
    // A third is no note, nought beats are no bar, and a bar is sixteen quarter notes at most.
    for (const text of ['signature 5/3', '5/3', 'signature 0/4', '33/8', '32/2', '1/8', '100/4', '3/400']) {
      expect(typedSignature(text), text).toBe('none')
    }
    for (const text of ['tempo 96', '3/4 cup', 'signature x', 'signature 3', 'signature 3 4', '3', 'grid 1/4', 'signatures', '']) {
      expect(typedSignature(text), text).toBeNull()
    }
  })

  it('answers the name alone with the signature now and how to set it', () => {
    const set = vi.fn()
    const answer = signatureAnswer('signature', { ...BY_BPM, signature: { beats: 6, unit: 8 } }, set)!
    expect(answer).toMatchObject({ title: 'Time signature: 6/8. Type one after it, as 3/4 or 6/8, to set it', fill: SIGNATURE_TYPED })
    expect(answer.disabled).toBeUndefined()
    answer.run()
    expect(set).not.toHaveBeenCalled()
    expect(SIGNATURE_TYPED).toBe('signature ')
  })

  it('answers a signature with a row that sets it', () => {
    const set = vi.fn()
    const answer = signatureAnswer('signature 3/4', BY_BPM, set)!
    expect(answer.title).toBe('Set the time signature to 3/4')
    expect(answer.disabled).toBeUndefined()
    answer.run()
    expect(set).toHaveBeenCalledTimes(1)
    expect(set).toHaveBeenCalledWith({ beats: 3, unit: 4 })
    // One the list of the page does not offer is set here.
    signatureAnswer('11/8', BY_BPM, set)!.run()
    expect(set).toHaveBeenLastCalledWith({ beats: 11, unit: 8 })
  })

  it('says of a piece read by time that the signature will have it read in bars too', () => {
    const set = vi.fn()
    const answer = signatureAnswer('signature 3/4', BY_TIME, set)!
    expect(answer.title).toBe('Set the time signature to 3/4, and read the piece in bars')
    answer.run()
    expect(set).toHaveBeenCalledWith({ beats: 3, unit: 4 })
    // The signature it has underneath is a change all the same: it is not read in bars yet.
    const same = signatureAnswer('4/4', BY_TIME, set)!
    expect(same.title).toBe('Set the time signature to 4/4, and read the piece in bars')
    expect(same.disabled).toBeUndefined()
    same.run()
    expect(set).toHaveBeenLastCalledWith({ beats: 4, unit: 4 })
  })

  it('leaves alone the signature a piece read by BPM already has, and a fraction that is none', () => {
    const set = vi.fn()
    const same = signatureAnswer('signature 4/4', BY_BPM, set)!
    expect(same).toMatchObject({ title: 'The time signature is 4/4 already', disabled: true })
    same.run()
    const none = signatureAnswer('signature 5/3', BY_BPM, set)!
    expect(none).toMatchObject({
      title: 'A time signature is 1 to 32 beats of a half, quarter, eighth or sixteenth note, and a bar of 1 to 16 quarter notes',
      disabled: true,
    })
    none.run()
    expect(set).not.toHaveBeenCalled()
    expect(signatureAnswer('tempo 96', BY_BPM, set)).toBeNull()
    expect(signatureAnswer('3/4 cup', BY_BPM, set)).toBeNull()
  })

  it('shows the signature and how to set it for "signature", and Enter writes its name in the field', () => {
    const { onClose, page, container } = find()
    type('signature')
    expect(lit().map(titleOf)).toEqual(['Time signature: 4/4. Type one after it, as 3/4 or 6/8, to set it'])
    expect(undescribedControls(container)).toEqual([])
    press('Enter')
    expect(field().value).toBe(SIGNATURE_TYPED)
    expect(onClose).not.toHaveBeenCalled()
    expect(page.onSignature).not.toHaveBeenCalled()
  })

  it.each(['signature 3/4', 'time signature 3/4', '3/4 time', '3/4'])('sets the signature on Enter for "%s"', (typed) => {
    const { onClose, page } = find()
    type(typed)
    expect(lit().map(titleOf)).toEqual(['Set the time signature to 3/4, and read the piece in bars'])
    expect(lit()[0].getAttribute('aria-disabled')).toBeNull()
    press('Enter')
    expect(page.onSignature).toHaveBeenCalledTimes(1)
    expect(page.onSignature).toHaveBeenCalledWith({ beats: 3, unit: 4 })
    // The signature is the row's to hand on: how the piece is read goes with it, and is not asked for apart.
    expect(page.onTimeBase).not.toHaveBeenCalled()
    expect(onClose).toHaveBeenCalledTimes(1)
  })

  it('says what a signature may be for one that is none, and Enter leaves the piece alone', () => {
    const { onClose, page } = find(actions({ time: BY_BPM }))
    type('signature 5/3')
    expect(lit().map(titleOf)).toEqual([
      'A time signature is 1 to 32 beats of a half, quarter, eighth or sixteenth note, and a bar of 1 to 16 quarter notes',
    ])
    expect(lit()[0].getAttribute('aria-disabled')).toBe('true')
    press('Enter')
    expect(page.onSignature).not.toHaveBeenCalled()
    expect(onClose).not.toHaveBeenCalled()
  })

  it('is found by the other words for it', () => {
    find()
    for (const word of ['meter', 'waltz']) {
      type(word)
      expect(lit().map(titleOf), word).toHaveLength(1)
      expect(titleOf(lit()[0]), word).toMatch(/^Time signature: 4\/4/)
    }
  })
})

describe('the grid, set in Find', () => {
  it('reads a step typed after its name, with a "t" or "triplets" for triplets', () => {
    expect(typedGrid('grid 1/16')).toEqual({ step: '1/16', triplet: false })
    expect(typedGrid('grid 2 bars')).toEqual({ step: '2 bars', triplet: false })
    expect(typedGrid('grid bar')).toEqual({ step: '1 bar', triplet: false })
    expect(typedGrid('grid 1 bar')).toEqual({ step: '1 bar', triplet: false })
    expect(typedGrid('grid 8bars')).toEqual({ step: '8 bars', triplet: false })
    expect(typedGrid('grid 1/8t')).toEqual({ step: '1/8', triplet: true })
    expect(typedGrid('grid 1/8 triplets')).toEqual({ step: '1/8', triplet: true })
    expect(typedGrid('  Grid   1/8 T ')).toEqual({ step: '1/8', triplet: true })
    expect(typedGrid('grid to 1/32')).toEqual({ step: '1/32', triplet: false })
    // The snap is another name for it.
    expect(typedGrid('snap 1/4')).toEqual({ step: '1/4', triplet: false })
    // Every step of the grid is one that can be typed.
    for (const step of GRID_STEPS) expect(typedGrid(`grid ${step}`), step).toEqual({ step, triplet: false })
  })

  it('reads the snap and the triplets switched on their own', () => {
    expect(typedGrid('grid off')).toEqual({ snap: false })
    expect(typedGrid('grid free')).toEqual({ snap: false })
    expect(typedGrid('snap off')).toEqual({ snap: false })
    expect(typedGrid('grid on')).toEqual({ snap: true })
    expect(typedGrid('snap on')).toEqual({ snap: true })
    expect(typedGrid('grid triplets')).toEqual({ triplet: true })
    expect(typedGrid('grid triplet')).toEqual({ triplet: true })
    expect(typedGrid('grid straight')).toEqual({ triplet: false })
  })

  it('reads the name alone as bare, a step the grid has not as none, and anything else as nothing of its own', () => {
    for (const text of ['grid', ' Grid ', 'snap']) expect(typedGrid(text), text).toBe('bare')
    for (const text of ['grid 1/3', 'grid 1/64', 'grid 3 bars', 'grid 16 bars', 'grid bars', 'grid fine', 'grid 1/8 x']) {
      expect(typedGrid(text), text).toBe('none')
    }
    for (const text of ['griddle', 'grids', '1/16', 'signature 3/4', 'tempo 96', '']) expect(typedGrid(text), text).toBeNull()
  })

  it('says of a piece read by time that it has no grid, whatever is typed of one, and sets nothing', () => {
    const set = vi.fn()
    for (const text of ['grid', 'grid 1/16', 'grid off', 'grid triplets', 'grid 1/3']) {
      const answer = gridAnswer(text, BY_TIME, set)!
      expect(answer, text).toMatchObject({
        title: 'The field has a grid once the piece is read by BPM: "bpm based" switches it',
        disabled: true,
      })
      expect(answer.fill, text).toBeUndefined()
      answer.run()
    }
    expect(set).not.toHaveBeenCalled()
    // What is no grid at all is still no row of the grid's.
    expect(gridAnswer('griddle', BY_TIME, set)).toBeNull()
  })

  it('answers the name alone with the grid now and how to set it', () => {
    const set = vi.fn()
    expect(gridAnswer('grid', BY_BPM, set)).toMatchObject({
      title: 'Grid: 1/4. Type a step after it, as 1/16 or 2 bars, or off, to set it',
      fill: GRID_TYPED,
    })
    const loose = gridAnswer('grid', { ...BY_BPM, grid: { step: '1/8', triplet: true, snap: false } }, set)!
    expect(loose.title).toBe('Grid: 1/8T, snap off. Type a step after it, as 1/16 or 2 bars, or off, to set it')
    loose.run()
    expect(set).not.toHaveBeenCalled()
    expect(GRID_TYPED).toBe('grid ')
  })

  it('sets a step typed, with the snap as it was and the triplets as typed', () => {
    const set = vi.fn()
    const time: PaletteTime = { ...BY_BPM, grid: { step: '1/4', triplet: true, snap: false } }
    const plain = gridAnswer('grid 1/16', time, set)!
    expect(plain.title).toBe('Set the grid to 1/16')
    expect(plain.disabled).toBeUndefined()
    plain.run()
    // A step typed with no "t" is a straight one.
    expect(set).toHaveBeenLastCalledWith({ step: '1/16', triplet: false, snap: false })
    const triplets = gridAnswer('grid 1/8t', BY_BPM, set)!
    expect(triplets.title).toBe('Set the grid to 1/8T')
    triplets.run()
    expect(set).toHaveBeenLastCalledWith({ step: '1/8', triplet: true, snap: true })
    const bars = gridAnswer('grid 2 bars', BY_BPM, set)!
    expect(bars.title).toBe('Set the grid to 2 bars')
    bars.run()
    expect(set).toHaveBeenLastCalledWith({ step: '2 bars', triplet: false, snap: true })
    expect(set).toHaveBeenCalledTimes(3)
  })

  it('switches the snap or the triplets and leaves the rest of the grid', () => {
    const set = vi.fn()
    const time: PaletteTime = { ...BY_BPM, grid: { step: '1/16', triplet: false, snap: true } }
    const off = gridAnswer('grid off', time, set)!
    expect(off.title).toBe('Switch the snap off')
    off.run()
    expect(set).toHaveBeenLastCalledWith({ step: '1/16', triplet: false, snap: false })
    const on = gridAnswer('grid on', { ...time, grid: { ...time.grid, snap: false } }, set)!
    expect(on.title).toBe('Switch the snap on')
    on.run()
    expect(set).toHaveBeenLastCalledWith({ step: '1/16', triplet: false, snap: true })
    const triplets = gridAnswer('grid triplets', time, set)!
    expect(triplets.title).toBe("Switch the grid's triplets on")
    triplets.run()
    expect(set).toHaveBeenLastCalledWith({ step: '1/16', triplet: true, snap: true })
    const straight = gridAnswer('grid straight', { ...time, grid: { ...time.grid, triplet: true } }, set)!
    expect(straight.title).toBe("Switch the grid's triplets off")
    straight.run()
    expect(set).toHaveBeenLastCalledWith({ step: '1/16', triplet: false, snap: true })
  })

  it('names the steps there are for one that is none, and sets nothing', () => {
    const set = vi.fn()
    const none = gridAnswer('grid 1/3', BY_BPM, set)!
    expect(none).toMatchObject({
      title: 'The grid\'s steps are 8 bars, 4 bars, 2 bars, 1 bar, 1/2, 1/4, 1/8, 1/16, 1/32, each with "t" after it for triplets',
      disabled: true,
    })
    none.run()
    expect(set).not.toHaveBeenCalled()
  })

  it('sets the grid on Enter for "grid 1/16" in a piece read by BPM', () => {
    const { onClose, page } = find(actions({ time: { ...BY_BPM, grid: { step: '1/4', triplet: false, snap: false } } }))
    type('grid 1/16')
    expect(lit().map(titleOf)).toEqual(['Set the grid to 1/16'])
    expect(lit()[0].getAttribute('aria-disabled')).toBeNull()
    press('Enter')
    expect(page.onGrid).toHaveBeenCalledTimes(1)
    expect(page.onGrid).toHaveBeenCalledWith({ step: '1/16', triplet: false, snap: false })
    expect(onClose).toHaveBeenCalledTimes(1)
  })

  it('shows the grid and how to set it for "grid" in a piece read by BPM, and Enter writes its name in the field', () => {
    const { onClose, page } = find(actions({ time: BY_BPM }))
    type('grid')
    expect(lit().map(titleOf)).toEqual(['Grid: 1/4. Type a step after it, as 1/16 or 2 bars, or off, to set it'])
    press('Enter')
    expect(field().value).toBe(GRID_TYPED)
    expect(onClose).not.toHaveBeenCalled()
    expect(page.onGrid).not.toHaveBeenCalled()
  })

  it('says why there is no grid to set in a piece read by time, and Enter leaves it alone', () => {
    const { onClose, page, container } = find()
    type('grid 1/16')
    expect(lit().map(titleOf)).toEqual(['The field has a grid once the piece is read by BPM: "bpm based" switches it'])
    expect(lit()[0].getAttribute('aria-disabled')).toBe('true')
    expect(undescribedControls(container)).toEqual([])
    press('Enter')
    expect(page.onGrid).not.toHaveBeenCalled()
    expect(onClose).not.toHaveBeenCalled()
  })
})
