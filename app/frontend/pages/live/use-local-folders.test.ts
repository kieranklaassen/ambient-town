// @vitest-environment jsdom

import { act, cleanup, renderHook, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { MemoryFolderStore, type FolderStore } from './folder-store'
import type { DesktopLocalFolders, ShellFolder, ShellFolders } from './local-folders'
import { useLocalFolders } from './use-local-folders'

// jsdom has no addresses for a file: each made here is counted, and each let go is noted.
let made = 0
const revoked: string[] = []
beforeEach(() => {
  made = 0
  revoked.length = 0
  URL.createObjectURL = vi.fn(() => `blob:${++made}`)
  URL.revokeObjectURL = vi.fn((url: string) => void revoked.push(url))
})
afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

/** An answer the test gives when it chooses to. */
function later<T>() {
  let resolve!: (value: T) => void
  const promise = new Promise<T>((yes) => {
    resolve = yes
  })
  return { promise, resolve }
}

describe('the folders added in the desktop app', () => {
  const shellFolder = (id: string, name: string, files: string[] = []): ShellFolder => ({
    id,
    name,
    path: `/Users/someone/${name}`,
    files: files.map((file, index) => ({ key: `${id}${index}`.padEnd(32, '0'), name: file, former: [], size: 100, modified: 5 })),
    error: null,
    more: 0,
  })

  /** A shell whose answers the test gives, and which tells of a change when the test says so. */
  function shell(first: ShellFolders | null = { folders: [] }) {
    let listener: ((status: ShellFolders) => void) | null = null
    const stop = vi.fn(() => {
      listener = null
    })
    const folders = {
      status: vi.fn<DesktopLocalFolders['status']>(async () => first),
      add: vi.fn<DesktopLocalFolders['add']>(async () => null),
      remove: vi.fn<DesktopLocalFolders['remove']>(async () => ({ folders: [] })),
      look: vi.fn<DesktopLocalFolders['look']>(async () => first),
      onChange: vi.fn((next: (status: ShellFolders) => void) => {
        listener = next
        return stop
      }),
    }
    return { folders, stop, tell: (status: ShellFolders) => act(() => listener?.(status)) }
  }
  const mount = (shellOf: ReturnType<typeof shell>) => renderHook(() => useLocalFolders({ shell: () => shellOf.folders }))

  it('lists what the shell says it has, each file by its name and fetched from the shell', async () => {
    const app = shell({ folders: [shellFolder('aa', 'Drums', ['Kick.wav', 'Deep/Sub.aif'])] })
    const { result } = mount(app)
    expect(result.current).toMatchObject({ way: 'app', kept: true, folders: [], busy: false, note: null })
    await waitFor(() => expect(result.current.folders).toHaveLength(1))
    const [drums] = result.current.folders
    // The shell watches it: the page has nothing to read again.
    expect(drums).toMatchObject({ id: 'aa', name: 'Drums', path: '/Users/someone/Drums', asks: false, reading: false, again: false })
    expect(drums.files.map((file) => [file.name, file.byName, file.url.startsWith('/watched-folder/')])).toEqual([['Kick.wav', true, true], ['Deep/Sub.aif', true, true]])
  })

  it('hears of every change, and stops listening when the page goes', async () => {
    const app = shell()
    const { result, unmount } = mount(app)
    await waitFor(() => expect(app.folders.status).toHaveBeenCalled())
    app.tell({ folders: [shellFolder('aa', 'Drums'), shellFolder('bb', 'Field')] })
    expect(result.current.folders.map((folder) => folder.name)).toEqual(['Drums', 'Field'])
    unmount()
    expect(app.stop).toHaveBeenCalledTimes(1)
  })

  it('does not put an older answer over what the shell said since', async () => {
    const first = later<ShellFolders | null>()
    const app = shell()
    app.folders.status.mockReturnValue(first.promise)
    const { result } = mount(app)
    app.tell({ folders: [shellFolder('aa', 'Drums')] })
    await act(async () => first.resolve({ folders: [] }))
    expect(result.current.folders.map((folder) => folder.name)).toEqual(['Drums'])
  })

  it('adds through the shell’s panel: busy while it is up, the folder listed once it answers', async () => {
    const picked = later<ShellFolders | null>()
    const app = shell()
    app.folders.add.mockReturnValue(picked.promise)
    const { result } = mount(app)
    let adding!: Promise<'input' | void>
    act(() => {
      adding = result.current.add()
    })
    await waitFor(() => expect(result.current.busy).toBe(true))
    await act(async () => {
      picked.resolve({ folders: [shellFolder('aa', 'Drums')], added: 'aa' })
      expect(await adding).toBeUndefined()
    })
    expect(result.current.busy).toBe(false)
    expect(result.current.folders.map((folder) => folder.name)).toEqual(['Drums'])
    expect(result.current.note).toBeNull()
  })

  it('leaves everything as it was when the panel is closed, and says why when no more are kept', async () => {
    const app = shell({ folders: [shellFolder('aa', 'Drums')] })
    const { result } = mount(app)
    await waitFor(() => expect(result.current.folders).toHaveLength(1))
    await act(async () => void (await result.current.add()))
    expect(result.current.folders).toHaveLength(1)
    expect(result.current.note).toBeNull()

    app.folders.add.mockResolvedValue({ folders: [shellFolder('aa', 'Drums')], error: '32 folders are listed, which is as many as are kept.' })
    await act(async () => void (await result.current.add()))
    expect(result.current.note).toBe('32 folders are listed, which is as many as are kept.')
    // The next press starts with nothing said.
    app.folders.add.mockResolvedValue(null)
    await act(async () => void (await result.current.add()))
    expect(result.current.note).toBeNull()
  })

  it('says the app did not answer when it did not, and is ready for the next press', async () => {
    const app = shell()
    app.folders.add.mockRejectedValue(new Error('no handler'))
    const { result } = mount(app)
    await act(async () => void (await result.current.add()))
    expect(result.current.note).toBe('The app did not answer. Try again.')
    expect(result.current.busy).toBe(false)
  })

  it('takes a folder off the list, reads one again, and takes them all off, through the shell', async () => {
    const app = shell({ folders: [shellFolder('aa', 'Drums'), shellFolder('bb', 'Field')] })
    app.folders.remove.mockImplementation(async (id) => ({ folders: id === 'aa' ? [shellFolder('bb', 'Field')] : [] }))
    const { result } = mount(app)
    await waitFor(() => expect(result.current.folders).toHaveLength(2))
    await act(() => result.current.look('bb'))
    await act(() => result.current.look())
    expect(app.folders.look.mock.calls).toEqual([['bb'], [undefined]])
    await act(() => result.current.remove('aa'))
    expect(result.current.folders.map((folder) => folder.name)).toEqual(['Field'])
    await act(() => result.current.removeAll())
    expect(app.folders.remove.mock.calls).toEqual([['aa'], ['bb']])
    expect(result.current.folders).toEqual([])
    // The shell reads the folders itself: the page makes no address for a file and asks the browser nothing.
    expect(URL.createObjectURL).not.toHaveBeenCalled()
  })
})

interface FakeFile {
  name: string
  modified?: number
  bytes?: number
}

/** A folder as the browser's picker hands it over: what is in it can change, and so can what the browser allows. */
function directory(name: string, entries: (FakeFile | ReturnType<typeof directory>)[] = [], permission: PermissionState = 'granted') {
  const folder = {
    kind: 'directory' as const,
    name,
    entries,
    permission,
    /** What a press on Allow is answered with. */
    onAsked: 'granted' as PermissionState,
    gone: false,
    values: async function* () {
      if (folder.gone) throw new DOMException('gone', 'NotFoundError')
      if (folder.permission !== 'granted') throw new DOMException('not allowed', 'NotAllowedError')
      for (const entry of folder.entries) {
        if ('kind' in entry) yield entry
        else yield { kind: 'file' as const, name: entry.name, getFile: async () => new File([new Uint8Array(entry.bytes ?? 4)], entry.name, { type: 'audio/wav', lastModified: entry.modified ?? 1 }) }
      }
    },
    queryPermission: vi.fn(async () => folder.permission),
    requestPermission: vi.fn(async () => {
      folder.permission = folder.onAsked
      return folder.permission
    }),
    isSameEntry: vi.fn(async (other: unknown) => other === folder),
  }
  return folder
}
const asHandle = (folder: ReturnType<typeof directory>) => folder as unknown as FileSystemDirectoryHandle

describe('the folders added in a browser with a folder picker', () => {
  function mount(store: FolderStore = new MemoryFolderStore(true)) {
    const pick = vi.fn<() => Promise<FileSystemDirectoryHandle>>()
    const hook = renderHook(() => useLocalFolders({ shell: () => null, mode: () => 'directory-picker', store: async () => store, pick }))
    return { ...hook, pick, store }
  }
  const names = (result: { current: ReturnType<typeof useLocalFolders> }) => result.current.folders.map((folder) => [folder.name, folder.files.map((file) => file.name)])

  it('adds the folder picked, with the audio files in it and in its folders, each under its place beneath it', async () => {
    const { result, pick, store } = mount()
    await waitFor(() => expect(result.current.kept).toBe(true))
    pick.mockResolvedValue(asHandle(directory('Sounds', [{ name: 'Pad.wav' }, { name: 'notes.txt' }, directory('Drums', [{ name: 'Kick.wav' }])])))
    await act(async () => expect(await result.current.add()).toBeUndefined())
    expect(result.current).toMatchObject({ way: 'directory-picker', busy: false, note: null })
    expect(names(result)).toEqual([['Sounds', ['Pad.wav', 'Drums/Kick.wav']]])
    const [sounds] = result.current.folders
    // The page reads it itself, and can again when asked.
    expect(sounds).toMatchObject({ path: null, error: null, asks: false, reading: false, again: true })
    expect(sounds.files.every((file) => file.byName && file.url.startsWith('blob:') && file.key.startsWith(`${sounds.id}/`))).toBe(true)
    // Each says which folder it is in: what a piece keeps of a sound painted with it, beside its name.
    expect(sounds.files.map((file) => file.folder)).toEqual(['Sounds', 'Sounds'])
    // Kept for the next visit, under the same id.
    expect((await store.list()).map((kept) => [kept.id, kept.name])).toEqual([[sounds.id, 'Sounds']])
  })

  it('adds a second folder under the first, and never lists one twice', async () => {
    const { result, pick, store } = mount()
    const sounds = directory('Sounds', [{ name: 'Pad.wav' }])
    pick.mockResolvedValueOnce(asHandle(sounds)).mockResolvedValueOnce(asHandle(directory('Field', [{ name: 'Creek.wav' }])))
    await act(() => result.current.add().then(() => {}))
    await act(() => result.current.add().then(() => {}))
    expect(names(result)).toEqual([['Sounds', ['Pad.wav']], ['Field', ['Creek.wav']]])

    // The first picked again: it is read again where it stands, with what it holds by now.
    sounds.entries.push({ name: 'Bell.wav' })
    pick.mockResolvedValueOnce(asHandle(sounds))
    await act(() => result.current.add().then(() => {}))
    expect(names(result)).toEqual([['Sounds', ['Pad.wav', 'Bell.wav']], ['Field', ['Creek.wav']]])
    expect(await store.list()).toHaveLength(2)
  })

  it('lists the folders kept from an earlier visit, in the order they were added, and reads the ones the browser still allows', async () => {
    const store = new MemoryFolderStore(true)
    await store.put({ id: 'second', name: 'Field', handle: asHandle(directory('Field', [{ name: 'Creek.wav' }])), addedAt: 20 })
    await store.put({ id: 'first', name: 'Sounds', handle: asHandle(directory('Sounds', [{ name: 'Pad.wav' }])), addedAt: 10 })
    const { result } = mount(store)
    await waitFor(() => expect(names(result)).toEqual([['Sounds', ['Pad.wav']], ['Field', ['Creek.wav']]]))
    expect(result.current.folders.map((folder) => folder.id)).toEqual(['first', 'second'])
    expect(result.current.kept).toBe(true)
  })

  it('waits for the person where the browser asks again, and reads the folder once they allow it', async () => {
    const store = new MemoryFolderStore(true)
    const sounds = directory('Sounds', [{ name: 'Pad.wav' }], 'prompt')
    await store.put({ id: 'first', name: 'Sounds', handle: asHandle(sounds), addedAt: 10 })
    const { result } = mount(store)
    await waitFor(() => expect(result.current.folders[0]?.asks).toBe(true))
    expect(result.current.folders[0]).toMatchObject({ files: [], reading: false })
    // The browser is asked only from a press: listing the folder asked it nothing.
    expect(sounds.requestPermission).not.toHaveBeenCalled()
    // Reading again by itself does not ask either, and reads nothing.
    await act(() => result.current.look())
    expect(sounds.requestPermission).not.toHaveBeenCalled()

    await act(() => result.current.allow('first'))
    expect(sounds.requestPermission).toHaveBeenCalledWith({ mode: 'read' })
    expect(result.current.folders[0]).toMatchObject({ asks: false, reading: false })
    expect(names(result)).toEqual([['Sounds', ['Pad.wav']]])
  })

  it('says so when the person does not allow it, and leaves the folder to be pressed again', async () => {
    const store = new MemoryFolderStore(true)
    const sounds = directory('Sounds', [{ name: 'Pad.wav' }], 'prompt')
    sounds.onAsked = 'denied'
    await store.put({ id: 'first', name: 'Sounds', handle: asHandle(sounds), addedAt: 10 })
    const { result } = mount(store)
    await waitFor(() => expect(result.current.folders[0]?.asks).toBe(true))
    await act(() => result.current.allow('first'))
    expect(result.current.note).toBe('The browser did not allow Sounds to be read.')
    expect(result.current.folders[0]).toMatchObject({ asks: true, files: [] })
    expect(await store.list()).toHaveLength(1)
  })

  it('reads a folder again: a file that is new is listed, one left as it was keeps its address, one written again gets another', async () => {
    const { result, pick } = mount()
    const sounds = directory('Sounds', [{ name: 'Pad.wav', modified: 1 }, { name: 'Bell.wav', modified: 1 }])
    pick.mockResolvedValue(asHandle(sounds))
    await act(() => result.current.add().then(() => {}))
    const before = new Map(result.current.folders[0].files.map((file) => [file.name, file.url]))

    sounds.entries = [{ name: 'Pad.wav', modified: 1 }, { name: 'Bell.wav', modified: 2 }, { name: 'New.wav' }]
    await act(() => result.current.look(result.current.folders[0].id))
    const after = new Map(result.current.folders[0].files.map((file) => [file.name, file.url]))
    expect([...after.keys()]).toEqual(['Pad.wav', 'Bell.wav', 'New.wav'])
    expect(after.get('Pad.wav')).toBe(before.get('Pad.wav'))
    expect(after.get('Bell.wav')).not.toBe(before.get('Bell.wav'))
    expect(revoked).toEqual([before.get('Bell.wav')])

    // A file that went has no address any more.
    sounds.entries = [{ name: 'New.wav' }]
    await act(() => result.current.look())
    expect(names(result)).toEqual([['Sounds', ['New.wav']]])
    expect(revoked).toEqual(expect.arrayContaining([after.get('Pad.wav'), after.get('Bell.wav')]))
  })

  it('says a folder is not there when it has gone, lists nothing of it, and keeps it for when it is back', async () => {
    const { result, pick, store } = mount()
    const card = directory('Card', [{ name: 'Take.wav' }])
    pick.mockResolvedValue(asHandle(card))
    await act(() => result.current.add().then(() => {}))
    card.gone = true
    await act(() => result.current.look())
    expect(result.current.folders[0]).toMatchObject({ files: [], error: 'The folder is not there now. Its files are listed again when it is back and read again.', reading: false })
    expect(await store.list()).toHaveLength(1)
    card.gone = false
    await act(() => result.current.look())
    expect(result.current.folders[0]).toMatchObject({ error: null })
    expect(names(result)).toEqual([['Card', ['Take.wav']]])
  })

  it('asks again where the browser took its leave back between two readings', async () => {
    const { result, pick } = mount()
    const sounds = directory('Sounds', [{ name: 'Pad.wav' }])
    pick.mockResolvedValue(asHandle(sounds))
    await act(() => result.current.add().then(() => {}))
    sounds.permission = 'prompt'
    await act(() => result.current.look())
    // What was listed stays listed until the folder is read again.
    expect(result.current.folders[0]).toMatchObject({ asks: true, reading: false })
    expect(names(result)).toEqual([['Sounds', ['Pad.wav']]])
  })

  it('takes a folder off the list: its files have no address any more, and it is not there on the next visit', async () => {
    const { result, pick, store } = mount()
    pick.mockResolvedValueOnce(asHandle(directory('Sounds', [{ name: 'Pad.wav' }]))).mockResolvedValueOnce(asHandle(directory('Field', [{ name: 'Creek.wav' }])))
    await act(() => result.current.add().then(() => {}))
    await act(() => result.current.add().then(() => {}))
    const [sounds, field] = result.current.folders
    await act(() => result.current.remove(sounds.id))
    expect(names(result)).toEqual([['Field', ['Creek.wav']]])
    expect(revoked).toEqual([sounds.files[0].url])
    expect((await store.list()).map((kept) => kept.id)).toEqual([field.id])
    await act(() => result.current.removeAll())
    expect(result.current.folders).toEqual([])
    expect(await store.list()).toEqual([])
  })

  it('leaves the file input when the picker never appeared, and nothing when the person closed it', async () => {
    const { result, pick } = mount()
    let now = 1000
    vi.spyOn(performance, 'now').mockImplementation(() => now)
    // Aborted at once: a frame, or a browser that refuses the picker.
    pick.mockRejectedValueOnce(new DOMException('aborted', 'AbortError'))
    await act(async () => expect(await result.current.add()).toBe('input'))
    // Aborted after a while: the person looked and closed it.
    pick.mockImplementationOnce(async () => {
      now += 3000
      throw new DOMException('aborted', 'AbortError')
    })
    await act(async () => expect(await result.current.add()).toBeUndefined())
    pick.mockRejectedValueOnce(new DOMException('no', 'SecurityError'))
    await act(async () => expect(await result.current.add()).toBe('input'))
    expect(result.current).toMatchObject({ folders: [], busy: false, note: null })
  })

  it('says what went wrong when the picker fails some other way', async () => {
    const { result, pick } = mount()
    pick.mockRejectedValueOnce(new Error('The picker broke.'))
    await act(async () => void (await result.current.add()))
    expect(result.current).toMatchObject({ note: 'The picker broke.', busy: false, folders: [] })
  })

  it('lists a folder until the page closes where the browser gives the page no storage, and says it is not kept', async () => {
    const { result, pick } = mount(new MemoryFolderStore())
    pick.mockResolvedValue(asHandle(directory('Sounds', [{ name: 'Pad.wav' }])))
    await act(() => result.current.add().then(() => {}))
    expect(names(result)).toEqual([['Sounds', ['Pad.wav']]])
    expect(result.current.kept).toBe(false)
  })

  it('says so when the browser will not keep a folder, and no longer says that it keeps them', async () => {
    const store = new MemoryFolderStore(true)
    store.put = async () => {
      throw new Error('The folder store refused a request')
    }
    const { result, pick } = mount(store)
    await waitFor(() => expect(result.current.kept).toBe(true))
    pick.mockResolvedValue(asHandle(directory('Sounds', [{ name: 'Pad.wav' }])))
    await act(() => result.current.add().then(() => {}))
    // Listed all the same, and read.
    expect(names(result)).toEqual([['Sounds', ['Pad.wav']]])
    expect(result.current).toMatchObject({ kept: false, busy: false, note: 'This browser would not keep Sounds: it is listed until the page closes.' })
  })

  it('keeps what a reading found when another folder is taken off the list in the same moment', async () => {
    const { result, pick } = mount()
    const sounds = directory('Sounds', [{ name: 'Pad.wav' }])
    pick.mockResolvedValueOnce(asHandle(sounds)).mockResolvedValueOnce(asHandle(directory('Field', [{ name: 'Creek.wav' }])))
    await act(() => result.current.add().then(() => {}))
    await act(() => result.current.add().then(() => {}))
    const [first, second] = result.current.folders.map((folder) => folder.id)

    // The reading ends and the other folder goes before the page has drawn either.
    sounds.entries.push({ name: 'Bell.wav' })
    await act(async () => {
      const reading = result.current.look(first)
      const removing = reading.then(() => result.current.remove(second))
      await Promise.all([reading, removing])
    })
    expect(names(result)).toEqual([['Sounds', ['Pad.wav', 'Bell.wav']]])
    expect(result.current.folders[0].reading).toBe(false)
  })

  it('lets every address go when the page goes', async () => {
    const { result, pick, unmount } = mount()
    pick.mockResolvedValue(asHandle(directory('Sounds', [{ name: 'Pad.wav' }, { name: 'Bell.wav' }])))
    await act(() => result.current.add().then(() => {}))
    const urls = result.current.folders[0].files.map((file) => file.url)
    unmount()
    expect(revoked.sort()).toEqual(urls.sort())
  })
})

describe('the folders added in a browser that hands over files and no folder', () => {
  const mount = () => renderHook(() => useLocalFolders({ shell: () => null, mode: () => 'file-input', store: async () => { throw new Error('no store is opened here') } }))
  /** A file as a folder input hands it over: under its place, the folder's own name first. */
  const picked = (path: string, type = 'audio/wav') => {
    const file = new File([new Uint8Array(4)], path.slice(path.lastIndexOf('/') + 1), { type, lastModified: 1 })
    Object.defineProperty(file, 'webkitRelativePath', { value: path.includes('/') ? path : '' })
    return file
  }

  it('answers that the file input is the way, and keeps nothing', async () => {
    const { result } = mount()
    expect(result.current).toMatchObject({ way: 'file-input', kept: false, folders: [] })
    await act(async () => expect(await result.current.add()).toBe('input'))
  })

  it('lists a folder’s files under the folder, each by its place beneath it, and remembers the bare name a piece may know it by', () => {
    const { result } = mount()
    act(() => result.current.addFiles([picked('Sounds/Drums/Kick.wav'), picked('Sounds/Pad.wav'), picked('Sounds/cover.jpg', 'image/jpeg')]))
    expect(result.current.folders).toHaveLength(1)
    const [sounds] = result.current.folders
    // The page was handed the files and not the folder: there is nothing to read again.
    expect(sounds).toMatchObject({ id: 'input:Sounds', name: 'Sounds', path: null, asks: false, reading: false, error: null, again: false })
    expect(sounds.files.map((file) => [file.name, file.former])).toEqual([['Drums/Kick.wav', ['Kick.wav']], ['Pad.wav', []]])
    expect(sounds.files.map((file) => file.folder)).toEqual(['Sounds', 'Sounds'])
  })

  it('adds another folder under the first, and lists a folder picked again as it is by now', () => {
    const { result } = mount()
    act(() => result.current.addFiles([picked('Sounds/Pad.wav'), picked('Sounds/Bell.wav')]))
    act(() => result.current.addFiles([picked('Field/Creek.wav')]))
    const first = result.current.folders[0].files.find((file) => file.name === 'Pad.wav')!.url
    act(() => result.current.addFiles([picked('Sounds/Pad.wav')]))
    expect(result.current.folders.map((folder) => [folder.name, folder.files.map((file) => file.name)])).toEqual([['Sounds', ['Pad.wav']], ['Field', ['Creek.wav']]])
    // The file that is still there is at the address it had: a stroke that plays it goes on playing.
    expect(result.current.folders[0].files[0].url).toBe(first)
    expect(revoked).toHaveLength(1)
  })

  it('lists another folder of a name that is listed beside the first, and neither in place of the other', async () => {
    const { result } = mount()
    // Two packs that each have a folder called Drums: nothing in the second is a file of the first.
    act(() => result.current.addFiles([picked('Drums/Kick.wav'), picked('Drums/Snare.wav')]))
    const other = new File([new Uint8Array(9)], 'Kick.wav', { type: 'audio/wav', lastModified: 2 })
    Object.defineProperty(other, 'webkitRelativePath', { value: 'Drums/Kick.wav' })
    act(() => result.current.addFiles([other, picked('Drums/Tom.wav')]))
    expect(result.current.folders.map((folder) => [folder.id, folder.name, folder.files.map((file) => file.name)])).toEqual([
      ['input:Drums', 'Drums', ['Kick.wav', 'Snare.wav']],
      ['input-2:Drums', 'Drums', ['Kick.wav', 'Tom.wav']],
    ])
    // Each file has an address of its own, and none was let go for the other folder.
    expect(new Set(result.current.folders.flatMap((folder) => folder.files.map((file) => file.url))).size).toBe(4)
    expect(revoked).toEqual([])

    // The second picked again is the second as it is by now; the first is as it was.
    act(() => result.current.addFiles([other]))
    expect(result.current.folders.map((folder) => [folder.id, folder.files.map((file) => file.name)])).toEqual([
      ['input:Drums', ['Kick.wav', 'Snare.wav']],
      ['input-2:Drums', ['Kick.wav']],
    ])

    // Taking the first off leaves the second its files and their addresses.
    const kept = result.current.folders[1].files.map((file) => file.url)
    await act(() => result.current.remove('input:Drums'))
    expect(result.current.folders.map((folder) => folder.id)).toEqual(['input-2:Drums'])
    expect(result.current.folders[0].files.map((file) => file.url)).toEqual(kept)
    expect(revoked.some((url) => kept.includes(url))).toBe(false)
  })

  it('gathers files picked one by one in a folder of their own, which grows with each pick', () => {
    const { result } = mount()
    act(() => result.current.addFiles([picked('rain.wav')]))
    act(() => result.current.addFiles([picked('hum.wav'), picked('rain.wav')]))
    expect(result.current.folders.map((folder) => [folder.id, folder.name, folder.files.map((file) => file.name)])).toEqual([['input:Local files', 'Local files', ['hum.wav', 'rain.wav']]])
    // They are in no folder, and say none: a sound painted with one is found again wherever a file of its name is listed.
    expect(result.current.folders[0].files.some((file) => 'folder' in file)).toBe(false)
    expect(revoked).toEqual([])
  })

  it('says so when nothing picked is audio, and lists nothing for it', () => {
    const { result } = mount()
    act(() => result.current.addFiles([picked('Sounds/cover.jpg', 'image/jpeg')]))
    expect(result.current).toMatchObject({ folders: [], note: 'No audio files found in that selection.' })
    act(() => result.current.addFiles([]))
    expect(result.current.note).toBe('No audio files found in that selection.')
    act(() => result.current.addFiles([picked('Sounds/Pad.wav')]))
    expect(result.current.note).toBeNull()
  })

  it('takes a folder off the list, and there is nothing to read again or to allow', async () => {
    const { result } = mount()
    act(() => result.current.addFiles([picked('Sounds/Pad.wav')]))
    const url = result.current.folders[0].files[0].url
    await act(() => result.current.look())
    await act(() => result.current.allow('input:Sounds'))
    expect(result.current.folders).toHaveLength(1)
    await act(() => result.current.remove('input:Sounds'))
    expect(result.current.folders).toEqual([])
    expect(revoked).toEqual([url])
  })
})
