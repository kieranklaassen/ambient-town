// @vitest-environment jsdom
//
// The player's client, in a host page: the frame it makes, how it waits for
// the player's page, what it sends for each verb and what it makes of what
// comes back. The player's page is the test: it keeps what the frame is sent
// and speaks as the frame's window.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_PLAYER_TIMEOUT_MS, PLAYER_CLIENT_VERSION, openPlayer, type OpenPlayerOptions } from './client'
import {
  PLAYER_TAG,
  PLAYER_VERSION,
  answer,
  eventMessage,
  readRequest,
  refusal,
  type PlayerRequest,
  type PlayerState,
} from './protocol'

const SRC = 'https://player.example/build/player.html'
const ORIGIN = 'https://player.example'

const STATE: PlayerState = {
  open: true,
  name: 'Town',
  sound: false,
  playing: false,
  bpm: 90,
  scenes: [{ id: 'scene-1', name: 'Dusk' }],
  cues: [{ id: 'cue-1', name: 'Bell' }],
  dials: [{ id: 'energy', name: 'Energy', value: 1, rest: 1 }],
  sounds: [{ id: 'brush-8', name: 'Bowl', in: true }],
  scene: null,
  queued: null,
  following: false,
  performing: false,
  volume: 1,
  silent: [],
}

interface Sent {
  message: unknown
  origin: string
}

/** A message as the page hears it: from a window, with the origin of the page in that window. */
function deliver(data: unknown, source: unknown, origin: string) {
  const message = new MessageEvent('message', { data, origin })
  Object.defineProperty(message, 'source', { value: source })
  window.dispatchEvent(message)
}

/** Lets everything that is waiting on a promise run. */
const settle = () => vi.advanceTimersByTimeAsync(0)

/** Starts a player, and stands where its page would: keeps what the frame is sent, and speaks as the frame. */
function start(options: Partial<OpenPlayerOptions> = {}) {
  const opening = openPlayer({ src: SRC, ...options })
  // Where the player's own page is: what a browser says a message from it came from.
  const home = new URL(options.src ?? SRC, document.baseURI).origin
  // A test that lets it fail looks at it when it is ready to.
  opening.catch(() => {})
  const frame = [...document.querySelectorAll('iframe')].at(-1)
  const inner = frame?.contentWindow
  if (!frame || !inner) throw new Error('The player made no frame.')
  const sent: Sent[] = []
  vi.spyOn(inner, 'postMessage').mockImplementation((message: unknown, target?: string | WindowPostMessageOptions) => {
    sent.push({ message, origin: typeof target === 'string' ? target : '' })
  })
  /** Says something to the host page: as the frame's window, from the player's own page, unless told otherwise. */
  const say = (data: unknown, source: unknown = inner, origin: string = home) => deliver(data, source, origin)
  return {
    opening,
    frame,
    inner,
    sent,
    say,
    ready: () => say(eventMessage('ready', { version: PLAYER_VERSION })),
    /** The calls the frame was sent, in order. */
    calls: (): PlayerRequest[] => sent.flatMap(({ message }) => readRequest(message) ?? []),
    /** The call the frame was sent last. */
    asked(): PlayerRequest {
      const last = readRequest(sent.at(-1)?.message)
      if (!last) throw new Error('The frame was sent no call.')
      return last
    },
  }
}

/** A player whose page is up. */
async function up(options: Partial<OpenPlayerOptions> = {}) {
  const made = start(options)
  made.ready()
  return { ...made, player: await made.opening }
}

/** Whether a promise has been settled yet, one way or the other. */
function watch(promise: Promise<unknown>) {
  const seen = { settled: false }
  const mark = () => {
    seen.settled = true
  }
  promise.then(mark, mark)
  return seen
}

beforeEach(() => {
  vi.useFakeTimers()
})

afterEach(() => {
  vi.clearAllTimers()
  vi.useRealTimers()
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
  document.body.replaceChildren()
})

