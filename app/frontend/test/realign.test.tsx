// @vitest-environment jsdom

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { REALIGN_CHOICES } from '@/audio/realign'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import RealignField, { laneLengthLabel, meetsTitle, realignTitle } from '@/pages/live/realign-field'
import Transport from '@/pages/live/transport'

afterEach(cleanup)

function renderBar(props: Partial<Parameters<typeof RealignField>[0]> = {}) {
  const onChange = vi.fn()
  render(<RealignField realign="off" onChange={onChange} loopEnabled playhead={createPlayheadStore()} meetsEverySec={32} {...props} />)
  return onChange
}

describe('Realign on the bar above the ruler', () => {
  it('offers every choice and hands over the one picked', () => {
    const onRealignChange = renderBar()
    const select = screen.getByTestId('realign') as HTMLSelectElement
    expect([...select.options].map((option) => option.value)).toEqual([...REALIGN_CHOICES])
    expect(select.value).toBe('off')
    fireEvent.change(select, { target: { value: '1h' } })
    expect(onRealignChange).toHaveBeenCalledWith('1h')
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
    const select = screen.getByTestId('realign') as HTMLSelectElement
    expect(select.disabled).toBe(true)
    expect(select.closest('label')?.getAttribute('title')).toContain('needs the loop on')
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
    expect(realignTitle('never', true)).toContain('never')
    expect(realignTitle('never', false)).toContain('loop on')
  })

  it('says what to expect before any lane has a length of its own', () => {
    expect(meetsTitle([])).toContain('as it is painted')
  })
})
