// @vitest-environment jsdom
//
// The landing page: what a stranger is shown at the front door.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { hydrateRoot } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

// The page reads what the server said, and sends the form, through Inertia, which is not
// running here: what it would hand the page is set by each test.
const inertia = vi.hoisted(() => ({
  page: { props: { errors: {} }, flash: {} } as { props: { errors: Record<string, string> }; flash: { notice?: string } },
  posted: [] as { url: string; data: Record<string, string> }[],
  // What each post still has to hear: its answer, when a test says it has come.
  answers: [] as (() => void)[],
}))

vi.mock('@inertiajs/react', async () => {
  const { useState } = await import('react')
  return {
    usePage: () => inertia.page,
    useForm: (initial: Record<string, string>) => {
      const [data, setAll] = useState(initial)
      return {
        data,
        processing: false,
        setData: (key: string, value: string) => setAll((before) => ({ ...before, [key]: value })),
        reset: () => setAll(initial),
        post: (url: string, options?: { onStart?: () => void; onFinish?: () => void }) => {
          inertia.posted.push({ url, data })
          options?.onStart?.()
          inertia.answers.push(() => options?.onFinish?.())
        },
      }
    },
  }
})

// The page's sound is the browser's, which is not here: what the page asks of it is kept,
// and each test says when a sound has arrived or ended.
const sound = vi.hoisted(() => ({
  asked: [] as { kind: 'round' | 'once'; url: string; seconds?: number; overlap?: number; arrive: () => void; fail: () => void; end: () => void }[],
  hushed: 0,
  turns: [] as { end: () => void; givenBack: boolean }[],
}))

vi.mock('@/pages/welcome/sound', () => {
  const ask = (kind: 'round' | 'once', url: string, onEnd: () => void, seconds?: number, overlap?: number) =>
    new Promise((arrived, failed) => {
      sound.asked.push({
        kind,
        url,
        seconds,
        overlap,
        arrive: () => arrived({ at: () => 0, stop: () => {} }),
        fail: () => failed(new Error('no sound')),
        end: onEnd,
      })
    })
  return {
    hush: () => {
      sound.hushed += 1
    },
    // The town's turn: `end` is what another sound starting would call, and the function returned gives the turn back.
    takeTurn: (end: () => void) => {
      sound.turns.push({ end, givenBack: false })
      const mine = sound.turns[sound.turns.length - 1]!
      return () => {
        mine.givenBack = true
      }
    },
    playRound: (url: string, seconds: number, overlap: number, onEnd: () => void) => ask('round', url, onEnd, seconds, overlap),
    playOnce: (url: string, onEnd: () => void) => ask('once', url, onEnd),
  }
})

import { DOOR } from '@/lib/every-door'
import { PLACE } from '@/lib/place'
import { EARLY, FIGURES, HEAR, HERO, INVITE, MAKER, MARKS, MARKS_IN_USE, MARK_ORDER, PLAYER, SECTIONS, THEMES, TOWN, WITH_DOOR } from '@/pages/welcome/copy'
import { DRY, HEARD } from '@/pages/welcome/effects'
import { waveform } from '@/pages/welcome/loop'
import { LOOP, PIECES, pieceLine, shot } from '@/pages/welcome/pieces'
import Welcome from '@/pages/welcome/show'

beforeEach(() => {
  inertia.page = { props: { errors: {} }, flash: {} }
  inertia.posted = []
  inertia.answers = []
  sound.asked = []
  sound.hushed = 0
  sound.turns = []
})

afterEach(() => {
  cleanup()
  delete document.documentElement.dataset.lmTheme
})

