import { IDBFactory } from 'fake-indexeddb'
import { describe, expect, it } from 'vitest'

import { FOLDER_DATABASE, IndexedDbFolderStore, MemoryFolderStore, openFolderStore, type FolderStore, type KeptFolder } from './folder-store'

// A handle is the browser's own object, which its storage can hold; a plain object stands in for one here.
const handle = (name: string) => ({ kind: 'directory', name }) as unknown as FileSystemDirectoryHandle
const kept = (id: string, name: string, addedAt: number): KeptFolder => ({ id, name, handle: handle(name), addedAt })

const stores: [string, () => Promise<FolderStore>][] = [
  ['in the browser’s storage', () => IndexedDbFolderStore.open(new IDBFactory())],
  ['in memory', async () => new MemoryFolderStore()],
]

describe.each(stores)('the folders kept %s', (_where, open) => {
  it('holds none until one is put', async () => {
    expect(await (await open()).list()).toEqual([])
  })

  it('lists them the first added first, whatever order they were put in', async () => {
    const store = await open()
    await store.put(kept('c', 'Field', 30))
    await store.put(kept('a', 'Drums', 10))
    await store.put(kept('b', 'Pads', 20))
    expect((await store.list()).map((folder) => folder.name)).toEqual(['Drums', 'Pads', 'Field'])
  })

  it('keeps one folder under an id: put again, it is the same folder with what it was put with last', async () => {
    const store = await open()
    await store.put(kept('a', 'Drums', 10))
    await store.put(kept('a', 'Drums, renamed', 10))
    expect(await store.list()).toEqual([kept('a', 'Drums, renamed', 10)])
  })

  it('forgets the one deleted and leaves the rest, and is fine with one that is not there', async () => {
    const store = await open()
    await store.put(kept('a', 'Drums', 10))
    await store.put(kept('b', 'Pads', 20))
    await store.delete('a')
    await store.delete('nowhere')
    expect((await store.list()).map((folder) => folder.id)).toEqual(['b'])
  })
})

describe('the browser’s folder store', () => {
  it('has the folders again when the page is opened again', async () => {
    const factory = new IDBFactory()
    const first = await openFolderStore(factory)
    expect(first.persistent).toBe(true)
    await first.put(kept('a', 'Drums', 10))
    const again = await openFolderStore(factory)
    expect((await again.list()).map((folder) => folder.name)).toEqual(['Drums'])
    expect((await factory.databases()).map((database) => database.name)).toEqual([FOLDER_DATABASE])
  })

  it('is one that lasts as long as the page where the browser has no storage to give, or refuses it', async () => {
    const none = await openFolderStore(null)
    expect(none.persistent).toBe(false)
    await none.put(kept('a', 'Drums', 10))
    expect(await none.list()).toHaveLength(1)

    const refusing = {
      open: () => {
        throw new DOMException('storage is blocked', 'SecurityError')
      },
    } as unknown as IDBFactory
    expect((await openFolderStore(refusing)).persistent).toBe(false)
  })
})
