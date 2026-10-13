import { describe, expect, it } from 'vitest'

import { NativeHostClient } from '@kieranklaassen/live-mix/native'
import { FAKE_HOST_ADDRESS, FakePluginHost } from '@kieranklaassen/live-mix/testing'

import {
  LINK_INPUT_PREFIX,
  hostReceivesLinkAudio,
  isLinkInputId,
  linkChannelPhrase,
  linkInputId,
  linkInputLabel,
  linkSenderLabel,
  openLinkReceiver,
  parseLinkInputId,
  sameLinkChannel,
} from './link-receive'

describe('a Link channel as an input device', () => {
  it('has an id built from its two names, the same in every session', () => {
    expect(linkInputId({ name: 'Main', peerName: 'Studio' })).toBe('link:Studio/Main')
    // The channel's id in the session is no part of it.
    expect(linkInputId({ id: 'ch-1', name: 'Main', peerName: 'Studio' } as never)).toBe('link:Studio/Main')
    expect(linkInputId({ name: 'Main', peerName: 'Studio' }).startsWith(LINK_INPUT_PREFIX)).toBe(true)
  })

  it('comes back out of its id as it went in, whatever is in the names', () => {
    for (const channel of [
      { name: 'Main', peerName: 'Studio' },
      { name: '1-Audio / Drums', peerName: 'Kieran’s MacBook Pro' },
      { name: 'a/b/c', peerName: 'x:y link:z' },
      { name: '100% wet', peerName: 'Studio on the laptop' },
      { name: 'ピアノ', peerName: 'Größe 🎹' },
      { name: '', peerName: '' },
      { name: 'Main', peerName: '' },
    ]) {
      const id = linkInputId(channel)
      expect(parseLinkInputId(id), id).toEqual(channel)
      expect(isLinkInputId(id), id).toBe(true)
      // One slash, between the two names: a name's own slashes are written out.
      expect(id.slice(LINK_INPUT_PREFIX.length).split('/')).toHaveLength(2)
    }
  })

  it('takes a name the encoder would refuse, with the broken character replaced', () => {
    const id = linkInputId({ name: 'Ma\uD800in', peerName: 'Studio' })
    expect(parseLinkInputId(id)).toEqual({ name: 'Ma\uFFFDin', peerName: 'Studio' })
  })

  it('leaves the broken character out where the browser has no toWellFormed', () => {
    const own = Object.getOwnPropertyDescriptor(String.prototype, 'toWellFormed')
    Reflect.deleteProperty(String.prototype, 'toWellFormed')
    try {
      const id = linkInputId({ name: 'Ma\uD800in', peerName: 'Stu\uDC00dio' })
      expect(parseLinkInputId(id)).toEqual({ name: 'Main', peerName: 'Studio' })
      // A whole pair is a character, and stays.
      expect(parseLinkInputId(linkInputId({ name: 'Drums \uD83E\uDD41', peerName: 'Studio' }))).toEqual({
        name: 'Drums \uD83E\uDD41',
        peerName: 'Studio',
      })
    } finally {
      if (own) Object.defineProperty(String.prototype, 'toWellFormed', own)
    }
  })

  it('names no channel for a device of the browser’s, or an id that is not whole', () => {
    for (const id of [null, undefined, '', 'default', 'a1b2c3d4e5', 'link:', 'link:Studio', 'link:a/b/c', 'link:%E0%A4%A/Main', 'Link:Studio/Main']) {
      expect(parseLinkInputId(id), String(id)).toBeNull()
      expect(isLinkInputId(id), String(id)).toBe(false)
    }
  })

  it('is the same channel when the two names are, whatever its id', () => {
    const main = { name: 'Main', peerName: 'Studio' }
    expect(sameLinkChannel(main, { id: 'ch-9', name: 'Main', peerName: 'Studio' } as never)).toBe(true)
    expect(sameLinkChannel(main, { name: 'Main', peerName: 'Ambient Town' })).toBe(false)
    expect(sameLinkChannel(main, { name: 'Drums', peerName: 'Studio' })).toBe(false)
  })

  it('is named by channel and then program, in a list and in a sentence', () => {
    expect(linkInputLabel({ name: 'Main', peerName: 'Studio' })).toBe('Link: Main (Studio)')
    expect(linkChannelPhrase({ name: 'Main', peerName: 'Studio' })).toBe('Main from Studio')
    // A program that gives no name.
    expect(linkInputLabel({ name: 'Main', peerName: '' })).toBe('Link: Main')
    expect(linkChannelPhrase({ name: 'Main', peerName: '' })).toBe('Main')
  })

  it('is named as its sender names it where it is announced, the program first', () => {
    expect(linkSenderLabel({ name: '1-Audio', peerName: 'Studio' })).toBe('Studio: 1-Audio')
    expect(linkSenderLabel({ name: '1-Audio', peerName: '' })).toBe('1-Audio')
  })
})

describe('what the plug-in host can do', () => {
  it('receives Link Audio only when it says so at hello', async () => {
    const host = new FakePluginHost()
    const client = await NativeHostClient.connect(FAKE_HOST_ADDRESS, { createSocket: host.createSocket })
    expect(hostReceivesLinkAudio(client)).toBe(true)
    // A host built before it could receive says nothing of it.
    Object.assign(client.info, { linkAudioReceive: undefined })
    expect(hostReceivesLinkAudio(client)).toBe(false)
    Object.assign(client.info, { linkAudioReceive: false })
    expect(hostReceivesLinkAudio(client)).toBe(false)
  })

  it('opens a receiver through the library, which refuses a host that cannot receive', async () => {
    const host = new FakePluginHost()
    const client = await NativeHostClient.connect(FAKE_HOST_ADDRESS, { createSocket: host.createSocket })
    Object.assign(client.info, { linkAudioReceive: false })
    const link = { available: true } as never
    await expect(openLinkReceiver({} as BaseAudioContext, client, link, 'ch-1')).rejects.toThrow(
      'too old to receive Link Audio',
    )
  })
})
