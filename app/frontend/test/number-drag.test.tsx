// @vitest-environment jsdom

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import LengthField from '@/pages/live/length-field'
import {
  NUMBER_DRAG_FINE,
  NUMBER_DRAG_SLOP_PX,
  dragValue,
  installNumberDrag,
  pxPerStep,
  travelFor,
} from '@/pages/live/number-drag'

let uninstall: (() => void) | null = null

afterEach(() => {
  uninstall?.()
  uninstall = null
  cleanup()
})

/** A pointer event with the place and the keys a drag reads. */
function pointer(type: string, target: Element, clientY: number, more: { shiftKey?: boolean; button?: number; pointerId?: number } = {}) {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientY, shiftKey: more.shiftKey, button: more.button ?? 0 })
  Object.defineProperty(event, 'pointerId', { value: more.pointerId ?? 1 })
  Object.defineProperty(event, 'pointerType', { value: 'mouse' })
  act(() => {
    target.dispatchEvent(event)
  })
  return event
}

/** Lets the frame a drag hands its value on come. */
async function frame() {
  await act(async () => {
    await new Promise((resolve) => requestAnimationFrame(() => resolve(null)))
  })
}

describe('what a drag comes to', () => {
  it('covers a range in about 200 px, and keeps a step between 2 and 8 px', () => {
    expect(pxPerStep({ min: 0, max: 100, step: 1 })).toBe(2)
    expect(pxPerStep({ min: 0, max: 40, step: 1 })).toBe(5)
    expect(pxPerStep({ min: 1, max: 4, step: 1 })).toBe(8)
    expect(pxPerStep({ min: 1, max: 9999, step: 1 })).toBe(2)
    // A field with no range, and one that names its own travel.
    expect(pxPerStep({ min: -Infinity, max: Infinity, step: 1 })).toBe(4)
    expect(pxPerStep({ min: 1, max: 256, step: 1, px: 6 })).toBe(6)
  })

  it('moves by whole steps, up for more, and stays in range', () => {
    const percent = { min: 0, max: 100, step: 1 }
    expect(dragValue(50, 0, percent)).toBe(50)
    expect(dragValue(50, 20, percent)).toBe(60)
    expect(dragValue(50, -20, percent)).toBe(40)
    expect(dragValue(50, 0.9, percent)).toBe(50)
    expect(dragValue(50, 1000, percent)).toBe(100)
    expect(dragValue(50, -1000, percent)).toBe(0)
  })

  it('lands on the steps of the field with no stray decimals', () => {
    const fade = { min: 0, max: 8, step: 0.1 }
    expect(dragValue(0.1, 2 * pxPerStep(fade), fade)).toBe(0.3)
    // A value between steps goes to the nearest one first.
    expect(dragValue(1.23, pxPerStep(fade), fade)).toBe(1.3)
    const level = { min: -36, max: 6, step: 0.5 }
    expect(dragValue(-3.2, -pxPerStep(level), level)).toBe(-3.5)
  })

  it('writes a step that is no round number with the decimals it is asked for', () => {
    // A bar at 98 bpm is 2.449 s: a length dragged by it reads to a tenth, as the field shows it.
    const bar = 240 / 98
    const length = { min: bar, max: 256 * bar, step: bar, px: 6, decimals: 1 }
    // Twenty bars show as 49: the drag starts from the bar that is, not from the rounded figure.
    expect(dragValue(49, 0, length)).toBe(49)
    expect(dragValue(49, 6, length)).toBe(51.4)
    expect(dragValue(49, -12, length)).toBe(44.1)
    expect(dragValue(49, -1000, length)).toBe(2.4)
    expect(dragValue(49, 100000, length)).toBe(626.9)
    // Left out, a value has the decimals of its step, as it always had.
    expect(dragValue(49, 6, { ...length, decimals: undefined })).toBeCloseTo(21 * bar, 10)
    expect(dragValue(0.1, 8, { min: 0, max: 8, step: 0.1, px: 4, decimals: 0 })).toBe(0)
  })

  it('knows the travel a value stands for, so an end of the range is left at once', () => {
    const percent = { min: 0, max: 100, step: 1 }
    expect(travelFor(50, 100, percent)).toBe(100)
    expect(dragValue(50, travelFor(50, 100, percent) - 2, percent)).toBe(99)
  })

  it('stops on an end of the range that lies between two steps, and never past it', () => {
    // A fade's room is what the stroke has left: seldom a whole number of tenths.
    const over = { min: 0, max: 2.67, step: 0.1 }
    expect(dragValue(2, 1000, over)).toBe(2.67)
    const under = { min: 0, max: 2.33, step: 0.1 }
    expect(dragValue(2, 1000, under)).toBe(2.33)
    // From that end the next step down is the nearest one under it.
    expect(dragValue(2, travelFor(2, 2.67, over) - pxPerStep(over), over)).toBe(2.6)
    expect(dragValue(2, travelFor(2, 2.33, under) - pxPerStep(under), under)).toBe(2.2)
  })
})