describe('the frame the player is put in', () => {
  it('is in the page and not seen when it is given no place', () => {
    const { frame } = start()
    expect(frame.parentElement).toBe(document.body)
    expect(frame.src).toBe(SRC)
    expect(frame.title).toBe('Ambient Town player')
    // Sound in a frame from another site needs the host's leave.
    expect(frame.allow).toBe('autoplay')
    expect(frame.getAttribute('aria-hidden')).toBe('true')
    const { style } = frame
    expect(style.position).toBe('fixed')
    expect([style.getPropertyValue('inline-size'), style.getPropertyValue('block-size')]).toEqual(['1px', '1px'])
    expect(style.opacity).toBe('0')
    expect(style.pointerEvents).toBe('none')
  })

  it('fills the element it is given, and is seen there', () => {
    const into = document.createElement('div')
    document.body.append(into)
    const { frame } = start({ into })
    expect(frame.parentElement).toBe(into)
    expect(frame.allow).toBe('autoplay')
    expect(frame.hasAttribute('aria-hidden')).toBe(false)
    const { style } = frame
    expect(style.display).toBe('block')
    expect([style.getPropertyValue('inline-size'), style.getPropertyValue('block-size')]).toEqual(['100%', '100%'])
    expect(style.position).toBe('')
    expect(style.opacity).toBe('')
  })

  it('is found from where the host page is when the address is not a whole one', async () => {
    const { frame, player, sent } = await up({ src: 'player/player.html?v=2' })
    expect(frame.src).toBe(new URL('player/player.html?v=2', document.baseURI).href)
    void player.refresh()
    expect(sent.at(-1)?.origin).toBe(new URL(document.baseURI).origin)
  })

  it('speaks the protocol’s version', () => {
    expect(PLAYER_CLIENT_VERSION).toBe(PLAYER_VERSION)
  })
})

describe('waiting for the player’s page', () => {
  it('answers once the frame says it is up, with nothing known of the player yet', async () => {
    const { opening, ready, frame, sent } = start()
    const seen = watch(opening)
    await settle()
    expect(seen.settled).toBe(false)
    ready()
    const player = await opening
    expect(player.frame).toBe(frame)
    expect(player.state).toBeNull()
    expect(sent).toEqual([])
  })

  it('does not take another window’s word for it', async () => {
    const { opening, say } = start()
    const other = document.createElement('iframe')
    document.body.append(other)
    const seen = watch(opening)
    const up = eventMessage('ready', { version: PLAYER_VERSION })
    say(up, window)
    say(up, other.contentWindow)
    say(up, null)
    await settle()
    expect(seen.settled).toBe(false)
  })

  it('does not take the frame’s word for it while another page is in the frame', async () => {
    const { opening, say, inner, ready } = start()
    const seen = watch(opening)
    const up = eventMessage('ready', { version: PLAYER_VERSION })
    say(up, inner, 'https://elsewhere.example')
    say(up, inner, 'http://player.example')
    say(up, inner, 'null')
    say(up, inner, '')
    await settle()
    expect(seen.settled).toBe(false)
    ready()
    await opening
  })

  it('gives up after twenty seconds, says where it looked and takes the frame away', async () => {
    expect(DEFAULT_PLAYER_TIMEOUT_MS).toBe(20_000)
    const { opening, frame } = start()
    const seen = watch(opening)
    await vi.advanceTimersByTimeAsync(DEFAULT_PLAYER_TIMEOUT_MS - 1)
    expect(seen.settled).toBe(false)
    expect(frame.isConnected).toBe(true)
    await vi.advanceTimersByTimeAsync(1)
    await expect(opening).rejects.toThrow(`The player at ${SRC} did not answer within 20 seconds.`)
    expect(frame.isConnected).toBe(false)
  })

  it('gives up after as long as it is told to wait', async () => {
    const { opening, ready } = start({ timeoutMs: 3_000 })
    await vi.advanceTimersByTimeAsync(3_000)
    await expect(opening).rejects.toThrow(/did not answer within 3 seconds/)
    // A page that comes up after that is too late.
    ready()
    await settle()
    expect(document.querySelector('iframe')).toBeNull()
  })

  it('waits without end when told to, and for longer than a timer can count: a browser would end either at once', async () => {
    for (const timeoutMs of [Infinity, 2 ** 31]) {
      const { opening, frame, ready } = start({ timeoutMs })
      const seen = watch(opening)
      await vi.advanceTimersByTimeAsync(DEFAULT_PLAYER_TIMEOUT_MS * 3)
      expect(seen.settled).toBe(false)
      expect(frame.isConnected).toBe(true)
      ready()
      const player = await opening
      expect(vi.getTimerCount()).toBe(0)
      player.close()
    }
  })

  it('does not give up on a player that is up', async () => {
    const { player, frame, say, asked } = await up()
    await vi.advanceTimersByTimeAsync(DEFAULT_PLAYER_TIMEOUT_MS * 2)
    expect(frame.isConnected).toBe(true)
    expect(vi.getTimerCount()).toBe(0)
    const refreshed = player.refresh()
    say(answer(asked().id, STATE))
    expect(await refreshed).toEqual(STATE)
  })
})

