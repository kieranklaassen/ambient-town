// @vitest-environment jsdom
//
// The panel the bottom bar's pickers share (`picker.tsx`), by itself: which
// keys it takes for the list and the search, and which it leaves to the cell
// the focus is on; where the focus is while it is open and where it goes when
// it closes; and what it asks of the list and of the page to stay in place.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { useRef, useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { PlayCell } from '@/pages/live/browser-list'
import { ActionCell, Chip, PickGroup, PickerPanel, PickerSearch, StarCell, focusCell, useRowInView } from '@/pages/live/picker'

afterEach(() => {
  cleanup()
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
  delete (Element.prototype as { scrollIntoView?: unknown }).scrollIntoView
})

function open(onSide?: (side: 'left' | 'right') => boolean) {
  const onType = vi.fn()
  const onEnter = vi.fn()
  const onPlay = vi.fn()
  const onClose = vi.fn()
  const onMove = vi.fn()
  function Panel() {
    const cellRef = useRef<HTMLButtonElement>(null)
    const searchRef = useRef<HTMLInputElement>(null)
    return (
      <>
        <button type="button" ref={cellRef}>
          Sound
        </button>
        <PickerPanel
          open
          anchorRef={cellRef}
          onClose={onClose}
          label="Sounds"
          id="sounds"
          width={300}
          height={200}
          searchRef={searchRef}
          onType={onType}
          onMove={onMove}
          onSide={onSide}
          onEnter={onEnter}
          testId="panel"
        >
          <input ref={searchRef} aria-label="Search" data-testid="search" />
          <Chip label="All" on onClick={() => {}} title="Every row" testId="chip" />
          <PlayCell playing={false} onClick={onPlay} label="Play the row" testId="play" info="Plays the row." />
        </PickerPanel>
      </>
    )
  }
  render(<Panel />)
  return { onType, onEnter, onPlay, onClose, onMove }
}

describe('PickerPanel, a key pressed on a play cell', () => {
  it('leaves Space to the cell, which plays and stops', () => {
    const { onType } = open()
    const play = screen.getByTestId('play')
    play.focus()
    // Not kept from the cell: true says nothing prevented what the key does by itself, a press of the button.
    expect(fireEvent.keyDown(play, { key: ' ' })).toBe(true)
    expect(onType).not.toHaveBeenCalled()
    expect(document.activeElement).toBe(play)
  })

  it('takes Return for the list, and a letter for the search', () => {
    const { onType, onEnter } = open()
    const play = screen.getByTestId('play')
    play.focus()
    expect(fireEvent.keyDown(play, { key: 'Enter' })).toBe(false)
    expect(onEnter).toHaveBeenCalledWith(false)
    play.focus()
    expect(fireEvent.keyDown(play, { key: 'e' })).toBe(false)
    expect(onType).toHaveBeenCalledWith('e')
    expect(document.activeElement).toBe(screen.getByTestId('search'))
  })

  it('takes Return once for a key held down, and not at all for one that was down as the panel opened', () => {
    const { onEnter } = open()
    const search = screen.getByTestId('search')
    search.focus()
    // Return held on the cell that opens the panel: what comes to the search is the same press still.
    // Each is kept from the browser, and none picks a row: the panel would close, the cell under the key open it again, and the next one pick again.
    expect(fireEvent.keyDown(search, { key: 'Enter', repeat: true })).toBe(false)
    expect(fireEvent.keyDown(search, { key: 'Enter', repeat: true })).toBe(false)
    expect(onEnter).not.toHaveBeenCalled()
    // Let go and pressed: one pick, however long it is held.
    expect(fireEvent.keyDown(search, { key: 'Enter' })).toBe(false)
    fireEvent.keyDown(search, { key: 'Enter', repeat: true })
    expect(onEnter).toHaveBeenCalledExactlyOnceWith(false)
  })

  it('leaves Space and Return on a chip to the chip', () => {
    const { onType, onEnter } = open()
    const chip = screen.getByTestId('chip')
    chip.focus()
    expect(fireEvent.keyDown(chip, { key: ' ' })).toBe(true)
    expect(fireEvent.keyDown(chip, { key: 'Enter' })).toBe(true)
    expect(onType).not.toHaveBeenCalled()
    expect(onEnter).not.toHaveBeenCalled()
    expect(document.activeElement).toBe(chip)
  })
})

