// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  browserSessionFiles,
  desktopSessionFiles,
  findDesktopFiles,
  findSessionFiles,
  onDesktopFileRequest,
  type DesktopFileRequest,
  type DesktopFiles,
} from './session-files'

const BYTES = Uint8Array.from([80, 75, 3, 4, 1, 2, 3])
const shellHolder = globalThis as { ambientLiveDesktop?: unknown }
const pickerHolder = window as unknown as Record<string, unknown>

/** What a file handed to the browser held, read without `Blob.arrayBuffer`, which this jsdom lacks. */
function read(blob: Blob): Promise<Uint8Array> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader()
    reader.onload = () => resolve(new Uint8Array(reader.result as ArrayBuffer))
    reader.onerror = () => reject(reader.error)
    reader.readAsArrayBuffer(blob)
  })
}

/** A file as a file input or the Open dialog hands it over. */
function picked(name: string, bytes: Uint8Array): File {
  const file = new File([bytes as BlobPart], name)
  // jsdom's File has no arrayBuffer.
  Object.defineProperty(file, 'arrayBuffer', { value: async () => bytes.slice().buffer })
  return file
}

afterEach(() => {
  delete shellHolder.ambientLiveDesktop
  delete pickerHolder.showSaveFilePicker
  delete pickerHolder.showOpenFilePicker
  document.body.innerHTML = ''
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
})

describe('the desktop app', () => {
  function shell(over: Partial<DesktopFiles> = {}): DesktopFiles {
    return {
      save: vi.fn(async () => ({ path: '/music/Rain.ambient', name: 'Rain' })),
      open: vi.fn(async () => ({ path: '/music/Rain.ambient', name: 'Rain', bytes: BYTES })),
      recent: vi.fn(async () => [{ path: '/music/Rain.ambient', name: 'Rain' }]),
      ...over,
    }
  }

  it('is found when the shell exposes all three of its file functions, and not otherwise', () => {
    expect(findDesktopFiles()).toBeNull()
    shellHolder.ambientLiveDesktop = { platform: 'darwin' }
    expect(findDesktopFiles()).toBeNull()
    // An older shell with half of it is a build without files, not a broken one.
    shellHolder.ambientLiveDesktop = { files: { save: () => {}, open: () => {} } }
    expect(findDesktopFiles()).toBeNull()
    const files = shell()
    shellHolder.ambientLiveDesktop = { files }
    expect(findDesktopFiles()).toBe(files)
    expect(findSessionFiles()?.keepsPaths).toBe(true)
  })

  it('hands a save and an open to the shell as they are, and answers with what it said', async () => {
    const inner = shell()
    const files = desktopSessionFiles(inner)
    expect(files.keepsPaths).toBe(true)
    const request = { path: '/music/Rain.ambient', name: 'Rain', bytes: BYTES }
    expect(await files.save(request)).toEqual({ path: '/music/Rain.ambient', name: 'Rain' })
    expect(inner.save).toHaveBeenCalledWith(request)
    expect(await files.open('/music/Rain.ambient')).toEqual({ path: '/music/Rain.ambient', name: 'Rain', bytes: BYTES })
    expect(inner.open).toHaveBeenCalledWith('/music/Rain.ambient')
    expect(await files.recent()).toEqual([{ path: '/music/Rain.ambient', name: 'Rain' }])
  })

  it('answers null when the person closes the dialog', async () => {
    const files = desktopSessionFiles(shell({ save: async () => null, open: async () => null }))
    expect(await files.save({ path: null, name: 'Rain', bytes: BYTES })).toBeNull()
    expect(await files.open()).toBeNull()
  })

  it('throws what the shell said when it refuses, and a plain line when the call itself fails', async () => {
    const refused = desktopSessionFiles(
      shell({
        save: async () => ({ error: '“Rain.ambient” could not be written: the disk is full.' }),
        open: async () => ({ error: '“Rain.ambient” could not be read: it is no longer there.' }),
      }),
    )
    await expect(refused.save({ path: null, name: 'Rain', bytes: BYTES })).rejects.toThrow(
      '“Rain.ambient” could not be written: the disk is full.',
    )
    await expect(refused.open('/music/Rain.ambient')).rejects.toThrow(
      '“Rain.ambient” could not be read: it is no longer there.',
    )

    const broken = desktopSessionFiles(
      shell({
        save: async () => Promise.reject(new Error("Error invoking remote method 'ambient-live:session-save'")),
        open: async () => Promise.reject(new Error('gone')),
        recent: async () => Promise.reject(new Error('gone')),
      }),
    )
    await expect(broken.save({ path: null, name: 'Rain', bytes: BYTES })).rejects.toThrow(
      'The file could not be written.',
    )
    await expect(broken.open()).rejects.toThrow('The file could not be read.')
    // The list is a convenience: without it there is none.
    expect(await broken.recent()).toEqual([])
  })

  it('hears what the File menu asks until told to stop, and nothing in a browser', () => {
    const heard: DesktopFileRequest[] = []
    expect(onDesktopFileRequest((request) => heard.push(request))).toBeTypeOf('function')

    let listener: ((request: DesktopFileRequest) => void) | null = null
    const stop = vi.fn(() => {
      listener = null
    })
    shellHolder.ambientLiveDesktop = {
      onFileRequest: (next: (request: DesktopFileRequest) => void) => {
        listener = next
        return stop
      },
    }
    const off = onDesktopFileRequest((request) => heard.push(request))
    listener!({ action: 'save-as' })
    listener!({ action: 'open-file', path: '/music/Rain.ambient' })
    expect(heard).toEqual([{ action: 'save-as' }, { action: 'open-file', path: '/music/Rain.ambient' }])
    off()
    expect(stop).toHaveBeenCalledTimes(1)
  })
})