/** A number field as the app's are: it keeps what is typed until it is left. */
function Percent({ onChange, disabled = false }: { onChange: (value: number) => void; disabled?: boolean }) {
  const [value, setValue] = useState(50)
  const [draft, setDraft] = useState<string | null>(null)
  return (
    <input
      type="number"
      min={0}
      max={100}
      step={10}
      data-drag-step={1}
      disabled={disabled}
      value={draft ?? String(value)}
      onChange={(event) => {
        const typed = event.target.valueAsNumber
        setDraft(event.target.value)
        if (Number.isFinite(typed)) {
          setValue(typed)
          onChange(typed)
        }
      }}
      onBlur={() => setDraft(null)}
      data-testid="percent"
    />
  )
}

describe('a number field, dragged', () => {
  function percent(disabled = false) {
    const onChange = vi.fn()
    const gestures = { begin: vi.fn(), end: vi.fn() }
    render(<Percent onChange={onChange} disabled={disabled} />)
    uninstall = installNumberDrag(document, gestures)
    return { onChange, gestures, input: screen.getByTestId('percent') as HTMLInputElement }
  }

  it('goes up as the pointer does, a step for every 2 px, and tells the field once a frame', async () => {
    const { input, onChange, gestures } = percent()
    pointer('pointerdown', input, 100)
    // Inside the slop nothing is dragged yet.
    pointer('pointermove', input, 100 - (NUMBER_DRAG_SLOP_PX - 1))
    expect(gestures.begin).not.toHaveBeenCalled()
    pointer('pointermove', input, 96)
    expect(gestures.begin).toHaveBeenCalledTimes(1)
    expect(input.dataset.dragging).toBe('')
    expect(document.documentElement.classList.contains('al-number-dragging')).toBe(true)
    // Three moves before the screen draws are one value for the field.
    pointer('pointermove', input, 90)
    pointer('pointermove', input, 80)
    pointer('pointermove', input, 76)
    expect(onChange).not.toHaveBeenCalled()
    await frame()
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenLastCalledWith(60)
    expect(input.value).toBe('60')

    pointer('pointermove', input, 116)
    pointer('pointerup', input, 116)
    // What was owed is handed over as the drag ends.
    expect(onChange).toHaveBeenLastCalledWith(40)
    expect(input.value).toBe('40')
    expect(gestures.end).toHaveBeenCalledTimes(1)
    expect(input.dataset.dragging).toBeUndefined()
    expect(document.documentElement.classList.contains('al-number-dragging')).toBe(false)
    // It was not a click: the field is not being typed in.
    expect(document.activeElement).not.toBe(input)
  })

  it('is finer with Shift, and stops at the ends of its range', async () => {
    const { input, onChange } = percent()
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 96 - 2 / NUMBER_DRAG_FINE, { shiftKey: true })
    await frame()
    expect(onChange).toHaveBeenLastCalledWith(51)
    pointer('pointermove', input, -2000)
    await frame()
    expect(onChange).toHaveBeenLastCalledWith(100)
    // Turned back from far past the end, it answers at once.
    pointer('pointermove', input, -1996)
    await frame()
    expect(onChange).toHaveBeenLastCalledWith(98)
    pointer('pointerup', input, -1996)
  })

  it('puts the number back on Esc, and keeps Esc to itself', async () => {
    const { input, onChange, gestures } = percent()
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 56)
    await frame()
    expect(input.value).toBe('70')
    fireEvent.keyDown(input, { key: 'Escape' })
    expect(onChange).toHaveBeenLastCalledWith(50)
    expect(input.value).toBe('50')
    expect(gestures.end).toHaveBeenCalledTimes(1)
    expect(heard).not.toHaveBeenCalled()
    // The pointer is still down: its moves change nothing more.
    pointer('pointermove', input, 20)
    await frame()
    expect(input.value).toBe('50')
    window.removeEventListener('keydown', heard)
  })

  it('is typed in on a click, with its number selected, and is then a field like any other', () => {
    const { input, onChange, gestures } = percent()
    const down = pointer('mousedown', input, 100)
    // No caret until the press is known to be a click.
    expect(down.defaultPrevented).toBe(true)
    pointer('pointerdown', input, 100)
    pointer('pointerup', input, 101)
    expect(document.activeElement).toBe(input)
    expect(gestures.begin).not.toHaveBeenCalled()
    expect(onChange).not.toHaveBeenCalled()

    // While it is typed in, a press is the field's own.
    expect(pointer('mousedown', input, 100).defaultPrevented).toBe(false)
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 40)
    pointer('pointerup', input, 40)
    expect(onChange).not.toHaveBeenCalled()
  })

  it('leaves a held field and the other mouse buttons alone', () => {
    const held = percent(true)
    pointer('pointerdown', held.input, 100)
    pointer('pointermove', held.input, 40)
    pointer('pointerup', held.input, 40)
    expect(held.onChange).not.toHaveBeenCalled()
    cleanup()
    uninstall?.()

    const { input, onChange } = percent()
    pointer('pointerdown', input, 100, { button: 2 })
    pointer('pointermove', input, 40, { button: 2 })
    pointer('pointerup', input, 40, { button: 2 })
    expect(onChange).not.toHaveBeenCalled()
  })

  it('answers at once when turned back from past an end that lies between two steps', async () => {
    const onChange = vi.fn()
    // A fade with 2.67 s of room, dragged by tenths.
    render(<input type="number" min={0} max={2.67} step={0.5} data-drag-step={0.1} data-drag-px={4} defaultValue="2" onChange={(event) => onChange(event.target.valueAsNumber)} data-testid="fade" />)
    uninstall = installNumberDrag(document)
    const input = screen.getByTestId('fade') as HTMLInputElement
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, -2000)
    await frame()
    expect(onChange).toHaveBeenLastCalledWith(2.67)
    // One step's travel back from far past the end.
    pointer('pointermove', input, -1996)
    await frame()
    expect(onChange).toHaveBeenLastCalledWith(2.6)
    pointer('pointerup', input, -1996)
  })

  it('ends when its field is taken off the page under the hand', async () => {
    const { input, gestures } = percent()
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 56)
    await frame()
    expect(gestures.begin).toHaveBeenCalledTimes(1)
    // The stroke whose fade it was is deleted with the pointer still down.
    cleanup()
    // A browser then tells the page, not the field, that the pointer is no longer held.
    const lost = new Event('lostpointercapture', { bubbles: true })
    Object.defineProperty(lost, 'pointerId', { value: 1 })
    document.dispatchEvent(lost)
    expect(gestures.end).toHaveBeenCalledTimes(1)
    expect(document.documentElement.classList.contains('al-number-dragging')).toBe(false)
    // Esc is the page's again.
    fireEvent.keyDown(document.body, { key: 'Escape' })
    expect(heard).toHaveBeenCalledTimes(1)
    window.removeEventListener('keydown', heard)
  })

  it('ends at the lift at the latest, wherever the lift is heard', async () => {
    const { input, gestures } = percent()
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 56)
    await frame()
    cleanup()
    // No word of the lost pointer: the lift goes to whatever is under it now.
    pointer('pointerup', document.body, 56)
    expect(gestures.end).toHaveBeenCalledTimes(1)
    expect(document.documentElement.classList.contains('al-number-dragging')).toBe(false)
  })

  it('drags nothing once it is taken away', () => {
    const { input, onChange } = percent()
    uninstall?.()
    uninstall = null
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 40)
    pointer('pointerup', input, 40)
    expect(onChange).not.toHaveBeenCalled()
  })
})

