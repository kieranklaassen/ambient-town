// What plays on the public pages, against a stand-in for the audio element: it keeps the
// source, the time and whether it is paused, and says what an element says only when a test
// tells it to.

import { describe, expect, it } from 'vitest'

import { PLACE } from '@/lib/place'

import type { PublicPiece } from './piece'
import { createPlayback } from './playback'

class StandIn extends EventTarget {
  currentTime = 0
  duration = NaN
  paused = true
  #src = ''

  get src() {
    return this.#src
  }

  /** A new source starts paused, as an element's does. */
  set src(source: string) {
    this.#src = source
    this.paused = true
  }

  /** What the browser would refuse a play with. */
  refusal: Error | null = null

  play(): Promise<void> {
    if (this.refusal) return Promise.reject(this.refusal)
    this.paused = false
    return Promise.resolve()
  }

  pause() {
    this.paused = true
  }

  says(event: string) {
    this.dispatchEvent(new Event(event))
  }
}

function piece(slug: string, durationSec = 200): PublicPiece {
  return {
    slug,
    title: slug,
    by: 'Ada',
    durationSec,
    publishedOn: '7 October 2026',
    wave: [],
    tags: [],
    description: '',
    path: `${PLACE.path}/${slug}`,
    kind: 'audio',
    audio: `${PLACE.path}/${slug}/audio`,
    file: null,
    cover: null,
    coverSmall: null,
  }
}

function playing() {
  const sound = new StandIn()
  const playback = createPlayback()
  playback.attach(sound)
  return { sound, playback }
}

const [first, second, third] = [piece('first'), piece('second'), piece('third')]
const list = [first, second, third]

describe('play and pause', () => {
  it('plays a piece from its audio address, pauses it on a second press, and moves to another piece', () => {
    const { sound, playback } = playing()
    expect(playback.playing()).toEqual({ piece: null, status: 'stopped', failed: false })

    playback.toggle(first, list)
    expect(sound.src).toBe(first.audio)
    expect(sound.paused).toBe(false)
    expect(playback.playing().piece).toBe(first)

    playback.toggle(first, list)
    expect(sound.paused).toBe(true)
    expect(sound.src).toBe(first.audio)
    expect(playback.playing().status).toBe('stopped')

    playback.toggle(second, list)
    expect(sound.src).toBe(second.audio)
    expect(sound.paused).toBe(false)
    expect(playback.playing().piece).toBe(second)
  })

  it('carries on from where it was paused, without loading the piece again', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    sound.currentTime = 31
    playback.toggle(first, list)

    sound.src = 'left alone'
    playback.toggle(first, list)

    expect(sound.src).toBe('left alone')
    expect(sound.currentTime).toBe(31)
    expect(sound.paused).toBe(false)
  })

  it('is loading from the press until the element says it plays', () => {
    const { sound, playback } = playing()

    playback.toggle(first, list)
    expect(playback.playing().status).toBe('loading')

    sound.says('playing')
    expect(playback.playing().status).toBe('playing')
  })

  it('shows itself stopped when the element is paused from outside the page, playing or still loading', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    sound.says('playing')

    sound.pause()
    sound.says('pause')
    expect(playback.playing().status).toBe('stopped')

    playback.toggle(first, list)
    expect(playback.playing().status).toBe('loading')
    sound.pause()
    sound.says('pause')
    expect(playback.playing().status).toBe('stopped')
  })

  it('stops showing that it loads when the browser will not play', async () => {
    const { sound, playback } = playing()
    sound.refusal = Object.assign(new Error('not allowed'), { name: 'NotAllowedError' })

    playback.toggle(first, list)
    expect(playback.playing().status).toBe('loading')
    await Promise.resolve()
    await Promise.resolve()

    expect(playback.playing()).toEqual({ piece: first, status: 'stopped', failed: false })
  })

  it('tells whoever listens of each change, and hands back the same state until one', () => {
    const { sound, playback } = playing()
    let told = 0
    const stop = playback.subscribe(() => (told += 1))
    const before = playback.playing()
    expect(playback.playing()).toBe(before)

    playback.toggle(first, list)
    expect(told).toBeGreaterThan(0)
    expect(playback.playing()).not.toBe(before)

    stop()
    const then = told
    sound.says('playing')
    expect(told).toBe(then)
  })

  it('is told nothing by a word from the element that changes nothing', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    sound.says('playing')
    let told = 0
    playback.subscribe(() => (told += 1))
    const before = playback.playing()

    // The element says it plays again after every seek and every wait for more of the file.
    sound.says('playing')
    expect(told).toBe(0)
    expect(playback.playing()).toBe(before)
  })
})

