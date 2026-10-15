// A kept file is whole or the one from before, and one that cannot be read
// is moved aside before it is written over. All in a temporary folder.

import assert from 'node:assert/strict'
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'

import { keepJsonSync, setAsideUnread, writeWhole, writeWholeSync } from '../whole-file.mjs'

let folder
beforeEach(() => {
  folder = mkdtempSync(join(tmpdir(), 'ambient-town-whole-'))
})
afterEach(() => rmSync(folder, { recursive: true, force: true }))

for (const [name, write] of [
  ['writeWholeSync', async (...args) => writeWholeSync(...args)],
  ['writeWhole', writeWhole],
]) {
  describe(name, () => {
    it('writes the file over the one that was there and leaves nothing beside it', async () => {
      const path = join(folder, 'kept.json')
      await write(path, 'first')
      await write(path, 'second')
      assert.equal(readFileSync(path, 'utf8'), 'second')
      assert.deepEqual(readdirSync(folder), ['kept.json'])
    })

    it('writes bytes as they are', async () => {
      const path = join(folder, 'kept.bin')
      await write(path, Uint8Array.from([0, 255, 7]))
      assert.deepEqual(new Uint8Array(readFileSync(path)), Uint8Array.from([0, 255, 7]))
    })

    it('writes a file only its owner reads, unless told otherwise', { skip: process.platform === 'win32' }, async () => {
      const path = join(folder, 'kept.json')
      await write(path, 'x')
      assert.equal(statSync(path).mode & 0o777, 0o600)
      // Over a file anyone could read: the new one is the owner's alone all the same.
      const open = join(folder, 'open.json')
      writeFileSync(open, 'x', { mode: 0o644 })
      await write(open, 'y')
      assert.equal(statSync(open).mode & 0o777, 0o600)
      const shared = join(folder, 'shared.txt')
      await write(shared, 'x', { mode: 0o644 })
      assert.equal(statSync(shared).mode & 0o077, 0o044 & ~process.umask())
    })

    it('writes under the name it is given first, and leaves no file of that name', async () => {
      const path = join(folder, 'kept.json')
      const beside = join(folder, '.kept.saving')
      await write(path, 'x', { beside })
      assert.deepEqual(readdirSync(folder), ['kept.json'])
      // What a write that never ended left under that name does not stand in the way of the next.
      writeFileSync(beside, 'half of an earlier one')
      await write(path, 'y', { beside })
      assert.equal(readFileSync(path, 'utf8'), 'y')
      assert.deepEqual(readdirSync(folder), ['kept.json'])
    })

    it('leaves what was there, and nothing beside it, when the file cannot take its place', async () => {
      const path = join(folder, 'taken')
      mkdirSync(path)
      writeFileSync(join(path, 'inside'), 'old')
      await assert.rejects(write(path, 'new'))
      assert.deepEqual(readdirSync(folder), ['taken'])
      assert.equal(readFileSync(join(path, 'inside'), 'utf8'), 'old')
    })

    it('throws where there is no folder to write in', async () => {
      await assert.rejects(write(join(folder, 'none', 'kept.json'), 'x'), { code: 'ENOENT' })
      assert.deepEqual(readdirSync(folder), [])
    })
  })
}

describe('setAsideUnread', () => {
  it('moves a file that is not JSON aside with what it held, and removes nothing', () => {
    const path = join(folder, 'kept.json')
    writeFileSync(path, '{half')
    assert.equal(setAsideUnread(path, () => 42), join(folder, 'kept.json.unread-42'))
    assert.deepEqual(readdirSync(folder), ['kept.json.unread-42'])
    assert.equal(readFileSync(join(folder, 'kept.json.unread-42'), 'utf8'), '{half')
  })

  it('leaves a file that reads where it is, whatever it holds', () => {
    const path = join(folder, 'kept.json')
    for (const text of ['{"version":9}', '[]', 'null', ' {"a":1}\n']) {
      writeFileSync(path, text)
      assert.equal(setAsideUnread(path), null)
      assert.equal(readFileSync(path, 'utf8'), text)
    }
    assert.deepEqual(readdirSync(folder), ['kept.json'])
  })

  it('moves nothing where there is no file, an empty one, or a folder of that name', () => {
    const path = join(folder, 'kept.json')
    assert.equal(setAsideUnread(path), null)
    writeFileSync(path, ' \n')
    assert.equal(setAsideUnread(path), null)
    rmSync(path)
    mkdirSync(path)
    assert.equal(setAsideUnread(path), null)
    assert.deepEqual(readdirSync(folder), ['kept.json'])
  })
})

describe('keepJsonSync', () => {
  it('keeps a value as JSON with a line end, for its owner alone', () => {
    const path = join(folder, 'kept.json')
    keepJsonSync(path, { a: [1, 2] })
    assert.equal(readFileSync(path, 'utf8'), '{\n  "a": [\n    1,\n    2\n  ]\n}\n')
    if (process.platform !== 'win32') assert.equal(statSync(path).mode & 0o777, 0o600)
    keepJsonSync(path, { a: 1 }, { space: 1 })
    assert.equal(readFileSync(path, 'utf8'), '{\n "a": 1\n}\n')
    assert.deepEqual(readdirSync(folder), ['kept.json'])
  })

  it('moves a file it could not read aside before it writes, and keeps one aside for each time', () => {
    const path = join(folder, 'kept.json')
    writeFileSync(path, '{"key": "sk-typed-by-hand",}')
    keepJsonSync(path, { automatic: true })
    const [aside] = readdirSync(folder).filter((name) => name !== 'kept.json')
    assert.match(aside, /^kept\.json\.unread-\d+$/)
    assert.equal(readFileSync(join(folder, aside), 'utf8'), '{"key": "sk-typed-by-hand",}')
    assert.deepEqual(JSON.parse(readFileSync(path, 'utf8')), { automatic: true })
    // A file that reads is written over, with nothing more set aside.
    keepJsonSync(path, { automatic: false })
    assert.deepEqual(readdirSync(folder).sort(), [aside, 'kept.json'].sort())
  })
})