describe('a piece to open as the player comes up', () => {
  it('is handed over once the page is up, and the player is answered with when it is open', async () => {
    const file = Uint8Array.from([1, 2, 3]).buffer
    const { opening, ready, say, asked, sent } = start({ piece: file })
    const seen = watch(opening)
    await settle()
    expect(sent).toEqual([])
    ready()
    await settle()
    expect(asked()).toMatchObject({ id: 1, call: 'open' })
    expect(asked().args).toEqual({ file })
    expect(sent[0].origin).toBe(ORIGIN)
    expect(seen.settled).toBe(false)

    say(answer(asked().id, STATE))
    const player = await opening
    expect(player.state).toEqual(STATE)
  })

  it('fails with the player’s reason when the piece cannot be opened, and takes the frame away', async () => {
    const { opening, ready, say, asked, frame } = start({ piece: new ArrayBuffer(2) })
    ready()
    await settle()
    say(refusal(asked().id, 'This file is not a piece this player can read.'))
    await expect(opening).rejects.toThrow('This file is not a piece this player can read.')
    expect(frame.isConnected).toBe(false)
  })

  it('fails when the player’s page is loaded again while the piece is opening, and takes the frame away', async () => {
    const { opening, ready, calls, frame } = start({ piece: new ArrayBuffer(2) })
    ready()
    await settle()
    expect(calls().map((call) => call.call)).toEqual(['open'])
    ready()
    await expect(opening).rejects.toThrow(/loaded again/)
    expect(frame.isConnected).toBe(false)
  })

  it('fails when the piece cannot be fetched, and asks the player nothing', async () => {
    vi.stubGlobal('fetch', vi.fn(async () => new Response(null, { status: 404 })))
    const { opening, ready, sent, frame } = start({ piece: 'gone.ambient' })
    ready()
    await expect(opening).rejects.toThrow('The piece at gone.ambient could not be fetched (404).')
    expect(sent).toEqual([])
    expect(frame.isConnected).toBe(false)
  })
})

