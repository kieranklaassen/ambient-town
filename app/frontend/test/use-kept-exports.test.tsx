// @vitest-environment jsdom
//
// The exports an account keeps, as the page holds them: an export sent to
// the account when it is written, the lines that say where its files stand,
// the list, and what Save and the × do.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { ExportFile, ExportResult } from '@/pages/live/export-file'
import { DEFAULT_EXPORT_SETTINGS } from '@/pages/live/export-settings'
import { MEGABYTE, NoRoom, SLICE_BYTES, type KeptExport, type KeptExportsServer, type KeptList, type NewKeptExport } from '@/pages/live/kept-exports/server'
import { KEEP_SIGNED_OUT, useKeptExports } from '@/pages/live/kept-exports/use-kept-exports'
import { ServerError } from '@/pages/live/saved-sessions'
import { WrongOffset } from '@/pages/live/soundcloud/server'

afterEach(() => {
  cleanup()
  window.localStorage.clear()
})

const LIMITS = { files: 100, bytes: 5120 * MEGABYTE, fileBytes: 1200 * MEGABYTE }

/** A server that keeps what it is sent, and says of each export how much of it it has. */
function account() {
  const held = new Map<string, { announced: NewKeptExport; bytes: number }>()
  const slices: { uid: string; offset: number; size: number }[] = []
  const said = (uid: string): KeptExport => {
    const { announced, bytes } = held.get(uid)!
    return {
      uid,
      name: announced.name,
      format: announced.name.endsWith('.mp3') ? 'mp3' : 'wav',
      status: bytes >= announced.byteSize ? 'kept' : 'receiving',
      byteSize: announced.byteSize,
      bytesReceived: bytes,
      durationSec: announced.durationSec,
      lufs: announced.lufs,
      peakDb: announced.peakDb,
      piece: announced.piece,
      madeOn: announced.madeOn,
      keptAt: bytes >= announced.byteSize ? '2026-10-08T21:30:00Z' : null,
      url: `/exports/${uid}/audio`,
    }
  }
  const list = (): KeptList => {
    const exports = [...held.keys()].map(said).filter((kept) => kept.status === 'kept').reverse()
    return { exports, limits: LIMITS, used: { files: held.size, bytes: exports.reduce((sum, kept) => sum + kept.byteSize, 0) } }
  }
  const server = {
    list: vi.fn<KeptExportsServer['list']>(async () => list()),
    announce: vi.fn<KeptExportsServer['announce']>(async (file) => {
      if (!held.has(file.uid)) held.set(file.uid, { announced: file, bytes: 0 })
      return said(file.uid)
    }),
    sendSlice: vi.fn<KeptExportsServer['sendSlice']>(async (uid, offset, bytes) => {
      const entry = held.get(uid)!
      if (offset !== entry.bytes) throw new WrongOffset('Carry on from there.', entry.bytes)
      entry.bytes += bytes.size
      slices.push({ uid, offset, size: bytes.size })
      return said(uid)
    }),
    fetch: vi.fn<KeptExportsServer['fetch']>(async (kept, heard) => {
      heard?.(1)
      return new Blob([new Uint8Array(kept.byteSize)], { type: 'audio/wav' })
    }),
    remove: vi.fn<KeptExportsServer['remove']>(async (uid) => {
      held.delete(uid)
      return list()
    }),
  } satisfies KeptExportsServer
  return { server, held, slices }
}

function file(format: 'wav' | 'mp3', bytes: number): ExportFile {
  return { format, name: `Dusk.${format}`, blob: new Blob([new Uint8Array(bytes)]) }
}

function exportOf(...files: ExportFile[]): ExportResult {
  return {
    files,
    settings: DEFAULT_EXPORT_SETTINGS,
    durationSec: 61.5,
    fadeInLayers: 0,
    peak: 0.5,
    truePeak: 0.891,
    integratedLufs: -16.44,
    wave: [],
    autoGainDb: null,
    tookMs: 900,
    at: new Date('2026-10-08T21:29:00Z'),
    silentNote: null,
    listenNote: null,
  }
}

function mount(server: KeptExportsServer | null, signedIn = true) {
  let next = 0
  const save = vi.fn()
  const onSignedOut = vi.fn()
  const hook = renderHook(
    ({ who, shown }) =>
      useKeptExports({
        server,
        signedIn: who,
        madeOn: 'Mac app',
        shown,
        storage: window.localStorage,
        onSignedOut,
        save,
        newUid: () => `made-up-export-${++next}`,
      }),
    { initialProps: { who: signedIn, shown: false } },
  )
  return { ...hook, save, onSignedOut }
}

