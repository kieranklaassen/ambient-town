// @vitest-environment jsdom
import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { HELD_ATTR, HELD_LEAVES, HELD_VAR, heldOffsets, holdDrawerFoot } from './drawer-foot'
import { PICKER_PHONE_WIDTH } from './picker'

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../../entrypoints/application.css'), 'utf8')
const look = readFileSync(join(here, '../../pro/look/browser.css'), 'utf8')
const over = readFileSync(join(here, '../../pro/look/over.css'), 'utf8')
/** What every rule of the browser's sheet for the drawer starts with. */
const DRAWER = '.workstation-shell.sg-grid > .al-browser.al-drawer'

/** The body of the rule of the browser's sheet whose selector is exactly `selector`, at the start of a line. */
function block(selector: string): string {
  const escaped = selector.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
  const match = new RegExp(`(?:^|\\n)${escaped}\\s*\\{([^}]*)\\}`).exec(look)
  if (!match) throw new Error(`no ${selector} block`)
  return match[1]
}

describe('what the drawer holds at its foot', () => {
  // The Effects list on a phone of 360 by 740 with the Mix open: the list's four rows, a note of three lines, the foot.
  it('keeps each block clear of the ones under it', () => {
    expect(heldOffsets([80, 60, 78], 276)).toEqual([138, 78, 0])
    expect(heldOffsets([80, 58], 276)).toEqual([58, 0])
    expect(heldOffsets([200], 276)).toEqual([0])
  })

  it('holds nothing in a drawer the blocks would all but fill', () => {
    // A phone of 320 by 568 with the Mix open leaves the drawer 136px.
    expect(heldOffsets([80, 60, 78], 136)).toEqual([])
    expect(heldOffsets([80, 60, 78], 218 + HELD_LEAVES - 1)).toEqual([])
    expect(heldOffsets([80, 60, 78], 218 + HELD_LEAVES)).toEqual([138, 78, 0])
  })
})

describe('the pane tells its blocks', () => {
  const observers: { fire: () => void }[] = []
  class FakeResizeObserver {
    constructor(private readonly run: () => void) {
      observers.push({ fire: () => this.run() })
    }
    observe() {}
    disconnect() {}
  }

  function pane(className: string, room: number, heights: number[]) {
    const el = document.createElement('aside')
    el.className = className
    Object.defineProperty(el, 'clientHeight', { value: room, configurable: true })
    // What is in it: 100px of search, chips and kinds over the list, then the list and what stands under it.
    Object.defineProperty(el, 'scrollHeight', { value: 100 + heights.reduce((sum, height) => sum + height, 0), configurable: true })
    const tall = (tag: string, name: string, height: number) => {
      const child = document.createElement(tag)
      child.className = name
      Object.defineProperty(child, 'offsetHeight', { value: height, configurable: true })
      el.append(child)
      return child
    }
    tall('div', 'al-search', 20)
    const list = tall('div', 'al-list', heights[0])
    const note = tall('p', '', heights[1])
    const foot = tall('div', '', heights[2])
    const splitter = tall('button', '', room)
    return { el, list, note, foot, splitter }
  }

  afterEach(() => {
    vi.unstubAllGlobals()
    observers.length = 0
  })

  it('as a drawer with too little height: the list, the note and the foot, and not the splitter nor what is over the list', () => {
    vi.stubGlobal('ResizeObserver', FakeResizeObserver)
    const { el, list, note, foot, splitter } = pane('al-browser al-drawer', 276, [80, 60, 78])
    const stop = holdDrawerFoot(el)
    expect(el.hasAttribute(HELD_ATTR)).toBe(true)
    expect(list.style.getPropertyValue(HELD_VAR)).toBe('138px')
    expect(note.style.getPropertyValue(HELD_VAR)).toBe('78px')
    expect(foot.style.getPropertyValue(HELD_VAR)).toBe('0px')
    expect(splitter.style.getPropertyValue(HELD_VAR)).toBe('')
    expect(el.firstElementChild!.getAttribute('style')).toBeNull()

    // The bar is dragged up and the drawer is too low to hold them: they are let go.
    Object.defineProperty(el, 'clientHeight', { value: 136, configurable: true })
    observers.forEach((observer) => observer.fire())
    expect(el.hasAttribute(HELD_ATTR)).toBe(false)
    expect(list.style.getPropertyValue(HELD_VAR)).toBe('')
    expect(foot.style.getPropertyValue(HELD_VAR)).toBe('')

    // Back at its height it holds them again, and put away it lets go.
    Object.defineProperty(el, 'clientHeight', { value: 276, configurable: true })
    observers.forEach((observer) => observer.fire())
    expect(el.hasAttribute(HELD_ATTR)).toBe(true)
    expect(list.style.getPropertyValue(HELD_VAR)).toBe('138px')
    stop?.()
    expect(el.hasAttribute(HELD_ATTR)).toBe(false)
  })

  it('as a drawer with room for everything: nothing', () => {
    vi.stubGlobal('ResizeObserver', FakeResizeObserver)
    // A phone of 390 by 844 with the chain open: the list takes what the rest leaves, and nothing runs over.
    const { el, list, foot } = pane('al-browser al-drawer', 476, [238, 60, 78])
    holdDrawerFoot(el)
    expect(el.hasAttribute(HELD_ATTR)).toBe(false)
    expect(list.getAttribute('style')).toBeNull()
    expect(foot.getAttribute('style')).toBeNull()
  })

  it('as a pane beside the field: nothing', () => {
    vi.stubGlobal('ResizeObserver', FakeResizeObserver)
    const { el, list, foot } = pane('al-browser', 100, [80, 60, 78])
    holdDrawerFoot(el)
    expect(el.hasAttribute(HELD_ATTR)).toBe(false)
    expect(list.getAttribute('style')).toBeNull()
    expect(foot.getAttribute('style')).toBeNull()
  })

  it('where the browser cannot watch sizes: nothing, and no fault', () => {
    vi.stubGlobal('ResizeObserver', undefined)
    const { el, list } = pane('al-browser al-drawer', 276, [80, 60, 78])
    expect(holdDrawerFoot(el)).toBeUndefined()
    expect(list.getAttribute('style')).toBeNull()
  })
})