describe('the landing page', () => {
  it('says what the instrument is, with every section and every figure on it', () => {
    render(<Welcome inside={false} />)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Paint sound onto a slow loop.')
    for (const section of SECTIONS) {
      expect(document.getElementById(section.id), section.id).not.toBeNull()
      expect(screen.getByRole('heading', { level: 2, name: section.title })).toBeTruthy()
      for (const group of section.groups) {
        for (const feature of group.features) {
          expect(within(document.getElementById(section.id)!).getAllByText(feature.name, { selector: 'dt', exact: false }).length).toBeGreaterThan(0)
        }
      }
    }
    for (const { figure, of } of FIGURES) {
      expect(screen.getByText(of, { selector: 'dt' }).nextElementSibling?.textContent).toBe(figure)
    }
  })

  it('says each part in a few lines first, and keeps every feature folded under them', () => {
    render(<Welcome inside={false} />)

    for (const section of SECTIONS) {
      const tiles = [...document.getElementById(section.id)!.querySelectorAll('.tile')]
      expect(tiles.map((tile) => tile.querySelector('h3')!.firstChild!.textContent), section.id).toEqual(section.highlights.map((highlight) => highlight.name))
      expect(tiles.every((tile) => tile.querySelector('svg') && tile.querySelector('p')!.textContent), section.id).toBe(true)
      const folded = document.getElementById(section.id)!.querySelector('details')!
      expect(folded.open, section.id).toBe(false)
      expect(folded.querySelectorAll('dt').length, section.id).toBe(section.groups.reduce((sum, group) => sum + group.features.length, 0))
    }
  })

  it('is signed by who made it, at the head and at the foot, with where he works linked and counted', () => {
    render(<Welcome inside={false} />)

    expect(screen.getByText(HERO.said)).toBeTruthy()
    const links = screen.getAllByRole('link', { name: MAKER.company }) as HTMLAnchorElement[]
    expect(links).toHaveLength(2)
    for (const link of links) {
      const address = new URL(link.href)
      expect(address.origin).toBe('https://every.to')
      expect(address.searchParams.get('utm_source')).toBe('ambient.town')
      expect(link.rel).toContain('noopener')
      expect(link.parentElement?.textContent).toContain(MAKER.name)
    }
  })

  it('leads to each section from the bar', () => {
    render(<Welcome inside={false} />)

    const links = within(screen.getByRole('navigation', { name: 'On this page' })).getAllByRole('link')
    expect(links.map((link) => link.getAttribute('href'))).toEqual(SECTIONS.map((section) => `#${section.id}`))
  })

  // The list of the page's parts is pushed sideways on a narrow screen, so the way to the
  // public place stands outside it, in the row the name and the door are in.
  it('leads to the public place for published pieces from the bar, outside the list of its own parts', () => {
    for (const inside of [false, true]) {
      render(<Welcome inside={inside} />)

      const bar = document.querySelector('.bar') as HTMLElement
      const link = within(bar).getByRole('link', { name: PLACE.label })
      expect(link.getAttribute('href')).toBe(PLACE.path)
      expect(screen.getByRole('navigation', { name: 'On this page' }).contains(link)).toBe(false)
      // The door is still there beside it, and still leads where it led.
      expect(within(bar).getByRole('link', { name: inside ? INVITE.open : 'Enter code' }).getAttribute('href')).toBe(inside ? '/' : '#code')
      cleanup()
    }
  })

  it('offers a stranger the way to give a code, and one already let in the open door', () => {
    render(<Welcome inside={false} />)
    const field = screen.getByLabelText(INVITE.code)
    for (const name of ['Enter code', 'Enter your code', INVITE.enter]) {
      const link = screen.getByRole('link', { name })
      expect(link.getAttribute('href')).toBe('#code')
      expect(document.getElementById('code')?.contains(field)).toBe(true)
    }
    expect(screen.queryByRole('link', { name: INVITE.open })).toBeNull()

    cleanup()
    render(<Welcome inside />)
    expect(screen.getAllByRole('link', { name: INVITE.open }).every((link) => link.getAttribute('href') === '/')).toBe(true)
    expect(screen.queryByRole('link', { name: 'Enter code' })).toBeNull()
    expect(screen.queryByLabelText(INVITE.code)).toBeNull()
    expect(document.getElementById('code')).toBeNull()
  })

  it('offers a person with an account the way to sign in, beside the way to give a code', () => {
    render(<Welcome inside={false} />)
    const ways = screen.getAllByRole('link', { name: 'Sign in' })
    expect(ways).toHaveLength(2)
    for (const way of ways) {
      expect(way.getAttribute('href')).toBe('/session/new')
      // At the head the code is asked for in a field under the line, lower down by a link in it.
      expect(way.closest('.invite')?.textContent).toContain('Have a code?')
    }

    cleanup()
    render(<Welcome inside />)
    expect(screen.queryByRole('link', { name: 'Sign in' })).toBeNull()
  })

  it('does not say that nobody has an account, now that some people do', () => {
    render(<Welcome inside={false} />)

    const early = document.getElementById('early')!.textContent
    expect(early).not.toContain('Accounts are not open.')
    expect(early).toContain('With an invite you play without one')
  })

  it('explains every mark it puts on a feature, where the mark leads', () => {
    render(<Welcome inside={false} />)

    const explained = within(document.getElementById('early')!)
    for (const mark of MARKS_IN_USE) {
      const { label, means } = MARKS[mark]
      expect(explained.getByText(means)).toBeTruthy()
      for (const tag of screen.getAllByRole('link', { name: label })) expect(tag.getAttribute('href')).toBe('#early')
    }
    // A mark no row carries is not explained: the page says nothing of a Soon when nothing waits.
    for (const mark of MARK_ORDER) {
      if (MARKS_IN_USE.includes(mark)) continue
      expect(screen.queryAllByRole('link', { name: MARKS[mark].label })).toEqual([])
      expect(explained.queryByText(MARKS[mark].means)).toBeNull()
    }
  })
})