describe('PickerPanel, Left and Right in a list of two columns', () => {
  it('change column bare, and with a modifier stay the search field\'s: Shift selects what was typed, Alt and Mod go by the word or to the end', () => {
    const onSide = vi.fn<(side: 'left' | 'right') => boolean>(() => true)
    open(onSide)
    const search = screen.getByTestId('search')
    search.focus()
    // Kept from the field: the cursor of the list changed column.
    expect(fireEvent.keyDown(search, { key: 'ArrowRight' })).toBe(false)
    expect(onSide).toHaveBeenCalledExactlyOnceWith('right')
    for (const held of [{ shiftKey: true }, { altKey: true }, { ctrlKey: true }, { metaKey: true }]) {
      expect(fireEvent.keyDown(search, { key: 'ArrowRight', ...held }), JSON.stringify(held)).toBe(true)
      expect(fireEvent.keyDown(search, { key: 'ArrowLeft', ...held }), JSON.stringify(held)).toBe(true)
    }
    expect(onSide).toHaveBeenCalledTimes(1)
  })

  it('leaves Up, Down and the page keys to the search field with a modifier too', () => {
    const { onMove } = open()
    const search = screen.getByTestId('search')
    search.focus()
    for (const key of ['ArrowUp', 'ArrowDown', 'PageUp', 'PageDown']) {
      for (const held of [{ shiftKey: true }, { altKey: true }, { ctrlKey: true }, { metaKey: true }]) {
        expect(fireEvent.keyDown(search, { key, ...held }), `${key} ${JSON.stringify(held)}`).toBe(true)
      }
    }
    expect(onMove).not.toHaveBeenCalled()
    expect(fireEvent.keyDown(search, { key: 'ArrowDown' })).toBe(false)
    expect(onMove).toHaveBeenCalledExactlyOnceWith(1)
  })
})

