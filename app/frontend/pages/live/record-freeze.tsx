import { useEffect, useRef, type KeyboardEvent as ReactKeyboardEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { Hint, Says, Tick, Well } from '@/kit'

import { FREEZE_HOLD_ACTION, MAP_TARGET } from './map-targets'
import RecordNote from './record-mode-note'
import { KeepAction, WAY_ICONS, type WayState } from './record-way'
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
  /** The pad went down, or came up. */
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

/** What Freeze is doing now: at the head of its controls, and on its row in the list. */
export function freezeState(freeze: FreezeTools): WayState {
  return {
    text: freeze.held ? 'Holding' : 'Nothing held',
    lit: freeze.held,
    title: 'Freeze, now',
    info: freeze.held
      ? 'The sound of one moment is held. It is not a loop: every overtone of that instant is kept sounding as it was.'
      : 'Nothing is held. What was let go dies away in about a second.',
  }
}

/**
 * Freeze, in the Record panel: what it does in a sentence, the pad that
 * holds the moment with what is held drawn in it, Latch and Keep under it,
 * and a line that says what it listens to.
 */
export default function FreezeBody({ enabled, freeze }: { enabled: boolean; freeze: FreezeTools }) {
  const { held, latch, note, keeping, inputOn, view, onPress, onLatchChange, onKeep, onNoteDismiss } = freeze
  // Whether the pad's own pointer or key is down on it: what the focus going lets go of.
  const own = useRef(false)
  const press = (down: boolean) => {
    own.current = down
    onPress(down)
  }
  // A key held down repeats: only its first press is a press.
  const key = (down: boolean) => (event: ReactKeyboardEvent<HTMLButtonElement>) => {
    if (event.key !== ' ' && event.key !== 'Enter') return
    event.preventDefault()
    if (down && event.repeat) return
    press(down)
  }
  const listens = inputOn ? 'The keys and the live input' : 'The keys'

  return (
    <div className="al-way">
      <Says>Press and hold while the keys or the live input sound. The sound of that instant stays, every overtone of it, until you let go.</Says>
      <Well
        className="al-way__well al-way__pad"
        data-held={held ? '' : undefined}
        data-testid="freeze-display"
        {...infoProps(
          'What is held',
          'The held sound as it is now: a bar for each band of it, low on the left, taller where it is louder. A still sound stands still here.',
        )}
      >
        <Held view={view} held={held} />
        <button
          type="button"
          aria-pressed={held}
          disabled={!enabled}
          title={latch ? 'Freeze: a press holds the sound of this moment, the next lets it go' : 'Freeze: hold to keep the sound of this moment sounding'}
          onPointerDown={(event) => {
            if (event.button !== 0) return
            // The hold is the pad's until the pointer comes up, wherever it has drifted to.
            event.currentTarget.setPointerCapture?.(event.pointerId)
            press(true)
          }}
          onPointerUp={() => press(false)}
          onPointerCancel={() => press(false)}
          onKeyDown={key(true)}
          onKeyUp={key(false)}
          onBlur={() => {
            // A key that is down as the focus goes never comes up here. A hold under a pedal is not the pad's to let go.
            if (own.current && !latch && held) press(false)
          }}
          className="al-way__hold touch-none select-none"
          data-testid="freeze-hold"
          // To a key, a pad or a pedal it is a pad that is held, wherever the page is: not a click on it.
          {...{ [MAP_TARGET]: FREEZE_HOLD_ACTION }}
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
                    : 'It holds for as long as the pad is held down, by the pointer or by Space or Enter with the pad in focus.',
                  'Pressed in silence, it waits and holds the next sound that comes.',
                  'The whole pad is the button, and what is held is drawn in it as bars, low on the left.',
                  'A sustain pedal, a pad of a controller or a key given to it in MIDI Map or Key Map holds it the same way, under the foot, whatever the page shows.',
                ),
          )}
        >
          <span className="al-way__hold-name">
            {WAY_ICONS.hold}
            {held ? 'Holding' : latch ? 'Press to freeze' : 'Hold to freeze'}
          </span>
          <span className="al-way__hold-says" data-testid="freeze-status">
            {held ? (latch ? 'Held, press to let go' : 'Held while pressed') : 'The whole pad is the button. What is held shows as bars, low on the left.'}
          </span>
        </button>
      </Well>
      <div className="al-way__acts">
        <Tick
          on={latch}
          onChange={onLatchChange}
          title="Latch: a press holds the moment until the next press"
          data-testid="freeze-latch"
          {...infoProps(
            'Latch',
            latch
              ? 'On: a press on Freeze holds the moment and leaves the hands free; the next press lets it go. Off lets go of what is held.'
              : 'Off: a moment is held only while Freeze is held down. On, a press holds it until the next press, so you can play over it.',
          )}
        >
          Latch
        </Tick>
        <Hint className="al-way__hint">{latch ? 'One press holds, the next lets go' : 'Held only while the pad is pressed'}</Hint>
        <KeepAction
          keeping={keeping}
          more="the moment"
          disabled={!enabled || keeping}
          title="Keep the last moment held, as a take with its stroke"
          onClick={onKeep}
          data-testid="freeze-keep"
          {...infoProps(
            'Keep the moment',
            infoText(
              'Lays the last moment held on the field: a take of the still sound, from where the hold began to where it died away, at most one pass of the loop long. One undo step.',
              'A moment that is still held is let go first.',
            ),
          )}
        />
      </div>
      <p
        className="al-way__foot"
        data-testid="freeze-listens"
        {...infoProps(
          'What it holds',
          inputOn
            ? 'Freeze listens to the keys as they are heard, after their effects, and to the live input as it comes in. The held sound goes straight to the master.'
            : 'Freeze listens to the keys as they are heard, after their effects. With the live input on it listens to that too; it never opens the microphone itself.',
        )}
      >
        <span className="al-way__foot-name">Holds</span>
        <span className="min-w-0 truncate">{listens}</span>
      </p>
      <RecordNote note={note} testId="freeze-note" closes="Shuts this note and shows the controls it stands over again. The next press on Freeze or Keep tries again." onDismiss={onNoteDismiss} />
    </div>
  )
}
