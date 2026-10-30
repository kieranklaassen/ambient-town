import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { openFolderStore, type FolderStore } from './folder-store'
import { collectAudioFilesFromDirectory, directoryPickerAbortReason, isAudioFile, localFolderMode, type LocalFolderMode } from './local-folder'
import {
  findDesktopLocalFolders,
  shellFolder,
  type AddedFolder,
  type DesktopLocalFolders,
  type LocalFile,
  type LocalFoldersWay,
  type ShellFolders,
} from './local-folders'

/** The folders added under Local, and what is done with them. */
export interface LocalFolders {
  way: LocalFoldersWay
  /** A folder added here is listed again on the next visit. */
  kept: boolean
  /** In the order they were added. */
  folders: readonly AddedFolder[]
  /** A folder is being picked or added. */
  busy: boolean
  /** Why the last press added or allowed nothing, when it did not. */
  note: string | null
  /** Adds a folder the person picks. Answers `input` where a file input is the way to pick one here. */
  add: () => Promise<'input' | void>
  /** What a file input was handed: a folder's files, or files picked one by one. */
  addFiles: (files: readonly File[]) => void
  /** Takes a folder off the list. Nothing in it is touched. */
  remove: (id: string) => Promise<void>
  /** Takes every folder off the list. */
  removeAll: () => Promise<void>
  /** Asks the browser to let the page read a folder kept from an earlier visit. It asks only from a press. */
  allow: (id: string) => Promise<void>
  /** Reads a folder again now, or every one. */
  look: (id?: string) => Promise<void>
}

/** What the hook is given in place of the page's own surroundings, by a test. */
export interface LocalFoldersSurroundings {
  shell?: () => DesktopLocalFolders | null
  store?: () => Promise<FolderStore>
  mode?: () => LocalFolderMode
  pick?: () => Promise<FileSystemDirectoryHandle>
}

/** A folder the page reads itself: one the browser's picker handed over, or what a file input was given. */
interface OwnFolder extends Omit<AddedFolder, 'again'> {
  /** Null for what came through a file input: there is nothing to read again. */
  handle: FileSystemDirectoryHandle | null
  addedAt: number
}

/** What files picked one by one are listed under. */
const LOOSE_FILES = 'Local files'

const newId = () =>
  typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function'
    ? crypto.randomUUID().slice(0, 12)
    : Math.random().toString(16).slice(2, 14)

const isNamed = (error: unknown, ...names: string[]) => error instanceof DOMException && names.includes(error.name)

/** Whether the page may read a folder kept from an earlier visit without asking. */
async function allowed(handle: FileSystemDirectoryHandle): Promise<boolean> {
  try {
    // A browser with no such question hands out handles that stay readable.
    return handle.queryPermission ? (await handle.queryPermission({ mode: 'read' })) === 'granted' : true
  } catch {
    return false
  }
}

async function same(one: FileSystemDirectoryHandle, other: FileSystemDirectoryHandle): Promise<boolean> {
  try {
    return (await one.isSameEntry?.(other)) ?? false
  } catch {
    return false
  }
}

/** The name a file of a file input goes by beneath its folder, and its bare name where that is another: a piece may know it by that. */
function inputName(file: File): { name: string; former: string[] } {
  const relative = file.webkitRelativePath
  const name = relative && relative.includes('/') ? relative.slice(relative.indexOf('/') + 1) : file.name
  return { name, former: name === file.name ? [] : [file.name] }
}

const ownName = (file: File) => ({ name: file.name, former: [] })

/** True when a folder lists this file of a file input as it is now: under its name, as large, last written then. */
function holds(folder: Pick<AddedFolder, 'files'>, file: File): boolean {
  const { name } = inputName(file)
  return folder.files.some((held) => held.name === name && held.size === file.size && held.modified === file.lastModified)
}

/**
 * The folders added under Local. In the desktop app they are the shell's:
 * kept there, watched, and told of here. In a browser the page reads them
 * itself: one the folder picker handed over is kept in the browser's storage
 * and listed again on the next visit, once the person allows it; what a file
 * input was given is listed until the page closes.
 */
