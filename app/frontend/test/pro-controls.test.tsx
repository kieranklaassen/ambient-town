// @vitest-environment jsdom
//
// The controls of a number from Pro UI as the page draws them (`app/frontend/pro`).

import type { ProKnob } from '@kieranklaassen/live-mix/pro-ui'
import { formatControlValue, infoProps } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { isTextEntryTarget, isTypingTarget, sliderOf, takesArrowKeys } from '@/pages/live/keymap'
import { mapTargetFor } from '@/pages/live/map-targets'
import { resetFocusedControl } from '@/pages/live/use-live-shortcuts'
import * as pro from '@/pro'
import { Fader, Knob, Slider } from '@/pro'
import { inHand, lastLetGo, PRO_TAGS } from '@/pro/inner'

import { undescribedControls } from './info-coverage'
import { clicks, drawn, handSets, numberHost, pulls, sliderPart, waits } from './pro-hand'

afterEach(cleanup)

const depth = { label: 'Depth', min: 0, max: 100, usual: 100, unit: '%' }

/** A slider whose value React keeps, with a line of what was told. */
function Kept({ told }: { told: (line: string) => void }) {
  const [value, setValue] = useState(100)
  return (
    <Slider
      {...depth}
      value={value}
      data-testid="depth"
      onGrab={() => told('grab')}
      onMove={(next) => {
        told(`move ${next}`)
        setValue(next)
      }}
      onDone={(next) => told(`done ${next}`)}
      onRelease={(changed) => told(`release ${changed}`)}
      {...infoProps('Depth', 'How much the height of a stroke does to its sound.')}
    />
  )
}

