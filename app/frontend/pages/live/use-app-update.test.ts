// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { AppUpdateStatus, DesktopUpdate } from './app-update'
import { useAppUpdate } from './use-app-update'

afterEach(cleanup)

const IDLE: AppUpdateStatus = {
  current: { version: '0.1.0', commit: '975fef5', builtAt: '2026-10-12T12:00:00.000Z' },
  canInstall: true,
  automatic: true,
  state: 'idle',
  update: null,
  error: null,
  checkedAt: null,
}
const NEWER = { version: '0.1.0', commit: 'a1b2c3d', publishedAt: '2026-10-14T12:00:00.000Z', page: 'https://ambient.town/download', needed: false }
const at = (state: AppUpdateStatus['state'], extra: Partial<AppUpdateStatus> = {}): AppUpdateStatus => ({
  ...IDLE,
  state,
  update: state === 'available' || state === 'downloading' || state === 'ready' ? NEWER : null,
  ...extra,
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
function shell(first: AppUpdateStatus = IDLE) {
  let listener: ((status: AppUpdateStatus) => void) | null = null
  const stop = vi.fn(() => {
    listener = null
  })
  const update = {
    status: vi.fn<DesktopUpdate['status']>(() => Promise.resolve(first)),
    check: vi.fn<DesktopUpdate['check']>(() => Promise.resolve(at('current'))),
    restart: vi.fn<DesktopUpdate['restart']>(() => Promise.resolve(first)),
    page: vi.fn<DesktopUpdate['page']>(() => Promise.resolve(first)),
    automatic: vi.fn<DesktopUpdate['automatic']>((on) => Promise.resolve({ ...first, automatic: on })),
    onChange: vi.fn((next: (status: AppUpdateStatus) => void) => {
      listener = next
      return stop
    }),
  }
  return { update, stop, tell: (status: AppUpdateStatus) => act(() => listener?.(status)), listening: () => listener !== null }
}

async function updateIn(desktop: ReturnType<typeof shell>) {
  const hook = renderHook(() => useAppUpdate(() => desktop.update))
  await act(async () => {})
  return hook
}

describe('useAppUpdate', () => {
  it('is nothing in a browser and in an app with no updater, and asks nothing', () => {
    const find = vi.fn(() => null)
    const { result, rerender } = renderHook(() => useAppUpdate(find))
    expect(result.current).toBeNull()
    rerender()
    // Looked for once, not on every render.
    expect(find).toHaveBeenCalledTimes(1)
  })

  it('has no status until the shell answers, then what it said', async () => {
    const desktop = shell()
    const answer = later<AppUpdateStatus>()
    desktop.update.status.mockReturnValueOnce(answer.promise)
    const { result } = renderHook(() => useAppUpdate(() => desktop.update))
    expect(result.current).toMatchObject({ status: null, busy: false, note: null })
    await act(async () => answer.resolve(at('current')))
    expect(result.current!.status).toEqual(at('current'))
    expect(desktop.update.status).toHaveBeenCalledTimes(1)
  })

  it('follows what the shell tells of: a look the app began by itself, and a download that ended', async () => {
    const desktop = shell()
    const { result } = await updateIn(desktop)
    desktop.tell(at('checking'))
    expect(result.current!.status!.state).toBe('checking')
    desktop.tell(at('downloading'))
    desktop.tell(at('ready'))
    expect(result.current!.status).toEqual(at('ready'))
  })

  it('keeps the newer word when the first answer comes after it', async () => {
    const desktop = shell()
    const answer = later<AppUpdateStatus>()
    desktop.update.status.mockReturnValueOnce(answer.promise)
    const { result } = renderHook(() => useAppUpdate(() => desktop.update))
    desktop.tell(at('available'))
    await act(async () => answer.resolve(IDLE))
    expect(result.current!.status).toEqual(at('available'))
  })

  it('asks the site now, is busy until it has answered, and takes the answer', async () => {
    const desktop = shell()
    const asked = later<AppUpdateStatus>()
    desktop.update.check.mockReturnValueOnce(asked.promise)
    const { result } = await updateIn(desktop)

    let done!: Promise<void>
    act(() => {
      done = result.current!.check()
    })
    expect(result.current!.busy).toBe(true)
    await act(async () => {
      asked.resolve(at('current'))
      await done
    })
    expect(desktop.update.check).toHaveBeenCalledTimes(1)
    expect(result.current).toMatchObject({ busy: false, note: null, status: at('current') })
  })

  it('keeps what the shell said while the site was asked over the answer to the ask', async () => {
    const desktop = shell()
    const asked = later<AppUpdateStatus>()
    desktop.update.check.mockReturnValueOnce(asked.promise)
    const { result } = await updateIn(desktop)
    let done!: Promise<void>
    act(() => {
      done = result.current!.check()
    })
    // The shell tells of the look, then of the download it started, before the look's own answer is back.
    desktop.tell(at('checking'))
    desktop.tell(at('downloading'))
    await act(async () => {
      asked.resolve(at('checking'))
      await done
    })
    expect(result.current!.status).toEqual(at('downloading'))
  })

  it('asks nothing more while the site is being asked or a newer build is on its way', async () => {
    const desktop = shell()
    const { result } = await updateIn(desktop)
    for (const state of ['checking', 'downloading'] as const) {
      desktop.tell(at(state))
      await act(() => result.current!.check())
      expect(desktop.update.check, state).not.toHaveBeenCalled()
      expect(result.current!.busy).toBe(false)
    }
    // Asked for in the same tick the shell said so, before the page has drawn again.
    desktop.tell(at('current'))
    await act(async () => {
      desktop.tell(at('checking'))
      await result.current!.check()
    })
    expect(desktop.update.check).not.toHaveBeenCalled()
    // Once it is over there is something to ask again, with a newer build ready as much as with none.
    for (const state of ['current', 'available', 'ready'] as const) {
      desktop.tell(at(state))
      await act(() => result.current!.check())
    }
    expect(desktop.update.check).toHaveBeenCalledTimes(3)
  })

  it('switches looking by itself off and on, opens the newer build’s page and restarts through the shell', async () => {
    const desktop = shell(at('ready'))
    const { result } = await updateIn(desktop)
    await act(() => result.current!.setAutomatic(false))
    expect(desktop.update.automatic).toHaveBeenLastCalledWith(false)
    expect(result.current!.status!.automatic).toBe(false)
    await act(() => result.current!.setAutomatic(true))
    expect(desktop.update.automatic).toHaveBeenLastCalledWith(true)
    expect(result.current!.status!.automatic).toBe(true)

    await act(() => result.current!.page())
    expect(desktop.update.page).toHaveBeenCalledTimes(1)
    await act(() => result.current!.restart())
    expect(desktop.update.restart).toHaveBeenCalledTimes(1)
  })

  it('stays busy while one press is out, though another was answered meanwhile', async () => {
    const desktop = shell()
    const asked = later<AppUpdateStatus>()
    desktop.update.check.mockReturnValueOnce(asked.promise)
    const { result } = await updateIn(desktop)
    let done!: Promise<void>
    act(() => {
      done = result.current!.check()
    })
    await act(() => result.current!.setAutomatic(false))
    expect(result.current!.busy).toBe(true)
    await act(async () => {
      asked.resolve(at('current', { automatic: false }))
      await done
    })
    expect(result.current!.busy).toBe(false)
  })

  it('says so when the shell does not answer, changes nothing, and clears it on the next press', async () => {
    const desktop = shell(at('current'))
    const { result } = await updateIn(desktop)
    desktop.update.check.mockRejectedValueOnce(new Error('no handler'))
    await act(() => result.current!.check())
    expect(result.current).toMatchObject({ busy: false, note: 'The app did not answer. Try again.', status: at('current') })
    await act(() => result.current!.check())
    expect(result.current).toMatchObject({ busy: false, note: null })
  })

  it('lives through a shell whose first answer never comes', async () => {
    const desktop = shell()
    desktop.update.status.mockRejectedValueOnce(new Error('gone'))
    const { result } = await updateIn(desktop)
    expect(result.current).toMatchObject({ status: null, busy: false, note: null })
    desktop.tell(at('current'))
    expect(result.current!.status!.state).toBe('current')
  })

  it('stops listening when the page lets it go', async () => {
    const desktop = shell()
    const { unmount } = await updateIn(desktop)
    expect(desktop.listening()).toBe(true)
    unmount()
    expect(desktop.stop).toHaveBeenCalledTimes(1)
    expect(desktop.listening()).toBe(false)
  })
})