describe('seeking', () => {
  it('goes to a part of the length: the server’s until the element knows its own', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)

    playback.seek(first, 0.75)
    expect(sound.currentTime).toBe(150)
    expect(playback.length()).toBe(200)

    sound.duration = 180
    sound.says('loadedmetadata')
    playback.seek(first, 0.75)
    expect(sound.currentTime).toBe(135)
    expect(playback.length()).toBe(180)
  })

  it('leaves a paused piece paused', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    playback.toggle(first, list)

    playback.seek(first, 0.5)

    expect(sound.currentTime).toBe(100)
    expect(sound.paused).toBe(true)
  })

  it('loads a piece that is not loaded and plays it from the point asked for', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)

    playback.seek(second, 0.5, list)

    expect(sound.src).toBe(second.audio)
    expect(sound.currentTime).toBe(100)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: second, status: 'loading', failed: false })
    expect(playback.seconds()).toBe(100)
  })

  it('starts at the point asked for once the element knows the file, whatever it did with the time before', () => {
    const { sound, playback } = playing()
    playback.seek(first, 0.5, list)
    // A browser that drops a time set before it has read the file.
    sound.currentTime = 0
    expect(playback.seconds()).toBe(100)

    sound.duration = 200
    sound.says('loadedmetadata')

    expect(sound.currentTime).toBe(100)
  })

  it('moves by seconds and stays inside the piece', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    sound.duration = 200
    sound.says('loadedmetadata')

    playback.move(5)
    expect(sound.currentTime).toBe(5)
    playback.move(-30)
    expect(sound.currentTime).toBe(0)
    playback.seek(first, 1)
    expect(sound.currentTime).toBe(200)
    playback.move(5)
    expect(sound.currentTime).toBe(200)
  })
})

describe('the end of a piece', () => {
  it('plays the next row of the list it was started from, and stops after the last', () => {
    const { sound, playback } = playing()
    playback.toggle(second, list)
    sound.says('playing')

    sound.says('ended')
    expect(sound.src).toBe(third.audio)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: third, status: 'loading', failed: false })

    sound.says('playing')
    sound.paused = true
    sound.says('ended')
    expect(sound.src).toBe(third.audio)
    expect(playback.playing()).toEqual({ piece: third, status: 'stopped', failed: false })
  })

  it('goes by the list the piece was started from, not one handed in later', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    // The same piece's own page pauses and plays it with a list of one.
    playback.toggle(first, [first])
    playback.toggle(first, [first])

    sound.says('ended')

    expect(sound.src).toBe(second.audio)
  })

  it('stops when the piece was started alone', () => {
    const { sound, playback } = playing()
    playback.toggle(first, [first])
    sound.says('playing')

    sound.paused = true
    sound.says('ended')

    expect(sound.src).toBe(first.audio)
    expect(playback.playing()).toEqual({ piece: first, status: 'stopped', failed: false })
  })
})

