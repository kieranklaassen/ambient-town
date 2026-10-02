// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  KEY_NEIGHBOURS,
  LOOK_AHEAD_MAX_PX,
  SCAN_LIMIT,
  SCAN_MS,
  WarmIntent,
  neighbourIndexes,
  nextVelocity,
  parseWarmTarget,
  pointsAhead,
  speedOf,
  warmTarget,
  type WarmIntentEnvironment,
} from './warm-intent'

const ROW_HEIGHT = 20
const LIST_WIDTH = 200

afterEach(() => {
  document.body.innerHTML = ''
})

describe('warmTarget and parseWarmTarget', () => {
  it('write and read what a row says it is', () => {
    expect(warmTarget('sample', 1000000004)).toBe('sample:1000000004')
    expect(parseWarmTarget('sample:1000000004')).toEqual({ kind: 'sample', key: '1000000004' })
    // A key may hold a colon of its own: an instrument and its preset.
    expect(parseWarmTarget(warmTarget('device-preset', 'tides:Slow swell'))).toEqual({
      kind: 'device-preset',
      key: 'tides:Slow swell',
    })
    for (const broken of ['', null, undefined, 'sample', ':7', 'sample:']) expect(parseWarmTarget(broken)).toBeNull()
  })
})

describe('nextVelocity', () => {
  it('follows the pointer, takes a turn within a few moves, and starts from still after a pause', () => {
    let velocity = { x: 0, y: 0 }
    let at = { x: 0, y: 0, t: 0 }
    for (let move = 1; move <= 6; move += 1) {
      const next = { x: 0, y: move * 16, t: move * 16 }
      velocity = nextVelocity(velocity, at, next)
      at = next
    }
    // One pixel a millisecond, straight down.
    expect(velocity.y).toBeGreaterThan(0.95)
    expect(velocity.x).toBe(0)
    expect(speedOf(velocity)).toBeCloseTo(velocity.y)
    const paused = nextVelocity(velocity, at, { x: 0, y: at.y + 4, t: at.t + 400 })
    expect(paused).toEqual({ x: 0, y: 0 })
    // Two events in the same millisecond say nothing new.
    expect(nextVelocity(velocity, at, { ...at, y: at.y + 9 })).toBe(velocity)
  })
})

describe('pointsAhead', () => {
  it('looks where the pointer is heading, and no further than a hand aims', () => {
    expect(pointsAhead({ x: 10, y: 10 }, { x: 0, y: 0 })).toEqual([])
    const slow = pointsAhead({ x: 10, y: 10 }, { x: 0, y: 0.5 }, [100, 200])
    expect(slow).toEqual([
      { x: 10, y: 60 },
      { x: 10, y: 110 },
    ])
    const flick = pointsAhead({ x: 0, y: 0 }, { x: 6, y: 8 }, [1000])
    expect(Math.hypot(flick[0].x, flick[0].y)).toBeCloseTo(LOOK_AHEAD_MAX_PX)
    expect(flick[0].x / flick[0].y).toBeCloseTo(6 / 8)
  })
})

describe('neighbourIndexes', () => {
  it('lists the rows beside a row, nearest first, and stops at the ends of the list', () => {
    expect(neighbourIndexes(5, 10, 0, 2)).toEqual([6, 4, 7, 3])
    expect(neighbourIndexes(5, 10, 1, 3, 1)).toEqual([6, 7, 8, 4])
    expect(neighbourIndexes(5, 10, -1, 3, 1)).toEqual([4, 3, 2, 6])
    expect(neighbourIndexes(0, 3, -1, 3, 1)).toEqual([1])
    expect(neighbourIndexes(9, 10, 1, 3)).toEqual([])
    expect(neighbourIndexes(0, 1, 0, 2)).toEqual([])
  })
})

