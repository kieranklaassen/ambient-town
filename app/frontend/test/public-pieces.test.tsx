// @vitest-environment jsdom
//
// The public place for published pieces: its list, a piece's page, and the player that keeps
// playing between them.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page. What
// plays is proven against a stand-in beside its module (pages/public-pieces/playback.test.ts),
// and what the server renders in ssr/render.test.ts, where there is no window.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { StrictMode, useState, type ComponentType, type ReactNode } from 'react'
import { hydrateRoot } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

// Inertia is not running here. What stands in for it does what it does with these pages: a
// link asks for an address, and the answer is either a page, drawn inside the layout the page
// names, or a refusal that whoever listens for it may take.
const inertia = vi.hoisted(() => ({
  heard: new Map<string, Set<(event: { detail: unknown; preventDefault: () => void }) => void>>(),
  visit: (address: string): void => {
    throw new Error(`nothing is open to visit ${address} from`)
  },
  /** The address of the page that is open, which a reload asks for again. */
  at: '',
  /** Every visit the page itself asked for, a reload under the address it read again. */
  asked: [] as string[],
}))

vi.mock('@inertiajs/react', async () => {
  const { createElement } = await import('react')
  return {
    Link: ({ href, children, onClick, ...rest }: { href: string; children?: ReactNode; onClick?: () => void }) =>
      createElement(
        'a',
        {
          ...rest,
          href,
          'data-visits': '',
          onClick: (event: { preventDefault: () => void }) => {
            // What the page does on the press comes first, then the visit, as in Inertia's own link.
            onClick?.()
            event.preventDefault()
            inertia.visit(href)
          },
        },
        children,
      ),
    router: {
      on: (name: string, hear: (event: { detail: unknown; preventDefault: () => void }) => void) => {
        if (!inertia.heard.has(name)) inertia.heard.set(name, new Set())
        inertia.heard.get(name)!.add(hear)
        return () => inertia.heard.get(name)!.delete(hear)
      },
      // A visit the page asks for itself, and the page it is on read again: each says when it has ended.
      visit: (address: string, options?: { onFinish?: () => void }) => {
        inertia.asked.push(address)
        inertia.visit(address)
        options?.onFinish?.()
      },
      reload: (options?: { onFinish?: () => void }) => {
        inertia.asked.push(inertia.at)
        inertia.visit(inertia.at)
        options?.onFinish?.()
      },
    },
  }
})

// The script that plays a playable piece is not here either: it is asked for by its address
// (pages/public-pieces/stage-engine.ts). What stands in for it keeps each piece it was asked to
// open, and the test says when one arrives and as what.
const script = vi.hoisted(() => ({
  /** Whether the script has arrived by the time of a press. */
  atHand: true,
  /** Thrown by the script the moment it is asked to open a piece: a browser that will not make an audio context. */
  thrown: null as unknown,
  /** The script itself cannot be fetched. */
  lost: false,
  /** Each piece it was asked to begin opening, with how often a press woke its sound. */
  asked: [] as { options: { url: string; progress?: (progress: unknown) => void }; arrive: (stage: unknown) => void; fail: (why: unknown) => void; woken: number }[],
  fetched: [] as string[],
}))

vi.mock('@/pages/public-pieces/stage-engine', async (original) => {
  const engine = {
    beginStage: (options: (typeof script.asked)[number]['options']) => {
      if (script.thrown !== null) throw script.thrown
      const asked = { options, arrive: (_stage: unknown) => {}, fail: (_why: unknown) => {}, woken: 0 }
      const opened = new Promise((arrive, fail) => Object.assign(asked, { arrive, fail }))
      script.asked.push(asked)
      return { opened, wake: () => void (asked.woken += 1) }
    },
  }
  return {
    ...(await original<typeof import('@/pages/public-pieces/stage-engine')>()),
    engineAt: async (url: string) => {
      script.fetched.push(url)
      if (script.lost) throw new TypeError(`Failed to fetch dynamically imported module: ${url}`)
      return engine
    },
    engineAtHand: () => (script.atHand ? engine : null),
  }
})

import { PLACE } from '@/lib/place'
import { RADIO } from '@/lib/radio'
import { GONE, HOME, LIST, OWN, PAGER, PIECE, PLAYER, STAGE } from '@/pages/public-pieces/copy'
import { pages } from '@/pages/public-pieces/pages'
import { pagePath, type PublicPiece } from '@/pages/public-pieces/piece'
import { forgetAsked } from '@/pages/public-pieces/stage-engine'
import type { Stage, StageState } from '@/player/stage'

function piece(slug: string, more: Partial<PublicPiece>): PublicPiece {
  return {
    slug,
    title: slug,
    by: 'Ada',
    durationSec: 200,
    publishedOn: '7 October 2026',
    wave: [10, 60, 100, 35],
    tags: [],
    description: '',
    path: `${PLACE.path}/${slug}`,
    kind: 'audio',
    audio: `${PLACE.path}/${slug}/audio`,
    file: null,
    cover: `${PLACE.path}/${slug}/cover`,
    coverSmall: `${PLACE.path}/${slug}/cover-small`,
    ...more,
  }
}

const tide = piece('low-tide-k3x9qa', { title: 'Low tide', durationSec: 361.2, tags: ['slow', 'field'], description: 'One take.\nNo edits.' })
const fog = piece('fog-b2m4zt', { title: 'Fog', by: 'Grace', publishedOn: '6 October 2026' })
const dusk = piece('dusk-9qw1ee', { title: 'Dusk', by: null, durationSec: 75, publishedOn: '5 October 2026', cover: null, coverSmall: null })

/** A playable piece: its file in the place of an audio file, and no wave. */
const harbour = piece('harbour-7hk2pd', {
  title: 'Harbour',
  by: 'Grace',
  kind: 'playable',
  audio: null,
  file: `${PLACE.path}/harbour-7hk2pd/piece`,
  durationSec: 32,
  wave: [],
  publishedOn: '8 October 2026',
})
/** A playable piece that was published with audio beside it: its file, and a recording of it with a wave and a length. */
const estuary = piece('estuary-4vd8ns', {
  title: 'Estuary',
  kind: 'playable',
  file: `${PLACE.path}/estuary-4vd8ns/piece`,
  durationSec: 245,
  publishedOn: '8 October 2026',
})
const ENGINE = '/vite-test/assets/playable-abc123.js'

interface Answer {
  component: string
  props: { title: string } & Record<string, unknown>
}

const list = (pieces: PublicPiece[], more: Record<string, unknown> = {}): Answer => ({
  component: 'public-pieces/index',
  props: { title: PLACE.title, pieces, page: 1, older: false, newer: false, ...more },
})

const page = (shown: PublicPiece): Answer => ({
  component: 'public-pieces/show',
  props: { title: `${shown.title}, on ${PLACE.name}`, piece: shown, ...(shown.kind === 'playable' ? { engine: ENGINE } : {}) },
})

/** What the server answers with, by address. An address that is not here answers 404. */
let answers: Map<string, Answer>

/** The site as Inertia holds it: the page that was answered, inside the layout it names, which stays while pages come and go. */
function Site({ first }: { first: Answer }) {
  const [at, setAt] = useState({ answer: first, visits: 0 })
  // A refusal nobody took: Inertia lays the server's own page for it over this one.
  const [refused, setRefused] = useState<number | null>(null)
  inertia.visit = (address) => {
    for (const hear of inertia.heard.get('start') ?? []) hear({ detail: {}, preventDefault: () => {} })
    const answer = answers.get(address)
    if (answer) {
      inertia.at = address
      return setAt((before) => ({ answer, visits: before.visits + 1 }))
    }
    let taken = false
    for (const hear of inertia.heard.get('httpException') ?? []) {
      hear({ detail: { response: { status: 404 } }, preventDefault: () => (taken = true) })
    }
    if (!taken) setRefused(404)
  }
  const Page = pages[at.answer.component] as ComponentType<Answer['props']> & { layout: ComponentType<Answer['props'] & { children: ReactNode }> }
  return (
    <StrictMode>
      <Page.layout {...at.answer.props}>
        <Page key={at.visits} {...at.answer.props} />
      </Page.layout>
      {refused && <dialog open>{refused}</dialog>}
    </StrictMode>
  )
}

function open(address: string) {
  inertia.at = address
  return render(<Site first={answers.get(address)!} />)
}

/**
 * The account's side of the server, which a page asks with `fetch`: which pieces are the
 * visitor's own, and a delete. Nobody is signed in until a test says who is.
 */
const account = {
  /** The visitor's published pieces, as the server names them: none for a stranger. */
  mine: [] as { slug: string; uid: string }[],
  /** What a delete is refused with; null deletes. */
  refusal: null as { status: number; error?: string } | null,
  /** Every request, in order. */
  asked: [] as { path: string; method: string; token: string | undefined }[],
}

/** The visitor is signed in to the account that published these pieces. */
const signedIn = (...own: PublicPiece[]) => {
  account.mine = own.map((mine) => ({ slug: mine.slug, uid: `uid-${mine.slug}` }))
}

/** Until what was asked of the server has been answered and drawn. */
const answered = () => act(() => new Promise<void>((done) => setTimeout(done)))

/** A page, opened, once the server has said which pieces are the visitor's. */
async function opened(address: string) {
  const page = open(address)
  await answered()
  return page
}

const set = (element: HTMLMediaElement, name: 'paused' | 'duration', value: unknown) =>
  Object.defineProperty(element, name, { configurable: true, writable: true, value })

/** The one element everything plays through. The browser's own control on a piece's page is the other. */
const sound = () => document.querySelector('audio:not([controls])') as HTMLAudioElement
const own = () => document.querySelector('audio[controls]') as HTMLAudioElement
/** A piece's row of the list, and the title in it that leads to the piece's page. */
const title = (of: PublicPiece) => within(document.querySelector('ol')!).getByRole('link', { name: of.title })
const row = (of: PublicPiece) => title(of).closest('li') as HTMLElement
const play = (of: PublicPiece, inside: HTMLElement = document.body) =>
  within(inside).getByRole('button', { name: new RegExp(`^(${PLAYER.play}|${PLAYER.pause}) ${of.title}$`) })
const wave = (inside: HTMLElement) => inside.querySelector('.wave') as HTMLElement
const bar = () => screen.getByRole('region', { name: PLAYER.bar })
/** On a playable piece's page, the audio that was published beside it: its label and what plays it. */
const recording = () => document.querySelector('.piece-recording') as HTMLElement
const frame = () => act(() => new Promise<void>((drawn) => requestAnimationFrame(() => drawn())))
/** Delete, on a piece of the visitor's own, where it is shown; the question it asks, and the question's two answers. */
const remove = (of: PublicPiece) => screen.queryByRole('button', { name: `${OWN.delete} ${of.title}` })
const question = (of: PublicPiece) => screen.queryByRole('group', { name: `${OWN.delete} ${of.title}` })
const answer = (of: PublicPiece, name: string) => within(question(of)!).getByRole('button', { name }) as HTMLButtonElement

/** A press on a wave, at a part of its width from 0 to 1. */
function press(on: HTMLElement, part: number) {
  on.getBoundingClientRect = () => ({ left: 100, width: 200, top: 0, height: 32, right: 300, bottom: 32, x: 100, y: 0, toJSON: () => ({}) })
  fireEvent.pointerDown(on, { button: 0, clientX: 100 + 200 * part })
  fireEvent.pointerUp(on, { button: 0, clientX: 100 + 200 * part })
}

