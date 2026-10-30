// Where a session file (session-file.ts) is written and read.
//
// In the desktop app the shell does it (`desktop/session-files.mjs`): it shows
// the system's own Save and Open dialogs, writes to the place picked, and
// remembers that place, so the next Save goes over the same file without
// asking. A browser tab cannot name a place on disk again, so there every
// save asks (or downloads) and a session keeps no file of its own: it is a
// copy to keep, and Open brings one back.

import { saveBlob } from './export-file'
import {
  SESSION_FILE_EXTENSION,
  SESSION_FILE_KIND,
  SESSION_FILE_TYPE,
  sessionFileName,
  sessionNameOfFile,
} from './session-file'

/** A session file that was written: what it is called, and where it is when the app can say. */
export interface WrittenFile {
  /** The file's path, in the desktop app; null in a browser, which is not told. */
  path: string | null
  /** The session's name: the file's, without `.ambient`. */
  name: string
}

/** A session file that was read. */
export interface ReadFile extends WrittenFile {
  bytes: Uint8Array
}

/** A file saved or opened lately, in the desktop app. */
export interface RecentFile {
  path: string
  name: string
}

export interface SessionFiles {
  /** A file can be written again by its path, with no dialog: the desktop app. */
  readonly keepsPaths: boolean
  /**
   * Writes a session file: over the file at `path`, or with none where the
   * person picks, the dialog starting on `name`. Null when they cancel.
   * Throws what to tell them when the file cannot be written.
   */
  save(request: { path: string | null; name: string; bytes: Uint8Array }): Promise<WrittenFile | null>
  /**
   * Reads the session file at `path` (one saved or opened here before), or
   * the one the person picks. Null when they cancel.
   */
  open(path?: string): Promise<ReadFile | null>
  /** The files saved or opened lately that are still there, latest first; none in a browser. */
  recent(): Promise<RecentFile[]>
}

// The desktop app -----------------------------------------------------------------

type ShellRefusal = { error: string }

/** `ambientLiveDesktop.files`, as the preload script exposes it. */
export interface DesktopFiles {
  save(request: { path: string | null; name: string; bytes: Uint8Array }): Promise<WrittenFile | ShellRefusal | null>
  open(path?: string): Promise<ReadFile | ShellRefusal | null>
  recent(): Promise<RecentFile[]>
}

/** What the File menu, or a file handed to the app, asks of the page. */
export type DesktopFileRequest =
  | { action: 'new' | 'open' | 'save' | 'save-as' }
  /** The account's items: what the File cell's lines of the same names do. */
  | { action: 'sign-in' | 'open-account' | 'save-account' | 'sign-out' }
  /** A file to open: one picked under Open Recent, or opened from the file browser. */
  | { action: 'open-file'; path: string }
  /** Check for Updates…, in the app's own menu: the settings open where the update's rows are, and the site is asked now. */
  | { action: 'updates' }

interface DesktopShell {
  files?: Partial<DesktopFiles>
  onFileRequest?: (listener: (request: DesktopFileRequest) => void) => () => void
}

const desktopShell = (): DesktopShell | undefined =>
  (globalThis as { ambientLiveDesktop?: DesktopShell }).ambientLiveDesktop

/** The shell's files, in the desktop app; null in a browser. */
export function findDesktopFiles(): DesktopFiles | null {
  const candidate = desktopShell()?.files
  return candidate &&
    typeof candidate.save === 'function' &&
    typeof candidate.open === 'function' &&
    typeof candidate.recent === 'function'
    ? (candidate as DesktopFiles)
    : null
}

/** Hears what the desktop app's File menu asks for; returns the function that stops listening. Nothing in a browser. */
export function onDesktopFileRequest(listener: (request: DesktopFileRequest) => void): () => void {
  return desktopShell()?.onFileRequest?.(listener) ?? (() => {})
}

const isRefusal = (answer: unknown): answer is ShellRefusal =>
  typeof answer === 'object' && answer !== null && typeof (answer as ShellRefusal).error === 'string'

export function desktopSessionFiles(shell: DesktopFiles): SessionFiles {
  /** The shell's answer, with a refusal thrown as what it said. */
  async function asked<T>(asking: Promise<T | ShellRefusal | null>, failed: string): Promise<T | null> {
    let answer: T | ShellRefusal | null
    try {
      answer = await asking
    } catch {
      throw new Error(failed)
    }
    if (isRefusal(answer)) throw new Error(answer.error)
    return answer
  }
  return {
    keepsPaths: true,
    save: (request) => asked(shell.save(request), 'The file could not be written.'),
    open: (path) => asked(shell.open(path), 'The file could not be read.'),
    recent: async () => {
      try {
        return await shell.recent()
      } catch {
        return []
      }
    },
  }
}

// A browser tab ---------------------------------------------------------------------

interface PickerWindow {
  showSaveFilePicker?: (options: {
    suggestedName?: string
    types?: { description: string; accept: Record<string, string[]> }[]
  }) => Promise<{
    name: string
    createWritable(): Promise<{ write(data: BufferSource | Blob): Promise<void>; close(): Promise<void> }>
  }>
  showOpenFilePicker?: (options: {
    multiple?: boolean
    types?: { description: string; accept: Record<string, string[]> }[]
  }) => Promise<{ getFile(): Promise<File> }[]>
}

