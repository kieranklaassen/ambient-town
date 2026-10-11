// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { ChannelSwitch, Choice, Group, Dropdown, MeterScale, PeakReadout, Pill, Places, KeptSheet, SheetPart, Tick } from '.'

afterEach(cleanup)

describe('Places', () => {
  const items = [
    { id: 'one', name: 'One', note: 'first', props: { 'data-testid': 'place-one', title: 'The first' } },
    { id: 'two', name: 'Two' },
  ] as const

  it('lights the place in view, none when the surface shows something else, and tells a press', () => {
    const onChange = vi.fn()
    const { rerender } = render(<Places items={items} value="one" onChange={onChange} label="Places" />)
    const group = screen.getByRole('navigation', { name: 'Places' })
    const [one, two] = within(group).getAllByRole('button')
    expect([one, two].map((cell) => cell.getAttribute('aria-pressed'))).toEqual(['true', 'false'])
    // What a cell is given besides goes on its button.
    expect(one).toBe(screen.getByTestId('place-one'))
    expect(one.title).toBe('The first')
    expect(one.textContent).toBe('Onefirst')
    fireEvent.click(two)
    expect(onChange).toHaveBeenCalledWith('two')
    rerender(<Places items={items} value={null} onChange={onChange} label="Places" across />)
    expect([one, two].map((cell) => cell.getAttribute('aria-pressed'))).toEqual(['false', 'false'])
    expect(group.hasAttribute('data-across')).toBe(true)
  })
})