describe('PickerPanel, a key held down', () => {
  it('is one Return on a row, with Shift too, and one press of a chip', () => {
    const { onEnter } = open()
    const search = screen.getByTestId('search')
    search.focus()
    expect(fireEvent.keyDown(search, { key: 'Enter', code: 'Enter', shiftKey: true })).toBe(false)
    // The repeats are taken and do nothing: a row is added once, not once more for each.
    for (let repeat = 0; repeat < 12; repeat += 1)
      expect(fireEvent.keyDown(search, { key: 'Enter', code: 'Enter', shiftKey: true, repeat: true })).toBe(false)
    expect(onEnter).toHaveBeenCalledTimes(1)
    // Let go and pressed again, it is a Return again.
    fireEvent.keyUp(search, { key: 'Enter', code: 'Enter' })
    fireEvent.keyDown(search, { key: 'Enter', code: 'Enter' })
    expect(onEnter).toHaveBeenCalledTimes(2)
    // On a chip the first is the chip's own press; a repeat is kept from pressing it again.
    const chip = screen.getByTestId('chip')
    chip.focus()
    expect(fireEvent.keyDown(chip, { key: 'Enter', code: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(chip, { key: 'Enter', code: 'Enter', repeat: true })).toBe(false)
    expect(onEnter).toHaveBeenCalledTimes(2)
  })
})

describe('PickerPanel, a key pressed while a word is being composed in the search', () => {
  it('leaves Return, Escape and the arrows to the input method: nothing is picked and the panel stays', () => {
    const { onEnter, onClose, onMove } = open()
    const search = screen.getByTestId('search')
    search.focus()
    // What a browser sends while an input method is putting a word together.
    for (const key of ['ArrowDown', 'Enter', 'Escape']) fireEvent.keyDown(search, { key, isComposing: true })
    expect(onMove).not.toHaveBeenCalled()
    expect(onEnter).not.toHaveBeenCalled()
    expect(onClose).not.toHaveBeenCalled()
    // The same keys with no word under way are the panel's.
    for (const key of ['ArrowDown', 'Enter', 'Escape']) fireEvent.keyDown(search, { key })
    expect(onMove).toHaveBeenCalledExactlyOnceWith(1)
    expect(onEnter).toHaveBeenCalledExactlyOnceWith(false)
    expect(onClose).toHaveBeenCalledTimes(1)
  })
})

const NAMES = ['Air', 'Bell', 'Coil', 'Dust']

/**
 * A picker as the bar's are built: a cell that opens it, a search, a chip, a
 * list that scrolls with a star and a cross on each row, and the action at
 * the foot, over a bar with a pane above it. The cell `away` stands for what
 * has the keys elsewhere in the page.
 */
function Picker({ on = 'Coil', onMove = () => {} }: { on?: string; onMove?: (delta: number) => void }) {
  const cellRef = useRef<HTMLButtonElement>(null)
  const searchRef = useRef<HTMLInputElement>(null)
  const [open, setOpen] = useState(false)
  const [names, setNames] = useState(NAMES)
  const [away, setAway] = useState(true)
  const at = names.indexOf(on)
  const activeId = open && at >= 0 ? `sounds-row-${at}` : undefined
  useRowInView(activeId, open)
  return (
    <div className="shell">
      <div className="workstation-region" data-testid="field" />
      <div className="workstation-region" data-testid="bar">
        {away && <button type="button" data-testid="away" />}
        <button type="button" data-testid="drop-away" onClick={() => setAway(false)} />
        <button type="button" ref={cellRef} data-testid="cell" onClick={() => setOpen(!open)}>
          Sound
        </button>
      </div>
      <PickerPanel
        open={open}
        anchorRef={cellRef}
        onClose={() => setOpen(false)}
        label="Sounds"
        id="sounds"
        width={300}
        height={200}
        searchRef={searchRef}
        onType={() => {}}
        onMove={onMove}
        onEnter={() => setOpen(false)}
        testId="panel"
      >
        <PickerSearch
          inputRef={searchRef}
          value=""
          onChange={() => {}}
          placeholder="Search sounds"
          label="Search sounds"
          hint="Type part of a name"
          shown={names.length}
          total={names.length}
          controls="sounds-list"
          activeId={activeId}
          testId="search"
        />
        <Chip label="All" on onClick={() => {}} title="Every row" testId="chip" />
        <div id="sounds-list" role="listbox" aria-label="Sounds" data-testid="list">
          <PickGroup label="Sounds" count={names.length} />
          {names.map((name, index) => (
            <div key={name} id={`sounds-row-${index}`} role="option" aria-selected={index === at} data-testid={`row-${name}`}>
              {name}
              <button
                type="button"
                tabIndex={-1}
                // As the cross of a row in a list of presets: its press is its own, and the row goes.
                onClick={(event) => {
                  event.stopPropagation()
                  setNames(names.filter((other) => other !== name))
                }}
                data-testid={`cross-${name}`}
              />
              <StarCell on={false} onToggle={() => {}} name={name} testId={`star-${name}`} />
            </div>
          ))}
        </div>
        <ActionCell onClick={() => {}} title="Load the sound" testId="action">
          Load
        </ActionCell>
      </PickerPanel>
    </div>
  )
}

/** The picker open, the way a key opens it: the focus stays where it was until the panel takes it. */
function openPicker(props: Parameters<typeof Picker>[0] = {}) {
  const view = render(<Picker {...props} />)
  fireEvent.click(screen.getByTestId('cell'))
  return view
}

describe('PickerPanel, Tab from what is no stop of its own', () => {
  it('goes on from the list to the control after it, and back to the one before it', () => {
    openPicker()
    const list = screen.getByTestId('list')
    // What a browser does that makes a list that scrolls a stop: the key arrives with the list as its target.
    expect(fireEvent.keyDown(list, { key: 'Tab' })).toBe(false)
    expect(document.activeElement).toBe(screen.getByTestId('action'))
    expect(fireEvent.keyDown(list, { key: 'Tab', shiftKey: true })).toBe(false)
    expect(document.activeElement).toBe(screen.getByTestId('chip'))
  })

  it('goes on from a star, which the arrows walk past, the same way', () => {
    openPicker()
    const star = screen.getByTestId('star-Bell')
    star.focus()
    fireEvent.keyDown(star, { key: 'Tab' })
    expect(document.activeElement).toBe(screen.getByTestId('action'))
    star.focus()
    fireEvent.keyDown(star, { key: 'Tab', shiftKey: true })
    expect(document.activeElement).toBe(screen.getByTestId('chip'))
  })

  it('comes round to the other end where no control is left that way', () => {
    openPicker()
    const panel = screen.getByTestId('panel')
    // After the last control, and before the first: the panel's own ground.
    const foot = panel.appendChild(document.createElement('p'))
    fireEvent.keyDown(foot, { key: 'Tab' })
    expect(document.activeElement).toBe(screen.getByTestId('search'))
    fireEvent.keyDown(foot, { key: 'Tab', shiftKey: true })
    expect(document.activeElement).toBe(screen.getByTestId('action'))
    const head = panel.insertBefore(document.createElement('p'), panel.firstChild)
    fireEvent.keyDown(head, { key: 'Tab', shiftKey: true })
    expect(document.activeElement).toBe(screen.getByTestId('action'))
    fireEvent.keyDown(head, { key: 'Tab' })
    expect(document.activeElement).toBe(screen.getByTestId('search'))
    head.remove()
    foot.remove()
  })
})

describe('PickerPanel, the focus while it is open', () => {
  it('comes back to the search when the row that held it is taken out by a press of its own', () => {
    openPicker()
    const cross = screen.getByTestId('cross-Bell')
    cross.focus()
    fireEvent.click(cross)
    expect(screen.queryByTestId('row-Bell')).toBeNull()
    expect(document.activeElement).toBe(screen.getByTestId('search'))
    // The next key is the panel's again.
    expect(screen.getByTestId('panel').contains(document.activeElement)).toBe(true)
  })

  it('comes back to the search when a press leaves it on nothing', async () => {
    openPicker()
    const search = screen.getByTestId('search')
    expect(document.activeElement).toBe(search)
    // A press on what cannot take the focus: the field loses it and nothing gets it.
    act(() => search.blur())
    expect(document.activeElement).toBe(document.body)
    await waitFor(() => expect(document.activeElement).toBe(search))
  })

  it('stays on a control elsewhere that it went to on purpose', async () => {
    openPicker()
    const away = screen.getByTestId('away')
    act(() => away.focus())
    // The panel is drawn again with the focus elsewhere.
    fireEvent.click(screen.getByTestId('cross-Air'))
    await new Promise((resolve) => setTimeout(resolve, 50))
    expect(document.activeElement).toBe(away)
  })

  it('is not pulled back by a press outside, which closes the panel', async () => {
    openPicker()
    // The press: the panel closes, then the field's focus goes to the page's own ground.
    fireEvent.pointerDown(document.body)
    expect(screen.queryByTestId('panel')).toBeNull()
    act(() => (document.activeElement as HTMLElement).blur())
    await new Promise((resolve) => setTimeout(resolve, 50))
    expect(document.activeElement).toBe(document.body)
  })
})

describe('PickerPanel, the focus when it closes', () => {
  it('goes back on Escape to what had it when a key opened the panel from there', () => {
    render(<Picker />)
    const away = screen.getByTestId('away')
    away.focus()
    fireEvent.click(screen.getByTestId('cell'))
    expect(document.activeElement).toBe(screen.getByTestId('search'))
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'Escape' })
    expect(screen.queryByTestId('panel')).toBeNull()
    expect(document.activeElement).toBe(away)
  })

  it('goes back there too when a pick closes the panel', () => {
    render(<Picker />)
    const away = screen.getByTestId('away')
    away.focus()
    fireEvent.click(screen.getByTestId('cell'))
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'Enter' })
    expect(screen.queryByTestId('panel')).toBeNull()
    expect(document.activeElement).toBe(away)
  })

  it('goes to the cell when what had it is gone, and when the cell had it', () => {
    render(<Picker />)
    const cell = screen.getByTestId('cell')
    screen.getByTestId('away').focus()
    fireEvent.click(cell)
    fireEvent.click(screen.getByTestId('drop-away'))
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'Escape' })
    expect(document.activeElement).toBe(cell)
    // Pressed, the cell has the focus as the panel opens.
    cell.focus()
    fireEvent.click(cell)
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'Escape' })
    expect(document.activeElement).toBe(cell)
  })
})

