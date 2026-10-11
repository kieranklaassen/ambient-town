import { describe, expect, it } from 'vitest'

import { closeMicrophone, openMicrophone, preferPlaybackSession } from './audio-session'

describe('preferPlaybackSession', () => {
  it('asks Safari for the playback session, which the ring switch does not mute', () => {
    const nav = { audioSession: { type: 'auto' } }
    expect(preferPlaybackSession(nav)).toBe(true)
    expect(nav.audioSession.type).toBe('playback')
  })

  it('does nothing where the browser has no audio session', () => {
    expect(preferPlaybackSession({})).toBe(false)
    expect(preferPlaybackSession(null)).toBe(false)
  })

  it('leaves the sound as it is where the browser refuses the type', () => {
    const refusing = {
      audioSession: {
        get type() {
          return 'auto'
        },
        set type(_value: string) {
          throw new Error('not allowed')
        },
      },
    }
    expect(preferPlaybackSession(refusing)).toBe(false)
    // Or takes the write and keeps its own.
    const deaf = Object.freeze({ audioSession: Object.freeze({ type: 'ambient' }) })
    expect(preferPlaybackSession(deaf)).toBe(false)
  })
})

/** A microphone's stream as far as the session looks at it: its tracks, and whether they have ended. */
function microphone() {
  const track = {
    readyState: 'live',
    stop() {
      track.readyState = 'ended'
    },
  }
  return { track, stream: { getTracks: () => [track] } as unknown as MediaStream }
}

/**
 * Safari on an iPhone, as far as the session decides who gets a microphone:
 * one is refused under a session that cannot record, and `asked` is the
 * session each ask came under.
 */
function safari(type = 'auto') {
  const nav = { audioSession: { type } }
  const asked: string[] = []
  const opened: ReturnType<typeof microphone>[] = []
  const media = {
    getUserMedia: async (_constraints?: MediaStreamConstraints) => {
      asked.push(nav.audioSession.type)
      if (nav.audioSession.type !== 'auto' && nav.audioSession.type !== 'play-and-record') {
        throw new DOMException('AudioSession category is not compatible with audio capture.', 'InvalidStateError')
      }
      const made = microphone()
      opened.push(made)
      return made.stream
    },
  }
  return { nav, media, asked, opened }
}

