// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { Card, Choice, FINGER, Group, Dropdown, Pill, Places, KeptSheet, Room, SheetPart, Step, Tick } from '.'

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

describe('Room', () => {
  it('marks a surface worked with a finger, so the parts in it take a finger\'s size', () => {
    const { rerender } = render(<Room data-testid="room">in it</Room>)
    const room = screen.getByTestId('room')
    expect(room.className).toBe('lm-room')
    rerender(
      <Room finger data-testid="room">
        in it
      </Room>,
    )
    expect(room.classList.contains(FINGER)).toBe(true)
    expect(FINGER).toBe('lm-finger')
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

describe('Card and Step', () => {
  it('tells which card is picked, and gives a card that goes into its thing no picked state', () => {
    const onClick = vi.fn()
    render(
      <>
        <Card picked active progress={0.5} data-testid="picked">
          One
        </Card>
        <Card goes hue="red" level={<b data-testid="level" />} onClick={onClick} data-testid="goes">
          Two
        </Card>
        <Card goes yet data-testid="yet">
          Three
        </Card>
      </>,
    )
    const picked = screen.getByTestId('picked')
    expect(picked.getAttribute('aria-pressed')).toBe('true')
    expect(picked.style.getPropertyValue('--lm-card-progress')).toBe('0.5')
    expect(picked.querySelector('.lm-card__progress')).toBeTruthy()
    const goes = screen.getByTestId('goes')
    expect(goes.hasAttribute('aria-pressed')).toBe(false)
    // The band of the thing's colour, and the level the caller draws at the card's edge.
    expect((goes.querySelector('.lm-card__hue') as HTMLElement).style.background).toBe('red')
    expect(within(goes.querySelector('.lm-card__level') as HTMLElement).getByTestId('level')).toBeTruthy()
    expect(goes.hasAttribute('data-level')).toBe(true)
    expect(picked.querySelector('.lm-card__hue, .lm-card__level')).toBeNull()
    fireEvent.click(goes)
    expect(onClick).toHaveBeenCalledTimes(1)
    expect(screen.getByTestId('yet').hasAttribute('data-yet')).toBe(true)
    expect(goes.hasAttribute('data-yet')).toBe(false)
  })

  it('says a step in words: its number, its name, a line and a foot, and is no control', () => {
    render(
      <>
        <Step number={2} name="Lay it down" line="Drag it there." foot="Over the bar" data-testid="step" />
        <Step name="Alone" data-testid="alone" />
      </>,
    )
    const step = screen.getByTestId('step')
    expect(step.textContent).toBe('2Lay it downDrag it there.Over the bar')
    expect(within(step).queryAllByRole('button')).toEqual([])
    expect(screen.getByTestId('alone').textContent).toBe('Alone')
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