describe('a playable piece, which has no audio and is played on its own page', () => {
  const live: PublicPiece = { ...piece('live'), kind: 'playable', audio: null, file: `${PLACE.path}/live/piece` }

  it('is not loaded by a play or a seek, and leaves what plays as it was', () => {
    const { sound, playback } = playing()
    playback.toggle(first, [first, live])
    sound.says('playing')
    const before = playback.playing()

    playback.toggle(live, [first, live])
    playback.seek(live, 0.5, [first, live])

    expect(sound.src).toBe(first.audio)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toBe(before)
  })

  it('is passed over when the piece before it ends: the next row with audio plays', () => {
    const { sound, playback } = playing()
    playback.toggle(first, [first, live, third])
    sound.says('playing')

    sound.says('ended')

    expect(sound.src).toBe(third.audio)
    expect(playback.playing()).toEqual({ piece: third, status: 'loading', failed: false })
  })

  it('ends the list when nothing with audio comes after', () => {
    const { sound, playback } = playing()
    playback.toggle(first, [first, live])
    sound.says('playing')

    sound.paused = true
    sound.says('ended')

    expect(sound.src).toBe(first.audio)
    expect(playback.playing()).toEqual({ piece: first, status: 'stopped', failed: false })
  })
})

describe('a playable piece with audio beside it, which is played from that audio as an audio piece is', () => {
  const live: PublicPiece = { ...piece('live'), kind: 'playable', audio: null, file: `${PLACE.path}/live/piece` }
  const both: PublicPiece = { ...piece('both', 245), kind: 'playable', file: `${PLACE.path}/both/piece` }

  it('is loaded from its audio and played by a play, and paused by a second press', () => {
    const { sound, playback } = playing()

    playback.toggle(both, [first, both])
    expect(sound.src).toBe(both.audio)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: both, status: 'loading', failed: false })
    expect(playback.length()).toBe(245)

    sound.says('playing')
    playback.toggle(both, [first, both])
    expect(sound.paused).toBe(true)
    expect(sound.src).toBe(both.audio)
    expect(playback.playing()).toEqual({ piece: both, status: 'stopped', failed: false })
  })

  it('is loaded and played from the point of a seek when it is not what plays', () => {
    const { sound, playback } = playing()
    playback.toggle(first, [first, both])

    playback.seek(both, 0.2, [first, both])

    expect(sound.src).toBe(both.audio)
    expect(sound.currentTime).toBe(49)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: both, status: 'loading', failed: false })
  })

  it('plays when the piece before it ends, and the playable piece with no audio is still passed over on the way to it', () => {
    const { sound, playback } = playing()
    playback.toggle(first, [first, live, both, third])
    sound.says('playing')

    sound.says('ended')

    expect(sound.src).toBe(both.audio)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: both, status: 'loading', failed: false })
  })

  it('is followed by the next row with audio when it ends, and ends the list when it is the last with any', () => {
    const { sound, playback } = playing()
    playback.toggle(both, [both, live, third])
    sound.says('playing')
    sound.says('ended')
    expect(sound.src).toBe(third.audio)
    expect(playback.playing()).toEqual({ piece: third, status: 'loading', failed: false })

    playback.toggle(both, [first, both, live])
    sound.says('playing')
    sound.paused = true
    sound.says('ended')
    expect(sound.src).toBe(both.audio)
    expect(playback.playing()).toEqual({ piece: both, status: 'stopped', failed: false })
  })

  it('stops at its end when it was started alone, as from its own page', () => {
    const { sound, playback } = playing()
    playback.toggle(both, [both])
    sound.says('playing')

    sound.paused = true
    sound.says('ended')

    expect(sound.src).toBe(both.audio)
    expect(playback.playing()).toEqual({ piece: both, status: 'stopped', failed: false })
  })

  it('is taken over at its second when it was started on the browser’s own control', () => {
    const { sound, playback } = playing()

    playback.adopt(both, 42, true)

    expect(sound.src).toBe(both.audio)
    expect(sound.currentTime).toBe(42)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: both, status: 'loading', failed: false })
  })
})