describe('Choice, Tick and Dropdown', () => {
  it('presses one of a few, and leaves a disabled one alone', () => {
    const onChange = vi.fn()
    render(
      <Choice
        label="Length"
        value={2}
        onChange={onChange}
        options={[
          { value: 1, label: '1 s' },
          { value: 2, label: '2 s' },
          { value: 4, label: '4 s', disabled: true },
        ]}
      />,
    )
    const options = within(screen.getByRole('group', { name: 'Length' })).getAllByRole<HTMLButtonElement>('button')
    expect(options.map((option) => option.getAttribute('aria-pressed'))).toEqual(['false', 'true', 'false'])
    fireEvent.click(options[0])
    expect(onChange).toHaveBeenCalledWith(1)
    expect(options[2].disabled).toBe(true)
  })

  it('turns a tick over with a press', () => {
    const onChange = vi.fn()
    render(
      <Tick on={false} onChange={onChange} data-testid="tick">
        Latch
      </Tick>,
    )
    const tick = screen.getByTestId('tick')
    expect(tick.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(tick)
    expect(onChange).toHaveBeenCalledWith(true)
  })

  it('names a picker, lists its children and tells a pick the select\'s own way', () => {
    const onChange = vi.fn()
    render(
      <Dropdown label="Key" value="0" onChange={(event) => onChange(event.target.value)}>
        <option value="0">C</option>
        <option value="2">D</option>
      </Dropdown>,
    )
    const list = screen.getByRole<HTMLSelectElement>('combobox', { name: 'Key' })
    expect([...list.options].map((option) => option.textContent)).toEqual(['C', 'D'])
    fireEvent.change(list, { target: { value: '2' } })
    expect(onChange).toHaveBeenCalledWith('2')
  })
})

describe('Group and Pill', () => {
  it('names a group by its small capitals, and lights a pill that is on', () => {
    render(
      <Group name="Played from">
        <Pill on data-testid="lit">
          Keys
        </Pill>
        <Pill data-testid="dark">MIDI</Pill>
      </Group>,
    )
    expect(screen.getByRole('group', { name: 'Played from' })).toBeTruthy()
    expect(screen.getByTestId('lit').hasAttribute('data-on')).toBe(true)
    expect(screen.getByTestId('dark').hasAttribute('data-on')).toBe(false)
  })
})

describe('KeptSheet', () => {
  function Opened({ onClose }: { onClose: () => void }) {
    const [open, setOpen] = useState(false)
    return (
      <>
        <button type="button" onClick={() => setOpen(true)} data-testid="opener" />
        <KeptSheet
          open={open}
          onClose={() => {
            setOpen(false)
            onClose()
          }}
          title="Inputs"
          foot="A line"
          data-testid="sheet"
          closeProps={{ 'data-testid': 'close' }}
        >
          <SheetPart name="Keyboard" state="On" on line="What it is">
            <button type="button" data-testid="inside" />
          </SheetPart>
        </KeptSheet>
      </>
    )
  }

  it('keeps what is in it mounted while closed, and takes the focus as it opens', () => {
    render(<Opened onClose={() => {}} />)
    const sheet = screen.getByTestId('sheet')
    expect(sheet.parentElement!.hidden).toBe(true)
    expect(screen.getByTestId('inside')).toBeTruthy()
    const opener = screen.getByTestId('opener')
    opener.focus()
    fireEvent.click(opener)
    expect(sheet.parentElement!.hidden).toBe(false)
    expect(screen.getByRole('dialog', { name: 'Inputs' })).toBe(sheet)
    expect(screen.getByRole('group', { name: 'Keyboard' })).toBeTruthy()
    expect(document.activeElement).toBe(screen.getByTestId('close'))
    // And gives it back to where it was.
    fireEvent.click(screen.getByTestId('close'))
    expect(sheet.parentElement!.hidden).toBe(true)
    expect(document.activeElement).toBe(opener)
  })

  it('closes on Escape and on a press beside it, not on one inside, and hears no key while closed', () => {
    const onClose = vi.fn()
    render(<Opened onClose={onClose} />)
    fireEvent.keyDown(window, { key: 'Escape' })
    expect(onClose).not.toHaveBeenCalled()
    fireEvent.click(screen.getByTestId('opener'))
    fireEvent.mouseDown(screen.getByTestId('inside'))
    expect(onClose).not.toHaveBeenCalled()
    fireEvent.keyDown(window, { key: 'Escape' })
    expect(onClose).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('opener'))
    fireEvent.mouseDown(screen.getByTestId('sheet').parentElement!)
    expect(onClose).toHaveBeenCalledTimes(2)
  })

  it('hears Escape before the page does, so a page that takes the key for itself is not told', () => {
    const onClose = vi.fn()
    const page = vi.fn((event: KeyboardEvent) => event.preventDefault())
    window.addEventListener('keydown', page)
    render(<Opened onClose={onClose} />)
    fireEvent.click(screen.getByTestId('opener'))
    fireEvent.keyDown(screen.getByTestId('inside'), { key: 'Escape' })
    expect(onClose).toHaveBeenCalledTimes(1)
    expect(page).not.toHaveBeenCalled()
    // Closed, the key is the page's again.
    fireEvent.keyDown(document.body, { key: 'Escape' })
    expect(page).toHaveBeenCalledTimes(1)
    window.removeEventListener('keydown', page)
  })

  it('keeps the Tab key inside while it is open: round from the last stop to the first, and back', () => {
    render(<Opened onClose={() => {}} />)
    fireEvent.click(screen.getByTestId('opener'))
    const close = screen.getByTestId('close')
    const inside = screen.getByTestId('inside')
    inside.focus()
    expect(fireEvent.keyDown(inside, { key: 'Tab' })).toBe(false)
    expect(document.activeElement).toBe(close)
    expect(fireEvent.keyDown(close, { key: 'Tab', shiftKey: true })).toBe(false)
    expect(document.activeElement).toBe(inside)
    // Between two stops of the sheet the key is the browser's.
    expect(fireEvent.keyDown(inside, { key: 'Tab', shiftKey: true })).toBe(true)
    // From outside it the focus comes in.
    screen.getByTestId('opener').focus()
    fireEvent.keyDown(document.body, { key: 'Tab' })
    expect(document.activeElement).toBe(close)
  })
})