describe('the town', () => {
  const town = () => within(document.getElementById('town')!)

  it('is a picture and a way to its own page until it is asked for: nothing of the game is fetched', () => {
    render(<Welcome inside={false} />)

    expect(document.getElementById('perform')?.contains(document.getElementById('town'))).toBe(true)
    expect(document.querySelector('iframe')).toBeNull()
    const picture = town().getByAltText(TOWN.alt) as HTMLImageElement
    expect(picture.getAttribute('loading')).toBe('lazy')
    expect(picture.width / picture.height).toBeCloseTo(16 / 10, 1)
    // Without the page's script the press is a link, and leads to the town's own page.
    expect(town().getByRole('link', { name: TOWN.walk }).getAttribute('href')).toBe('/town')
    expect(town().getByRole('link', { name: TOWN.own }).getAttribute('href')).toBe('/town')
    expect(sound.turns).toHaveLength(0)
  })

  it('holds the town in a frame once it is asked for, with the town alone in it and starting by itself', () => {
    render(<Welcome inside={false} />)

    fireEvent.click(town().getByRole('link', { name: TOWN.walk }))

    const frame = document.querySelector('iframe')!
    expect(frame.getAttribute('src')).toBe('/town?frame&play')
    expect(frame.title).toBe(TOWN.frame)
    expect(frame.getAttribute('allow')).toBe('autoplay')
    expect(town().queryByAltText(TOWN.alt)).toBeNull()
    expect(town().queryByRole('link', { name: TOWN.walk })).toBeNull()
    expect(sound.turns).toHaveLength(1)
  })

  it('leaves a press that asks for a tab of its own to the link', () => {
    render(<Welcome inside={false} />)

    const link = town().getByRole('link', { name: TOWN.walk })
    const taken = fireEvent.click(link, { metaKey: true })

    // Nothing stopped the browser doing what such a press on a link does.
    expect(taken).toBe(true)
    expect(document.querySelector('iframe')).toBeNull()
    expect(sound.turns).toHaveLength(0)
  })

  it('is closed by its own button, which gives its turn to sound back', () => {
    render(<Welcome inside={false} />)
    fireEvent.click(town().getByRole('link', { name: TOWN.walk }))

    fireEvent.click(town().getByRole('button', { name: TOWN.close }))

    expect(document.querySelector('iframe')).toBeNull()
    expect(town().getByRole('link', { name: TOWN.walk })).toBeTruthy()
    expect(sound.turns[0]?.givenBack).toBe(true)
  })

  it('is closed when another of the page’s sounds starts: one thing sounds at a time', () => {
    render(<Welcome inside={false} />)
    fireEvent.click(town().getByRole('link', { name: TOWN.walk }))

    act(() => sound.turns[0]!.end())

    expect(document.querySelector('iframe')).toBeNull()
    expect(town().getByRole('link', { name: TOWN.walk })).toBeTruthy()
    expect(town().queryByRole('button', { name: TOWN.close })).toBeNull()
  })

  it('makes the frame as tall as the town in it says it is', () => {
    render(<Welcome inside={false} />)
    fireEvent.click(town().getByRole('link', { name: TOWN.walk }))
    const frame = document.querySelector('iframe')!
    // The town's page, as much of it as the frame is fitted to: its body, and the ground the keys go to.
    const page = frame.contentDocument!
    page.open()
    page.write('<body><canvas id="world" tabindex="0"></canvas></body>')
    page.close()
    const world = page.getElementById('world')
    Object.defineProperty(page.body, 'offsetHeight', { configurable: true, get: () => 612 })
    const observed: Element[] = []
    let changed = () => {}
    ;(frame.contentWindow as unknown as { ResizeObserver: unknown }).ResizeObserver = class {
      constructor(then: () => void) {
        changed = then
      }
      observe(target: Element) {
        observed.push(target)
      }
    }

    fireEvent.load(frame)
    expect(frame.style.height).toBe('612px')
    expect(observed).toEqual([page.body])
    expect(page.activeElement).toBe(world)

    Object.defineProperty(page.body, 'offsetHeight', { configurable: true, get: () => 660 })
    changed()
    expect(frame.style.height).toBe('660px')
  })
})

