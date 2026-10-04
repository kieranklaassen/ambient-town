import { describe, expect, it, vi } from 'vitest'

import { Warmer, moreUrgent } from './warmer'

/** A piece of work the test finishes by hand. */
function work<T = string>() {
  let finish: (value: T) => void = () => {}
  let fail: (failure: unknown) => void = () => {}
  const started = vi.fn(
    () =>
      new Promise<T>((resolve, reject) => {
        finish = resolve
        fail = reject
      }),
  )
  return { run: started, finish: (value: T) => finish(value), fail: (failure: unknown) => fail(failure) }
}

const tick = () => new Promise<void>((resolve) => setTimeout(resolve, 0))

describe('moreUrgent', () => {
  it('ranks an ask over a prediction over background work', () => {
    expect(moreUrgent('idle', 'near')).toBe('near')
    expect(moreUrgent('now', 'near')).toBe('now')
    expect(moreUrgent('idle', 'idle')).toBe('idle')
  })
})

describe('Warmer', () => {
  it('prepares a thing once however often it is asked for, and hands every asker the result', async () => {
    const warmer = new Warmer({ lanes: 2 })
    const piano = work()
    const first = warmer.ask('piano', 'near', piano.run)
    const second = warmer.ask('piano', 'now', piano.run)
    expect(piano.run).toHaveBeenCalledTimes(1)
    piano.finish('audio')
    expect(await first).toBe('audio')
    expect(await second).toBe('audio')
    // Done with: asked for again, it is prepared again.
    const again = work()
    void warmer.ask('piano', 'now', again.run)
    expect(again.run).toHaveBeenCalledTimes(1)
  })

  it('keeps background work out of the last two lanes, and a prediction out of the last', async () => {
    const warmer = new Warmer({ lanes: 4 })
    const background = [work(), work(), work()]
    background.forEach((entry, index) => void warmer.ask(`idle-${index}`, 'idle', entry.run))
    expect(background.map((entry) => entry.run.mock.calls.length)).toEqual([1, 1, 0])

    const guesses = [work(), work()]
    guesses.forEach((entry, index) => void warmer.ask(`near-${index}`, 'near', entry.run))
    expect(guesses.map((entry) => entry.run.mock.calls.length)).toEqual([1, 0])

    // The lane no guess may take is free for what is asked for.
    const asked = work()
    void warmer.ask('asked', 'now', asked.run)
    expect(asked.run).toHaveBeenCalledTimes(1)

    // A lane coming free goes to the prediction that waits, before the background work that waited longer.
    background[0].finish('done')
    await tick()
    expect(guesses[1].run).toHaveBeenCalledTimes(1)
    expect(background[2].run).not.toHaveBeenCalled()
  })

  it('still does one thing at a time where there is one lane', async () => {
    const warmer = new Warmer({ lanes: 1 })
    const background = work()
    const guess = work()
    void warmer.ask('background', 'idle', background.run)
    void warmer.ask('guess', 'near', guess.run)
    expect(background.run).toHaveBeenCalledTimes(1)
    expect(guess.run).not.toHaveBeenCalled()
    background.finish('done')
    await tick()
    expect(guess.run).toHaveBeenCalledTimes(1)
  })

  it('asks how many lanes there are each time, where that can change', async () => {
    let lanes = 3
    const warmer = new Warmer({ lanes: () => lanes })
    const first = [work(), work()]
    first.forEach((entry, index) => void warmer.ask(`first-${index}`, 'now', entry.run))
    expect(first.map((entry) => entry.run.mock.calls.length)).toEqual([1, 1])
    // The workers were given up on: one thing at a time.
    lanes = 1
    const next = [work(), work()]
    next.forEach((entry, index) => void warmer.ask(`next-${index}`, 'now', entry.run))
    first.forEach((entry) => entry.finish('done'))
    await tick()
    expect(next.map((entry) => entry.run.mock.calls.length)).toEqual([0, 1])
  })

  it('starts what waits when it is asked for in earnest', async () => {
    const warmer = new Warmer({ lanes: 2 })
    const running = work()
    const waiting = work()
    void warmer.ask('running', 'idle', running.run)
    const guess = warmer.ask('waiting', 'idle', waiting.run)
    expect(waiting.run).not.toHaveBeenCalled()
    expect(warmer.urgencyOf('waiting')).toBe('idle')

    const asked = warmer.ask('waiting', 'now', waiting.run)
    expect(waiting.run).toHaveBeenCalledTimes(1)
    expect(warmer.urgencyOf('waiting')).toBe('now')
    waiting.finish('audio')
    expect(await guess).toBe('audio')
    expect(await asked).toBe('audio')
    expect(warmer.urgencyOf('waiting')).toBeNull()
  })

  it('serves the newest ask first: one made before and still waiting falls back to a prediction', async () => {
    const warmer = new Warmer({ lanes: 1 })
    const first = work()
    const second = work()
    const third = work()
    void warmer.ask('first', 'now', first.run)
    void warmer.ask('second', 'now', second.run)
    void warmer.ask('third', 'now', third.run)
    expect(warmer.urgencyOf('second')).toBe('near')
    first.finish('done')
    await tick()
    expect(third.run).toHaveBeenCalledTimes(1)
    expect(second.run).not.toHaveBeenCalled()
    third.finish('done')
    await tick()
    expect(second.run).toHaveBeenCalledTimes(1)
  })

  it('prepares the newest prediction first, and lets only so many wait as predictions', async () => {
    const warmer = new Warmer({ lanes: 1, maxNear: 2 })
    const running = work()
    void warmer.ask('running', 'now', running.run)
    const guesses = [work(), work(), work()]
    guesses.forEach((entry, index) => void warmer.ask(`guess-${index}`, 'near', entry.run))
    // The oldest of three falls back to background work.
    expect(['guess-0', 'guess-1', 'guess-2'].map((key) => warmer.urgencyOf(key))).toEqual(['idle', 'near', 'near'])
    running.finish('done')
    await tick()
    expect(guesses.map((entry) => entry.run.mock.calls.length)).toEqual([0, 0, 1])
  })

  it('holds background work while the machine is busy, and nothing else', async () => {
    vi.useFakeTimers()
    try {
      let calm = false
      const warmer = new Warmer({ lanes: 3, calm: () => calm, retryMs: 500 })
      const background = work()
      const guess = work()
      void warmer.ask('background', 'idle', background.run)
      void warmer.ask('guess', 'near', guess.run)
      expect(background.run).not.toHaveBeenCalled()
      expect(guess.run).toHaveBeenCalledTimes(1)
      calm = true
      vi.advanceTimersByTime(500)
      expect(background.run).toHaveBeenCalledTimes(1)
    } finally {
      vi.useRealTimers()
    }
  })

  it('passes a failure to whoever asked and goes on with the rest', async () => {
    const warmer = new Warmer({ lanes: 1 })
    const broken = work()
    const next = work()
    const asked = warmer.ask('broken', 'now', broken.run)
    void warmer.ask('next', 'idle', next.run)
    broken.fail(new Error('no such device'))
    await expect(asked).rejects.toThrow('no such device')
    expect(next.run).toHaveBeenCalledTimes(1)
    next.finish('done')
    await tick()
    // Work that throws before it returns a promise is a failure too.
    await expect(
      warmer.ask('thrower', 'now', () => {
        throw new Error('at once')
      }),
    ).rejects.toThrow('at once')
  })

  it('says when nothing is left to prepare', async () => {
    const warmer = new Warmer({ lanes: 2 })
    await warmer.settled()
    const piano = work()
    void warmer.ask('piano', 'idle', piano.run)
    expect(warmer.size).toBe(1)
    let settled = false
    void warmer.settled().then(() => {
      settled = true
    })
    await tick()
    expect(settled).toBe(false)
    piano.finish('done')
    await tick()
    expect(settled).toBe(true)
    expect(warmer.size).toBe(0)
  })

  it('drops what has not started when it is closed', async () => {
    const warmer = new Warmer({ lanes: 1 })
    const running = work()
    const waiting = work()
    void warmer.ask('running', 'now', running.run)
    const dropped = warmer.ask('waiting', 'idle', waiting.run)
    warmer.dispose()
    await expect(dropped).rejects.toThrow('Closed')
    expect(waiting.run).not.toHaveBeenCalled()
  })

  it('says nothing is left when it is closed with only waiting work', async () => {
    // A busy machine: background work waits, and nothing is running.
    const warmer = new Warmer({ lanes: 4, calm: () => false })
    const waiting = work()
    const dropped = warmer.ask('waiting', 'idle', waiting.run)
    let settled = false
    void warmer.settled().then(() => {
      settled = true
    })
    warmer.dispose()
    await expect(dropped).rejects.toThrow('Closed')
    await tick()
    expect(warmer.size).toBe(0)
    expect(settled).toBe(true)
  })
})
