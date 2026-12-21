// @vitest-environment jsdom
//
// The shell of the right-click menus (`pages/live/context-menu.tsx`): where a
// menu is put in the page and in the window, how it takes the keyboard and
// gives it back, what shuts it, and what its rows and cells do when they are
// pressed. What a menu holds is its owner's: the stroke's menu is in
// stroke-menu.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { infoProps, resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState, type ReactNode } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import ContextMenu, {
  MENU_WIDTH,
  MenuCell,
  MenuCells,
  MenuChoice,
  MenuGroup,
  MenuItem,
  MenuNote,
  MenuSection,
  leaveMenuPartsOpen,
  menuPlace,
  type MenuAt,
} from '@/pages/live/context-menu'

import { undescribedControls } from './info-coverage'

/** Whether an element is one a browser draws: `visibility: hidden` on it or above it takes it away. */
function hidden(element: HTMLElement): boolean {
  for (let each: HTMLElement | null = element; each; each = each.parentElement) {
    if (each.style.visibility === 'hidden') return true
    if (each.style.visibility === 'visible') return false
  }
  return false
}

beforeEach(() => {
  // jsdom gives the focus to whatever asks for it. A browser gives none to an
  // element it does not draw, and a menu is not drawn until it has its place.
  const focus = HTMLElement.prototype.focus
  vi.spyOn(HTMLElement.prototype, 'focus').mockImplementation(function (this: HTMLElement, options?: FocusOptions) {
    if (!hidden(this)) focus.call(this, options)
  })
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** What the info view would say with the pointer on the element with this test id. */
function infoOf(testId: string) {
  return resolveInfo(screen.getByTestId(testId), document.body)
}

/** What a row or a cell says of itself where a test is about something else. */
const SAYS = { title: 'A row', text: 'Does one thing.' }
const AT: MenuAt = { x: 100, y: 50 }

interface Calls {
  /** What happened, in order: the menu was shut, or the row or cell of that name was picked. */
  log: string[]
  onClose: ReturnType<typeof vi.fn>
}

/** A menu with one of everything: rows, one of them held, a headed group with cells in it, and a note. */
function parts(calls: Calls) {
  const pick = (name: string) => () => calls.log.push(name)
  return (
    <>
      <MenuItem
        label="Again"
        keys="V"
        info={{ title: 'Again', text: 'Plays the sound once more.' }}
        onPick={pick('again')}
        testId="item-again"
      />
      <MenuItem
        label="Reverse"
        held="This one cannot be turned round."
        info={{ title: 'Reverse', text: 'Plays it backwards.' }}
        onPick={pick('reverse')}
        testId="item-reverse"
      />
      <MenuItem label="Delete" info={{ title: 'Delete', text: 'Takes it off.' }} onPick={pick('delete')} testId="item-delete" />
      <MenuSection title="Chords" aside="Dm F" testId="section">
        <MenuCells label="Every" testId="cells">
          <MenuCell label="1" on={false} info={{ title: 'Every pass', text: 'A new one every pass.' }} onPick={pick('one')} testId="cell-one" />
          <MenuCell label="2" on info={{ title: 'Every 2 passes', text: 'A new one every other pass.' }} onPick={pick('two')} testId="cell-two" />
          <MenuCell
            on={false}
            label="3"
            held="Three is not offered here."
            info={{ title: 'Every 3 passes', text: 'A new one every third pass.' }}
            onPick={pick('three')}
            testId="cell-three"
          />
          <MenuCell label="Done" shuts width="w-10" info={{ title: 'Done', text: 'Keeps them and shuts the menu.' }} onPick={pick('done')} testId="cell-done" />
        </MenuCells>
        <MenuNote testId="note">A pass is one time round the loop.</MenuNote>
      </MenuSection>
    </>
  )
}

/**
 * A page with a cell that opens a menu, as a page of the app holds one: open
 * until the menu asks to be shut. `themed` puts the page in the themed shell.
 */
function Page({
  calls,
  themed,
  at,
  initiallyOpen,
  children,
}: {
  calls: Calls
  themed: boolean
  at: MenuAt
  initiallyOpen: boolean
  children?: ReactNode
}) {
  const [open, setOpen] = useState(initiallyOpen)
  const page = (
    <>
      <button type="button" onClick={() => setOpen(true)} data-testid="opener" {...infoProps('Open', 'Opens the menu.')}>
        Open
      </button>
      <p data-testid="elsewhere">The rest of the page.</p>
      {open && (
        <ContextMenu
          at={at}
          label="Stroke pad"
          onClose={() => {
            calls.log.push('shut')
            calls.onClose()
            setOpen(false)
          }}
        >
          {children ?? parts(calls)}
        </ContextMenu>
      )}
    </>
  )
  return themed ? <div data-lm-theme="graphite" data-testid="shell">{page}</div> : page
}

function setup({
  themed = true,
  at = AT,
  initiallyOpen = true,
  children,
}: { themed?: boolean; at?: MenuAt; initiallyOpen?: boolean; children?: ReactNode } = {}) {
  const calls: Calls = { log: [], onClose: vi.fn() }
  const view = render(
    <Page calls={calls} themed={themed} at={at} initiallyOpen={initiallyOpen}>
      {children}
    </Page>,
  )
  return { calls, view }
}

const menu = () => screen.getByTestId('context-menu')
const isOpen = () => screen.queryByTestId('context-menu') !== null
/** A key pressed where the keyboard is; false when the menu took it for its own. */
const key = (name: string) => fireEvent.keyDown(document.activeElement ?? document.body, { key: name })
const focused = () => (document.activeElement as HTMLElement | null)?.dataset.testid

describe('menuPlace', () => {
  const size = { width: MENU_WIDTH, height: 120 }
  const window = { width: 1000, height: 800 }

  it('puts the menu\'s corner at the pointer where all of it has room there', () => {
    expect(MENU_WIDTH).toBe(280)
    expect(menuPlace({ x: 100, y: 50 }, size, window)).toEqual({ left: 100, top: 50 })
    // The last place it still fits: 4 px short of the right and bottom edges.
    expect(menuPlace({ x: 716, y: 676 }, size, window)).toEqual({ left: 716, top: 676 })
  })

  it('moves it left and up by what would hang out of the window, each way on its own', () => {
    expect(menuPlace({ x: 900, y: 50 }, size, window)).toEqual({ left: 716, top: 50 })
    expect(menuPlace({ x: 100, y: 750 }, size, window)).toEqual({ left: 100, top: 676 })
    expect(menuPlace({ x: 990, y: 790 }, size, window)).toEqual({ left: 716, top: 676 })
    // A taller menu is moved further up from the same place.
    expect(menuPlace({ x: 100, y: 750 }, { width: MENU_WIDTH, height: 300 }, window)).toEqual({ left: 100, top: 496 })
  })

  it('never puts it past the top left, even in a window smaller than the menu', () => {
    expect(menuPlace({ x: 0, y: 0 }, size, window)).toEqual({ left: 4, top: 4 })
    expect(menuPlace({ x: -20, y: -20 }, size, window)).toEqual({ left: 4, top: 4 })
    expect(menuPlace({ x: 150, y: 90 }, size, { width: 200, height: 100 })).toEqual({ left: 4, top: 4 })
  })

  it('keeps all of the menu inside the window wherever the pointer is, when the window has room for it', () => {
    for (let x = 0; x <= window.width; x += 50) {
      for (let y = 0; y <= window.height; y += 50) {
        const { left, top } = menuPlace({ x, y }, size, window)
        expect(left, `${x},${y}`).toBeGreaterThanOrEqual(4)
        expect(top, `${x},${y}`).toBeGreaterThanOrEqual(4)
        expect(left + size.width, `${x},${y}`).toBeLessThanOrEqual(window.width - 4)
        expect(top + size.height, `${x},${y}`).toBeLessThanOrEqual(window.height - 4)
        // And it is moved no further than it has to be.
        expect(left, `${x},${y}`).toBe(Math.max(4, Math.min(x, 716)))
        expect(top, `${x},${y}`).toBe(Math.max(4, Math.min(y, 676)))
      }
    }
  })
})

describe('ContextMenu, where it is put', () => {
  it('is rendered into the themed shell, not into whatever it hangs over, and is named for a screen reader', () => {
    setup()
    expect(menu().parentElement).toBe(screen.getByTestId('shell'))
    expect(screen.getByRole('menu', { name: 'Stroke pad' })).toBe(menu())
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is rendered into the body where the page has no themed shell', () => {
    const { view } = setup({ themed: false })
    expect(document.querySelector('[data-lm-theme]')).toBeNull()
    expect(menu().parentElement).toBe(document.body)
    expect(view.container.contains(menu())).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
    // It goes with the page that asked for it.
    view.unmount()
    expect(isOpen()).toBe(false)
  })

  it('goes by another test id where its owner gives it one', () => {
    const calls: Calls = { log: [], onClose: vi.fn() }
    render(
      <ContextMenu at={AT} label="Stroke pad" onClose={calls.onClose} testId="stroke-menu">
        {parts(calls)}
      </ContextMenu>,
    )
    expect(screen.getByTestId('stroke-menu').getAttribute('role')).toBe('menu')
    expect(screen.queryByTestId('context-menu')).toBeNull()
  })

  /** jsdom lays nothing out: the menu and the window are given sizes. */
  function sized(height: number) {
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(1000)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(800)
    vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
      const box = this.getAttribute('role') === 'menu' ? { width: MENU_WIDTH, height } : { width: 0, height: 0 }
      return { left: 0, top: 0, right: box.width, bottom: box.height, ...box } as DOMRect
    })
  }

  it('is as wide as every menu is, at the pointer where it has room', () => {
    sized(120)
    setup()
    expect(menu().style.width).toBe(`${MENU_WIDTH}px`)
    // Fixed to the window, since the pointer's place is the window's.
    expect(menu().className.split(' ')).toContain('fixed')
    expect({ left: menu().style.left, top: menu().style.top }).toEqual({ left: '100px', top: '50px' })
    expect(menu().style.visibility).toBe('visible')
  })

  it('is moved whole into the window when it is asked for near the bottom right corner', () => {
    sized(120)
    setup({ at: { x: 980, y: 790 } })
    expect({ left: menu().style.left, top: menu().style.top }).toEqual({ left: '716px', top: '676px' })
    expect(menu().style.visibility).toBe('visible')
  })

  it('is placed again when it is asked for somewhere else', () => {
    sized(120)
    const calls: Calls = { log: [], onClose: vi.fn() }
    const view = render(<Page calls={calls} themed at={{ x: 980, y: 790 }} initiallyOpen />)
    expect(menu().style.left).toBe('716px')
    view.rerender(<Page calls={calls} themed at={{ x: 300, y: 200 }} initiallyOpen />)
    expect({ left: menu().style.left, top: menu().style.top }).toEqual({ left: '300px', top: '200px' })
  })
})

