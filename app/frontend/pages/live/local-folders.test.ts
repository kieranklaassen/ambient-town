// @vitest-environment jsdom

import { afterEach, describe, expect, it } from 'vitest'

import {
  LOCAL_FOLDS_STORAGE_KEY,
  MEMOS_FOLDER_ID,
  addFolderInfo,
  awaitedFolders,
  findDesktopLocalFolders,
  folderInfo,
  folderLabel,
  folderLine,
  folderSamples,
  foldersBySound,
  inTreeOrder,
  keepFolds,
  listedSounds,
  localTabInfo,
  localTree,
  sameFolderSamples,
  shellFolder,
  storedFolds,
  type AddedFolder,
  type LocalFile,
  type LocalFolderView,
  type TreeRow,
} from './local-folders'
import type { SampleItem } from './sample-library'

afterEach(() => {
  window.localStorage.clear()
  delete (globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop
})

const file = (key: string, name: string): LocalFile => ({ key, name, former: [], size: 10, modified: 1, byName: true, url: `blob:${key}` })
const sound = (id: number, name: string): SampleItem => ({ id, name, url: `blob:${name}` })
const added = (id: string, name: string, samples: SampleItem[], more: Partial<LocalFolderView> = {}): LocalFolderView => ({ id, kind: 'added', name, path: null, samples, error: null, more: 0, asks: false, reading: false, again: false, ...more })
const memos = (name: string | null, samples: SampleItem[] = [], more: Partial<LocalFolderView> = {}): LocalFolderView => ({ id: MEMOS_FOLDER_ID, kind: 'memos', name, path: null, samples, error: null, more: 0, asks: false, reading: false, again: false, ...more })
/** A tree's rows as words: a folder as `>name (count)` open or `+name (count)` shut, a file by its label, each after a dot per step in. */
const drawn = (rows: readonly TreeRow[]) => rows.map((row) => `${'.'.repeat(row.depth)}${row.kind === 'folder' ? `${row.open ? '>' : '+'}${row.label} (${row.count})` : row.label}`)

describe('the order of a folder’s tree', () => {
  it('has at each level the folders first, then the files, each by name as a person counts', () => {
    const names = ['Pad 10.wav', 'pad 2.aif', 'Kick.mp3', 'drums/Snare.flac', 'Pad 1.caf', 'Drums/Deep/Sub.wav', 'ambient/Air.wav', 'drums/Hat.wav']
    expect([...names].sort(inTreeOrder)).toEqual([
      'ambient/Air.wav',
      'Drums/Deep/Sub.wav',
      'drums/Hat.wav',
      'drums/Snare.flac',
      'Kick.mp3',
      'Pad 1.caf',
      'pad 2.aif',
      'Pad 10.wav',
    ])
  })

  it('is the same whatever order the names came in', () => {
    const names = ['b/c/d.wav', 'b/a.wav', 'a.wav', 'b/c/a.wav', 'c.wav', 'a/z.wav']
    const sorted = [...names].sort(inTreeOrder)
    expect([...names].reverse().sort(inTreeOrder)).toEqual(sorted)
    expect(sorted).toEqual(['a/z.wav', 'b/c/a.wav', 'b/c/d.wav', 'b/a.wav', 'a.wav', 'c.wav'])
  })

  it('never calls two different names the same, so a list keeps one order', () => {
    expect(inTreeOrder('Kick.wav', 'kick.wav')).not.toBe(0)
    expect(inTreeOrder('Kick.wav', 'kick.wav')).toBe(-inTreeOrder('kick.wav', 'Kick.wav'))
    expect(inTreeOrder('a/Kick.wav', 'a/Kick.wav')).toBe(0)
  })
})

describe('a folder’s files as Local sounds', () => {
  it('lists them in tree order, each under its id and at its address, and leaves out a file with no id', () => {
    const files = [file('k1', 'Pad.wav'), file('k2', 'Drums/Kick.wav'), file('k3', 'Bell.wav'), file('k4', 'Nameless.wav')]
    const ids = new Map([['k1', -1], ['k2', -2], ['k3', -3]])
    expect(folderSamples(files, ids)).toEqual([
      { id: -2, name: 'Drums/Kick.wav', url: 'blob:k2' },
      { id: -3, name: 'Bell.wav', url: 'blob:k3' },
      { id: -1, name: 'Pad.wav', url: 'blob:k1' },
    ])
    // The list it was given is as it was.
    expect(files.map((listed) => listed.key)).toEqual(['k1', 'k2', 'k3', 'k4'])
  })

  it('takes a folder of the shell’s as one whose files go by their names, say its name as their folder and are fetched from the shell', () => {
    const folder = shellFolder({ id: 'abc', name: 'Sounds', path: '/Users/someone/Sounds', files: [{ key: 'a'.repeat(32), name: 'Kick.wav', former: [], size: 5, modified: 9 }], error: null, more: 3 })
    // The shell watches it: there is nothing to read again by hand.
    expect(folder).toMatchObject({ id: 'abc', name: 'Sounds', path: '/Users/someone/Sounds', error: null, more: 3, asks: false, reading: false, again: false })
    expect(folder.files).toEqual([{ key: 'a'.repeat(32), name: 'Kick.wav', former: [], size: 5, modified: 9, byName: true, folder: 'Sounds', url: `/watched-folder/${'a'.repeat(32)}?v=9-5` }])
  })

  it('takes a folder the shell has not read yet as one being read, which its head says in place of calling it empty', () => {
    const folder = shellFolder({ id: 'abc', name: 'Sounds', path: '/Users/someone/Sounds', files: [], error: null, more: 0, reading: true })
    expect(folder.reading).toBe(true)
    const view: LocalFolderView = { id: folder.id, kind: 'added', name: folder.name, path: folder.path, samples: [], error: folder.error, more: folder.more, asks: folder.asks, reading: folder.reading, again: folder.again }
    expect(folderLine(view)).toEqual({ text: 'Reading…', alarm: false })
    expect(folderLine({ ...view, reading: false })).toEqual({ text: 'No audio files in it.', alarm: false })
  })
})

describe('what a piece is told of the folders added', () => {
  const folder = (name: string, files: LocalFile[] = [], more: Partial<AddedFolder> = {}): AddedFolder => ({ id: name, name, path: null, files, error: null, more: 0, asks: false, reading: false, again: true, ...more })
  const kick = (key: string, of: string): LocalFile => ({ ...file(key, 'Kick.wav'), folder: of })

  it('has a sound wait only for a folder nothing is known of yet: one read for the first time, or one the browser asks about', () => {
    expect(
      awaitedFolders([
        folder('Read', [kick('a', 'Read')]),
        folder('Empty'),
        folder('First read', [], { reading: true }),
        folder('Asks', [], { asks: true }),
        // Listed before: what is known of it stands while it is read again, and when the browser asks again.
        folder('Read again', [kick('b', 'Read again')], { reading: true }),
        folder('Asks again', [kick('c', 'Asks again')], { asks: true }),
        // One that cannot be read is not waited for, nor while it is tried again.
        folder('Gone', [], { error: 'The folder is not there now.' }),
        folder('Gone, tried again', [], { error: 'The folder is not there now.', reading: true }),
      ]),
    ).toEqual(['First read', 'Asks'])
    expect(awaitedFolders([])).toEqual([])
    // As the shell says of one at launch, before it has read it.
    expect(awaitedFolders([shellFolder({ id: 'abc', name: 'Sounds', path: '/Sounds', files: [], error: null, more: 0, reading: true })])).toEqual(['Sounds'])
  })

  it('lists the sounds of the folders listed now, in their order: a folder off the list takes its sounds with it at once', () => {
    const kept = new Map([
      ['one', [sound(-1, 'Kick.wav'), sound(-2, 'Snare.wav')]],
      ['two', [sound(-3, 'Rain.wav')]],
    ])
    expect(listedSounds([{ id: 'one' }, { id: 'two' }], kept).map((item) => item.id)).toEqual([-1, -2, -3])
    expect(listedSounds([{ id: 'two' }, { id: 'one' }], kept).map((item) => item.id)).toEqual([-3, -1, -2])
    // The first is off the list, and what was kept of its files is not let go yet: none of them is listed.
    expect(listedSounds([{ id: 'two' }], kept).map((item) => item.id)).toEqual([-3])
    // A folder just listed, whose files have no ids yet, has nothing to list.
    expect(listedSounds([{ id: 'two' }, { id: 'three' }], kept).map((item) => item.id)).toEqual([-3])
    expect(listedSounds([], kept)).toEqual([])
  })

  it('says which folder each sound is a file of, and nothing of a file that says none or has no id', () => {
    const folders = [folder('Pack one', [kick('a', 'Pack one'), file('loose', 'Loose.wav')]), folder('Pack two', [kick('b', 'Pack two'), kick('c', 'Pack two')])]
    const ids = new Map([['a', -1], ['loose', -2], ['b', -3]])
    expect([...foldersBySound(folders, ids)]).toEqual([[-1, 'Pack one'], [-3, 'Pack two']])
  })
})

describe('the folders as a tree', () => {
  const SOUNDS = added('s', 'Sounds', [sound(-1, 'Drums/Deep/Sub.aif'), sound(-2, 'Drums/Kick.wav'), sound(-3, 'Drums/Snare.wav'), sound(-4, 'Field/Creek.flac'), sound(-5, 'Bell.wav')])
  const MEMOS = memos('Recordings', [sound(-10, 'Rain on the roof.m4a'), sound(-11, 'Kitchen hum.m4a')])

  it('opens each folder’s head, and shuts the folders inside it, until one is pressed', () => {
    const [recordings, sounds] = localTree([MEMOS, SOUNDS], new Set())
    expect(recordings).toMatchObject({ open: true, count: 2 })
    expect(drawn(recordings.rows)).toEqual(['Rain on the roof.m4a', 'Kitchen hum.m4a'])
    expect(sounds).toMatchObject({ open: true, count: 5 })
    expect(drawn(sounds.rows)).toEqual(['+Drums (3)', '+Field (1)', 'Bell.wav'])
  })

  it('shows what is in a folder pressed open, a step in, and what is in a folder inside it only when that is open too', () => {
    const [sounds] = localTree([SOUNDS], new Set(['s/Drums']))
    expect(drawn(sounds.rows)).toEqual(['>Drums (3)', '.+Deep (1)', '.Kick.wav', '.Snare.wav', '+Field (1)', 'Bell.wav'])
    const [deeper] = localTree([SOUNDS], new Set(['s/Drums', 's/Drums/Deep']))
    expect(drawn(deeper.rows)).toEqual(['>Drums (3)', '.>Deep (1)', '..Sub.aif', '.Kick.wav', '.Snare.wav', '+Field (1)', 'Bell.wav'])
    // A folder pressed open under one that is shut is not shown, and is open again once that one is.
    const [hidden] = localTree([SOUNDS], new Set(['s/Drums/Deep']))
    expect(drawn(hidden.rows)).toEqual(['+Drums (3)', '+Field (1)', 'Bell.wav'])
  })

  it('folds a whole folder away under its head, and still counts what it holds', () => {
    const [recordings, sounds] = localTree([MEMOS, SOUNDS], new Set(['s', 's/Drums']))
    expect(recordings.rows).toHaveLength(2)
    expect(sounds).toMatchObject({ open: false, count: 5, rows: [] })
  })

  it('gives every row a key of its own, a file’s its sample id', () => {
    const [sounds] = localTree([SOUNDS], new Set(['s/Drums', 's/Drums/Deep', 's/Field']))
    const keys = sounds.rows.map((row) => row.key)
    expect(new Set(keys).size).toBe(keys.length)
    expect(keys).toEqual(['s/Drums', 's/Drums/Deep', '-1', '-2', '-3', 's/Field', '-4', '-5'])
  })

  it('does not sort recordings into folders, whatever their names hold', () => {
    const [recordings] = localTree([memos('Recordings', [sound(-1, '2026/Take.m4a')])], new Set())
    expect(drawn(recordings.rows)).toEqual(['2026/Take.m4a'])
  })

  it('names the voice memos folder for what it is for, and an added folder by its own name', () => {
    expect(folderLabel(MEMOS)).toBe('Voice memos')
    expect(folderLabel(memos(null))).toBe('Voice memos')
    expect(folderLabel(SOUNDS)).toBe('Sounds')
  })
})

describe('what a folder says under its head', () => {
  it('says nothing of a folder that is read and listed in whole', () => {
    expect(folderLine(added('s', 'Sounds', [sound(-1, 'a.wav')]))).toBeNull()
    expect(folderLine(memos('Recordings', [sound(-1, 'a.m4a')]))).toBeNull()
  })

  it('gives the reason in red when the folder cannot be read, before anything else', () => {
    expect(folderLine(added('s', 'Sounds', [], { error: 'The folder is not there now.', asks: true }))).toEqual({ text: 'The folder is not there now.', alarm: true })
  })

  it('says what to do where there is something to do, and what is going on where there is not', () => {
    expect(folderLine(memos(null))!.text).toContain('Choose the folder your voice memos are recorded into')
    expect(folderLine(memos(null, [], { reading: true }))!.text).toBe('Asking the app…')
    expect(folderLine(added('s', 'Sounds', [], { asks: true }))!.text).toBe('The browser asks before it reads this folder again. Press Allow.')
    expect(folderLine(added('s', 'Sounds', [], { reading: true }))!.text).toBe('Reading…')
    expect(folderLine(added('s', 'Sounds', []))!.text).toBe('No audio files in it.')
    expect(folderLine(memos('Recordings'))!.text).toBe('No recordings in it yet.')
    expect(folderLine(added('s', 'Sounds', [sound(-1, 'a.wav')], { more: 7 }))!.text).toBe('It holds 7 more than are listed.')
    // A folder read again keeps its rows while it is: nothing is said over them.
    expect(folderLine(added('s', 'Sounds', [sound(-1, 'a.wav')], { reading: true }))).toBeNull()
  })

  it('never says in red what is not a fault', () => {
    for (const folder of [memos(null), added('s', 'Sounds', [], { asks: true }), added('s', 'Sounds', []), added('s', 'Sounds', [sound(-1, 'a.wav')], { more: 7 })]) {
      expect(folderLine(folder)!.alarm).toBe(false)
    }
  })
})

describe('what the info view says of the folders', () => {
  const texts = [
    ...(['app', 'directory-picker', 'file-input'] as const).flatMap((way) => [true, false].flatMap((kept) => [addFolderInfo(way, kept), localTabInfo(way, kept, true), localTabInfo(way, kept, false), folderInfo(added('s', 'Sounds', []), way, kept), folderInfo(added('s', 'Sounds', [], { again: true }), way, kept)])),
    folderInfo(memos(null), 'app', true),
    folderInfo(memos('A folder with quite a long name of its own'), 'app', true),
  ]

  it('keeps every text within its box', () => {
    for (const text of texts) expect(text.length, text).toBeLessThanOrEqual(300)
  })

  it('says where a folder stays listed and where it does not', () => {
    expect(addFolderInfo('app', true)).toContain('The app keeps it listed and watches it.')
    expect(addFolderInfo('directory-picker', true)).toContain('This browser keeps it listed, and may ask you to allow it again on a later visit.')
    expect(addFolderInfo('directory-picker', false)).toContain('It is listed until the page closes')
    expect(addFolderInfo('file-input', false)).toContain('They are listed until the page closes')
    expect(localTabInfo('app', true, true)).toContain('The voice memos folder is always first')
    expect(localTabInfo('file-input', false, false)).not.toContain('voice memos')
  })

  it('says a folder is kept only where the browser was handed the folder, not just its files', () => {
    expect(folderInfo(added('s', 'Sounds', [], { again: true }), 'directory-picker', true)).toContain('This browser keeps it listed')
    // The picker never appeared and a file input stood in: its files are listed until the page closes.
    expect(folderInfo(added('s', 'Sounds', []), 'directory-picker', true)).toContain('It is listed until the page closes.')
    expect(folderInfo(added('s', 'Sounds', [], { again: true }), 'directory-picker', false)).toContain('It is listed until the page closes.')
    expect(folderInfo(added('s', 'Sounds', []), 'app', true)).toContain('The app keeps it listed and watches it for new files.')
  })

  it('says of an added folder that taking it off the list deletes no file', () => {
    for (const way of ['app', 'directory-picker', 'file-input'] as const) expect(folderInfo(added('s', 'Sounds', []), way, way !== 'file-input')).toContain('no file is deleted')
  })
})

describe('two lists of folders', () => {
  const one = new Map([['a', [sound(-1, 'a.wav')]], ['b', [sound(-2, 'b.wav'), sound(-3, 'c.wav')]]])

  it('are the same when every folder holds the same sounds at the same addresses, in the same order', () => {
    expect(sameFolderSamples(one, new Map([['a', [sound(-1, 'a.wav')]], ['b', [sound(-2, 'b.wav'), sound(-3, 'c.wav')]]]))).toBe(true)
    expect(sameFolderSamples(new Map(), new Map())).toBe(true)
  })

  it('differ by a folder more or fewer, another order, or a sound that is another', () => {
    expect(sameFolderSamples(one, new Map([['a', [sound(-1, 'a.wav')]]]))).toBe(false)
    expect(sameFolderSamples(one, new Map([['b', [sound(-2, 'b.wav'), sound(-3, 'c.wav')]], ['a', [sound(-1, 'a.wav')]]]))).toBe(false)
    expect(sameFolderSamples(one, new Map([['a', [sound(-1, 'a.wav')]], ['b', [sound(-3, 'c.wav'), sound(-2, 'b.wav')]]]))).toBe(false)
    expect(sameFolderSamples(one, new Map([['a', [sound(-9, 'a.wav')]], ['b', [sound(-2, 'b.wav'), sound(-3, 'c.wav')]]]))).toBe(false)
    expect(sameFolderSamples(one, new Map([['a', [{ ...sound(-1, 'a.wav'), url: 'blob:other' }]], ['b', [sound(-2, 'b.wav'), sound(-3, 'c.wav')]]]))).toBe(false)
    expect(sameFolderSamples(one, new Map([['a', [sound(-1, 'a.wav')]], ['c', [sound(-2, 'b.wav'), sound(-3, 'c.wav')]]]))).toBe(false)
  })
})

describe('the folds of the tree, kept in the browser', () => {
  it('are none until one is kept, and come back as they were kept', () => {
    expect(storedFolds().size).toBe(0)
    keepFolds(new Set(['memos', 's/Drums']))
    expect([...storedFolds()]).toEqual(['memos', 's/Drums'])
    keepFolds(new Set())
    expect(window.localStorage.getItem(LOCAL_FOLDS_STORAGE_KEY)).toBeNull()
  })

  it('start as the tree is drawn when what is kept is not a list of keys', () => {
    window.localStorage.setItem(LOCAL_FOLDS_STORAGE_KEY, '{"not":"a list"}')
    expect(storedFolds().size).toBe(0)
    window.localStorage.setItem(LOCAL_FOLDS_STORAGE_KEY, 'not json')
    expect(storedFolds().size).toBe(0)
    window.localStorage.setItem(LOCAL_FOLDS_STORAGE_KEY, JSON.stringify(['s/Drums', 4, null, 'memos']))
    expect([...storedFolds()]).toEqual(['s/Drums', 'memos'])
  })

  it('keeps the last four hundred, so a tree walked in whole does not fill the storage', () => {
    keepFolds(new Set(Array.from({ length: 450 }, (_, index) => `s/${index}`)))
    const kept = [...storedFolds()]
    expect(kept).toHaveLength(400)
    expect(kept[0]).toBe('s/50')
    expect(kept.at(-1)).toBe('s/449')
  })
})

describe('finding the shell’s added folders', () => {
  const whole = { status: async () => null, add: async () => null, remove: async () => null, look: async () => null, onChange: () => () => {} }
  const desktop = (localFolders: unknown) => {
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = { localFolders }
  }

  it('finds none in a browser, and none in a desktop app from before it kept folders', () => {
    expect(findDesktopLocalFolders()).toBeNull()
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = { watchedFolder: {} }
    expect(findDesktopLocalFolders()).toBeNull()
  })

  it('finds the one the preload script exposes, and takes nothing that is short of a part', () => {
    desktop(whole)
    expect(findDesktopLocalFolders()).toBe(whole)
    for (const part of Object.keys(whole)) {
      desktop({ ...whole, [part]: undefined })
      expect(findDesktopLocalFolders(), part).toBeNull()
    }
  })
})
