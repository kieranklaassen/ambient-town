// The watched folder, on a made-up folder of recordings in a temporary place
// and with a folder panel that answers what the test says: nothing here shows
// a panel, leaves the temporary folder, or knows what is on anyone's machine.

import assert from 'node:assert/strict'
import { EventEmitter } from 'node:events'
import {
  cpSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  renameSync,
  rmSync,
  statSync,
  utimesSync,
  writeFileSync,
} from 'node:fs'
import { readdir, stat } from 'node:fs/promises'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'

import { AUDIO_EXTENSIONS, MAX_FILES, WATCHED_FILE, WatchedFolder, titleOf } from '../watched-folder.mjs'

const here = dirname(fileURLToPath(import.meta.url))
/** Three short recordings named as a recorder names them, by date: the first two carry a title, the third none. */
const RECORDINGS = join(here, 'recordings')
const HUM = '20261001 081500-5E2A91C4.m4a'
const RAIN = '20261002 193012-0B7D44F1.m4a'
const BARE = '20261003 070455-9C31A6E0.m4a'

let root
let dir
let home
let folder
/** What the next panel answers (null: the person closes it), and what each was started on. */
let answer
let shown
let changes
/** The clock the folder goes by: well after the recordings were written, unless a test says otherwise. */
let now
let watched

/** A long while ago, as a file's own time: left alone long enough to be listed. */
const OLD = new Date('2026-10-01T08:00:00Z')

/** Puts a file in the folder as one written a while ago: what it holds, or one of the three recordings by its name. */
function put(relative, bytes = 'not really audio', when = OLD) {
  const path = join(folder, relative)
  mkdirSync(dirname(path), { recursive: true })
  if ([HUM, RAIN, BARE].includes(bytes)) cpSync(join(RECORDINGS, bytes), path)
  else writeFileSync(path, bytes)
  utimesSync(path, when, when)
  return path
}

function make(options = {}) {
  watched = new WatchedFolder({
    dir,
    home: () => home,
    dialogs: {
      pick: async (start) => {
        shown.push(start)
        const picked = answer
        answer = null
        return picked
      },
    },
    onChange: (status) => changes.push(status),
    now: () => now,
    // No test waits on the system's word or on a clock: each reads the folder when it means to.
    watch: () => new EventEmitter(),
    pollMs: 3_600_000,
    ...options,
  })
  return watched
}

const names = (status) => status.files.map((file) => file.name)

beforeEach(() => {
  root = mkdtempSync(join(tmpdir(), 'ambient-town-watched-'))
  dir = join(root, 'app')
  home = join(root, 'home')
  folder = join(home, 'Recordings')
  mkdirSync(folder, { recursive: true })
  answer = null
  shown = []
  changes = []
  now = Date.parse('2026-10-05T05:00:00Z')
})
afterEach(() => {
  watched?.close()
  watched = null
  rmSync(root, { recursive: true, force: true })
})