describe('ContextMenu, the keyboard', () => {
  it('takes the focus when it opens, and gives it back to what had it when it shuts', () => {
    setup({ initiallyOpen: false })
    const opener = screen.getByTestId('opener')
    opener.focus()
    expect(document.activeElement).toBe(opener)
    fireEvent.click(opener)
    expect(document.activeElement).toBe(menu())
    key('Escape')
    expect(isOpen()).toBe(false)
    expect(document.activeElement).toBe(opener)
  })

  it('gives the focus back from a row too, when a press on it shuts the menu', () => {
    setup({ initiallyOpen: false })
    const opener = screen.getByTestId('opener')
    opener.focus()
    fireEvent.click(opener)
    key('ArrowDown')
    expect(focused()).toBe('item-again')
    fireEvent.click(screen.getByTestId('item-again'))
    expect(isOpen()).toBe(false)
    expect(document.activeElement).toBe(opener)
  })

  it('gives the focus to nothing when what had it is gone from the page by then', () => {
    /** A cell that is taken off the page by the press that opens the menu. */
    function Leaving() {
      const [open, setOpen] = useState(false)
      const [left, setLeft] = useState(false)
      return (
        <div data-lm-theme="graphite">
          {!left && (
            <button type="button" onClick={() => setOpen(true)} data-testid="opener" {...infoProps('Open', 'Opens the menu.')}>
              Open
            </button>
          )}
          <button type="button" onClick={() => setLeft(true)} data-testid="leave" {...infoProps('Leave', 'Takes the opener away.')}>
            Leave
          </button>
          {open && (
            <ContextMenu at={AT} label="Stroke pad" onClose={() => setOpen(false)}>
              <MenuItem label="Delete" info={SAYS} onPick={() => {}} testId="item-delete" />
            </ContextMenu>
          )}
        </div>
      )
    }
    render(<Leaving />)
    screen.getByTestId('opener').focus()
    fireEvent.click(screen.getByTestId('opener'))
    expect(document.activeElement).toBe(menu())
    fireEvent.click(screen.getByTestId('leave'))
    expect(screen.queryByTestId('opener')).toBeNull()
    key('Escape')
    expect(isOpen()).toBe(false)
    expect(document.activeElement).toBe(document.body)
  })

  it('is shut by Escape, which is the menu\'s alone: the page\'s own keys do not hear it', () => {
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    try {
      const { calls } = setup()
      // False: the menu took the key.
      expect(key('Escape')).toBe(false)
      expect(calls.onClose).toHaveBeenCalledTimes(1)
      expect(isOpen()).toBe(false)
      expect(heard).not.toHaveBeenCalled()
      // With no menu the key is the page's again.
      key('Escape')
      expect(heard).toHaveBeenCalledTimes(1)
    } finally {
      window.removeEventListener('keydown', heard)
    }
  })

  it('keeps the keys pressed in it from the page\'s shortcuts: Space, Delete and letters do nothing behind it', () => {
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    try {
      const { calls } = setup()
      expect(document.activeElement).toBe(menu())
      for (const name of [' ', 'Delete', 'Backspace', 'r', '0', 'v', 'Enter', 'F9', '?']) key(name)
      key('ArrowDown')
      expect(focused()).toBe('item-again')
      // From a row or a cell as well: Space there is the control's own press.
      for (const name of [' ', 'Delete', 'r']) key(name)
      fireEvent.keyDown(document.activeElement!, { key: 'k', metaKey: true })
      expect(heard).not.toHaveBeenCalled()
      // None of them shut the menu or picked anything.
      expect(calls.log).toEqual([])
      expect(isOpen()).toBe(true)
    } finally {
      window.removeEventListener('keydown', heard)
    }
  })

  it('lets undo and redo through to the page, by either platform\'s keys', () => {
    const heard = vi.fn((event: KeyboardEvent) => `${event.metaKey ? 'Meta+' : ''}${event.ctrlKey ? 'Ctrl+' : ''}${event.shiftKey ? 'Shift+' : ''}${event.key}`)
    window.addEventListener('keydown', heard)
    try {
      setup()
      const at = () => document.activeElement!
      fireEvent.keyDown(at(), { key: 'z', metaKey: true })
      fireEvent.keyDown(at(), { key: 'Z', metaKey: true, shiftKey: true })
      fireEvent.keyDown(at(), { key: 'z', ctrlKey: true })
      fireEvent.keyDown(at(), { key: 'y', ctrlKey: true })
      expect(heard.mock.results.map((each) => each.value)).toEqual(['Meta+z', 'Meta+Shift+Z', 'Ctrl+z', 'Ctrl+y'])
      // A bare z, and the key with Alt held, are not undo.
      fireEvent.keyDown(at(), { key: 'z' })
      fireEvent.keyDown(at(), { key: 'z', metaKey: true, altKey: true })
      expect(heard).toHaveBeenCalledTimes(4)
      expect(isOpen()).toBe(true)
    } finally {
      window.removeEventListener('keydown', heard)
    }
  })

  it('leaves the page its keys while the keyboard is somewhere else in the page', () => {
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    try {
      setup()
      screen.getByTestId('opener').focus()
      key(' ')
      key('r')
      expect(heard).toHaveBeenCalledTimes(2)
      expect(isOpen()).toBe(true)
    } finally {
      window.removeEventListener('keydown', heard)
    }
  })

  it('is shut by Escape from a row or a cell as well', () => {
    const { calls } = setup()
    key('End')
    expect(focused()).toBe('cell-done')
    key('Escape')
    expect(calls.log).toEqual(['shut'])
    expect(isOpen()).toBe(false)
  })

  it('is shut by Escape with the keyboard somewhere else in the page, and the page does not hear that one either', () => {
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    try {
      const { calls } = setup()
      const opener = screen.getByTestId('opener')
      opener.focus()
      expect(document.activeElement).toBe(opener)
      expect(key('Escape')).toBe(false)
      expect(calls.log).toEqual(['shut'])
      expect(isOpen()).toBe(false)
      expect(heard).not.toHaveBeenCalled()
    } finally {
      window.removeEventListener('keydown', heard)
    }
  })

  it('leaves every other key to where the keyboard is when that is not the menu', () => {
    const heard = vi.fn()
    window.addEventListener('keydown', heard)
    try {
      setup()
      screen.getByTestId('opener').focus()
      key('ArrowDown')
      key('v')
      expect(isOpen()).toBe(true)
      expect(focused()).toBe('opener')
      expect(heard).toHaveBeenCalledTimes(2)
    } finally {
      window.removeEventListener('keydown', heard)
    }
  })

  it('asks for the focus again a frame later, from a thing that took it as the menu was drawn, and gives it back to that', async () => {
    const frame = () => new Promise<void>((resolve) => requestAnimationFrame(() => resolve()))
    setup({ initiallyOpen: false })
    const opener = screen.getByTestId('opener')
    fireEvent.click(opener)
    expect(document.activeElement).toBe(menu())
    // A right-click on a button or a knob: the browser gives it the focus after the menu has asked.
    opener.focus()
    expect(document.activeElement).toBe(opener)
    await frame()
    expect(document.activeElement).toBe(menu())
    key('Escape')
    expect(isOpen()).toBe(false)
    expect(document.activeElement).toBe(opener)
  })

  it('asks once: a thing that takes the focus later keeps it', async () => {
    const frame = () => new Promise<void>((resolve) => requestAnimationFrame(() => resolve()))
    setup()
    await frame()
    expect(document.activeElement).toBe(menu())
    screen.getByTestId('opener').focus()
    await frame()
    await frame()
    expect(focused()).toBe('opener')
  })

  it('walks its rows and cells down and back up, past the ones that are held, and round at either end', () => {
    setup()
    const down: (string | undefined)[] = []
    for (let n = 0; n < 6; n += 1) {
      expect(key('ArrowDown')).toBe(false)
      down.push(focused())
    }
    // Reverse and the cell for 3 are held: the keys do not stop on them. After the last comes the first.
    expect(down).toEqual(['item-again', 'item-delete', 'cell-one', 'cell-two', 'cell-done', 'item-again'])
    const up: (string | undefined)[] = []
    for (let n = 0; n < 6; n += 1) {
      expect(key('ArrowUp')).toBe(false)
      up.push(focused())
    }
    expect(up).toEqual(['cell-done', 'cell-two', 'cell-one', 'item-delete', 'item-again', 'cell-done'])
  })

  it('starts from its first control with the down key and from its last with the up key', () => {
    setup()
    expect(document.activeElement).toBe(menu())
    key('ArrowUp')
    expect(focused()).toBe('cell-done')
    cleanup()
    setup()
    key('ArrowDown')
    expect(focused()).toBe('item-again')
  })

  it('walks a row of cells with the left and right keys, the same way', () => {
    setup()
    key('ArrowRight')
    key('ArrowRight')
    key('ArrowRight')
    expect(focused()).toBe('cell-one')
    key('ArrowRight')
    expect(focused()).toBe('cell-two')
    key('ArrowLeft')
    expect(focused()).toBe('cell-one')
  })

  it('goes to its first control with Home and to its last with End, from wherever the keys are', () => {
    setup()
    expect(key('End')).toBe(false)
    expect(focused()).toBe('cell-done')
    expect(key('Home')).toBe(false)
    expect(focused()).toBe('item-again')
    key('ArrowDown')
    key('ArrowDown')
    expect(focused()).toBe('cell-one')
    key('Home')
    expect(focused()).toBe('item-again')
    key('ArrowDown')
    key('End')
    expect(focused()).toBe('cell-done')
  })

  it('leaves every other key alone, and the arrow keys too in a menu with nothing to press', () => {
    const { calls } = setup()
    key('ArrowDown')
    // True: nothing took the key.
    expect(key('a')).toBe(true)
    expect(key('Tab')).toBe(true)
    expect(focused()).toBe('item-again')
    expect(calls.onClose).not.toHaveBeenCalled()
    cleanup()
    setup({ children: <MenuNote testId="note">Nothing can be done to this one.</MenuNote> })
    expect(key('ArrowDown')).toBe(true)
    expect(key('End')).toBe(true)
    expect(document.activeElement).toBe(menu())
  })
})

