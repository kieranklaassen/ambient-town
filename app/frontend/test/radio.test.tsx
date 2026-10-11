// @vitest-environment jsdom
//
// The radio's page: what it says before a press, the strip that shows what plays, Play and
// Skip, the keys, what the system is told, the list read again while it plays, and a
// playable piece played live in its turn.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page. The
// radio is proven against stand-ins beside its module (pages/radio/radio.test.ts), and
// what the field makes of the sound in field.test.ts. The painting itself is a canvas, which
// jsdom does not draw: it is looked at in a browser.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { StrictMode } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { PLACE } from '@/lib/place'
import { RADIO } from '@/lib/radio'
import { DIAL, ON_AIR } from '@/pages/radio/copy'
import { HUSH_SECONDS } from '@/pages/radio/deck'
import { createMix } from '@/pages/radio/mix'
import { pages } from '@/pages/radio/pages'
import type { RadioPiece } from '@/pages/radio/piece'
import { SKIP_SECONDS } from '@/pages/radio/radio'
import type { Stage, StageOptions } from '@/player/stage'

/**
 * The script that plays a playable piece, which the page asks for by its address: a
 * stand-in that keeps what it was asked for and with what, and opens a piece when a test
 * says so.
 */
const engine = vi.hoisted(() => ({
  asked: [] as string[],
  begun: [] as { options: unknown; open: (stage: unknown) => void }[],
}))

vi.mock('@/pages/public-pieces/stage-engine', async (original) => ({
  ...(await original<typeof import('@/pages/public-pieces/stage-engine')>()),
  engineAt(url: string) {
    engine.asked.push(url)
    return Promise.resolve({
      beginStage(options: unknown) {
        let open: (stage: unknown) => void = () => {}
        const opened = new Promise((resolve) => (open = resolve))
        engine.begun.push({ options, open })
        return { opened, wake() {} }
      },
    })
  },
}))

function piece(slug: string, more: Partial<RadioPiece> = {}): RadioPiece {
  return {
    slug,
    title: slug,
    by: 'Ada',
    durationSec: 200,
    path: `${PLACE.path}/${slug}`,
    audio: `${PLACE.path}/${slug}/audio`,
    cover: `${PLACE.path}/${slug}/cover`,
    coverSmall: `${PLACE.path}/${slug}/cover-small`,
    ...more,
  }
}

const tide = piece('low-tide-k3x9qa', { title: 'Low tide', durationSec: 361.2 })
const fog = piece('fog-b2m4zt', { title: 'Fog', by: 'Grace' })
const dusk = piece('dusk-9qw1ee', { title: 'Dusk', by: null, cover: null, coverSmall: null })

/** A playable piece published with no audio beside it: the radio is told where the piece itself is. */
const town = piece('small-town-7hq2mx', { title: 'A small town', audio: null, file: `${PLACE.path}/small-town-7hq2mx/piece` })

const TITLE = 'Ambient Town Radio'
const LIST = `${RADIO.path}/pieces`
const ENGINE = '/vite/assets/playable-abc123.js'
const Show = pages['radio/show']

/** The page with these pieces. The server hands the playable ones over in a list of their own, after the others. */
function open(pieces: RadioPiece[] = [tide, fog, dusk], playable: RadioPiece[] = []) {
  return render(
    <StrictMode>
      <Show title={TITLE} pieces={pieces} playable={playable} list={LIST} square={PLACE.path} home="/" engine={ENGINE} />
    </StrictMode>,
  )
}

/** A gain as an audio context has one: it writes down what it is asked to do with its level. */
class Gain {
  asked: [what: string, value: number, at: number][] = []
  gain = {
    value: 1,
    cancelScheduledValues: (at: number) => void this.asked.push(['cancel', NaN, at]),
    setValueAtTime: (value: number, at: number) => void this.asked.push(['set', value, at]),
    linearRampToValueAtTime: (value: number, at: number) => void this.asked.push(['ramp', value, at]),
  }
  /** What it was led into. */
  into: unknown[] = []
  connect<Into>(into: Into): Into {
    this.into.push(into)
    return into
  }
  disconnect() {
    this.into.length = 0
  }
}