describe('the title a recording carries', () => {
  it('is read from an M4A, wherever in the file its tags are', async () => {
    // Tags at the end of the file, as a recorder leaves them, and at its head, as a file made for the web has them.
    assert.equal(await titleOf(join(RECORDINGS, HUM)), 'Kitchen hum')
    assert.equal(await titleOf(join(RECORDINGS, RAIN)), 'Rain on the roof')
  })

  it('is none for a file without one, a file that is no such file, and a file that is not there', async () => {
    assert.equal(await titleOf(join(RECORDINGS, BARE)), null)
    assert.equal(await titleOf(put('words.m4a', 'this is not audio at all')), null)
    assert.equal(await titleOf(put('empty.m4a', '')), null)
    assert.equal(await titleOf(join(folder, 'gone.m4a')), null)
  })

  /** An atom: its size, its four letters, what it holds. */
  const atom = (type, ...parts) => {
    const body = Buffer.concat(parts.map((part) => (typeof part === 'string' ? Buffer.from(part, 'latin1') : part)))
    const head = Buffer.alloc(8)
    head.writeUInt32BE(body.length + 8)
    head.write(type, 4, 'latin1')
    return Buffer.concat([head, body])
  }
  const u32 = (...values) => {
    const bytes = Buffer.alloc(values.length * 4)
    values.forEach((value, index) => bytes.writeUInt32BE(value, index * 4))
    return bytes
  }
  /** A tag's value as text: the kind of value (1, UTF-8), a locale, the text. */
  const text = (said) => atom('data', u32(1, 0), Buffer.from(said, 'utf8'))
  const file = (...atoms) => put('made.m4a', Buffer.concat([atom('ftyp', 'M4A \0\0\0\0'), ...atoms]))

  it('is read from a file whose audio is counted in 64 bits and comes before the tags', async () => {
    // The audio's atom says its size the long way; nothing of it is read to get past it.
    const long = Buffer.alloc(16 + 32)
    long.writeUInt32BE(1)
    long.write('mdat', 4, 'latin1')
    long.writeBigUInt64BE(BigInt(long.length), 8)
    const tags = atom('udta', atom('meta', u32(0), atom('hdlr', u32(0, 0), 'mdirappl'), atom('ilst', atom('©nam', text('Stairwell')))))
    assert.equal(await titleOf(file(long, atom('moov', atom('mvhd', Buffer.alloc(100)), atom('trak', Buffer.alloc(4000)), tags))), 'Stairwell')
  })

  it('is read from the tags a QuickTime file keeps under keys', async () => {
    const key = (name) => Buffer.concat([u32(name.length + 8), Buffer.from(`mdta${name}`, 'latin1')])
    const numbered = (index, value) => {
      const entry = atom('xxxx', value)
      entry.writeUInt32BE(index, 4)
      return entry
    }
    const meta = atom(
      'meta',
      atom('hdlr', u32(0, 0), 'mdta'),
      atom('keys', u32(0, 2), key('com.apple.quicktime.creationdate'), key('com.apple.quicktime.title')),
      atom('ilst', numbered(1, text('2026-10-04')), numbered(2, text('Ferry engine'))),
    )
    assert.equal(await titleOf(file(atom('moov', meta))), 'Ferry engine')
  })

  it('is one line, with nothing in it a name is cut at', async () => {
    const tags = atom('udta', atom('meta', u32(0), atom('ilst', atom('©nam', text('  Yard / gate\n at night  ')))))
    assert.equal(await titleOf(file(atom('moov', tags))), 'Yard - gate at night')
  })

  it('is not cut inside a character that takes two places', async () => {
    // 119 letters and an emoji: the cut at 120 falls between the emoji's two halves, and half of one is no
    // character (the server refuses a save that names a sound so).
    const letters = 'a'.repeat(119)
    const tags = atom('udta', atom('meta', u32(0), atom('ilst', atom('©nam', text(`${letters}🌧 and more`)))))
    assert.equal(await titleOf(file(atom('moov', tags))), letters)
    // One that fits whole is kept whole.
    const fits = atom('udta', atom('meta', u32(0), atom('ilst', atom('©nam', text(`${'a'.repeat(118)}🌧 and more`)))))
    assert.equal(await titleOf(file(atom('moov', fits))), `${'a'.repeat(118)}🌧`)
  })

  it('is none for tags that are cut short or say nothing', async () => {
    const cut = atom('moov', atom('udta', atom('meta', u32(0), atom('ilst', atom('©nam', atom('data', u32(1)))))))
    assert.equal(await titleOf(file(cut)), null)
    const blank = atom('moov', atom('udta', atom('meta', u32(0), atom('ilst', atom('©nam', text('   '))))))
    assert.equal(await titleOf(file(blank)), null)
    // An atom that claims more than the file holds ends the reading.
    const lying = atom('moov', atom('udta', Buffer.alloc(8)))
    lying.writeUInt32BE(5000, 8)
    assert.equal(await titleOf(file(lying)), null)
  })
})

