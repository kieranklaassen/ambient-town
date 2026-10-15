// A quit finishes what it must and never waits longer than its limit.

import assert from 'node:assert/strict'
import { describe, it } from 'node:test'

import { QUIT_WITHIN_MS, quitWhenDone } from '../quit.mjs'

const never = () => new Promise(() => {})

/** Timers the test runs by hand: what was set, and what was cleared. */
function standInTimers() {
  const set = []
  const cleared = []
  return {
    set,
    cleared,
    setTimeout: (run, ms) => set.push({ run, ms }),
    clearTimeout: (id) => cleared.push(id),
  }
}

describe('quitWhenDone', () => {
  it('waits for every step, and one that fails does not stop the others', async () => {
    const ran = []
    const timers = standInTimers()
    const steps = [
      () => ran.push('plain'),
      async () => {
        await null
        ran.push('later')
      },
      () => {
        throw new Error('no')
      },
      async () => {
        throw new Error('no')
      },
      () => undefined,
    ]
    assert.equal(await quitWhenDone(steps, { timers }), 'done')
    assert.deepEqual(ran, ['plain', 'later'])
    // The limit is not left running once everything is done.
    assert.deepEqual(timers.cleared, [1])
  })

  it('is done at once with nothing to do', async () => {
    assert.equal(await quitWhenDone([], { timers: standInTimers() }), 'done')
  })

  it('stops at the limit where a step never ends, however the others went', async () => {
    const timers = standInTimers()
    const ran = []
    const quit = quitWhenDone([never, () => ran.push('quick')], { timers })
    assert.deepEqual(timers.set.map(({ ms }) => ms), [QUIT_WITHIN_MS])
    await null
    await null
    assert.deepEqual(ran, ['quick'])
    timers.set[0].run()
    assert.equal(await quit, 'in_time')
    assert.deepEqual(timers.cleared, [])
  })

  it('takes another limit, on the real clock', async () => {
    assert.equal(await quitWhenDone([never], { within: 20 }), 'in_time')
  })
})
