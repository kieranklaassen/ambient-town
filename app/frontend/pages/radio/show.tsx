import { useCallback, useEffect, useRef, useState, useSyncExternalStore } from 'react'

import { PLACE } from '@/lib/place'
import { RADIO } from '@/lib/radio'

import { clock } from '../public-pieces/piece'
import { COMING, DIAL, ON_AIR } from './copy'
import { createDeck } from './deck'
import { createField } from './field'
import { createLivePieces } from './live'
import { createMix, type Ear } from './mix'
import { playedLive, type RadioPiece } from './piece'
import { createRadio, type OnAir, type Radio } from './radio'

/** How old the list of pieces may be when a piece begins, before the server is asked for it again. */
const LIST_AGE_MS = 5 * 60 * 1000

interface ShowProps {
  /** The document's title, as the server wrote it in the head. */
  title: string
  /** The published pieces there is audio of, newest first. The page draws the order itself. */
  pieces: RadioPiece[]
  /** The playable pieces there is no audio of, which are played live. They take their turns among the others. */
  playable: RadioPiece[]
  /** Where the same list is asked for again while the radio plays. */
  list: string
  /** Where the Square and Ambient Town are. */
  square: string
  home: string
  /** Where the script that plays a playable piece is. It is asked for once such a piece is to play. */
  engine: string
}

/**
 * The radio: every piece on the Square, one into the next, and a field the sound paints.
 * Nothing is asked of the server and nothing sounds until Tune in is pressed, since a
 * browser lets sound start in a press and not before. From then on the radio plays
 * (radio.ts) and the page shows what plays, with Play and Skip. A playable piece with no
 * audio beside it is played live (live.ts), into the same mix as the files.
 */
export default function Show({ title, pieces, playable, list, square, home, engine }: ShowProps) {
  const [live] = useState(() => createLivePieces(engine))
  const [radio] = useState(() => createRadio(onTheList({ pieces, playable }), { opener: live }))
  const [ear, setEar] = useState<Ear | null>(null)
  const first = useRef<HTMLAudioElement>(null)
  const second = useRef<HTMLAudioElement>(null)
  const onAir = useSyncExternalStore(radio.subscribe, radio.onAir, radio.onAir)

  // The two decks and the mix they sound through. The mix makes nothing until the first press.
  // A deck is its audio element, and plays a playable piece live in that element's place (deck.ts).
  useEffect(() => {
    if (!first.current || !second.current) return
    const elements = [first.current, second.current]
    const mix = createMix(elements)
    live.on(mix)
    const decks = elements.map((element, at) => createDeck(element, at, live, mix))
    setEar(mix)
    const detach = radio.attach(decks, mix)
    return () => {
      detach()
      for (const deck of decks) deck.letGo?.()
      live.want(null)
      live.on(null)
    }
  }, [radio, live])

  useTitle(onAir.now ? `${onAir.now.title} · ${title}` : title)
  useList(radio, list, onAir.now)
  useKeys(radio)
  useSystemControls(radio, onAir.now)

  return (
    <div className="radio">
      <header className="bar">
        <div className="wrap bar-in">
          <span className="name">{RADIO.title}</span>
          {/* Plain links: the Square and the instrument each have an entry of their own, and leaving stops the radio. */}
          <p className="radio-ways">
            <a href={square}>{PLACE.title}</a>
            <a href={home}>Ambient Town</a>
          </p>
        </div>
      </header>
      <main className="radio-stage" data-off={onAir.status === 'off' || undefined}>
        <Painted radio={radio} ear={ear} />
        {onAir.status === 'off' && <Dial onAir={onAir} home={home} tune={radio.play} />}
      </main>
      {onAir.now && <Strip radio={radio} onAir={onAir} now={onAir.now} />}
      <audio ref={first} preload="none" />
      <audio ref={second} preload="none" />
    </div>
  )
}

/** Before the first press, and after the radio gave up: what it is, and the press that starts it. */
function Dial({ onAir, home, tune }: { onAir: OnAir; home: string; tune: () => void }) {
  return (
    <div className="wrap radio-dial">
      <h1>{RADIO.title}</h1>
      {onAir.count === 0 ? (
        <div className="radio-none">
          <p className="lead">{DIAL.empty}</p>
          <p>
            {DIAL.where} <a href={home}>Ambient Town</a>.
          </p>
        </div>
      ) : (
        <>
          <p className="lead">{onAir.failed ? DIAL.cannot : DIAL.lead}</p>
          <div className="radio-start">
            <button className="cell cell-on" type="button" onClick={tune}>
              <Glyph d={PLAY} />
              {onAir.failed ? DIAL.again : DIAL.tune}
            </button>
            <span className="radio-count">
              {onAir.count} {onAir.count === 1 ? DIAL.piece : DIAL.pieces}
            </span>
          </div>
        </>
      )}
    </div>
  )
}