describe('giving a code', () => {
  it('is asked for once, as a plain form the browser can send without the page’s script', () => {
    render(<Welcome inside={false} />)

    const field = screen.getByLabelText(INVITE.code) as HTMLInputElement
    expect(field.type).toBe('password')
    expect(field.name).toBe('password')
    expect(field.required).toBe(true)
    expect(field.form?.method).toBe('post')
    expect(field.form?.getAttribute('action')).toBe('/early-access')
    // What tells the server to send a wrong code back here, and not to the page that asks for it alone.
    expect(new FormData(field.form!).get('from')).toBe('welcome')
    expect(within(field.form!).getByRole('button', { name: INVITE.open })).toBeTruthy()
  })

  it('sends the code without leaving the page', () => {
    render(<Welcome inside={false} />)

    const field = screen.getByLabelText(INVITE.code) as HTMLInputElement
    fireEvent.change(field, { target: { value: 'a code of the test’s own' } })
    fireEvent.submit(field.form!)

    expect(inertia.posted).toEqual([{ url: '/early-access', data: { password: 'a code of the test’s own', from: 'welcome' } }])
  })

  it('says what was wrong with a code, on the field it was typed in, and leaves the invite alone', () => {
    inertia.page = { props: { errors: { password: 'That is not the password.' } }, flash: {} }
    render(<Welcome inside={false} />)

    const field = screen.getByLabelText(INVITE.code)
    expect(field.getAttribute('aria-invalid')).toBe('true')
    expect(document.getElementById(field.getAttribute('aria-describedby')!)?.textContent).toBe('That is not the password.')
    expect(screen.getAllByRole('alert')).toHaveLength(1)
    for (const address of screen.getAllByLabelText(INVITE.label)) expect(address.getAttribute('aria-invalid')).toBeNull()
  })

  it('takes up a code typed before the script arrived', async () => {
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Welcome inside={false} piece={1} />)
    document.body.append(container)
    const field = container.querySelector('#code input[name="password"]') as HTMLInputElement
    field.value = 'typed early'

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Welcome inside={false} piece={1} />)
    })
    fireEvent.submit(field.form!)
    expect(inertia.posted).toEqual([{ url: '/early-access', data: { password: 'typed early', from: 'welcome' } }])

    await act(async () => root?.unmount())
    container.remove()
  })
})

describe('asking for an invite', () => {
  it('is a plain form the browser can send without the page’s script', () => {
    render(<Welcome inside={false} />)

    for (const field of screen.getAllByLabelText(INVITE.label) as HTMLInputElement[]) {
      expect(field.type).toBe('email')
      expect(field.name).toBe('email_address')
      expect(field.required).toBe(true)
      expect(field.form?.method).toBe('post')
      expect(field.form?.getAttribute('action')).toBe('/invites')
    }
    expect(screen.getAllByLabelText(INVITE.label)).toHaveLength(2)
  })

  it('sends the address without leaving the page', () => {
    render(<Welcome inside={false} />)

    const field = screen.getAllByLabelText(INVITE.label)[0] as HTMLInputElement
    fireEvent.change(field, { target: { value: 'someone@example.com' } })
    fireEvent.submit(field.form!)

    expect(inertia.posted).toEqual([{ url: '/invites', data: { email_address: 'someone@example.com' } }])
  })

  it('says thanks in place of the form once the server has the address', () => {
    inertia.page = { props: { errors: {} }, flash: { notice: 'You are on the list.' } }
    render(<Welcome inside={false} />)

    expect(screen.getAllByRole('status').map((said) => said.textContent)).toEqual(['You are on the list.', 'You are on the list.'])
    expect(screen.queryByLabelText(INVITE.label)).toBeNull()
  })

  it('says what was wrong with an address, on the field it was typed in', () => {
    inertia.page = { props: { errors: { email_address: 'That does not look like an email address.' } }, flash: {} }
    render(<Welcome inside={false} />)

    const field = screen.getAllByLabelText(INVITE.label)[0]
    expect(field.getAttribute('aria-invalid')).toBe('true')
    expect(document.getElementById(field.getAttribute('aria-describedby')!)?.textContent).toBe('That does not look like an email address.')
  })
})

