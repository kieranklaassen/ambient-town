import { useEffect, useRef, useSyncExternalStore } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import RecordNote from './record-mode-note'
import { HIT_BANDS } from '@/audio/sing-hits'
import type { SingListener, SingMode } from '@/audio/sing-listener'
import { keyLine } from './info-keys'
import { secondsShort } from './time-text'
import type { SingView } from './use-sing'

/** Sing, as the page holds it and the panel shows it. */
export interface SingTools {
  /** Sing is listening to the live input. */
  on: boolean
  /** The live input is being opened for it. */
  busy: boolean
  /** A second input device is playing in: Sing listens to that one alone. */
  second?: boolean
  mode: SingMode
  snap: boolean
  /** Voice: Keep keeps the voice itself too. */
  voice: boolean
  /** Why Sing was not switched on, or why Keep kept nothing; null when there is nothing to say. */
  note: string | null
  /** A Keep is waiting for a sound to die away, or landing. */
  keeping: boolean
  /** The piece's key, as it is said: "C major". */
  keyName: string
  /** The step a hit is moved to with the snap on, in seconds. */
  gridSec: number
  /** What was heard, read each frame by the drawing. */
  view: SingView
  onChange: (on: boolean) => void
  onModeChange: (mode: SingMode) => void
  onSnapChange: (snap: boolean) => void
  onVoiceChange: (voice: boolean) => void
  onKeep: () => void
  onNoteDismiss: () => void
}

interface SingBodyProps {
  /** Audio has started. */
  enabled: boolean
  /** What Voice plays: the instrument under the keys, by name. */
  instrument: string
  sing: SingTools
}

/** A row of a mode's cells, and the gap between two groups of them. */
export const RECORD_BAR = 'al-bar flex h-5 shrink-0 items-stretch border-b border-al-border'
export const RECORD_GAP = 'w-2.5 shrink-0 border-r border-al-border bg-al-sunken'
const BAR = RECORD_BAR
const GAP = RECORD_GAP

/** How much of what was heard the drawing shows, in seconds. */
export const SING_DRAWN_SEC = 6
/** The notes the drawing spans when nothing has been sung, and how far past the lowest and highest it reaches. */
const DRAWN_LOW = 55
const DRAWN_HIGH = 72
const DRAWN_MARGIN = 2

/** The drawing's three paths, as `d` attributes on a 100 by 100 field: the pitch as it went, the notes it settled into, the hits. */
export function singPaths(
  listener: SingListener,
  nowFrame: number,
  sampleRate: number,
): { line: string; notes: string; hits: string } {
  const span = SING_DRAWN_SEC * sampleRate
  const from = nowFrame - span
  const x = (frame: number) => (Math.max(0, Math.min(1, (frame - from) / span)) * 100).toFixed(2)
  if (listener.mode === 'hits') {
    // Three lanes: the hiss on top, the knock between, the thump underneath.
    const lane = 100 / HIT_BANDS.length
    let hits = ''
    for (const hit of listener.hits) {
      if (hit.frame < from) continue
      const top = (HIT_BANDS.length - 1 - HIT_BANDS.indexOf(hit.band)) * lane
      hits += `M${x(hit.frame)} ${(top + lane * 0.2).toFixed(1)}V${(top + lane * 0.8).toFixed(1)}`
    }
    return { line: '', notes: '', hits }
  }
  let low = Infinity
  let high = -Infinity
  for (const note of listener.notes) {
    if ((note.toFrame ?? nowFrame) < from) continue
    low = Math.min(low, note.pitch)
    high = Math.max(high, note.pitch)
  }
  for (const point of listener.track) {
    if (point.frame < from || Number.isNaN(point.midi)) continue
    low = Math.min(low, point.midi)
    high = Math.max(high, point.midi)
  }
  if (low > high) {
    low = DRAWN_LOW
    high = DRAWN_HIGH
  }
  low -= DRAWN_MARGIN
  high += DRAWN_MARGIN
  const y = (midi: number) => (100 - ((midi - low) / (high - low)) * 100).toFixed(1)
  let line = ''
  let pen = false
  for (const point of listener.track) {
    if (point.frame < from || Number.isNaN(point.midi)) {
      pen = false
      continue
    }
    line += `${pen ? 'L' : 'M'}${x(point.frame)} ${y(point.midi)}`
    pen = true
  }
  let notes = ''
  for (const note of listener.notes) {
    const to = note.toFrame ?? nowFrame
    if (to < from) continue
    notes += `M${x(note.fromFrame)} ${y(note.pitch)}H${x(to)}`
  }
  return { line, notes, hits: '' }
}

