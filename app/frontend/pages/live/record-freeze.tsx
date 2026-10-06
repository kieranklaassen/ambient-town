import { useEffect, useRef, type KeyboardEvent as ReactKeyboardEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { RECORD_BAR, RECORD_GAP } from './record-sing'
import { FREEZE_BINS, type FreezeView } from './use-freeze'

/** Freeze, as the page holds it and the panel shows it. */
export interface FreezeTools {
  /** A moment is being held. */
  held: boolean
  /** A press holds until the next press. */
  latch: boolean
  /** Why nothing was held or kept; null when there is nothing to say. */
  note: string | null
  /** A Keep is waiting for a sound to die away, or landing. */
  keeping: boolean
  /** The live input is on: it is listened to beside the keys. */
  inputOn: boolean
  /** What is held, read each frame by the drawing. */
  view: FreezeView
  /** The cell went down, or came up. */
  onPress: (down: boolean) => void
  onLatchChange: (latch: boolean) => void
  onKeep: () => void
  onNoteDismiss: () => void
}

/** How many bands of the held sound are drawn: the lower half, where an instrument and a voice are. */
export const FREEZE_DRAWN_BINS = FREEZE_BINS / 2

/** The held sound as a row of bars on a 100 by 100 field, low on the left: one `d` attribute. */
export function freezePath(levels: Uint8Array): string {
  let d = ''
  const step = 100 / FREEZE_DRAWN_BINS
  for (let index = 0; index < FREEZE_DRAWN_BINS; index += 1) {
    const level = levels[index] ?? 0
    if (level < 2) continue
    const x = ((index + 0.5) * step).toFixed(2)
    d += `M${x} 100V${(100 - (level / 255) * 96).toFixed(1)}`
  }
  return d
}

/**
 * What is held, as it sounds: a bar for each band of it, low on the left. It
 * moves every frame, so it is drawn straight onto the page from what the
 * voice says, and React is not told.
 */
function Held({ view, held }: { view: FreezeView; held: boolean }) {
  const barsRef = useRef<SVGPathElement>(null)
  const viewRef = useRef(view)
  viewRef.current = view

  useEffect(() => {
    if (typeof requestAnimationFrame === 'undefined') return
    const levels = new Uint8Array(FREEZE_BINS)
    let frame = 0
    // After a hold is let go the sound dies away: it is drawn until it has.
    let quiet = 0
    const draw = () => {
      const d = viewRef.current.read(levels) ? freezePath(levels) : ''
      barsRef.current?.setAttribute('d', d)
      quiet = d === '' ? quiet + 1 : 0
      if (held || quiet < 30) frame = requestAnimationFrame(draw)
    }
    draw()
    return () => cancelAnimationFrame(frame)
  }, [held])

  return (
    <svg
      viewBox="0 0 100 100"
      preserveAspectRatio="none"
      className="absolute inset-0 size-full"
      aria-hidden="true"
      fill="none"
      data-testid="freeze-held"
    >
      <path ref={barsRef} stroke="var(--lm-accent)" strokeWidth="2" vectorEffect="non-scaling-stroke" data-testid="freeze-bars" />
    </svg>
  )
}

/**
 * Freeze, in the Record panel: the cell that holds the moment and what it
 * is doing, Latch and Keep under it, what is held drawn below, and a line
 * that says what it listens to.
 */
export default function FreezeBody({ enabled, freeze }: { enabled: boolean; freeze: FreezeTools }) {
  const { held, latch, note, keeping, inputOn, view, onPress, onLatchChange, onKeep, onNoteDismiss } = freeze
  // A key held down repeats: only its first press is a press.
  const key = (down: boolean) => (event: ReactKeyboardEvent<HTMLButtonElement>) => {
    if (event.key !== ' ' && event.key !== 'Enter') return
    event.preventDefault()
    if (down && event.repeat) return
    onPress(down)
  }
  const listens = inputOn ? 'The keys and the live input' : 'The keys'

  return (
    <>
      <div className={RECORD_BAR}>
        <button
          type="button"
          aria-pressed={held}
          disabled={!enabled}
          title={latch ? 'Freeze: a press holds the sound of this moment, the next lets it go' : 'Freeze: hold to keep the sound of this moment sounding'}
          onPointerDown={(event) => {
            if (event.button !== 0) return
            // The hold is the cell's until the pointer comes up, wherever it has drifted to.
            event.currentTarget.setPointerCapture?.(event.pointerId)
            onPress(true)
          }}
          onPointerUp={() => onPress(false)}
          onPointerCancel={() => onPress(false)}
          onKeyDown={key(true)}
          onKeyUp={key(false)}
          onBlur={() => {
            if (!latch && held) onPress(false)
          }}
          className={`al-cell w-[100px] touch-none select-none ${held ? 'al-cell--on' : ''}`}
          data-testid="freeze-hold"
          {...infoProps(
            'Freeze',
            !enabled
              ? 'Waits for the audio engine: until it runs there is nothing sounding to hold.'
              : infoText(
                  held
                    ? 'A moment is held: its sound goes on, still, with no end.'
                    : 'Holds the sound of the moment it is pressed in: play or sing, press, and that instant goes on sounding, still, with no end.',
                  latch
                    ? 'Latch is on: a press holds, the next press lets go.'
                    : 'It holds for as long as the cell is held down, by the pointer or by Space or Enter with the cell in focus.',
                  'Pressed in silence, it waits and holds the next sound that comes.',
                ),
          )}
        >
          {held ? 'Holding' : 'Freeze'}
        </button>
        <span
          className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-muted"
          data-testid="freeze-status"
          {...infoProps(
            'Freeze, now',
            held
              ? 'The sound of one moment is held. It is not a loop: every overtone of that instant is kept sounding as it was.'
              : 'Nothing is held. What was let go dies away in about a second.',
          )}
        >
          {held ? (latch ? 'Held, press to let go' : 'Held while pressed') : latch ? 'Press to hold' : 'Hold to freeze'}
        </span>
      </div>
      <div className={RECORD_BAR}>
        <button
          type="button"
          aria-pressed={latch}
          title="Latch: a press holds the moment until the next press"
          onClick={() => onLatchChange(!latch)}
          className={`al-cell w-[60px] ${latch ? 'al-cell--on' : ''}`}
          data-testid="freeze-latch"
          {...infoProps(
            'Latch',
            latch
              ? 'On: a press on Freeze holds the moment and leaves the hands free; the next press lets it go. Off lets go of what is held.'
              : 'Off: a moment is held only while Freeze is held down. On, a press holds it until the next press, so you can play over it.',
          )}
        >
          Latch
        </button>
        <span className={RECORD_GAP} />
        <button
          type="button"
          disabled={!enabled || keeping}
          title="Keep the last moment held, as a take with its stroke"
          onClick={onKeep}
          className="al-cell min-w-0 flex-1 border-r-0"
          data-testid="freeze-keep"
          {...infoProps(
            'Keep the moment',
            infoText(
              'Lays the last moment held on the field: a take of the still sound, from where the hold began to where it died away, at most one pass of the loop long. One undo step.',
              'A moment that is still held is let go first.',
            ),
          )}
        >
          {keeping ? 'Keeping' : 'Keep'}
        </button>
      </div>
      <div
        className="relative min-h-0 flex-1 overflow-hidden bg-al-sunken"
        data-testid="freeze-display"
        {...infoProps(
          'What is held',
          'The held sound as it is now: a bar for each band of it, low on the left, taller where it is louder. A still sound stands still here.',
        )}
      >
        <Held view={view} held={held} />
        {note && (
          <div className="absolute inset-0 flex flex-col bg-al-panel" aria-live="polite" data-testid="freeze-note">
            <p className="min-h-0 flex-1 overflow-y-auto px-1.5 py-0.5 text-[10px] leading-4 text-al-danger">{note}</p>
            <button
              type="button"
              onClick={onNoteDismiss}
              className="al-cell h-5 shrink-0 border-r-0 border-t border-al-border"
              data-testid="freeze-note-close"
              {...infoProps('Close', 'Shuts this note. The next press on Freeze or Keep tries again.')}
            >
              Close
            </button>
          </div>
        )}
      </div>
      <p
        className="flex h-5 shrink-0 items-center gap-1.5 border-t border-al-border px-1.5 text-[10px] text-al-muted"
        data-testid="freeze-listens"
        {...infoProps(
          'What it holds',
          inputOn
            ? 'Freeze listens to the keys as they are heard, after their effects, and to the live input as it comes in. The held sound goes straight to the master.'
            : 'Freeze listens to the keys as they are heard, after their effects. With the live input on it listens to that too; it never opens the microphone itself.',
        )}
      >
        <span className="shrink-0 text-al-dim">Holds</span>
        <span className="min-w-0 truncate">{listens}</span>
      </p>
    </>
  )
}