/** An audio context that makes no sound and keeps what was made in it. */
class Context {
  static made: Context[] = []
  state = 'suspended'
  currentTime = 10
  sampleRate = 48_000
  destination = {}
  gains: Gain[] = []
  sources: HTMLMediaElement[] = []
  analyser = { fftSize: 0, minDecibels: 0, maxDecibels: 0, smoothingTimeConstant: 0, connect: () => {}, getByteFrequencyData: (into: Uint8Array) => into.fill(7) }

  constructor() {
    Context.made.push(this)
  }
  createAnalyser() {
    return this.analyser
  }
  createGain() {
    const gain = new Gain()
    this.gains.push(gain)
    return gain
  }
  createMediaElementSource(element: HTMLMediaElement) {
    this.sources.push(element)
    return { connect: <Into,>(into: Into): Into => into }
  }
  resume() {
    this.state = 'running'
    return Promise.resolve()
  }
}

const set = (element: HTMLMediaElement, name: 'paused' | 'duration' | 'ended', value: unknown) =>
  Object.defineProperty(element, name, { configurable: true, writable: true, value })

const decks = () => [...document.querySelectorAll('audio')] as HTMLAudioElement[]
const says = (deck: HTMLAudioElement, event: string) => act(() => void deck.dispatchEvent(new Event(event)))
/** The element has read its file, which is so long, and stands here in it. */
function stands(deck: HTMLAudioElement, at: number, of: number) {
  set(deck, 'duration', of)
  deck.currentTime = at
  says(deck, 'timeupdate')
}
const strip = () => screen.getByRole('region', { name: ON_AIR.region })
const tune = () => screen.getByRole('button', { name: DIAL.tune })
const play = () => within(strip()).getByRole('button', { name: new RegExp(`^(${ON_AIR.play}|${ON_AIR.pause})$`) })
const skip = () => within(strip()).getByRole('button', { name: ON_AIR.skip })
const frame = () => act(() => new Promise<void>((drawn) => requestAnimationFrame(() => drawn())))
const settle = () => act(() => new Promise<void>((done) => setTimeout(done)))

/** Tuned in, with the first piece of the list sounding. */
async function tuned(pieces?: RadioPiece[]) {
  open(pieces)
  fireEvent.click(tune())
  says(decks()[0], 'playing')
  await settle()
}

beforeEach(() => {
  Context.made = []
  engine.asked.length = 0
  engine.begun.length = 0
  vi.stubGlobal('AudioContext', Context)
  vi.stubGlobal(
    'ResizeObserver',
    class {
      observe() {}
      disconnect() {}
    },
  )
  // Every round in the order of the list, so a test knows what is next.
  vi.spyOn(Math, 'random').mockReturnValue(0.9999)
  // jsdom draws on no canvas, and its audio element plays nothing: it keeps its source and its time, and here whether it is paused.
  vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null)
  vi.spyOn(HTMLMediaElement.prototype, 'play').mockImplementation(function (this: HTMLMediaElement) {
    set(this, 'paused', false)
    return Promise.resolve()
  })
  vi.spyOn(HTMLMediaElement.prototype, 'pause').mockImplementation(function (this: HTMLMediaElement) {
    set(this, 'paused', true)
  })
  vi.spyOn(HTMLMediaElement.prototype, 'src', 'set').mockImplementation(function (this: HTMLMediaElement, source: string) {
    this.setAttribute('src', source)
    set(this, 'paused', true)
  })
  document.title = 'before'
})

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  vi.unstubAllGlobals()
  vi.restoreAllMocks()
})