describe('what the host page asks', () => {
  it('sends each verb as a call to the player’s page, numbered as they come', async () => {
    const { player, sent } = await up()
    void player.play()
    void player.play('Dusk')
    void player.stop()
    void player.go('Dusk')
    void player.go('Dusk', { on: 'bar', over: 2 })
    void player.dial('energy', 0.3)
    void player.dial('energy', 0.3, { seconds: 2 })
    void player.cue('Bell')
    void player.cue('Bell', { on: 'now' })
    void player.sound('Bowl', false)
    void player.sound('Bowl', true, { on: 4 })
    void player.follow(true)
    void player.reset()
    void player.reset(3)
    void player.volume(0.5)
    void player.refresh()
    const calls: [string, Record<string, unknown>][] = [
      ['play', {}],
      ['play', { scene: 'Dusk' }],
      ['stop', {}],
      ['go', { scene: 'Dusk' }],
      ['go', { scene: 'Dusk', on: 'bar', over: 2 }],
      ['dial', { dial: 'energy', value: 0.3 }],
      ['dial', { dial: 'energy', value: 0.3, seconds: 2 }],
      ['cue', { cue: 'Bell' }],
      ['cue', { cue: 'Bell', on: 'now' }],
      ['sound', { sound: 'Bowl', in: false }],
      ['sound', { sound: 'Bowl', in: true, on: 4 }],
      ['follow', { on: true }],
      ['reset', {}],
      ['reset', { seconds: 3 }],
      ['volume', { value: 0.5 }],
      ['state', {}],
    ]
    expect(sent.map(({ message }) => message)).toEqual(
      calls.map(([call, args], index) => ({ [PLAYER_TAG]: PLAYER_VERSION, id: index + 1, call, args })),
    )
    // Only the player's own page is to read them.
    expect(new Set(sent.map(({ origin }) => origin))).toEqual(new Set([ORIGIN]))
  })

  it('sends to whoever is in the frame when the player’s page has no origin', async () => {
    const { player, sent } = await up({ src: 'file:///games/town/player.html' })
    void player.stop()
    expect(sent.map(({ origin }) => origin)).toEqual(['*'])
  })

  it('takes the frame’s word from wherever it says it is when the player’s page has no origin', async () => {
    const { player, say, inner, asked } = await up({ src: 'file:///games/town/player.html' })
    const refreshed = player.refresh()
    say(answer(asked().id, STATE), inner, 'https://anywhere.example')
    expect(await refreshed).toEqual(STATE)
    // Another window is still not the player.
    say(eventMessage('state', { ...STATE, name: 'Elsewhere' }), window, 'null')
    expect(player.state).toEqual(STATE)
  })

  it('answers with where the player stands, and remembers it', async () => {
    const { player, say, asked } = await up()
    const going = player.go('Dusk')
    const there = { ...STATE, scene: 'scene-1', performing: true }
    say(answer(asked().id, there))
    expect(await going).toEqual(there)
    expect(player.state).toEqual(there)
  })

  it('fails with the player’s reason when it is refused, and stands where it stood', async () => {
    const { player, say, asked } = await up()
    const refreshed = player.refresh()
    say(answer(asked().id, STATE))
    await refreshed
    const going = player.go('Noon')
    say(refusal(asked().id, 'The piece has no scene called "Noon". It has: Dusk.'))
    await expect(going).rejects.toThrow('The piece has no scene called "Noon". It has: Dusk.')
    expect(player.state).toEqual(STATE)
  })

  it('gives each call its own answer, in whatever order they come', async () => {
    const { player, say, calls } = await up()
    const first = player.go('Dusk')
    const second = player.volume(0.5)
    const [go, volume] = calls()
    say(answer(volume.id, { ...STATE, volume: 0.5 }))
    say(refusal(go.id, 'No piece is open. Call open first.'))
    expect(await second).toMatchObject({ volume: 0.5 })
    await expect(first).rejects.toThrow(/No piece is open/)
  })

  it('takes an answer only from its own page in its own frame, and only once', async () => {
    const { player, say, asked, inner } = await up()
    const refreshed = player.refresh()
    const seen = watch(refreshed)
    const other = document.createElement('iframe')
    document.body.append(other)
    say(answer(asked().id, { ...STATE, name: 'Elsewhere' }), window)
    say(answer(asked().id, { ...STATE, name: 'Elsewhere' }), other.contentWindow)
    // Another page in the player's frame is not the player either.
    say(answer(asked().id, { ...STATE, name: 'Elsewhere' }), inner, 'https://elsewhere.example')
    // An answer to a call nobody made is let go by.
    say(answer(asked().id + 7, { ...STATE, name: 'Elsewhere' }))
    await settle()
    expect(seen.settled).toBe(false)
    expect(player.state).toBeNull()

    say(answer(asked().id, STATE))
    expect(await refreshed).toEqual(STATE)
    say(answer(asked().id, { ...STATE, name: 'Again' }))
    expect(player.state).toEqual(STATE)
  })

  it('opens the bytes of a piece as they are, and a file’s bytes read out of it', async () => {
    const { player, say, asked } = await up()
    const file = Uint8Array.from([4, 5, 6]).buffer
    const fromBytes = player.open(file)
    await settle()
    expect(asked().call).toBe('open')
    expect((asked().args as { file?: ArrayBuffer }).file).toBe(file)
    say(answer(asked().id, STATE))
    await fromBytes

    const fromBlob = player.open(new Blob([Uint8Array.from([7, 8])]))
    await vi.waitFor(() => expect(asked().id).toBe(2))
    const carried = (asked().args as { file?: ArrayBuffer }).file
    expect(carried).toBeInstanceOf(ArrayBuffer)
    expect([...new Uint8Array(carried ?? new ArrayBuffer(0))]).toEqual([7, 8])
    say(answer(asked().id, STATE))
    expect(await fromBlob).toEqual(STATE)
  })

  it('fetches a piece named by its address itself, from where the host page is, and hands the bytes over', async () => {
    const fetched: string[] = []
    vi.stubGlobal(
      'fetch',
      vi.fn(async (url: URL | string) => {
        fetched.push(String(url))
        return new Response(Uint8Array.from([9, 9, 9]), { status: 200 })
      }),
    )
    const { player, say, asked } = await up()
    const opening = player.open('pieces/town.ambient')
    await vi.waitFor(() => expect(asked().call).toBe('open'))
    expect(fetched).toEqual([new URL('pieces/town.ambient', document.baseURI).href])
    // The player is given the bytes and no address: it need not be able to reach the file.
    const args = asked().args as { file?: ArrayBuffer; url?: string }
    expect(args.url).toBeUndefined()
    expect([...new Uint8Array(args.file ?? new ArrayBuffer(0))]).toEqual([9, 9, 9])
    say(answer(asked().id, STATE))
    expect(await opening).toEqual(STATE)
  })

  it('says so when the piece cannot be fetched, and asks the player nothing', async () => {
    vi.stubGlobal('fetch', vi.fn(async () => new Response(null, { status: 404 })))
    const { player, sent } = await up()
    await expect(player.open('gone.ambient')).rejects.toThrow('The piece at gone.ambient could not be fetched (404).')
    expect(sent).toEqual([])
  })

  it('sends what is asked while a piece is still being read after that piece, in the order it was asked', async () => {
    let fetched: (response: Response) => void = () => {}
    vi.stubGlobal('fetch', vi.fn(() => new Promise<Response>((resolve) => (fetched = resolve))))
    const { player, calls } = await up()
    // A piece that has to be fetched, a scene to start it in, and then another piece whose bytes are at hand.
    void player.open('pieces/town.ambient').catch(() => {})
    void player.play('Dusk').catch(() => {})
    void player.open(Uint8Array.from([4, 5, 6]).buffer).catch(() => {})
    void player.stop().catch(() => {})
    await settle()
    expect(calls()).toEqual([])
    fetched(new Response(Uint8Array.from([9, 9, 9]), { status: 200 }))
    await vi.waitFor(() => expect(calls()).toHaveLength(4))
    expect(calls().map(({ call }) => call)).toEqual(['open', 'play', 'open', 'stop'])
    const files = calls().map(({ args }) => [...new Uint8Array((args as { file?: ArrayBuffer }).file ?? new ArrayBuffer(0))])
    expect(files).toEqual([[9, 9, 9], [], [4, 5, 6], []])
  })

  it('still sends what was asked after a piece that could not be fetched', async () => {
    let fetched: (response: Response) => void = () => {}
    vi.stubGlobal('fetch', vi.fn(() => new Promise<Response>((resolve) => (fetched = resolve))))
    const { player, calls } = await up()
    const opening = player.open('gone.ambient')
    opening.catch(() => {})
    void player.play().catch(() => {})
    fetched(new Response(null, { status: 404 }))
    await expect(opening).rejects.toThrow('The piece at gone.ambient could not be fetched (404).')
    await vi.waitFor(() => expect(calls()).toHaveLength(1))
    expect(calls().map(({ call }) => call)).toEqual(['play'])
  })

  it('cannot ask a frame that has no page', async () => {
    const { player, frame, sent } = await up()
    // What a browser answers for a frame that was taken out of the page; jsdom goes on giving it a window.
    Object.defineProperty(frame, 'contentWindow', { value: null })
    await expect(player.stop()).rejects.toThrow(/has no page/)
    expect(sent).toEqual([])
  })
})