/** A text field that asks to be dragged, with the decimals its values are written with. */
function Seconds({ onInput, decimals }: { onInput: (value: string) => void; decimals?: number }) {
  const [value, setValue] = useState('49')
  return (
    <input
      type="text"
      data-number-drag=""
      min={240 / 98}
      max={(256 * 240) / 98}
      data-drag-step={240 / 98}
      data-drag-px={6}
      data-drag-decimals={decimals}
      value={value}
      onChange={(event) => {
        setValue(event.target.value)
        onInput(event.target.value)
      }}
      data-testid="seconds"
    />
  )
}

describe('data-drag-decimals', () => {
  function seconds(decimals?: number) {
    const onInput = vi.fn()
    render(<Seconds onInput={onInput} decimals={decimals} />)
    uninstall = installNumberDrag(document)
    return { onInput, input: screen.getByTestId('seconds') as HTMLInputElement }
  }

  it('writes the dragged value with that many decimals', async () => {
    const { input, onInput } = seconds(1)
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 90)
    await frame()
    // One step of 2.449 up from twenty of them: 51.43, to a tenth.
    expect(input.value).toBe('51.4')
    expect(onInput).toHaveBeenLastCalledWith('51.4')
    pointer('pointermove', input, 84)
    await frame()
    expect(input.value).toBe('53.9')
    pointer('pointerup', input, 84)
  })

  it('answers at once when a drag held at an end of the range turns back', async () => {
    const { input } = seconds(1)
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 104)
    // Far past the least value, which is written 2.4.
    pointer('pointermove', input, 5000)
    await frame()
    expect(input.value).toBe('2.4')
    // One step back up is one step, not the whole way it was pulled past the end.
    pointer('pointermove', input, 5000 - 6)
    await frame()
    expect(input.value).toBe('4.9')
    pointer('pointerup', input, 5000 - 6)
  })

  it('writes every decimal of the step where it is left out, as before', async () => {
    const { input } = seconds()
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 90)
    await frame()
    expect(Number(input.value)).toBeCloseTo(21 * (240 / 98), 10)
    expect(input.value.length).toBeGreaterThan(8)
    pointer('pointerup', input, 90)
  })
})

