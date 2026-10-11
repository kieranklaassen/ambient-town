// What the server's renderer answers Rails with, asked as the render process asks it. There
// is no window here, as there is none in that process.

import { createInertiaApp } from '@inertiajs/react'
import { JSDOM } from 'jsdom'
import { createElement } from 'react'
import { renderToString } from 'react-dom/server'
import { describe, expect, it } from 'vitest'

import { PLACE } from '@/lib/place'
import { RADIO } from '@/lib/radio'
import { OWN, PLAYER, STAGE } from '@/pages/public-pieces/copy'
import type { PublicPiece } from '@/pages/public-pieces/piece'
import { pages as landing } from '@/pages/welcome/pages'

import { render } from './render'

type Asked = Parameters<typeof render>[0]

const asked = (component: string, props: Record<string, unknown>, url: string) =>
  ({ component, props: { errors: {}, ...props }, url, version: 'a build', flash: {} }) as unknown as Asked

function piece(slug: string, more: Partial<PublicPiece> = {}): PublicPiece {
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

const list = (pieces: PublicPiece[]) => asked('public-pieces/index', { title: PLACE.title, pieces, page: 1, older: false, newer: false }, PLACE.path)

/** The body as a browser reads it: the page's data, and the root the page is rendered in. */
async function sent(page: Asked) {
  const rendered = await render(page)
  const { document } = new JSDOM(`<!doctype html><html><head></head><body>${rendered!.body}</body></html>`).window
  return { document, root: document.getElementById('app'), data: document.querySelector('script[data-page="app"]') }
}

describe('the public place, rendered on the server', () => {
  it('has no window to lean on', () => {
    expect(typeof window).toBe('undefined')
  })

  it('sends the list with each title as a link to its piece, each wave drawn, and the bar at the top', async () => {
    const tide = piece('low-tide-k3x9qa', { title: 'Low tide' })
    const fog = piece('fog-b2m4zt', { title: 'Fog', wave: [] })

    const { root } = await sent(list([tide, fog]))

    expect(root?.getAttribute('data-server-rendered')).toBe('true')
    const rows = [...root!.querySelectorAll('ol li')]
    expect(rows.map((row) => row.querySelector('a')!.textContent)).toEqual(['Low tide', 'Fog'])
    expect(rows.map((row) => row.querySelector('a')!.getAttribute('href'))).toEqual([tide.path, fog.path])
    expect(rows.map((row) => row.querySelector('.wave path')!.getAttribute('d')!.match(/M/g)!.length)).toEqual([4, 1])
    expect(rows.map((row) => row.querySelector('img')!.getAttribute('src'))).toEqual([tide.coverSmall, fog.coverSmall])
    const top = root!.querySelector('header')!
    expect([...top.querySelectorAll('a')].map((link) => [link.textContent, link.getAttribute('href')])).toEqual([
      [PLACE.title, PLACE.path],
      [RADIO.title, RADIO.path],
      ['Ambient Town', '/'],
    ])
    // Nothing plays yet, and nothing is asked for.
    expect(root!.querySelector('audio')!.getAttribute('preload')).toBe('none')
    expect(root!.querySelector('audio')!.hasAttribute('src')).toBe(false)
  })

  it('sends the same page to everyone: nothing in it says whose a piece is, and nobody is offered Delete', async () => {
    const tide = piece('low-tide-k3x9qa', { title: 'Low tide' })

    const listed = await sent(list([tide]))
    const shown = await sent(asked('public-pieces/show', { title: 'Low tide', piece: tide }, tide.path))

    for (const { root } of [listed, shown]) {
      expect(root!.querySelector('[data-own], .piece-delete, .piece-ask')).toBeNull()
      expect([...root!.querySelectorAll('button')].map((button) => button.textContent).filter((said) => said === OWN.delete)).toEqual([])
    }
  })

  it('sends the list with nothing on it as a page that says so', async () => {
    const { root } = await sent(list([]))

    expect(root!.querySelector('ol')).toBeNull()
    expect(root!.querySelector('main a')!.getAttribute('href')).toBe('/')
  })

  it('sends a piece’s page with the browser’s own audio control on the piece’s audio', async () => {
    const tide = piece('low-tide-k3x9qa', { title: 'Low tide', description: 'One take.\nNo edits.' })

    const { root } = await sent(asked('public-pieces/show', { title: 'Low tide', piece: tide }, tide.path))

    expect(root!.querySelector('h1')!.textContent).toBe('Low tide')
    const control = root!.querySelector('audio[controls]')!
    expect(control.getAttribute('src')).toBe(tide.audio)
    expect(control.getAttribute('preload')).toBe('none')
    expect(control.hasAttribute('hidden')).toBe(false)
    expect(root!.querySelector('.piece-description')!.textContent).toBe('One take.\nNo edits.')
    expect(root!.querySelector('.wave path')).not.toBeNull()
  })

  it('sends a playable piece’s page as it stands before a press: the field, a sentence, Play, and no audio control', async () => {
    const harbour = piece('harbour-7hk2pd', { title: 'Harbour', kind: 'playable', audio: null, file: `${PLACE.path}/harbour-7hk2pd/piece`, wave: [] })

    const { root, data } = await sent(asked('public-pieces/show', { title: 'Harbour', piece: harbour, engine: '/vite/assets/playable-abc123.js' }, harbour.path))

    expect(root!.querySelector('h1')!.textContent).toBe('Harbour')
    const stage = root!.querySelector('section.stage')!
    expect(stage.getAttribute('aria-label')).toBe(`${STAGE.label} Harbour`)
    expect(stage.querySelector('canvas')).not.toBeNull()
    expect(stage.querySelector('.stage-lead p')!.textContent).toBe(STAGE.lead)
    expect(stage.querySelector('noscript')!.textContent).toContain(STAGE.unscripted)
    expect(stage.querySelector('button.piece-play')!.getAttribute('aria-label')).toBe(`${STAGE.play} Harbour`)
    expect(stage.querySelector('[role="group"]')).toBeNull()
    expect(root!.querySelector('audio[controls]')).toBeNull()
    expect(root!.querySelector('.wave')).toBeNull()
    // The script that plays it is named to the page, and is no part of what the server ran to render it.
    expect(data!.textContent).toContain('playable-abc123.js')
  })

  it('sends a playable piece as a row of the list that leads to its page, and says it is played live', async () => {
    const harbour = piece('harbour-7hk2pd', { title: 'Harbour', kind: 'playable', audio: null, file: `${PLACE.path}/harbour-7hk2pd/piece`, wave: [] })

    const { root } = await sent(list([harbour]))

    const row = root!.querySelector('ol li')!
    expect(row.querySelector('a.piece-play')!.getAttribute('href')).toBe(harbour.path)
    expect(row.querySelector('a.piece-play')!.getAttribute('aria-label')).toBe(`${STAGE.open} Harbour`)
    expect(row.querySelector('.piece-live')!.textContent).toBe(STAGE.row)
    expect(row.querySelector('.piece-length')!.textContent).toBe(STAGE.kind)
    expect(row.querySelector('.wave')).toBeNull()
  })

  it('sends the page of a playable piece that has audio beside it with the stage, and under it the label and the browser’s own audio control on that audio', async () => {
    const estuary = piece('estuary-4vd8ns', { title: 'Estuary', kind: 'playable', file: `${PLACE.path}/estuary-4vd8ns/piece`, durationSec: 245 })

    const { root, data } = await sent(asked('public-pieces/show', { title: 'Estuary', piece: estuary, engine: '/vite/assets/playable-abc123.js' }, estuary.path))

    expect(root!.querySelector('h1')!.textContent).toBe('Estuary')
    // The stage, as it stands before a press.
    const stage = root!.querySelector('section.stage')!
    expect(stage.getAttribute('aria-label')).toBe(`${STAGE.label} Estuary`)
    expect(stage.querySelector('canvas')).not.toBeNull()
    expect(stage.querySelector('.stage-lead p')!.textContent).toBe(STAGE.lead)
    expect(stage.querySelector('button.piece-play')!.getAttribute('aria-label')).toBe(`${STAGE.play} Estuary`)
    expect(stage.querySelector('audio')).toBeNull()
    // The recording, after the stage: what a browser with no script plays it with.
    expect(root!.querySelectorAll('.piece-recording')).toHaveLength(1)
    const recording = root!.querySelector('.piece-recording')!
    expect(stage.compareDocumentPosition(recording) & 4).toBe(4)
    expect(recording.querySelector('p.label')!.textContent).toBe(STAGE.recording)
    // It is a group named by that line, which tells its Play from the stage's of the same name.
    expect(recording.getAttribute('role')).toBe('group')
    expect(recording.getAttribute('aria-labelledby')).toBe(recording.querySelector('p.label')!.id)
    expect(root!.querySelectorAll(`[id="${recording.querySelector('p.label')!.id}"]`)).toHaveLength(1)
    expect(root!.querySelectorAll('audio[controls]')).toHaveLength(1)
    const control = recording.querySelector('audio[controls]')!
    expect(control.getAttribute('src')).toBe(estuary.audio)
    expect(control.getAttribute('preload')).toBe('none')
    expect(control.hasAttribute('hidden')).toBe(false)
    expect(recording.querySelector('button.piece-play')!.getAttribute('aria-label')).toBe(`${PLAYER.play} Estuary`)
    expect(recording.querySelector('.wave path')!.getAttribute('d')!.match(/M/g)!.length).toBe(4)
    expect(recording.querySelector('.piece-length')!.textContent).toBe('4:05')
    expect(data!.textContent).toContain('playable-abc123.js')
  })

  it('sends a playable piece that has audio beside it as a row of the list with Play and its wave, which says Playable where a length would be', async () => {
    const estuary = piece('estuary-4vd8ns', { title: 'Estuary', kind: 'playable', file: `${PLACE.path}/estuary-4vd8ns/piece`, durationSec: 245 })

    const { root } = await sent(list([estuary]))

    const row = root!.querySelector('ol li')!
    expect(row.querySelector('button.piece-play')!.getAttribute('aria-label')).toBe(`${PLAYER.play} Estuary`)
    expect(row.querySelector('a.piece-play')).toBeNull()
    expect(row.querySelector('.piece-live')).toBeNull()
    expect(row.querySelector('.wave path')!.getAttribute('d')!.match(/M/g)!.length).toBe(4)
    expect(row.querySelector('.piece-length')!.textContent).toBe(STAGE.kind)
    // The one link in the row is its title, which leads to its page.
    expect([...row.querySelectorAll('a')].map((link) => [link.textContent, link.getAttribute('href')])).toEqual([['Estuary', estuary.path]])
  })

  it('keeps the page whole when a title or a maker’s name opens a comment and a script', async () => {
    const opens = '<!--<script>'
    const titled = piece('titled', { title: opens })
    const named = piece('named', { title: 'Named', by: opens })

    const { root, data } = await sent(list([titled, named]))

    // The root is in the page, after the data and not inside it, with both rows in it.
    expect(root).not.toBeNull()
    const rows = [...root!.querySelectorAll('ol li')]
    expect(rows.map((row) => row.querySelector('a')!.textContent)).toEqual([opens, 'Named'])
    expect(rows[1].querySelector('.piece-by')!.textContent).toBe(opens)
    // The data is what was sent, and nothing after it was read as part of it.
    const read = JSON.parse(data!.textContent!)
    expect(read.props.pieces.map((sent: PublicPiece) => [sent.title, sent.by])).toEqual([
      [opens, 'Ada'],
      ['Named', opens],
    ])
  })

  it('sends a piece’s words as text, whatever is written in them', async () => {
    const written = '</script><script>alert(1)</script><a href="https://example.com">here</a>'
    const marked = piece('marked', { title: written, by: written, description: written, tags: [written] })

    const { document, root, data } = await sent(asked('public-pieces/show', { title: written, piece: marked }, marked.path))

    expect(document.querySelectorAll('script')).toHaveLength(1)
    expect(root!.querySelectorAll('article a')).toHaveLength(0)
    expect(root!.querySelector('h1')!.textContent).toBe(written)
    expect(root!.querySelector('.piece-description')!.textContent).toBe(written)
    expect(JSON.parse(data!.textContent!).props.piece.description).toBe(written)
  })
})

describe('the landing page, rendered on the server', () => {
  it('is rendered by the same process, to the very markup it had', async () => {
    const page = asked('welcome/show', { inside: false, piece: 1 }, '/')
    // What the renderer did while the landing page was the only page it had.
    const before = await createInertiaApp({
      page,
      render: renderToString,
      resolve: (name) => landing[name],
      setup: ({ App, props }) => createElement(App, props),
    })

    const now = await render(page)

    expect(now).toEqual(before)
    expect(now!.body).toContain('Paint sound onto a slow loop.')
  })
})

describe('a page that is not rendered on the server', () => {
  it('is refused by name', async () => {
    await expect(render(asked('live/index', {}, '/'))).rejects.toThrow('live/index is not rendered on the server')
  })
})