describe('what the player tells', () => {
  it('is heard by whoever listens for it, until they stop', async () => {
    const { player, say } = await up()
    const bars: number[] = []
    const again: number[] = []
    const beats: number[] = []
    const stop = player.on('bar', ({ bar }) => bars.push(bar))
    player.on('bar', ({ bar }) => again.push(bar))
    player.on('beat', ({ beat }) => beats.push(beat))
    say(eventMessage('bar', { bar: 1, pass: 1, time: 12, now: 11.9 }))
    say(eventMessage('beat', { bar: 1, beat: 2, pass: 1, time: 12.5, now: 12.4 }))
    stop()
    say(eventMessage('bar', { bar: 2, pass: 1, time: 14, now: 13.9 }))
    expect(bars).toEqual([1])
    expect(again).toEqual([1, 2])
    expect(beats).toEqual([2])
  })

  it('carries what was told, as it was told', async () => {
    const { player, say } = await up()
    const scene = vi.fn()
    const queue = vi.fn()
    const cue = vi.fn()
    player.on('scene', scene)
    player.on('queue', queue)
    player.on('cue', cue)
    say(eventMessage('queue', { id: 'scene-1', name: 'Dusk', beats: 3, now: 12 }))
    say(eventMessage('scene', { id: 'scene-1', name: 'Dusk', time: 14, now: 13.9 }))
    say(eventMessage('cue', { id: 'cue-1', name: 'Bell', time: 14.5, now: 14.2 }))
    expect(queue.mock.calls).toEqual([[{ id: 'scene-1', name: 'Dusk', beats: 3, now: 12 }]])
    expect(scene.mock.calls).toEqual([[{ id: 'scene-1', name: 'Dusk', time: 14, now: 13.9 }]])
    expect(cue.mock.calls).toEqual([[{ id: 'cue-1', name: 'Bell', time: 14.5, now: 14.2 }]])
  })

  it('keeps where the player says it stands', async () => {
    const { player, say } = await up()
    const heard: (string | null)[] = []
    player.on('state', (state) => heard.push(state.scene))
    say(eventMessage('state', { ...STATE, scene: 'scene-1' }))
    expect(player.state).toEqual({ ...STATE, scene: 'scene-1' })
    expect(heard).toEqual(['scene-1'])
  })

  it('is not taken from another window or another page, nor from what is no event of the player’s', async () => {
    const { player, say, inner } = await up()
    const heard = vi.fn()
    for (const event of ['ready', 'state', 'scene', 'queue', 'cue', 'bar', 'beat'] as const) player.on(event, heard)
    say(eventMessage('state', { ...STATE, name: 'Elsewhere' }), window)
    say(eventMessage('bar', { bar: 1, pass: 1, time: 12, now: 11.9 }), null)
    say(eventMessage('state', { ...STATE, name: 'Elsewhere' }), inner, 'https://elsewhere.example')
    say(eventMessage('ready', { version: PLAYER_VERSION }), inner, 'https://elsewhere.example')
    say({ event: 'bar', data: { bar: 1, pass: 1, time: 12, now: 11.9 } })
    say({ [PLAYER_TAG]: PLAYER_VERSION, event: 'applause', data: {} })
    say('bar')
    expect(heard).not.toHaveBeenCalled()
    expect(player.state).toBeNull()
  })

  it('tells of a player’s page that comes up again, and no longer knows where the player stands', async () => {
    const { player, ready, say, asked, sent } = await up()
    const refreshed = player.refresh()
    say(answer(asked().id, STATE))
    await refreshed
    sent.length = 0
    const heard = vi.fn()
    player.on('ready', heard)
    ready()
    expect(heard.mock.calls).toEqual([[{ version: PLAYER_VERSION }]])
    // The page that came up has no piece open: what was known is of the one before.
    expect(player.state).toBeNull()
    expect(sent).toEqual([])
  })

  it('fails the calls that still wait when the player’s page is loaded again', async () => {
    const { player, ready, say, calls } = await up()
    const waiting = [player.go('Dusk'), player.volume(0.5)]
    const seen = waiting.map(watch)
    ready()
    for (const call of waiting) await expect(call).rejects.toThrow(/loaded again/)
    expect(seen.map((one) => one.settled)).toEqual([true, true])
    // An answer that was on its way to one of them is let go by.
    say(answer(calls()[0].id, STATE))
    expect(player.state).toBeNull()

    // The player goes on: what is asked of the new page is answered.
    const refreshed = player.refresh()
    say(answer(calls()[2].id, STATE))
    expect(await refreshed).toEqual(STATE)
    expect(calls().map((call) => call.id)).toEqual([1, 2, 3])
  })

  it('leaves a call that was answered alone when the page is loaded again', async () => {
    const { player, ready, say, asked } = await up()
    const going = player.go('Dusk')
    say(answer(asked().id, STATE))
    ready()
    expect(await going).toEqual(STATE)
  })
})