describe('Length, dragged', () => {
  it('shows the seconds moving, a bar\'s worth for every 6 px, and sets the length once, where the drag ends', async () => {
    const onChange = vi.fn()
    render(<LengthField bars={16} bpm={120} onChange={onChange} onDuplicate={() => {}} />)
    uninstall = installNumberDrag(document)
    const input = screen.getByTestId('length-field') as HTMLInputElement
    expect(input.value).toBe('32')
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    expect(input.dataset.dragging).toBe('')
    pointer('pointermove', input, 96 - 6 * 4)
    await frame()
    // Four bars of two seconds more.
    expect(input.value).toBe('40')
    // "34" on the way to "40" set nothing: a shorter length would cut strokes off.
    expect(onChange).not.toHaveBeenCalled()
    pointer('pointerup', input, 72)
    expect(input.dataset.dragging).toBeUndefined()
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenCalledWith(20)
  })

  it('moves by a bar at a tempo where a bar is no round number of seconds', async () => {
    const onChange = vi.fn()
    render(<LengthField bars={20} bpm={98} onChange={onChange} onDuplicate={() => {}} />)
    uninstall = installNumberDrag(document)
    const input = screen.getByTestId('length-field') as HTMLInputElement
    // 48.98 s, to a tenth.
    expect(input.value).toBe('49')
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 96 - 6 * 3)
    await frame()
    expect(input.value).toBe('56.3')
    pointer('pointerup', input, 78)
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenCalledWith(23)
  })

  it('stops at one bar and at the longest piece', async () => {
    const onChange = vi.fn()
    render(<LengthField bars={3} bpm={120} onChange={onChange} onDuplicate={() => {}} />)
    uninstall = installNumberDrag(document)
    const input = screen.getByTestId('length-field') as HTMLInputElement
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 104)
    pointer('pointermove', input, 900)
    await frame()
    expect(input.value).toBe('2')
    pointer('pointerup', input, 900)
    expect(onChange).toHaveBeenLastCalledWith(1)
  })

  it('sets nothing when Esc puts the number back', async () => {
    const onChange = vi.fn()
    render(<LengthField bars={16} bpm={120} onChange={onChange} onDuplicate={() => {}} />)
    uninstall = installNumberDrag(document)
    const input = screen.getByTestId('length-field') as HTMLInputElement
    pointer('pointerdown', input, 100)
    pointer('pointermove', input, 96)
    pointer('pointermove', input, 36)
    await frame()
    expect(input.value).toBe('52')
    fireEvent.keyDown(input, { key: 'Escape' })
    expect(input.value).toBe('32')
    expect(onChange).not.toHaveBeenCalled()
  })
})
