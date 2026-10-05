// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { useWatchedFolder } from './use-watched-folder'
import type { DesktopWatchedFolder, WatchedFolderStatus } from './watched-folder'

afterEach(cleanup)

const NOT_WATCHING: WatchedFolderStatus = { folder: null, files: [], error: null, more: 0 }
const watching = (name: string, count = 0): WatchedFolderStatus => ({
  folder: { name, path: `/Users/someone/${name}` },
  files: Array.from({ length: count }, (_, index) => ({
    key: String(index).repeat(32).slice(0, 32),
    name: `Take ${index}.m4a`,
    former: [],
    size: 4000,
    modified: index,
  })),
  error: null,
  more: 0,
})

/** An answer the test gives when it chooses to. */
function later<T>() {
  let resolve!: (value: T) => void
  let reject!: (reason: unknown) => void
  const promise = new Promise<T>((yes, no) => {
    resolve = yes
    reject = no
  })
  return { promise, resolve, reject }
}

/** A shell whose every answer the test gives, and which tells of a change when the test says so. */
function shell(first: WatchedFolderStatus | null = NOT_WATCHING) {
  let listener: ((status: WatchedFolderStatus) => void) | null = null
  const stop = vi.fn(() => {
    listener = null
  })
  const folder = {
    status: vi.fn(() => Promise.resolve(first)),
    choose: vi.fn<DesktopWatchedFolder['choose']>(() => Promise.resolve(null)),
    forget: vi.fn<DesktopWatchedFolder['forget']>(() => Promise.resolve(NOT_WATCHING)),
    look: vi.fn<DesktopWatchedFolder['look']>(() => Promise.resolve(first)),
    onChange: vi.fn((next: (status: WatchedFolderStatus) => void) => {
      listener = next
      return stop
    }),
  }
  return { folder, stop, tell: (status: WatchedFolderStatus) => act(() => listener?.(status)), listening: () => listener !== null }
}

async function watchedIn(desktop: ReturnType<typeof shell>) {
  const hook = renderHook(() => useWatchedFolder(() => desktop.folder))
  await act(async () => {})
  return hook
}

