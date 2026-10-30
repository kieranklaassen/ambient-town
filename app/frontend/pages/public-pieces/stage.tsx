import {
  useCallback,
  useEffect,
  useRef,
  useState,
  useSyncExternalStore,
  type CSSProperties,
  type KeyboardEvent,
  type PointerEvent,
} from 'react'

// Types alone: nothing of the engine is in this page's script (stage-engine.ts).
import type { Stage as OpenedStage, StageOpening, StageOptions, StageProgress, StageState } from '@/player/stage'
import type { FieldPalette } from '@/player/view'

import { STAGE } from './copy'
import type { PublicPiece } from './piece'
import { usePlayback, usePlaying } from './player'
import { askedToPlay, engineAt, engineAtHand, forgetAsked, opensAhead, type StageEngine } from './stage-engine'

/** What a key moves a dial by. */
const DIAL_STEP = 0.05

/** The field's colours, as the page's theme has them. */
function paletteOf(page: Element): FieldPalette {
  const theme = getComputedStyle(page)
  const colour = (name: string, otherwise: string) => theme.getPropertyValue(name).trim() || otherwise
  const strokes = ['#5fb3a6', '#5a9ac0', '#a9b060', '#6fa070', '#d0b860', '#8f9994'].map((otherwise, at) =>
    colour(`--lm-brush-${at + 1}`, otherwise),
  )
  return {
    ground: colour('--lm-sunken', '#1e2220'),
    line: colour('--lm-grid-line-strong', '#3a423e'),
    playhead: colour('--lm-playhead', '#f0f4f2'),
    strokes: [...strokes, strokes[5]!],
  }
}

interface StageProps {
  piece: PublicPiece
  /** Where the script that plays a piece is. */
  engine: string
}

/**
 * A playable piece, on its own page: the field, Play, and once the piece is open what plays
 * it. The piece is opened ahead of its Play, once the page is at rest and in sight: its file
 * is fetched and its sounds are made ready while the visitor reads, so the press starts it at
 * once, and a press that comes sooner starts it when it is open. Where the visitor has asked
 * the browser to spare their data nothing of the piece is fetched until Play is pressed. Once
 * started it plays by itself (player/wander.ts) until a control is touched, and By itself
 * hands it back. Leaving the page stops it and lets go of everything it held.
 *
 * It is rendered on the server as it stands before any of that: the field with a sentence
 * over it, and Play.
 */