describe('the piece on the field', () => {
  const photo = () => document.querySelector('.player img') as HTMLImageElement
  const play = () => screen.getByRole('button', { name: new RegExp(`^(${PLAYER.play}|${PLAYER.stop}|${PLAYER.loading})$`) })

  it('is the one the server drew, whatever whole number it sends', () => {
    render(<Welcome inside={false} piece={1} />)
    expect(photo().getAttribute('src')).toBe(shot(PIECES[1], 'graphite').src)
    expect(screen.getByText(pieceLine(PIECES[1]))).toBeTruthy()

    cleanup()
    render(<Welcome inside={false} piece={PIECES.length + 1} />)
    expect(photo().getAttribute('src')).toBe(shot(PIECES[1], 'graphite').src)

    cleanup()
    render(<Welcome inside={false} />)
    expect(photo().getAttribute('src')).toBe(shot(PIECES[0], 'graphite').src)
  })

  it('asks for no sound until Play is pressed, then plays that piece round, and Stop ends it', async () => {
    render(<Welcome inside={false} piece={1} />)
    expect(sound.asked).toEqual([])
    expect(play().textContent).toBe(PLAYER.play)
    expect(play().getAttribute('aria-pressed')).toBe('false')

    fireEvent.click(play())

    expect(sound.asked.map(({ kind, url, seconds, overlap }) => ({ kind, url, seconds, overlap }))).toEqual([
      { kind: 'round', url: PIECES[1].sound, seconds: LOOP.seconds, overlap: LOOP.overlap },
    ])
    expect(play().textContent).toBe(PLAYER.loading)
    await act(async () => sound.asked[0].arrive())
    expect(play().textContent).toBe(PLAYER.stop)
    expect(play().getAttribute('aria-pressed')).toBe('true')
    expect(document.querySelector('.player')!.getAttribute('data-state')).toBe('playing')

    const before = sound.hushed
    fireEvent.click(play())
    expect(sound.hushed).toBe(before + 1)
    expect(play().textContent).toBe(PLAYER.play)
  })

  it('puts another piece on the field with Another, and plays it if one was playing', async () => {
    render(<Welcome inside={false} piece={0} />)
    const another = screen.getByRole('button', { name: PLAYER.another })

    fireEvent.click(another)
    const second = PIECES.find((piece) => shot(piece, 'graphite').src === photo().getAttribute('src'))!
    expect(second).not.toBe(PIECES[0])
    expect(screen.getByText(pieceLine(second))).toBeTruthy()
    expect(sound.asked).toEqual([])

    fireEvent.click(play())
    await act(async () => sound.asked[0].arrive())
    fireEvent.click(another)
    const third = PIECES.find((piece) => shot(piece, 'graphite').src === photo().getAttribute('src'))!
    expect(third).not.toBe(second)
    expect(sound.asked[1].url).toBe(third.sound)
    // The piece that was playing is ended by the next one starting, and the player goes on waiting for that one.
    await act(async () => sound.asked[0].end())
    expect(play().textContent).toBe(PLAYER.loading)
    await act(async () => sound.asked[1].arrive())
    expect(play().textContent).toBe(PLAYER.stop)
  })

  it('shows itself stopped when something else on the page takes the sound', async () => {
    render(<Welcome inside={false} />)
    fireEvent.click(play())
    await act(async () => sound.asked[0].arrive())

    await act(async () => sound.asked[0].end())

    expect(play().textContent).toBe(PLAYER.play)
  })

  it('says so when the sound cannot be loaded', async () => {
    render(<Welcome inside={false} />)
    fireEvent.click(play())
    expect(screen.queryByText(PLAYER.failed)).toBeNull()

    await act(async () => sound.asked[0].fail())

    expect(screen.getByText(PLAYER.failed)).toBeTruthy()
    expect(play().textContent).toBe(PLAYER.play)
  })
})

describe('the effects to hear', () => {
  const plateOf = (name: string) => screen.getByRole('button', { name: new RegExp(`^${name}`) })

  it('plays the phrase through an effect once when its plate is pressed, and lets go of it when it ends', async () => {
    render(<Welcome inside={false} />)
    const effect = HEARD[0]

    fireEvent.click(plateOf(effect.name))

    expect(sound.asked.map(({ kind, url }) => ({ kind, url }))).toEqual([{ kind: 'once', url: effect.sound }])
    expect(plateOf(effect.name).getAttribute('aria-pressed')).toBe('true')
    await act(async () => sound.asked[0].arrive())
    await act(async () => sound.asked[0].end())
    expect(plateOf(effect.name).getAttribute('aria-pressed')).toBe('false')
  })

  it('plays it dry, and a second press on a plate that sounds stops it', () => {
    render(<Welcome inside={false} />)

    fireEvent.click(plateOf(HEAR.dry))
    expect(sound.asked[0].url).toBe(DRY.sound)
    expect(plateOf(HEAR.dry).getAttribute('aria-pressed')).toBe('true')

    const before = sound.hushed
    fireEvent.click(plateOf(HEAR.dry))
    expect(sound.hushed).toBe(before + 1)
    expect(plateOf(HEAR.dry).getAttribute('aria-pressed')).toBe('false')
    expect(sound.asked).toHaveLength(1)
  })
})

describe('the themes', () => {
  it('shows the instrument in the theme that is picked, and puts the page in it', () => {
    render(<Welcome inside={false} />)

    const picker = within(screen.getByRole('group', { name: 'Theme' }))
    expect(picker.getAllByRole('button').map((button) => button.textContent)).toEqual(THEMES.map((theme) => theme.label))
    expect(picker.getByRole('button', { name: 'Graphite' }).getAttribute('aria-pressed')).toBe('true')
    expect(document.documentElement.dataset.lmTheme).toBe('graphite')
    // A plate keeps its own colours whatever the theme, and so does the town: those pictures are the ones that stay.
    const sources = () =>
      [...document.querySelectorAll('img:not(.hear-face img):not(.town-stage img)')].map((picture) => picture.getAttribute('src'))
    const before = sources()

    fireEvent.click(picker.getByRole('button', { name: 'Paper' }))

    expect(picker.getByRole('button', { name: 'Paper' }).getAttribute('aria-pressed')).toBe('true')
    expect(picker.getByRole('button', { name: 'Graphite' }).getAttribute('aria-pressed')).toBe('false')
    expect(document.documentElement.dataset.lmTheme).toBe('paper')
    // Every other picture on the page is of the instrument, and every one of them is now the Paper one.
    const after = sources()
    expect(after.length).toBeGreaterThan(SECTIONS.flatMap((section) => section.pictures ?? []).length)
    expect(after).toHaveLength(before.length)
    expect(after.filter((source, at) => source === before[at])).toEqual([])
    expect(after[0]).toBe(shot(PIECES[0], 'paper').src)
  })
})