describe('useWatchedFolder', () => {
  it('is nothing in a browser, and asks nothing', () => {
    const find = vi.fn(() => null)
    const { result, rerender } = renderHook(() => useWatchedFolder(find))
    expect(result.current).toBeNull()
    rerender()
    // Looked for once, not on every render.
    expect(find).toHaveBeenCalledTimes(1)
  })

  it('has no status until the shell answers, then what it said', async () => {
    const desktop = shell()
    const answer = later<WatchedFolderStatus | null>()
    desktop.folder.status.mockReturnValueOnce(answer.promise)
    const { result } = renderHook(() => useWatchedFolder(() => desktop.folder))
    expect(result.current).toMatchObject({ status: null, busy: false, note: null })
    await act(async () => answer.resolve(watching('Recordings', 2)))
    expect(result.current!.status).toEqual(watching('Recordings', 2))
    expect(desktop.folder.status).toHaveBeenCalledTimes(1)
  })

  it('follows what the shell tells of, a new recording as it lands', async () => {
    const desktop = shell(watching('Recordings', 1))
    const { result } = await watchedIn(desktop)
    expect(result.current!.status!.files).toHaveLength(1)
    desktop.tell(watching('Recordings', 2))
    expect(result.current!.status!.files).toHaveLength(2)
  })

  it('keeps the newer word when the first answer comes after it', async () => {
    const desktop = shell()
    const answer = later<WatchedFolderStatus | null>()
    desktop.folder.status.mockReturnValueOnce(answer.promise)
    const { result } = renderHook(() => useWatchedFolder(() => desktop.folder))
    desktop.tell(watching('Recordings', 3))
    await act(async () => answer.resolve(NOT_WATCHING))
    expect(result.current!.status).toEqual(watching('Recordings', 3))
  })

  it('is busy while the folder panel is up, and takes what was picked', async () => {
    const desktop = shell()
    const picked = later<WatchedFolderStatus | null>()
    desktop.folder.choose.mockReturnValueOnce(picked.promise)
    const { result } = await watchedIn(desktop)

    let done!: Promise<void>
    act(() => {
      done = result.current!.choose()
    })
    expect(result.current!.busy).toBe(true)
    await act(async () => {
      picked.resolve(watching('Recordings', 2))
      await done
    })
    expect(result.current).toMatchObject({ busy: false, note: null, status: watching('Recordings', 2) })
  })

  it('stays busy while the folder panel is up, though another ask was answered meanwhile', async () => {
    const desktop = shell(watching('Recordings', 2))
    const picked = later<WatchedFolderStatus | null>()
    desktop.folder.choose.mockReturnValueOnce(picked.promise)
    const { result } = await watchedIn(desktop)
    let done!: Promise<void>
    act(() => {
      done = result.current!.choose()
    })
    // An agent has the folder read again, asked and answered under the open panel.
    await act(() => result.current!.look())
    expect(result.current!.busy).toBe(true)
    await act(async () => {
      picked.resolve(null)
      await done
    })
    expect(result.current!.busy).toBe(false)
  })

  it('leaves what is watched as it was when the panel is closed', async () => {
    const desktop = shell(watching('Recordings', 2))
    const { result } = await watchedIn(desktop)
    await act(() => result.current!.choose())
    expect(desktop.folder.choose).toHaveBeenCalledTimes(1)
    expect(result.current).toMatchObject({ busy: false, note: null, status: watching('Recordings', 2) })
  })

  it('keeps what the shell said while the panel was up over the panel’s own answer', async () => {
    const desktop = shell()
    const picked = later<WatchedFolderStatus | null>()
    desktop.folder.choose.mockReturnValueOnce(picked.promise)
    const { result } = await watchedIn(desktop)
    let done!: Promise<void>
    act(() => {
      done = result.current!.choose()
    })
    // The shell tells of the folder, with what it has read by then, before the panel's answer is back.
    desktop.tell(watching('Recordings', 5))
    await act(async () => {
      picked.resolve(watching('Recordings', 0))
      await done
    })
    expect(result.current!.status).toEqual(watching('Recordings', 5))
  })

  it('stops watching and reads again through the shell', async () => {
    const desktop = shell(watching('Recordings', 2))
    const { result } = await watchedIn(desktop)
    desktop.folder.look.mockResolvedValueOnce(watching('Recordings', 3))
    await act(() => result.current!.look())
    expect(result.current!.status!.files).toHaveLength(3)
    await act(() => result.current!.forget())
    expect(desktop.folder.forget).toHaveBeenCalledTimes(1)
    expect(result.current!.status).toEqual(NOT_WATCHING)
  })

  it('says so when the shell does not answer, changes nothing, and clears it on the next press', async () => {
    const desktop = shell(watching('Recordings', 2))
    const { result } = await watchedIn(desktop)
    desktop.folder.forget.mockRejectedValueOnce(new Error('no handler'))
    await act(() => result.current!.forget())
    expect(result.current).toMatchObject({ busy: false, note: 'The app did not answer. Try again.', status: watching('Recordings', 2) })
    await act(() => result.current!.forget())
    expect(result.current).toMatchObject({ busy: false, note: null, status: NOT_WATCHING })
  })

  it('lives through a shell whose first answer never comes', async () => {
    const desktop = shell()
    desktop.folder.status.mockRejectedValueOnce(new Error('gone'))
    const { result } = await watchedIn(desktop)
    expect(result.current).toMatchObject({ status: null, busy: false, note: null })
    desktop.tell(watching('Recordings', 1))
    expect(result.current!.status!.files).toHaveLength(1)
  })

  it('stops listening when the page lets it go', async () => {
    const desktop = shell()
    const { unmount } = await watchedIn(desktop)
    expect(desktop.listening()).toBe(true)
    unmount()
    expect(desktop.stop).toHaveBeenCalledTimes(1)
    expect(desktop.listening()).toBe(false)
  })
})