describe('a watched folder', () => {
  it('watches nothing until a folder is picked, and reads none before', async () => {
    let read = 0
    make({ fs: { readdir: (...given) => ((read += 1), readdir(...given)), stat } })
    await watched.start()
    assert.deepEqual(watched.status(), { folder: null, files: [], error: null, more: 0 })
    assert.equal(read, 0)
    assert.equal(existsSync(join(dir, WATCHED_FILE)), false)
  })

  it('starts the panel at home, or in a likely folder that is there, and watches nothing when it is closed', async () => {
    make()
    assert.equal(await watched.choose(), null)
    assert.deepEqual(shown, [home])
    assert.equal(watched.status().folder, null)

    const likely = join(home, 'Library', 'Recordings')
    make({ suggestions: () => [join(home, 'Library', 'Not there'), likely] })
    await watched.choose()
    // Neither is there yet.
    assert.deepEqual(shown.slice(1), [home])
    mkdirSync(likely, { recursive: true })
    await watched.choose()
    assert.equal(shown.at(-1), likely)
  })

  it('lists the audio files of the folder picked, each under its title where it carries one', async () => {
    put(HUM, HUM)
    put(RAIN, RAIN)
    put(BARE, BARE)
    put('notes.txt')
    put('cover.jpg')
    // What a Mac leaves beside a file on a drive that is not its own, and what a recorder keeps its own notes in.
    put(`._${HUM}`)
    put('CloudRecordings.db')
    make()
    answer = folder
    const status = await watched.choose()
    assert.deepEqual(status.folder, { name: 'Recordings', path: folder })
    assert.equal(status.error, null)
    assert.deepEqual(names(status), ['Kitchen hum.m4a', 'Rain on the roof.m4a', BARE])
    for (const file of status.files) {
      assert.match(file.key, /^[0-9a-f]{32}$/)
      assert.deepEqual(file.former, [])
      assert.equal(file.modified, OLD.getTime())
    }
    assert.equal(status.files[0].size, readFileSync(join(RECORDINGS, HUM)).length)
    // The page was told once, of the same.
    assert.deepEqual(changes, [status])
  })

  it('hands over a listed file by its key, and nothing else', async () => {
    const hum = put(HUM, HUM)
    put('private.txt', 'not for the page')
    make()
    answer = folder
    const { files } = await watched.choose()
    assert.equal(watched.file(files[0].key), hum)
    assert.equal(watched.file('private.txt'), null)
    assert.equal(watched.file('../private.txt'), null)
    assert.equal(watched.file(hum), null)
    assert.equal(watched.file(''), null)
  })

  it('remembers the folder for the next launch', async () => {
    put(HUM, HUM)
    make()
    answer = folder
    await watched.choose()
    watched.close()
    // What it wrote down names the recordings, so it is for the person alone to read.
    if (process.platform !== 'win32') assert.equal(statSync(join(dir, WATCHED_FILE)).mode & 0o777, 0o600)

    changes = []
    make()
    assert.equal(watched.status().folder.path, folder)
    await watched.start()
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a'])
    assert.equal(changes.length, 1)
    // And the panel starts on it.
    await watched.choose()
    assert.equal(shown.at(-1), folder)
  })

  it('lists a new recording once it is there, and tells the page only of a change', async () => {
    put(HUM, HUM)
    make()
    answer = folder
    await watched.choose()
    await watched.look()
    assert.equal(changes.length, 1)

    put(RAIN, RAIN)
    await watched.look()
    assert.deepEqual(names(changes.at(-1)), ['Kitchen hum.m4a', 'Rain on the roof.m4a'])
    assert.equal(changes.length, 2)

    rmSync(join(folder, HUM))
    await watched.look()
    assert.deepEqual(names(changes.at(-1)), ['Rain on the roof.m4a'])
    assert.equal(watched.file(changes[0].files[0].key), null)
  })

  it('reads the folder when the system says something changed in it', async () => {
    let heard
    put(HUM, HUM)
    make({
      quietMs: 5,
      watch: (place, options, listener) => {
        assert.equal(place, folder)
        assert.equal(options.recursive, true)
        heard = listener
        return new EventEmitter()
      },
    })
    answer = folder
    await watched.choose()
    put(RAIN, RAIN)
    heard('rename', RAIN)
    heard('change', RAIN)
    await new Promise((resolve) => setTimeout(resolve, 60))
    await watched.look()
    assert.deepEqual(names(changes.at(-1)), ['Kitchen hum.m4a', 'Rain on the roof.m4a'])
    // Two words from the system a moment apart were one reading; the look just above found nothing new.
    assert.equal(changes.length, 2)
  })

  it('leaves a folder that took long to read alone for a while, whatever the system says changed in it', async () => {
    let heard
    let readings = 0
    put(HUM, HUM)
    make({
      quietMs: 5,
      watch: (place, options, listener) => {
        heard = listener
        return new EventEmitter()
      },
      fs: {
        // A whole drive: a reading of it takes three seconds by the folder's clock.
        readdir: async (...args) => {
          readings += 1
          now += 3000
          return readdir(...args)
        },
        stat,
      },
    })
    answer = folder
    await watched.choose()
    assert.equal(readings, 1)

    // Something changes in it every moment, as in a home folder: it is not read again for each.
    put(RAIN, RAIN)
    heard('rename', RAIN)
    await new Promise((resolve) => setTimeout(resolve, 60))
    assert.equal(readings, 1)
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a'])

    // A minute on, the next word from the system has it read.
    now += 60_000
    heard('change', RAIN)
    await new Promise((resolve) => setTimeout(resolve, 60))
    await watched.look()
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a', 'Rain on the roof.m4a'])
  })

  it('does not read a folder that took long to read every few seconds either', async () => {
    let readings = 0
    put(HUM, HUM)
    make({
      pollMs: 10,
      fs: {
        readdir: async (...args) => {
          readings += 1
          // A poll falls due before this disk answers.
          await new Promise((resolve) => setTimeout(resolve, 30))
          now += 3000
          return readdir(...args)
        },
        stat,
      },
    })
    answer = folder
    await watched.choose()
    await new Promise((resolve) => setTimeout(resolve, 80))
    assert.equal(readings, 1)
    // A minute on it is read once, and left alone again after that reading.
    now += 60_000
    await new Promise((resolve) => setTimeout(resolve, 120))
    assert.equal(readings, 2)
  })

  it('reads a folder that took long to read at once when it is asked to', async () => {
    let readings = 0
    put(HUM, HUM)
    make({
      fs: {
        readdir: async (...args) => {
          readings += 1
          now += 3000
          return readdir(...args)
        },
        stat,
      },
    })
    answer = folder
    await watched.choose()
    put(BARE, BARE)
    await watched.look()
    assert.equal(readings, 2)
    assert.equal(names(watched.status()).length, 2)
  })

  it('holds a file back while it is still being written', async () => {
    put(HUM, HUM)
    const recording = put(RAIN, RAIN, new Date(now - 500))
    make({ settleMs: 2000 })
    answer = folder
    assert.deepEqual(names(await watched.choose()), ['Kitchen hum.m4a'])
    // Written again a moment before the next look: still not left alone.
    now += 1900
    utimesSync(recording, new Date(now - 100), new Date(now - 100))
    await watched.look()
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a'])
    now += 2000
    await watched.look()
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a', 'Rain on the roof.m4a'])
  })

  it('looks again by itself once a file being written has been left alone', async () => {
    put(HUM, HUM, new Date())
    make({ now: Date.now, settleMs: 80 })
    answer = folder
    assert.deepEqual(names(await watched.choose()), [])
    await new Promise((resolve) => setTimeout(resolve, 400))
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a'])
  })

  it('gives a file a new address when it was written again', async () => {
    const path = put(HUM, HUM)
    make()
    answer = folder
    const [before] = (await watched.choose()).files
    cpSync(join(RECORDINGS, RAIN), path)
    const later = new Date(OLD.getTime() + 60_000)
    utimesSync(path, later, later)
    await watched.look()
    const [after] = watched.status().files
    // The same file, under the same key, and the page can tell it is not the same audio.
    assert.equal(after.key, before.key)
    assert.notDeepEqual([after.size, after.modified], [before.size, before.modified])
    // Its title is read again, and the name it had is kept for the strokes painted with it.
    assert.equal(after.name, 'Rain on the roof.m4a')
    assert.deepEqual(after.former, ['Kitchen hum.m4a'])
  })

  it('keeps the names a recording went by, over a restart too', async () => {
    const path = put(BARE, BARE)
    make()
    answer = folder
    assert.deepEqual(names(await watched.choose()), [BARE])
    watched.close()

    // Given a title while the app was closed.
    cpSync(join(RECORDINGS, HUM), path)
    utimesSync(path, OLD, OLD)
    make()
    await watched.start()
    assert.deepEqual(watched.status().files.map((file) => [file.name, file.former]), [['Kitchen hum.m4a', [BARE]]])
    assert.deepEqual(JSON.parse(readFileSync(join(dir, WATCHED_FILE), 'utf8')), {
      folder,
      names: { [BARE]: ['Kitchen hum.m4a', BARE] },
    })

    // A file that has gone takes what was known of it along.
    rmSync(path)
    await watched.look()
    assert.deepEqual(JSON.parse(readFileSync(join(dir, WATCHED_FILE), 'utf8')), { folder, names: {} })
  })

  it('tells two recordings of one title apart by their files, the earlier keeping the title', async () => {
    put(HUM, HUM)
    put('20261004 120000-AAAA0000.m4a', HUM)
    make()
    answer = folder
    assert.deepEqual(names(await watched.choose()), [
      'Kitchen hum.m4a',
      'Kitchen hum (20261004 120000-AAAA0000).m4a',
    ])
  })

  it('lists a recording with no title by its file name, also when another recording has that for a title', async () => {
    // The recorder's file comes first, and its title is the name of a file a person put beside it.
    put(HUM, HUM)
    put('Kitchen hum.m4a', BARE)
    make()
    answer = folder
    assert.deepEqual(names(await watched.choose()), [`Kitchen hum (${HUM.slice(0, -4)}).m4a`, 'Kitchen hum.m4a'])
  })

  it('lists the folders under it, and passes over what is hidden', async () => {
    put('Field/Day 2/creek.wav')
    put('Field/pump.MP3')
    put('.Trash/old.m4a', HUM)
    put('Field/.hidden.wav')
    put('bell.aif')
    make()
    answer = folder
    assert.deepEqual(names(await watched.choose()), ['bell.aif', 'Field/Day 2/creek.wav', 'Field/pump.MP3'])
  })

  it('lists no more than its limit and says how many were left out', async () => {
    const entry = (name) => ({ name, isDirectory: () => false, isFile: () => true })
    make({
      fs: {
        readdir: async () => Array.from({ length: MAX_FILES + 7 }, (_, index) => entry(`take ${index}.wav`)),
        stat: async () => ({ size: 10, mtimeMs: OLD.getTime() }),
      },
    })
    answer = folder
    const status = await watched.choose()
    assert.equal(status.files.length, MAX_FILES)
    assert.equal(status.more, 7)
  })

  it('says why when the system keeps it out of the folder, and lists it once it is let in', async () => {
    put(HUM, HUM)
    let refused = true
    const refuse = Object.assign(new Error('EPERM: operation not permitted, scandir'), { code: 'EPERM' })
    make({
      platform: 'darwin',
      fs: { readdir: async (...given) => (refused ? Promise.reject(refuse) : readdir(...given)), stat },
    })
    answer = folder
    const status = await watched.choose()
    assert.deepEqual(status.files, [])
    assert.match(status.error, /^The Mac does not let the app read this folder\. Allow the app under System Settings, Privacy & Security, Full Disk Access/)
    // It stays the folder watched, so nothing has to be picked again.
    assert.equal(status.folder.path, folder)

    refused = false
    await watched.look()
    assert.equal(watched.status().error, null)
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a'])
  })

  it('says so when the folder has gone, keeps the names, and lists it again when it is back', async () => {
    put(BARE, HUM)
    make()
    answer = folder
    await watched.choose()
    const away = join(home, 'Elsewhere')
    renameSync(folder, away)
    await watched.look()
    assert.equal(watched.status().error, 'The folder is not there now. Its recordings are listed again when it is back.')
    assert.deepEqual(watched.status().files, [])
    renameSync(away, folder)
    await watched.look()
    assert.equal(watched.status().error, null)
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a'])
  })

  it('asks the system again for word of a folder that had gone and is back', async () => {
    // The word that was asked for was about a place that went: it says nothing of the folder that is there now.
    const asked = []
    let heard
    put(HUM, HUM)
    make({
      quietMs: 5,
      watch: (place, _options, listener) => {
        asked.push(place)
        heard = listener
        return Object.assign(new EventEmitter(), { close: () => asked.push('closed') })
      },
    })
    answer = folder
    await watched.choose()
    assert.deepEqual(asked, [folder])
    const away = join(home, 'Elsewhere')
    renameSync(folder, away)
    await watched.look()
    renameSync(away, folder)
    await watched.look()
    assert.deepEqual(asked, [folder, 'closed', folder])
    // And a look that finds it as it was asks for nothing more.
    await watched.look()
    assert.deepEqual(asked, [folder, 'closed', folder])
    // What is heard from then on is read as before.
    put(RAIN, RAIN)
    heard('rename', RAIN)
    await new Promise((resolve) => setTimeout(resolve, 60))
    assert.deepEqual(names(watched.status()), ['Kitchen hum.m4a', 'Rain on the roof.m4a'])
  })

  it('asks the system for word of a folder that was not there when the app opened, once it is', async () => {
    put(HUM, HUM)
    make()
    answer = folder
    await watched.choose()
    watched.close()
    const away = join(home, 'Elsewhere')
    renameSync(folder, away)

    const asked = []
    make({
      watch: (place) => {
        asked.push(existsSync(place))
        // As the system does for a place that is not there.
        if (!existsSync(place)) throw Object.assign(new Error('ENOENT: no such file or directory, watch'), { code: 'ENOENT' })
        return new EventEmitter()
      },
    })
    await watched.start()
    assert.match(watched.status().error, /^The folder is not there now/)
    renameSync(away, folder)
    await watched.look()
    assert.deepEqual(asked, [false, true])
  })

  it('lets the folder go, and writes nothing into it at any time', async () => {
    put(HUM, HUM)
    put('Field/pump.mp3')
    const before = readdirSync(folder, { recursive: true }).sort()
    make()
    answer = folder
    await watched.choose()
    const status = await watched.forget()
    assert.deepEqual(status, { folder: null, files: [], error: null, more: 0 })
    assert.deepEqual(changes.at(-1), status)
    assert.deepEqual(JSON.parse(readFileSync(join(dir, WATCHED_FILE), 'utf8')), { folder: null, names: {} })
    assert.deepEqual(readdirSync(folder, { recursive: true }).sort(), before)
    assert.equal(readFileSync(join(folder, HUM)).equals(readFileSync(join(RECORDINGS, HUM))), true)

    make()
    await watched.start()
    assert.equal(watched.status().folder, null)
  })

  it('watches another folder in place of the first', async () => {
    put(HUM, HUM)
    const other = join(home, 'Card')
    mkdirSync(other)
    make()
    answer = folder
    await watched.choose()
    writeFileSync(join(other, 'gate.wav'), 'x')
    utimesSync(join(other, 'gate.wav'), OLD, OLD)
    answer = other
    const status = await watched.choose()
    assert.equal(status.folder.name, 'Card')
    assert.deepEqual(names(status), ['gate.wav'])
    // The panel started on the folder watched before.
    assert.equal(shown.at(-1), folder)
  })

  it('says nothing of a folder that was given up while its titles were being read', async () => {
    put(HUM, HUM)
    const other = join(home, 'Card')
    mkdirSync(other)
    writeFileSync(join(other, 'gate.wav'), 'x')
    utimesSync(join(other, 'gate.wav'), OLD, OLD)
    // The clock is asked for once the folder has been walked, before a title is read: another folder is picked right then.
    let pick = false
    let picking = null
    make({
      now: () => {
        if (pick) {
          pick = false
          answer = other
          picking = watched.choose()
        }
        return now
      },
    })
    answer = folder
    await watched.choose()
    // A recording new to the folder, whose title takes a read of the file.
    put(RAIN, RAIN)
    pick = true
    await watched.look()
    const status = await picking
    assert.deepEqual(names(status), ['gate.wav'])
    // The page never heard of the first folder's recordings as the second's.
    assert.deepEqual(changes.filter((change) => change.folder?.name === 'Card').map(names), [['gate.wav']])
    assert.deepEqual(JSON.parse(readFileSync(join(dir, WATCHED_FILE), 'utf8')), { folder: other, names: { 'gate.wav': ['gate.wav'] } })

    // And the same when the folder is let go: its files are not said to be nobody's.
    changes = []
    make({
      now: () => {
        if (pick) {
          pick = false
          picking = watched.forget()
        }
        return now
      },
    })
    answer = folder
    await watched.choose()
    put(BARE, BARE)
    pick = true
    await watched.look()
    await picking
    assert.deepEqual(changes.filter((change) => change.folder === null).map(names), [[]])
  })

  it('watches nothing when what it kept cannot be read as a folder', async () => {
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, WATCHED_FILE), '{ not json')
    make()
    assert.equal(watched.status().folder, null)
    writeFileSync(join(dir, WATCHED_FILE), JSON.stringify({ folder: 7, names: [1] }))
    make()
    assert.equal(watched.status().folder, null)
  })

  it('moves what it could not read aside when it next writes, and does not write over it', async () => {
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, WATCHED_FILE), '{ "folder": "/half')
    put(HUM, HUM)
    make()
    answer = folder
    await watched.choose()
    watched.close()
    assert.equal(JSON.parse(readFileSync(join(dir, WATCHED_FILE), 'utf8')).folder, folder)
    const [aside] = readdirSync(dir).filter((name) => name.startsWith(`${WATCHED_FILE}.unread-`))
    assert.equal(readFileSync(join(dir, aside), 'utf8'), '{ "folder": "/half')
  })
})