describe('openMicrophone', () => {
  it('asks under the recording session where the page plays under playback, which has no microphone', async () => {
    const { nav, media, asked } = safari()
    preferPlaybackSession(nav)
    const stream = await openMicrophone({ audio: true }, media, nav)
    expect(asked).toEqual(['play-and-record'])
    expect(nav.audioSession.type).toBe('play-and-record')
    closeMicrophone(stream, nav)
  })

  it('goes back to playback when the microphone is closed', async () => {
    const { nav, media, opened } = safari()
    preferPlaybackSession(nav)
    const stream = await openMicrophone({ audio: true }, media, nav)
    closeMicrophone(stream, nav)
    expect(opened[0]!.track.readyState).toBe('ended')
    expect(nav.audioSession.type).toBe('playback')
  })

  it('goes back to what the session was where the page never asked for playback', async () => {
    const { nav, media } = safari('auto')
    const stream = await openMicrophone({ audio: true }, media, nav)
    expect(nav.audioSession.type).toBe('play-and-record')
    closeMicrophone(stream, nav)
    expect(nav.audioSession.type).toBe('auto')
  })

  it('goes back to playback when the microphone is refused, and says what the browser said', async () => {
    const { nav } = safari()
    preferPlaybackSession(nav)
    const refused = new DOMException('Permission denied', 'NotAllowedError')
    const media = { getUserMedia: () => Promise.reject(refused) }
    await expect(openMicrophone({ audio: true }, media, nav)).rejects.toBe(refused)
    expect(nav.audioSession.type).toBe('playback')
  })

  it('keeps the recording session until the last of two microphones is closed', async () => {
    const { nav, media } = safari()
    preferPlaybackSession(nav)
    const first = await openMicrophone({ audio: true }, media, nav)
    const second = await openMicrophone({ audio: true }, media, nav)
    closeMicrophone(first, nav)
    expect(nav.audioSession.type).toBe('play-and-record')
    closeMicrophone(second, nav)
    expect(nav.audioSession.type).toBe('playback')
  })

  it('keeps the recording session while a device is changed for another: the new one opens before the old one closes', async () => {
    const { nav, media, asked } = safari()
    preferPlaybackSession(nav)
    const first = await openMicrophone({ audio: true }, media, nav)
    const second = await openMicrophone({ audio: true }, media, nav)
    closeMicrophone(first, nav)
    expect(asked).toEqual(['play-and-record', 'play-and-record'])
    expect(nav.audioSession.type).toBe('play-and-record')
    closeMicrophone(second, nav)
  })

  it('does not hand the session back to playback under an open microphone', async () => {
    const { nav, media } = safari('auto')
    const stream = await openMicrophone({ audio: true }, media, nav)
    // The engine is started again, or a piece is woken: the microphone would end with a playback session.
    expect(preferPlaybackSession(nav)).toBe(false)
    expect(nav.audioSession.type).toBe('play-and-record')
    // Asked for meanwhile, it is what the session becomes once the microphone is closed.
    closeMicrophone(stream, nav)
    expect(nav.audioSession.type).toBe('playback')
  })

  it('does not count a microphone that ended by itself, or was stopped by other hands', async () => {
    const { nav, media, opened } = safari()
    preferPlaybackSession(nav)
    await openMicrophone({ audio: true }, media, nav)
    opened[0]!.track.stop()
    expect(preferPlaybackSession(nav)).toBe(true)
    expect(nav.audioSession.type).toBe('playback')
  })

  it('still goes back to playback after a microphone that ended by itself and one opened after it', async () => {
    const { nav, media, opened } = safari()
    preferPlaybackSession(nav)
    await openMicrophone({ audio: true }, media, nav)
    // Unplugged, or taken back by the person: nobody closed it, and the session is the recording one still.
    opened[0]!.track.stop()
    const next = await openMicrophone({ audio: true }, media, nav)
    expect(nav.audioSession.type).toBe('play-and-record')
    closeMicrophone(next, nav)
    expect(nav.audioSession.type).toBe('playback')
  })

  it('closes a stream it never opened without touching the session', () => {
    const { nav } = safari('playback')
    const { stream, track } = microphone()
    closeMicrophone(stream, nav)
    expect(track.readyState).toBe('ended')
    expect(nav.audioSession.type).toBe('playback')
  })

  it('leaves the session to Safari and asks once more where the recording session is refused too', async () => {
    const nav = { audioSession: { type: 'playback' } }
    const asked: string[] = []
    const made = microphone()
    const media = {
      getUserMedia: async () => {
        asked.push(nav.audioSession.type)
        if (nav.audioSession.type !== 'auto') throw new DOMException('Not now', 'InvalidStateError')
        return made.stream
      },
    }
    const stream = await openMicrophone({ audio: true }, media, nav)
    expect(asked).toEqual(['play-and-record', 'auto'])
    closeMicrophone(stream, nav)
    expect(nav.audioSession.type).toBe('playback')
  })

  it('asks once where the refusal is not the session\'s', async () => {
    const { nav } = safari('playback')
    let asks = 0
    const media = {
      getUserMedia: () => {
        asks += 1
        return Promise.reject(new DOMException('Nothing there', 'NotFoundError'))
      },
    }
    await expect(openMicrophone({ audio: true }, media, nav)).rejects.toMatchObject({ name: 'NotFoundError' })
    expect(asks).toBe(1)
  })

  it('is the browser\'s own ask where there is no audio session: once, and nothing else', async () => {
    let asks = 0
    const made = microphone()
    const media = {
      getUserMedia: async () => {
        asks += 1
        if (asks === 1) throw new DOMException('Not now', 'InvalidStateError')
        return made.stream
      },
    }
    await expect(openMicrophone({ audio: true }, media, {})).rejects.toMatchObject({ name: 'InvalidStateError' })
    expect(asks).toBe(1)
    const stream = await openMicrophone({ audio: true }, media, null)
    expect(stream).toBe(made.stream)
    closeMicrophone(stream, null)
    expect(made.track.readyState).toBe('ended')
  })
})
