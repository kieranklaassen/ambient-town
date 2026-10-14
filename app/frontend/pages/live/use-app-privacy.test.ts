// @vitest-environment jsdom

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { AppPrivacyStatus, DesktopPrivacy } from './app-privacy'
import { useAppPrivacy } from './use-app-privacy'

afterEach(cleanup)

const UNASKED: AppPrivacyStatus = { microphone: 'unasked', files: 'unknown', error: null }
const ALLOWED: AppPrivacyStatus = { microphone: 'allowed', files: 'unknown', error: null }
const REFUSED: AppPrivacyStatus = { microphone: 'refused', files: 'refused', error: null }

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
function shell(first: AppPrivacyStatus = UNASKED) {
  let listener: ((status: AppPrivacyStatus) => void) | null = null
  const stop = vi.fn(() => {
    listener = null
  })
  const privacy = {
    status: vi.fn<DesktopPrivacy['status']>(() => Promise.resolve(first)),
    look: vi.fn<DesktopPrivacy['look']>(() => Promise.resolve(first)),
    ask: vi.fn<DesktopPrivacy['ask']>(() => Promise.resolve(ALLOWED)),
    reopen: vi.fn<DesktopPrivacy['reopen']>(() => Promise.resolve(first)),
    onChange: vi.fn((next: (status: AppPrivacyStatus) => void) => {
      listener = next
      return stop
    }),
  }
  return { privacy, stop, tell: (status: AppPrivacyStatus) => act(() => listener?.(status)), listening: () => listener !== null }
}

async function privacyIn(desktop: ReturnType<typeof shell>) {
  const hook = renderHook(() => useAppPrivacy(() => desktop.privacy))
  await act(async () => {})
  return hook
}

describe('useAppPrivacy', () => {
  it('is null where there is no Mac to allow the app anything', () => {
    const { result } = renderHook(() => useAppPrivacy(() => null))
    expect(result.current).toBeNull()
  })

  it('asks the shell how things stand, and listens until the page goes', async () => {
    const desktop = shell(REFUSED)
    const { result, unmount } = await privacyIn(desktop)
    expect(result.current?.status).toEqual(REFUSED)
    expect(result.current?.busy).toBe(false)
    expect(desktop.listening()).toBe(true)
    unmount()
    expect(desktop.stop).toHaveBeenCalledTimes(1)
  })

  it('follows what the shell tells it: the person came back from System Settings', async () => {
    const desktop = shell(REFUSED)
    const { result } = await privacyIn(desktop)
    desktop.tell(ALLOWED)
    expect(result.current?.status).toEqual(ALLOWED)
  })

  it('keeps what the shell told it over an older answer to its first question', async () => {
    const desktop = shell()
    const first = later<AppPrivacyStatus>()
    desktop.privacy.status.mockReturnValueOnce(first.promise)
    const { result } = await privacyIn(desktop)
    desktop.tell(ALLOWED)
    await act(async () => first.resolve(UNASKED))
    expect(result.current?.status).toEqual(ALLOWED)
  })

  it('hands a press to the shell, is busy while the Mac’s dialog is up, and shows the answer', async () => {
    const desktop = shell()
    const answer = later<AppPrivacyStatus>()
    desktop.privacy.ask.mockReturnValueOnce(answer.promise)
    const { result } = await privacyIn(desktop)

    let asked!: Promise<void>
    act(() => {
      asked = result.current!.ask('microphone')
    })
    expect(desktop.privacy.ask).toHaveBeenCalledWith('microphone')
    expect(result.current?.busy).toBe(true)

    await act(async () => {
      answer.resolve(ALLOWED)
      await asked
    })
    expect(result.current?.busy).toBe(false)
    expect(result.current?.status).toEqual(ALLOWED)
  })

  it('looks again and reopens through the shell', async () => {
    const desktop = shell(REFUSED)
    const { result } = await privacyIn(desktop)
    await act(() => result.current!.look())
    await act(() => result.current!.reopen())
    expect(desktop.privacy.look).toHaveBeenCalledTimes(1)
    expect(desktop.privacy.reopen).toHaveBeenCalledTimes(1)
  })

  it('says so when the shell does not answer a press, and no more at the next one', async () => {
    const desktop = shell(REFUSED)
    desktop.privacy.ask.mockRejectedValueOnce(new Error('no handler'))
    const { result } = await privacyIn(desktop)
    await act(() => result.current!.ask('files'))
    expect(result.current?.note).toBe('The app did not answer. Try again.')
    expect(result.current?.status).toEqual(REFUSED)
    await act(() => result.current!.ask('files'))
    expect(result.current?.note).toBeNull()
  })

  it('leaves what the shell said meanwhile over the answer to a press made before it', async () => {
    const desktop = shell(REFUSED)
    const answer = later<AppPrivacyStatus>()
    desktop.privacy.look.mockReturnValueOnce(answer.promise)
    const { result } = await privacyIn(desktop)
    let looked!: Promise<void>
    act(() => {
      looked = result.current!.look()
    })
    desktop.tell(ALLOWED)
    await act(async () => {
      answer.resolve(REFUSED)
      await looked
    })
    expect(result.current?.status).toEqual(ALLOWED)
  })
})