describe('before a press', () => {
  it('says what the radio is and how many pieces it has, with Tune in, and asks nothing of the server', () => {
    open()

    expect(screen.getByRole('heading', { level: 1, name: RADIO.title })).toBeTruthy()
    expect(screen.getByText(DIAL.lead)).toBeTruthy()
    expect(tune()).toBeTruthy()
    expect(screen.getByText(`3 ${DIAL.pieces}`)).toBeTruthy()
    expect(screen.queryByRole('region', { name: ON_AIR.region })).toBeNull()
    expect(decks()).toHaveLength(2)
    expect(decks().map((deck) => [deck.getAttribute('src'), deck.preload])).toEqual([
      [null, 'none'],
      [null, 'none'],
    ])
    expect(Context.made).toHaveLength(0)
    expect(document.title).toBe(TITLE)
  })

  it('leads to the Square and to Ambient Town with plain links', () => {
    open()

    expect(screen.getByRole('link', { name: PLACE.title }).getAttribute('href')).toBe(PLACE.path)
    expect(screen.getByRole('link', { name: 'Ambient Town' }).getAttribute('href')).toBe('/')
  })

  it('counts one piece as one', () => {
    open([tide])

    expect(screen.getByText(`1 ${DIAL.piece}`)).toBeTruthy()
  })

  it('says so where nothing is published, and where a piece is published from, with nothing to press', () => {
    open([])

    expect(screen.getByText(DIAL.empty)).toBeTruthy()
    expect(screen.getByText(new RegExp(DIAL.where))).toBeTruthy()
    expect(screen.queryByRole('button')).toBeNull()
  })
})

describe('tuned in', () => {
  it('plays the first piece and shows it in the strip: its cover, its title as the way to its page, and who made it', async () => {
    open()

    fireEvent.click(tune())
    expect(decks()[0].getAttribute('src')).toBe(tide.audio)
    expect(decks()[0].paused).toBe(false)
    expect(screen.queryByRole('button', { name: DIAL.tune })).toBeNull()
    expect(play().dataset.state).toBe('loading')
    expect(play().getAttribute('aria-busy')).toBe('true')

    says(decks()[0], 'playing')
    expect(play().dataset.state).toBe('playing')
    expect(play().getAttribute('aria-label')).toBe(ON_AIR.pause)

    const title = within(strip()).getByRole('link', { name: tide.title })
    expect(title.getAttribute('href')).toBe(tide.path)
    // In a tab of its own, so the radio goes on.
    expect(title.getAttribute('target')).toBe('_blank')
    expect(within(strip()).getByText(`${ON_AIR.by} Ada`)).toBeTruthy()
    expect(within(strip()).getByRole('img', { name: `${ON_AIR.cover} ${tide.title}` }).getAttribute('src')).toBe(tide.coverSmall)
    expect(document.title).toBe(`${tide.title} · ${TITLE}`)
  })

  it('names the piece that follows, and its maker', async () => {
    await tuned()

    const next = strip().querySelector('.radio-next') as HTMLElement
    expect(within(next).getByText(ON_AIR.next)).toBeTruthy()
    expect(within(next).getByText(fog.title)).toBeTruthy()
    expect(within(next).getByText(`${ON_AIR.by} Grace`)).toBeTruthy()
  })

  it('shows a piece with no cover and no name without either', async () => {
    await tuned([dusk, tide])

    expect(within(strip()).queryByRole('img')).toBeNull()
    expect(strip().querySelector('.radio-cover')).toBeTruthy()
    expect(strip().querySelector('.radio-names .radio-by')).toBeNull()
  })

  it('writes where the piece stands by frame: the times, and the line along the strip', async () => {
    await tuned()

    stands(decks()[0], 90.4, 360)
    await frame()
    expect(strip().querySelector('.radio-times')!.textContent).toBe('1:30 / 6:00')
    expect((strip().querySelector('.radio-progress span') as HTMLElement).style.transform).toBe('scaleX(0.2511)')
  })

  it('shows how long a piece is on the air where that is not its own length: a long piece by its turn', async () => {
    await tuned()

    // The lot of this file draws the longest turn there is, six minutes, for a piece of an hour.
    stands(decks()[0], 90, 3600)
    await frame()
    expect(strip().querySelector('.radio-times')!.textContent).toBe('1:30 / 6:00')
    expect((strip().querySelector('.radio-progress span') as HTMLElement).style.transform).toBe('scaleX(0.2500)')
  })

  it('routes both elements through one audio context made at the press, and crosses the next piece in on its clock', async () => {
    await tuned()
    const [context] = Context.made

    expect(Context.made).toHaveLength(1)
    expect(context.sources).toEqual(decks())
    expect(context.state).toBe('running')
    expect(context.analyser.fftSize).toBe(8192)

    for (const gain of context.gains) gain.asked.length = 0
    stands(decks()[0], 350, 360)
    expect(decks()[1].getAttribute('src')).toBe(fog.audio)
    expect(decks()[1].paused).toBe(false)
    expect(within(strip()).getByRole('link', { name: fog.title })).toBeTruthy()

    // Down on the first deck and up on the second, over the ten seconds that were left, each ending where it was sent.
    const [down, up] = context.gains.map((gain) => gain.asked)
    expect(down[0]).toEqual(['cancel', NaN, 10])
    expect(down[1]).toEqual(['set', 1, 10])
    expect(down.at(-1)![0]).toBe('ramp')
    expect(down.at(-1)![1]).toBeCloseTo(0, 10)
    expect(down.at(-1)![2]).toBeCloseTo(20, 10)
    expect(up.at(-1)).toEqual(['ramp', 1, 20])
    const halfway = (asked: typeof up) => asked.find(([what, , at]) => what === 'ramp' && at === 15)![1]
    expect(halfway(up) ** 2 + halfway(down) ** 2).toBeCloseTo(1, 10)
  })
})