/**
 * What Sing hears, drawn as it is heard: in Voice the pitch as a thin line
 * and over it the notes it settled into; in Hits a tick for each hit, in one
 * of three lanes. It moves every frame, so it is drawn straight onto the
 * page from what the listener holds, and React is not told.
 */
function Heard({ view, on }: { view: SingView; on: boolean }) {
  const lineRef = useRef<SVGPathElement>(null)
  const notesRef = useRef<SVGPathElement>(null)
  const hitsRef = useRef<SVGPathElement>(null)
  const viewRef = useRef(view)
  viewRef.current = view

  useEffect(() => {
    const paths = [lineRef.current, notesRef.current, hitsRef.current]
    const put = (line: string, notes: string, hits: string) => {
      ;[line, notes, hits].forEach((d, index) => paths[index]?.setAttribute('d', d))
    }
    if (!on || typeof requestAnimationFrame === 'undefined') {
      put('', '', '')
      return
    }
    let frame = 0
    const draw = () => {
      const now = viewRef.current.read()
      if (now) {
        const { line, notes, hits } = singPaths(now.listener, now.nowFrame, now.sampleRate)
        put(line, notes, hits)
      }
      frame = requestAnimationFrame(draw)
    }
    draw()
    return () => cancelAnimationFrame(frame)
  }, [on])

  return (
    <svg
      viewBox="0 0 100 100"
      preserveAspectRatio="none"
      className="absolute inset-0 size-full"
      aria-hidden="true"
      fill="none"
      data-testid="sing-heard"
    >
      <path ref={lineRef} stroke="var(--lm-muted)" strokeWidth="1" vectorEffect="non-scaling-stroke" data-testid="sing-line" />
      <path ref={notesRef} stroke="var(--lm-accent)" strokeWidth="3" vectorEffect="non-scaling-stroke" data-testid="sing-notes" />
      <path ref={hitsRef} stroke="var(--lm-accent)" strokeWidth="2" vectorEffect="non-scaling-stroke" data-testid="sing-hits" />
    </svg>
  )
}

const FINGER_QUERY = '(pointer: coarse)'
function watchFinger(changed: () => void): () => void {
  if (typeof window === 'undefined' || !window.matchMedia) return () => {}
  const query = window.matchMedia(FINGER_QUERY)
  query.addEventListener?.('change', changed)
  return () => query.removeEventListener?.('change', changed)
}
const isFinger = () => (typeof window !== 'undefined' && window.matchMedia ? window.matchMedia(FINGER_QUERY).matches : false)

/**
 * Sing, in the Record panel: a row for the switch and what it listens for
 * now, a row for what it is set to, what it hears drawn under them, and a
 * line that says what it plays.
 */
