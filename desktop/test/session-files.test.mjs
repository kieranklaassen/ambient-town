// Session files on disk, with a made-up documents folder and dialogs that
// answer what the test says: nothing here shows a dialog or leaves the
// temporary folder.

import assert from 'node:assert/strict'
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'

import {
  RECENT_LENGTH,
  RECENT_LIST,
  SessionFiles,
  sessionFileAmong,
  sessionFileName,
  sessionNameOf,
} from '../session-files.mjs'

const BYTES = Uint8Array.from([80, 75, 3, 4, 9, 8, 7])
const LATER = Uint8Array.from([80, 75, 3, 4, 1])

let root
let dir
let documents
/** What the next dialog answers (null: the person closes it), and what each was started on. */
let answer
let shown
let changes

function make() {
  return new SessionFiles({
    dir,
    documents: () => documents,
    dialogs: {
      save: async (start) => {
        shown.push(['save', start])
        const picked = answer
        answer = null
        return picked
      },
      open: async (start) => {
        shown.push(['open', start])
        const picked = answer
        answer = null
        return picked
      },
    },
    onChange: (recent) => changes.push(recent.map((file) => file.name)),
  })
}

beforeEach(() => {
  root = mkdtempSync(join(tmpdir(), 'ambient-town-sessions-'))
  dir = join(root, 'app')
  documents = join(root, 'Documents')
  mkdirSync(documents)
  answer = null
  shown = []
  changes = []
})
afterEach(() => rmSync(root, { recursive: true, force: true }))

describe('a session file’s name', () => {
  it('is the session’s, with nothing in it a file system refuses', () => {
    assert.equal(sessionFileName('Rain study'), 'Rain study.ambient')
    assert.equal(sessionFileName('Rain: study / one?'), 'Rain study one.ambient')
    assert.equal(sessionFileName('  ..  '), 'Untitled.ambient')
    assert.equal(sessionFileName(undefined), 'Untitled.ambient')
  })

  it('gives the session its name back', () => {
    assert.equal(sessionNameOf('/music/Rain study.ambient'), 'Rain study')
    assert.equal(sessionNameOf('/music/Rain.AMBIENT'), 'Rain')
    assert.equal(sessionNameOf('/music/.ambient'), 'Untitled')
  })
})