/** A list of rows laid out as a browser would, since jsdom lays nothing out. */
function list(count: number, { kind = 'sample', viewHeight = 400 } = {}) {
  const holder = document.createElement('ul')
  holder.setAttribute('data-warm-list', '')
  holder.tabIndex = 0
  holder.getBoundingClientRect = () => new DOMRect(0, 0, LIST_WIDTH, viewHeight)
  const rows = Array.from({ length: count }, (_, index) => {
    const row = document.createElement('li')
    row.setAttribute('data-warm', warmTarget(kind, index))
    row.getBoundingClientRect = () => new DOMRect(0, index * ROW_HEIGHT, LIST_WIDTH, ROW_HEIGHT)
    const name = document.createElement('span')
    row.append(name)
    holder.append(row)
    return row
  })
  document.body.append(holder)
  document.elementFromPoint = (x: number, y: number) => {
    if (x < 0 || x >= LIST_WIDTH || y < 0) return null
    // The innermost element, as a browser answers: the row is found from it.
    return rows[Math.floor(y / ROW_HEIGHT)]?.firstElementChild ?? null
  }
  return { holder, rows }
}

function watcher() {
  const said: Array<[string, string, string]> = []
  const frames: Array<() => void> = []
  const state = { now: 0, scan: null as (() => void) | null }
  const env: WarmIntentEnvironment = {
    document,
    now: () => state.now,
    frame: (run) => void frames.push(run),
    spare: (run) => run(),
    setInterval: (run, ms) => {
      expect(ms).toBe(SCAN_MS)
      state.scan = run
      return 1
    },
    clearInterval: () => {
      state.scan = null
    },
  }
  const handler = (kind: string) => (key: string, urgency: string) => void said.push([kind, key, urgency])
  const handlers = { sample: handler('sample'), preset: handler('preset') }
  const intent = new WarmIntent(() => handlers, env)
  intent.start()
  const frame = () => frames.splice(0).forEach((run) => run())
  const move = (x: number, y: number, at: number, pointerType = 'mouse', buttons = 0) => {
    state.now = at
    const event = new MouseEvent('pointermove', { clientX: x, clientY: y, bubbles: true, buttons })
    Object.defineProperty(event, 'pointerType', { value: pointerType })
    document.dispatchEvent(event)
  }
  const keys = (urgency: string) => said.filter((entry) => entry[2] === urgency).map((entry) => entry[1])
  return { intent, said, state, frame, move, keys }
}

