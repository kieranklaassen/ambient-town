// The folders added under Local, on made-up folders of sounds in a temporary
// place and with a folder panel that answers what the test says: nothing here
// shows a panel, leaves the temporary folder, or knows what is on anyone's
// machine.

import assert from 'node:assert/strict'
import { EventEmitter } from 'node:events'
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, utimesSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'

import { LOCAL_FOLDERS_FILE, LocalFolders, MAX_FOLDERS, MAX_FOLDER_DEPTH, MAX_FOLDER_FILES } from '../local-folders.mjs'
import { MAX_FILES, WATCHED_FILE, WatchedFolder } from '../watched-folder.mjs'

let root
let dir
let home
/** What the next panel answers (null: the person closes it), and what each was started on. */
let answer
let shown
let changes
let now
let folders

/** A long while ago, as a file's own time: left alone long enough to be listed. */
const OLD = new Date('2026-10-01T08:00:00Z')

/** Puts a file under home as one written a while ago, and answers where it is. */
function put(relative, bytes = 'not really audio', when = OLD) {
  const path = join(home, relative)
  mkdirSync(dirname(path), { recursive: true })
  writeFileSync(path, bytes)
  utimesSync(path, when, when)
  return path
}

function make(options = {}) {
  folders = new LocalFolders({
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
    // No test waits on the system's word or on a clock: each reads a folder when it means to.
    watching: { now: () => now, watch: () => new EventEmitter(), pollMs: 3_600_000 },
    ...options,
  })
  return folders
}

/** Adds the folder at `relative` under home, as a person picking it in the panel. */
async function add(relative) {
  answer = join(home, relative)
  return folders.add()
}

const names = (folder) => folder.files.map((file) => file.name).sort()
const kept = () => JSON.parse(readFileSync(join(dir, LOCAL_FOLDERS_FILE), 'utf8'))
/** Everything under a folder with its bytes, to see that nothing was touched. */
const everything = (folder) =>
  readdirSync(folder, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => {
      const path = join(entry.parentPath, entry.name)
      return [path, readFileSync(path, 'utf8'), statSync(path).mtimeMs]
    })
    .sort()

beforeEach(() => {
  root = mkdtempSync(join(tmpdir(), 'ambient-town-folders-'))
  dir = join(root, 'app')
  home = join(root, 'home')
  mkdirSync(home, { recursive: true })
  answer = null
  shown = []
  changes = []
  now = Date.parse('2026-10-05T05:00:00Z')
  put('Sounds/Pad.wav')
  put('Sounds/Drums/Kick.wav')
  put('Sounds/Drums/Deep/Sub.aif')
  put('Sounds/cover.jpg')
  put('Sounds/._Pad.wav')
  put('Field/Creek.flac')
})
afterEach(() => {
  folders?.close()
  folders = null
  rmSync(root, { recursive: true, force: true })
})

