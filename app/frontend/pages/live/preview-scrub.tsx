import { useEffect, useRef, useState, type CSSProperties, type KeyboardEvent, type PointerEvent } from 'react'

import type { WaveformPeaks } from '@kieranklaassen/live-mix'
import { infoProps, infoText, Waveform } from '@kieranklaassen/live-mix/react'

import { PlayCell } from './browser-list'

// The preview position: where the play stands in the sound being heard, and a
// way to put it anywhere in that sound. A long sound is then heard part by
// part and not only from its start. It stands over the preview volume, at the
// foot of the browser's pane, under the samples.

/** How often a drag along the bar moves the play, in milliseconds: often enough to follow the hand, seldom enough that each place is heard. */
export const SCRUB_JUMP_EVERY_MS = 90
/** How far Left and Right move the play, in seconds, and how far with Shift. */
export const SCRUB_KEY_STEP_SEC = 5
export const SCRUB_KEY_FINE_SEC = 1

/** The sound the bar is of. */
export interface PreviewScrubSound {
  id: number
  name: string
  /** How long it is, in seconds; null until it has been read. */
  durationSec: number | null
  /** Its waveform; null until it has been read. */
  peaks: WaveformPeaks | null
}

/** The preview position as the browser's pane is given it. Left out, the pane has none. */
export interface PreviewScrubProps {
  /** The sound that is heard, else the brush; null with neither. */
  sound: PreviewScrubSound | null
  /** It sounds now. */
  playing: boolean
  /** It was asked for and is being read before it sounds. */
  reading: boolean
  /** Sound is on, so a row can be played. */
  enabled: boolean
  /** How far into the sound the play is, in seconds, asked each frame while it sounds; null where that is not known. */
  position: () => number | null
  /** Plays the sound from that many seconds into it, in place of whatever is being auditioned. */
  onPlay: (fromSec: number) => void
  onStop: () => void
  /** The colour the wave is painted in, as CSS: the one the sound has on the field, else its kind's. Left out, the quiet ink. */
  hue?: string
  /** Why the play cannot be moved here, when it cannot: said in the info view in its place. */
  held?: string | null
}