describe('PeakReadout, ChannelSwitch and MeterScale', () => {
  it('writes a held peak to one place, "−∞" with nothing held, and tells a press', () => {
    const onReset = vi.fn()
    const { rerender } = render(<PeakReadout db={-Infinity} onReset={onReset} aria-label="Peak" data-testid="peak" />)
    const peak = screen.getByTestId('peak')
    expect(peak.tagName).toBe('BUTTON')
    expect(peak.textContent).toBe('−∞')
    expect([peak.hasAttribute('data-hot'), peak.hasAttribute('data-clipped')]).toEqual([false, false])
    rerender(<PeakReadout db={-12.34} onReset={onReset} aria-label="Peak" data-testid="peak" />)
    expect(peak.textContent).toBe('−12.3')
    // Hot from −6, and clipped at 0: each can be put elsewhere.
    rerender(<PeakReadout db={-6} onReset={onReset} aria-label="Peak" data-testid="peak" />)
    expect([peak.textContent, peak.hasAttribute('data-hot'), peak.hasAttribute('data-clipped')]).toEqual(['−6.0', true, false])
    rerender(<PeakReadout db={0} onReset={onReset} aria-label="Peak" data-testid="peak" />)
    expect([peak.textContent, peak.hasAttribute('data-hot'), peak.hasAttribute('data-clipped')]).toEqual(['0.0', true, true])
    rerender(<PeakReadout db={-20} hotDb={-24} clipDb={-20} onReset={onReset} aria-label="Peak" data-testid="peak" />)
    expect([peak.hasAttribute('data-hot'), peak.hasAttribute('data-clipped')]).toEqual([true, true])
    // Under the floor there is nothing to say.
    rerender(<PeakReadout db={-95} onReset={onReset} aria-label="Peak" data-testid="peak" />)
    expect(peak.textContent).toBe('−∞')
    fireEvent.click(peak)
    expect(onReset).toHaveBeenCalledTimes(1)
  })

  it('lights a switch that is on, tells a press what it would become, and says what it is told to a screen reader', () => {
    const onChange = vi.fn()
    const { rerender } = render(
      <ChannelSwitch on onChange={onChange} aria-label="Channel 3" data-testid="switch">
        3
      </ChannelSwitch>,
    )
    const cell = screen.getByTestId('switch')
    expect([cell.textContent, cell.hasAttribute('data-on'), cell.getAttribute('aria-pressed')]).toEqual(['3', true, 'true'])
    expect(cell.hasAttribute('data-tone')).toBe(false)
    fireEvent.click(cell)
    expect(onChange).toHaveBeenLastCalledWith(false)
    // Lit while the channel is heard, and pressed while it is muted: the two are told apart.
    rerender(
      <ChannelSwitch on={false} pressed onChange={onChange} aria-label="Mute channel 3" data-testid="switch">
        3
      </ChannelSwitch>,
    )
    expect([cell.hasAttribute('data-on'), cell.getAttribute('aria-pressed')]).toEqual([false, 'true'])
    fireEvent.click(cell)
    expect(onChange).toHaveBeenLastCalledWith(true)
    rerender(
      <ChannelSwitch on tone="solo" onChange={onChange} disabled data-testid="switch">
        S
      </ChannelSwitch>,
    )
    expect([cell.getAttribute('data-tone'), (cell as HTMLButtonElement).disabled]).toEqual(['solo', true])
  })

  it('marks a meter\'s scale in dB under full scale, a line between each two, and says which numbers go first', () => {
    const { rerender } = render(<MeterScale data-testid="scale" title="Scale" />)
    const scale = screen.getByTestId('scale')
    expect(scale.getAttribute('aria-hidden')).toBe('true')
    expect(scale.title).toBe('Scale')
    const marks = () => [...scale.querySelectorAll('span')]
    expect(marks().map((mark) => [mark.textContent, mark.style.insetBlockStart, mark.getAttribute('data-fine')])).toEqual([
      ['0', '0%', null],
      ['12', '20%', '1'],
      ['24', '40%', '3'],
      ['36', '60%', '1'],
      ['48', '80%', '2'],
      ['60', '100%', null],
    ])
    expect([...scale.querySelectorAll('i')].map((line) => line.style.insetBlockStart)).toEqual(['10%', '30%', '50%', '70%', '90%'])
    // Other marks on another floor: a mark under the floor stands at the foot.
    rerender(<MeterScale marks={[0, 6, 24, 60]} floorDb={-48} data-testid="scale" />)
    expect(marks().map((mark) => [mark.textContent, mark.style.insetBlockStart])).toEqual([
      ['0', '0%'],
      ['6', '12.5%'],
      ['24', '50%'],
      ['60', '100%'],
    ])
  })
})