describe('a control of a number', () => {
  it('tells one gesture as one: it is taken, it moves, it is done once', async () => {
    const lines: string[] = []
    render(<Kept told={(line) => lines.push(line)} />)
    await drawn()
    await handSets(screen.getByTestId('depth'), 40)
    expect(lines.filter((line) => line.startsWith('done'))).toEqual(['done 40'])
    expect(lines.filter((line) => line.startsWith('move')).at(-1)).toBe('move 40')
    expect(sliderPart(screen.getByTestId('depth')).getAttribute('aria-valuenow')).toBe('40')
  })

  it('goes back to what React holds when the page does not take a value', async () => {
    render(<Slider {...depth} value={100} data-testid="depth" onMove={() => {}} />)
    await drawn()
    await handSets(screen.getByTestId('depth'), 40)
    await drawn()
    expect(numberHost(screen.getByTestId('depth')).value).toBe(100)
  })

  it('takes an arrow as a hand does, and the page leaves it to it', async () => {
    const moved = vi.fn()
    render(<Knob label="Pan" value={0} min={-1} max={1} step={0.01} usual={0} taper="linear" data-testid="pan" onMove={moved} />)
    await drawn()
    const host = screen.getByTestId('pan')
    const part = sliderPart(host)
    act(() => part.focus())
    // Seen from the page the key is the element's own. What it is, is said by the part that has it.
    expect(document.activeElement).toBe(host)
    expect(inHand(host)).toBe(part)
    expect(takesArrowKeys(host)).toBe(true)
    expect(sliderOf(host)).toBe(part)
    expect(isTypingTarget(host)).toBe(false)
    expect(isTextEntryTarget(host)).toBe(false)
    fireEvent.keyDown(part, { key: 'ArrowUp' })
    await drawn()
    expect(moved.mock.calls.at(-1)![0]).toBeGreaterThan(0)
  })

  it('gives the keys back to the page when a pointer lets go of it', async () => {
    render(<Slider {...depth} value={40} data-testid="depth" onMove={() => {}} />)
    await drawn()
    const host = screen.getByTestId('depth')
    act(() => sliderPart(host).focus())
    fireEvent.pointerUp(host)
    await drawn()
    // The tools' keys, the arrows and Space are the page's again. Delete is still about the control: see below.
    expect(document.activeElement).toBe(document.body)
    act(() => sliderPart(host).focus())
    fireEvent.keyUp(host, { key: 'Tab' })
    await drawn()
    expect(document.activeElement).toBe(host)
  })

  it('says on release whether the hand left another value than it found', async () => {
    const released: boolean[] = []
    function Held() {
      const [value, setValue] = useState(40)
      return <Slider {...depth} usual={50} value={value} data-testid="depth" onMove={setValue} onRelease={(changed) => released.push(changed)} />
    }
    render(<Held />)
    await drawn()
    const host = numberHost(screen.getByTestId('depth'))
    // Given and let go of in one go, before the page has drawn it: typed, put back, set by a key.
    await act(async () => host.change(70))
    await act(async () => host.change(70))
    await act(async () => host.reset())
    expect(released.splice(0)).toEqual([true, false, true])
    expect(host.value).toBe(50)

    const letsGo = () => act(async () => void fireEvent.pointerUp(window, { pointerId: 1, pointerType: 'mouse', isPrimary: true }))
    await act(async () => pulls(host, { x: -40 }))
    await letsGo()
    expect(released.splice(0)).toEqual([true])
    await act(async () => host.change(50))
    released.length = 0
    // Called off, it is what it was. What the page drew on the way does not count.
    await act(async () => pulls(host, { x: -40 }))
    expect(host.value).not.toBe(50)
    act(() => sliderPart(host).focus())
    await act(async () => void fireEvent.keyDown(sliderPart(host), { key: 'Escape' }))
    await letsGo()
    expect(released).toEqual([false])
    expect(host.value).toBe(50)
  })

  it('tells two quick clicks on its line as the one gesture they are, and then gives the keys back', async () => {
    const lines: string[] = []
    function Line() {
      const [value, setValue] = useState(40)
      return (
        <Slider
          {...depth}
          usual={50}
          value={value}
          data-testid="depth"
          onGrab={() => lines.push('grab')}
          onMove={(next) => {
            lines.push(`move ${next}`)
            setValue(next)
          }}
          onRelease={(changed) => lines.push(`release ${changed}`)}
        />
      )
    }
    render(<Line />)
    await drawn()
    const host = screen.getByTestId('depth')
    const at = clicks(host)
    await waits(150)
    // The first of them went to the place it was on. Nothing says yet that it is all there is.
    expect(lines).toEqual(['grab', 'move 100'])
    clicks(host, at)
    await drawn()
    expect(lines).toEqual(['grab', 'move 100', 'move 50', 'release true'])
    await drawn()
    expect(document.activeElement).toBe(document.body)

    // One click alone is a gesture too, and its end comes by itself.
    lines.length = 0
    clicks(host)
    await waits(150)
    expect(document.activeElement).toBe(host)
    await waits(400)
    expect(lines).toEqual(['grab', 'move 100', 'release true'])
    expect(document.activeElement).toBe(document.body)
  })

  it('keeps the keys when a run of arrows on it ends', async () => {
    const released = vi.fn()
    render(<Slider {...depth} value={40} data-testid="depth" onMove={() => {}} onRelease={released} />)
    await drawn()
    const host = screen.getByTestId('depth')
    act(() => sliderPart(host).focus())
    fireEvent.keyDown(sliderPart(host), { key: 'ArrowLeft' })
    fireEvent.keyUp(sliderPart(host), { key: 'ArrowLeft' })
    await waits(600)
    expect(released).toHaveBeenCalledOnce()
    expect(document.activeElement).toBe(host)
  })

  it('is still what Delete puts back after a pointer let go of it, until the next press or another key', async () => {
    const done = vi.fn()
    render(<Fader label="Level" value={-12} min={-60} max={6} step={0.1} usual={0} taper="db" data-testid="level" onDone={done} onMove={() => {}} />)
    await drawn()
    const host = screen.getByTestId('level')
    const letsGo = async () => {
      done.mockClear()
      act(() => sliderPart(host).focus())
      fireEvent.pointerUp(host)
      await drawn()
      expect(document.activeElement).toBe(document.body)
      expect(lastLetGo()).toBe(host)
    }
    await letsGo()
    for (const key of ['Delete', 'Backspace']) {
      fireEvent.keyDown(document.body, { key })
      await act(async () => expect(resetFocusedControl(), key).toBe(true))
      expect(done, key).toHaveBeenLastCalledWith(0)
    }
    fireEvent.keyDown(document.body, { key: ' ' })
    expect(lastLetGo()).toBeNull()
    expect(resetFocusedControl()).toBe(false)
    await letsGo()
    fireEvent.pointerDown(document.body)
    expect(lastLetGo()).toBeNull()
    // One that has left the page is nothing to put back.
    await letsGo()
    cleanup()
    expect(lastLetGo()).toBeNull()
  })

  it('is what Delete puts back after a finger dragged it too, though a finger gives it no keyboard', async () => {
    render(
      <>
        <button type="button">Piece</button>
        <Fader label="Level" value={-12} min={-60} max={6} step={0.1} usual={0} taper="db" data-testid="level" onMove={() => {}} meter={<span slot="meter" data-testid="meter" />} />
      </>,
    )
    await drawn()
    const host = screen.getByTestId('level')
    const button = screen.getByText('Piece')
    const up = () => act(async () => void fireEvent.pointerUp(window, { pointerId: 1, pointerType: 'touch' }))
    act(() => button.focus())
    pulls(host, { y: 40 }, 'touch')
    await up()
    await drawn()
    expect(document.activeElement).toBe(document.body)
    expect(lastLetGo()).toBe(host)
    // A press on the meter that stands in it takes hold of nothing: Delete stays with the field.
    act(() => button.focus())
    const meter = screen.getByTestId('meter')
    for (const tell of [fireEvent.pointerDown, fireEvent.pointerUp]) tell(meter, { pointerId: 1, pointerType: 'touch', button: 2 })
    await drawn()
    expect(lastLetGo()).toBeNull()
    expect(document.activeElement).toBe(button)
  })

  it('gives the keys back when Escape calls a drag off, wherever the pointer is by then', async () => {
    render(<Slider {...depth} value={40} data-testid="depth" onMove={() => {}} />)
    await drawn()
    const host = screen.getByTestId('depth')
    pulls(host, { x: 40, y: 200 })
    act(() => sliderPart(host).focus())
    fireEvent.keyDown(sliderPart(host), { key: 'Escape' })
    fireEvent.pointerUp(document.body, { pointerId: 1 })
    await drawn()
    expect(document.activeElement).toBe(document.body)
    // The arrows of one that Tab came to are its own again.
    act(() => sliderPart(host).focus())
    fireEvent.keyDown(sliderPart(host), { key: 'ArrowLeft' })
    await waits(600)
    expect(document.activeElement).toBe(host)
  })

  it('does both where its figure is not under it, as in a low bar of the Mix', async () => {
    const released = vi.fn()
    render(<Knob label="Pan" value={0} min={-1} max={1} step={0.01} usual={0} unit="pan" size={28} hideValue data-testid="pan" onMove={() => {}} onRelease={released} />)
    await drawn()
    const host = screen.getByTestId('pan')
    // A finger drags it: the next Delete is about it, and not about the stroke in hand.
    pulls(host, { y: -60 }, 'touch')
    await act(async () => void fireEvent.pointerUp(window, { pointerId: 1, pointerType: 'touch' }))
    await drawn()
    expect(lastLetGo()).toBe(host)
    expect(document.activeElement).toBe(document.body)
    // Escape calls a drag off: the keys are the page's, wherever the pointer is by then.
    pulls(host, { x: 200, y: -60 })
    act(() => sliderPart(host).focus())
    fireEvent.keyDown(sliderPart(host), { key: 'Escape' })
    fireEvent.pointerUp(document.body, { pointerId: 1 })
    await drawn()
    expect(document.activeElement).toBe(document.body)
    expect(lastLetGo()).toBe(host)
    // And it says of each whether another value was left.
    expect(released.mock.calls).toEqual([[true], [false]])
  })

  it('gives the keys back with Enter and with Escape after a press opened its number', async () => {
    render(
      <>
        <Slider {...depth} value={40} data-testid="slider" onMove={() => {}} />
        <Knob label="Pan" min={-1} max={1} step={0.01} usual={0} value={0.4} unit="pan" data-testid="knob" onMove={() => {}} />
        <Fader label="Level" min={-60} max={6} step={0.1} usual={0} value={-12} taper="db" data-testid="fader" onMove={() => {}} />
      </>,
    )
    await drawn()
    for (const id of ['slider', 'knob', 'fader']) {
      const host = screen.getByTestId(id)
      for (const key of ['Enter', 'Escape']) {
        act(() => sliderPart(host).focus())
        // The library opens the number to be typed by Enter; that a press opened it is what the pointer going up says.
        fireEvent.keyDown(sliderPart(host), { key: 'Enter' })
        await drawn()
        const box = inHand(host)
        expect(box, `${id} ${key}`).toBeInstanceOf(HTMLInputElement)
        fireEvent.pointerUp(host)
        await drawn()
        expect(inHand(host), `${id} ${key}`).toBe(box)
        fireEvent.keyDown(box as HTMLElement, { key })
        await drawn()
        expect(document.activeElement, `${id} ${key}`).toBe(document.body)
        // That key was another one than Delete, which is then the piece's.
        expect(lastLetGo(), `${id} ${key}`).toBeNull()
      }
    }
  })

  it('keeps the keys after a typed number when it was the keyboard that opened it', async () => {
    render(<Slider {...depth} value={40} data-testid="depth" onMove={() => {}} />)
    await drawn()
    const host = screen.getByTestId('depth')
    act(() => sliderPart(host).focus())
    fireEvent.keyDown(sliderPart(host), { key: 'Enter' })
    await drawn()
    fireEvent.keyDown(inHand(host) as HTMLElement, { key: 'Enter' })
    await drawn()
    expect(document.activeElement).toBe(host)
  })

  it('goes back to its usual value by the key that resets what is in hand', async () => {
    const done = vi.fn()
    render(<Fader label="Level" value={-12} min={-60} max={6} step={0.1} usual={0} taper="db" data-testid="level" onDone={done} onMove={() => {}} />)
    await drawn()
    act(() => sliderPart(screen.getByTestId('level')).focus())
    await act(async () => expect(resetFocusedControl()).toBe(true))
    await drawn()
    expect(done).toHaveBeenCalledWith(0)
  })

  it('draws the meter it is given beside its line', async () => {
    render(
      <Fader label="Level" value={0} min={-60} max={6} usual={0} data-testid="level" meter={<span slot="meter" data-testid="meter" />} />,
    )
    await drawn()
    expect(screen.getByTestId('meter').assignedSlot?.name).toBe('meter')
  })

  it('is called by its name where the name is not drawn over it', async () => {
    const drawnOf = async (hideLabel: boolean) => {
      const { unmount } = render(<Fader label="Keys level" hideLabel={hideLabel} value={0} min={-60} max={6} usual={0} data-testid="level" />)
      await drawn()
      const host = screen.getByTestId('level')
      const said = { name: sliderPart(host).getAttribute('aria-label'), over: host.shadowRoot!.querySelector('.head .label')!.textContent }
      unmount()
      return said
    }
    expect(await drawnOf(false)).toEqual({ name: 'Keys level', over: 'Keys level' })
    expect(await drawnOf(true)).toEqual({ name: 'Keys level', over: '' })
  })

  it('reads a pan as a plate and a controller\'s own screen do: a side, and how far out of fifty', async () => {
    const reads = async (Part: typeof Knob | typeof Slider, value: number) => {
      const { unmount } = render(<Part label="Pan" value={value} min={-1} max={1} step={0.01} usual={0} unit="pan" data-testid="pan" />)
      await drawn()
      const text = sliderPart(screen.getByTestId('pan')).getAttribute('aria-valuetext')
      unmount()
      return text
    }
    for (const Part of [Knob, Slider]) {
      for (const value of [-1, -0.36, 0, 0.5, 1]) expect(await reads(Part, value)).toBe(formatControlValue(value, 'pan'))
    }
    expect([await reads(Knob, -0.36), await reads(Knob, 0), await reads(Knob, 1)]).toEqual(['L18', 'C', 'R50'])
  })

  it('takes a pan typed as it is written', async () => {
    const done = vi.fn()
    render(<Knob label="Pan" value={0} min={-1} max={1} step={0.01} usual={0} unit="pan" data-testid="pan" onDone={done} onMove={() => {}} />)
    await drawn()
    const host = screen.getByTestId('pan')
    for (const typed of ['R25', 'L50', '10']) {
      act(() => sliderPart(host).focus())
      fireEvent.keyDown(sliderPart(host), { key: 'Enter' })
      await drawn()
      const box = inHand(host) as HTMLInputElement
      fireEvent.input(box, { target: { value: typed } })
      fireEvent.keyDown(box, { key: 'Enter' })
      await drawn()
    }
    expect(done.mock.calls.map(([value]) => value)).toEqual([0.5, -1, 0.2])
  })

  it('says beside the hand where it is now, and not where it was a move ago, when its figure is not under it', async () => {
    // The figure is a popover, so that it lies over everything. jsdom has none.
    const popover = HTMLElement.prototype as Partial<Pick<HTMLElement, 'showPopover' | 'hidePopover'>>
    popover.showPopover = popover.hidePopover = () => {}
    const moved = vi.fn()
    const released = vi.fn()
    const pan = (value: number) => (
      <Knob label="Pan" value={value} min={-1} max={1} step={0.01} usual={0} unit="pan" size={28} hideValue data-testid="pan" onMove={moved} onRelease={released} />
    )
    try {
      const { rerender } = render(pan(0))
      await drawn()
      const host = screen.getByTestId('pan') as ProKnob
      const beside = () => [...document.querySelectorAll('body > *')].flatMap((element) => (element.shadowRoot ?? element).textContent!.match(/\b[LR]\d+\b/g) ?? [])
      // The page answers a move later than it is told, as the mix does.
      pulls(host, { y: -60 })
      const to = moved.mock.lastCall![0]
      expect(to).toBeGreaterThan(0)
      expect(beside()).toEqual([formatControlValue(to, 'pan')])
      rerender(pan(to))
      await act(async () => void fireEvent.pointerUp(window, { pointerId: 1 }))
      expect(released.mock.calls).toEqual([[true]])
      expect(host.value).toBe(to)

      // One the page does not take is where it was once the hand lets go.
      pulls(host, { y: 60 })
      expect(moved.mock.lastCall![0]).toBeLessThan(to)
      await act(async () => void fireEvent.pointerUp(window, { pointerId: 1 }))
      expect(host.value).toBe(to)
    } finally {
      cleanup()
      delete popover.showPopover
      delete popover.hidePopover
    }
  })

  it('stands at whole steps alone where it is told to', async () => {
    const done = vi.fn()
    render(<Knob label="Speed" whole value={50} min={0} max={100} step={25} usual={50} unit="%" taper="linear" data-testid="speed" onDone={done} />)
    await drawn()
    await handSets(screen.getByTestId('speed'), 70)
    expect(done.mock.calls).toEqual([[75]])
  })

  it('can be picked for a key or a controller by the element itself', async () => {
    render(<Knob label="Pan" value={0} min={-1} max={1} usual={0} data-testid="mixer-strip-7-pan" />)
    await drawn()
    expect(mapTargetFor(screen.getByTestId('mixer-strip-7-pan'), null)?.target).toMatchObject({ kind: 'strip', control: 'pan' })
  })

  it('is held to an info entry of its own, as every control is', async () => {
    const { container, rerender } = render(<Slider {...depth} value={1} data-testid="depth" />)
    await drawn()
    expect(undescribedControls(container)).toEqual(['[data-testid="depth"]'])
    rerender(<Slider {...depth} value={1} data-testid="depth" {...infoProps('Depth', 'How much height does.')} />)
    expect(undescribedControls(container)).toEqual([])
  })

  it('is one of the tags the page knows for its own', async () => {
    render(
      <>
        <Slider {...depth} value={1} data-testid="a" />
        <Knob {...depth} value={1} data-testid="b" />
        <Fader {...depth} value={1} data-testid="c" />
      </>,
    )
    await drawn()
    expect(['a', 'b', 'c'].map((id) => screen.getByTestId(id).tagName.toLowerCase()).toSorted()).toEqual([...PRO_TAGS].toSorted())
    expect(Object.keys(pro)).toHaveLength(PRO_TAGS.length)
  })
})