describe('Play and Skip', () => {
  it('pauses and plays on', async () => {
    await tuned()

    fireEvent.click(play())
    expect(decks()[0].paused).toBe(true)
    expect(play().dataset.state).toBe('paused')
    expect(play().getAttribute('aria-label')).toBe(ON_AIR.play)

    fireEvent.click(play())
    expect(decks()[0].paused).toBe(false)
    says(decks()[0], 'playing')
    expect(play().dataset.state).toBe('playing')
  })

  it('skips to the next piece, which comes up over the one that plays', async () => {
    await tuned()
    const [context] = Context.made

    fireEvent.click(skip())
    expect(decks()[1].getAttribute('src')).toBe(fog.audio)
    expect(decks()[1].paused).toBe(false)
    expect(context.gains[1].asked.at(-1)).toEqual(['ramp', 1, 10 + SKIP_SECONDS])
    expect(within(strip()).getByRole('link', { name: fog.title })).toBeTruthy()
    expect(within(strip().querySelector('.radio-next') as HTMLElement).getByText(dusk.title)).toBeTruthy()
    expect(document.title).toBe(`${fog.title} · ${TITLE}`)
  })

  it('takes Space for Play and the right arrow for Skip, but not from a control that has the keyboard', async () => {
    await tuned()

    fireEvent.keyDown(document.body, { key: ' ' })
    expect(play().dataset.state).toBe('paused')
    fireEvent.keyDown(document.body, { key: ' ' })
    expect(play().dataset.state).toBe('loading')

    fireEvent.keyDown(document.body, { key: 'ArrowRight' })
    expect(within(strip()).getByRole('link', { name: fog.title })).toBeTruthy()

    // On a button Space is the button's own press, and the browser makes the click of it.
    fireEvent.keyDown(skip(), { key: ' ' })
    fireEvent.keyDown(skip(), { key: 'ArrowRight' })
    fireEvent.keyDown(document.body, { key: 'ArrowRight', metaKey: true })
    expect(within(strip()).getByRole('link', { name: fog.title })).toBeTruthy()
  })
})