export function Stage({ piece, engine }: StageProps) {
  const playback = usePlayback()
  const audio = usePlaying()
  const canvas = useRef<HTMLCanvasElement>(null)
  const [stage, setStage] = useState<OpenedStage | null>(null)
  const [opening, setOpening] = useState<StageProgress | null>(null)
  const [failed, setFailed] = useState<string | null>(null)
  /** Play was pressed while the piece was still on its way: it starts when it is open. */
  const [pressed, setPressed] = useState(false)
  /** Each opening has a number: one that was overtaken, or whose page was left, is closed when it arrives. */
  const turn = useRef(0)
  const held = useRef<OpenedStage | null>(null)
  /** The opening that is under way, for a press to wake. */
  const under = useRef<StageOpening | null>(null)
  const busy = useRef(false)
  const wanted = useRef(false)

  const state = useSyncExternalStore<StageState | null>(
    useCallback((changed: () => void) => stage?.subscribe(changed) ?? (() => {}), [stage]),
    () => stage?.state ?? null,
    () => null,
  )

  /**
   * Opens the piece. With `play` it is a press of Play, and the piece starts once it is
   * open; without, it is opened ahead of one and waits for it.
   */
  const open = useCallback(
    (play: boolean) => {
      if (held.current || piece.file === null) return
      if (play) {
        wanted.current = true
        setPressed(true)
        // A piece that was begun with no press has an audio context the browser keeps off: it
        // is asked to sound here, inside the press, which is where some browsers want that asked.
        under.current?.wake()
      }
      if (busy.current) return
      busy.current = true
      const mine = ++turn.current
      setFailed(null)
      setOpening({ step: 'file' })
      const options: StageOptions = {
        url: piece.file,
        palette: paletteOf(document.documentElement),
        progress: (progress) => {
          if (turn.current === mine) setOpening(progress)
        },
      }
      // A browser that will not make an audio context, or a script that is not the one that plays
      // a piece, fails as any opening does: the line says so and Play can be pressed again.
      const start = (loaded: StageEngine): Promise<OpenedStage> => {
        try {
          const begun = loaded.beginStage(options)
          if (turn.current === mine) under.current = begun
          // A press that came while the script was on its way is over by now. The ask is made all the
          // same: most browsers go by whether the page was ever pressed, and one that wants the ask
          // inside a press says so when the piece is played.
          if (wanted.current) begun.wake()
          return begun.opened
        } catch {
          return Promise.reject(new Error(STAGE.cannot))
        }
      }
      // With the script at hand a press makes the piece's audio context inside itself, which is
      // what some browsers ask before they let it sound.
      const atHand = engineAtHand(engine)
      const arriving = atHand
        ? start(atHand)
        : engineAt(engine).then(
            // Overtaken while the script was on its way: the piece is not fetched for nobody.
            (loaded) => (turn.current === mine ? start(loaded) : Promise.reject(new Error(STAGE.cannot))),
            // The browser's own words for a script it could not fetch name the script's address.
            () => Promise.reject(new Error(STAGE.noScript)),
          )
      arriving.then(
        (opened) => {
          if (turn.current !== mine) return void opened.close()
          const play = wanted.current
          if (play) forgetAsked()
          busy.current = false
          wanted.current = false
          under.current = null
          held.current = opened
          setOpening(null)
          setPressed(false)
          setStage(opened)
          // One sound at a time, and the last press has it: an audio piece that was started in
          // the bar at the foot while this one opened goes on, and this one waits for its Play.
          if (play && playback.playing().status === 'stopped') void opened.play()
        },
        (failure: unknown) => {
          if (turn.current !== mine) return
          busy.current = false
          wanted.current = false
          under.current = null
          setOpening(null)
          setPressed(false)
          setFailed(failure instanceof Error && failure.message ? failure.message : STAGE.cannot)
        },
      )
    },
    [engine, piece.file, playback],
  )

  // Once the page is at rest and in sight the script is asked for, so a press finds it there,
  // and with it the piece is opened ahead of its Play (`opensAhead`).
  useEffect(() => {
    let left = false
    let waiting: number | null = null
    const idle = typeof requestIdleCallback === 'function'
    const ask = () => {
      waiting = null
      void engineAt(engine).then(
        () => {
          if (!left && opensAhead()) open(false)
        },
        () => {},
      )
    }
    const rest = () => {
      if (document.visibilityState !== 'visible') return
      document.removeEventListener('visibilitychange', rest)
      waiting = idle ? requestIdleCallback(ask) : window.setTimeout(ask, 200)
    }
    document.addEventListener('visibilitychange', rest)
    rest()
    return () => {
      left = true
      document.removeEventListener('visibilitychange', rest)
      if (waiting === null) return
      if (idle) cancelIdleCallback(waiting)
      else window.clearTimeout(waiting)
    }
  }, [engine, open])

  // Leaving the page stops the piece. An opening still on its way is closed when it arrives.
  useEffect(
    () => () => {
      turn.current += 1
      busy.current = false
      wanted.current = false
      under.current = null
      void held.current?.close()
      held.current = null
      setStage(null)
      setOpening(null)
      setPressed(false)
    },
    [],
  )

  // A press of play in the list brought this page: the piece starts as it would from Play here.
  useEffect(() => {
    if (!askedToPlay(piece.slug)) return
    playback.pause()
    open(true)
  }, [open, piece.slug, playback])

  // One sound at a time: an audio piece that starts from the bar at the foot stops this one.
  useEffect(() => {
    if (audio.status !== 'stopped') void held.current?.stop()
  }, [audio.status])

  useEffect(() => (stage && canvas.current ? stage.show(canvas.current) : undefined), [stage])

  const press = () => {
    forgetAsked()
    if (stage?.state.playing) return void stage.stop()
    // One sound at a time: an audio piece that plays in the bar at the foot gives way.
    playback.pause()
    if (stage) void stage.play()
    else open(true)
  }

  const playing = state?.playing ?? false
  // A piece that is opened ahead of its Play is not waited for by anyone: Play reads as Play until it is pressed.
  const awaited = opening !== null && pressed
  const status = awaited ? 'loading' : playing ? 'playing' : 'stopped'

  return (
    <section className="stage" aria-label={`${STAGE.label} ${piece.title}`} data-self={state?.byItself || undefined}>
      <div className="stage-field">
        <canvas ref={canvas} title={stage ? STAGE.field : undefined} />
        {!stage && (
          <div className="stage-lead">
            <p>{STAGE.lead}</p>
            <noscript>
              <p>{STAGE.unscripted}</p>
            </noscript>
          </div>
        )}
      </div>
      <div className="stage-bar">
        <button
          className="piece-play"
          type="button"
          data-state={status}
          aria-busy={awaited || undefined}
          aria-label={`${playing ? STAGE.stop : STAGE.play} ${piece.title}`}
          onClick={press}
        >
          <svg className="icon" viewBox="0 0 12 10" width="17" height="14" aria-hidden="true" fill="currentColor">
            <path d={playing ? 'M3 1.5H9V8.5H3Z' : 'M3 1L10 5L3 9Z'} />
          </svg>
        </button>
        {stage && state && (
          <button
            className={`cell${state.byItself ? ' cell-on' : ''}`}
            type="button"
            aria-pressed={state.byItself}
            title={STAGE.byItselfTitle}
            onClick={() => stage.byItself(!state.byItself)}
          >
            {STAGE.byItself}
          </button>
        )}
        <p className="stage-line" role="status" data-failed={failed !== null || undefined}>
          {said(state, opening, failed)}
        </p>
        {stage && state && (
          <button className="cell" type="button" title={STAGE.resetTitle} disabled={!state.performing} onClick={() => stage.reset()}>
            {STAGE.reset}
          </button>
        )}
      </div>
      {stage && state && (
        <div className="stage-blocks">
          {state.scenes.length > 0 && (
            <div className="stage-block" role="group" aria-label={STAGE.scenes}>
              <p className="label">{STAGE.scenes}</p>
              <div className="stage-cells">
                {state.scenes.map((scene) => {
                  const on = state.scene === scene.id && state.queued === null
                  return (
                    <button
                      key={scene.id}
                      className={`cell${on ? ' cell-on' : ''}`}
                      type="button"
                      aria-pressed={on}
                      data-waits={state.queued === scene.id || undefined}
                      onClick={() => stage.go(scene.id)}
                    >
                      {scene.name}
                    </button>
                  )
                })}
              </div>
            </div>
          )}
          <div className="stage-block" role="group" aria-label={STAGE.dials}>
            <p className="label">{STAGE.dials}</p>
            <div className="stage-dials">
              {state.dials.map((dial) => (
                <Dial key={dial.id} dial={dial} onMove={(value) => stage.dial(dial.id, value)} />
              ))}
            </div>
          </div>
          {state.sounds.length > 0 && (
            <div className="stage-block" role="group" aria-label={STAGE.soundsIn}>
              <p className="label">{STAGE.soundsIn}</p>
              <div className="stage-cells">
                {state.sounds.map((sound) => (
                  <button
                    key={sound.id}
                    className="cell stage-sound"
                    type="button"
                    aria-pressed={sound.in}
                    data-held={(sound.in && sound.held) || undefined}
                    title={sound.in && sound.held ? STAGE.held : undefined}
                    onClick={() => stage.sound(sound.id, !sound.in)}
                  >
                    <i style={{ background: sound.colour }} />
                    {sound.name}
                  </button>
                ))}
              </div>
            </div>
          )}
          {state.cues.length > 0 && (
            <div className="stage-block" role="group" aria-label={STAGE.cues}>
              <p className="label">{STAGE.cues}</p>
              <div className="stage-cells">
                {state.cues.map((cue) => (
                  <button key={cue.id} className="cell" type="button" disabled={!state.playing} onClick={() => stage.cue(cue.id)}>
                    {cue.name}
                  </button>
                ))}
              </div>
            </div>
          )}
        </div>
      )}
      {state && state.silent.length > 0 && (
        <p className="stage-silent">
          {STAGE.silent} {state.silent.map((sound) => sound.name).join(', ')}.
        </p>
      )}
    </section>
  )
}