describe('PickerPanel, the row the cursor is on', () => {
  it('is brought into view as the panel is first shown', () => {
    const shown: Element[] = []
    // jsdom has none: this is what the list is asked for.
    ;(Element.prototype as { scrollIntoView?: unknown }).scrollIntoView = function (this: Element) {
      shown.push(this)
    }
    openPicker({ on: 'Dust' })
    expect(shown).toEqual([screen.getByTestId('row-Dust')])
  })

  it('moves a page of rows on PageDown and PageUp, wherever in the panel the focus is', () => {
    const onMove = vi.fn()
    openPicker({ onMove })
    // Nothing is laid out here: a page is ten rows.
    expect(fireEvent.keyDown(screen.getByTestId('search'), { key: 'PageDown' })).toBe(false)
    expect(onMove).toHaveBeenLastCalledWith(10)
    expect(fireEvent.keyDown(screen.getByTestId('chip'), { key: 'PageUp' })).toBe(false)
    expect(onMove).toHaveBeenLastCalledWith(-10)
    // A list 140 high with rows of 20 shows seven, the pinned head over one of them: a page is the six that are seen.
    Object.defineProperty(screen.getByTestId('list'), 'clientHeight', { value: 140 })
    Object.defineProperty(screen.getByTestId('row-Coil'), 'offsetHeight', { value: 20 })
    fireEvent.keyDown(screen.getByTestId('action'), { key: 'PageDown' })
    expect(onMove).toHaveBeenLastCalledWith(6)
    // Home and End are the search field's own: the caret.
    expect(fireEvent.keyDown(screen.getByTestId('search'), { key: 'Home' })).toBe(true)
    expect(fireEvent.keyDown(screen.getByTestId('search'), { key: 'End' })).toBe(true)
    expect(onMove).toHaveBeenCalledTimes(3)
  })

  it('moves a page short by the rows that group heads on the way take the room of, down and up', () => {
    // Four rows of 20 with a head as tall as a row after the first and before the last.
    const lay = () => {
      Object.defineProperty(screen.getByTestId('list'), 'clientHeight', { value: 80, configurable: true })
      for (const [name, top] of [['Air', 0], ['Bell', 40], ['Coil', 60], ['Dust', 100]] as const) {
        const row = screen.getByTestId(`row-${name}`)
        Object.defineProperty(row, 'offsetHeight', { value: 20, configurable: true })
        vi.spyOn(row, 'getBoundingClientRect').mockReturnValue(new DOMRect(0, top, 100, 20))
      }
    }
    // A list 80 high holds four rows: a page is three, which from Air would be Dust. With the heads on the
    // way Air and Coil are the furthest two seen at once: the page is two, and Dust is not passed unseen.
    const down = vi.fn()
    openPicker({ on: 'Air', onMove: down })
    lay()
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'PageDown' })
    expect(down).toHaveBeenLastCalledWith(2)
    // Up from Air there is no row: the step is one, which the list stops.
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'PageUp' })
    expect(down).toHaveBeenLastCalledWith(-1)
    cleanup()
    // Up from Dust the same: Bell is the furthest seen with it.
    const up = vi.fn()
    openPicker({ on: 'Dust', onMove: up })
    lay()
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'PageUp' })
    expect(up).toHaveBeenLastCalledWith(-2)
  })

  it('moves one row a page in a list too short for two rows, not the ten of a list that cannot be measured', () => {
    const onMove = vi.fn()
    openPicker({ onMove })
    // A list 30 high with rows of 20 shows one row whole.
    Object.defineProperty(screen.getByTestId('list'), 'clientHeight', { value: 30 })
    Object.defineProperty(screen.getByTestId('row-Coil'), 'offsetHeight', { value: 20 })
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'PageDown' })
    expect(onMove).toHaveBeenLastCalledWith(1)
    fireEvent.keyDown(screen.getByTestId('search'), { key: 'PageUp' })
    expect(onMove).toHaveBeenLastCalledWith(-1)
  })
})