beforeEach(() => {
  answers = new Map([
    [PLACE.path, list([tide, fog, dusk])],
    [tide.path, page(tide)],
    [fog.path, page(fog)],
    [dusk.path, page(dusk)],
    [harbour.path, page(harbour)],
    [estuary.path, page(estuary)],
  ])
  inertia.heard.clear()
  inertia.asked.length = 0
  account.mine = []
  account.refusal = null
  account.asked.length = 0
  vi.stubGlobal('fetch', async (path: string, init: RequestInit = {}) => {
    const method = init.method ?? 'GET'
    account.asked.push({ path, method, token: (init.headers as Record<string, string>)['X-CSRF-Token'] })
    if (method === 'GET') return Response.json(account.mine.length > 0 ? { pieces: account.mine, token: 'a token' } : { pieces: [] })
    if (account.refusal) return Response.json({ error: account.refusal.error }, { status: account.refusal.status })
    return Response.json({ pieces: [] })
  })
  script.atHand = true
  script.thrown = null
  script.lost = false
  script.asked.length = 0
  script.fetched.length = 0
  forgetAsked()
  // jsdom's element plays nothing: it keeps its source and its time, and here whether it is paused.
  vi.spyOn(HTMLMediaElement.prototype, 'play').mockImplementation(function (this: HTMLMediaElement) {
    set(this, 'paused', false)
    return Promise.resolve()
  })
  vi.spyOn(HTMLMediaElement.prototype, 'pause').mockImplementation(function (this: HTMLMediaElement) {
    set(this, 'paused', true)
  })
  // A browser's element is paused by a new source, until it is played again.
  vi.spyOn(HTMLMediaElement.prototype, 'src', 'set').mockImplementation(function (this: HTMLMediaElement, source: string) {
    this.setAttribute('src', source)
    set(this, 'paused', true)
  })
  HTMLElement.prototype.setPointerCapture = vi.fn<HTMLElement['setPointerCapture']>()
  document.title = 'before'
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  delete (HTMLElement.prototype as Partial<HTMLElement>).setPointerCapture
})

describe('the list', () => {
  it('shows each piece’s title as a link to its page, its maker, its length in minutes and seconds, and its date', () => {
    open(PLACE.path)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(PLACE.title)
    for (const shown of [tide, fog, dusk]) {
      expect(title(shown).getAttribute('href')).toBe(shown.path)
      expect(within(row(shown)).getByText(shown.publishedOn)).toBeTruthy()
    }
    expect(within(row(tide)).getByText('Ada')).toBeTruthy()
    expect(within(row(tide)).getByText('6:01')).toBeTruthy()
    expect(within(row(fog)).getByText('Grace')).toBeTruthy()
    expect(within(row(fog)).getByText('3:20')).toBeTruthy()
    expect(within(row(dusk)).getByText('1:15')).toBeTruthy()
    expect([...document.querySelectorAll('ol li')].map((line) => within(line as HTMLElement).getAllByRole('link')[0].textContent)).toEqual(['Low tide', 'Fog', 'Dusk'])
  })

  it('shows no line for a maker when the piece has no name beside it', () => {
    open(PLACE.path)

    expect(row(tide).querySelector('.piece-by')?.textContent).toBe('Ada')
    expect(row(dusk).querySelector('.piece-by')).toBeNull()
  })

  it('shows the small cover at a fixed size, asked for only as it comes near, and a plain block where there is none', () => {
    open(PLACE.path)

    const cover = row(tide).querySelector('img')!
    expect(cover.getAttribute('src')).toBe(tide.coverSmall)
    expect(cover.getAttribute('loading')).toBe('lazy')
    expect(Number(cover.getAttribute('width'))).toBeGreaterThan(0)
    expect(cover.getAttribute('width')).toBe(cover.getAttribute('height'))
    expect(row(dusk).querySelector('img')).toBeNull()
    expect(row(dusk).querySelector('.piece-cover')).not.toBeNull()
  })

  it('draws each piece’s wave from its numbers, and a wave to press on for a piece that has none', () => {
    answers.set(PLACE.path, list([tide, piece('bare', { title: 'Bare', wave: [] })]))
    open(PLACE.path)

    const drawn = [...document.querySelectorAll('ol li')].map((line) => line.querySelector('.wave path')?.getAttribute('d') ?? '')
    // One bar a number: four for the first, and a line across for the piece with none.
    expect(drawn[0].match(/M/g)).toHaveLength(4)
    expect(drawn[1].match(/M/g)).toHaveLength(1)
  })

  it('says so when nothing is published, and where publishing is done', () => {
    answers.set(PLACE.path, list([]))
    open(PLACE.path)

    expect(screen.getByText(LIST.empty)).toBeTruthy()
    const where = screen.getByText(LIST.where, { exact: false })
    expect(within(where).getByRole('link', { name: HOME.name }).getAttribute('href')).toBe('/')
    expect(document.querySelector('ol')).toBeNull()
    expect(screen.queryByRole('navigation', { name: PAGER.label })).toBeNull()
  })

  it('leads to older and newer pages by their numbers, and to the newest from further back', () => {
    answers.set(PLACE.path, list([tide], { older: true }))
    open(PLACE.path)
    const pager = () => within(screen.getByRole('navigation', { name: PAGER.label }))
    expect(pager().getByRole('link', { name: PAGER.older }).getAttribute('href')).toBe(`${PLACE.path}/page/2`)
    expect(pager().queryByRole('link', { name: PAGER.newer })).toBeNull()
    expect(pager().queryByRole('link', { name: PAGER.newest })).toBeNull()

    cleanup()
    answers.set(PLACE.path, list([tide], { page: 2, newer: true }))
    open(PLACE.path)
    expect(pager().getByRole('link', { name: PAGER.newer }).getAttribute('href')).toBe(PLACE.path)
    expect(pager().queryByRole('link', { name: PAGER.older })).toBeNull()
    expect(pager().queryByRole('link', { name: PAGER.newest })).toBeNull()

    cleanup()
    answers.set(PLACE.path, list([tide], { page: 3, newer: true, older: true }))
    open(PLACE.path)
    expect(pager().getByRole('link', { name: PAGER.newest }).getAttribute('href')).toBe(PLACE.path)
    expect(pager().getByRole('link', { name: PAGER.newer }).getAttribute('href')).toBe(`${PLACE.path}/page/2`)
    expect(pager().getByRole('link', { name: PAGER.older }).getAttribute('href')).toBe(`${PLACE.path}/page/4`)
    // Each is a visit inside these pages, so what plays goes on.
    for (const link of pager().getAllByRole('link')) expect(link.hasAttribute('data-visits')).toBe(true)
  })
})

describe('the bar at the top', () => {
  it('leads to the list by the place’s name on every page, and to Ambient Town by a plain link', () => {
    for (const address of [PLACE.path, tide.path]) {
      open(address)
      const top = within(screen.getByRole('banner'))
      const name = top.getByRole('link', { name: PLACE.title })
      expect(name.getAttribute('href')).toBe(PLACE.path)
      expect(name.hasAttribute('data-visits')).toBe(true)
      const home = top.getByRole('link', { name: HOME.name })
      expect(home.getAttribute('href')).toBe('/')
      expect(home.hasAttribute('data-visits')).toBe(false)
      cleanup()
    }
  })

  it('leads to the radio by a plain link, since the radio is a page of its own', () => {
    open(PLACE.path)
    const radio = within(screen.getByRole('banner')).getByRole('link', { name: RADIO.title })
    expect(radio.getAttribute('href')).toBe(RADIO.path)
    expect(radio.hasAttribute('data-visits')).toBe(false)
  })
})

describe('a piece’s page', () => {
  it('shows the large cover, the whole title, its maker, its date, its tags and its description', () => {
    open(tide.path)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Low tide')
    expect(screen.getByText(`${PIECE.by} Ada`)).toBeTruthy()
    expect(screen.getByText(`${PIECE.published} 7 October 2026`)).toBeTruthy()
    expect(screen.getByText('6:01')).toBeTruthy()
    expect((screen.getByRole('img') as HTMLImageElement).getAttribute('src')).toBe(tide.cover)
    expect(screen.getAllByRole('listitem').map((tag) => tag.textContent)).toEqual(['slow', 'field'])
    expect(document.querySelector('.piece-description')!.textContent).toBe('One take.\nNo edits.')
  })

  it('shows a piece with no name, no cover, no tags and no description without them', () => {
    open(dusk.path)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Dusk')
    expect(document.querySelector('.piece-by')).toBeNull()
    expect(screen.queryByRole('img')).toBeNull()
    expect(document.querySelector('.piece-cover')).not.toBeNull()
    expect(screen.queryAllByRole('listitem')).toEqual([])
    expect(document.querySelector('.piece-description')).toBeNull()
  })

  it('shows markup and an address in a description, a title, a tag or a name as the text they are', () => {
    const written = '<b>Loud</b> <a href="https://example.com">here</a> https://example.com <script>alert(1)</script>'
    const marked = piece('marked', { title: written, by: written, description: written, tags: [written] })
    answers.set(marked.path, page(marked))
    open(marked.path)

    const article = screen.getByRole('article')
    expect(article.querySelector('.piece-description')!.textContent).toBe(written)
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(written)
    expect(screen.getByRole('listitem').textContent).toBe(written)
    expect(article.querySelectorAll('a, b, script')).toHaveLength(0)
  })

  it('copies the piece’s address with Copy link, and says so', async () => {
    const copied: string[] = []
    Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText: (text: string) => Promise.resolve(void copied.push(text)) } })
    open(tide.path)

    await act(async () => fireEvent.click(screen.getByRole('button', { name: PIECE.copy })))

    expect(copied).toEqual([`${window.location.origin}${tide.path}`])
    expect(screen.getByRole('button', { name: PIECE.copied })).toBeTruthy()
    delete (navigator as { clipboard?: unknown }).clipboard
  })

  it('is rendered with the browser’s own audio control, and hides it once the script has the page', async () => {
    const answer = page(tide)
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Site first={answer} />)
    document.body.append(container)
    expect(own().getAttribute('src')).toBe(tide.audio)
    expect(own().getAttribute('preload')).toBe('none')
    expect(own().hidden).toBe(false)

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Site first={answer} />)
    })

    expect(own().hidden).toBe(true)
    // Nothing was started on it, so nothing is loaded: the bar at the foot waits for a play.
    expect(sound().getAttribute('src')).toBeNull()
    expect(screen.queryByRole('region', { name: PLAYER.bar })).toBeNull()

    await act(async () => root?.unmount())
    container.remove()
  })

  it('carries on a piece started on the browser’s own control from the same second, and pauses the control', async () => {
    const answer = page(tide)
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Site first={answer} />)
    document.body.append(container)
    // Played on the control before the script arrived.
    own().currentTime = 42
    set(own(), 'paused', false)

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Site first={answer} />)
    })

    expect(sound().getAttribute('src')).toBe(tide.audio)
    expect(sound().currentTime).toBe(42)
    expect(sound().paused).toBe(false)
    expect(own().paused).toBe(true)
    expect(own().hidden).toBe(true)
    expect(within(bar()).getByRole('link', { name: 'Low tide' })).toBeTruthy()

    await act(async () => root?.unmount())
    container.remove()
  })

  it('takes a control that was paused part of the way through as it is: at its second, and paused', async () => {
    const answer = page(tide)
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Site first={answer} />)
    document.body.append(container)
    own().currentTime = 42

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Site first={answer} />)
    })

    expect(sound().getAttribute('src')).toBe(tide.audio)
    expect(sound().currentTime).toBe(42)
    expect(sound().paused).toBe(true)
    expect(play(tide, bar()).getAttribute('aria-label')).toBe(`${PLAYER.play} Low tide`)

    await act(async () => root?.unmount())
    container.remove()
  })

  it('is taken over in the browser without a word of complaint', async () => {
    const complaints = vi.spyOn(console, 'error').mockImplementation(() => {})
    for (const answer of [page(tide), list([tide, fog, dusk])]) {
      const container = document.createElement('div')
      container.innerHTML = renderToString(<Site first={answer} />)
      document.body.append(container)

      let root: ReturnType<typeof hydrateRoot> | undefined
      await act(async () => {
        root = hydrateRoot(container, <Site first={answer} />, { onRecoverableError: (error) => console.error(error) })
      })

      expect(complaints.mock.calls).toEqual([])
      await act(async () => root?.unmount())
      container.remove()
    }
  })
})