describe('saving', () => {
  it('asks where the first time, starting in the documents folder on the session’s name', async () => {
    const files = make()
    answer = join(documents, 'Rain study.ambient')
    const written = await files.save({ path: null, name: 'Rain study', bytes: BYTES })
    assert.deepEqual(written, { path: join(documents, 'Rain study.ambient'), name: 'Rain study' })
    assert.deepEqual(shown, [['save', join(documents, 'Rain study.ambient')]])
    assert.deepEqual(new Uint8Array(readFileSync(written.path)), BYTES)
    // Nothing is left beside it.
    assert.deepEqual(readdirSync(documents), ['Rain study.ambient'])
  })

  it('writes over a file the person picked before without asking', async () => {
    const files = make()
    answer = join(documents, 'Rain.ambient')
    const { path } = await files.save({ path: null, name: 'Rain', bytes: BYTES })
    assert.deepEqual(await files.save({ path, name: 'Rain', bytes: LATER }), { path, name: 'Rain' })
    assert.equal(shown.length, 1)
    assert.deepEqual(new Uint8Array(readFileSync(path)), LATER)
  })

  it('asks for a path the person never picked, however the page came by it', async () => {
    const files = make()
    const elsewhere = join(root, 'elsewhere.ambient')
    assert.equal(await files.save({ path: elsewhere, name: 'Rain', bytes: BYTES }), null)
    assert.equal(shown.length, 1)
    assert.equal(existsSync(elsewhere), false)
  })

  it('adds the extension when the person typed a name without it', async () => {
    const files = make()
    answer = join(documents, 'Evening')
    const written = await files.save({ path: null, name: 'Untitled', bytes: BYTES })
    assert.deepEqual(written, { path: join(documents, 'Evening.ambient'), name: 'Evening' })
  })

  it('starts the next dialog beside the file used last', async () => {
    const files = make()
    const music = join(root, 'Music')
    mkdirSync(music)
    answer = join(music, 'Rain.ambient')
    await files.save({ path: null, name: 'Rain', bytes: BYTES })
    await files.save({ path: null, name: 'Rain, longer', bytes: BYTES })
    assert.deepEqual(shown[1], ['save', join(music, 'Rain, longer.ambient')])
    await files.open()
    assert.deepEqual(shown[2], ['open', music])
  })

  it('answers null when the person closes the dialog, and writes nothing', async () => {
    const files = make()
    assert.equal(await files.save({ path: null, name: 'Rain', bytes: BYTES }), null)
    assert.deepEqual(readdirSync(documents), [])
    assert.deepEqual(files.recent(), [])
  })

  it('says why a file could not be written, and leaves the one that was there whole', async (t) => {
    if (process.platform === 'win32' || process.getuid?.() === 0) return t.skip('this user may write anywhere')
    const files = make()
    answer = join(documents, 'Rain.ambient')
    const { path } = await files.save({ path: null, name: 'Rain', bytes: BYTES })
    chmodSync(documents, 0o500)
    try {
      const refused = await files.save({ path, name: 'Rain', bytes: LATER })
      assert.deepEqual(refused, { error: '“Rain.ambient” could not be written: the system does not allow it there.' })
      assert.deepEqual(new Uint8Array(readFileSync(path)), BYTES)
    } finally {
      chmodSync(documents, 0o700)
    }
    assert.deepEqual(readdirSync(documents), ['Rain.ambient'])
  })

  it('says so when a folder has the file’s name', async () => {
    const files = make()
    mkdirSync(join(documents, 'Rain.ambient'))
    answer = join(documents, 'Rain.ambient')
    const refused = await files.save({ path: null, name: 'Rain', bytes: BYTES })
    assert.match(refused.error, /^“Rain\.ambient” could not be written: /)
    // What was being written is not left beside it.
    assert.deepEqual(readdirSync(documents), ['Rain.ambient'])
  })

  it('writes a file whose name is as long as a disk takes', async () => {
    const files = make()
    // 255 bytes with the extension: no name beside it can be longer.
    const name = 'a'.repeat(255 - '.ambient'.length)
    answer = join(documents, `${name}.ambient`)
    const written = await files.save({ path: null, name, bytes: BYTES })
    assert.deepEqual(written, { path: join(documents, `${name}.ambient`), name })
    assert.deepEqual(new Uint8Array(readFileSync(written.path)), BYTES)
    assert.deepEqual(readdirSync(documents), [`${name}.ambient`])
  })

  it('writes two saves of one file that are out together, each whole', async () => {
    const files = make()
    answer = join(documents, 'Rain.ambient')
    const { path } = await files.save({ path: null, name: 'Rain', bytes: BYTES })
    const long = new Uint8Array(3_000_000).fill(1)
    const short = new Uint8Array(1_000_000).fill(2)
    const written = await Promise.all([
      files.save({ path, name: 'Rain', bytes: long }),
      files.save({ path, name: 'Rain', bytes: short }),
    ])
    assert.deepEqual(written, [
      { path, name: 'Rain' },
      { path, name: 'Rain' },
    ])
    // The file is one of the two, and not some of each.
    const kept = readFileSync(path)
    assert.ok(kept.equals(long) || kept.equals(short), `the file holds ${kept.length} bytes of neither save`)
    assert.deepEqual(readdirSync(documents), ['Rain.ambient'])
  })

  it('says a save is being written until it has ended, so the app can wait for it before it goes', async () => {
    const files = make()
    answer = join(documents, 'Rain.ambient')
    const { path } = await files.save({ path: null, name: 'Rain', bytes: BYTES })
    assert.equal(files.writing, 0)
    await files.written()

    const long = new Uint8Array(3_000_000).fill(1)
    const saving = files.save({ path, name: 'Rain', bytes: long })
    assert.equal(files.writing, 1)
    await files.written()
    // Waited for, the file is the new one, whole, with nothing left beside it.
    assert.ok(readFileSync(path).equals(long))
    assert.deepEqual(readdirSync(documents), ['Rain.ambient'])
    assert.deepEqual(await saving, { path, name: 'Rain' })
    assert.equal(files.writing, 0)
  })

  it('refuses a save with nothing in it', async () => {
    assert.deepEqual(await make().save({ path: null, name: 'Rain' }), { error: 'There was nothing to write.' })
    assert.deepEqual(await make().save(), { error: 'There was nothing to write.' })
    assert.equal(shown.length, 0)
  })
})

