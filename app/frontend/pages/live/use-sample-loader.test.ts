import { afterEach, describe, expect, it, vi } from 'vitest'

import { UnreadableAudio } from '@/audio/audio-file'

import { fetchBytes } from './use-sample-loader'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

describe('fetching a sound’s bytes', () => {
  afterEach(() => {
    vi.unstubAllGlobals()
  })

  const answering = (answer: () => Promise<Response>) => vi.stubGlobal('fetch', vi.fn(answer))
  const refused = (status: number) => async () => new Response(null, { status })
  const offline = async () => Promise.reject(new TypeError('Failed to fetch'))

  it('gives the bytes of a file that is there', async () => {
    answering(async () => new Response(new Uint8Array([1, 2, 3])))
    expect(new Uint8Array(await fetchBytes('blob:pad.aif'))).toEqual(new Uint8Array([1, 2, 3]))
  })

  it('calls a file of a folder unreadable when it is no longer where it was', async () => {
    answering(offline)
    await expect(fetchBytes('blob:pad.aif')).rejects.toBeInstanceOf(UnreadableAudio)
    answering(refused(404))
    await expect(fetchBytes('blob:pad.aif')).rejects.toThrow('moved or deleted')
  })

  it('calls a file of the watched folder unreadable the same way: the shell answers 404 once it has gone', async () => {
    const watched = `/watched-folder/${'a'.repeat(32)}?v=1000-4000`
    answering(async () => new Response(new Uint8Array([4, 5])))
    expect(new Uint8Array(await fetchBytes(watched))).toEqual(new Uint8Array([4, 5]))
    answering(refused(404))
    await expect(fetchBytes(watched)).rejects.toBeInstanceOf(UnreadableAudio)
    answering(offline)
    await expect(fetchBytes(watched)).rejects.toThrow('moved or deleted')
  })

  it('calls a file of a folder unreadable when it goes while its bytes are read, and says nothing of one over the network', async () => {
    // The answer began well and its body broke off: the file was moved or deleted under the read.
    const cut = async () =>
      new Response(
        new ReadableStream({
          start(controller) {
            controller.enqueue(new Uint8Array([1, 2]))
            controller.error(new TypeError('network error'))
          },
        }),
      )
    answering(cut)
    const gone = fetchBytes('blob:pad.aif')
    await expect(gone).rejects.toBeInstanceOf(UnreadableAudio)
    await expect(gone).rejects.toThrow('moved or deleted')
    answering(cut)
    const dropped = fetchBytes('/rails/active_storage/blobs/ferry.mp3')
    await expect(dropped).rejects.toThrow('network error')
    await expect(dropped).rejects.not.toBeInstanceOf(UnreadableAudio)
  })

  it('says nothing of the file when the network or the server fails: it may be back in a moment', async () => {
    const library = '/rails/active_storage/blobs/ferry.mp3'
    answering(offline)
    const dropped = fetchBytes(library)
    await expect(dropped).rejects.toThrow('Failed to fetch')
    await expect(dropped).rejects.not.toBeInstanceOf(UnreadableAudio)
    for (const status of [401, 404, 500]) {
      answering(refused(status))
      const failed = fetchBytes(library)
      await expect(failed).rejects.toThrow(`Sample fetch failed (${status})`)
      await expect(failed).rejects.not.toBeInstanceOf(UnreadableAudio)
    }
  })
})
