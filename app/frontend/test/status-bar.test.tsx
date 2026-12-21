// @vitest-environment jsdom
//
// The status bar at the foot of the shell: the info view's switch, Find, the
// hint for the tool in hand, and the Perform and Mix switches, with the
// readouts and the mapping modes it is handed in between.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { shortcutLabel } from '@/pages/live/keymap'
import HintedStatusBar from '@/pages/live/hinted-status-bar'
import { TOOL_HINTS, toolHint, type StrokeHover } from '@/pages/live/paint-tools'
import type { Proposal } from '@/pages/live/proposals'
import StatusBar from '@/pages/live/status-bar'
import { createValueStore } from '@/pages/live/value-store'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

/** What the info view would say with the pointer on the element with this test id. */
function infoOf(testId: string) {
  return resolveInfo(screen.getByTestId(testId), document.body)
}

function bar(overrides: Partial<ComponentProps<typeof StatusBar>> = {}) {
  const props: ComponentProps<typeof StatusBar> = {
    infoView: false,
    onInfoViewChange: vi.fn(),
    onFind: vi.fn(),
    hint: TOOL_HINTS.select,
    hintIsHover: false,
    mixShown: false,
    onMixShownChange: vi.fn(),
    performShown: false,
    performing: false,
    onPerformShownChange: vi.fn(),
    children: <span data-testid="readouts" />,
    ...overrides,
  }
  render(<StatusBar {...props} />)
  return props
}