describe('a playable piece', () => {
  /** A piece open on its stage, as far as a deck asks of one. */
  function staged() {
    const seen = { plays: 0, stops: 0, closed: 0 }
    const state = { playing: false }
    const listeners = new Set<() => void>()
    const to = (playing: boolean) => {
      state.playing = playing
      for (const listener of [...listeners]) listener()
    }
    const stage = {
      state,
      play: async () => (to(true), void (seen.plays += 1)),
      stop: async () => (to(false), void (seen.stops += 1)),
      subscribe: (listener: () => void) => (listeners.add(listener), () => void listeners.delete(listener)),
      onBeat: () => () => {},
      close: async () => void (seen.closed += 1),
    } as unknown as Stage
    return { stage, seen }
  }

  beforeEach(() => {
    // jsdom's audio element reads no file, and says so.
    vi.spyOn(HTMLMediaElement.prototype, 'load').mockImplementation(() => {})
  })

  it('is counted with the rest, and nothing of it is asked for before a press', () => {
    open([tide], [town])

    expect(screen.getByText(`2 ${DIAL.pieces}`)).toBeTruthy()
    expect(engine.asked).toEqual([])
  })

  it('is said to be played live, where it follows and where it plays', async () => {
    await tuned([tide, town, dusk])
    const next = strip().querySelector('.radio-next') as HTMLElement
    expect(within(next).getByText(`${ON_AIR.by} Ada · ${ON_AIR.live}`)).toBeTruthy()

    engine.begun[0].open(staged().stage)
    await settle()
    fireEvent.click(skip())
    await settle()
    expect(within(strip()).getByRole('link', { name: town.title })).toBeTruthy()
    expect(within(strip().querySelector('.radio-names') as HTMLElement).getByText(`${ON_AIR.by} Ada · ${ON_AIR.live}`)).toBeTruthy()
  })

  it('is made ready while the piece before it plays: by the script the page was told of, on the radio\'s own audio context', async () => {
    await tuned([tide, town, dusk])
    const [context] = Context.made

    expect(engine.asked).toEqual([ENGINE])
    expect(engine.begun).toHaveLength(1)
    const options = engine.begun[0].options as StageOptions
    expect(options.url).toBe(town.file)
    expect(options.context?.()).toBe(context)
    // A node of its own, made after the two decks' levels, and led nowhere until a deck takes the piece.
    expect(Context.made).toHaveLength(1)
    expect(options.output).toBe(context.gains[2])
    expect(context.gains[2].into).toEqual([])
    expect(decks().map((deck) => deck.getAttribute('src'))).toEqual([tide.audio, tide.audio])
  })

  it('is played live in its turn: a deck takes it into its own level, starts it, and the radio crosses it in as it does a file', async () => {
    await tuned([tide, town, dusk])
    const [context] = Context.made
    const { stage, seen } = staged()
    engine.begun[0].open(stage)
    await settle()
    expect(seen.plays).toBe(0)

    fireEvent.click(skip())
    await settle()
    expect(seen.plays).toBe(1)
    expect(context.gains[2].into).toEqual([context.gains[1]])
    expect(context.gains[1].asked.at(-1)).toEqual(['ramp', 1, 10 + SKIP_SECONDS])
    // The deck's element holds no file while the piece plays in its place.
    expect(decks()[1].hasAttribute('src')).toBe(false)
    expect(play().dataset.state).toBe('playing')
    expect(document.title).toBe(`${town.title} · ${TITLE}`)
    expect(engine.begun).toHaveLength(1)
  })

  it('is stopped at a pause and begun again at a play, and closed once the next piece has taken its place', async () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    const flush = () => act(() => vi.advanceTimersByTimeAsync(1))
    open([tide, town, dusk])
    fireEvent.click(tune())
    says(decks()[0], 'playing')
    await flush()
    const [context] = Context.made
    const { stage, seen } = staged()
    engine.begun[0].open(stage)
    await flush()
    fireEvent.click(skip())
    await flush()
    await act(() => vi.advanceTimersByTimeAsync(SKIP_SECONDS * 1000))

    fireEvent.click(play())
    await flush()
    expect([seen.plays, seen.stops, play().dataset.state]).toEqual([1, 1, 'paused'])
    // What rings on after the piece has stopped is taken down with it, at the piece's own level.
    expect(context.gains[2].asked.at(-1)).toEqual(['ramp', 0, 10 + HUSH_SECONDS])

    fireEvent.click(play())
    await flush()
    expect([seen.plays, seen.stops, play().dataset.state]).toEqual([2, 1, 'playing'])
    expect(context.gains[2].asked.at(-1)).toEqual(['ramp', 1, 10 + HUSH_SECONDS])

    fireEvent.click(skip())
    expect(decks()[0].getAttribute('src')).toBe(dusk.audio)
    expect(seen.closed).toBe(0)
    await act(() => vi.advanceTimersByTimeAsync(SKIP_SECONDS * 1000))
    await flush()
    expect(seen.closed).toBe(1)
    expect(context.gains[2].into).toEqual([])
  })

  it('lets the piece after it go first when it is not ready at a Skip, and follows that one', async () => {
    await tuned([tide, town, dusk])

    fireEvent.click(skip())
    expect(within(strip()).getByRole('link', { name: dusk.title })).toBeTruthy()
    expect(within(strip().querySelector('.radio-next') as HTMLElement).getByText(town.title)).toBeTruthy()
    expect(decks()[1].getAttribute('src')).toBe(dusk.audio)
  })

  it('comes with a new list beside the others, and leaves the round when a list comes without the playable pieces', async () => {
    vi.useFakeTimers({ toFake: ['Date'] })
    const answers = [{ pieces: [fog], playable: [town] }, { pieces: [fog] }]
    vi.stubGlobal(
      'fetch',
      vi.fn(() => Promise.resolve({ ok: true, json: () => Promise.resolve(answers.shift()) })),
    )
    await tuned()
    const next = () => within(strip().querySelector('.radio-next') as HTMLElement)

    vi.setSystemTime(Date.now() + 5 * 60 * 1000 + 1)
    fireEvent.click(skip())
    await settle()
    // Fog is on the air and the round is out: the next is drawn from the two lists as one, and does not begin with Fog.
    expect(next().getByText(town.title)).toBeTruthy()

    engine.begun[0].open(staged().stage)
    await settle()
    vi.setSystemTime(Date.now() + 5 * 60 * 1000 + 1)
    fireEvent.click(skip())
    await settle()
    // A server from before playable pieces were played here hands over no such list: the one on the air plays its turn out, and the round is the other pieces.
    expect(within(strip()).getByRole('link', { name: town.title })).toBeTruthy()
    expect(next().getByText(fog.title)).toBeTruthy()
  })
})