const PICKER_TYPES = [
  { description: SESSION_FILE_KIND, accept: { [SESSION_FILE_TYPE]: [`.${SESSION_FILE_EXTENSION}`] } },
]
/** To open: a session file, or the zip a page shown inside another page had to hand it over in. */
const OPEN_TYPES = [
  {
    description: SESSION_FILE_KIND,
    accept: { [SESSION_FILE_TYPE]: [`.${SESSION_FILE_EXTENSION}`], 'application/zip': ['.zip'] },
  },
]

/** The browser's own Save and Open dialogs: Chromium has them, at the top of a tab a person is driving. */
function pickers(): PickerWindow | null {
  if (typeof window === 'undefined') return null
  const candidate = window as unknown as PickerWindow
  if (typeof candidate.showSaveFilePicker !== 'function' || typeof candidate.showOpenFilePicker !== 'function') {
    return null
  }
  try {
    if (window.top !== window.self) return null
  } catch {
    return null
  }
  // A driven browser has the functions and nothing that could show their dialogs.
  if (navigator.webdriver || /HeadlessChrome/i.test(navigator.userAgent)) return null
  return candidate
}

const isAbort = (error: unknown): boolean => error instanceof DOMException && error.name === 'AbortError'
const isBarred = (error: unknown): boolean =>
  error instanceof DOMException && (error.name === 'SecurityError' || error.name === 'NotAllowedError')

const NO_PRESS =
  'A browser shows its Open dialog only right after a press of the person\'s own, and there was none just now. Ask them to press Open under File in the top bar (a row of the Open panel where there is an account), or Mod+O. Nothing was changed.'

/** Whether the browser says no press of the person's own is fresh enough for a dialog; false where it does not say. */
function withoutPress(): boolean {
  if (typeof navigator === 'undefined') return false
  const activation = (navigator as Navigator & { userActivation?: { isActive: boolean } }).userActivation
  return activation !== undefined && !activation.isActive
}

/** The file a person picks with a file input, for a browser without the Open dialog; null when they pick none. */
function pickWithInput(): Promise<File | null> {
  // Asked for at any other time than a moment after a press (by an agent, which presses nothing),
  // a browser shows nothing for the input and sends neither a change nor a cancel: whoever waits
  // for the file would wait for good, with the input left on the page. So where the browser says
  // there was no press, it is said here instead.
  if (withoutPress()) return Promise.reject(new Error(NO_PRESS))
  return new Promise((resolve) => {
    const input = document.createElement('input')
    input.type = 'file'
    input.accept = `.${SESSION_FILE_EXTENSION},.zip,${SESSION_FILE_TYPE},application/zip`
    input.hidden = true
    input.dataset.testid = 'session-file-input'
    const done = (file: File | null) => {
      input.remove()
      resolve(file)
    }
    input.addEventListener('change', () => done(input.files?.[0] ?? null))
    input.addEventListener('cancel', () => done(null))
    document.body.append(input)
    input.click()
  })
}

async function readPicked(file: File): Promise<ReadFile> {
  return { path: null, name: sessionNameOfFile(file.name), bytes: new Uint8Array(await file.arrayBuffer()) }
}

/** A browser tab: the browser's own dialogs where it has them, a download and a file input where it does not. */
export function browserSessionFiles(): SessionFiles | null {
  if (typeof document === 'undefined') return null
  return {
    keepsPaths: false,
    async save({ name, bytes }) {
      const fileName = sessionFileName(name)
      const blob = new Blob([bytes as BlobPart], { type: SESSION_FILE_TYPE })
      const picker = pickers()
      if (picker?.showSaveFilePicker) {
        try {
          const handle = await picker.showSaveFilePicker({ suggestedName: fileName, types: PICKER_TYPES })
          const writing = await handle.createWritable()
          await writing.write(blob)
          await writing.close()
          return { path: null, name: sessionNameOfFile(handle.name) }
        } catch (error) {
          if (isAbort(error)) return null
          // Not allowed here after all: it goes out as a download.
          if (!isBarred(error)) throw new Error('The file could not be written.')
        }
      }
      saveBlob(blob, fileName)
      return { path: null, name: sessionNameOfFile(fileName) }
    },
    async open() {
      const picker = pickers()
      if (picker?.showOpenFilePicker) {
        try {
          const [handle] = await picker.showOpenFilePicker({ multiple: false, types: OPEN_TYPES })
          return handle ? await readPicked(await handle.getFile()) : null
        } catch (error) {
          if (isAbort(error)) return null
          if (!isBarred(error)) throw new Error('The file could not be read.')
        }
      }
      const file = await pickWithInput()
      return file ? readPicked(file) : null
    },
    recent: async () => [],
  }
}

/** Where this build writes and reads session files: the desktop shell, else the browser. */
export function findSessionFiles(): SessionFiles | null {
  const shell = findDesktopFiles()
  return shell ? desktopSessionFiles(shell) : browserSessionFiles()
}