describe('adding a folder', () => {
  it('lists none before one is added, and writes nothing down', () => {
    assert.deepEqual(make().status(), { folders: [] })
    assert.equal(existsSync(join(dir, LOCAL_FOLDERS_FILE)), false)
  })

  it('lists the folder picked with the audio files in it and in its folders, each under its place beneath it', async () => {
    make()
    const answered = await add('Sounds')
    assert.equal(answered.folders.length, 1)
    const [sounds] = answered.folders
    assert.equal(answered.added, sounds.id)
    assert.match(sounds.id, /^[0-9a-f]{12}$/)
    assert.equal(sounds.name, 'Sounds')
    assert.equal(sounds.path, join(home, 'Sounds'))
    assert.equal(sounds.error, null)
    assert.equal(sounds.more, 0)
    // What is not audio, and what the system hides, is not listed.
    assert.deepEqual(names(sounds), ['Drums/Deep/Sub.aif', 'Drums/Kick.wav', 'Pad.wav'])
    // A file goes by its own name: none is read for a title, and none has gone by another.
    for (const file of sounds.files) {
      assert.match(file.key, /^[0-9a-f]{32}$/)
      assert.deepEqual(file.former, [])
      assert.equal(file.modified, OLD.getTime())
    }
    assert.deepEqual(folders.status(), { folders: answered.folders })
  })

  it('adds a folder to the ones there, in the order they were added, and never in place of one', async () => {
    make()
    await add('Sounds')
    const answered = await add('Field')
    assert.deepEqual(answered.folders.map((folder) => folder.name), ['Sounds', 'Field'])
    assert.equal(answered.added, answered.folders[1].id)
    assert.deepEqual(names(answered.folders[0]), ['Drums/Deep/Sub.aif', 'Drums/Kick.wav', 'Pad.wav'])
    assert.deepEqual(names(answered.folders[1]), ['Creek.flac'])
  })

  it('changes nothing when the person closes the panel', async () => {
    make()
    await add('Sounds')
    const before = folders.status()
    answer = null
    assert.equal(await folders.add(), null)
    assert.deepEqual(folders.status(), before)
  })

  it('reads a folder that is listed already again, and does not list it twice', async () => {
    make()
    const first = await add('Sounds')
    put('Sounds/Bell.wav')
    // Picked by another spelling of the same place.
    answer = join(home, 'Field', '..', 'Sounds')
    const again = await folders.add()
    assert.equal(again.folders.length, 1)
    assert.equal(again.added, first.added)
    assert.deepEqual(names(again.folders[0]), ['Bell.wav', 'Drums/Deep/Sub.aif', 'Drums/Kick.wav', 'Pad.wav'])
    assert.equal(kept().folders.length, 1)
  })

  it('starts the panel at home, and after that beside the folder added last', async () => {
    make()
    await add('Sounds')
    await add('Field')
    answer = null
    await folders.add()
    assert.deepEqual(shown, [home, home, home])
    put('Elsewhere/Deep/Packs/One/a.wav')
    await add('Elsewhere/Deep/Packs/One')
    answer = null
    await folders.add()
    assert.equal(shown.at(-1), join(home, 'Elsewhere', 'Deep', 'Packs'))
  })

  it('gives two folders that each hold a file of one name a key each, and finds each file by its key', async () => {
    make()
    put('One/Kick.wav', 'the first')
    put('Two/Kick.wav', 'the second')
    await add('One')
    const { folders: listed } = await add('Two')
    const [one] = listed[0].files
    const [two] = listed[1].files
    assert.equal(one.name, two.name)
    assert.notEqual(one.key, two.key)
    assert.equal(folders.file(one.key), join(home, 'One', 'Kick.wav'))
    assert.equal(folders.file(two.key), join(home, 'Two', 'Kick.wav'))
    assert.equal(folders.file('0'.repeat(32)), null)
    assert.equal(folders.file('../../etc/passwd'), null)
  })

  it('keeps no more than it says it does, and says so without showing the panel', async () => {
    make()
    for (let index = 0; index < MAX_FOLDERS; index += 1) {
      put(`Many/${index}/a.wav`)
      await add(`Many/${index}`)
    }
    const asked = shown.length
    put('Many/one-more/a.wav')
    const refused = await add('Many/one-more')
    assert.equal(shown.length, asked)
    assert.equal(refused.folders.length, MAX_FOLDERS)
    assert.equal(refused.added, undefined)
    assert.match(refused.error, /32 folders are listed, which is as many as are kept/)
  })
})

describe('how much of a folder is listed', () => {
  it('lists a folder of more files than the folder of recordings does, and files kept many folders deep', async () => {
    assert.ok(MAX_FOLDER_FILES > MAX_FILES)
    make()
    const deep = Array.from({ length: MAX_FOLDER_DEPTH }, (_, index) => `d${index}`).join('/')
    put(`Packs/${deep}/Deep.wav`)
    put(`Packs/${deep}/further/Too deep.wav`)
    const [packs] = (await add('Packs')).folders
    assert.deepEqual(names(packs), [`${deep}/Deep.wav`])
  })

  it('says how many more a folder holds than are listed', async () => {
    make({ watching: { now: () => now, watch: () => new EventEmitter(), pollMs: 3_600_000, maxFiles: 2 } })
    const [sounds] = (await add('Sounds')).folders
    assert.equal(sounds.files.length, 2)
    assert.equal(sounds.more, 1)
  })
})