describe('playing', () => {
  it('asks for no sound until a play is pressed', () => {
    open(PLACE.path)

    expect(sound().getAttribute('preload')).toBe('none')
    expect(sound().getAttribute('src')).toBeNull()
    expect(screen.queryByRole('region', { name: PLAYER.bar })).toBeNull()
  })

  it('plays a row from its audio address, pauses it on a second press, and moves to another row', () => {
    open(PLACE.path)

    fireEvent.click(play(tide, row(tide)))
    expect(sound().getAttribute('src')).toBe(tide.audio)
    expect(sound().paused).toBe(false)

    fireEvent.click(play(tide, row(tide)))
    expect(sound().paused).toBe(true)
    expect(sound().getAttribute('src')).toBe(tide.audio)

    fireEvent.click(play(fog, row(fog)))
    expect(sound().getAttribute('src')).toBe(fog.audio)
    expect(sound().paused).toBe(false)
    expect(document.querySelectorAll('audio')).toHaveLength(1)
  })

  it('marks the control as loading from the press until the element says it plays', () => {
    open(PLACE.path)
    const control = () => play(tide, row(tide))
    expect(control().getAttribute('aria-label')).toBe(`${PLAYER.play} Low tide`)
    expect(control().getAttribute('data-state')).toBe('stopped')

    fireEvent.click(control())
    expect(control().getAttribute('data-state')).toBe('loading')
    expect(control().getAttribute('aria-busy')).toBe('true')
    expect(control().getAttribute('aria-label')).toBe(`${PLAYER.pause} Low tide`)
    // The other rows are not waiting for anything.
    expect(play(fog, row(fog)).getAttribute('data-state')).toBe('stopped')

    fireEvent.playing(sound())
    expect(control().getAttribute('data-state')).toBe('playing')
    expect(control().getAttribute('aria-busy')).toBeNull()
    expect(control().getAttribute('aria-label')).toBe(`${PLAYER.pause} Low tide`)
  })

  it('shows what plays in a bar at the foot from the first play on, with the elapsed and the whole time', async () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    fireEvent.playing(sound())

    expect(within(bar()).getByRole('link', { name: 'Fog' }).getAttribute('href')).toBe(fog.path)
    expect(within(bar()).getByText('Grace')).toBeTruthy()
    expect(bar().querySelector('.piece-times')!.textContent).toBe('0:00 / 3:20')

    // The element's own clock and its own length, once it has read the file.
    set(sound(), 'duration', 190)
    sound().currentTime = 65
    await frame()
    expect(bar().querySelector('.piece-times')!.textContent).toBe('1:05 / 3:10')

    // It stays when the piece is paused.
    fireEvent.click(play(fog, bar()))
    expect(sound().paused).toBe(true)
    expect(within(bar()).getByRole('link', { name: 'Fog' })).toBeTruthy()
  })

  it('seeks to three quarters of the length with a press at three quarters of the wave: the server’s length until the element knows its own', () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))

    press(wave(row(fog)), 0.75)
    expect(sound().currentTime).toBe(150)

    set(sound(), 'duration', 180)
    fireEvent.loadedMetadata(sound())
    press(wave(row(fog)), 0.75)
    expect(sound().currentTime).toBe(135)
    expect(sound().getAttribute('src')).toBe(fog.audio)
  })

  it('follows a drag across the wave of the piece that is loaded, and does nothing with a drag the browser took for a scroll', () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    const on = wave(row(fog))
    on.getBoundingClientRect = () => ({ left: 100, width: 200, top: 0, height: 32, right: 300, bottom: 32, x: 100, y: 0, toJSON: () => ({}) })

    fireEvent.pointerDown(on, { button: 0, clientX: 150 })
    fireEvent.pointerMove(on, { clientX: 200 })
    expect(sound().currentTime).toBe(100)
    fireEvent.pointerMove(on, { clientX: 400 })
    expect(sound().currentTime).toBe(200)
    fireEvent.pointerUp(on, { clientX: 120 })
    expect(sound().currentTime).toBe(20)

    // Nothing is held now, so a pointer passing over moves nothing.
    fireEvent.pointerMove(on, { clientX: 250 })
    expect(sound().currentTime).toBe(20)

    fireEvent.pointerDown(on, { button: 0, clientX: 250 })
    fireEvent.pointerCancel(on, { clientX: 250 })
    fireEvent.pointerUp(on, { clientX: 250 })
    expect(sound().currentTime).toBe(20)
  })

  it('loads a row that is not loaded with a press at half of its wave and plays it from half its length: that wave is then the slider, and the one before is not', () => {
    open(PLACE.path)
    fireEvent.click(play(tide, row(tide)))
    expect(within(row(tide)).getByRole('slider')).toBe(wave(row(tide)))
    expect(wave(row(tide)).tabIndex).toBe(0)
    expect(within(row(fog)).queryByRole('slider')).toBeNull()
    expect(wave(row(fog)).hasAttribute('tabindex')).toBe(false)

    press(wave(row(fog)), 0.5)

    expect(sound().getAttribute('src')).toBe(fog.audio)
    expect(sound().currentTime).toBe(100)
    expect(sound().paused).toBe(false)
    expect(within(row(fog)).getByRole('slider')).toBe(wave(row(fog)))
    expect(wave(row(fog)).tabIndex).toBe(0)
    expect(within(row(tide)).queryByRole('slider')).toBeNull()
    expect(wave(row(tide)).hasAttribute('tabindex')).toBe(false)
  })

  it('answers the arrow keys, Home and End on the wave of the piece that is loaded', async () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    set(sound(), 'duration', 200)
    fireEvent.loadedMetadata(sound())
    const slider = within(row(fog)).getByRole('slider')
    expect(slider.getAttribute('aria-label')).toBe(`${PLAYER.seek} Fog`)

    fireEvent.keyDown(slider, { key: 'ArrowRight' })
    fireEvent.keyDown(slider, { key: 'ArrowRight' })
    expect(sound().currentTime).toBe(10)
    fireEvent.keyDown(slider, { key: 'ArrowLeft' })
    expect(sound().currentTime).toBe(5)
    fireEvent.keyDown(slider, { key: 'End' })
    expect(sound().currentTime).toBe(200)
    fireEvent.keyDown(slider, { key: 'Home' })
    expect(sound().currentTime).toBe(0)
    // A key it has no use for is left to the browser.
    expect(fireEvent.keyDown(slider, { key: 'Tab' })).toBe(true)
    expect(fireEvent.keyDown(slider, { key: 'ArrowRight' })).toBe(false)

    // The slider says where the piece stands, in seconds and in words.
    sound().currentTime = 65
    await frame()
    expect(slider.getAttribute('aria-valuemin')).toBe('0')
    expect(slider.getAttribute('aria-valuemax')).toBe('200')
    expect(slider.getAttribute('aria-valuenow')).toBe('65')
    expect(slider.getAttribute('aria-valuetext')).toBe('1:05 of 3:20')
  })

  it('plays the next row when a piece ends, and stops at the end of the list', () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    fireEvent.playing(sound())

    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(dusk.audio)
    expect(sound().paused).toBe(false)
    expect(within(bar()).getByRole('link', { name: 'Dusk' })).toBeTruthy()

    fireEvent.playing(sound())
    set(sound(), 'paused', true)
    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(dusk.audio)
    expect(play(dusk, row(dusk)).getAttribute('data-state')).toBe('stopped')
    expect(play(dusk, row(dusk)).getAttribute('aria-label')).toBe(`${PLAYER.play} Dusk`)
  })

  it('stops at the end of a piece played on its own page', () => {
    open(tide.path)
    fireEvent.click(play(tide, screen.getByRole('article')))
    fireEvent.playing(sound())
    expect(sound().getAttribute('src')).toBe(tide.audio)

    set(sound(), 'paused', true)
    fireEvent.ended(sound())

    expect(sound().getAttribute('src')).toBe(tide.audio)
    expect(play(tide, screen.getByRole('article')).getAttribute('data-state')).toBe('stopped')
  })

  it('says in the bar that a piece cannot be played, and leaves the other rows playable', () => {
    open(PLACE.path)
    fireEvent.click(play(tide, row(tide)))
    expect(screen.queryByText(PLAYER.cannot)).toBeNull()

    fireEvent.error(sound())
    expect(within(bar()).getByText(PLAYER.cannot)).toBeTruthy()
    expect(within(bar()).getByRole('link', { name: 'Low tide' })).toBeTruthy()
    expect(play(tide, row(tide)).getAttribute('data-state')).toBe('stopped')

    fireEvent.click(play(fog, row(fog)))
    expect(sound().getAttribute('src')).toBe(fog.audio)
    expect(sound().paused).toBe(false)
    expect(screen.queryByText(PLAYER.cannot)).toBeNull()
  })

  it('moves on to the row after when the piece it reached by itself cannot be played', () => {
    open(PLACE.path)
    fireEvent.click(play(tide, row(tide)))
    fireEvent.playing(sound())
    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(fog.audio)

    fireEvent.error(sound())

    expect(sound().getAttribute('src')).toBe(dusk.audio)
    expect(within(bar()).getByRole('link', { name: 'Dusk' })).toBeTruthy()
    expect(screen.queryByText(PLAYER.cannot)).toBeNull()
  })

  it('gives the piece’s title, maker and cover to the browser’s own display of what plays, where it has one', () => {
    const session = { metadata: null as unknown }
    Object.defineProperty(navigator, 'mediaSession', { configurable: true, value: session })
    vi.stubGlobal(
      'MediaMetadata',
      class {
        constructor(given: object) {
          Object.assign(this, given)
        }
      },
    )
    open(PLACE.path)
    expect(session.metadata).toBeNull()

    fireEvent.click(play(tide, row(tide)))
    expect(session.metadata).toMatchObject({ title: 'Low tide', artist: 'Ada' })
    expect((session.metadata as { artwork: { src: string }[] }).artwork.map((cover) => cover.src)).toEqual([tide.coverSmall, tide.cover])

    fireEvent.click(play(dusk, row(dusk)))
    expect(session.metadata).toMatchObject({ title: 'Dusk', artist: '', artwork: [] })
    delete (navigator as { mediaSession?: unknown }).mediaSession
  })
})