/** What the line beside Play says: why it failed, how far the opening has got, or where the music stands. */
function said(state: StageState | null, opening: StageProgress | null, failed: string | null): string {
  if (failed !== null) return failed
  if (opening !== null) {
    if (opening.step === 'sounds') return opening.of > 0 ? STAGE.sounds(opening.ready, opening.of) : STAGE.opening
    // Its file, while it is still on its way: once all of it has come the piece is being opened.
    const { got, of } = opening
    return got !== undefined && of !== undefined && got < of ? STAGE.fetching(got, of) : STAGE.opening
  }
  if (!state) return ''
  if (state.said !== null) return state.said
  if (!state.playing) return STAGE.ready
  const name = (id: string | null) => state.scenes.find((scene) => scene.id === id)?.name
  const waits = name(state.queued)
  if (waits !== undefined) return `${waits} ${STAGE.next}`
  // By itself a piece moves its dials, which is not a hand on it.
  return name(state.scene) ?? (state.byItself ? STAGE.byItself : state.performing ? STAGE.inYourHands : STAGE.asComposed)
}

interface DialProps {
  dial: StageState['dials'][number]
  onMove: (value: number) => void
}

/**
 * One dial as a bar to drag along: how far it is filled is where it stands. A press sets it
 * there and a drag carries it, the arrow keys move it a step, Home and End go to its ends,
 * and a double press puts it back where it rests. A finger that lands on it may be about to
 * scroll the page, so a touch counts as it moves across or when it is let go, and one the
 * browser took for a scroll counts for nothing.
 */
