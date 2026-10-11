// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { REALIGN_CHOICES, REALIGN_LABELS } from '@/audio/realign'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import RealignField, { laneLengthLabel, meetsTitle, realignLine, realignTitle } from '@/pages/live/realign-field'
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

  it('says what to expect before any lane has a length of its own', () => {
    expect(meetsTitle([])).toContain('as it is painted')
  })
})
