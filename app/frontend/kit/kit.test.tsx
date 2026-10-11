// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { BarGroup, Choice, ChoiceList, Group, Dropdown, DropdownButton, Figure, Pill, Places, KeptSheet, SheetPart, Tick } from '.'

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

describe('DropdownButton and ChoiceList', () => {
  it('is a button in a dropdown\'s frame that says what is picked', () => {
    const onClick = vi.fn()
    render(
      <DropdownButton aria-expanded={false} onClick={onClick} data-testid="cell">
        1 hour
      </DropdownButton>,
    )
    const cell = screen.getByRole('button', { name: '1 hour' })
    expect(cell).toBe(screen.getByTestId('cell'))
    expect(cell.className).toBe('lm-dropdown')
    fireEvent.click(cell)
    expect(onClick).toHaveBeenCalledTimes(1)
  })

  const options = [
    { value: 'a', name: 'Every pass', line: 'The same each time.', props: { 'data-testid': 'row-a' } },
    { value: 'b', name: '1 hour', line: 'Back together in an hour.' },
    { value: 'c', name: 'Never' },
  ] as const

  it('lays a choice out as rows with a sentence each, marks the picked one and tells a press', () => {
    const onChange = vi.fn()
    render(<ChoiceList label="Repeats" value="b" onChange={onChange} options={options} />)
    const rows = within(screen.getByRole('radiogroup', { name: 'Repeats' })).getAllByRole('radio')
    expect(rows.map((row) => row.getAttribute('aria-checked'))).toEqual(['false', 'true', 'false'])
    expect(rows.map((row) => row.textContent)).toEqual(['Every passThe same each time.', '1 hourBack together in an hour.', 'Never'])
    expect(rows[0]).toBe(screen.getByTestId('row-a'))
    // The Tab key stops on the picked row alone.
    expect(rows.map((row) => row.tabIndex)).toEqual([-1, 0, -1])
    fireEvent.click(rows[2])
    expect(onChange).toHaveBeenCalledWith('c')
  })

  it('moves among its rows with the arrow keys, Home and End, and picks nothing by moving', () => {
    const onChange = vi.fn()
    const around = vi.fn()
    render(
      <div onKeyDown={around}>
        <ChoiceList label="Repeats" value={null} onChange={onChange} options={options} />
      </div>,
    )
    const rows = screen.getAllByRole('radio')
    // With none picked the first row is where Tab stops.
    expect(rows.map((row) => row.tabIndex)).toEqual([0, -1, -1])
    rows[0].focus()
    fireEvent.keyDown(rows[0], { key: 'ArrowDown' })
    expect(document.activeElement).toBe(rows[1])
    fireEvent.keyDown(rows[1], { key: 'End' })
    expect(document.activeElement).toBe(rows[2])
    fireEvent.keyDown(rows[2], { key: 'ArrowDown' })
    expect(document.activeElement).toBe(rows[2])
    fireEvent.keyDown(rows[2], { key: 'Home' })
    expect(document.activeElement).toBe(rows[0])
    fireEvent.keyDown(rows[0], { key: 'ArrowUp' })
    expect(document.activeElement).toBe(rows[0])
    expect(onChange).not.toHaveBeenCalled()
    // Those keys are the list's; any other goes on to what is around it.
    expect(around).not.toHaveBeenCalled()
    fireEvent.keyDown(rows[0], { key: 'Escape' })
    expect(around).toHaveBeenCalledTimes(1)
  })
})

describe('BarGroup and Figure', () => {
  it('names a group of a bar by its small capitals, and frames a number with its unit', () => {
    render(
      <BarGroup name="Length" data-testid="group">
        <Figure unit="s" chars={4} data-testid="figure">
          <input aria-label="Length in seconds" defaultValue="32" />
        </Figure>
      </BarGroup>,
    )
    const group = screen.getByRole('group', { name: 'Length' })
    expect(group).toBe(screen.getByTestId('group'))
    expect(group.className).toBe('lm-bar-group')
    const figure = screen.getByTestId('figure')
    expect(figure.textContent).toBe('s')
    expect(figure.style.getPropertyValue('--lm-figure-chars')).toBe('4')
    expect(within(figure).getByRole('textbox', { name: 'Length in seconds' })).toBeTruthy()
  })

  it('frames a readout with no unit as it is', () => {
    render(<Figure data-testid="figure">41:07</Figure>)
    expect(screen.getByTestId('figure').textContent).toBe('41:07')
    expect(screen.getByTestId('figure').getAttribute('style')).toBeNull()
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