describe('useKeptExports', () => {
  it('sends an export to the account when it is written, one file after another, and says each is kept', async () => {
    const { server, held, slices } = account()
    const { result } = mount(server)
    expect(result.current.state).toBe('ready')

    act(() => result.current.exported(exportOf(file('wav', 2_000), file('mp3', 600)), 'Dusk'))
    await waitFor(() => expect(result.current.files.map((each) => each.state.kind)).toEqual(['kept', 'kept']))

    expect(server.announce.mock.calls.map(([announced]) => announced)).toEqual([
      { uid: 'made-up-export-1', name: 'Dusk.wav', contentType: 'audio/wav', byteSize: 2_000, durationSec: 61.5, lufs: -16.4, peakDb: -1, piece: 'Dusk', madeOn: 'Mac app' },
      { uid: 'made-up-export-2', name: 'Dusk.mp3', contentType: 'audio/mpeg', byteSize: 600, durationSec: 61.5, lufs: -16.4, peakDb: -1, piece: 'Dusk', madeOn: 'Mac app' },
    ])
    expect(slices).toEqual([
      { uid: 'made-up-export-1', offset: 0, size: 2_000 },
      { uid: 'made-up-export-2', offset: 0, size: 600 },
    ])
    expect([...held.values()].map((entry) => entry.bytes)).toEqual([2_000, 600])
    expect(result.current.sending).toBe(false)
    expect(result.current.canKeepLast).toBe(false)
  })

  it('sends a long file in slices of 8 MB, each at its offset', async () => {
    const { server, slices } = account()
    const { result } = mount(server)
    act(() => result.current.exported(exportOf(file('wav', SLICE_BYTES * 2 + 5)), null))
    await waitFor(() => expect(result.current.files[0]?.state.kind).toBe('kept'))
    expect(slices.map((slice) => [slice.offset, slice.size])).toEqual([
      [0, SLICE_BYTES],
      [SLICE_BYTES, SLICE_BYTES],
      [SLICE_BYTES * 2, 5],
    ])
  })

  it('carries on from the bytes the server has, and sends a slice the server fell over on again at half the size', async () => {
    const { server, held, slices } = account()
    const { result } = mount(server)
    const wav = file('wav', SLICE_BYTES + 100)
    // The server falls over on the first slice, twice; then the line holds.
    server.sendSlice.mockRejectedValueOnce(new ServerError('The server answered 502.', 502))
    server.sendSlice.mockRejectedValueOnce(new ServerError('The server could not be reached.', 0))
    act(() => result.current.exported(exportOf(wav), null))
    await waitFor(() => expect(result.current.files[0]?.state.kind).toBe('kept'))
    expect(slices[0]).toEqual({ uid: 'made-up-export-1', offset: 0, size: SLICE_BYTES / 4 })
    expect(held.get('made-up-export-1')!.bytes).toBe(SLICE_BYTES + 100)
  })

  it('says why a file was not kept, and Keep sends it again under the same id from where it stopped', async () => {
    const { server, held, slices } = account()
    const { result } = mount(server)
    const wav = file('wav', SLICE_BYTES + 100)
    // The first slice lands; the second is refused for want of room on the disk.
    server.sendSlice.mockImplementationOnce(async (uid, offset, bytes) => {
      held.get(uid)!.bytes += bytes.size
      slices.push({ uid, offset, size: bytes.size })
      return { ...(await server.announce(held.get(uid)!.announced)), status: 'receiving' }
    })
    server.sendSlice.mockRejectedValueOnce(new ServerError('The server could not keep the audio. Try again.', 507))
    act(() => result.current.exported(exportOf(wav), null))
    await waitFor(() => expect(result.current.files[0]?.state).toEqual({ kind: 'failed', error: 'The server could not keep the audio. Try again.' }))
    expect(result.current.canKeepLast).toBe(true)

    await act(() => result.current.keepLast())
    await waitFor(() => expect(result.current.files[0]?.state.kind).toBe('kept'))
    expect(server.announce).toHaveBeenCalledTimes(3)
    expect(server.announce.mock.calls.at(-1)![0].uid).toBe('made-up-export-1')
    // Only what the server lacked went the second time.
    expect(slices.at(-1)).toEqual({ uid: 'made-up-export-1', offset: SLICE_BYTES, size: 100 })
    expect(result.current.canKeepLast).toBe(false)
  })

  it('says the account has no room in the server’s own words', async () => {
    const { server } = account()
    server.announce.mockRejectedValueOnce(new NoRoom('Your account keeps 100 exports, which is all it has room for. Delete one first.', LIMITS, { files: 100, bytes: 9 }))
    const { result } = mount(server)
    act(() => result.current.exported(exportOf(file('wav', 2_000)), null))
    await waitFor(() => expect(result.current.files[0]?.state).toEqual({ kind: 'failed', error: 'Your account keeps 100 exports, which is all it has room for. Delete one first.' }))
  })

  it('sends nothing with keeping switched off, remembers the choice, and Keep sends the export that is here', async () => {
    const { server } = account()
    const { result, unmount } = mount(server)
    act(() => result.current.setKeeping(false))
    expect(result.current.state).toBe('off')
    act(() => result.current.exported(exportOf(file('wav', 2_000)), null))
    expect(result.current.files).toEqual([])
    expect(server.announce).not.toHaveBeenCalled()
    expect(result.current.canKeepLast).toBe(true)

    await act(() => result.current.keepLast())
    await waitFor(() => expect(result.current.files[0]?.state.kind).toBe('kept'))

    unmount()
    expect(mount(server).result.current.keeping).toBe(false)
  })

  it('sends nothing while nobody is signed in or there is no server, and says which', async () => {
    const { server } = account()
    const signedOut = mount(server, false)
    expect(signedOut.result.current.state).toBe('signed-out')
    act(() => signedOut.result.current.exported(exportOf(file('wav', 2_000)), null))
    expect(server.announce).not.toHaveBeenCalled()
    expect(signedOut.result.current.canKeepLast).toBe(false)
    await expect(signedOut.result.current.keepLast()).rejects.toMatchObject({ message: KEEP_SIGNED_OUT })

    const none = mount(null)
    expect(none.result.current.state).toBe('no-server')
    act(() => none.result.current.exported(exportOf(file('wav', 2_000)), null))
    expect(none.result.current.files).toEqual([])
  })

  it('tells the page when the server says nobody is signed in', async () => {
    const { server } = account()
    server.announce.mockRejectedValueOnce(new ServerError(KEEP_SIGNED_OUT, 401))
    const { result, onSignedOut } = mount(server)
    act(() => result.current.exported(exportOf(file('wav', 2_000)), null))
    await waitFor(() => expect(result.current.files[0]?.state.kind).toBe('failed'))
    expect(onSignedOut).toHaveBeenCalledOnce()
  })

  it('shows the lines of the newest export only, and none once another piece takes the field', async () => {
    const { server, held } = account()
    const { result } = mount(server)
    act(() => result.current.exported(exportOf(file('wav', 2_000)), 'Dusk'))
    act(() => result.current.exported(exportOf(file('mp3', 700)), 'Dusk'))
    await waitFor(() => expect(held.size).toBe(2))
    await waitFor(() => expect(result.current.files.map((each) => [each.name, each.state.kind])).toEqual([['Dusk.mp3', 'kept']]))
    // The first one went all the same.
    expect([...held.values()].map((entry) => entry.bytes)).toEqual([2_000, 700])

    act(() => result.current.forget())
    expect(result.current.files).toEqual([])
    expect(result.current.canKeepLast).toBe(false)
  })

  it('reads the list when its page is shown, and again when a file was kept', async () => {
    const { server } = account()
    const { result, rerender } = mount(server)
    expect(result.current.list).toBeNull()
    expect(server.list).not.toHaveBeenCalled()
    rerender({ who: true, shown: true })
    await waitFor(() => expect(result.current.list?.exports).toEqual([]))

    act(() => result.current.exported(exportOf(file('wav', 2_000)), 'Dusk'))
    await waitFor(() => expect(result.current.list?.exports.map((kept) => kept.name)).toEqual(['Dusk.wav']))
    expect(result.current.list?.used).toEqual({ files: 1, bytes: 2_000 })
  })

  it('says why the list could not be read, and has none to show once signed out', async () => {
    const { server } = account()
    server.list.mockRejectedValueOnce(new ServerError('The server could not be reached.', 0))
    const { result, rerender } = mount(server)
    rerender({ who: true, shown: true })
    await waitFor(() => expect(result.current.error).toBe('The server could not be reached.'))
    await act(() => result.current.refresh())
    expect(result.current.error).toBeNull()
    expect(result.current.list).not.toBeNull()

    rerender({ who: false, shown: true })
    await waitFor(() => expect(result.current.list).toBeNull())
  })

  it('fetches a kept file and hands it to the downloads under its own name, and deletes one from the list', async () => {
    const { server } = account()
    const { result, rerender, save } = mount(server)
    act(() => result.current.exported(exportOf(file('wav', 2_000)), 'Dusk'))
    rerender({ who: true, shown: true })
    await waitFor(() => expect(result.current.list?.exports).toHaveLength(1))

    await act(() => result.current.save('made-up-export-1'))
    expect(save).toHaveBeenCalledOnce()
    expect(save.mock.calls[0][0].size).toBe(2_000)
    expect(save.mock.calls[0][1]).toBe('Dusk.wav')
    expect(result.current.saving).toBeNull()

    await act(() => result.current.remove('made-up-export-1'))
    expect(result.current.list?.exports).toEqual([])
    // Its line under the exported files goes with it: the file is in no account now, and Keep would send it again.
    expect(result.current.files).toEqual([])
    expect(result.current.canKeepLast).toBe(true)
  })

  it('says why a save or a delete came to nothing', async () => {
    const { server } = account()
    const { result, rerender } = mount(server)
    act(() => result.current.exported(exportOf(file('wav', 2_000)), 'Dusk'))
    rerender({ who: true, shown: true })
    await waitFor(() => expect(result.current.list?.exports).toHaveLength(1))

    server.fetch.mockRejectedValueOnce(new ServerError('The file stopped arriving. Try again.', 0))
    await act(async () => {
      await result.current.save('made-up-export-1').catch(() => {})
    })
    expect(result.current.error).toBe('The file stopped arriving. Try again.')
    expect(result.current.saving).toBeNull()

    server.remove.mockRejectedValueOnce(new ServerError('That export is not in your account. It may have been deleted already.', 404))
    await act(async () => {
      await result.current.remove('made-up-export-1').catch(() => {})
    })
    expect(result.current.error).toBe('That export is not in your account. It may have been deleted already.')
  })
})
