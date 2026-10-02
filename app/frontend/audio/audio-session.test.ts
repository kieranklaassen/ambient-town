import { describe, expect, it } from 'vitest'

import { preferPlaybackSession } from './audio-session'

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