describe('remembering the folders', () => {
  it('writes down where each is and nothing of what is in it, for the person alone to read', async () => {
    make()
    const { added } = await add('Sounds')
    assert.deepEqual(kept(), { folders: [{ id: added, folder: join(home, 'Sounds') }] })
    if (process.platform !== 'win32') assert.equal(statSync(join(dir, LOCAL_FOLDERS_FILE)).mode & 0o777, 0o600)
  })

  it('lists them again on the next launch, under the ids and keys they had, once it has started', async () => {
    make()
    await add('Sounds')
    const before = (await add('Field')).folders
    folders.close()

    const again = make()
    // Known at once, by where they are; read when the app starts watching.
    assert.deepEqual(again.status().folders.map((folder) => [folder.id, folder.name, folder.files.length]), before.map((folder) => [folder.id, folder.name, 0]))
    await again.start()
    assert.deepEqual(again.status().folders, before)
  })

  it('says of a folder that it is being read until it has been read once, so that it is not taken for an empty one', async () => {
    make()
    await add('Sounds')
    mkdirSync(join(home, 'Empty'))
    const added = (await add('Empty')).folders
    // Read as it was added: neither is still being read, the empty one included.
    assert.deepEqual(added.map((folder) => 'reading' in folder), [false, false])
    folders.close()

    const again = make()
    assert.deepEqual(again.status().folders.map((folder) => folder.reading), [true, true])
    await again.start()
    assert.deepEqual(again.status().folders.map((folder) => 'reading' in folder), [false, false])
    assert.deepEqual(changes.at(-1).folders.map((folder) => 'reading' in folder), [false, false])
  })

  it('starts with none when what is kept cannot be read, and takes nothing that is not a folder of its own', async () => {
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, LOCAL_FOLDERS_FILE), 'not json')
    assert.deepEqual(make().status(), { folders: [] })
    const place = join(home, 'Sounds')
    writeFileSync(
      join(dir, LOCAL_FOLDERS_FILE),
      JSON.stringify({
        folders: [
          { id: 'aaaaaaaaaaaa', folder: place },
          { id: 'aaaaaaaaaaaa', folder: join(home, 'Field') },
          { id: 'bbbbbbbbbbbb', folder: place },
          { id: '../escape', folder: join(home, 'Field') },
          { id: 'cccccccccccc', folder: '' },
          { id: 'dddddddddddd' },
          null,
          'a string',
        ],
      }),
    )
    assert.deepEqual(make().status().folders.map((folder) => [folder.id, folder.path]), [['aaaaaaaaaaaa', place]])
  })

  it('keeps a folder that has gone on the list, says it is not there, and lists it again when it is back', async () => {
    make()
    put('Card/Take.wav')
    await add('Card')
    rmSync(join(home, 'Card'), { recursive: true })
    const [gone] = (await folders.look()).folders
    assert.equal(gone.name, 'Card')
    assert.deepEqual(gone.files, [])
    assert.equal(gone.error, 'The folder is not there now. Its files are listed again when it is back.')
    assert.equal(kept().folders.length, 1)
    put('Card/Take.wav')
    const [back] = (await folders.look()).folders
    assert.equal(back.error, null)
    assert.deepEqual(names(back), ['Take.wav'])
  })

  it('leaves the folder of recordings alone: that is kept in a file of its own, under keys of its own', async () => {
    const recordings = new WatchedFolder({ dir, home: () => home, dialogs: { pick: async () => join(home, 'Sounds') }, now: () => now, watch: () => new EventEmitter(), pollMs: 3_600_000 })
    const watched = await recordings.choose()
    make()
    const { folders: listed } = await add('Sounds')
    // The same folder, watched for recordings and added by hand: each lists its files under its own keys.
    const theirs = new Set(watched.files.map((file) => file.key))
    assert.equal(listed[0].files.some((file) => theirs.has(file.key)), false)
    await folders.remove(listed[0].id)
    assert.equal(JSON.parse(readFileSync(join(dir, WATCHED_FILE), 'utf8')).folder, join(home, 'Sounds'))
    assert.equal(recordings.status().files.length, 3)
    recordings.close()
  })
})

describe('taking a folder off the list', () => {
  it('forgets the folder and touches nothing in it', async () => {
    make()
    const { added } = await add('Sounds')
    await add('Field')
    const before = everything(home)
    const after = await folders.remove(added)
    assert.deepEqual(after.folders.map((folder) => folder.name), ['Field'])
    assert.deepEqual(kept().folders.map((folder) => folder.folder), [join(home, 'Field')])
    assert.deepEqual(everything(home), before)
  })

  it('no longer hands out its files', async () => {
    make()
    const { added, folders: listed } = await add('Sounds')
    const [file] = listed[0].files
    assert.notEqual(folders.file(file.key), null)
    await folders.remove(added)
    assert.equal(folders.file(file.key), null)
  })

  it('changes nothing for an id that is not on the list', async () => {
    make()
    await add('Sounds')
    const before = folders.status()
    changes.length = 0
    assert.deepEqual(await folders.remove('nowhere'), before)
    assert.deepEqual(await folders.remove(undefined), before)
    assert.deepEqual(changes, [])
  })

  it('gives a folder added again an id of its own', async () => {
    make()
    const first = await add('Sounds')
    await folders.remove(first.added)
    const again = await add('Sounds')
    assert.notEqual(again.added, first.added)
    assert.deepEqual(names(again.folders[0]), ['Drums/Deep/Sub.aif', 'Drums/Kick.wav', 'Pad.wav'])
  })
})