describe('moving between the pages', () => {
  it('keeps the same audio element and its source from the list to a piece’s page and back by the place’s name, and gives each page its title', () => {
    open(PLACE.path)
    expect(document.title).toBe(PLACE.title)
    fireEvent.click(play(fog, row(fog)))
    fireEvent.playing(sound())
    const playing = sound()

    fireEvent.click(title(tide))

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Low tide')
    expect(document.title).toBe(page(tide).props.title)
    expect(sound()).toBe(playing)
    expect(sound().getAttribute('src')).toBe(fog.audio)
    expect(sound().paused).toBe(false)
    expect(within(bar()).getByRole('link', { name: 'Fog' })).toBeTruthy()
    // The page arrived by a visit, so the script already has it: the browser's own control is never shown.
    expect(own().hidden).toBe(true)

    fireEvent.click(within(screen.getByRole('banner')).getByRole('link', { name: PLACE.title }))

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(PLACE.title)
    expect(document.title).toBe(PLACE.title)
    expect(sound()).toBe(playing)
    expect(sound().getAttribute('src')).toBe(fog.audio)
    expect(sound().paused).toBe(false)
    expect(play(fog, row(fog)).getAttribute('data-state')).toBe('playing')
  })

  it('pauses and plays, seeks, and leads to the piece that plays from the bar at the foot of another piece’s page', () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    fireEvent.playing(sound())
    fireEvent.click(title(tide))
    const article = screen.getByRole('article')
    // The page's own play is this page's piece, which is not the one playing.
    expect(play(tide, article).getAttribute('data-state')).toBe('stopped')
    expect(within(article).queryByRole('slider')).toBeNull()

    fireEvent.click(play(fog, bar()))
    expect(sound().paused).toBe(true)
    expect(sound().getAttribute('src')).toBe(fog.audio)
    fireEvent.click(play(fog, bar()))
    expect(sound().paused).toBe(false)

    expect(within(bar()).getByRole('slider')).toBe(wave(bar()))
    press(wave(bar()), 0.25)
    expect(sound().currentTime).toBe(50)
    expect(sound().getAttribute('src')).toBe(fog.audio)

    fireEvent.click(within(bar()).getByRole('link', { name: 'Fog' }))
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Fog')
    expect(sound().getAttribute('src')).toBe(fog.audio)
    expect(sound().paused).toBe(false)
  })

  it('plays on from a piece’s page down the list the piece was started from', () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    fireEvent.playing(sound())
    fireEvent.click(title(fog))

    fireEvent.ended(sound())

    expect(sound().getAttribute('src')).toBe(dusk.audio)
  })

  it('says in place that a piece is gone when a visit comes back 404, and leaves the page and the sound as they were', () => {
    open(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    fireEvent.playing(sound())
    answers.delete(tide.path)
    expect(screen.queryByText(GONE)).toBeNull()

    fireEvent.click(title(tide))

    expect(screen.getByText(GONE).getAttribute('role')).toBe('status')
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(PLACE.title)
    expect(row(tide)).toBeTruthy()
    expect(document.title).toBe(PLACE.title)
    expect(sound().getAttribute('src')).toBe(fog.audio)
    expect(sound().paused).toBe(false)

    // The next visit takes the sentence away.
    fireEvent.click(title(dusk))
    expect(screen.queryByText(GONE)).toBeNull()
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Dusk')
  })
})

describe('a piece of the visitor’s own', () => {
  it('shows a stranger no Delete, on the list or on a piece’s page, and asks the server once however many pages are visited', async () => {
    await opened(PLACE.path)
    expect(screen.queryByRole('button', { name: new RegExp(`^${OWN.delete}`) })).toBeNull()
    expect(document.querySelector('[data-own]')).toBeNull()

    fireEvent.click(title(tide))
    await answered()
    expect(screen.queryByRole('button', { name: new RegExp(`^${OWN.delete}`) })).toBeNull()

    fireEvent.click(within(screen.getByRole('banner')).getByRole('link', { name: PLACE.title }))
    await answered()
    expect(account.asked).toEqual([{ path: '/published/mine', method: 'GET', token: undefined }])
  })

  it('shows Delete on the rows the server says are the visitor’s, and on no other, once it has said so', async () => {
    signedIn(fog)
    open(PLACE.path)
    // As the server rendered it, and as a stranger has it: nothing says whose a piece is.
    expect(remove(fog)).toBeNull()

    await answered()

    expect(within(row(fog)).getByRole('button', { name: `${OWN.delete} Fog` }).textContent).toBe(OWN.delete)
    expect(row(fog).hasAttribute('data-own')).toBe(true)
    expect(remove(tide)).toBeNull()
    expect(remove(dusk)).toBeNull()
    expect(row(tide).hasAttribute('data-own')).toBe(false)
    expect(question(fog)).toBeNull()
  })

  it('asks first, in the row: Keep has the focus, leaves the piece where it is, and hands the focus back to Delete', async () => {
    signedIn(fog)
    await opened(PLACE.path)

    fireEvent.click(remove(fog)!)

    expect(row(fog).contains(question(fog))).toBe(true)
    expect(question(fog)!.textContent).toContain(OWN.ask('Fog', false))
    expect(OWN.ask('Fog', false)).toContain('its audio')
    expect(document.activeElement).toBe(answer(fog, OWN.keep))
    // The question stands where Delete stood.
    expect(remove(fog)).toBeNull()

    fireEvent.click(answer(fog, OWN.keep))

    expect(question(fog)).toBeNull()
    expect(document.activeElement).toBe(remove(fog))
    expect(row(fog)).toBeTruthy()
    expect(account.asked.filter((asked) => asked.method === 'DELETE')).toEqual([])
  })

  it('deletes on the answer: the row goes, the list is read again, and the foot says so until the next visit', async () => {
    signedIn(fog, dusk)
    await opened(PLACE.path)
    fireEvent.click(remove(fog)!)
    // What the server answers once the piece is gone.
    answers.set(PLACE.path, list([tide, dusk]))
    answers.delete(fog.path)

    fireEvent.click(answer(fog, OWN.yes))
    await answered()

    expect(account.asked.at(-1)).toEqual({ path: `/published/uid-${fog.slug}`, method: 'DELETE', token: 'a token' })
    expect(inertia.asked).toEqual([PLACE.path])
    expect(screen.queryByRole('link', { name: 'Fog' })).toBeNull()
    expect(row(tide)).toBeTruthy()
    expect(screen.getByText(OWN.deleted('Fog')).getAttribute('role')).toBe('status')
    // The piece that is left is still the visitor's to delete.
    expect(remove(dusk)).toBeTruthy()

    fireEvent.click(title(tide))
    expect(screen.queryByText(OWN.deleted('Fog'))).toBeNull()
  })

  it('takes the row away before the list has been read again, and shows that nothing is left when it was the only one', async () => {
    signedIn(fog)
    answers.set(PLACE.path, list([fog]))
    await opened(PLACE.path)
    fireEvent.click(remove(fog)!)

    // The server's list still has the piece when it is read again: the page does not show it.
    fireEvent.click(answer(fog, OWN.yes))
    await answered()

    expect(document.querySelector('ol')).toBeNull()
    expect(screen.getByText(LIST.empty)).toBeTruthy()
  })

  it('waits for the server with both answers held, and deletes once however often the answer is pressed', async () => {
    signedIn(fog)
    await opened(PLACE.path)
    fireEvent.click(remove(fog)!)

    fireEvent.click(answer(fog, OWN.yes))
    expect(answer(fog, OWN.deleting).disabled).toBe(true)
    expect(answer(fog, OWN.keep).disabled).toBe(true)
    fireEvent.click(answer(fog, OWN.deleting))
    await answered()

    expect(account.asked.filter((asked) => asked.method === 'DELETE')).toHaveLength(1)
  })

  it('stops the piece if it was playing, and the bar at the foot goes with it', async () => {
    signedIn(fog)
    await opened(PLACE.path)
    fireEvent.click(play(fog, row(fog)))
    fireEvent.playing(sound())
    expect(bar()).toBeTruthy()
    fireEvent.click(remove(fog)!)
    answers.set(PLACE.path, list([tide, dusk]))

    fireEvent.click(answer(fog, OWN.yes))
    await answered()

    expect(sound().paused).toBe(true)
    expect(screen.queryByRole('region', { name: PLAYER.bar })).toBeNull()
  })

  it('leaves another piece playing, which no longer plays on into the one that was deleted', async () => {
    signedIn(fog)
    await opened(PLACE.path)
    fireEvent.click(play(tide, row(tide)))
    fireEvent.playing(sound())
    fireEvent.click(remove(fog)!)
    answers.set(PLACE.path, list([tide, dusk]))

    fireEvent.click(answer(fog, OWN.yes))
    await answered()

    expect(sound().paused).toBe(false)
    expect(sound().getAttribute('src')).toBe(tide.audio)
    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(dusk.audio)
  })

  it('says why when the piece was not deleted, leaves it in the list, and deletes it at the next press', async () => {
    signedIn(fog)
    await opened(PLACE.path)
    account.refusal = { status: 422, error: 'This page is out of date. Reload it and try again.' }
    fireEvent.click(remove(fog)!)

    fireEvent.click(answer(fog, OWN.yes))
    await answered()

    const why = within(question(fog)!).getByRole('alert')
    expect(why.textContent).toBe(OWN.failed('Fog', 'This page is out of date. Reload it and try again.'))
    expect(row(fog)).toBeTruthy()
    expect(inertia.asked).toEqual([])
    expect(screen.queryByText(OWN.deleted('Fog'))).toBeNull()
    expect(answer(fog, OWN.yes).disabled).toBe(false)

    account.refusal = null
    answers.set(PLACE.path, list([tide, dusk]))
    fireEvent.click(answer(fog, OWN.yes))
    await answered()

    expect(screen.queryByRole('link', { name: 'Fog' })).toBeNull()
    expect(screen.getByText(OWN.deleted('Fog'))).toBeTruthy()
  })

  it('takes the reason away with Keep, so the question is asked afresh the next time', async () => {
    signedIn(fog)
    await opened(PLACE.path)
    account.refusal = { status: 500 }
    fireEvent.click(remove(fog)!)
    fireEvent.click(answer(fog, OWN.yes))
    await answered()
    expect(within(question(fog)!).getByRole('alert').textContent).toBe(OWN.failed('Fog', OWN.answered(500)))

    fireEvent.click(answer(fog, OWN.keep))
    fireEvent.click(remove(fog)!)

    expect(within(question(fog)!).queryByRole('alert')).toBeNull()
  })

  it('leads back to the page before when the last row of a later page of the list is deleted', async () => {
    signedIn(dusk)
    answers.set(PLACE.path, list([tide, fog], { older: true }))
    answers.set(pagePath(2), list([dusk], { page: 2, newer: true }))
    await opened(pagePath(2))
    fireEvent.click(remove(dusk)!)
    // The second page is past the end of the list once its one piece is gone.
    answers.delete(pagePath(2))
    answers.set(PLACE.path, list([tide, fog]))

    fireEvent.click(answer(dusk, OWN.yes))
    await answered()

    expect(inertia.asked).toEqual([PLACE.path])
    expect(row(tide)).toBeTruthy()
    expect(screen.queryByText(GONE)).toBeNull()
    expect(screen.getByText(OWN.deleted('Dusk'))).toBeTruthy()
  })

  it('has Delete beside Copy link on the piece’s own page, and leads to the list once the piece is deleted there', async () => {
    signedIn(tide)
    await opened(tide.path)
    const about = screen.getByRole('article')
    expect(about.contains(remove(tide))).toBe(true)
    expect(remove(tide)!.previousElementSibling?.textContent).toBe(PIECE.copy)

    fireEvent.click(remove(tide)!)
    expect(about.contains(question(tide))).toBe(true)
    answers.set(PLACE.path, list([fog, dusk]))
    answers.delete(tide.path)
    fireEvent.click(answer(tide, OWN.yes))
    await answered()

    expect(account.asked.at(-1)).toEqual({ path: `/published/uid-${tide.slug}`, method: 'DELETE', token: 'a token' })
    expect(inertia.asked).toEqual([PLACE.path])
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(PLACE.title)
    expect(screen.queryByRole('link', { name: 'Low tide' })).toBeNull()
    expect(screen.getByText(OWN.deleted('Low tide'))).toBeTruthy()
  })

  it('shows no Delete on the page of someone else’s piece, to an account that has pieces of its own', async () => {
    signedIn(tide)
    await opened(fog.path)

    expect(screen.queryByRole('button', { name: new RegExp(`^${OWN.delete}`) })).toBeNull()
  })

  it('deletes a playable piece from its page, where the question says its file goes, and lets go of its stage', async () => {
    signedIn(harbour)
    await opened(harbour.path)
    fireEvent.click(stagePlay(harbour))
    const stage = await arrive()

    fireEvent.click(remove(harbour)!)
    expect(question(harbour)!.textContent).toContain(OWN.ask('Harbour', true))
    expect(OWN.ask('Harbour', true)).toContain('its file')
    answers.delete(harbour.path)
    fireEvent.click(answer(harbour, OWN.yes))
    await answered()

    expect(inertia.asked).toEqual([PLACE.path])
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(PLACE.title)
    expect(stage.close).toHaveBeenCalled()
  })

  it('asks of a playable piece with audio beside it that its file and its audio go, and the recording that plays stops with it', async () => {
    signedIn(estuary)
    await opened(estuary.path)
    fireEvent.click(play(estuary, recording()))
    expect(sound().getAttribute('src')).toBe(estuary.audio)

    fireEvent.click(remove(estuary)!)
    expect(question(estuary)!.textContent).toContain(OWN.ask('Estuary', true, true))
    expect(OWN.ask('Estuary', true, true)).toContain('its file, its audio and its cover')
    // Of a playable piece with no audio it says the file alone, as before.
    expect(OWN.ask('Harbour', true)).not.toContain('its audio')
    answers.delete(estuary.path)
    fireEvent.click(answer(estuary, OWN.yes))
    await answered()

    expect(account.asked.at(-1)).toEqual({ path: `/published/uid-${estuary.slug}`, method: 'DELETE', token: 'a token' })
    expect(inertia.asked).toEqual([PLACE.path])
    expect(screen.queryByRole('region', { name: PLAYER.bar })).toBeNull()
  })

  it('deletes a playable piece from its row of the list', async () => {
    signedIn(harbour)
    answers.set(PLACE.path, list([harbour, tide]))
    await opened(PLACE.path)
    fireEvent.click(within(row(harbour)).getByRole('button', { name: `${OWN.delete} Harbour` }))
    answers.set(PLACE.path, list([tide]))

    fireEvent.click(answer(harbour, OWN.yes))
    await answered()

    expect(screen.queryByRole('link', { name: 'Harbour' })).toBeNull()
    expect(row(tide)).toBeTruthy()
  })
})

