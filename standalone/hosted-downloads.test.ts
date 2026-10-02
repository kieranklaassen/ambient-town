// @vitest-environment jsdom
//
// The hosted page's save bridge: what a download click becomes when the page
// has the host's `downloads` capability, and that nothing changes without it.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { archiveName, installHostedDownloads } from './hosted-downloads'

interface Saved {
  filename: string
  data: Blob
}

const createObjectURL = URL.createObjectURL
const revokeObjectURL = URL.revokeObjectURL
const click = HTMLAnchorElement.prototype.click

/** Clicks a download link at `blob`, as the app's save does. */
function download(name: string, blob: Blob): void {
  const link = document.createElement('a')
  link.href = URL.createObjectURL(blob)
  link.download = name
  link.click()
}

const settle = async (): Promise<void> => {
  for (let i = 0; i < 5; i += 1) await new Promise((resolve) => setTimeout(resolve, 0))
}

beforeEach(() => {
  let next = 0
  // jsdom has no object URLs of its own.
  URL.createObjectURL = () => `blob:test/${(next += 1)}`
  URL.revokeObjectURL = () => {}
})

afterEach(() => {
  URL.createObjectURL = createObjectURL
  URL.revokeObjectURL = revokeObjectURL
  HTMLAnchorElement.prototype.click = click
  delete (window as { claude?: unknown }).claude
  vi.restoreAllMocks()
})

function host(save: (request: Saved) => Promise<unknown>): void {
  ;(window as { claude?: unknown }).claude = { use: async () => ({ save }) }
  installHostedDownloads()
}

describe('installHostedDownloads', () => {
  it('names the zip after the first of the files it holds', () => {
    expect(archiveName(['ambient-town-2026-10-02-0712.wav', 'ambient-town-2026-10-02-0712.mp3'])).toBe(
      'ambient-town-2026-10-02-0712.zip',
    )
  })

  it('offers one file the host does not take inside a zip', async () => {
    const saved: Saved[] = []
    host(async (request) => void saved.push(request))
    download('piece.wav', new Blob(['RIFF']))
    await settle()
    expect(saved.map((request) => request.filename)).toEqual(['piece.zip'])
    expect(saved[0].data.type).toBe('application/zip')
  })

  it('offers a file the host takes as it is', async () => {
    const saved: Saved[] = []
    host(async (request) => void saved.push(request))
    const blob = new Blob(['{}'])
    download('piece.json', blob)
    await settle()
    expect(saved).toEqual([{ filename: 'piece.json', data: blob }])
  })

  it('hands a session over as the zip it already is', async () => {
    const saved: Saved[] = []
    host(async (request) => void saved.push(request))
    download('Rain study.ambient', new Blob(['PK\u0003\u0004session']))
    await settle()
    expect(saved.map((request) => request.filename)).toEqual(['Rain study.zip'])
    expect(await saved[0].data.text()).toBe('PK\u0003\u0004session')
  })

  it('puts files asked for together into one zip under one prompt', async () => {
    const saved: Saved[] = []
    host(async (request) => void saved.push(request))
    download('piece.wav', new Blob(['RIFF....']))
    download('piece.mp3', new Blob(['ID3']))
    await settle()
    expect(saved.map((request) => request.filename)).toEqual(['piece.zip'])
    const bytes = new Uint8Array(await saved[0].data.arrayBuffer())
    const text = new TextDecoder().decode(bytes)
    expect(text).toContain('piece.wav')
    expect(text).toContain('piece.mp3')
    // Two entries in the end record.
    expect(new DataView(bytes.buffer).getUint16(bytes.length - 22 + 10, true)).toBe(2)
  })

  it('keeps a later save waiting until the prompt before it is answered', async () => {
    const order: string[] = []
    let answer: () => void = () => {}
    host(async (request) => {
      order.push(`asked ${request.filename}`)
      if (order.length === 1) await new Promise<void>((resolve) => (answer = resolve))
      order.push(`answered ${request.filename}`)
    })
    download('first.wav', new Blob(['a']))
    await settle()
    download('second.wav', new Blob(['b']))
    await settle()
    expect(order).toEqual(['asked first.zip'])
    answer()
    await settle()
    expect(order).toEqual(['asked first.zip', 'answered first.zip', 'asked second.zip', 'answered second.zip'])
  })

  it('carries on after a prompt is declined', async () => {
    const saved: string[] = []
    let first = true
    host(async (request) => {
      if (first) {
        first = false
        throw { code: 'declined' }
      }
      saved.push(request.filename)
    })
    download('first.wav', new Blob(['a']))
    await settle()
    download('second.wav', new Blob(['b']))
    await settle()
    expect(saved).toEqual(['second.zip'])
  })

  it('leaves a plain page alone', () => {
    installHostedDownloads()
    expect(HTMLAnchorElement.prototype.click).toBe(click)
  })
})