describe('StatusBar', () => {
  it('is one row at the foot: Info, Find, the hint, what it is handed, then Perform and Mix last', () => {
    bar()
    const row = screen.getByTestId('status-bar').firstElementChild!
    expect([...row.children].map((cell) => (cell as HTMLElement).dataset.testid)).toEqual([
      'info-toggle',
      'find-toggle',
      'tool-hint',
      'readouts',
      'perform-toggle',
      'mixer-toggle',
    ])
    // Its panels have no room under it: they open upward.
    expect(screen.getByTestId('status-bar').dataset.panels).toBe('up')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('puts what it is handed for the view before Perform and Mix, which are a group of their own', () => {
    for (const view of [<button key="view" type="button" className="al-cell al-gap" data-testid="view-cell" />, undefined]) {
      bar({ view })
      const row = screen.getByTestId('status-bar').firstElementChild!
      expect([...row.children].map((cell) => (cell as HTMLElement).dataset.testid).slice(view ? -4 : -3)).toEqual([
        'readouts',
        ...(view ? ['view-cell'] : []),
        'perform-toggle',
        'mixer-toggle',
      ])
      expect(screen.getByTestId('perform-toggle').classList.contains('al-gap')).toBe(true)
      expect(screen.getByTestId('mixer-toggle').classList.contains('al-gap')).toBe(false)
      cleanup()
    }
  })

  it('shows and hides the info view', () => {
    const props = bar()
    const cell = screen.getByTestId('info-toggle')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(infoOf('info-toggle')?.text).toMatch(/^Shows a box in the bottom left corner/)
    fireEvent.click(cell)
    expect(props.onInfoViewChange).toHaveBeenCalledWith(true)
    cleanup()
    const shown = bar({ infoView: true })
    expect(screen.getByTestId('info-toggle').className).toContain('al-cell--on')
    expect(infoOf('info-toggle')?.text).toMatch(/^Hides the box/)
    fireEvent.click(screen.getByTestId('info-toggle'))
    expect(shown.onInfoViewChange).toHaveBeenCalledWith(false)
  })

  it('opens Find, and names its key', () => {
    const props = bar()
    const cell = screen.getByTestId('find-toggle')
    expect(cell.textContent).toBe(`Find${shortcutLabel('overlay.palette')}`)
    expect(infoOf('find-toggle')).toMatchObject({
      title: 'Find',
      text: expect.stringMatching(/^Opens a list of everything the app does.*\nKey: /s),
    })
    fireEvent.click(cell)
    expect(props.onFind).toHaveBeenCalledTimes(1)
  })
})

describe('StatusBar hint', () => {
  /** The bar with its line, as the page draws it. */
  function hinted(overrides: Partial<ComponentProps<typeof HintedStatusBar>> = {}) {
    render(
      <HintedStatusBar
        infoView
        infoShown
        says={null}
        tool="select"
        strokeHover={createValueStore<StrokeHover | null>(null)}
        proposalHover={createValueStore<Proposal | null>(null)}
        hasBrush={false}
        pencil={false}
        onInfoViewChange={vi.fn()}
        onFind={vi.fn()}
        mixShown={false}
        onMixShownChange={vi.fn()}
        performShown={false}
        performing={false}
        onPerformShownChange={vi.fn()}
        {...overrides}
      />,
    )
    return screen.getByTestId('tool-hint').firstElementChild
  }

  it('leaves what the tool does to the info view while that is on screen, and to nothing else', () => {
    expect(hinted()?.className).toBe('sr-only')
    cleanup()
    // Switched on beside a folded bar it has no room to say anything.
    expect(hinted({ infoShown: false })?.className).toContain('truncate')
    cleanup()
    // What was just done, and the part of a stroke under the pointer, are said here alone.
    expect(hinted({ says: 'Undid the last stroke.' })?.className).toContain('truncate')
    cleanup()
    expect(hinted({ strokeHover: createValueStore<StrokeHover | null>('fade-in') })?.className).toContain('truncate')
  })

  it('still has the line read out where the info view shows it', () => {
    bar({ hintIsSaid: true })
    const hint = screen.getByTestId('tool-hint')
    expect(hint.textContent).toBe(TOOL_HINTS.select)
    expect(hint.getAttribute('aria-live')).toBe('polite')
    expect(hint.firstElementChild?.className).toBe('sr-only')
  })

  it('shows what the tool does and reads it out when it changes', () => {
    bar()
    const hint = screen.getByTestId('tool-hint')
    expect(hint.textContent).toBe(TOOL_HINTS.select)
    expect(hint.getAttribute('aria-live')).toBe('polite')
    // Cut short by a narrow bar, the whole line is still there to read.
    expect(hint.getAttribute('title')).toBe(TOOL_HINTS.select)
    expect(hint.firstElementChild?.className).toContain('truncate')
    // With no room for a few words it says nothing, sooner than one letter.
    expect(hint.firstElementChild?.className).toContain('@max-[79px]:hidden')
    expect(infoOf('tool-hint')?.title).toBe('Hint')
  })

  it('shows what is under the pointer without reading every move out', () => {
    bar({ hint: toolHint('select', 'fade-in'), hintIsHover: true })
    const hint = screen.getByTestId('tool-hint')
    expect(hint.textContent).toBe('Drag to fade in. Double-click resets.')
    expect(hint.getAttribute('aria-live')).toBe('off')
  })
})

describe('StatusBar with a line from the agent', () => {
  it('shows the line where the hint was, between Find and what it is handed', () => {
    bar({ agentLine: <div data-testid="agent-line" /> })
    const row = screen.getByTestId('status-bar').firstElementChild!
    expect([...row.children].map((cell) => (cell as HTMLElement).dataset.testid)).toEqual([
      'info-toggle',
      'find-toggle',
      'agent-line',
      'readouts',
      'perform-toggle',
      'mixer-toggle',
    ])
    expect(screen.queryByTestId('tool-hint')).toBeNull()
  })
})

describe('StatusBar switches', () => {
  it('are switches of the view, which say that they are on by their ink alone; Find is a press and no switch', () => {
    bar()
    for (const id of ['info-toggle', 'mixer-toggle', 'perform-toggle']) expect(screen.getByTestId(id).hasAttribute('data-view-switch'), id).toBe(true)
    expect(screen.getByTestId('find-toggle').hasAttribute('data-view-switch')).toBe(false)
  })
})

describe('StatusBar Mix cell', () => {
  it('asks for the mix in the bottom bar, names its key, and is not lit while the mix is not on screen', () => {
    const props = bar()
    const cell = screen.getByTestId('mixer-toggle')
    expect(cell.textContent).toBe('Mix')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(cell.className).not.toContain('al-cell--on')
    expect(infoOf('mixer-toggle')?.text).toMatch(/^Shows the mix in the bottom bar/)
    // The key is the keymap's, so the cell follows it when it moves.
    expect(cell.title).toContain(`(${shortcutLabel('view.mixer')})`)
    expect(infoOf('mixer-toggle')?.text).toContain(`Key: ${shortcutLabel('view.mixer')}.`)
    fireEvent.click(cell)
    expect(props.onMixShownChange).toHaveBeenCalledWith(true)
  })

  it('is lit while the mix shows, and a click puts the bar back as it was', () => {
    const props = bar({ mixShown: true })
    const cell = screen.getByTestId('mixer-toggle')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(cell.className).toContain('al-cell--on')
    expect(cell.title).toMatch(/^Show the bottom bar as it was before/)
    expect(infoOf('mixer-toggle')?.text).toMatch(/the bar is as it was before the mix was asked for/)
    fireEvent.click(cell)
    expect(props.onMixShownChange).toHaveBeenCalledWith(false)
  })
})

describe('StatusBar Perform cell', () => {
  it('asks for the perform deck in the bottom bar, and names its key', () => {
    const props = bar()
    const cell = screen.getByTestId('perform-toggle')
    expect(cell.textContent).toBe('Perform')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(cell.className).not.toContain('al-cell--on')
    expect(cell.getAttribute('title')).toContain(`(${shortcutLabel('view.perform')})`)
    expect(infoOf('perform-toggle')).toMatchObject({
      title: 'Perform',
      text: expect.stringMatching(/^Shows the perform deck in the bottom bar.*not written to it\.\nKey: /s),
    })
    // Nothing is being performed: no dot, and no word about one.
    expect(cell.dataset.performing).toBeUndefined()
    expect(cell.querySelector('.al-perform-dot')).toBeNull()
    expect(infoOf('perform-toggle')?.text).not.toMatch(/The dot/)
    fireEvent.click(cell)
    expect(props.onPerformShownChange).toHaveBeenCalledWith(true)
  })

  it('is lit while the deck shows, and a click gives the bottom bar back as it was', () => {
    const props = bar({ performShown: true })
    const cell = screen.getByTestId('perform-toggle')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(cell.className).toContain('al-cell--on')
    expect(infoOf('perform-toggle')?.text).toMatch(/shows the chain or the mix again, and what is being performed goes on/)
    fireEvent.click(cell)
    expect(props.onPerformShownChange).toHaveBeenCalledWith(false)
  })

  it('carries a dot while something is being performed, whatever the bottom bar shows', () => {
    bar({ performing: true })
    const cell = screen.getByTestId('perform-toggle')
    expect(cell.dataset.performing).toBe('')
    expect(cell.querySelector('.al-perform-dot')?.getAttribute('aria-hidden')).toBe('true')
    // The dot is no part of its name.
    expect(cell.textContent).toBe('Perform')
    expect(infoOf('perform-toggle')?.text).toMatch(/The dot says something is being performed now/)
  })
})