/** Where a stage stands when its piece has just been opened: as composed, by itself, not playing. */
const OPENED: StageState = {
  name: 'Harbour',
  playing: false,
  scenes: [
    { id: 'scene-1', name: 'Dawn' },
    { id: 'scene-2', name: 'Night' },
  ],
  scene: null,
  queued: null,
  dials: [
    { id: 'energy', name: 'Energy', value: 1, rest: 1 },
    { id: 'space', name: 'Space', value: 0.5, rest: 0.5 },
    { id: 'tone', name: 'Tone', value: 0.5, rest: 0.5 },
  ],
  sounds: [
    { id: 'sound-7', name: 'Low hum', in: true, held: false, colour: '#5fb3a6' },
    { id: 'sound-8', name: 'Bowl', in: true, held: false, colour: '#5a9ac0' },
  ],
  cues: [{ id: 'cue-1', name: 'Bell' }],
  byItself: true,
  performing: false,
  silent: [],
  said: null,
}

/** A stage as the script hands one over, that does what it is told only where the page reads it back: playing, and by itself. */
function standIn(first: Partial<StageState> = {}) {
  let state: StageState = { ...OPENED, ...first }
  const listeners = new Set<() => void>()
  const put = (patch: Partial<StageState>) => {
    state = { ...state, ...patch }
    for (const listener of [...listeners]) listener()
  }
  const made = {
    get state() {
      return state
    },
    subscribe: (listener: () => void) => {
      listeners.add(listener)
      return () => void listeners.delete(listener)
    },
    play: vi.fn(async () => put({ playing: true, scene: state.byItself ? 'scene-1' : state.scene })),
    stop: vi.fn(async () => put({ playing: false })),
    go: vi.fn<Stage['go']>(),
    dial: vi.fn<Stage['dial']>(),
    sound: vi.fn<Stage['sound']>(),
    cue: vi.fn<Stage['cue']>(),
    reset: vi.fn<Stage['reset']>(),
    byItself: vi.fn((on: boolean) => put({ byItself: on })),
    shown: 0,
    show: vi.fn(() => {
      made.shown += 1
      return () => void (made.shown -= 1)
    }),
    close: vi.fn(async () => {}),
  }
  return Object.assign(made, { put: (patch: Partial<StageState>) => act(() => put(patch)) })
}

/** The piece that was asked for last arrives, as `stage`. */
async function arrive(stage = standIn()) {
  await act(async () => {
    script.asked.at(-1)!.arrive(stage)
  })
  return stage
}

const stageOf = (of: PublicPiece) => screen.getByRole('region', { name: `${STAGE.label} ${of.title}` })
const stagePlay = (of: PublicPiece) => within(stageOf(of)).getByRole('button', { name: new RegExp(`^(${STAGE.play}|${STAGE.stop}) ${of.title}$`) })
const line = (of: PublicPiece) => within(stageOf(of)).getByRole('status').textContent
const group = (of: PublicPiece, name: string) => within(within(stageOf(of)).getByRole('group', { name }))

/** The page has been at rest for as long as it waits before it asks for the script and, with it, the piece. */
const atRest = () => act(() => new Promise<void>((rested) => setTimeout(rested, 260)))

/** A playable piece's page, opened, with Play pressed and the piece arrived. */
async function onStage(first: Partial<StageState> = {}) {
  open(harbour.path)
  fireEvent.click(stagePlay(harbour))
  return arrive(standIn(first))
}

describe('a playable piece in the list', () => {
  beforeEach(() => answers.set(PLACE.path, list([tide, harbour, dusk])))

  it('says that it is played live where an audio piece has its wave and its length, and has no wave to press on', () => {
    open(PLACE.path)

    expect(within(row(harbour)).getByText(STAGE.row)).toBeTruthy()
    expect(within(row(harbour)).getByText(STAGE.kind)).toBeTruthy()
    expect(wave(row(harbour))).toBeNull()
    expect(within(row(harbour)).queryByRole('button')).toBeNull()
    expect(wave(row(tide))).not.toBeNull()
  })

  it('leads to its page from its play, and the page starts the piece as a press of Play there would', async () => {
    open(PLACE.path)

    fireEvent.click(within(row(harbour)).getByRole('link', { name: `${STAGE.open} ${harbour.title}` }))
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(harbour.title)
    expect(script.asked.at(-1)!.options.url).toBe(harbour.file)
    const stage = await arrive()
    expect(stage.play).toHaveBeenCalledTimes(1)
    expect(stagePlay(harbour).getAttribute('aria-label')).toBe(`${STAGE.stop} ${harbour.title}`)
  })

  it('opens nothing on a page reached by the piece’s title', () => {
    open(PLACE.path)

    fireEvent.click(title(harbour))
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(harbour.title)
    expect(script.asked).toHaveLength(0)
  })

  it('stops an audio piece that plays when its play is pressed', () => {
    open(PLACE.path)
    fireEvent.click(play(tide))
    expect(sound().paused).toBe(false)

    fireEvent.click(within(row(harbour)).getByRole('link', { name: `${STAGE.open} ${harbour.title}` }))
    expect(sound().paused).toBe(true)
  })

  it('is passed over when the audio piece before it ends: the next with audio plays', () => {
    open(PLACE.path)
    fireEvent.click(play(tide))

    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(dusk.audio)
    expect(script.asked).toHaveLength(0)
  })
})

describe('a playable piece with audio beside it, in the list', () => {
  beforeEach(() => answers.set(PLACE.path, list([tide, harbour, estuary, dusk])))

  it('has Play and its wave as an audio piece has, and says that it is playable where a length would be', () => {
    open(PLACE.path)

    expect(play(estuary, row(estuary)).getAttribute('aria-label')).toBe(`${PLAYER.play} ${estuary.title}`)
    expect(play(estuary, row(estuary)).tagName).toBe('BUTTON')
    // The wave is its recording's, a bar a number.
    expect(wave(row(estuary)).querySelector('path')!.getAttribute('d')!.match(/M/g)).toHaveLength(4)
    expect(row(estuary).querySelector('.piece-length')!.textContent).toBe(STAGE.kind)
    expect(within(row(estuary)).queryByText('4:05')).toBeNull()
    // Nothing in the row leads to its page but its title, and nothing says it is only played live.
    expect(within(row(estuary)).queryByRole('link', { name: `${STAGE.open} ${estuary.title}` })).toBeNull()
    expect(within(row(estuary)).getAllByRole('link')).toEqual([title(estuary)])
    expect(title(estuary).getAttribute('href')).toBe(estuary.path)
    expect(within(row(estuary)).queryByText(STAGE.row)).toBeNull()
    expect(within(row(estuary)).getByText(estuary.publishedOn)).toBeTruthy()

    // The playable piece with no audio beside it is as it was: a link that leads to its page, and no wave.
    expect(within(row(harbour)).getByRole('link', { name: `${STAGE.open} ${harbour.title}` }).getAttribute('href')).toBe(harbour.path)
    expect(within(row(harbour)).queryByRole('button')).toBeNull()
    expect(wave(row(harbour))).toBeNull()
    expect(row(harbour).querySelector('.piece-length')!.textContent).toBe(STAGE.kind)
  })

  it('plays its recording from the list at its Play, and opens nothing of the piece', () => {
    open(PLACE.path)

    fireEvent.click(play(estuary, row(estuary)))
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(sound().paused).toBe(false)
    // The list stays where it is, and the piece itself is not asked for.
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(PLACE.title)
    expect(script.asked).toHaveLength(0)
    expect(script.fetched).toHaveLength(0)
    fireEvent.playing(sound())
    expect(play(estuary, row(estuary)).getAttribute('aria-label')).toBe(`${PLAYER.pause} ${estuary.title}`)
    expect(within(bar()).getByRole('link', { name: estuary.title }).getAttribute('href')).toBe(estuary.path)
    expect(bar().querySelector('.piece-times')!.textContent).toBe('0:00 / 4:05')

    fireEvent.click(play(estuary, row(estuary)))
    expect(sound().paused).toBe(true)
  })

  it('is loaded and played from the point of a press on its wave, which is then the slider', () => {
    open(PLACE.path)
    expect(within(row(estuary)).queryByRole('slider')).toBeNull()

    press(wave(row(estuary)), 0.5)

    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(sound().currentTime).toBe(122.5)
    expect(sound().paused).toBe(false)
    expect(within(row(estuary)).getByRole('slider').getAttribute('aria-label')).toBe(`${PLAYER.seek} ${estuary.title}`)
  })

  it('plays when the piece before it ends, with the playable piece that has no audio passed over, and the row after it plays when it ends', () => {
    open(PLACE.path)
    fireEvent.click(play(tide, row(tide)))
    fireEvent.playing(sound())

    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(sound().paused).toBe(false)
    expect(within(bar()).getByRole('link', { name: estuary.title })).toBeTruthy()
    expect(script.asked).toHaveLength(0)

    fireEvent.playing(sound())
    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(dusk.audio)
  })

  it('goes on playing on the way to its page by its title, where its stage stands unopened over the recording that plays', () => {
    open(PLACE.path)
    fireEvent.click(play(estuary, row(estuary)))
    fireEvent.playing(sound())
    const playing = sound()

    fireEvent.click(title(estuary))

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(estuary.title)
    expect(sound()).toBe(playing)
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(sound().paused).toBe(false)
    // The page was reached by the title: the piece is not opened, and the recording's own Play shows that it plays.
    expect(script.asked).toHaveLength(0)
    expect(stagePlay(estuary).getAttribute('aria-label')).toBe(`${STAGE.play} ${estuary.title}`)
    expect(play(estuary, recording()).getAttribute('data-state')).toBe('playing')
  })
})