describe('WarmIntent', () => {
  it('readies the rows beside a slow pointer and then the row under it: what is said last is prepared first', () => {
    list(10)
    const { move, frame, said } = watcher()
    move(50, 5 * ROW_HEIGHT + 5, 0)
    frame()
    // No direction yet: two rows on either side.
    expect(said).toEqual([
      ['sample', '3', 'near'],
      ['sample', '7', 'near'],
      ['sample', '4', 'near'],
      ['sample', '6', 'near'],
      ['sample', '5', 'near'],
    ])
  })

  it('readies the rows a moving pointer is heading for before it reaches them', () => {
    list(20)
    const { move, frame, keys } = watcher()
    // Down the list at half a pixel a millisecond: a row every 40 ms.
    for (let step = 0; step <= 4; step += 1) move(50, 10 + step * 8, step * 16)
    frame()
    const near = keys('near').map(Number)
    // Under the pointer now, and where it will be in 70, 140 and 220 ms.
    expect(near).toContain(2)
    expect(Math.max(...near)).toBeGreaterThanOrEqual(5)
    expect(Math.max(...near)).toBeLessThan(10)
    // Too fast to be going through the list: the rows behind are left alone,
    // and the row it is passing over is the least likely, so it is said first.
    expect(near).not.toContain(0)
    expect(near[0]).toBe(2)
    expect(near.slice(1)).toEqual([...near.slice(1)].sort((a, b) => b - a))
  })

  it('looks once a frame however many moves arrive in it, and says a row once while it is being readied', () => {
    list(10)
    const { move, frame, said, state } = watcher()
    move(50, 5, 0)
    move(50, 6, 4)
    move(50, 7, 8)
    frame()
    const first = said.length
    expect(said.filter((entry) => entry[1] === '0')).toHaveLength(1)
    move(50, 8, 200)
    frame()
    expect(said).toHaveLength(first)
    // Long enough later, a row that was let go is worth readying again.
    state.now = 5000
    move(50, 9, 5000)
    frame()
    expect(said.length).toBeGreaterThan(first)
  })

  it('does not follow a finger, whose press is the first the page hears of it', () => {
    const { rows } = list(5)
    const { move, frame, said } = watcher()
    move(50, 45, 0, 'touch')
    frame()
    expect(said).toEqual([])
    rows[2].firstElementChild!.dispatchEvent(new MouseEvent('pointerdown', { bubbles: true }))
    expect(said).toEqual([['sample', '2', 'near']])
  })

  it('does not guess while a button is down: the pointer is painting or dragging', () => {
    list(10)
    const { move, frame, said } = watcher()
    move(50, 45, 0, 'mouse', 1)
    move(50, 55, 16, 'mouse', 1)
    frame()
    expect(said).toEqual([])
    // Let go on a row: from there it is followed again.
    move(50, 65, 32)
    frame()
    expect(said.map((entry) => entry[1])).toContain('3')
  })

  it('readies the rows an arrow key is walking towards', () => {
    const { holder, rows } = list(10)
    const { frame, keys } = watcher()
    rows[4].setAttribute('aria-current', 'true')
    holder.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowDown', bubbles: true }))
    // The list moves to its next row before the frame.
    rows[4].removeAttribute('aria-current')
    rows[5].setAttribute('aria-current', 'true')
    frame()
    // Three rows on, one row back, and the row it is on last.
    expect(keys('near').map(Number)).toEqual([4, 8, 7, 6, 5])
    expect(KEY_NEIGHBOURS).toBe(3)

    holder.dispatchEvent(new KeyboardEvent('keydown', { key: 'a', bubbles: true }))
    frame()
    expect(keys('near')).toHaveLength(5)
  })

  it('readies the rows beside the row the keys are on, not beside a loaded row above it', () => {
    const { holder, rows } = list(10, { kind: 'preset' })
    const { frame, keys } = watcher()
    // A preset list marks what is loaded with `aria-current` and the row the keys are on with `data-picked`.
    rows[1].setAttribute('aria-current', 'true')
    rows[5].setAttribute('data-picked', '')
    holder.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowDown', bubbles: true }))
    frame()
    expect(keys('near').map(Number)).toEqual([4, 8, 7, 6, 5])
  })

  it('walks up as well, and readies a row that takes the focus', () => {
    const { holder, rows } = list(10, { kind: 'preset' })
    const { frame, said, keys } = watcher()
    rows[6].setAttribute('aria-selected', 'true')
    holder.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowUp', bubbles: true }))
    frame()
    expect(keys('near').map(Number)).toEqual([7, 3, 4, 5, 6])
    expect(said.every((entry) => entry[0] === 'preset')).toBe(true)
    rows[0].dispatchEvent(new FocusEvent('focusin', { bubbles: true }))
    expect(keys('near').at(-1)).toBe('0')
  })

  it('says what is on screen as background work, once, and not what is scrolled out of its list', () => {
    list(30, { viewHeight: 5 * ROW_HEIGHT })
    const { state, keys, intent } = watcher()
    state.scan?.()
    expect(keys('idle')).toEqual(['0', '1', '2', '3', '4'])
    state.scan?.()
    expect(keys('idle')).toHaveLength(5)
    // The sounds changed, or audio has only now started: what is on screen is said again.
    intent.forget()
    state.scan?.()
    expect(keys('idle')).toHaveLength(10)
  })

  it('takes up only so many rows in one look, and leaves alone a row that takes no room', () => {
    const { rows } = list(SCAN_LIMIT + 20, { viewHeight: 100000 })
    rows[0].getBoundingClientRect = () => new DOMRect(0, 0, 0, 0)
    const view = document.defaultView!
    vi.spyOn(view, 'innerHeight', 'get').mockReturnValue(100000)
    const { state, keys } = watcher()
    state.scan?.()
    expect(keys('idle')).toHaveLength(SCAN_LIMIT)
    expect(keys('idle')).not.toContain('0')
    state.scan?.()
    expect(keys('idle')).toHaveLength(SCAN_LIMIT + 19)
  })

  it('says nothing for a kind nobody prepares, and nothing once stopped', () => {
    const { rows } = list(3, { kind: 'chain' })
    const { said, intent, state } = watcher()
    rows[1].dispatchEvent(new MouseEvent('pointerdown', { bubbles: true }))
    expect(said).toEqual([])
    rows[1].setAttribute('data-warm', 'sample:9')
    intent.stop()
    expect(state.scan).toBeNull()
    rows[1].dispatchEvent(new MouseEvent('pointerdown', { bubbles: true }))
    expect(said).toEqual([])
  })
})