/** How far into a sound the play is, as minutes and seconds: the second it is in, not the nearest. */
export function positionText(sec: number): string {
  const whole = Math.max(0, Math.floor(sec))
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, '0')}`
}

const INFO = 'Where the play stands in the sound being heard, over its waveform. Click or drag to put it anywhere: the sound goes on from there, and starts if it was silent. Left and Right move it 5 seconds, with Shift 1, and Home is its start.'

interface Drag {
  pointerId: number
  /** Where the pointer is, in seconds into the sound. */
  sec: number
  /** Where the play was last put, and when. */
  jumpedSec: number
  jumpedAt: number
  timer: ReturnType<typeof setTimeout> | null
}

/**
 * A row of the pane's foot: a play cell, the sound's waveform painted as a
 * stroke of it would be, with the play drawn on it, and how far in the play is:
 * silent, how long the sound is. A press on the waveform puts the play there
 * and a drag carries it along, the sound following at each step.
 * The line and the tint move every frame, so they are drawn here and not by
 * React; the seconds change once a second, and are this leaf's own state.
 */
export default function PreviewScrub({ sound, playing, reading, enabled, position, onPlay, onStop, hue, held = null }: PreviewScrubProps) {
  const track = useRef<HTMLButtonElement>(null)
  const played = useRef<HTMLSpanElement>(null)
  const head = useRef<HTMLSpanElement>(null)
  const drag = useRef<Drag | null>(null)
  // A drag is on: the play is drawn under the pointer until the hand lets go.
  const [dragging, setDragging] = useState(false)
  // The second the play is in: what the row says, and the slider's value.
  const [whole, setWhole] = useState(0)
  const durationSec = sound?.durationSec ?? null
  const usable = enabled && held === null && sound !== null && durationSec !== null && durationSec > 0
  const now = useRef({ position, onPlay, durationSec })
  now.current = { position, onPlay, durationSec }

  function draw(sec: number | null) {
    const length = now.current.durationSec
    const at = sec !== null && length ? Math.min(Math.max(sec, 0), length) : 0
    const part = length ? at / length : 0
    if (played.current) played.current.style.transform = `scaleX(${part})`
    if (head.current) head.current.style.transform = `translateX(${part * 100}%)`
    setWhole(Math.floor(at))
  }

  // While it sounds the play is read each frame; a drag draws it under the pointer, ahead of the sound.
  useEffect(() => {
    if (!playing) {
      // Asked for and still being read, the play stays where it was put; silent, it is back at the start.
      if (!reading && !dragging) draw(0)
      return
    }
    let frame = requestAnimationFrame(function follow() {
      if (!drag.current) draw(now.current.position())
      frame = requestAnimationFrame(follow)
    })
    return () => cancelAnimationFrame(frame)
    // `draw` reads what it needs through refs.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [playing, reading, dragging, sound?.id])

  useEffect(
    () => () => {
      if (drag.current?.timer != null) clearTimeout(drag.current.timer)
    },
    [],
  )

  function secAt(clientX: number): number {
    const box = track.current?.getBoundingClientRect()
    const part = box && box.width > 0 ? (clientX - box.left) / box.width : 0
    return Math.min(Math.max(part, 0), 1) * (now.current.durationSec ?? 0)
  }

  function jump(carried: Drag) {
    carried.jumpedSec = carried.sec
    carried.jumpedAt = performance.now()
    now.current.onPlay(carried.sec)
  }

  function onPointerDown(event: PointerEvent<HTMLButtonElement>) {
    if (!usable || event.button !== 0) return
    event.currentTarget.setPointerCapture?.(event.pointerId)
    const sec = secAt(event.clientX)
    const carried: Drag = { pointerId: event.pointerId, sec, jumpedSec: sec, jumpedAt: 0, timer: null }
    drag.current = carried
    setDragging(true)
    draw(sec)
    jump(carried)
  }

  function onPointerMove(event: PointerEvent<HTMLButtonElement>) {
    const carried = drag.current
    if (!carried || carried.pointerId !== event.pointerId) return
    const sec = secAt(event.clientX)
    if (sec === carried.sec) return
    carried.sec = sec
    draw(sec)
    if (carried.timer !== null) return
    const wait = SCRUB_JUMP_EVERY_MS - (performance.now() - carried.jumpedAt)
    if (wait <= 0) return jump(carried)
    carried.timer = setTimeout(() => {
      carried.timer = null
      if (drag.current === carried) jump(carried)
    }, wait)
  }

  function onPointerEnd(event: PointerEvent<HTMLButtonElement>, letGo: boolean) {
    const carried = drag.current
    if (!carried || carried.pointerId !== event.pointerId) return
    if (carried.timer !== null) clearTimeout(carried.timer)
    drag.current = null
    setDragging(false)
    // Where the hand let go is where the sound goes on from.
    if (letGo && carried.sec !== carried.jumpedSec) jump(carried)
  }

  function onKeyDown(event: KeyboardEvent<HTMLButtonElement>) {
    if (!usable || durationSec === null || event.metaKey || event.ctrlKey || event.altKey) return
    const step = event.shiftKey ? SCRUB_KEY_FINE_SEC : SCRUB_KEY_STEP_SEC
    const at = playing ? (position() ?? 0) : 0
    const to =
      event.key === 'ArrowRight' || event.key === 'ArrowUp'
        ? Math.min(at + step, durationSec)
        : event.key === 'ArrowLeft' || event.key === 'ArrowDown'
          ? Math.max(at - step, 0)
          : event.key === 'Home'
            ? 0
            : null
    if (to === null) return
    // The keys are the bar's while it has the focus: Home does not also send the piece to its start.
    event.preventDefault()
    event.stopPropagation()
    draw(to)
    onPlay(to)
  }

  const why =
    held ??
    (!sound
      ? 'No sound is picked. Pick a row above, or play one, and its waveform is here to play from anywhere in it.'
      : !enabled
        ? 'Waits for sound: it turns on with your first click on the page.'
        : durationSec === null || durationSec <= 0
          ? 'This sound has not been read yet, so how long it is is not known. Its play cell reads it.'
          : null)
  // To the nearest second, as its row says it.
  const length = durationSec !== null && durationSec > 0 ? positionText(Math.round(durationSec)) : null
  const name = sound?.name ?? 'the picked sound'
  const sounding = playing || reading

  return (
    <div
      className="al-preview-scrub"
      style={hue ? ({ '--al-hue': hue } as CSSProperties) : undefined}
      role="group"
      aria-label="Preview position"
      data-testid="preview-scrub"
      data-state={reading ? 'reading' : playing ? 'playing' : 'idle'}
      // With no sound to be of, the row is not shown: the list has its room.
      data-empty={sound ? undefined : ''}
      {...infoProps('Preview position', why ?? infoText(INFO, length && `${name} is ${length} long.`))}
    >
      <PlayCell
        playing={playing}
        rendering={reading}
        disabled={!enabled || held !== null || !sound}
        onClick={() => (sounding ? onStop() : onPlay(0))}
        label={sounding ? `Stop ${name}` : `Play ${name}`}
        testId="preview-scrub-play"
        info={
          why && (held !== null || !sound || !enabled)
            ? why
            : reading
              ? 'The sound is being read and plays as soon as it is there. A press calls it off.'
              : playing
                ? 'Stops this sound. The field plays on as it was.'
                : `Plays ${name} from its start: the sound the bar beside it is of. Anything else being auditioned stops.`
        }
      />
      <button
        type="button"
        role="slider"
        ref={track}
        disabled={!usable}
        aria-label="Preview position"
        aria-orientation="horizontal"
        aria-valuemin={0}
        aria-valuemax={durationSec !== null ? Math.floor(durationSec) : 0}
        aria-valuenow={whole}
        aria-valuetext={length ? `${positionText(whole)} of ${length}` : positionText(whole)}
        aria-disabled={!usable || undefined}
        className="al-preview-scrub__track"
        onPointerDown={onPointerDown}
        onPointerMove={onPointerMove}
        onPointerUp={(event) => onPointerEnd(event, true)}
        onPointerCancel={(event) => onPointerEnd(event, false)}
        onKeyDown={onKeyDown}
        data-testid="preview-scrub-track"
        {...infoProps('Preview position', why ?? infoText(INFO, length && `${name} is ${length} long.`))}
      >
        {sound?.peaks && <Waveform peaks={sound.peaks} className="al-preview-scrub__wave" fill="currentColor" data-testid="preview-scrub-wave" />}
        <span ref={played} aria-hidden="true" className="al-preview-scrub__played" />
        <span ref={head} aria-hidden="true" className="al-preview-scrub__head" data-testid="preview-scrub-head" />
      </button>
      <output
        className="al-preview-scrub__at"
        data-testid="preview-scrub-at"
        {...infoProps('Preview position', infoText('How long the sound is, in minutes and seconds; while it plays, how far into it the play is.', length && `${name} is ${length} long.`, held))}
      >
        {sounding || dragging ? positionText(whole) : length}
      </output>
    </div>
  )
}