describe('a player that is closed', () => {
  it('takes its frame out of the page', async () => {
    const { player, frame } = await up()
    expect(frame.isConnected).toBe(true)
    player.close()
    expect(frame.isConnected).toBe(false)
    expect(document.querySelector('iframe')).toBeNull()
  })

  it('fails the calls that still wait', async () => {
    const { player } = await up()
    const waiting = [player.go('Dusk'), player.refresh()]
    player.close()
    for (const call of waiting) await expect(call).rejects.toThrow('The player was closed.')
  })

  it('can be asked nothing more, and sends nothing', async () => {
    const { player, sent } = await up()
    player.close()
    await expect(player.play()).rejects.toThrow('The player is closed.')
    await expect(player.open(new ArrayBuffer(1))).rejects.toThrow('The player is closed.')
    expect(sent).toEqual([])
  })

  it('hears nothing more', async () => {
    const { player, say } = await up()
    const heard = vi.fn()
    player.on('bar', heard)
    player.close()
    say(eventMessage('bar', { bar: 1, pass: 1, time: 12, now: 11.9 }))
    say(eventMessage('state', STATE))
    expect(heard).not.toHaveBeenCalled()
    expect(player.state).toBeNull()
  })

  it('can be closed again', async () => {
    const { player } = await up()
    player.close()
    expect(() => player.close()).not.toThrow()
  })
})