describe('the stylesheet, for a phone', () => {
  it('lets the drawer scroll as one, and keeps the list a head and three rows', () => {
    expect(block(DRAWER)).toMatch(/overflow-y:\s*auto/)
    // A head and three rows of 24px.
    expect(block(`${DRAWER} > .al-list`)).toMatch(/min-block-size:\s*96px/)
  })

  it('holds the list and what stands under it only when the page says so, by what it tells them', () => {
    const list = `${DRAWER}[${HELD_ATTR}] > .al-list`
    const held = block(`${list},\n${list} ~ p,\n${list} ~ div`)
    expect(held).toMatch(/position:\s*sticky/)
    expect(held).toContain(`inset-block-end: var(${HELD_VAR}, auto)`)
  })

  it('says none of it for the browser as a pane', () => {
    // The one rule that holds is the drawer's own, and only while the page says it holds: a tablet and a desktop window have no drawer.
    const rules = [...`${css}\n${look}`.matchAll(/([^{}]*)\{[^{}]*var\(--al-held[^{}]*\}/g)].map(([, selector]) => selector.split('*/').at(-1)!.trim())
    expect(rules).toHaveLength(1)
    for (const selector of rules[0].split(',\n')) expect(selector.trim().startsWith(`${DRAWER}[${HELD_ATTR}] > `)).toBe(true)
  })

  it('breaks a chip row too full into a second, so none of a picker\u2019s chips is cut by a panel as narrow as a phone', () => {
    const chips = /\n\.workstation-shell\.sg-grid \.al-pick__chips \{([^}]*)\}/.exec(over)?.[1]
    expect(chips).toMatch(/flex-wrap:\s*wrap/)
    // The rows of chips are as high as what is in them: a second one adds to the panel's head.
    expect(chips).toMatch(/flex:\s*none/)
    expect(chips).not.toMatch(/block-size|overflow/)
    // What a phone's panel puts under its list is told by the same width as the component goes by.
    expect(over).toContain(`@container (max-width: ${PICKER_PHONE_WIDTH - 1}px) {\n  .workstation-shell.sg-grid .al-pick__body`)
  })
})
