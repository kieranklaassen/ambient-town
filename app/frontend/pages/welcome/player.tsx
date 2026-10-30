import { useCallback, useEffect, useRef, useState, type ReactNode } from 'react'

import { PLAYER, type Scheme } from './copy'
import { Icon } from './icons'
import { FIELD, LOOP, PIECES, pieceAt, pieceLine, shot } from './pieces'
import { hush, playRound, type Sounding } from './sound'

type State = 'stopped' | 'loading' | 'playing' | 'failed'

interface PlayerProps {
  /** The piece the server drew for this visit: any whole number. */
  first: number
  scheme: Scheme
  /** What stands at the right of the foot: the theme picker. */
  children?: ReactNode
}

/**
 * The picture of the instrument, with the piece on its field to be heard: Play sounds that
 * piece round and round and a playhead crosses the picture in time with it, and Another
 * puts a different piece on the field. The server picks the first, so the picture is in the
 * page as it arrives and is the same one the script then takes over.
 */
export function Player({ first, scheme, children }: PlayerProps) {
  const [index, setIndex] = useState(() => pieceAt(first).n - 1)
  const [state, setState] = useState<State>('stopped')
  const head = useRef<HTMLDivElement>(null)
  const sounding = useRef<Sounding | undefined>(undefined)
  /** Counts the presses of Play, so an answer to an earlier one is told from the latest. */
  const turn = useRef(0)
  const piece = pieceAt(index)
  const busy = state === 'playing' || state === 'loading'

  const start = useCallback((at: number) => {
    turn.current += 1
    const mine = turn.current
    setState('loading')
    sounding.current = undefined
    playRound(pieceAt(at).sound, LOOP.seconds, LOOP.overlap, () => {
      sounding.current = undefined
      setState((before) => (before === 'playing' ? 'stopped' : before))
    }).then(
      (handle) => {
        // Nothing came back: something else was asked for meanwhile. If that was not this player, it is left stopped.
        if (!handle) {
          if (turn.current === mine) setState('stopped')
          return
        }
        sounding.current = handle
        setState('playing')
      },
      () => {
        if (turn.current === mine) setState('failed')
      },
    )
  }, [])

  const stop = useCallback(() => {
    turn.current += 1
    hush()
    sounding.current = undefined
    setState('stopped')
  }, [])

  // The playhead is moved outside React: it changes with every frame.
  useEffect(() => {
    if (state !== 'playing') return
    let frame = 0
    const draw = () => {
      const line = head.current
      const seconds = sounding.current?.at() ?? 0
      if (line) {
        const round = ((Math.max(0, seconds) % LOOP.seconds) / LOOP.seconds) * 100
        line.style.transform = `translateX(${round.toFixed(3)}%)`
      }
      frame = requestAnimationFrame(draw)
    }
    frame = requestAnimationFrame(draw)
    return () => cancelAnimationFrame(frame)
  }, [state])

  // Whatever sounds stops when the page lets go of the player.
  useEffect(() => () => hush(), [])

  const another = () => {
    let next = index
    while (PIECES.length > 1 && next === index) next = Math.floor(Math.random() * PIECES.length)
    setIndex(next)
    if (busy) start(next)
    else setState('stopped')
  }

  const toggle = () => (busy ? stop() : start(index))

  return (
    <figure className="player" data-state={state}>
      <div className="shot">
        <Photo scheme={scheme} index={index} />
        <div
          className="player-field"
          aria-hidden="true"
          style={{
            left: `${FIELD.left * 100}%`,
            width: `${(FIELD.right - FIELD.left) * 100}%`,
            top: `${FIELD.top * 100}%`,
            height: `${(FIELD.bottom - FIELD.top) * 100}%`,
          }}
        >
          <div className="player-head" ref={head} />
        </div>
        {/* The same press as Play below, large and over the picture: for a pointer, so it is kept from the keyboard and from a reader. */}
        {!busy && (
          <button className="player-big" type="button" tabIndex={-1} aria-hidden="true" onClick={toggle}>
            <Icon name="play" size={34} />
          </button>
        )}
      </div>
      <div className="shot-foot">
        <div className="player-cells">
          <button className="cell cell-on" type="button" onClick={toggle} aria-pressed={busy}>
            <Icon name={busy ? 'stop' : 'play'} size={14} />
            {state === 'loading' ? PLAYER.loading : busy ? PLAYER.stop : PLAYER.play}
          </button>
          <button className="cell" type="button" onClick={another}>
            <Icon name="again" size={16} />
            {PLAYER.another}
          </button>
          <p className="player-line" aria-live="polite">
            {state === 'failed' ? PLAYER.failed : pieceLine(piece)}
          </p>
        </div>
        {children}
      </div>
      <figcaption>{PLAYER.caption}</figcaption>
    </figure>
  )
}

/** The picture itself. It is the first on the page, so it is asked for at once. */
function Photo({ scheme, index }: { scheme: Scheme; index: number }) {
  const picture = shot(pieceAt(index), scheme)
  return (
    <img
      src={picture.src}
      width={picture.width}
      height={picture.height}
      alt={picture.alt}
      loading="eager"
      decoding="async"
      fetchPriority="high"
    />
  )
}