describe('opening', () => {
  it('reads the file the person picks, and that file by its path from then on', async () => {
    const path = join(documents, 'Rain study.ambient')
    writeFileSync(path, BYTES)
    const files = make()
    answer = path
    const read = await files.open()
    assert.equal(read.path, path)
    assert.equal(read.name, 'Rain study')
    assert.deepEqual(new Uint8Array(read.bytes), BYTES)
    assert.deepEqual(shown, [['open', documents]])

    const again = await files.open(path)
    assert.deepEqual(new Uint8Array(again.bytes), BYTES)
    assert.equal(shown.length, 1)
    // And a save goes over it with no dialog: it is the session's file now.
    assert.deepEqual(await files.save({ path, name: 'Rain study', bytes: LATER }), { path, name: 'Rain study' })
    assert.equal(shown.length, 1)
  })

  it('refuses a path the person never picked', async () => {
    const secret = join(root, 'secret.ambient')
    writeFileSync(secret, BYTES)
    const files = make()
    const refused = await files.open(secret)
    assert.match(refused.error, /^The app opens a file you pick, or one you had open before/)
    assert.match((await files.open('/etc/passwd')).error, /^The app opens a file you pick/)
    assert.match((await files.open(7)).error, /^The app opens a file you pick/)
    assert.equal(shown.length, 0)
  })

  it('opens a file the system handed the app, and nothing that is not a session file', async () => {
    const path = join(documents, 'Rain.ambient')
    writeFileSync(path, BYTES)
    const files = make()
    assert.equal(files.allow('/etc/passwd'), false)
    assert.equal(files.allow(undefined), false)
    assert.equal(files.allow(path), true)
    assert.deepEqual(new Uint8Array((await files.open(path)).bytes), BYTES)
    // The same place written another way, as a launch argument may hand it over.
    const roundabout = join(documents, '..', 'Documents', '.', 'Rain.ambient')
    assert.deepEqual(new Uint8Array((await files.open(roundabout)).bytes), BYTES)
    assert.deepEqual(files.places, [path])
    assert.equal(shown.length, 0)
  })

  it('answers null when the person closes the dialog', async () => {
    assert.equal(await make().open(), null)
  })

  it('says so when a file that was open before is no longer there', async () => {
    const files = make()
    answer = join(documents, 'Rain.ambient')
    const { path } = await files.save({ path: null, name: 'Rain', bytes: BYTES })
    rmSync(path)
    assert.deepEqual(await files.open(path), { error: '“Rain.ambient” could not be read: it is no longer there.' })
    // And it is off the list of what was open lately.
    assert.deepEqual(files.recent(), [])
  })
})