/**
 * The strip at the foot: the piece that plays, with its cover, its title as the way to its
 * page on the Square, its maker and how far into its turn it is, then Play and Skip and the
 * piece that follows. The title opens in a tab of its own, so the radio goes on.
 */
function Strip({ radio, onAir, now }: { radio: Radio; onAir: OnAir; now: RadioPiece }) {
  const sounds = onAir.status === 'playing' || onAir.status === 'loading'
  const cover = now.coverSmall ?? now.cover

  return (
    <section className="radio-strip" aria-label={ON_AIR.region}>
      <Progress radio={radio} />
      <div className="wrap radio-strip-in">
        {cover ? (
          <img className="radio-cover" src={cover} width={72} height={72} alt={`${ON_AIR.cover} ${now.title}`} decoding="async" />
        ) : (
          <span className="radio-cover" />
        )}
        {/* Said to a reader when the piece changes, which is all that changes here by itself. */}
        <div className="radio-names" aria-live="polite">
          <a className="radio-title" href={now.path} target="_blank" rel="noopener">
            {now.title}
          </a>
          <Maker piece={now} />
        </div>
        <Times radio={radio} />
        <div className="radio-keys">
          <button
            className="radio-key"
            type="button"
            data-state={onAir.status}
            aria-busy={onAir.status === 'loading' || undefined}
            aria-label={sounds ? ON_AIR.pause : ON_AIR.play}
            onClick={radio.toggle}
          >
            <Glyph d={sounds ? PAUSE : PLAY} />
          </button>
          <button className="radio-key" type="button" aria-label={ON_AIR.skip} onClick={radio.skip}>
            <Glyph d={SKIP} />
          </button>
        </div>
        {onAir.next && (
          <p className="radio-next">
            <span className="label">{ON_AIR.next}</span>
            <span className="radio-next-title">{onAir.next.title}</span>
            <Maker piece={onAir.next} />
          </p>
        )}
      </div>
    </section>
  )
}

/** Under a piece's title: who made it, and that it is played live where it is. */
function Maker({ piece }: { piece: RadioPiece }) {
  const said = [piece.by && `${ON_AIR.by} ${piece.by}`, playedLive(piece) && ON_AIR.live].filter(Boolean)
  return said.length > 0 ? <span className="radio-by">{said.join(' · ')}</span> : null
}

/**
 * The field (field.ts): a canvas the sound paints, drawn by frame and never through React.
 * It is told when a piece begins, to put its line down, and how far off the next one is.
 */
function Painted({ radio, ear }: { radio: Radio; ear: Ear | null }) {
  const canvas = useRef<HTMLCanvasElement>(null)

  useEffect(() => {
    if (!canvas.current || !ear) return
    const field = createField(canvas.current, ear)
    field.resize()
    const sized = new ResizeObserver(() => field.resize())
    sized.observe(canvas.current)

    let playing = radio.onAir().now
    const changed = radio.subscribe(() => {
      const { now } = radio.onAir()
      if (now && now.slug !== playing?.slug) field.mark(now.title)
      playing = now
    })

    let frame = 0
    const step = (time: number) => {
      const { status, next } = radio.onAir()
      const until = radio.untilNext()
      field.frame(time, status === 'playing', next && until !== null ? { text: `${COMING} · ${next.title}`, inSeconds: until } : null)
      frame = requestAnimationFrame(step)
    }
    frame = requestAnimationFrame(step)

    return () => {
      cancelAnimationFrame(frame)
      changed()
      sized.disconnect()
    }
  }, [radio, ear])

  return <canvas ref={canvas} className="radio-field" aria-hidden="true" />
}

/** Calls `draw` on every frame with how long the playing piece has been on the air and how long it is on the air in all (radio.ts). */
function useFrames(radio: Radio, draw: (seconds: number, length: number) => void) {
  useEffect(() => {
    let frame = 0
    const step = () => {
      draw(radio.seconds(), radio.length())
      frame = requestAnimationFrame(step)
    }
    step()
    return () => cancelAnimationFrame(frame)
  }, [radio, draw])
}

/** The line along the strip's head: how much of the piece's turn on the air is over. */
function Progress({ radio }: { radio: Radio }) {
  const played = useRef<HTMLSpanElement>(null)
  const draw = useCallback((seconds: number, length: number) => {
    const part = length > 0 ? Math.min(seconds / length, 1) : 0
    if (played.current) played.current.style.transform = `scaleX(${part.toFixed(4)})`
  }, [])
  useFrames(radio, draw)

  return (
    <div className="radio-progress" aria-hidden="true">
      <span ref={played} />
    </div>
  )
}

