// @vitest-environment jsdom
//
// The account's library as the page holds it: the list the page was served
// or asked for, what Upload and the × do to it, and what it says where
// nobody is signed in or there is no server.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { LIBRARY_UNAVAILABLE, useAccountLibrary, type LibraryServer } from '@/pages/live/account-library'
import { ServerError } from '@/pages/live/saved-sessions'
import type { SampleItem } from '@/pages/live/sample-library'

afterEach(cleanup)

const RAIN: SampleItem = { id: 12, name: 'Rain', url: '/library/12/audio' }
const BELL: SampleItem = { id: 13, name: 'Bell', url: '/library/13/audio' }

/** A server that keeps a list, and answers each change with the list as it then stands. */
function library(start: SampleItem[] = []) {
  let kept = [...start]
  const server = {
    list: vi.fn<LibraryServer['list']>(async () => [...kept]),
    add: vi.fn<LibraryServer['add']>(async (name) => {
      kept = [{ id: 20 + kept.length, name, url: `/library/${20 + kept.length}/audio` }, ...kept]
      return [...kept]
    }),
    remove: vi.fn<LibraryServer['remove']>(async (id) => {
      kept = kept.filter((sample) => sample.id !== id)
      return [...kept]
    }),
  } satisfies LibraryServer
  return { server, put: (next: SampleItem[]) => (kept = [...next]) }
}

const FILE = new File([new Uint8Array(8)], 'bell.wav', { type: 'audio/wav' })

describe('useAccountLibrary', () => {
  it('shows a page of the site the list it was served, and asks nothing at first', () => {
    const { server } = library([RAIN])
    const served = [RAIN]
    const { result } = renderHook(() => useAccountLibrary({ served, server, signedIn: true, hosted: true }))
    expect(result.current.samples).toEqual([RAIN])
    expect(result.current.state).toBe('ready')
    expect(server.list).not.toHaveBeenCalled()
  })

  it('asks for the list in the desktop app once someone is signed in, and has none to show signed out', async () => {
    const { server } = library([RAIN])
    const served: SampleItem[] = []
    const { result, rerender } = renderHook(({ signedIn }) => useAccountLibrary({ served, server, signedIn, hosted: false }), {
      initialProps: { signedIn: false },
    })
    expect(result.current.samples).toEqual([])
    expect(result.current.state).toBe('signed-out')
    expect(server.list).not.toHaveBeenCalled()

    rerender({ signedIn: true })
    await waitFor(() => expect(result.current.samples).toEqual([RAIN]))
    expect(result.current.state).toBe('ready')

    rerender({ signedIn: false })
    await waitFor(() => expect(result.current.samples).toEqual([]))
  })

  it('reads the list again when asked, which is how a sound added on another machine turns up', async () => {
    const { server, put } = library([RAIN])
    const served = [RAIN]
    const { result } = renderHook(() => useAccountLibrary({ served, server, signedIn: true, hosted: true }))
    put([BELL, RAIN])
    act(() => result.current.refresh())
    await waitFor(() => expect(result.current.samples).toEqual([BELL, RAIN]))
  })

  it('keeps the list it has when the server cannot be reached', async () => {
    const { server } = library([RAIN])
    server.list.mockRejectedValueOnce(new ServerError('The server could not be reached.', 0))
    const served = [RAIN]
    const { result } = renderHook(() => useAccountLibrary({ served, server, signedIn: true, hosted: true }))
    act(() => result.current.refresh())
    await waitFor(() => expect(server.list).toHaveBeenCalledOnce())
    expect(result.current.samples).toEqual([RAIN])
    expect(result.current.error).toBeNull()
  })

  it('adds a file and deletes a sound, and shows the list as the server then has it', async () => {
    const { server } = library([RAIN])
    const served = [RAIN]
    const { result } = renderHook(() => useAccountLibrary({ served, server, signedIn: true, hosted: true }))
    await act(() => result.current.add('Bell', FILE))
    expect(server.add).toHaveBeenCalledExactlyOnceWith('Bell', FILE)
    expect(result.current.samples.map((sample) => sample.name)).toEqual(['Bell', 'Rain'])
    expect(result.current.busy).toBe(false)

    await act(() => result.current.remove(12))
    expect(result.current.samples.map((sample) => sample.name)).toEqual(['Bell'])
  })

  it('says why the server refused a file, to whoever asked and on the page, until the next try', async () => {
    const { server } = library()
    server.add.mockRejectedValueOnce(new ServerError('Audio file must be an audio file', 422))
    const served: SampleItem[] = []
    const { result } = renderHook(() => useAccountLibrary({ served, server, signedIn: true, hosted: true }))
    let refused: unknown
    await act(async () => {
      refused = await result.current.add('x', FILE).catch((error: unknown) => error)
    })
    expect((refused as Error).message).toBe('Audio file must be an audio file')
    expect(result.current.error).toBe('Audio file must be an audio file')
    expect(result.current.samples).toEqual([])

    await act(() => result.current.add('Bell', FILE))
    expect(result.current.error).toBeNull()
  })

  it('takes the list a page is served afresh over the one it had asked for', async () => {
    const { server } = library([RAIN])
    const { result, rerender } = renderHook(({ served }) => useAccountLibrary({ served, server, signedIn: true, hosted: true }), {
      initialProps: { served: [RAIN] },
    })
    await act(() => result.current.add('Bell', FILE))
    expect(result.current.samples).toHaveLength(2)
    // The page was visited again (signed in as someone else, say): what it was served is the newer word.
    rerender({ served: [BELL] })
    expect(result.current.samples).toEqual([BELL])
  })

  it('has no library where the page has no server, and says so to whoever tries', async () => {
    const served: SampleItem[] = []
    const { result } = renderHook(() => useAccountLibrary({ served, server: null, signedIn: false, hosted: false }))
    expect(result.current.state).toBe('no-server')
    await expect(result.current.add('Bell', FILE)).rejects.toMatchObject({ message: LIBRARY_UNAVAILABLE['no-server'] })
  })
})