describe('PickGroup, the head that stays at the top of its list', () => {
  it('says that it stays there, so its list keeps a row brought into view below it, not under it', () => {
    openPicker()
    const list = screen.getByTestId('list')
    // The mark is what the stylesheet holds at the top by, and gives a list room at its top for: as high as the head is.
    const heads = list.querySelectorAll<HTMLElement>('[data-pinned-head]')
    expect(heads).toHaveLength(1)
    expect(heads[0].textContent).toContain(String(NAMES.length))
    const sheet = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/over.css'), 'utf8')
    const head = /\.al-pick \[data-pinned-head\] \{([^}]*)\}/.exec(sheet)?.[1]
    expect(head).toMatch(/position: sticky;/)
    expect(head).toMatch(/inset-block-start: 0;/)
    expect(head).toMatch(/block-size: 26px;/)
    expect(list.querySelectorAll('[role="option"]')).toHaveLength(NAMES.length)
  })
})

describe('PickerPanel, its place', () => {
  it('follows the bar when the panes are laid out again after the window changed size', () => {
    const watched: Element[] = []
    let laidOut: () => void = () => {}
    vi.stubGlobal(
      'ResizeObserver',
      class {
        constructor(callback: () => void) {
          laidOut = callback
        }
        observe(element: Element) {
          watched.push(element)
        }
        disconnect() {}
      },
    )
    // A window the panel has room in.
    vi.spyOn(document.documentElement, 'clientWidth', 'get').mockReturnValue(1440)
    vi.spyOn(document.documentElement, 'clientHeight', 'get').mockReturnValue(900)
    openPicker()
    const bar = screen.getByTestId('bar')
    const top = () => screen.getByTestId('panel').style.top
    const rect = (y: number) => () => ({ top: y, bottom: y + 140, left: 0, right: 800, width: 800, height: 140, x: 0, y }) as DOMRect
    // The bar keeps its size and moves when a pane over it changes its own: that pane is watched with it.
    expect(watched).toContain(bar)
    expect(watched).toContain(screen.getByTestId('field'))
    bar.getBoundingClientRect = rect(500)
    act(() => laidOut())
    expect(top()).toBe('300px')
    bar.getBoundingClientRect = rect(420)
    act(() => laidOut())
    expect(top()).toBe('220px')
  })
})

