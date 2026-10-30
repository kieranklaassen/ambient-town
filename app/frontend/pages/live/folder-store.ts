// Where a browser keeps the folders added under Local, so they are listed
// again on the next visit: its IndexedDB, which can hold the handle the
// folder picker gave. A handle is the browser's own word for a folder the
// person picked; it says nothing of where the folder is, and on a later
// visit the browser asks the person again before the page may read it.
//
// A browser that refuses storage (a sandboxed frame, private browsing in
// some) gets a store that lasts as long as the page does. The desktop app
// keeps its folders in its shell and has no use for this.

export const FOLDER_DATABASE = 'ambient-live-folders'
export const FOLDER_DATABASE_VERSION = 1
const FOLDERS = 'folders'

/** A folder as it is kept between visits. */
export interface KeptFolder {
  id: string
  name: string
  handle: FileSystemDirectoryHandle
  /** Milliseconds since the epoch: folders are listed in the order they were added. */
  addedAt: number
}

export interface FolderStore {
  /** False when folders are only kept until the page closes. */
  readonly persistent: boolean
  /** Every folder, the first added first. */
  list(): Promise<KeptFolder[]>
  put(folder: KeptFolder): Promise<void>
  delete(id: string): Promise<void>
}

function firstAddedFirst(folders: KeptFolder[]): KeptFolder[] {
  return folders.sort((a, b) => a.addedAt - b.addedAt || (a.id < b.id ? -1 : 1))
}

/** Folders held in memory: what a browser without storage gets, and what tests use. */
export class MemoryFolderStore implements FolderStore {
  readonly persistent: boolean
  private readonly folders = new Map<string, KeptFolder>()

  constructor(persistent = false) {
    this.persistent = persistent
  }

  async list(): Promise<KeptFolder[]> {
    return firstAddedFirst([...this.folders.values()])
  }

  async put(folder: KeptFolder): Promise<void> {
    this.folders.set(folder.id, folder)
  }

  async delete(id: string): Promise<void> {
    this.folders.delete(id)
  }
}

function settled<T>(request: IDBRequest<T>): Promise<T> {
  return new Promise((resolve, reject) => {
    request.onsuccess = () => resolve(request.result)
    request.onerror = () => reject(request.error ?? new Error('The folder store refused a request'))
  })
}

function finished(transaction: IDBTransaction): Promise<void> {
  return new Promise((resolve, reject) => {
    transaction.oncomplete = () => resolve()
    transaction.onabort = () => reject(transaction.error ?? new Error('The folder store dropped a change'))
    transaction.onerror = () => reject(transaction.error ?? new Error('The folder store dropped a change'))
  })
}

/** Folders in the browser's IndexedDB. */
export class IndexedDbFolderStore implements FolderStore {
  readonly persistent = true
  private readonly database: IDBDatabase

  constructor(database: IDBDatabase) {
    this.database = database
  }

  static async open(factory: IDBFactory): Promise<IndexedDbFolderStore> {
    const request = factory.open(FOLDER_DATABASE, FOLDER_DATABASE_VERSION)
    request.onupgradeneeded = () => {
      const database = request.result
      if (!database.objectStoreNames.contains(FOLDERS)) database.createObjectStore(FOLDERS, { keyPath: 'id' })
    }
    return new IndexedDbFolderStore(await settled(request))
  }

  async list(): Promise<KeptFolder[]> {
    const store = this.database.transaction(FOLDERS, 'readonly').objectStore(FOLDERS)
    return firstAddedFirst((await settled(store.getAll())) as KeptFolder[])
  }

  async put(folder: KeptFolder): Promise<void> {
    const transaction = this.database.transaction(FOLDERS, 'readwrite')
    transaction.objectStore(FOLDERS).put(folder)
    await finished(transaction)
  }

  async delete(id: string): Promise<void> {
    const transaction = this.database.transaction(FOLDERS, 'readwrite')
    transaction.objectStore(FOLDERS).delete(id)
    await finished(transaction)
  }
}

function browserDatabases(): IDBFactory | null {
  try {
    return typeof indexedDB === 'undefined' ? null : indexedDB
  } catch {
    // Reading the global can throw where storage is blocked outright.
    return null
  }
}

/** The browser's folder store, or one in memory when it has none to give. */
export async function openFolderStore(factory: IDBFactory | null = browserDatabases()): Promise<FolderStore> {
  if (!factory) return new MemoryFolderStore()
  try {
    return await IndexedDbFolderStore.open(factory)
  } catch {
    return new MemoryFolderStore()
  }
}
