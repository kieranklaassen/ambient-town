// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { BarGroup, Card, ChannelSwitch, Choice, ChoiceList, Dropdown, DropdownButton, Figure, FINGER, Group, Joined, KeptSheet, MeterScale, NamedChip, Offer, PeakReadout, Pill, Places, PlainAction, Room, SearchField, SheetPart, Step, Tally, Tick } from '.'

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

  it('stops the Tab key on a row that is on: the first such while the picked row is off', () => {
    const off = [{ value: 'a', name: 'Every pass', props: { disabled: true } }, ...options.slice(1)]
    const { rerender } = render(<ChoiceList label="Repeats" value="a" onChange={vi.fn()} options={off} />)
    expect(screen.getAllByRole('radio').map((row) => row.tabIndex)).toEqual([-1, 0, -1])
    rerender(<ChoiceList label="Repeats" value={null} onChange={vi.fn()} options={off} />)
    expect(screen.getAllByRole('radio').map((row) => row.tabIndex)).toEqual([-1, 0, -1])
    rerender(<ChoiceList label="Repeats" value="c" onChange={vi.fn()} options={off} />)
    expect(screen.getAllByRole('radio').map((row) => row.tabIndex)).toEqual([-1, -1, 0])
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

describe('BarGroup, Joined and PlainAction', () => {
  it('names a group of a bar by the name beside it, drawn or not', () => {
    const { rerender } = render(
      <BarGroup name="Pass" data-testid="group">
        <Joined data-testid="frame">
          <PlainAction aria-label="Previous pass" icon={<i />} />
          <PlainAction>1</PlainAction>
        </Joined>
      </BarGroup>,
    )
    const group = screen.getByRole('group', { name: 'Pass' })
    expect(group).toBe(screen.getByTestId('group'))
    expect(group.hasAttribute('data-bare')).toBe(false)
    // The parts of one control are in one frame, in the group.
    expect(within(screen.getByTestId('frame')).getAllByRole('button')).toHaveLength(2)
    expect(group.hasAttribute('data-low')).toBe(false)
    rerender(
      <BarGroup name="Pass" bare low data-testid="group">
        <PlainAction>1</PlainAction>
      </BarGroup>,
    )
    // Bare, the name is not drawn and names the group all the same; low, its parts are lower.
    expect(screen.getByRole('group', { name: 'Pass' }).hasAttribute('data-bare')).toBe(true)
    expect(group.hasAttribute('data-low')).toBe(true)
    // Ruled, a rule is drawn before it.
    expect(group.hasAttribute('data-ruled')).toBe(false)
    rerender(
      <BarGroup name="Pass" ruled data-testid="group">
        <PlainAction>1</PlainAction>
      </BarGroup>,
    )
    expect(group.hasAttribute('data-ruled')).toBe(true)
  })

  it('says of a plain action whether it is its icon alone, and lights one that is on', () => {
    const onClick = vi.fn()
    render(
      <>
        <PlainAction aria-label="Stop" icon={<i />} onClick={onClick} data-testid="alone" />
        <PlainAction icon={<i />} on data-testid="lit">
          Loop
        </PlainAction>
      </>,
    )
    const alone = screen.getByRole('button', { name: 'Stop' })
    expect(alone).toBe(screen.getByTestId('alone'))
    expect(alone.hasAttribute('data-alone')).toBe(true)
    expect(alone.hasAttribute('data-on')).toBe(false)
    fireEvent.click(alone)
    expect(onClick).toHaveBeenCalledTimes(1)
    const lit = screen.getByTestId('lit')
    expect(lit.hasAttribute('data-alone')).toBe(false)
    expect(lit.hasAttribute('data-on')).toBe(true)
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
