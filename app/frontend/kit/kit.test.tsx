// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { Choice, Group, Dropdown, NamedChip, Offer, Pill, Places, KeptSheet, SearchField, SheetPart, Tally, Tick } from '.'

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

describe('the parts of a list\'s head', () => {
  it('says what a group holds in a note beside its name, which stays the group\'s name', () => {
    render(
      <Group name="From" note="The sounds that ship">
        <Choice
          wrap
          label="Source"
          value="all"
          onChange={() => {}}
          options={[
            { value: 'all', label: <>All <Tally data-testid="tally">12</Tally></> },
            { value: 'starred', label: 'Starred' },
          ]}
        />
      </Group>,
    )
    const group = screen.getByRole('group', { name: 'From' })
    expect(group.textContent).toContain('The sounds that ship')
    // A choice that wraps says so, and a tally is in the option it counts for.
    const choice = screen.getByRole('group', { name: 'Source' })
    expect(choice.hasAttribute('data-wrap')).toBe(true)
    expect(within(choice).getAllByRole('button')[0].textContent).toBe('All 12')
    expect(screen.getByTestId('tally').className).toBe('lm-tally')
  })

  it('counts what a chip holds, and fills a chip that is on', () => {
    const onClick = vi.fn()
    render(
      <>
        <NamedChip count={348} on onClick={onClick} data-testid="on">
          Drone
        </NamedChip>
        <NamedChip count={0} on={false} data-testid="off">
          Pad
        </NamedChip>
        <NamedChip data-testid="plain">Warm</NamedChip>
      </>,
    )
    expect(screen.getByTestId('on').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('on').textContent).toBe('Drone348')
    expect(screen.getByTestId('off').getAttribute('aria-pressed')).toBe('false')
    // A chip that is not told is no switch.
    expect(screen.getByTestId('plain').hasAttribute('aria-pressed')).toBe(false)
    fireEvent.click(screen.getByTestId('on'))
    expect(onClick).toHaveBeenCalledTimes(1)
  })

  it('names an offer, with what stands beside the name, its sentence and the ways to take it', () => {
    render(
      <Offer name="Make a new sound" beside={<span data-testid="beside">on any chord</span>} line="Press a kind." data-testid="offer">
        <button type="button">Drone</button>
      </Offer>,
    )
    const offer = screen.getByRole('group', { name: 'Make a new sound' })
    expect(offer).toBe(screen.getByTestId('offer'))
    expect(within(offer).getByTestId('beside')).toBeTruthy()
    expect(offer.querySelector('p')!.textContent).toBe('Press a kind.')
    expect(within(offer).getByRole('button', { name: 'Drone' })).toBeTruthy()
  })

  it('searches with a field that says what it found and empties on its cross, once something is typed', () => {
    const onChange = vi.fn()
    const onClear = vi.fn()
    const { rerender } = render(<SearchField label="Search samples" value="" onChange={onChange} placeholder="Search 3 samples" data-testid="field" />)
    const field = screen.getByRole<HTMLInputElement>('searchbox', { name: 'Search samples' })
    expect(field).toBe(screen.getByTestId('field'))
    expect(field.parentElement!.hasAttribute('data-typed')).toBe(false)
    expect(screen.queryByRole('button')).toBeNull()
    fireEvent.change(field, { target: { value: 'pad' } })
    expect(onChange).toHaveBeenCalledTimes(1)
    rerender(
      <SearchField label="Search samples" value="pad" onChange={onChange} found={<Tally>1 of 3</Tally>} onClear={onClear} clearProps={{ 'data-testid': 'clear' }} />,
    )
    expect(field.parentElement!.hasAttribute('data-typed')).toBe(true)
    expect(field.parentElement!.textContent).toBe('1 of 3')
    const clear = screen.getByRole('button', { name: 'Clear the search' })
    expect(clear).toBe(screen.getByTestId('clear'))
    fireEvent.click(clear)
    expect(onClear).toHaveBeenCalledTimes(1)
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