describe('a browser tab', () => {
  /** What the page handed the browser as a download: its name and its bytes. */
  function downloads() {
    const blobs: Blob[] = []
    const names: string[] = []
    vi.stubGlobal('URL', {
      ...URL,
      createObjectURL: (blob: Blob) => {
        blobs.push(blob)
        return `blob:made-${blobs.length}`
      },
      revokeObjectURL: () => {},
    })
    vi.spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(function (this: HTMLAnchorElement) {
      names.push(this.download)
    })
    return { blobs, names }
  }

  it('keeps no paths and lists nothing as recent', async () => {
    const files = findSessionFiles()!
    expect(files.keepsPaths).toBe(false)
    expect(await files.recent()).toEqual([])
  })

  it('saves as a download under the session’s name where the browser has no Save dialog', async () => {
    const { blobs, names } = downloads()
    const written = await browserSessionFiles()!.save({ path: null, name: 'Rain: study / one', bytes: BYTES })
    expect(written).toEqual({ path: null, name: 'Rain study one' })
    expect(names).toEqual(['Rain study one.ambient'])
    expect(blobs[0].type).toBe('application/x-ambient-town-session')
    expect(await read(blobs[0])).toEqual(BYTES)
  })

  it('writes through the browser’s Save dialog where there is one, and is called what the person typed there', async () => {
    const { names } = downloads()
    const written: (BufferSource | Blob)[] = []
    const close = vi.fn(async () => {})
    const save = vi.fn(async () => ({
      name: 'Rain, evening.ambient',
      createWritable: async () => ({ write: async (data: BufferSource | Blob) => void written.push(data), close }),
    }))
    pickerHolder.showSaveFilePicker = save
    pickerHolder.showOpenFilePicker = vi.fn()

    const answer = await browserSessionFiles()!.save({ path: null, name: 'Rain', bytes: BYTES })
    expect(answer).toEqual({ path: null, name: 'Rain, evening' })
    expect(save).toHaveBeenCalledWith({
      suggestedName: 'Rain.ambient',
      types: [{ description: 'Ambient Town session', accept: { 'application/x-ambient-town-session': ['.ambient'] } }],
    })
    expect(await read(written[0] as Blob)).toEqual(BYTES)
    expect(close).toHaveBeenCalledTimes(1)
    // Nothing went out as a download as well.
    expect(names).toEqual([])
  })

  it('answers null when the person closes the browser’s dialog, and downloads where the dialog is barred', async () => {
    const { names } = downloads()
    pickerHolder.showOpenFilePicker = vi.fn()
    pickerHolder.showSaveFilePicker = vi.fn(async () => {
      throw new DOMException('The user aborted a request.', 'AbortError')
    })
    expect(await browserSessionFiles()!.save({ path: null, name: 'Rain', bytes: BYTES })).toBeNull()
    expect(names).toEqual([])

    // In a frame of another site the dialog is refused: the file still reaches the person.
    pickerHolder.showSaveFilePicker = vi.fn(async () => {
      throw new DOMException('Cross origin sub frames are not allowed to show a file picker.', 'SecurityError')
    })
    expect(await browserSessionFiles()!.save({ path: null, name: 'Rain', bytes: BYTES })).toEqual({
      path: null,
      name: 'Rain',
    })
    expect(names).toEqual(['Rain.ambient'])

    pickerHolder.showSaveFilePicker = vi.fn(async () => {
      throw new Error('The disk went away.')
    })
    await expect(browserSessionFiles()!.save({ path: null, name: 'Rain', bytes: BYTES })).rejects.toThrow(
      'The file could not be written.',
    )
  })

  it('leaves the browser’s dialogs alone in a browser a program is driving', async () => {
    const { names } = downloads()
    const save = vi.fn()
    pickerHolder.showSaveFilePicker = save
    pickerHolder.showOpenFilePicker = vi.fn()
    Object.defineProperty(navigator, 'webdriver', { value: true, configurable: true })
    try {
      await browserSessionFiles()!.save({ path: null, name: 'Rain', bytes: BYTES })
    } finally {
      delete (navigator as { webdriver?: boolean }).webdriver
    }
    expect(save).not.toHaveBeenCalled()
    expect(names).toEqual(['Rain.ambient'])
  })

  it('opens the file picked in the browser’s Open dialog, named after the file', async () => {
    pickerHolder.showSaveFilePicker = vi.fn()
    const open = vi.fn(async () => [{ getFile: async () => picked('Rain study.ambient', BYTES) }])
    pickerHolder.showOpenFilePicker = open
    expect(await browserSessionFiles()!.open()).toEqual({ path: null, name: 'Rain study', bytes: BYTES })
    // A session file, or the zip a page inside another page handed one over in.
    expect(open).toHaveBeenCalledWith({
      multiple: false,
      types: [
        {
          description: 'Ambient Town session',
          accept: { 'application/x-ambient-town-session': ['.ambient'], 'application/zip': ['.zip'] },
        },
      ],
    })

    pickerHolder.showOpenFilePicker = vi.fn(async () => {
      throw new DOMException('The user aborted a request.', 'AbortError')
    })
    expect(await browserSessionFiles()!.open()).toBeNull()
  })

  it('opens the file picked with a file input where the browser has no Open dialog', async () => {
    const opening = browserSessionFiles()!.open()
    const input = document.querySelector<HTMLInputElement>('[data-testid="session-file-input"]')!
    expect(input.accept.split(',')).toEqual(expect.arrayContaining(['.ambient', '.zip']))
    Object.defineProperty(input, 'files', { value: [picked('Evening.ambient', BYTES)] })
    input.dispatchEvent(new Event('change'))
    expect(await opening).toEqual({ path: null, name: 'Evening', bytes: BYTES })
    // The input was only there for the asking.
    expect(document.querySelector('[data-testid="session-file-input"]')).toBeNull()

    const cancelled = browserSessionFiles()!.open()
    document.querySelector('[data-testid="session-file-input"]')!.dispatchEvent(new Event('cancel'))
    expect(await cancelled).toBeNull()
    expect(document.querySelector('[data-testid="session-file-input"]')).toBeNull()
  })

  it('says so when the browser will show no dialog, where it waited for good for a file nobody could pick', async () => {
    // Asked for with no press of the person's own just before (an agent's call): a browser shows
    // nothing for the input and sends neither a change nor a cancel.
    const activation = { isActive: false }
    Object.defineProperty(navigator, 'userActivation', { value: activation, configurable: true })
    try {
      const outcome = await Promise.race([
        browserSessionFiles()!.open().then(
          () => 'opened',
          (error: Error) => error.message,
        ),
        new Promise<string>((resolve) => setTimeout(() => resolve('still waiting'), 50)),
      ])
      expect(outcome).toMatch(/only right after a press of the person's own/)
      expect(outcome).toMatch(/Nothing was changed/)
      // No input is left on the page for a dialog that never came.
      expect(document.querySelector('[data-testid="session-file-input"]')).toBeNull()

      // The same when the browser's own Open dialog was barred for the same reason.
      pickerHolder.showSaveFilePicker = vi.fn()
      pickerHolder.showOpenFilePicker = vi.fn(async () => {
        throw new DOMException('Must be handling a user gesture to show a file picker.', 'SecurityError')
      })
      await expect(browserSessionFiles()!.open()).rejects.toThrow(/only right after a press/)
      delete pickerHolder.showOpenFilePicker
      delete pickerHolder.showSaveFilePicker

      // Right after a press it is the input as before.
      activation.isActive = true
      const opening = browserSessionFiles()!.open()
      const input = document.querySelector<HTMLInputElement>('[data-testid="session-file-input"]')!
      Object.defineProperty(input, 'files', { value: [picked('Evening.ambient', BYTES)] })
      input.dispatchEvent(new Event('change'))
      expect(await opening).toEqual({ path: null, name: 'Evening', bytes: BYTES })
    } finally {
      delete (navigator as { userActivation?: unknown }).userActivation
    }
  })
})