describe('the tags on a watched folder\'s files', () => {
  const RED = [{ name: 'Red', colour: 'red' }]
  const BLUE = [{ name: 'Keepers', colour: 'blue' }]
  /** What the system is made to say of each file, by its name; and each time it was asked, the names asked about. */
  let said
  let asked
  /** When anything about a file last changed, which is all a tag given to it moves. */
  let stamps

  /** Something the system's answer waits for, where a test holds it back. */
  let held

  const reader = async (paths) => {
    asked.push(paths.map((path) => path.slice(folder.length + 1)))
    await held
    return paths.map((path) => said[path.slice(folder.length + 1)] ?? [])
  }
  const fs = {
    readdir,
    stat: async (path) => {
      const info = await stat(path)
      return { size: info.size, mtimeMs: info.mtimeMs, ctimeMs: stamps[path.slice(folder.length + 1)] ?? 1 }
    },
  }
  const tagsOf = (status) => Object.fromEntries(status.files.map((file) => [file.name, file.tags]))
  const watch = async (options = {}) => {
    answer = folder
    await make({ tags: reader, fs, ...options }).choose()
    await watched.tagged()
    return watched
  }

  beforeEach(() => {
    said = {}
    asked = []
    stamps = {}
    held = undefined
  })

  it('lists the files at once, and tells of them again with their tags once those are read', async () => {
    put('Kick.wav')
    put('Rain.wav')
    said = { 'Kick.wav': RED }
    await watch()

    assert.deepEqual(changes.map(tagsOf), [
      { 'Kick.wav': [], 'Rain.wav': [] },
      { 'Kick.wav': RED, 'Rain.wav': [] },
    ])
    assert.deepEqual(asked, [['Kick.wav', 'Rain.wav']])
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': RED, 'Rain.wav': [] })
  })

  it('says nothing twice when no file has a tag', async () => {
    put('Kick.wav')
    await watch()
    assert.equal(changes.length, 1)
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': [] })
  })

  it('reads a file\'s tags once for as long as nothing about the file changes', async () => {
    put('Kick.wav')
    said = { 'Kick.wav': RED }
    await watch()
    await watched.look()
    await watched.look()
    await watched.tagged()
    assert.equal(asked.length, 1)
  })

  it('reads them again of the one file something changed about, and shows the tags it had until then', async () => {
    put('Kick.wav')
    put('Rain.wav')
    said = { 'Kick.wav': RED, 'Rain.wav': BLUE }
    await watch()
    changes.length = 0
    asked.length = 0

    // Given another colour in the system's own file window: the file is as it was, but for when it last changed.
    said['Kick.wav'] = BLUE
    stamps['Kick.wav'] = 2
    let release
    held = new Promise((resolve) => (release = resolve))
    await watched.look()
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': RED, 'Rain.wav': BLUE })
    release()
    await watched.tagged()

    assert.deepEqual(asked, [['Kick.wav']])
    assert.deepEqual(changes.map(tagsOf), [{ 'Kick.wav': BLUE, 'Rain.wav': BLUE }])
  })

  it('does not read the folder again to say the tags it read', async () => {
    put('Kick.wav')
    put('Rain.wav')
    said = { 'Kick.wav': RED, 'Rain.wav': BLUE }
    let walks = 0
    await watch({ fs: { ...fs, readdir: (...args) => ((walks += 1), readdir(...args)) } })
    assert.equal(walks, 1)
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': RED, 'Rain.wav': BLUE })
  })

  it('shows a tag taken off as gone', async () => {
    put('Kick.wav')
    said = { 'Kick.wav': RED }
    await watch()
    delete said['Kick.wav']
    stamps['Kick.wav'] = 2
    await watched.look()
    await watched.tagged()
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': [] })
  })

  it('lists no tags, and stops asking after a few readings, when the system cannot be asked', async () => {
    put('Kick.wav')
    put('Rain.wav')
    await watch({
      tags: async (paths) => {
        asked.push(paths.length)
        return paths.map(() => null)
      },
    })
    // Once at each reading of the folder, and not over and over within one.
    assert.deepEqual(asked, [2])
    for (let i = 0; i < 5; i += 1) {
      await watched.look()
      await watched.tagged()
    }
    assert.deepEqual(asked, [2, 2, 2])
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': [], 'Rain.wav': [] })

    watched.close()
    await watch({
      tags: async () => {
        asked.push('threw')
        throw new Error('no such thing here')
      },
    })
    for (let i = 0; i < 5; i += 1) {
      await watched.look()
      await watched.tagged()
    }
    assert.deepEqual(asked, [2, 2, 2, 'threw', 'threw', 'threw'])
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': [], 'Rain.wav': [] })
  })

  it('keeps the tags a file shows when the system has no answer for it, and shows the new ones once it has', async () => {
    put('Kick.wav')
    put('Rain.wav')
    said = { 'Kick.wav': RED, 'Rain.wav': BLUE }
    let answers = true
    await watch({
      tags: async (paths) => {
        const read = await reader(paths)
        return answers ? read : read.map(() => null)
      },
    })
    changes.length = 0

    // Given another colour, at a moment the system does not answer (a slow drive, a batch that took too long).
    said['Kick.wav'] = BLUE
    stamps['Kick.wav'] = 2
    answers = false
    await watched.look()
    await watched.tagged()
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': RED, 'Rain.wav': BLUE })
    assert.deepEqual(changes, [])

    answers = true
    await watched.look()
    await watched.tagged()
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': BLUE, 'Rain.wav': BLUE })
    // Only the one file was ever asked about again.
    assert.deepEqual(asked.slice(1), [['Kick.wav'], ['Kick.wav']])
  })

  it('keeps the tags a file had when the system never answers for it', async () => {
    put('Kick.wav')
    said = { 'Kick.wav': RED }
    let answers = true
    await watch({
      tags: async (paths) => {
        const read = await reader(paths)
        return answers ? read : read.map(() => null)
      },
    })
    stamps['Kick.wav'] = 2
    answers = false
    for (let i = 0; i < 6; i += 1) {
      await watched.look()
      await watched.tagged()
    }
    assert.equal(asked.length, 4)
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': RED })
  })

  it('takes nothing for a file\'s tags while the folder cannot be read, and reads them when it is back', async () => {
    put('Kick.wav')
    said = { 'Kick.wav': RED }
    let release
    held = new Promise((resolve) => (release = resolve))
    answer = folder
    await make({ tags: reader, fs }).choose()
    // The drive goes while the tags are asked for: the system then says nothing of the file, which reads as no tags.
    const away = `${folder} away`
    renameSync(folder, away)
    await watched.look()
    assert.notEqual(watched.status().error, null)
    said = {}
    release()
    await watched.tagged()
    held = undefined

    renameSync(away, folder)
    said = { 'Kick.wav': RED }
    await watched.look()
    await watched.tagged()
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': RED })
  })

  it('reads a file that went and came back again, and keeps nothing of one that is gone', async () => {
    const kick = put('Kick.wav')
    said = { 'Kick.wav': RED }
    await watch()
    rmSync(kick)
    await watched.look()
    await watched.tagged()
    assert.deepEqual(tagsOf(watched.status()), {})

    put('Kick.wav')
    said = {}
    await watched.look()
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': [] })
    await watched.tagged()
    assert.equal(asked.length, 2)
    assert.deepEqual(tagsOf(watched.status()), { 'Kick.wav': [] })
  })

  it('asks about a large folder some hundreds of files at a time, and of each file once', async () => {
    for (let i = 0; i < 900; i += 1) put(`s${String(i).padStart(3, '0')}.wav`)
    said = { 's000.wav': RED, 's450.wav': BLUE, 's899.wav': RED }
    await watch()
    assert.deepEqual(
      asked.map((names) => names.length),
      [400, 400, 100],
    )
    assert.equal(new Set(asked.flat()).size, 900)
    const tagged = watched.status().files.filter((file) => file.tags.length > 0)
    assert.deepEqual(
      tagged.map((file) => file.name),
      ['s000.wav', 's450.wav', 's899.wav'],
    )
  })

  it('says nothing of a folder let go while its tags were being read, and reads the next folder\'s own', async () => {
    put('Kick.wav')
    said = { 'Kick.wav': RED }
    let letGo
    const held = new Promise((resolve) => (letGo = resolve))
    let first = true
    answer = folder
    make({
      fs,
      tags: async (paths) => {
        if (first) {
          first = false
          await held
        }
        return reader(paths)
      },
    })
    await watched.choose()

    const other = join(home, 'Other')
    mkdirSync(other)
    writeFileSync(join(other, 'Snare.wav'), 'not really audio')
    utimesSync(join(other, 'Snare.wav'), OLD, OLD)
    answer = other
    await watched.choose()
    changes.length = 0
    letGo()
    await watched.tagged()

    assert.deepEqual(names(watched.status()), ['Snare.wav'])
    assert.deepEqual(tagsOf(watched.status()), { 'Snare.wav': [] })
    assert.ok(changes.every((status) => status.folder?.path === other))
  })

  it('gives no file any tags where the system keeps none', async () => {
    put('Kick.wav')
    answer = folder
    const status = await make().choose()
    assert.equal('tags' in status.files[0], false)
    await watched.tagged()
  })

  it('never writes to the folder for it', async () => {
    put('Kick.wav')
    put('Deep/Rain.wav')
    said = { 'Kick.wav': RED }
    const before = readdirSync(folder, { recursive: true }).sort()
    const stamp = statSync(join(folder, 'Kick.wav')).mtimeMs
    await watch()
    assert.deepEqual(readdirSync(folder, { recursive: true }).sort(), before)
    assert.equal(statSync(join(folder, 'Kick.wav')).mtimeMs, stamp)
  })
})

describe('the kinds of file a watched folder lists', () => {
  it('are the kinds the page reads', () => {
    // The page's table: each row an extension and a media type.
    const page = readFileSync(join(here, '..', '..', 'app', 'frontend', 'audio', 'audio-file.ts'), 'utf8')
    const table = page.slice(page.indexOf('const KINDS'), page.indexOf(']\n', page.indexOf('const KINDS')))
    const extensions = [...new Set([...table.matchAll(/\['([a-z0-9]+)', 'audio\//g)].map((row) => row[1]))]
    assert.ok(extensions.length > 10, 'the table was not found in audio-file.ts')
    assert.deepEqual([...AUDIO_EXTENSIONS].sort(), extensions.sort())
  })
})