describe('what was open lately', () => {
  it('lists the files latest first, tells the shell when the list changes, and has them at the next launch', async () => {
    const files = make()
    for (const name of ['One', 'Two', 'Three']) {
      answer = join(documents, `${name}.ambient`)
      await files.save({ path: null, name, bytes: BYTES })
    }
    await files.open(join(documents, 'One.ambient'))
    assert.deepEqual(
      files.recent().map((file) => file.name),
      ['One', 'Three', 'Two'],
    )
    assert.deepEqual(changes.at(-1), ['One', 'Three', 'Two'])
    assert.deepEqual(JSON.parse(readFileSync(join(dir, RECENT_LIST), 'utf8')), [
      join(documents, 'One.ambient'),
      join(documents, 'Three.ambient'),
      join(documents, 'Two.ambient'),
    ])

    // The app, started again: the same places, and a save over one asks nothing.
    const next = make()
    assert.deepEqual(
      next.recent().map((file) => file.name),
      ['One', 'Three', 'Two'],
    )
    const before = shown.length
    await next.save({ path: join(documents, 'Two.ambient'), name: 'Two', bytes: LATER })
    assert.equal(shown.length, before)
  })

  it('keeps a dozen places and no more', async () => {
    const files = make()
    for (let n = 0; n < RECENT_LENGTH + 3; n += 1) {
      answer = join(documents, `Take ${n}.ambient`)
      await files.save({ path: null, name: `Take ${n}`, bytes: BYTES })
    }
    assert.equal(files.recent().length, RECENT_LENGTH)
    assert.equal(files.recent()[0].name, `Take ${RECENT_LENGTH + 2}`)
    // The oldest is the person's to pick again.
    assert.match((await files.open(join(documents, 'Take 0.ambient'))).error, /^The app opens a file you pick/)
  })

  it('starts empty on a list that cannot be read, and takes nothing from it that is not a session file', () => {
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, RECENT_LIST), '{ not json')
    assert.deepEqual(make().recent(), [])
    writeFileSync(join(documents, 'Rain.ambient'), BYTES)
    writeFileSync(join(dir, RECENT_LIST), JSON.stringify(['/etc/passwd', 7, join(documents, 'Rain.ambient')]))
    const files = make()
    assert.deepEqual(files.places, [join(documents, 'Rain.ambient')])
  })

  it('keeps the list whole and for its owner alone, with a list it could not read moved aside', async () => {
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, RECENT_LIST), '["/half')
    const files = make()
    answer = join(documents, 'Rain.ambient')
    await files.save({ path: null, name: 'Rain', bytes: BYTES })
    assert.deepEqual(JSON.parse(readFileSync(join(dir, RECENT_LIST), 'utf8')), [join(documents, 'Rain.ambient')])
    if (process.platform !== 'win32') assert.equal(statSync(join(dir, RECENT_LIST)).mode & 0o777, 0o600)
    // What could not be read is still there, under another name, and nothing was left half written.
    const beside = readdirSync(dir).filter((name) => name !== RECENT_LIST)
    assert.equal(beside.length, 1)
    assert.match(beside[0], /^recent-sessions\.json\.unread-\d+$/)
    assert.equal(readFileSync(join(dir, beside[0]), 'utf8'), '["/half')
  })
})

describe('a file the app was started with', () => {
  it('is the session file among the arguments that is there', () => {
    const path = join(documents, 'Rain.ambient')
    writeFileSync(path, BYTES)
    assert.equal(sessionFileAmong(['/app/electron', '--no-sandbox', path]), path)
    assert.equal(sessionFileAmong(['/app/electron', join(documents, 'gone.ambient')]), null)
    assert.equal(sessionFileAmong(['/app/electron', '.']), null)
  })

  it('is looked for from the folder the launch was made in, and answered as the place it is', () => {
    const path = join(documents, 'Rain.ambient')
    writeFileSync(path, BYTES)
    // A launch from a terminal that stands in the documents folder, while this one stands somewhere else.
    assert.equal(sessionFileAmong(['/app/electron', 'Rain.ambient'], documents), path)
    assert.equal(sessionFileAmong(['/app/electron', './Rain.ambient'], documents), path)
    assert.equal(sessionFileAmong(['/app/electron', 'Rain.ambient'], root), null)
    assert.equal(sessionFileAmong(['/app/electron', path], root), path)
  })
})