export default function SingBody({ enabled, instrument, sing }: SingBodyProps) {
  const {
    on,
    busy,
    second = false,
    mode,
    snap,
    voice,
    note,
    keeping,
    keyName,
    gridSec,
    view,
    onChange,
    onModeChange,
    onSnapChange,
    onVoiceChange,
    onKeep,
    onNoteDismiss,
  } = sing
  const hits = mode === 'hits'
  // Under a finger the switch and Keep, the two cells pressed while singing, share a row two cells tall; what Sing is set to stays a row of the module under it.
  const finger = useSyncExternalStore(watchFinger, isFinger, () => false)
  const plays = hits
    ? `Slices of your voice, ${snap ? `on the grid (${secondsShort(gridSec)})` : 'where they fell'}`
    : `${instrument}, ${snap ? `in ${keyName}` : 'any key'}`

  const keepCell = (
    <button
      type="button"
      disabled={!enabled || keeping}
      title={hits ? 'Keep the hits as slices of your voice' : 'Keep the sung notes as the instrument played them'}
      onClick={onKeep}
      className={finger ? 'al-cell w-[60px] border-l border-r-0' : 'al-cell min-w-[40px] flex-1 border-r-0'}
      data-testid="sing-keep"
      {...infoProps(
        'Keep what was sung',
        infoText(
          hits
            ? 'Lays what was just sung on the field: each phrase of the last pass of the loop as a take of slices, one for each hit, where it was made. One undo step.'
            : 'Lays what was just sung on the field: each phrase of the last pass of the loop as a take of what the instrument played, where it was sung. One undo step.',
          'Keep in the top bar keeps everything played instead, the voice as it came in.',
          keyLine('transport.keep'),
        ),
      )}
    >
      {keeping ? 'Keeping' : 'Keep'}
    </button>
  )

  return (
    <>
        <div className={finger ? `${BAR} h-10!` : BAR}>
          <button
            type="button"
            aria-pressed={on}
            disabled={!enabled || busy}
            title="Sing it in: listen to the live input for a sung line or for mouth percussion"
            onClick={() => onChange(!on)}
            className={`al-cell w-[60px] ${on ? 'al-cell--on' : ''}`}
            data-testid="sing-on"
            {...infoProps(
              'Sing',
              !enabled
                ? 'Waits for the audio engine: until it runs there is no input to listen to.'
                : infoText(
                    on
                      ? 'On: the live input is listened to, and what is sung into it is drawn below. A press stops the listening and lets go of a note that sounds; the input stays on.'
                      : 'Listens to the live input for what you sing into it. It opens the input if it is off, as Record does, and the first time the browser asks for the microphone. With speakers the instrument is heard by the microphone too: headphones keep it out. On a phone or a tablet the microphone is asked for with echo cancelling, which takes most of the speaker out of it.',
                    second
                      ? 'A second input device is playing in, so Sing listens to that one alone, as it comes in: the voice’s microphone, and not the instrument on the first.'
                      : 'With a second input device on (2nd, on the Live input panel), Sing listens to that one alone.',
                  ),
            )}
          >
            Sing
          </button>
          <span
            className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-muted"
            data-testid="sing-status"
            {...infoProps(
              'Sing, now',
              on
                ? hits
                  ? 'Listening for mouth sounds: a thump, a knock, a hiss. Each one found is a tick below.'
                  : 'Listening for one voice: a hum, a sung line, a whistle. Two notes at once have no single pitch and are not heard.'
                : 'Sing is off: nothing is listened to.',
            )}
          >
            {busy
              ? 'Opening the input'
              : on
                ? second
                  ? hits
                    ? 'Boom, ka, tss · 2nd input'
                    : 'Sing into the 2nd input'
                  : hits
                    ? 'Boom, ka, tss'
                    : 'Hum, sing or whistle'
                : 'Off'}
          </span>
          {finger && keepCell}
        </div>
        <div className={BAR}>
          <button
            type="button"
            aria-pressed={!hits}
            title="Voice: what you sing becomes notes on the instrument"
            onClick={() => onModeChange('voice')}
            className={`al-cell ${finger ? 'min-w-0 flex-1' : 'w-[50px] shrink'} ${hits ? '' : 'al-cell--on'}`}
            data-testid="sing-voice"
            {...infoProps(
              'Voice',
              'What you hum, sing or whistle becomes notes: the pitch is followed as a thin line, and where it settles a note plays the instrument under the keys. A slide between two notes is nobody\'s note, and vibrato is sung through.',
            )}
          >
            Voice
          </button>
          <button
            type="button"
            aria-pressed={hits}
            title="Hits: mouth sounds become percussion cut from your own voice"
            onClick={() => onModeChange('hits')}
            className={`al-cell ${finger ? 'min-w-0 flex-1' : 'w-[50px] shrink'} ${hits ? 'al-cell--on' : ''}`}
            data-testid="sing-hits-mode"
            {...infoProps(
              'Hits',
              'Mouth sounds become percussion: each hit is found and sorted by its sound into low, middle and high. Kept, each is a short slice of your own voice at that moment, cut hard, with silence between: a thump rings longest, a hiss is a tick.',
            )}
          >
            Hits
          </button>
          <span className={GAP} />
          <button
            type="button"
            aria-pressed={snap}
            title={hits ? 'Snap: move each hit onto the grid' : 'Snap: take each note to the piece\'s key'}
            onClick={() => onSnapChange(!snap)}
            className={`al-cell ${finger ? 'min-w-0 flex-1' : 'w-[50px] shrink'} ${snap ? 'al-cell--on' : ''}`}
            data-testid="sing-snap"
            {...infoProps(
              'Snap',
              hits
                ? snap
                  ? `On: each kept hit is moved to the nearest step of the grid, ${secondsShort(gridSec)} apart at this tempo. Off, hits stay where they fell.`
                  : `Off: kept hits stay where they fell. On, each is moved to the nearest step of the grid, ${secondsShort(gridSec)} apart at this tempo.`
                : snap
                  ? `On: each note is taken to the nearest note of the piece's key, ${keyName}, set in the Play block of the Keys. Off, it is the nearest key of the keyboard.`
                  : `Off: each note is the nearest key of the keyboard. On, it is taken to the nearest note of the piece's key, ${keyName}.`,
            )}
          >
            Snap
          </button>
          <button
            type="button"
            aria-pressed={!hits && voice}
            disabled={hits}
            title="Keep the voice itself too, as a take beside the notes"
            onClick={() => onVoiceChange(!voice)}
            className={`al-cell ${finger ? 'min-w-0 flex-1' : 'w-[60px] shrink'} ${!hits && voice ? 'al-cell--on' : ''}`}
            data-testid="sing-keep-voice"
            {...infoProps(
              '+ Voice',
              hits
                ? 'For Voice only: in Hits what is kept is made of the voice already.'
                : voice
                  ? 'On: Keep here keeps the voice itself too, as a take of the input beside the notes, in the same step. Off, only what the instrument played is kept.'
                  : 'Off: Keep here keeps what the instrument played. On, the voice itself is kept too, as a take of the input beside it.',
            )}
          >
            + Voice
          </button>
          {!finger && <span className={GAP} />}
          {!finger && keepCell}
        </div>
        <div
          className="relative min-h-0 flex-1 overflow-hidden bg-al-sunken"
          data-testid="sing-display"
          {...infoProps(
            'What Sing hears',
            hits
              ? 'The last few seconds, newest at the right: a tick for each hit, in three lanes. Hisses on top, knocks in the middle, thumps underneath.'
              : 'The last few seconds, newest at the right: the thin line is the pitch as it went, higher notes higher, and the bars over it are the notes it settled into.',
          )}
        >
          <Heard view={view} on={on} />
        </div>
        <p
          className="flex h-5 shrink-0 items-center gap-1.5 border-t border-al-border px-1.5 text-[10px] text-al-muted"
          data-testid="sing-plays"
          {...infoProps(
            'What it plays',
            hits
              ? 'Hits play slices of your own voice: what is kept is cut from what came in, with no instrument in it.'
              : 'Voice plays the instrument that is loaded under the keys, through its effects. Another instrument, picked in the chain of the Keys, is played from the next note on.',
          )}
        >
          <span className="shrink-0 text-al-dim">Plays</span>
          <span className="min-w-0 truncate">{plays}</span>
        </p>
      <RecordNote note={note} testId="sing-note" closes="Shuts this note and shows the controls it stands over again. The next press on Sing or Keep tries again." onDismiss={onNoteDismiss} />
    </>
  )
}