export function useLocalFolders(surroundings: LocalFoldersSurroundings = {}): LocalFolders {
  // What the page is in is asked once: none of it changes while the page is up.
  const [{ shell, mode, openStore, pick }] = useState(() => ({
    shell: (surroundings.shell ?? findDesktopLocalFolders)(),
    mode: (surroundings.mode ?? localFolderMode)(),
    openStore: surroundings.store ?? openFolderStore,
    pick: surroundings.pick ?? (() => window.showDirectoryPicker!({ mode: 'read' })),
  }))
  const way: LocalFoldersWay = shell ? 'app' : mode
  const [told, setTold] = useState<ShellFolders | null>(null)
  const [own, setOwn] = useState<readonly OwnFolder[]>([])
  const [persistent, setPersistent] = useState(false)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts what the shell has said: an answer to something asked before a later word of its is stale.
  const said = useRef(0)
  // The folders as they stand, ahead of the render that shows them: every change is made to these and then shown,
  // so one made before the last is on the page is made to it, not to what the page shows.
  const ownRef = useRef(own)
  const live = useRef(true)
  const store = useRef<Promise<FolderStore> | null>(null)
  // The address made for each file the page reads, by its key, with when and how large the file was: a file left as it was keeps its address.
  const urls = useRef(new Map<string, { stamp: string; url: string }>())

  const update = useCallback((to: (folders: readonly OwnFolder[]) => readonly OwnFolder[]) => {
    ownRef.current = to(ownRef.current)
    setOwn(ownRef.current)
  }, [])

  const change = useCallback(
    (id: string, to: Partial<OwnFolder>) => update((folders) => folders.map((folder) => (folder.id === id ? { ...folder, ...to } : folder))),
    [update],
  )

  /**
   * Files as the folder of this id lists them, each saying the folder's name (`folder`): what a piece keeps of a
   * sound painted with it. Files picked one by one are in no folder, and say none. `beside` are files the folder
   * keeps that were not picked again.
   */
  const listed = useCallback(
    (
      id: string,
      folder: string | undefined,
      files: readonly File[],
      named: (file: File) => { name: string; former: string[] },
      beside: readonly LocalFile[] = [],
    ): LocalFile[] => {
      const seen = new Set<string>()
      const list: LocalFile[] = []
      for (const file of files) {
        if (!isAudioFile(file)) continue
        const { name, former } = named(file)
        const key = `${id}/${name}`
        if (seen.has(key)) continue
        seen.add(key)
        const stamp = `${file.lastModified}-${file.size}`
        let held = urls.current.get(key)
        if (!held || held.stamp !== stamp) {
          if (held) URL.revokeObjectURL(held.url)
          held = { stamp, url: URL.createObjectURL(file) }
          urls.current.set(key, held)
        }
        list.push({ key, name, former, size: file.size, modified: file.lastModified, byName: true, ...(folder !== undefined ? { folder } : {}), url: held.url })
      }
      const kept = beside.filter((file) => !seen.has(file.key))
      for (const file of kept) seen.add(file.key)
      // A file that went has no address any more.
      for (const [key, held] of urls.current) {
        if (!key.startsWith(`${id}/`) || seen.has(key)) continue
        URL.revokeObjectURL(held.url)
        urls.current.delete(key)
      }
      return [...kept, ...list]
    },
    [],
  )

  const forget = useCallback((id: string) => {
    for (const [key, held] of urls.current) {
      if (!key.startsWith(`${id}/`)) continue
      URL.revokeObjectURL(held.url)
      urls.current.delete(key)
    }
  }, [])

  const read = useCallback(
    async (id: string, handle: FileSystemDirectoryHandle): Promise<void> => {
      change(id, { reading: true })
      try {
        const files = await collectAudioFilesFromDirectory(handle)
        // The page closed, or the folder was taken off the list, while it was read.
        if (!live.current || !ownRef.current.some((folder) => folder.id === id)) return
        change(id, { files: listed(id, handle.name, files, ownName), error: null, asks: false, reading: false })
      } catch (error) {
        if (!live.current) return
        if (isNamed(error, 'NotAllowedError', 'SecurityError')) change(id, { asks: true, reading: false })
        else if (isNamed(error, 'NotFoundError')) change(id, { files: listed(id, handle.name, [], ownName), error: 'The folder is not there now. Its files are listed again when it is back and read again.', reading: false })
        else change(id, { error: `The folder could not be read: ${error instanceof Error ? error.message : String(error)}.`, reading: false })
      }
    },
    [change, listed],
  )

  // The shell's folders: what it says now, and every change from then on.
  useEffect(() => {
    if (!shell) return
    const stop = shell.onChange((next) => {
      said.current += 1
      setTold(next)
    })
    const before = said.current
    shell.status().then(
      (answer) => {
        if (answer && said.current === before) setTold(answer)
      },
      () => {},
    )
    return stop
  }, [shell])

  // The folders this browser kept from an earlier visit: each is read where the browser still allows it, and asks where it does not.
  useEffect(() => {
    live.current = true
    if (shell || mode !== 'directory-picker') return
    const opening = openStore()
    store.current = opening
    void opening
      .then(async (opened) => {
        if (!live.current) return
        setPersistent(opened.persistent)
        const kept = await opened.list()
        if (!live.current || kept.length === 0) return
        const folders = kept.map(({ id, name, handle, addedAt }): OwnFolder => ({ id, name, handle, addedAt, path: null, files: [], error: null, more: 0, asks: false, reading: true }))
        // One added while the store was read stands after the ones kept.
        update((now) => [...folders, ...now.filter((folder) => !folders.some((other) => other.id === folder.id))])
        for (const folder of folders) {
          if (await allowed(folder.handle!)) void read(folder.id, folder.handle!)
          else if (live.current) change(folder.id, { asks: true, reading: false })
        }
      })
      .catch(() => {})
  }, [shell, mode, openStore, read, change, update])

  useEffect(
    () => () => {
      live.current = false
      for (const held of urls.current.values()) URL.revokeObjectURL(held.url)
      urls.current.clear()
    },
    [],
  )

  /** Asks the shell, and takes its answer unless it has said something newer since. */
  const ask = useCallback(
    async (request: (shell: DesktopLocalFolders) => Promise<ShellFolders | null>): Promise<ShellFolders | null> => {
      if (!shell) return null
      const before = said.current
      try {
        const answer = await request(shell)
        if (answer && said.current === before) setTold(answer)
        return answer
      } catch {
        setNote('The app did not answer. Try again.')
        return null
      }
    },
    [shell],
  )

  const add = useCallback(async (): Promise<'input' | void> => {
    setNote(null)
    if (shell) {
      setBusy(true)
      try {
        const answer = await ask((folders) => folders.add())
        if (answer?.error) setNote(answer.error)
      } finally {
        setBusy(false)
      }
      return
    }
    if (mode !== 'directory-picker') return 'input'
    setBusy(true)
    const started = performance.now()
    try {
      let handle: FileSystemDirectoryHandle
      try {
        handle = await pick()
      } catch (error) {
        // A picker that never appeared (a frame, a browser that refuses it) leaves the file input.
        if (isNamed(error, 'AbortError')) return directoryPickerAbortReason(performance.now() - started) === 'unavailable' ? 'input' : undefined
        if (isNamed(error, 'SecurityError', 'NotAllowedError')) return 'input'
        throw error
      }
      const kept = store.current ? await store.current.catch(() => null) : null
      /** Has the browser keep the folder; when it will not, nothing here says any longer that it does. */
      const keep = async (folder: Pick<OwnFolder, 'id' | 'name' | 'addedAt'>) => {
        try {
          await kept?.put({ id: folder.id, name: folder.name, handle, addedAt: folder.addedAt })
        } catch {
          if (!live.current) return
          setPersistent(false)
          setNote(`This browser would not keep ${folder.name}: it is listed until the page closes.`)
        }
      }
      // A folder that is listed already is read again, with the handle just given: nothing is listed twice.
      for (const folder of ownRef.current) {
        if (!folder.handle || !(await same(folder.handle, handle))) continue
        change(folder.id, { handle, name: handle.name })
        await keep({ ...folder, name: handle.name })
        await read(folder.id, handle)
        return
      }
      const folder: OwnFolder = { id: newId(), name: handle.name, handle, addedAt: Date.now(), path: null, files: [], error: null, more: 0, asks: false, reading: true }
      update((folders) => [...folders, folder])
      await keep(folder)
      await read(folder.id, handle)
    } catch (error) {
      setNote(error instanceof Error ? error.message : String(error))
    } finally {
      setBusy(false)
    }
  }, [shell, mode, ask, pick, change, read, update])

  const addFiles = useCallback(
    (files: readonly File[]) => {
      if (files.length === 0) return
      if (!files.some(isAudioFile)) {
        setNote('No audio files found in that selection.')
        return
      }
      setNote(null)
      // A folder's files say which folder they are from; files picked one by one are a folder of their own, which grows with each pick.
      const root = files[0].webkitRelativePath ? files[0].webkitRelativePath.split('/')[0] : ''
      const name = root || LOOSE_FILES
      // A file input says what a folder is called and not where it is. One of a name that is listed is that folder
      // picked again when it holds a file the listed one has, as it was; else it is another folder of that name.
      const namesakes = ownRef.current.filter((folder) => folder.handle === null && folder.name === name)
      const before = root === '' ? namesakes[0] : namesakes.find((folder) => folder.files.length === 0 || files.some((file) => holds(folder, file)))
      let id = before?.id ?? `input:${name}`
      for (let count = 2; !before && ownRef.current.some((folder) => folder.id === id); count += 1) id = `input-${count}:${name}`
      const list = listed(id, root || undefined, files, inputName, root === '' ? before?.files : [])
      const folder: OwnFolder = { id, name, handle: null, addedAt: before?.addedAt ?? Date.now(), path: null, files: list, error: null, more: 0, asks: false, reading: false }
      update((folders) => (before ? folders.map((other) => (other.id === id ? folder : other)) : [...folders, folder]))
    },
    [listed, update],
  )

  const remove = useCallback(
    async (id: string): Promise<void> => {
      setNote(null)
      if (shell) {
        await ask((folders) => folders.remove(id))
        return
      }
      if (!ownRef.current.some((folder) => folder.id === id)) return
      update((folders) => folders.filter((folder) => folder.id !== id))
      forget(id)
      const kept = store.current ? await store.current.catch(() => null) : null
      await kept?.delete(id).catch(() => {})
    },
    [shell, ask, forget, update],
  )

  const removeAll = useCallback(async (): Promise<void> => {
    const ids = shell ? (told?.folders ?? []).map((folder) => folder.id) : ownRef.current.map((folder) => folder.id)
    for (const id of ids) await remove(id)
  }, [shell, told, remove])

  const allow = useCallback(
    async (id: string): Promise<void> => {
      const folder = ownRef.current.find((other) => other.id === id)
      if (!folder?.handle) return
      setNote(null)
      let granted = false
      try {
        granted = folder.handle.requestPermission ? (await folder.handle.requestPermission({ mode: 'read' })) === 'granted' : true
      } catch {
        // The browser would not ask: the folder stays as it is, to be pressed again.
      }
      if (!live.current) return
      if (granted) await read(id, folder.handle)
      else setNote(`The browser did not allow ${folder.name} to be read.`)
    },
    [read],
  )

  const look = useCallback(
    async (id?: string): Promise<void> => {
      if (shell) {
        await ask((folders) => folders.look(id))
        return
      }
      await Promise.all(
        ownRef.current
          .filter((folder) => folder.handle && !folder.asks && (id === undefined || folder.id === id))
          .map((folder) => read(folder.id, folder.handle!)),
      )
    },
    [shell, ask, read],
  )

  const folders = useMemo<readonly AddedFolder[]>(
    () => (shell ? (told?.folders ?? []).map(shellFolder) : own.map(({ handle, addedAt: _addedAt, ...folder }) => ({ ...folder, again: handle !== null }))),
    [shell, told, own],
  )

  return useMemo<LocalFolders>(
    () => ({
      way,
      kept: way === 'app' || (way === 'directory-picker' && persistent),
      folders,
      busy,
      note,
      add,
      addFiles,
      remove,
      removeAll,
      allow,
      look,
    }),
    [way, persistent, folders, busy, note, add, addFiles, remove, removeAll, allow, look],
  )
}
