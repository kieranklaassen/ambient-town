import { describe, expect, it } from 'vitest'

import { DOUBLE_PRESS_MS, createFocusKeys, type FocusKeysHost } from './focus-keys'

/** A page with a clock that only moves when told to, and a list of what was asked of it. */
function page({ canFullScreen = true, fullScreen = false, focus = false } = {}) {
  const state = { now: 0, fullScreen, focus }
  const asked: string[] = []
  let timers: { at: number; run: () => void }[] = []
  const host: FocusKeysHost = {
    now: () => state.now,
    canFullScreen: () => canFullScreen,
    fullScreen: () => state.fullScreen,
    focus: () => state.focus,
    setFullScreen: (on) => {
      if (state.fullScreen !== on) asked.push(on ? 'full screen' : 'window')
      state.fullScreen = on
    },
    setFocus: (on) => {
      if (state.focus !== on) asked.push(on ? 'focus' : 'shell')
      state.focus = on
    },
    later: (run, ms) => {
      const timer = { at: state.now + ms, run }
      timers.push(timer)
      return () => {
        timers = timers.filter((each) => each !== timer)
      }
    },
  }
  const keys = createFocusKeys(host)
  return {
    state,
    asked,
    keys,
    /** Lets `ms` go by, running what was due. */
    wait(ms: number) {
      state.now += ms
      const due = timers.filter((timer) => timer.at <= state.now)
      timers = timers.filter((timer) => timer.at > state.now)
      for (const timer of due) timer.run()
    },
  }
}

describe('one press', () => {
  it('goes full screen at once from a window', () => {
    const { keys, asked } = page()
    keys.press()
    expect(asked).toEqual(['full screen'])
  })

  it('leaves full screen only once no second press has come', () => {
    const { keys, asked, wait } = page({ fullScreen: true })
    keys.press()
    expect(asked).toEqual([])
    wait(DOUBLE_PRESS_MS)
    expect(asked).toEqual(['window'])
  })

  it('is one press again after the wait: two slow presses are in and out', () => {
    const { keys, asked, wait } = page()
    keys.press()
    wait(DOUBLE_PRESS_MS + 1)
    keys.press()
    wait(DOUBLE_PRESS_MS)
    expect(asked).toEqual(['full screen', 'window'])
  })

  it('in focus mode in a window takes the whole screen and stays in focus mode', () => {
    const { keys, asked, wait, state } = page({ focus: true })
    keys.press()
    expect(asked).toEqual([])
    wait(DOUBLE_PRESS_MS)
    expect(asked).toEqual(['full screen'])
    expect(state.focus).toBe(true)
  })
})

describe('a double press', () => {
  it('enters focus mode full screen from a window, and puts the window back on the way out', () => {
    const { keys, asked, wait, state } = page()
    keys.press()
    wait(120)
    keys.press()
    expect(asked).toEqual(['full screen', 'focus'])
    wait(2000)
    keys.press()
    wait(120)
    keys.press()
    expect(asked).toEqual(['full screen', 'focus', 'shell', 'window'])
    expect(state).toMatchObject({ focus: false, fullScreen: false })
  })

  it('from full screen enters focus mode without leaving it, and comes back to full screen', () => {
    const { keys, asked, wait } = page({ fullScreen: true })
    keys.press()
    wait(100)
    keys.press()
    expect(asked).toEqual(['focus'])
    wait(1000)
    keys.press()
    wait(100)
    keys.press()
    wait(DOUBLE_PRESS_MS * 2)
    // Never out of full screen: no flicker either way.
    expect(asked).toEqual(['focus', 'shell'])
  })

  it('leaves a focus mode that was not entered by the key where the screen is', () => {
    const { keys, asked, wait } = page({ focus: true })
    keys.press()
    wait(100)
    keys.press()
    wait(DOUBLE_PRESS_MS * 2)
    expect(asked).toEqual(['shell'])
  })

  it('is two presses, not three: a third press starts again', () => {
    const { keys, asked, wait } = page()
    keys.press()
    wait(100)
    keys.press()
    wait(100)
    keys.press()
    expect(asked).toEqual(['full screen', 'focus'])
    wait(DOUBLE_PRESS_MS)
    // The third press alone: out of full screen, still in focus mode.
    expect(asked).toEqual(['full screen', 'focus', 'window'])
  })
})

describe('where there is no full screen to be had', () => {
  it('one press is focus mode, and the next one leaves it', () => {
    const { keys, asked, wait } = page({ canFullScreen: false })
    keys.press()
    expect(asked).toEqual(['focus'])
    wait(1000)
    keys.press()
    expect(asked).toEqual(['focus', 'shell'])
  })

  it('a double press is one: the second does not undo the first', () => {
    const { keys, asked, wait } = page({ canFullScreen: false })
    keys.press()
    wait(100)
    keys.press()
    expect(asked).toEqual(['focus'])
  })
})

describe('leaving focus mode another way', () => {
  it('gives the window back when the double press took the whole screen', () => {
    const { keys, asked, wait, state } = page()
    keys.press()
    wait(100)
    keys.press()
    state.focus = false
    keys.leave()
    expect(asked).toEqual(['full screen', 'focus', 'window'])
  })

  it('leaves a screen that was full before alone', () => {
    const { keys, asked, wait, state } = page({ fullScreen: true })
    keys.press()
    wait(100)
    keys.press()
    state.focus = false
    keys.leave()
    expect(asked).toEqual(['focus'])
  })

  it('calls off a press still waiting', () => {
    const { keys, asked, wait } = page({ fullScreen: true })
    keys.press()
    keys.cancel()
    wait(DOUBLE_PRESS_MS)
    expect(asked).toEqual([])
  })
})