describe('what the page is told', () => {
  it('hears of a folder added, of one read again that holds something new, and of one taken off', async () => {
    make()
    const { added } = await add('Sounds')
    assert.equal(changes.length, 1)
    assert.deepEqual(changes[0], folders.status())

    // Read again and as it was: nothing to tell.
    await folders.look()
    assert.equal(changes.length, 1)

    put('Sounds/Bell.wav')
    await folders.look(added)
    assert.equal(changes.length, 2)
    assert.deepEqual(names(changes[1].folders[0]), ['Bell.wav', 'Drums/Deep/Sub.aif', 'Drums/Kick.wav', 'Pad.wav'])

    await folders.remove(added)
    assert.deepEqual(changes.at(-1), { folders: [] })
  })

  it('reads only the folder named when one is, and every folder when none is', async () => {
    make()
    const sounds = (await add('Sounds')).added
    const field = (await add('Field')).added
    put('Sounds/Bell.wav')
    put('Field/Wind.wav')
    const one = await folders.look(field)
    assert.deepEqual(names(one.folders[0]), ['Drums/Deep/Sub.aif', 'Drums/Kick.wav', 'Pad.wav'])
    assert.deepEqual(names(one.folders[1]), ['Creek.flac', 'Wind.wav'])
    const all = await folders.look()
    assert.deepEqual(names(all.folders.find((folder) => folder.id === sounds)), ['Bell.wav', 'Drums/Deep/Sub.aif', 'Drums/Kick.wav', 'Pad.wav'])
  })

  it('does not list a file that is still being written until it has been left alone', async () => {
    make()
    const { added } = await add('Sounds')
    put('Sounds/Fresh.wav', 'half of it', new Date(now - 200))
    assert.equal(names((await folders.look(added)).folders[0]).includes('Fresh.wav'), false)
    now += 60_000
    assert.equal(names((await folders.look(added)).folders[0]).includes('Fresh.wav'), true)
  })
})

describe('the tags on the files of folders added', () => {
  const RED = [{ name: 'Red', colour: 'red' }]
  const watching = (tags) => ({ now: () => now, watch: () => new EventEmitter(), pollMs: 3_600_000, tags })
  const tagsOf = (folder) => Object.fromEntries(folder.files.map((file) => [file.name, file.tags]))

  it('are read for each folder, and the page is told again with them', async () => {
    put('Tagged/Kick.wav')
    put('Tagged/Snare.wav')
    put('Plain/Kick.wav')
    const asked = []
    make({
      watching: watching(async (paths) => {
        asked.push(...paths)
        return paths.map((path) => (path === join(home, 'Tagged/Kick.wav') ? RED : []))
      }),
    })
    await add('Tagged')
    await add('Plain')
    await folders.tagged()

    const [tagged, plain] = folders.status().folders
    assert.deepEqual(tagsOf(tagged), { 'Kick.wav': RED, 'Snare.wav': [] })
    assert.deepEqual(tagsOf(plain), { 'Kick.wav': [] })
    assert.deepEqual(asked.sort(), [join(home, 'Plain/Kick.wav'), join(home, 'Tagged/Kick.wav'), join(home, 'Tagged/Snare.wav')])
    assert.deepEqual(tagsOf(changes.at(-1).folders[0]), { 'Kick.wav': RED, 'Snare.wav': [] })
  })

  it('are no part of a file where the system keeps none', async () => {
    put('Tagged/Kick.wav')
    make()
    await add('Tagged')
    assert.equal('tags' in folders.status().folders[0].files[0], false)
  })

  it('stop being read of a folder taken off the list', async () => {
    for (let i = 0; i < 900; i += 1) put(`Many/s${i}.wav`)
    let letGo
    const held = new Promise((resolve) => (letGo = resolve))
    let asked = 0
    make({
      watching: watching(async (paths) => {
        asked += 1
        await held
        return paths.map(() => RED)
      }),
    })
    const added = await add('Many')
    const { id } = added.folders[0]
    const reading = folders.tagged()
    await folders.remove(id)
    changes.length = 0
    letGo()
    await reading

    assert.equal(asked, 1)
    assert.deepEqual(folders.status().folders, [])
    assert.deepEqual(changes, [])
  })
})