describe('PickerPanel, its cell moved or taken away while it is open', () => {
  const at = (left: number, top = 600) => () =>
    ({ top, bottom: top + 20, left, right: left + 80, width: 80, height: 20, x: left, y: top }) as DOMRect
  const drawn = (is: boolean) => () => (is ? [at(0)()] : []) as unknown as DOMRectList

  it('follows its cell when the chain is put in another order, with no scroll and no change of size', async () => {
    vi.spyOn(document.documentElement, 'clientWidth', 'get').mockReturnValue(1440)
    vi.spyOn(document.documentElement, 'clientHeight', 'get').mockReturnValue(900)
    render(<Picker />)
    const cell = screen.getByTestId('cell')
    cell.getBoundingClientRect = at(400)
    fireEvent.click(cell)
    const left = () => screen.getByTestId('panel').style.left
    expect(left()).toBe('400px')
    // Another author moves the plate: its cell stands elsewhere, and the bar's children are in another order.
    cell.getBoundingClientRect = at(900)
    const bar = screen.getByTestId('bar')
    act(() => {
      bar.insertBefore(cell, bar.firstChild)
    })
    await waitFor(() => expect(left()).toBe('900px'))
  })

  it('closes when its cell is no longer drawn, and is not put at the window’s edge', async () => {
    let laidOut: () => void = () => {}
    const watched: Element[] = []
    vi.stubGlobal(
      'ResizeObserver',
      class {
        constructor(callback: () => void) {
          laidOut = callback
        }
        observe(element: Element) {
          watched.push(element)
        }
        disconnect() {}
      },
    )
    vi.spyOn(document.documentElement, 'clientWidth', 'get').mockReturnValue(1440)
    vi.spyOn(document.documentElement, 'clientHeight', 'get').mockReturnValue(900)
    render(<Picker />)
    const cell = screen.getByTestId('cell')
    cell.getBoundingClientRect = at(400)
    cell.getClientRects = drawn(true)
    fireEvent.click(cell)
    expect(screen.getByTestId('panel').style.left).toBe('400px')
    // The cell is watched for itself: the bar folded away changes no pane's size but its own.
    expect(watched).toContain(cell)
    // Folded away with its bar by another author: no box at all.
    cell.getBoundingClientRect = at(0, 0)
    cell.getClientRects = drawn(false)
    act(() => laidOut())
    // It stays where it is for a moment, not at the window's edge, and then closes.
    expect(screen.getByTestId('panel').style.left).toBe('400px')
    await waitFor(() => expect(screen.queryByTestId('panel')).toBeNull())
  })

  it('stays when its cell is back within the moment, and in a window as narrow as a phone’s', async () => {
    let laidOut: () => void = () => {}
    vi.stubGlobal(
      'ResizeObserver',
      class {
        constructor(callback: () => void) {
          laidOut = callback
        }
        observe() {}
        disconnect() {}
      },
    )
    const width = vi.spyOn(document.documentElement, 'clientWidth', 'get').mockReturnValue(1440)
    vi.spyOn(document.documentElement, 'clientHeight', 'get').mockReturnValue(900)
    render(<Picker />)
    const cell = screen.getByTestId('cell')
    cell.getBoundingClientRect = at(400)
    cell.getClientRects = drawn(true)
    fireEvent.click(cell)
    // A window made wide again lays its bar out a moment later: the cell is gone and back.
    cell.getClientRects = drawn(false)
    act(() => laidOut())
    cell.getBoundingClientRect = at(500)
    cell.getClientRects = drawn(true)
    act(() => laidOut())
    await new Promise((done) => setTimeout(done, 400))
    expect(screen.getByTestId('panel').style.left).toBe('500px')
    // On a phone the bar folds by itself under a panel that fills the window.
    width.mockReturnValue(420)
    cell.getClientRects = drawn(false)
    act(() => laidOut())
    await new Promise((done) => setTimeout(done, 400))
    expect(screen.getByTestId('panel').style.width).toBe('420px')
  })

  it('stays open over a cell that was never laid out, as under a test that draws nothing', () => {
    let laidOut: () => void = () => {}
    vi.stubGlobal(
      'ResizeObserver',
      class {
        constructor(callback: () => void) {
          laidOut = callback
        }
        observe() {}
        disconnect() {}
      },
    )
    openPicker()
    act(() => laidOut())
    expect(screen.getByTestId('panel')).toBeTruthy()
  })
})

describe('focusCell, the focus given to a cell among a plate’s tools', () => {
  it('has the plate show its tools for as long as it takes, since what is not drawn takes no focus', () => {
    render(
      <div className="lm-plate" data-testid="plate">
        <button type="button" data-testid="save" />
      </div>,
    )
    const plate = screen.getByTestId('plate')
    const save = screen.getByTestId('save')
    let shownFor: boolean | null = null
    const focus = save.focus.bind(save)
    save.focus = () => {
      shownFor = plate.hasAttribute('data-lm-refocus')
      focus()
    }
    focusCell(save)
    expect(shownFor).toBe(true)
    expect(document.activeElement).toBe(save)
    expect(plate.hasAttribute('data-lm-refocus')).toBe(false)
    // Nothing to do for no cell.
    focusCell(null)
  })
})