describe('when no piece can be played', () => {
  it('says so in place of the strip, and tries again at a press', async () => {
    await tuned([tide, fog])

    says(decks()[0], 'error')
    says(decks()[0], 'error')
    expect(screen.queryByRole('region', { name: ON_AIR.region })).toBeNull()
    expect(screen.getByText(DIAL.cannot)).toBeTruthy()

    fireEvent.click(screen.getByRole('button', { name: DIAL.again }))
    expect(play().dataset.state).toBe('loading')
  })
})

describe('the list, read again', () => {
  const answer = (pieces: RadioPiece[]) => Promise.resolve({ ok: true, json: () => Promise.resolve({ pieces }) })

  it('is not asked for while it is fresh, and is asked for when a piece begins five minutes on', async () => {
    vi.useFakeTimers({ toFake: ['Date'] })
    const asked = vi.fn((..._asked: unknown[]) => answer([tide, fog, dusk, piece('new', { title: 'New' })]))
    vi.stubGlobal('fetch', asked)
    await tuned()

    fireEvent.click(skip())
    await settle()
    expect(asked).not.toHaveBeenCalled()

    vi.setSystemTime(Date.now() + 5 * 60 * 1000 + 1)
    fireEvent.click(skip())
    await settle()
    expect(asked).toHaveBeenCalledTimes(1)
    expect(asked.mock.calls[0][0]).toBe(LIST)

    // Read a moment ago: the piece after this one does not ask again.
    fireEvent.click(skip())
    await settle()
    expect(asked).toHaveBeenCalledTimes(1)
  })

  it('leaves the list as it is when the answer is not the list', async () => {
    vi.useFakeTimers({ toFake: ['Date'] })
    vi.stubGlobal(
      'fetch',
      vi.fn(() => Promise.resolve({ ok: true, json: () => Promise.reject(new SyntaxError('a page, not a list')) })),
    )
    await tuned()

    vi.setSystemTime(Date.now() + 5 * 60 * 1000 + 1)
    fireEvent.click(skip())
    await settle()
    expect(within(strip()).getByRole('link', { name: fog.title })).toBeTruthy()
    expect(within(strip().querySelector('.radio-next') as HTMLElement).getByText(dusk.title)).toBeTruthy()
  })

  it('plays what the new list says is next', async () => {
    vi.useFakeTimers({ toFake: ['Date'] })
    vi.stubGlobal(
      'fetch',
      vi.fn(() => answer([tide, fog])),
    )
    await tuned()

    vi.setSystemTime(Date.now() + 5 * 60 * 1000 + 1)
    fireEvent.click(skip())
    await settle()
    // Dusk was taken down: after Fog the round is out, and the next begins with Low tide.
    expect(within(strip().querySelector('.radio-next') as HTMLElement).getByText(tide.title)).toBeTruthy()
  })
})