describe('pausing for something else that is about to sound', () => {
  it('pauses what plays, and what still loads, and keeps the piece where it was', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    playback.pause()
    expect(sound.paused).toBe(true)
    expect(playback.playing()).toEqual({ piece: first, status: 'stopped', failed: false })

    playback.toggle(first, list)
    sound.says('playing')
    sound.currentTime = 12
    playback.pause()
    expect(sound.paused).toBe(true)
    expect(sound.src).toBe(first.audio)
    expect(playback.seconds()).toBe(12)
  })

  it('tells nobody anything when nothing plays', () => {
    const { playback } = playing()
    let told = 0
    playback.subscribe(() => void (told += 1))

    playback.pause()
    playback.toggle(first, list)
    playback.toggle(first, list)
    const after = told
    playback.pause()

    expect(told).toBe(after)
  })
})

describe('a piece that was deleted', () => {
  it('stops if it is the one loaded, and nothing is loaded in its place', () => {
    const { sound, playback } = playing()
    playback.toggle(second, list)
    sound.says('playing')
    let told = 0
    playback.subscribe(() => (told += 1))

    playback.drop(second)

    expect(sound.paused).toBe(true)
    expect(playback.playing()).toEqual({ piece: null, status: 'stopped', failed: false })
    expect(told).toBe(1)
    // What the element says of the pause that followed is no news.
    sound.says('pause')
    expect(told).toBe(1)
  })

  it('leaves another piece playing, and is passed over when that one ends', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    sound.says('playing')
    let told = 0
    playback.subscribe(() => (told += 1))

    playback.drop(second)

    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: first, status: 'playing', failed: false })
    expect(told).toBe(0)

    sound.says('ended')
    expect(sound.src).toBe(third.audio)
  })
})

describe('a piece that cannot be played', () => {
  it('says so, and leaves the others playable', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)

    sound.says('error')
    expect(playback.playing()).toEqual({ piece: first, status: 'stopped', failed: true })
    expect(sound.src).toBe(first.audio)

    playback.toggle(third, list)
    expect(sound.src).toBe(third.audio)
    expect(playback.playing()).toEqual({ piece: third, status: 'loading', failed: false })
  })

  it('is tried again by its own play', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    sound.says('error')
    sound.src = ''

    playback.toggle(first)

    expect(sound.src).toBe(first.audio)
    expect(playback.playing()).toEqual({ piece: first, status: 'loading', failed: false })
  })

  it('is passed over when the piece before it ended: the row after is tried, once a row, to the end of the list', () => {
    const { sound, playback } = playing()
    playback.toggle(first, list)
    sound.says('playing')
    sound.says('ended')
    expect(sound.src).toBe(second.audio)

    sound.says('error')
    expect(sound.src).toBe(third.audio)
    expect(playback.playing()).toEqual({ piece: third, status: 'loading', failed: false })

    sound.says('error')
    expect(sound.src).toBe(third.audio)
    expect(playback.playing()).toEqual({ piece: third, status: 'stopped', failed: true })
  })
})

describe('a piece started on the browser’s own control', () => {
  it('is taken over at its second, playing if it was playing', () => {
    const { sound, playback } = playing()

    playback.adopt(first, 42, true)

    expect(sound.src).toBe(first.audio)
    expect(sound.currentTime).toBe(42)
    expect(sound.paused).toBe(false)
    expect(playback.playing()).toEqual({ piece: first, status: 'loading', failed: false })
  })

  it('is taken over paused if it was paused, and ends alone', () => {
    const { sound, playback } = playing()

    playback.adopt(first, 42, false)

    expect(sound.src).toBe(first.audio)
    expect(sound.currentTime).toBe(42)
    expect(sound.paused).toBe(true)
    expect(playback.playing()).toEqual({ piece: first, status: 'stopped', failed: false })

    playback.toggle(first, list)
    sound.says('ended')
    expect(sound.src).toBe(first.audio)
  })
})

describe('let go of the element', () => {
  it('hears nothing more from it', () => {
    const sound = new StandIn()
    const playback = createPlayback()
    const letGo = playback.attach(sound)
    playback.toggle(first, list)

    letGo()
    sound.says('playing')

    expect(playback.playing().status).toBe('loading')
  })
})