describe('ContextMenu, what shuts it', () => {
  it('is shut by a press anywhere outside it, and by nothing after that', () => {
    const { calls } = setup()
    fireEvent.pointerDown(screen.getByTestId('elsewhere'))
    expect(calls.onClose).toHaveBeenCalledTimes(1)
    expect(isOpen()).toBe(false)
    // It no longer listens to the page.
    fireEvent.pointerDown(screen.getByTestId('elsewhere'))
    fireEvent.contextMenu(screen.getByTestId('elsewhere'))
    fireEvent(window, new Event('resize'))
    expect(calls.onClose).toHaveBeenCalledTimes(1)
  })

  it('is shut by a press on the page itself, where nothing is', () => {
    const { calls } = setup()
    fireEvent.pointerDown(document.body)
    expect(calls.onClose).toHaveBeenCalledTimes(1)
  })

  it('stays open under a press inside it: on a row, a cell, a heading or a note', () => {
    const { calls } = setup()
    for (const id of ['item-again', 'item-reverse', 'cell-one', 'cell-three', 'section', 'section-aside', 'cells', 'note']) {
      fireEvent.pointerDown(screen.getByTestId(id))
      expect(calls.onClose, id).not.toHaveBeenCalled()
    }
    fireEvent.pointerDown(menu())
    expect(calls.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
  })

  it('is shut by a right-click outside it, which is another menu or the browser\'s own', () => {
    const { calls } = setup()
    // True: the right-click is left to whatever it was on.
    expect(fireEvent.contextMenu(screen.getByTestId('elsewhere'))).toBe(true)
    expect(calls.onClose).toHaveBeenCalledTimes(1)
    expect(isOpen()).toBe(false)
  })

  it('stays open under a right-click inside it, and keeps the browser\'s menu off itself', () => {
    const { calls } = setup()
    // False: the browser's menu is not opened over this one.
    expect(fireEvent.contextMenu(screen.getByTestId('item-again'))).toBe(false)
    expect(fireEvent.contextMenu(screen.getByTestId('note'))).toBe(false)
    expect(calls.onClose).not.toHaveBeenCalled()
    expect(calls.log).toEqual([])
    expect(isOpen()).toBe(true)
  })

  it('is shut when the window is resized, and when it loses the focus', () => {
    const resized = setup()
    fireEvent(window, new Event('resize'))
    expect(resized.calls.onClose).toHaveBeenCalledTimes(1)
    expect(isOpen()).toBe(false)
    cleanup()
    const left = setup()
    fireEvent.blur(window)
    expect(left.calls.onClose).toHaveBeenCalledTimes(1)
    expect(isOpen()).toBe(false)
  })

  it('asks the owner it has now to shut it, not the one it was opened with', () => {
    const first = vi.fn()
    const second = vi.fn()
    const view = render(
      <ContextMenu at={AT} label="Stroke pad" onClose={first}>
        <MenuItem label="Delete" info={SAYS} onPick={() => {}} testId="item-delete" />
      </ContextMenu>,
    )
    view.rerender(
      <ContextMenu at={AT} label="Stroke pad" onClose={second}>
        <MenuItem label="Delete" info={SAYS} onPick={() => {}} testId="item-delete" />
      </ContextMenu>,
    )
    fireEvent.pointerDown(document.body)
    expect(first).not.toHaveBeenCalled()
    expect(second).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('item-delete'))
    expect(first).not.toHaveBeenCalled()
    expect(second).toHaveBeenCalledTimes(2)
  })
})