describe('outside the page', () => {
  let handlers: Map<string, (() => void) | null>
  let session: { metadata: unknown; setActionHandler: (name: string, press: (() => void) | null) => void }

  beforeEach(() => {
    handlers = new Map()
    session = { metadata: null, setActionHandler: (name, press) => void handlers.set(name, press) }
    Object.defineProperty(navigator, 'mediaSession', { configurable: true, value: session })
    vi.stubGlobal(
      'MediaMetadata',
      class {
        constructor(public said: unknown) {}
      },
    )
  })

  afterEach(() => {
    delete (navigator as { mediaSession?: unknown }).mediaSession
  })

  it('tells the system what plays, and takes its play, pause and next keys', async () => {
    await tuned()

    expect(session.metadata).toEqual({
      said: {
        title: tide.title,
        artist: 'Ada',
        album: RADIO.title,
        artwork: [
          { src: tide.coverSmall, sizes: '320x320', type: 'image/jpeg' },
          { src: tide.cover, sizes: '1400x1400', type: 'image/jpeg' },
        ],
      },
    })

    act(() => handlers.get('pause')!())
    expect(play().dataset.state).toBe('paused')
    act(() => handlers.get('play')!())
    expect(play().dataset.state).toBe('loading')
    act(() => handlers.get('nexttrack')!())
    expect(within(strip()).getByRole('link', { name: fog.title })).toBeTruthy()
    expect(session.metadata).toMatchObject({ said: { title: fog.title, artist: 'Grace' } })
  })

  it('lets go of the keys when the page goes', async () => {
    await tuned()

    cleanup()
    expect([...handlers.values()]).toEqual([null, null, null])
  })
})

describe('a browser with no audio context', () => {
  it('plays one piece after another on one element, and moves that element\'s own volume', async () => {
    vi.stubGlobal('AudioContext', undefined)
    await tuned()

    expect(decks()[1].getAttribute('src')).toBeNull()
    expect(decks()[0].volume).toBe(1)

    set(decks()[0], 'duration', 360)
    decks()[0].currentTime = 360
    set(decks()[0], 'ended', true)
    says(decks()[0], 'ended')
    expect(decks()[0].getAttribute('src')).toBe(fog.audio)
    expect(decks()[0].paused).toBe(false)
    expect(decks()[1].getAttribute('src')).toBeNull()
  })

  it('fades by the page\'s clock, a step at a time, and stops stepping when the fade has arrived', () => {
    vi.stubGlobal('AudioContext', undefined)
    vi.useFakeTimers()
    const elements = [document.createElement('audio'), document.createElement('audio')]
    const mix = createMix(elements)

    expect(mix.wake()).toBe(false)
    expect(mix.spectrum(new Uint8Array(4))).toBe(false)

    mix.fade(0, 0, 2)
    vi.advanceTimersByTime(1000)
    expect(elements[0].volume).toBeCloseTo(Math.cos(Math.PI / 4), 1)

    vi.advanceTimersByTime(1100)
    expect(elements[0].volume).toBeCloseTo(0, 5)
    expect(vi.getTimerCount()).toBe(0)
  })
})