// Where Every's key and client are set the server says `door`: an Every account lets a
// stranger in, so the page offers that where it offered the invite list.
describe('the Every door', () => {
  const places = () => [...document.querySelectorAll('.invite')] as HTMLElement[]

  it('AE7: is not there unless the server says so: the page is as it was, invite form and sentences', () => {
    for (const props of [{ inside: false }, { inside: false, door: false }]) {
      render(<Welcome {...props} />)

      expect(screen.getAllByLabelText(INVITE.label).map((field) => (field as HTMLInputElement).form?.getAttribute('action'))).toEqual(['/invites', '/invites'])
      expect(screen.queryByRole('button', { name: DOOR.signIn })).toBeNull()
      expect(screen.queryByRole('button', { name: DOOR.button })).toBeNull()
      expect(document.getElementById('door')).toBeNull()
      expect(document.body.textContent).not.toContain(DOOR.note)
      expect(document.body.textContent).toContain(INVITE.note)
      expect(screen.getByRole('heading', { level: 2, name: `${INVITE.button}.` })).toBeTruthy()
      const early = document.getElementById('early')!.textContent
      for (const paragraph of [...EARLY.paragraphs, ...EARLY.byInvite]) expect(early).toContain(paragraph)
      expect(early).toContain(MARKS.account.means)
      cleanup()
    }
  })

  it('offers a stranger an email field and a way to sign in with Every, in both places the invite form stood', () => {
    render(<Welcome inside={false} door />)

    expect(places()).toHaveLength(2)
    for (const place of places()) {
      const field = within(place).getByLabelText(DOOR.label) as HTMLInputElement
      expect(field.type).toBe('email')
      expect(field.name).toBe('email_address')
      expect(field.required).toBe(true)
      expect(field.form?.method).toBe('post')
      expect(field.form?.getAttribute('action')).toBe('/every/arrivals')
      // What tells the server to send a sentence back here, and not to the page that asks for the code.
      expect(new FormData(field.form!).get('from')).toBe('welcome')
      expect(within(field.form!).getByRole('button', { name: DOOR.button })).toBeTruthy()

      const press = within(place).getByRole('button', { name: DOOR.signIn }) as HTMLButtonElement
      expect(press.type).toBe('submit')
      expect(press.form?.method).toBe('post')
      expect(press.form?.getAttribute('action')).toBe('/every/sign-in')
      expect(new FormData(press.form!).get('from')).toBe('welcome')
      // A form inside a form is no form: each stands by itself.
      expect(press.form).not.toBe(field.form)
      expect(press.form!.parentElement!.closest('form')).toBeNull()
      expect(field.form!.parentElement!.closest('form')).toBeNull()
    }
    // The invite list is not offered beside it.
    expect(document.querySelector('form[action="/invites"]')).toBeNull()
    expect(document.body.textContent).not.toContain(INVITE.note)
    expect(screen.queryByRole('button', { name: INVITE.button })).toBeNull()
  })

  it('says before the press what the press does with the address, and the field carries that as its description', () => {
    render(<Welcome inside={false} door />)

    for (const place of places()) {
      const field = within(place).getByLabelText(DOOR.label)
      const described = field.getAttribute('aria-describedby')!.split(' ').map((id) => document.getElementById(id)?.textContent)
      expect(described).toEqual([DOOR.note])

      const terms = within(place).getByRole('link', { name: DOOR.terms.label }) as HTMLAnchorElement
      const privacy = within(place).getByRole('link', { name: DOOR.privacy.label }) as HTMLAnchorElement
      expect([terms.href, privacy.href]).toEqual(['https://every.to/terms', 'https://every.to/privacy'])
      for (const link of [terms, privacy]) expect(link.rel).toContain('noopener')
    }
  })

  it('has one place a sentence from the server leads back to: the door at the head of the page', () => {
    render(<Welcome inside={false} door />)

    expect(document.querySelectorAll('#door')).toHaveLength(1)
    const door = document.getElementById('door')!
    expect(door.closest('.hero')).not.toBeNull()
    expect(within(door).getByLabelText(DOOR.label)).toBeTruthy()
    expect(within(door).getByRole('button', { name: DOOR.signIn })).toBeTruthy()
  })

  it('keeps the code’s field at the head, and the ways to a code and to an account of the site’s own', () => {
    render(<Welcome inside={false} door />)

    const code = screen.getByLabelText(INVITE.code) as HTMLInputElement
    expect(document.getElementById('door')!.contains(code)).toBe(true)
    expect(code.form?.getAttribute('action')).toBe('/early-access')
    for (const name of ['Enter code', 'Enter your code', INVITE.enter]) {
      expect(screen.getByRole('link', { name }).getAttribute('href')).toBe('#code')
    }

    const ways = screen.getAllByRole('link', { name: INVITE.signIn })
    expect(ways).toHaveLength(2)
    for (const way of ways) {
      expect(way.getAttribute('href')).toBe('/session/new')
      // Two accounts are named on the page now, so this one says whose it is.
      expect(way.parentElement?.textContent).toContain(DOOR.account)
      expect(way.parentElement?.textContent).not.toContain(INVITE.account)
    }
  })

  it('sends the address without leaving the page, and leaves the press to the browser', () => {
    render(<Welcome inside={false} door />)

    const field = screen.getAllByLabelText(DOOR.label)[0] as HTMLInputElement
    fireEvent.change(field, { target: { value: 'someone@example.com' } })
    fireEvent.submit(field.form!)
    expect(inertia.posted).toEqual([{ url: '/every/arrivals', data: { email_address: 'someone@example.com', from: 'welcome' } }])

    // The press goes to Every and back: the page's script has no part in it.
    const press = screen.getAllByRole('button', { name: DOOR.signIn })[0] as HTMLButtonElement
    const left = fireEvent.submit(press.form!)
    expect(left).toBe(true)
    expect(inertia.posted).toHaveLength(1)
  })

  it('holds every way in while one is on its way, so a second press cannot drop the first one’s answer', () => {
    render(<Welcome inside={false} door />)
    const waysIn = () =>
      [DOOR.button, DOOR.signIn, INVITE.open].flatMap((name) => screen.getAllByRole('button', { name }) as HTMLButtonElement[])
    expect(waysIn()).toHaveLength(5)
    expect(waysIn().every((button) => !button.disabled)).toBe(true)

    const field = screen.getAllByLabelText(DOOR.label)[0] as HTMLInputElement
    fireEvent.change(field, { target: { value: 'someone@example.com' } })
    fireEvent.submit(field.form!)
    expect(waysIn().map((button) => button.disabled)).toEqual([true, true, true, true, true])

    act(() => inertia.answers.forEach((answer) => answer()))
    expect(waysIn().every((button) => !button.disabled)).toBe(true)

    // The code's form holds the others the same way.
    const code = document.querySelector('#code input[type="password"]') as HTMLInputElement
    fireEvent.change(code, { target: { value: 'a code of the test’s own' } })
    fireEvent.submit(code.form!)
    expect(waysIn().map((button) => button.disabled)).toEqual([true, true, true, true, true])
  })

  it('says what the server said about an address by both fields, with the notice still read out', () => {
    inertia.page = { props: { errors: { email_address: 'That does not look like an email address.' } }, flash: {} }
    render(<Welcome inside={false} door />)

    for (const field of screen.getAllByLabelText(DOOR.label)) {
      expect(field.getAttribute('aria-invalid')).toBe('true')
      const described = field.getAttribute('aria-describedby')!.split(' ').map((id) => document.getElementById(id)?.textContent)
      expect(described).toEqual([DOOR.note, 'That does not look like an email address.'])
    }
    expect(screen.getAllByRole('alert').map((alert) => alert.textContent)).toEqual([
      'That does not look like an email address.',
      'That does not look like an email address.',
    ])
  })

  it('says what the server said about the sign-in by both buttons', () => {
    inertia.page = { props: { errors: { every: 'You declined at Every, so you were not let in.' } }, flash: {} }
    render(<Welcome inside={false} door />)

    const alerts = screen.getAllByRole('alert')
    expect(alerts.map((alert) => alert.textContent)).toEqual(['You declined at Every, so you were not let in.', 'You declined at Every, so you were not let in.'])
    for (const alert of alerts) expect(within(alert.closest('form')!).getByRole('button', { name: DOOR.signIn })).toBeTruthy()
    for (const field of screen.getAllByLabelText(DOOR.label)) expect(field.getAttribute('aria-invalid')).toBeNull()
  })

  it('says only what is true with the door there: no invite, and whose account a mark means', () => {
    render(<Welcome inside={false} door />)

    const early = document.getElementById('early')!.textContent
    expect(EARLY.paragraphs.length).toBeGreaterThan(0)
    expect(EARLY.byInvite.length).toBeGreaterThan(0)
    for (const paragraph of [...EARLY.paragraphs, ...WITH_DOOR.early]) expect(early).toContain(paragraph)
    for (const paragraph of EARLY.byInvite) expect(early).not.toContain(paragraph)
    expect(early).toContain(WITH_DOOR.accountMark)
    expect(early).not.toContain(MARKS.account.means)
    for (const tag of screen.getAllByRole('link', { name: MARKS.account.label })) expect(tag.getAttribute('title')).toBe(WITH_DOOR.accountMark)

    expect(screen.getByRole('heading', { level: 2, name: WITH_DOOR.closing })).toBeTruthy()
    expect(screen.queryByRole('heading', { level: 2, name: `${INVITE.button}.` })).toBeNull()
    expect(document.body.textContent).not.toMatch(/invite\b/i)
    // What the page says of trackers is as it was: it still loads none.
    expect(document.body.textContent).toContain('No tracker, here or in the app.')
  })

  it('shows one already let in the open door and no form, in both places', () => {
    render(<Welcome inside door />)

    expect(places()).toHaveLength(2)
    for (const place of places()) {
      expect(within(place).getByRole('link', { name: INVITE.open }).getAttribute('href')).toBe('/')
      expect(place.querySelector('form')).toBeNull()
    }
    expect(screen.queryByLabelText(DOOR.label)).toBeNull()
    expect(screen.queryByRole('button', { name: DOOR.signIn })).toBeNull()
    expect(document.getElementById('code')).toBeNull()
  })

  it('still names the maker’s company in two links and no more', () => {
    render(<Welcome inside={false} door />)

    expect(screen.getAllByRole('link', { name: MAKER.company })).toHaveLength(2)
  })

  it('is taken over from the server’s rendering without complaint, and keeps an address typed early', async () => {
    const complaints = vi.spyOn(console, 'error').mockImplementation(() => {})
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Welcome inside={false} door piece={1} />)
    document.body.append(container)
    const field = container.querySelector('#door input[name="email_address"]') as HTMLInputElement
    field.value = 'someone@example.com'

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Welcome inside={false} door piece={1} />, { onRecoverableError: (error) => console.error(error) })
    })
    expect(complaints.mock.calls).toEqual([])

    fireEvent.click(within(container).getByRole('button', { name: 'Paper' }))
    expect(field.value).toBe('someone@example.com')
    fireEvent.submit(field.form!)
    expect(inertia.posted).toEqual([{ url: '/every/arrivals', data: { email_address: 'someone@example.com', from: 'welcome' } }])

    await act(async () => root?.unmount())
    container.remove()
    complaints.mockRestore()
  })
})