// A menu a finger's long press asked for opens under the finger, which is
// still down. Its lift is no press on what the menu put there, and the
// browser's own word of the long press, where it comes late, is no right-click.
describe('ContextMenu, opened under a finger that is still down', () => {
  /** A click as a pointer makes it: counted, where the keyboard's is not. */
  const lift = (testId: string) => fireEvent.click(screen.getByTestId(testId), { detail: 1 })
  /** The browser's word of a finger's long press, on this element. False when the menu kept the browser's own off. */
  const longPress = (on: Element) =>
    fireEvent(on, new PointerEvent('contextmenu', { bubbles: true, cancelable: true, pointerId: 7, pointerType: 'touch' }))

  it('presses nothing when the finger lifts on a row or a cell: its press did not begin in the menu', () => {
    const { calls } = setup()
    for (const id of ['item-again', 'item-delete', 'cell-one', 'cell-done']) {
      // False: the click is taken, so nothing behind the menu hears it either.
      expect(lift(id), id).toBe(false)
    }
    expect(calls.log).toEqual([])
    expect(calls.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
  })

  it('presses nothing under a click that says a finger made it, which need not be counted', () => {
    const { calls } = setup()
    // As Chromium sends the lift of a finger that was down a while: a pointer's click with a count of none.
    const lifted = (testId: string) =>
      fireEvent(
        screen.getByTestId(testId),
        new PointerEvent('click', { bubbles: true, cancelable: true, pointerId: 7, pointerType: 'touch', detail: 0 }),
      )
    expect(lifted('item-again')).toBe(false)
    expect(lifted('cell-one')).toBe(false)
    expect(calls.log).toEqual([])
    expect(isOpen()).toBe(true)
    // The same click after a press in the menu is a tap.
    fireEvent.pointerDown(screen.getByTestId('cell-one'))
    expect(lifted('cell-one')).toBe(true)
    expect(calls.log).toEqual(['one'])
    // And the keyboard's, which names no pointer, needs no press.
    fireEvent(screen.getByTestId('cell-two'), new PointerEvent('click', { bubbles: true, cancelable: true, pointerType: '', detail: 0 }))
    expect(calls.log).toEqual(['one', 'two'])
  })

  it('takes the next press, which begins in the menu, and every press after it', () => {
    const { calls } = setup()
    lift('cell-one')
    for (const id of ['cell-one', 'cell-two']) {
      fireEvent.pointerDown(screen.getByTestId(id))
      expect(lift(id), id).toBe(true)
    }
    expect(calls.log).toEqual(['one', 'two'])
    fireEvent.pointerDown(screen.getByTestId('item-delete'))
    lift('item-delete')
    expect(calls.log).toEqual(['one', 'two', 'shut', 'delete'])
  })

  it('asks a press of each click: one press does not let a second lift through', () => {
    const { calls } = setup()
    fireEvent.pointerDown(screen.getByTestId('cell-one'))
    lift('cell-one')
    lift('cell-two')
    expect(calls.log).toEqual(['one'])
  })

  it('tells the opening finger\'s lift from a second finger at work in the menu: each lift says whose click follows', () => {
    const { calls } = setup()
    const OPENER = { pointerType: 'touch', pointerId: 7 }
    const SECOND = { pointerType: 'touch', pointerId: 8 }
    // A second finger presses a cell and stays down.
    fireEvent.pointerDown(screen.getByTestId('cell-two'), SECOND)
    // The finger that opened the menu lifts over a row: its click is nobody's, though a press is held in the menu.
    fireEvent.pointerUp(screen.getByTestId('item-again'), OPENER)
    expect(lift('item-again')).toBe(false)
    expect(calls.log).toEqual([])
    // The second finger lifts: its click is its own.
    fireEvent.pointerUp(screen.getByTestId('cell-two'), SECOND)
    expect(lift('cell-two')).toBe(true)
    expect(calls.log).toEqual(['two'])
    expect(isOpen()).toBe(true)
  })

  it('keeps the opening finger\'s lift in mind when another presses before its click comes', () => {
    const { calls } = setup()
    const OPENER = { pointerType: 'touch', pointerId: 7 }
    const SECOND = { pointerType: 'touch', pointerId: 8 }
    // The opener has lifted over a cell, and its click is still on its way when a second finger presses a row.
    fireEvent.pointerUp(screen.getByTestId('cell-one'), OPENER)
    fireEvent.pointerDown(screen.getByTestId('item-again'), SECOND)
    expect(lift('cell-one')).toBe(false)
    expect(calls.log).toEqual([])
    // The second finger's own lift and click are its own.
    fireEvent.pointerUp(screen.getByTestId('item-again'), SECOND)
    expect(lift('item-again')).toBe(true)
    expect(calls.log).toEqual(['shut', 'again'])
  })

  it('reads a lift wherever it lands: the opening finger that has slid off the menu makes no click of the next tap either', () => {
    const { calls } = setup()
    const OPENER = { pointerType: 'touch', pointerId: 7 }
    const TAP = { pointerType: 'touch', pointerId: 9 }
    // Lifted out on the page, where no click reaches the menu.
    fireEvent.pointerUp(screen.getByTestId('elsewhere'), OPENER)
    // A tap in the menu afterwards is a press, a lift and a click of its own.
    fireEvent.pointerDown(screen.getByTestId('cell-one'), TAP)
    fireEvent.pointerUp(screen.getByTestId('cell-one'), TAP)
    expect(lift('cell-one')).toBe(true)
    expect(calls.log).toEqual(['one'])
  })

  it('forgets a press the system takes back: the opening finger\'s lift after it still presses nothing', () => {
    const { calls } = setup()
    fireEvent.pointerDown(screen.getByTestId('cell-two'), { pointerType: 'touch', pointerId: 8 })
    fireEvent.pointerCancel(screen.getByTestId('cell-two'), { pointerType: 'touch', pointerId: 8 })
    fireEvent.pointerUp(screen.getByTestId('item-again'), { pointerType: 'touch', pointerId: 7 })
    expect(lift('item-again')).toBe(false)
    // And with no lift said at all, as in a browser that says none.
    expect(lift('item-again')).toBe(false)
    expect(calls.log).toEqual([])
  })

  it('takes a mouse as it always did: press, lift and click in the menu, time after time', () => {
    const { calls } = setup()
    const MOUSE = { pointerType: 'mouse', pointerId: 1 }
    for (const id of ['cell-one', 'cell-two', 'cell-one']) {
      fireEvent.pointerDown(screen.getByTestId(id), MOUSE)
      fireEvent.pointerUp(screen.getByTestId(id), MOUSE)
      expect(lift(id), id).toBe(true)
    }
    expect(calls.log).toEqual(['one', 'two', 'one'])
    // The right button's own lift after a right-click that opened the menu makes no click, and changes nothing.
    fireEvent.pointerUp(screen.getByTestId('item-again'), { ...MOUSE, button: 2 })
    fireEvent.pointerDown(screen.getByTestId('item-delete'), MOUSE)
    fireEvent.pointerUp(screen.getByTestId('item-delete'), MOUSE)
    lift('item-delete')
    expect(calls.log).toEqual(['one', 'two', 'one', 'shut', 'delete'])
  })

  it('takes a press that began on one control and was let go on it from anywhere in the menu', () => {
    const { calls } = setup()
    // The press lands on the heading; the click is the cell's (a hand that slid, or a test's shorthand).
    fireEvent.pointerDown(screen.getByTestId('section'))
    lift('cell-two')
    expect(calls.log).toEqual(['two'])
  })

  it('still takes Return and Space on a control, which are clicks with no press and no count', () => {
    const { calls } = setup()
    lift('cell-one')
    fireEvent.click(screen.getByTestId('cell-one'))
    fireEvent.click(screen.getByTestId('cell-two'), { detail: 0 })
    expect(calls.log).toEqual(['one', 'two'])
  })

  it('stays open when the browser says the long press after it is open, on what the finger first touched', () => {
    const { calls } = setup()
    // False: the browser's own menu, or its selection, is kept off.
    expect(longPress(screen.getByTestId('elsewhere'))).toBe(false)
    expect(longPress(document.body)).toBe(false)
    expect(longPress(screen.getByTestId('item-again'))).toBe(false)
    expect(calls.onClose).not.toHaveBeenCalled()
    expect(calls.log).toEqual([])
    expect(isOpen()).toBe(true)
    // A mouse's right-click out there is still another menu.
    fireEvent(
      screen.getByTestId('elsewhere'),
      new PointerEvent('contextmenu', { bubbles: true, cancelable: true, pointerId: 1, pointerType: 'mouse', button: 2 }),
    )
    expect(calls.onClose).toHaveBeenCalledTimes(1)
  })
})

describe('MenuItem', () => {
  it('shuts the menu and then does its one thing, in that order', () => {
    const { calls } = setup()
    fireEvent.click(screen.getByTestId('item-delete'))
    expect(calls.log).toEqual(['shut', 'delete'])
    expect(isOpen()).toBe(false)
  })

  it('says its name on the left and its key on the right, and is a row of the menu to a screen reader', () => {
    setup()
    const again = screen.getByTestId('item-again') as HTMLButtonElement
    expect(again.getAttribute('role')).toBe('menuitem')
    expect([...again.children].map((part) => part.textContent)).toEqual(['Again', 'V'])
    expect(again.disabled).toBe(false)
    expect(again.title).toBe('')
    // One with no key says its name alone.
    expect([...screen.getByTestId('item-delete').children].map((part) => part.textContent)).toEqual(['Delete'])
    expect(infoOf('item-again')).toEqual({ title: 'Again', text: 'Plays the sound once more.' })
  })

  it('cannot be pressed while it is held, and says why in its title and in the info view', () => {
    const { calls } = setup()
    const reverse = screen.getByTestId('item-reverse') as HTMLButtonElement
    expect(reverse.disabled).toBe(true)
    expect(reverse.title).toBe('This one cannot be turned round.')
    // Under its own name: the reason stands where what it does would.
    expect(infoOf('item-reverse')).toEqual({ title: 'Reverse', text: 'This one cannot be turned round.' })
    fireEvent.click(reverse)
    expect(calls.log).toEqual([])
    expect(isOpen()).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('MenuCell', () => {
  it('leaves the menu open for the next press, and does its thing each time', () => {
    const { calls } = setup()
    fireEvent.click(screen.getByTestId('cell-one'))
    fireEvent.click(screen.getByTestId('cell-two'))
    fireEvent.click(screen.getByTestId('cell-one'))
    expect(calls.log).toEqual(['one', 'two', 'one'])
    expect(calls.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
  })

  it('shuts the menu first where it says it shuts', () => {
    const { calls } = setup()
    fireEvent.click(screen.getByTestId('cell-done'))
    expect(calls.log).toEqual(['shut', 'done'])
    expect(isOpen()).toBe(false)
  })

  it('says which of its row is the one chosen, to the eye and to a screen reader', () => {
    setup()
    const checked = (id: string) => screen.getByTestId(id).getAttribute('aria-checked')
    expect(checked('cell-two')).toBe('true')
    expect(screen.getByTestId('cell-two').className).toContain('al-menu__cell--on')
    for (const id of ['cell-one', 'cell-three']) {
      expect(checked(id), id).toBe('false')
      expect(screen.getByTestId(id).className, id).not.toContain('al-menu__cell--on')
      expect(screen.getByTestId(id).getAttribute('role'), id).toBe('menuitemradio')
    }
    // A cell that does a thing is no choice: it is not said to be chosen or not.
    expect(checked('cell-done')).toBeNull()
    expect(screen.getByTestId('cell-done').getAttribute('role')).toBe('menuitem')
    expect(screen.getByTestId('cell-done').className).not.toContain('al-menu__cell--on')
    expect(screen.getByTestId('cell-one').textContent).toBe('1')
  })

  it('takes an equal share of its row unless it is given a width', () => {
    setup()
    expect(screen.getByTestId('cell-one').className).toContain('flex-1')
    expect(screen.getByTestId('cell-done').className).toContain('w-10')
    expect(screen.getByTestId('cell-done').className).not.toContain('flex-1')
  })

  it('cannot be pressed while it is held, and says why in its title and in the info view', () => {
    const { calls } = setup()
    const three = screen.getByTestId('cell-three') as HTMLButtonElement
    expect(three.disabled).toBe(true)
    expect(three.title).toBe('Three is not offered here.')
    expect(infoOf('cell-three')).toEqual({ title: 'Every 3 passes', text: 'Three is not offered here.' })
    expect(infoOf('cell-one')).toEqual({ title: 'Every pass', text: 'A new one every pass.' })
    fireEvent.click(three)
    expect(calls.log).toEqual([])
  })
})

describe('MenuSection, MenuCells and MenuNote', () => {
  it('head a group by its name, with what is said beside it, and say what a row of cells sets', () => {
    setup()
    const section = screen.getByTestId('section')
    expect(section.getAttribute('role')).toBe('group')
    expect(section.getAttribute('aria-label')).toBe('Chords')
    expect(section.firstElementChild?.textContent).toBe('ChordsDm F')
    expect(screen.getByTestId('section-aside').textContent).toBe('Dm F')
    // The word before the cells, then the cells in order.
    expect([...screen.getByTestId('cells').children].map((part) => part.textContent)).toEqual(['Every', '1', '2', '3', 'Done'])
    expect(screen.getByTestId('note').textContent).toBe('A pass is one time round the loop.')
    expect(section.contains(screen.getByTestId('note'))).toBe(true)
  })

  it('say nothing beside a heading that has nothing said beside it, and no word before cells that have none', () => {
    setup({
      children: (
        <MenuSection title="Chords" testId="section">
          <MenuCells testId="cells">
            <MenuCell label="1" info={SAYS} onPick={() => {}} testId="cell-one" />
          </MenuCells>
        </MenuSection>
      ),
    })
    expect(screen.queryByTestId('section-aside')).toBeNull()
    expect(screen.getByTestId('section').firstElementChild?.textContent).toBe('Chords')
    expect([...screen.getByTestId('cells').children].map((part) => part.textContent)).toEqual(['1'])
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('MenuSection that folds, MenuGroup and MenuChoice', () => {
  beforeEach(() => leaveMenuPartsOpen([]))
  const SAYS_FOLD = { title: 'Chords', text: 'Opens and shuts the chords.' }
  const folded = (picked: (name: string) => void = () => {}) => (
    <>
      <MenuGroup>
        <MenuItem label="Again" info={SAYS} onPick={() => {}} testId="item-again" />
      </MenuGroup>
      <MenuGroup ends>
        <MenuSection title="Chords" aside="Dm F" fold={{ id: 'a part', info: SAYS_FOLD }} testId="section">
          <MenuChoice label="Rising" on info={{ title: 'Rising', text: 'From the lowest note up.' }} onPick={() => picked('rising')} testId="choice-rising" />
          <MenuChoice label="Falling" on={false} info={{ title: 'Falling', text: 'From the highest note down.' }} onPick={() => picked('falling')} testId="choice-falling" />
        </MenuSection>
      </MenuGroup>
    </>
  )

  it('is one row until it is pressed, which leaves the menu open and shows what it holds', () => {
    const { calls } = setup({ children: folded() })
    const row = screen.getByTestId('section-fold')
    expect(row.getAttribute('aria-expanded')).toBe('false')
    expect(row.textContent).toBe('ChordsDm F')
    expect(screen.queryByTestId('choice-rising')).toBeNull()
    expect(infoOf('section-fold')).toEqual(SAYS_FOLD)
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.click(row)
    expect(row.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByTestId('section').contains(screen.getByTestId('choice-rising'))).toBe(true)
    expect(calls.log).toEqual([])
    expect(isOpen()).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is walked past while it is shut, and into once it is open', () => {
    setup({ children: folded() })
    key('ArrowDown')
    key('ArrowDown')
    expect(focused()).toBe('section-fold')
    key('ArrowDown')
    expect(focused()).toBe('item-again')
    key('ArrowUp')
    fireEvent.click(document.activeElement!)
    key('ArrowDown')
    expect(focused()).toBe('choice-rising')
  })

  it('marks the one that is chosen, and leaves the menu open under a press', () => {
    leaveMenuPartsOpen(['a part'])
    const picked: string[] = []
    const { calls } = setup({ children: folded((name) => picked.push(name)) })
    const [rising, falling] = [screen.getByTestId('choice-rising'), screen.getByTestId('choice-falling')]
    expect([rising, falling].map((each) => each.getAttribute('role'))).toEqual(['menuitemradio', 'menuitemradio'])
    expect([rising, falling].map((each) => each.getAttribute('aria-checked'))).toEqual(['true', 'false'])
    // To the eye the mark is what says so: the other row keeps its room, so the names stand in one line.
    expect([rising, falling].map((each) => each.querySelectorAll('.al-menu__mark path').length)).toEqual([1, 0])
    expect([rising, falling].map((each) => each.querySelectorAll('.al-menu__mark').length)).toEqual([1, 1])
    fireEvent.click(falling)
    expect(picked).toEqual(['falling'])
    expect(calls.log).toEqual([])
    expect(isOpen()).toBe(true)
  })
})
