// @vitest-environment jsdom

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { REALIGN_CHOICES, REALIGN_LABELS } from '@/audio/realign'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import { LOOP_WHOLE_HOW } from '@/pages/live/loop-selection'
import RealignField, { laneLengthLabel, meetsTitle, realignInfo, realignLine, realignTitle } from '@/pages/live/realign-field'
import Transport from '@/pages/live/transport'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

function renderBar(props: Partial<Parameters<typeof RealignField>[0]> = {}) {
  const onChange = vi.fn()
  render(<RealignField realign="off" onChange={onChange} loopEnabled playhead={createPlayheadStore()} meetsEverySec={32} {...props} />)
  return onChange
}

describe('Repeats on the bar above the ruler', () => {
  const cell = () => screen.getByTestId<HTMLButtonElement>('realign')
  const rows = () => screen.getAllByRole('radio')

  it('says what is picked, and opens as a list where every choice has a sentence', () => {
    renderBar({ realign: '1h' })
    expect(screen.getByRole('group', { name: 'Repeats' }).contains(cell())).toBe(true)
    expect(cell().textContent).toBe('1 hour')
    expect(cell().getAttribute('aria-expanded')).toBe('false')
    expect(screen.queryByTestId('realign-list')).toBeNull()
    fireEvent.click(cell())
    expect(cell().getAttribute('aria-expanded')).toBe('true')
    expect(rows().map((row) => row.dataset.testid)).toEqual(REALIGN_CHOICES.map((choice) => `realign-${choice}`))
    expect(rows().map((row) => row.getAttribute('aria-checked'))).toEqual(['false', 'false', 'true', 'false', 'false'])
    expect(rows().map((row) => row.textContent)).toEqual(
      REALIGN_CHOICES.map((choice) => `${REALIGN_LABELS[choice]}${realignLine(choice)}`),
    )
    // The keys are on the picked row as the list opens.
    expect(document.activeElement).toBe(screen.getByTestId('realign-1h'))
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('hands over the choice picked and closes; the one already picked only closes', () => {
    const onRealignChange = renderBar()
    fireEvent.click(cell())
    fireEvent.click(screen.getByTestId('realign-1h'))
    expect(onRealignChange).toHaveBeenCalledWith('1h')
    expect(screen.queryByTestId('realign-list')).toBeNull()
    expect(document.activeElement).toBe(cell())
    fireEvent.click(cell())
    fireEvent.click(screen.getByTestId('realign-off'))
    expect(onRealignChange).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('realign-list')).toBeNull()
  })

  it('closes on Escape and on a second press, with nothing picked', () => {
    const onRealignChange = renderBar()
    fireEvent.click(cell())
    fireEvent.keyDown(screen.getByTestId('realign-off'), { key: 'Escape' })
    expect(screen.queryByTestId('realign-list')).toBeNull()
    fireEvent.click(cell())
    fireEvent.click(cell())
    expect(screen.queryByTestId('realign-list')).toBeNull()
    expect(onRealignChange).not.toHaveBeenCalled()
  })

  it('closes when the loop is switched off under it, and stays closed when the loop is on again', () => {
    const view = render(<RealignField realign="1h" onChange={vi.fn()} loopEnabled playhead={createPlayheadStore()} meetsEverySec={32} />)
    const bar = (loopEnabled: boolean) =>
      view.rerender(<RealignField realign="1h" onChange={vi.fn()} loopEnabled={loopEnabled} playhead={createPlayheadStore()} meetsEverySec={32} />)
    fireEvent.click(cell())
    expect(screen.queryByTestId('realign-list')).not.toBeNull()
    bar(false)
    expect(screen.queryByTestId('realign-list')).toBeNull()
    bar(true)
    expect(screen.queryByTestId('realign-list')).toBeNull()
    expect(cell().getAttribute('aria-expanded')).toBe('false')
  })

  it('says of each choice what the piece really does with it', () => {
    expect(realignLine('off')).toBe('Every sound repeats with the piece, pass after pass.')
    expect(realignLine('10m')).toBe('Each sound loops at a length of its own. All are back together in 10 minutes.')
    expect(realignLine('never')).toContain('do not all meet again')
  })

  it('says when the lanes next meet only while a realign is set', () => {
    renderBar()
    expect(screen.queryByTestId('realign-meets')).toBeNull()
    cleanup()
    renderBar({ realign: '10m', playhead: createPlayheadStore(18.6), meetsEverySec: 600 })
    expect(screen.getByTestId('realign-meets').textContent).toBe('meets in9:41')
  })

  it('lists each lane with its length on the readout', () => {
    renderBar({
      realign: 'never',
      meetsEverySec: 1.2e9,
      lanes: [
        { name: 'Glass pad', lengthSec: 36.944 },
        { name: 'Bells', lengthSec: 33.889 },
      ],
    })
    const readout = screen.getByTestId('realign-meets')
    expect(readout.textContent).toContain('38 years')
    expect(readout.getAttribute('title')).toContain('Glass pad 36.94 s, Bells 33.89 s')
  })

  it('is locked with the loop off, and says why', () => {
    renderBar({ realign: '1h', loopEnabled: false })
    const cell = screen.getByTestId<HTMLButtonElement>('realign')
    expect(cell.disabled).toBe(true)
    expect(cell.closest('[title]')?.getAttribute('title')).toContain('needs the loop on')
    expect(screen.queryByTestId('realign-meets')).toBeNull()
  })

  it('is locked while the loop is around a part of the piece, says why and the way back, and has no meeting to count down to', () => {
    // With no brace the choice is the piece's to make, and the lanes meet in a while.
    renderBar({ realign: '10m', playhead: createPlayheadStore(18.6), meetsEverySec: 600 })
    expect(cell().disabled).toBe(false)
    expect(screen.queryByTestId('realign-meets')).not.toBeNull()
    cleanup()

    renderBar({ realign: '10m', braced: true, playhead: createPlayheadStore(18.6), meetsEverySec: 600 })
    expect(cell().disabled).toBe(true)
    // What is chosen is kept, and shown: it is the whole piece's again once the brace is off.
    expect(cell().textContent).toBe(REALIGN_LABELS['10m'])
    expect(cell().dataset.realign).toBe('10m')
    const title = cell().closest('[title]')?.getAttribute('title')
    expect(title).toBe(realignTitle('10m', true, true))
    expect(title).toContain('waits while the loop is around a part of the piece')
    expect(title).toContain(LOOP_WHOLE_HOW)
    expect(resolveInfo(cell(), document.body)).toEqual({ title: 'Repeats', text: realignInfo('10m', true, true) })
    expect(resolveInfo(cell(), document.body)?.text).toContain('Locked while the loop is around a part of the piece')
    expect(screen.queryByTestId('realign-meets')).toBeNull()
    // A press on it opens nothing.
    fireEvent.click(cell())
    expect(screen.queryByTestId('realign-list')).toBeNull()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('closes when a brace is put around a part under it, and stays closed when the loop is the whole piece again', () => {
    const view = render(<RealignField realign="1h" onChange={vi.fn()} loopEnabled playhead={createPlayheadStore()} meetsEverySec={32} />)
    const bar = (braced: boolean) =>
      view.rerender(<RealignField realign="1h" onChange={vi.fn()} loopEnabled braced={braced} playhead={createPlayheadStore()} meetsEverySec={32} />)
    fireEvent.click(cell())
    expect(screen.queryByTestId('realign-list')).not.toBeNull()
    bar(true)
    expect(screen.queryByTestId('realign-list')).toBeNull()
    expect(cell().disabled).toBe(true)
    bar(false)
    expect(screen.queryByTestId('realign-list')).toBeNull()
    expect(cell().disabled).toBe(false)
    expect(cell().getAttribute('aria-expanded')).toBe('false')
  })

  it('says the loop is off, and nothing of the brace, where both lock it', () => {
    renderBar({ realign: '1h', loopEnabled: false, braced: true })
    expect(cell().disabled).toBe(true)
    const title = cell().closest('[title]')?.getAttribute('title')
    expect(title).toContain('needs the loop on')
    expect(title).not.toContain('around a part')
    const text = resolveInfo(cell(), document.body)?.text
    expect(text).toContain('Locked while the loop is off')
    expect(text).not.toContain('around a part')
    expect(screen.queryByTestId('realign-meets')).toBeNull()
  })

  it('is not on the header, which has no room for it', () => {
    render(
      <Transport transport="stopped" playhead={createPlayheadStore()} loopEnabled onTransportChange={vi.fn()} onLoopEnabledChange={vi.fn()} />,
    )
    expect(screen.queryByTestId('realign')).toBeNull()
  })
})

describe('what the bar says', () => {
  it('writes a lane length to the hundredth, with nothing after a whole number', () => {
    expect(laneLengthLabel(32)).toBe('32 s')
    expect(laneLengthLabel(36.944)).toBe('36.94 s')
    expect(laneLengthLabel(33.5)).toBe('33.5 s')
  })

  it('explains each choice', () => {
    expect(realignTitle('off', true)).toContain('Every pass')
    expect(realignTitle('8h', true)).toContain('8 hours')
    expect(realignTitle('never', true)).toContain('Repeats never')
    expect(realignTitle('never', false)).toContain('loop on')
  })

  it('says that the choice waits under a loop brace, whatever is chosen, and how to loop the whole piece again', () => {
    for (const choice of REALIGN_CHOICES) {
      expect(realignTitle(choice, true, true), choice).toBe(
        `Repeats waits while the loop is around a part of the piece: every sound comes round with that part. ${LOOP_WHOLE_HOW}`,
      )
    }
    // Left unsaid, there is no brace: each choice says what it always did.
    expect(realignTitle('8h', true)).toBe(realignTitle('8h', true, false))
    expect(realignTitle('8h', true, false)).toContain('8 hours')
    // With the loop off there is nothing to come round to, brace or none: that is said first.
    expect(realignTitle('8h', false, true)).toBe(realignTitle('8h', false))
    expect(realignTitle('8h', false, true)).toContain('needs the loop on')
  })

  it('says in the info view why the choice is locked: the loop off, or a brace around a part, and never both', () => {
    const braced = realignInfo('1h', true, true)
    expect(braced).toContain('Locked while the loop is around a part of the piece: every sound comes round with that part, and the choice is kept for the whole piece.')
    expect(braced).toContain(`${LOOP_WHOLE_HOW}.`)
    expect(braced).not.toContain('Locked while the loop is off')
    // With no brace nothing is locked.
    expect(realignInfo('1h', true)).toBe(realignInfo('1h', true, false))
    expect(realignInfo('1h', true)).not.toContain('Locked')
    // The loop off wins: a brace waits with it.
    const off = realignInfo('1h', false, true)
    expect(off).toBe(realignInfo('1h', false))
    expect(off).toContain('Locked while the loop is off')
    expect(off).not.toContain('around a part')
  })

  it('says what to expect before any lane has a length of its own', () => {
    expect(meetsTitle([])).toContain('as it is painted')
  })
})