describe('rendered on the server', () => {
  it('is the same markup each time, so a kept rendering fits every visit', () => {
    expect(renderToString(<Welcome inside={false} piece={1} />)).toBe(renderToString(<Welcome inside={false} piece={1} />))
    expect(renderToString(<Welcome inside={false} piece={1} />)).not.toBe(renderToString(<Welcome inside={false} piece={0} />))
    expect(waveform(11, 0.05)).toBe(waveform(11, 0.05))
    expect(waveform(11, 0.05)).not.toBe(waveform(23, 0.05))
  })

  it('is taken over in the browser without a word of complaint', async () => {
    const complaints = vi.spyOn(console, 'error').mockImplementation(() => {})
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Welcome inside={false} piece={1} />)
    document.body.append(container)

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Welcome inside={false} piece={1} />, { onRecoverableError: (error) => console.error(error) })
    })

    expect(complaints.mock.calls).toEqual([])
    await act(async () => root?.unmount())
    container.remove()
    complaints.mockRestore()
  })

  it('keeps an address typed before the script arrived, and sends that', async () => {
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Welcome inside={false} piece={1} />)
    document.body.append(container)
    // The form is in the page as the server sent it, and is typed in before anything is taken over.
    const field = container.querySelector('input[name="email_address"]') as HTMLInputElement
    field.value = 'someone@example.com'

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Welcome inside={false} piece={1} />)
    })
    // Whatever draws the page again leaves the address in the field.
    fireEvent.click(within(container).getByRole('button', { name: 'Paper' }))
    expect(field.value).toBe('someone@example.com')

    fireEvent.submit(field.form!)
    expect(inertia.posted).toEqual([{ url: '/invites', data: { email_address: 'someone@example.com' } }])

    await act(async () => root?.unmount())
    container.remove()
  })

  it('asks for the first picture at once and the rest only as they come near', () => {
    render(<Welcome inside={false} />)

    const [first, ...rest] = [...document.querySelectorAll('img')]
    expect(first.getAttribute('loading')).toBe('eager')
    expect(first.getAttribute('fetchpriority')).toBe('high')
    expect(rest.length).toBeGreaterThan(5)
    for (const picture of rest) expect(picture.getAttribute('loading')).toBe('lazy')
    for (const picture of [first, ...rest]) {
      expect(Number(picture.getAttribute('width'))).toBeGreaterThan(0)
      expect(Number(picture.getAttribute('height'))).toBeGreaterThan(0)
    }
  })
})
