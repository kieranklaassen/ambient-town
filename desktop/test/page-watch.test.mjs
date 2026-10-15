// A page that died is loaded again, but not in a loop.

import assert from 'node:assert/strict'
import { describe, it } from 'node:test'

import { PageWatch, RELOADS, WITHIN_MS } from '../page-watch.mjs'

describe('a page whose process died', () => {
  it('is loaded again the first times within the minute, and left after that', () => {
    const watch = new PageWatch()
    for (let n = 0; n < RELOADS; n += 1) assert.equal(watch.gone(1000 + n), 'reload')
    assert.equal(watch.gone(1000 + RELOADS), 'stop')
    assert.equal(watch.gone(1000 + RELOADS + 1), 'stop')
  })

  it('is always loaded again when it dies further apart than that', () => {
    const watch = new PageWatch()
    for (let n = 0; n < 10; n += 1) assert.equal(watch.gone(n * WITHIN_MS), 'reload')
  })

  it('has a death forgotten once it is a minute old', () => {
    const watch = new PageWatch()
    assert.equal(watch.gone(0), 'reload')
    assert.equal(watch.gone(10), 'reload')
    assert.equal(watch.gone(20), 'reload')
    assert.equal(watch.gone(WITHIN_MS + 5), 'reload')
    assert.equal(watch.gone(WITHIN_MS + 15), 'reload')
  })

  it('goes by the real clock where it is given none', () => {
    assert.equal(new PageWatch().gone(), 'reload')
  })
})