function Dial({ dial, onMove }: DialProps) {
  const down = useRef(false)
  const at = (event: PointerEvent<HTMLDivElement>) => {
    const box = event.currentTarget.getBoundingClientRect()
    return Math.min(1, Math.max(0, (event.clientX - box.left) / box.width))
  }
  const key = (event: KeyboardEvent) => {
    if (event.key === 'ArrowRight' || event.key === 'ArrowUp') onMove(Math.min(1, dial.value + DIAL_STEP))
    else if (event.key === 'ArrowLeft' || event.key === 'ArrowDown') onMove(Math.max(0, dial.value - DIAL_STEP))
    else if (event.key === 'Home') onMove(0)
    else if (event.key === 'End') onMove(1)
    else return
    event.preventDefault()
  }
  const percent = Math.round(dial.value * 100)

  return (
    <div
      className="stage-dial"
      role="slider"
      tabIndex={0}
      aria-label={dial.name}
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={percent}
      style={{ '--at': dial.value, '--rest': dial.rest } as CSSProperties}
      onKeyDown={key}
      onDoubleClick={() => onMove(dial.rest)}
      onPointerDown={(event) => {
        if (event.button !== 0) return
        down.current = true
        event.currentTarget.setPointerCapture(event.pointerId)
        if (event.pointerType === 'mouse') onMove(at(event))
      }}
      onPointerMove={(event) => {
        if (down.current) onMove(at(event))
      }}
      onPointerUp={(event) => {
        if (!down.current) return
        down.current = false
        onMove(at(event))
      }}
      onPointerCancel={() => {
        down.current = false
      }}
      // The press was taken away without an end of its own (a menu opened over it): it is over.
      onLostPointerCapture={() => {
        down.current = false
      }}
    >
      <span>{dial.name}</span>
      <span className="stage-dial-value">{percent}</span>
    </div>
  )
}
