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
}))

vi.mock('@inertiajs/react', async () => {
  const { createElement } = await import('react')
  return {
    Link: ({ href, children, ...rest }: { href: string; children?: ReactNode }) =>
      createElement(
        'a',
        {
          ...rest,
          href,
          'data-visits': '',
          onClick: (event: { preventDefault: () => void }) => {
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
    },
  }
})

import { PLACE } from '@/lib/place'
import { RADIO } from '@/lib/radio'
import { GONE, HOME, LIST, PAGER, PIECE, PLAYER } from '@/pages/public-pieces/copy'
import { pages } from '@/pages/public-pieces/pages'
import type { PublicPiece } from '@/pages/public-pieces/piece'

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
    audio: `${PLACE.path}/${slug}/audio`,
    cover: `${PLACE.path}/${slug}/cover`,
    coverSmall: `${PLACE.path}/${slug}/cover-small`,
    ...more,
  }
}

const tide = piece('low-tide-k3x9qa', { title: 'Low tide', durationSec: 361.2, tags: ['slow', 'field'], description: 'One take.\nNo edits.' })
const fog = piece('fog-b2m4zt', { title: 'Fog', by: 'Grace', publishedOn: '6 October 2026' })
const dusk = piece('dusk-9qw1ee', { title: 'Dusk', by: null, durationSec: 75, publishedOn: '5 October 2026', cover: null, coverSmall: null })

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
  props: { title: `${shown.title}, on ${PLACE.name}`, piece: shown },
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
    if (answer) return setAt((before) => ({ answer, visits: before.visits + 1 }))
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
  return render(<Site first={answers.get(address)!} />)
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
const frame = () => act(() => new Promise<void>((drawn) => requestAnimationFrame(() => drawn())))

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
  ])
  inertia.heard.clear()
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