/** How long the piece has been on the air, and how long it is on the air in all: its turn, which is not its own length. */
function Times({ radio }: { radio: Radio }) {
  const elapsed = useRef<HTMLSpanElement>(null)
  const whole = useRef<HTMLSpanElement>(null)
  const draw = useCallback((seconds: number, length: number) => {
    write(elapsed.current, clock(seconds))
    write(whole.current, clock(length))
  }, [])
  useFrames(radio, draw)

  return (
    <p className="radio-times">
      <span ref={elapsed}>{clock(radio.seconds())}</span> / <span ref={whole}>{clock(radio.length())}</span>
    </p>
  )
}

function write(into: HTMLElement | null, text: string) {
  if (into && into.textContent !== text) into.textContent = text
}

/** In the hand of the instrument's own glyphs: a grid twelve wide and ten high. */
const PLAY = 'M3 1L10 5L3 9Z'
const PAUSE = 'M3 1.5H5.2V8.5H3ZM6.8 1.5H9V8.5H6.8Z'
const SKIP = 'M2 1L8.2 5L2 9ZM8.8 1.5H10.6V8.5H8.8Z'

function Glyph({ d }: { d: string }) {
  return (
    <svg className="icon" viewBox="0 0 12 10" width="17" height="14" aria-hidden="true" fill="currentColor">
      <path d={d} />
    </svg>
  )
}

/** The page is one page and its head is written once, so the tab's title is set from here: the piece that plays, then the radio's. */
function useTitle(title: string) {
  useEffect(() => {
    document.title = title
  }, [title])
}

/**
 * Everything the radio plays, from the two lists the server hands over (RadiosController):
 * the pieces there is audio of, and the playable ones played live. A server from before
 * playable pieces were played here hands over the first alone.
 */
function onTheList(lists: { pieces: RadioPiece[]; playable?: unknown }): RadioPiece[] {
  return Array.isArray(lists.playable) ? [...lists.pieces, ...(lists.playable as RadioPiece[])] : lists.pieces
}

/**
 * Asks the server for the list again when a piece begins and the list is old: a piece
 * published since joins the round, and one taken down leaves it. An answer that is not the
 * list, from a server that is away or a site that has been closed, leaves the list as it is.
 */
function useList(radio: Radio, list: string, now: RadioPiece | null) {
  const read = useRef(Date.now())
  useEffect(() => {
    if (!now || Date.now() - read.current < LIST_AGE_MS) return
    read.current = Date.now()
    fetch(list, { headers: { accept: 'application/json' } })
      .then((answer) => (answer.ok ? answer.json() : null))
      .then((body: { pieces?: unknown; playable?: unknown } | null) => {
        if (Array.isArray(body?.pieces)) radio.update(onTheList({ pieces: body.pieces as RadioPiece[], playable: body.playable }))
      })
      .catch(() => {})
  }, [radio, list, now])
}

/** Space plays and pauses and the right arrow skips, wherever the keyboard is but on a control of its own. */
function useKeys(radio: Radio) {
  useEffect(() => {
    const pressed = (event: KeyboardEvent) => {
      if (event.defaultPrevented || event.metaKey || event.ctrlKey || event.altKey) return
      if (event.target instanceof Element && event.target.closest('a, button, input, textarea, select')) return
      if (event.key === ' ') radio.toggle()
      else if (event.key === 'ArrowRight') radio.skip()
      else return
      event.preventDefault()
    }
    document.addEventListener('keydown', pressed)
    return () => document.removeEventListener('keydown', pressed)
  }, [radio])
}

/** What the system shows of the radio outside the page, on a lock screen and beside its media keys, and what those keys do. */
function useSystemControls(radio: Radio, now: RadioPiece | null) {
  useEffect(() => {
    if (!('mediaSession' in navigator)) return
    const session = navigator.mediaSession
    const keys: [MediaSessionAction, () => void][] = [
      ['play', radio.play],
      ['pause', radio.pause],
      ['nexttrack', radio.skip],
    ]
    for (const [key, press] of keys) session.setActionHandler(key, press)
    return () => {
      for (const [key] of keys) session.setActionHandler(key, null)
    }
  }, [radio])

  useEffect(() => {
    if (!now || !('mediaSession' in navigator) || typeof MediaMetadata === 'undefined') return
    const artwork: MediaImage[] = []
    if (now.coverSmall) artwork.push({ src: now.coverSmall, sizes: '320x320', type: 'image/jpeg' })
    if (now.cover) artwork.push({ src: now.cover, sizes: '1400x1400', type: 'image/jpeg' })
    navigator.mediaSession.metadata = new MediaMetadata({ title: now.title, artist: now.by ?? '', album: RADIO.title, artwork })
  }, [now])
}