describe('a playable piece’s page', () => {
  it('shows the title, the maker, that it is playable and when it was published, and no audio control', () => {
    open(harbour.path)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(harbour.title)
    expect(screen.getByText(`${PIECE.by} ${harbour.by}`)).toBeTruthy()
    expect(screen.getByText(`${STAGE.kind} · ${PIECE.published} ${harbour.publishedOn}`)).toBeTruthy()
    expect(document.querySelector('audio[controls]')).toBeNull()
    expect(document.querySelector('.wave')).toBeNull()
  })

  it('shows its cover under the stage, and no block in a cover’s place where it has none', () => {
    open(harbour.path)
    expect(document.querySelector('img.piece-cover')?.getAttribute('src')).toBe(harbour.cover)

    cleanup()
    answers.set(harbour.path, page({ ...harbour, cover: null, coverSmall: null }))
    open(harbour.path)
    expect(document.querySelector('.piece-cover')).toBeNull()
    expect(screen.getByText(`${STAGE.kind} · ${PIECE.published} ${harbour.publishedOn}`)).toBeTruthy()
  })

  it('stands before a press with a sentence over the field and Play, and has fetched nothing of the piece', () => {
    open(harbour.path)

    expect(within(stageOf(harbour)).getByText(STAGE.lead)).toBeTruthy()
    expect(stagePlay(harbour).getAttribute('aria-label')).toBe(`${STAGE.play} ${harbour.title}`)
    expect(script.asked).toHaveLength(0)
    expect(within(stageOf(harbour)).queryByRole('group')).toBeNull()
    expect(line(harbour)).toBe('')
  })

  it('is rendered on the server as it stands before a press, with a line for a browser that runs no script', () => {
    const markup = renderToString(<Site first={page(harbour)} />)

    expect(markup).toContain(STAGE.lead)
    expect(markup).toContain(STAGE.unscripted)
    expect(markup).toContain(`aria-label="${STAGE.play} ${harbour.title}"`)
    expect(markup).not.toContain('<audio controls')
  })

  it('asks for the script once the page is at rest, and opens the piece ahead of its Play', async () => {
    open(harbour.path)

    await atRest()
    expect(script.fetched).toContain(ENGINE)
    expect(script.asked).toHaveLength(1)
    expect(script.asked[0]!.options.url).toBe(harbour.file)
    // Nobody waits for it yet: Play reads as Play, and the line says how far the piece has got.
    expect(stagePlay(harbour).getAttribute('data-state')).toBe('stopped')
    expect(stagePlay(harbour).getAttribute('aria-busy')).toBeNull()
    expect(line(harbour)).toBe(STAGE.opening)
    act(() => script.asked[0]!.options.progress?.({ step: 'sounds', ready: 3, of: 4 }))
    expect(line(harbour)).toBe(STAGE.sounds(3, 4))
  })

  it('stands ready and silent once a piece that was opened ahead is open, and plays at the press without opening it again', async () => {
    open(harbour.path)
    await atRest()
    const stage = await arrive()

    expect(stage.play).not.toHaveBeenCalled()
    expect(line(harbour)).toBe(STAGE.ready)
    expect(within(stageOf(harbour)).queryByText(STAGE.lead)).toBeNull()
    expect(group(harbour, STAGE.scenes).getByRole('button', { name: 'Dawn' })).toBeTruthy()

    fireEvent.click(stagePlay(harbour))
    expect(stage.play).toHaveBeenCalledTimes(1)
    expect(script.asked).toHaveLength(1)
  })

  it('wakes the sound inside a press that comes while the piece is still opening ahead, and plays it once it is open', async () => {
    open(harbour.path)
    await atRest()
    expect(script.asked[0]!.woken).toBe(0)

    fireEvent.click(stagePlay(harbour))
    expect(script.asked).toHaveLength(1)
    expect(script.asked[0]!.woken).toBe(1)
    expect(stagePlay(harbour).getAttribute('data-state')).toBe('loading')
    expect(stagePlay(harbour).getAttribute('aria-busy')).toBe('true')

    const stage = await arrive()
    expect(stage.play).toHaveBeenCalledTimes(1)
    expect(stagePlay(harbour).getAttribute('data-state')).toBe('playing')
  })

  it('opens nothing ahead where the visitor has asked the browser to spare their data: the script alone is asked for', async () => {
    vi.stubGlobal('navigator', Object.create(navigator, { connection: { value: { saveData: true } } }))
    open(harbour.path)

    await atRest()
    expect(script.fetched).toContain(ENGINE)
    expect(script.asked).toHaveLength(0)
    expect(line(harbour)).toBe('')

    fireEvent.click(stagePlay(harbour))
    expect(script.asked).toHaveLength(1)
  })

  it('opens nothing ahead on a page that is not in sight, until it is', async () => {
    const sight = vi.spyOn(document, 'visibilityState', 'get').mockReturnValue('hidden')
    open(harbour.path)

    await atRest()
    expect(script.fetched).toHaveLength(0)
    expect(script.asked).toHaveLength(0)

    sight.mockReturnValue('visible')
    document.dispatchEvent(new Event('visibilitychange'))
    await atRest()
    expect(script.asked).toHaveLength(1)
  })

  it('says why a piece that was opened ahead could not be opened, and opens it again at the press', async () => {
    open(harbour.path)
    await atRest()

    await act(async () => script.asked[0]!.fail(new Error('The piece could not be fetched (404).')))
    expect(line(harbour)).toBe('The piece could not be fetched (404).')

    fireEvent.click(stagePlay(harbour))
    expect(script.asked).toHaveLength(2)
    const stage = await arrive()
    expect(stage.play).toHaveBeenCalledTimes(1)
  })

  it('closes a piece that was opened ahead when its page is left, having played nothing', async () => {
    answers.set(PLACE.path, list([tide, harbour]))
    open(harbour.path)
    await atRest()

    fireEvent.click(within(screen.getByRole('banner')).getByRole('link', { name: PLACE.title }))
    const stage = await arrive()
    expect(stage.close).toHaveBeenCalledTimes(1)
    expect(stage.play).not.toHaveBeenCalled()
  })

  it('opens the piece from its file on Play, inside the press when the script is at hand, and says how far it has got', async () => {
    open(harbour.path)

    fireEvent.click(stagePlay(harbour))
    expect(script.asked).toHaveLength(1)
    expect(script.asked[0]!.options.url).toBe(harbour.file)
    expect(line(harbour)).toBe(STAGE.opening)
    expect(stagePlay(harbour).getAttribute('data-state')).toBe('loading')
    expect(stagePlay(harbour).getAttribute('aria-busy')).toBe('true')

    // Its file as it comes, in megabytes, and that it is being opened once all of it is here.
    act(() => script.asked[0]!.options.progress?.({ step: 'file', got: 3 * 1024 * 1024, of: 24 * 1024 * 1024 }))
    expect(line(harbour)).toBe('Fetching the piece: 3 of 24 MB')
    act(() => script.asked[0]!.options.progress?.({ step: 'file', got: 1024 * 1024, of: 2.5 * 1024 * 1024 }))
    expect(line(harbour)).toBe('Fetching the piece: 1.0 of 2.5 MB')
    // A piece of a few strokes is under a megabyte, which would read as 0.0 of 0.0 of them: it is counted in kB.
    act(() => script.asked[0]!.options.progress?.({ step: 'file', got: 12 * 1024, of: 48 * 1024 }))
    expect(line(harbour)).toBe('Fetching the piece: 12 of 48 kB')
    act(() => script.asked[0]!.options.progress?.({ step: 'file', got: 24 * 1024 * 1024, of: 24 * 1024 * 1024 }))
    expect(line(harbour)).toBe(STAGE.opening)

    act(() => script.asked[0]!.options.progress?.({ step: 'sounds', ready: 1, of: 4 }))
    expect(line(harbour)).toBe(STAGE.sounds(1, 4))

    // A second press while it opens asks for nothing more.
    fireEvent.click(stagePlay(harbour))
    expect(script.asked).toHaveLength(1)
  })

  it('fetches the script first on a press that came before it', async () => {
    script.atHand = false
    open(harbour.path)

    fireEvent.click(stagePlay(harbour))
    expect(script.asked).toHaveLength(0)
    await act(async () => {})
    expect(script.fetched).toContain(ENGINE)
    expect(script.asked).toHaveLength(1)
  })

  it('plays the piece as soon as it is open, by itself, and shows what plays it', async () => {
    const stage = await onStage()

    expect(stage.play).toHaveBeenCalledTimes(1)
    expect(stage.shown).toBe(1)
    expect(within(stageOf(harbour)).queryByText(STAGE.lead)).toBeNull()
    expect(stagePlay(harbour).getAttribute('data-state')).toBe('playing')
    expect(within(stageOf(harbour)).getByRole('button', { name: STAGE.byItself }).getAttribute('aria-pressed')).toBe('true')
    expect(group(harbour, STAGE.scenes).getAllByRole('button').map((cell) => cell.textContent)).toEqual(['Dawn', 'Night'])
    expect(group(harbour, STAGE.dials).getAllByRole('slider').map((dial) => [dial.getAttribute('aria-label'), dial.getAttribute('aria-valuenow')])).toEqual([
      ['Energy', '100'],
      ['Space', '50'],
      ['Tone', '50'],
    ])
    expect(group(harbour, STAGE.soundsIn).getAllByRole('button').map((cell) => [cell.textContent, cell.getAttribute('aria-pressed')])).toEqual([
      ['Low hum', 'true'],
      ['Bowl', 'true'],
    ])
    expect(group(harbour, STAGE.cues).getAllByRole('button').map((cell) => cell.textContent)).toEqual(['Bell'])
  })

  it('says where the music stands: the scene it is in, the one that is next, and that it is ready when stopped', async () => {
    const stage = await onStage()

    expect(line(harbour)).toBe('Dawn')
    expect(group(harbour, STAGE.scenes).getByRole('button', { name: 'Dawn' }).getAttribute('aria-pressed')).toBe('true')
    await stage.put({ queued: 'scene-2' })
    expect(line(harbour)).toBe(`Night ${STAGE.next}`)
    expect(group(harbour, STAGE.scenes).getByRole('button', { name: 'Dawn' }).getAttribute('aria-pressed')).toBe('false')
    expect(group(harbour, STAGE.scenes).getByRole('button', { name: 'Night' }).hasAttribute('data-waits')).toBe(true)
    await stage.put({ playing: false, queued: null })
    expect(line(harbour)).toBe(STAGE.ready)
  })

  it('says of a piece with no scenes whether it goes by itself, is in a hand, or is as composed', async () => {
    const stage = await onStage({ scenes: [] })

    expect(within(stageOf(harbour)).queryByRole('group', { name: STAGE.scenes })).toBeNull()
    await stage.put({ scene: null, performing: true })
    expect(line(harbour)).toBe(STAGE.byItself)
    await stage.put({ byItself: false })
    expect(line(harbour)).toBe(STAGE.inYourHands)
    await stage.put({ performing: false })
    expect(line(harbour)).toBe(STAGE.asComposed)
  })

  it('says what the stage has to tell, such as to press once more', async () => {
    const stage = await onStage()

    await stage.put({ playing: false, said: 'Press Play once more. This browser starts sound only from a press.' })
    expect(line(harbour)).toBe('Press Play once more. This browser starts sound only from a press.')
  })

  it('stops on a press of Play while it plays, and plays again on the next without opening it again', async () => {
    const stage = await onStage()

    fireEvent.click(stagePlay(harbour))
    expect(stage.stop).toHaveBeenCalledTimes(1)
    await act(async () => {})
    expect(stagePlay(harbour).getAttribute('aria-label')).toBe(`${STAGE.play} ${harbour.title}`)

    fireEvent.click(stagePlay(harbour))
    expect(stage.play).toHaveBeenCalledTimes(2)
    expect(script.asked).toHaveLength(1)
  })

  it('goes to a scene, brings a sound in or out and plays a cue by their cells', async () => {
    const stage = await onStage({ sounds: [OPENED.sounds[0]!, { ...OPENED.sounds[1]!, in: false }] })

    fireEvent.click(group(harbour, STAGE.scenes).getByRole('button', { name: 'Night' }))
    expect(stage.go).toHaveBeenCalledWith('scene-2')
    fireEvent.click(group(harbour, STAGE.soundsIn).getByRole('button', { name: 'Low hum' }))
    expect(stage.sound).toHaveBeenLastCalledWith('sound-7', false)
    fireEvent.click(group(harbour, STAGE.soundsIn).getByRole('button', { name: 'Bowl' }))
    expect(stage.sound).toHaveBeenLastCalledWith('sound-8', true)
    fireEvent.click(group(harbour, STAGE.cues).getByRole('button', { name: 'Bell' }))
    expect(stage.cue).toHaveBeenCalledWith('cue-1')
  })

  it('has no cue to press while the piece is stopped, as a cue plays over the music', async () => {
    const stage = await onStage()

    await stage.put({ playing: false })
    expect((group(harbour, STAGE.cues).getByRole('button', { name: 'Bell' }) as HTMLButtonElement).disabled).toBe(true)
  })

  it('marks a sound the Energy dial holds down, and says so', async () => {
    await onStage({ sounds: [OPENED.sounds[0]!, { ...OPENED.sounds[1]!, held: true }] })

    const bowl = group(harbour, STAGE.soundsIn).getByRole('button', { name: 'Bowl' })
    expect(bowl.hasAttribute('data-held')).toBe(true)
    expect(bowl.getAttribute('title')).toBe(STAGE.held)
    expect(group(harbour, STAGE.soundsIn).getByRole('button', { name: 'Low hum' }).hasAttribute('data-held')).toBe(false)
  })

  it('moves a dial by a press along it, the arrow keys, Home and End, and puts it back at rest on a double press', async () => {
    const stage = await onStage({ dials: [OPENED.dials[0]!, { ...OPENED.dials[1]!, value: 0.3 }, OPENED.dials[2]!] })
    const space = group(harbour, STAGE.dials).getByRole('slider', { name: 'Space' })
    space.getBoundingClientRect = () => ({ left: 100, width: 200, top: 0, height: 32, right: 300, bottom: 32, x: 100, y: 0, toJSON: () => ({}) })

    fireEvent.pointerDown(space, { button: 0, pointerType: 'mouse', clientX: 150 })
    expect(stage.dial).toHaveBeenLastCalledWith('space', 0.25)
    fireEvent.pointerMove(space, { clientX: 250 })
    expect(stage.dial).toHaveBeenLastCalledWith('space', 0.75)
    fireEvent.pointerUp(space, { clientX: 400 })
    expect(stage.dial).toHaveBeenLastCalledWith('space', 1)
    stage.dial.mockClear()
    // Nothing is held any more: a pointer that only passes over moves nothing.
    fireEvent.pointerMove(space, { clientX: 120 })
    expect(stage.dial).not.toHaveBeenCalled()

    fireEvent.keyDown(space, { key: 'ArrowRight' })
    expect(stage.dial.mock.lastCall![1]).toBeCloseTo(0.35)
    fireEvent.keyDown(space, { key: 'ArrowDown' })
    expect(stage.dial.mock.lastCall![1]).toBeCloseTo(0.25)
    fireEvent.keyDown(space, { key: 'Home' })
    expect(stage.dial).toHaveBeenLastCalledWith('space', 0)
    fireEvent.keyDown(space, { key: 'End' })
    expect(stage.dial).toHaveBeenLastCalledWith('space', 1)
    fireEvent.doubleClick(space)
    expect(stage.dial).toHaveBeenLastCalledWith('space', 0.5)
  })

  it('waits with a finger on a dial until it moves across or is let go, and does nothing with one the browser took for a scroll', async () => {
    const stage = await onStage()
    const tone = group(harbour, STAGE.dials).getByRole('slider', { name: 'Tone' })
    tone.getBoundingClientRect = () => ({ left: 100, width: 200, top: 0, height: 32, right: 300, bottom: 32, x: 100, y: 0, toJSON: () => ({}) })

    fireEvent.pointerDown(tone, { button: 0, pointerType: 'touch', clientX: 150 })
    expect(stage.dial).not.toHaveBeenCalled()
    fireEvent.pointerCancel(tone)
    fireEvent.pointerMove(tone, { clientX: 250 })
    expect(stage.dial).not.toHaveBeenCalled()

    fireEvent.pointerDown(tone, { button: 0, pointerType: 'touch', clientX: 150 })
    fireEvent.pointerUp(tone, { clientX: 150 })
    expect(stage.dial).toHaveBeenLastCalledWith('tone', 0.25)
  })

  it('takes the piece and hands it back by By itself', async () => {
    const stage = await onStage()
    const byItself = () => within(stageOf(harbour)).getByRole('button', { name: STAGE.byItself })

    fireEvent.click(byItself())
    expect(stage.byItself).toHaveBeenLastCalledWith(false)
    expect(byItself().getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(byItself())
    expect(stage.byItself).toHaveBeenLastCalledWith(true)
    expect(byItself().getAttribute('aria-pressed')).toBe('true')
  })

  it('has Reset to press only when something is not as composed', async () => {
    const stage = await onStage()
    const reset = () => within(stageOf(harbour)).getByRole('button', { name: STAGE.reset }) as HTMLButtonElement

    expect(reset().disabled).toBe(true)
    await stage.put({ performing: true })
    fireEvent.click(reset())
    expect(stage.reset).toHaveBeenCalledTimes(1)
  })

  it('names the sounds that are not heard here', async () => {
    await onStage({ silent: [{ name: 'Rain', why: 'Its audio is not with the piece.' }, { name: 'Gulls', why: 'Its audio is not with the piece.' }] })

    expect(within(stageOf(harbour)).getByText(`${STAGE.silent} Rain, Gulls.`)).toBeTruthy()
  })

  it('says why a piece could not be opened, and tries again on the next press', async () => {
    open(harbour.path)
    fireEvent.click(stagePlay(harbour))

    await act(async () => script.asked[0]!.fail(new Error('The piece could not be fetched (404).')))
    expect(line(harbour)).toBe('The piece could not be fetched (404).')
    expect(stagePlay(harbour).getAttribute('data-state')).toBe('stopped')

    fireEvent.click(stagePlay(harbour))
    expect(script.asked).toHaveLength(2)
    expect(line(harbour)).toBe(STAGE.opening)
    const stage = await arrive()
    expect(stage.play).toHaveBeenCalledTimes(1)
  })

  it('says that the piece cannot be played here when it is not told why', async () => {
    open(harbour.path)
    fireEvent.click(stagePlay(harbour))

    await act(async () => script.asked[0]!.fail('no'))
    expect(line(harbour)).toBe(STAGE.cannot)
  })

  it('says so and can be pressed again when the browser refuses in the press itself', async () => {
    open(harbour.path)
    script.thrown = new DOMException('The number of hardware contexts provided is too large.', 'NotSupportedError')
    fireEvent.click(stagePlay(harbour))
    await act(async () => {})

    // In the page's words, not the browser's.
    expect(line(harbour)).toBe(STAGE.cannot)
    expect(stagePlay(harbour).getAttribute('data-state')).toBe('stopped')

    script.thrown = null
    fireEvent.click(stagePlay(harbour))
    expect(line(harbour)).toBe(STAGE.opening)
    const stage = await arrive()
    expect(stage.play).toHaveBeenCalledTimes(1)
  })

  it('says that what plays the piece could not be fetched, without its address, and asks for it again at the next press', async () => {
    script.atHand = false
    script.lost = true
    open(harbour.path)
    fireEvent.click(stagePlay(harbour))
    await act(async () => {})

    expect(line(harbour)).toBe(STAGE.noScript)
    expect(line(harbour)).not.toContain(ENGINE)

    script.lost = false
    fireEvent.click(stagePlay(harbour))
    await act(async () => {})
    expect(script.asked).toHaveLength(1)
    const stage = await arrive()
    expect(stage.play).toHaveBeenCalledTimes(1)
  })

  it('fetches no piece for a page that was left while the script was on its way', async () => {
    answers.set(PLACE.path, list([tide, harbour]))
    script.atHand = false
    open(harbour.path)
    fireEvent.click(stagePlay(harbour))

    fireEvent.click(within(screen.getByRole('banner')).getByRole('link', { name: PLACE.title }))
    await act(async () => {})
    expect(script.asked).toHaveLength(0)
  })

  it('leaves the sound to an audio piece that was started while it opened: the last press has it', async () => {
    answers.set(PLACE.path, list([tide, harbour]))
    open(PLACE.path)
    fireEvent.click(play(tide))
    fireEvent.click(title(harbour))
    fireEvent.click(stagePlay(harbour))
    expect(sound().paused).toBe(true)

    // Play in the bar at the foot, while the piece is still on its way.
    fireEvent.click(play(tide, bar()))
    expect(sound().paused).toBe(false)
    const stage = await arrive()
    expect(stage.play).not.toHaveBeenCalled()
    expect(sound().paused).toBe(false)
    expect(stagePlay(harbour).getAttribute('aria-label')).toBe(`${STAGE.play} ${harbour.title}`)

    // Its own Play then takes the sound, as it does at any time.
    fireEvent.click(stagePlay(harbour))
    expect(sound().paused).toBe(true)
    expect(stage.play).toHaveBeenCalledTimes(1)
  })

  it('closes the piece when the page is left, and lets go of the field', async () => {
    answers.set(PLACE.path, list([tide, harbour]))
    const stage = await onStage()

    fireEvent.click(within(screen.getByRole('banner')).getByRole('link', { name: PLACE.title }))
    expect(stage.close).toHaveBeenCalledTimes(1)
    expect(stage.shown).toBe(0)
    expect(screen.queryByRole('region', { name: `${STAGE.label} ${harbour.title}` })).toBeNull()
  })

  it('closes a piece that arrives after its page was left, without playing it', async () => {
    answers.set(PLACE.path, list([tide, harbour]))
    open(harbour.path)
    fireEvent.click(stagePlay(harbour))

    fireEvent.click(within(screen.getByRole('banner')).getByRole('link', { name: PLACE.title }))
    const stage = await arrive()
    expect(stage.close).toHaveBeenCalledTimes(1)
    expect(stage.play).not.toHaveBeenCalled()
  })

  it('gives way to an audio piece, and an audio piece gives way to it: one sound at a time', async () => {
    answers.set(PLACE.path, list([tide, harbour]))
    open(PLACE.path)
    fireEvent.click(play(tide))
    fireEvent.click(title(harbour))
    expect(sound().paused).toBe(false)

    // Play on the stage: the audio piece in the bar at the foot stops.
    fireEvent.click(stagePlay(harbour))
    expect(sound().paused).toBe(true)
    const stage = await arrive()
    expect(stage.stop).not.toHaveBeenCalled()

    // Play in the bar at the foot: the stage stops.
    fireEvent.click(play(tide, bar()))
    await act(async () => {})
    expect(stage.stop).toHaveBeenCalledTimes(1)
  })

  it('shows a page with no script named for it without a stage, and with the rest', () => {
    answers.set(harbour.path, { ...page(harbour), props: { ...page(harbour).props, engine: null } })
    open(harbour.path)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(harbour.title)
    expect(screen.queryByRole('region', { name: `${STAGE.label} ${harbour.title}` })).toBeNull()
  })
})

describe('the page of a playable piece that was published with audio beside it', () => {
  it('shows the stage, and under it the recording: its label, Play, the wave, the length and the browser’s own control on the piece’s audio', () => {
    open(estuary.path)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe(estuary.title)
    // The stage is as any playable piece's, before a press.
    expect(within(stageOf(estuary)).getByText(STAGE.lead)).toBeTruthy()
    expect(stagePlay(estuary).getAttribute('aria-label')).toBe(`${STAGE.play} ${estuary.title}`)
    expect(script.asked).toHaveLength(0)

    expect(document.querySelectorAll('.piece-recording')).toHaveLength(1)
    expect(recording().querySelector('.label')!.textContent).toBe(STAGE.recording)
    expect(recording().firstElementChild).toBe(recording().querySelector('.label'))
    const control = play(estuary, recording())
    expect(control.tagName).toBe('BUTTON')
    expect(control.getAttribute('aria-label')).toBe(`${PLAYER.play} ${estuary.title}`)
    expect(control.getAttribute('data-state')).toBe('stopped')
    expect(wave(recording()).querySelector('path')!.getAttribute('d')!.match(/M/g)).toHaveLength(4)
    expect(recording().querySelector('.piece-length')!.textContent).toBe('4:05')
    expect(recording().querySelectorAll('audio[controls]')).toHaveLength(1)
    expect(own().closest('.piece-recording')).toBe(recording())
    expect(own().getAttribute('src')).toBe(estuary.audio)
    expect(own().getAttribute('preload')).toBe('none')
    // The page arrived with its script, so the control is never shown: the page's own player is what plays.
    expect(own().hidden).toBe(true)

    // It stands under the stage, over the line that says the piece is playable and when it was published.
    const date = screen.getByText(`${STAGE.kind} · ${PIECE.published} ${estuary.publishedOn}`)
    expect(stageOf(estuary).compareDocumentPosition(recording()) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(recording().compareDocumentPosition(date) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    // Nothing is asked of the server for the sound until a play is pressed.
    expect(sound().getAttribute('src')).toBeNull()
    expect(screen.queryByRole('region', { name: PLAYER.bar })).toBeNull()
  })

  it('names the recording as a group by its line of words, which tells its Play from the stage’s of the same name', () => {
    open(estuary.path)

    const group = screen.getByRole('group', { name: STAGE.recording })
    expect(group).toBe(recording())
    // The name is the line of words itself, and nothing else on the page has its id.
    const label = recording().querySelector('.label')!
    expect(group.getAttribute('aria-labelledby')).toBe(label.id)
    expect(document.querySelectorAll(`[id="${label.id}"]`)).toHaveLength(1)

    // Two buttons on the page are named alike: the stage's plays the piece, the group's plays the recording.
    const named = screen.getAllByRole('button', { name: `${PLAYER.play} ${estuary.title}` })
    expect(named).toEqual([stagePlay(estuary), play(estuary, group)])
    expect(within(group).getAllByRole('button')).toEqual([play(estuary, group)])
    expect(group.contains(stagePlay(estuary))).toBe(false)
    expect(within(stageOf(estuary)).queryByRole('group', { name: STAGE.recording })).toBeNull()

    // The one in the group is the recording's: it loads the audio, and the piece is left unopened.
    fireEvent.click(within(group).getByRole('button', { name: `${PLAYER.play} ${estuary.title}` }))
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(script.asked).toHaveLength(0)
  })

  it('shows no recording on the page of a playable piece that has none', () => {
    open(harbour.path)

    expect(stageOf(harbour)).toBeTruthy()
    expect(document.querySelector('.piece-recording')).toBeNull()
    expect(screen.queryByRole('group', { name: STAGE.recording })).toBeNull()
    expect(screen.queryByText(STAGE.recording)).toBeNull()
    expect(document.querySelector('audio[controls]')).toBeNull()
    expect(document.querySelector('.wave')).toBeNull()
    expect(document.querySelector('.piece-length')).toBeNull()
    // Play is the stage's alone.
    expect(screen.getAllByRole('button', { name: new RegExp(`^${STAGE.play} ${harbour.title}$`) })).toEqual([stagePlay(harbour)])
  })

  it('shows the recording where the page has no script named for it and so no stage', () => {
    answers.set(estuary.path, { ...page(estuary), props: { ...page(estuary).props, engine: null } })
    open(estuary.path)

    expect(screen.queryByRole('region', { name: `${STAGE.label} ${estuary.title}` })).toBeNull()
    expect(recording().querySelector('.label')!.textContent).toBe(STAGE.recording)
    expect(own().getAttribute('src')).toBe(estuary.audio)
  })

  it('plays the recording through the page’s player at its Play, pauses it at the next press, and opens nothing of the piece', () => {
    open(estuary.path)

    fireEvent.click(play(estuary, recording()))
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(sound().paused).toBe(false)
    expect(play(estuary, recording()).getAttribute('data-state')).toBe('loading')
    fireEvent.playing(sound())
    expect(play(estuary, recording()).getAttribute('data-state')).toBe('playing')
    expect(play(estuary, recording()).getAttribute('aria-label')).toBe(`${PLAYER.pause} ${estuary.title}`)
    // The browser's own control is not what plays: there is one sound, in the element the layout holds.
    expect(own().paused).toBe(true)
    expect(script.asked).toHaveLength(0)
    expect(stagePlay(estuary).getAttribute('aria-label')).toBe(`${STAGE.play} ${estuary.title}`)
    // The bar at the foot shows it as it shows any piece that plays.
    expect(within(bar()).getByRole('link', { name: estuary.title }).getAttribute('href')).toBe(estuary.path)
    expect(bar().querySelector('.piece-times')!.textContent).toBe('0:00 / 4:05')

    fireEvent.click(play(estuary, recording()))
    expect(sound().paused).toBe(true)
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(play(estuary, recording()).getAttribute('data-state')).toBe('stopped')
  })

  it('seeks in the recording with a press on its wave, and stops at its end: played from its own page it is alone', () => {
    answers.set(PLACE.path, list([estuary, dusk]))
    open(estuary.path)
    fireEvent.click(play(estuary, recording()))
    fireEvent.playing(sound())
    expect(within(recording()).getByRole('slider')).toBe(wave(recording()))

    press(wave(recording()), 0.2)
    expect(sound().currentTime).toBe(49)

    set(sound(), 'paused', true)
    fireEvent.ended(sound())
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(play(estuary, recording()).getAttribute('data-state')).toBe('stopped')
  })

  it('stops the stage when the recording is played, and pauses the recording when the stage is played: one sound at a time', async () => {
    open(estuary.path)
    fireEvent.click(stagePlay(estuary))
    expect(script.asked.at(-1)!.options.url).toBe(estuary.file)
    const stage = await arrive()
    expect(stage.play).toHaveBeenCalledTimes(1)
    expect(stagePlay(estuary).getAttribute('aria-label')).toBe(`${STAGE.stop} ${estuary.title}`)
    expect(sound().getAttribute('src')).toBeNull()

    // Play on the recording: the piece on the stage stops.
    fireEvent.click(play(estuary, recording()))
    await act(async () => {})
    expect(stage.stop).toHaveBeenCalledTimes(1)
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(sound().paused).toBe(false)
    expect(stagePlay(estuary).getAttribute('aria-label')).toBe(`${STAGE.play} ${estuary.title}`)

    // Play on the stage: the recording is paused where it is, and the piece plays without being opened again.
    fireEvent.playing(sound())
    fireEvent.click(stagePlay(estuary))
    expect(sound().paused).toBe(true)
    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(stage.play).toHaveBeenCalledTimes(2)
    expect(script.asked).toHaveLength(1)
    expect(play(estuary, recording()).getAttribute('data-state')).toBe('stopped')
  })

  it('leaves the sound to the recording when it was started while the piece opened: the last press has it', async () => {
    open(estuary.path)
    fireEvent.click(stagePlay(estuary))
    fireEvent.click(play(estuary, recording()))
    expect(sound().paused).toBe(false)

    const stage = await arrive()
    expect(stage.play).not.toHaveBeenCalled()
    expect(sound().paused).toBe(false)
    expect(stagePlay(estuary).getAttribute('aria-label')).toBe(`${STAGE.play} ${estuary.title}`)
  })

  it('is rendered with the stage and the browser’s own control under the label, and hides the control once the script has the page', async () => {
    const complaints = vi.spyOn(console, 'error').mockImplementation(() => {})
    const answer = page(estuary)
    const container = document.createElement('div')
    const markup = renderToString(<Site first={answer} />)
    container.innerHTML = markup
    document.body.append(container)
    expect(markup).toContain(STAGE.lead)
    expect(markup).toContain(STAGE.recording)
    expect(recording().querySelector('.label')!.textContent).toBe(STAGE.recording)
    expect(own().closest('.piece-recording')).toBe(recording())
    expect(own().getAttribute('src')).toBe(estuary.audio)
    expect(own().getAttribute('preload')).toBe('none')
    expect(own().hidden).toBe(false)

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Site first={answer} />, { onRecoverableError: (error) => console.error(error) })
    })

    expect(complaints.mock.calls).toEqual([])
    expect(own().hidden).toBe(true)
    // Nothing was started on it, so nothing is loaded: the bar at the foot waits for a play.
    expect(sound().getAttribute('src')).toBeNull()
    expect(screen.queryByRole('region', { name: PLAYER.bar })).toBeNull()

    await act(async () => root?.unmount())
    container.remove()
  })

  it('carries on a recording started on the browser’s own control from the same second, and pauses the control', async () => {
    const answer = page(estuary)
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Site first={answer} />)
    document.body.append(container)
    // Played on the control before the script arrived.
    own().currentTime = 42
    set(own(), 'paused', false)

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Site first={answer} />)
    })

    expect(sound().getAttribute('src')).toBe(estuary.audio)
    expect(sound().currentTime).toBe(42)
    expect(sound().paused).toBe(false)
    expect(own().paused).toBe(true)
    expect(own().hidden).toBe(true)
    expect(within(bar()).getByRole('link', { name: estuary.title })).toBeTruthy()
    // The piece itself is left unopened: what was pressed was the recording.
    expect(script.asked).toHaveLength(0)

    await act(async () => root?.unmount())
    container.remove()
  })
})
