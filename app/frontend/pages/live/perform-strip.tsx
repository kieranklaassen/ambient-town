import {
  useEffect,
  useRef,
  useState,
  useSyncExternalStore,
  type PointerEvent as ReactPointerEvent,
  type ReactNode,
} from 'react'

import type { PerformScene } from '@kieranklaassen/live-mix'
import { SoundIcon, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { GENERATED_KIND_LABELS } from '@/audio/generated-sounds'

import { HAND_KINDS, type HandSound } from './focus-hand'
import { bringIntoSight } from './in-sight'
import { keyLine, keysLine } from './info-keys'
import { shortcutLabel } from './keymap'
import {
  PERFORM_PLACES,
  PERFORM_RESET_ACTION,
  PERFORM_SCENE_ACTION,
  performDialMacro,
} from './map-targets'
import { PERFORM_DIALS, type PerformDialId, type PerformRig } from './perform'
import {
  followWords,
  lineWords,
  morphOf,
  morphWords,
  resetHasWork,
  sceneDots,
  standingLine,
  type DeckSound,
} from './perform-view'
import { useValue } from './value-store'

// Focus mode's bar while the piece is performed: where the hand was, the
// scenes; where Deal and the tools were, the hand's five sounds as cues,
// the dials, Reset and the way out. The field over it is played: a press on
// a stroke brings its sound in or takes it out.
//
// It is the same bar as the hand (`focus-strip.tsx`): the same rows, two
// cells of the module tall, the same grounds and gaps.

/** Which of its bars focus mode shows under the field: `play` is the glass (`glass/play-strip.tsx`). */
export type FocusBar = 'hand' | 'perform' | 'play'
/** Kept between visits: `on` is the perform bar. */
export const FOCUS_PERFORM_STORAGE_KEY = 'ambient-live.focus-perform'

interface PerformStripProps {
  rig: PerformRig
  /** The painted sounds, then the keys: a scene's dots. */
  sounds: readonly DeckSound[]
  /** The hand: its sounds are the cues here, played once on the next beat. */
  hand: readonly (HandSound | null)[]
  playing: boolean
  /** Freeze holds a moment now: the bar has no places to say it, so the line over it does. */
  holding?: boolean
  onPlay: () => void
  /** Go to a scene: the page starts the piece first if it stands still. */
  onGo: (scene: string) => void
  /** Plays a sound of the hand once. */
  onFire: (sound: HandSound) => void
  /** Keeps what is sounding as a new scene. */
  onCapture: () => void
  onLeave: () => void
  /** What the top bar would say: it has no top bar to say it in. */
  notes?: ReactNode
  /** The way back to the hand, on the bar's top edge. */
  tab?: ReactNode
  /** A narrow screen: a cue is its icon, and one slider is all three dials in turn. */
  compact?: boolean
}

/** The pads a cue flashes on for a moment after it was asked for. */
function useHits(rig: PerformRig): ReadonlySet<string> {
  const [hit, setHit] = useState<ReadonlySet<string>>(new Set())
  useEffect(() => {
    const timers = new Set<ReturnType<typeof setTimeout>>()
    const stop = rig.onEvent((event) => {
      if (event.type !== 'cue') return
      const cue = event.cue
      setHit((now) => new Set(now).add(cue))
      const timer = setTimeout(() => {
        timers.delete(timer)
        setHit((now) => {
          const next = new Set(now)
          next.delete(cue)
          return next
        })
      }, 360)
      timers.add(timer)
    })
    return () => {
      stop()
      for (const timer of timers) clearTimeout(timer)
    }
  }, [rig])
  return hit
}

const DIAL_WORDS: Readonly<Record<PerformDialId, string>> = {
  energy: 'How much of the piece is in. To the right every sound the scene has in is heard; to the left the sounds leave one after another until only the first is left.',
  space: 'How much of the reverb the mix is given. In the middle it is as the piece has it; left of there it dries out, right of there it goes further into the room.',
  tone: 'One filter over the whole mix. In the middle it is out of the way; to the left it closes over the mix, to the right it takes the low end away.',
}

export default function PerformStrip({
  rig,
  sounds,
  hand,
  playing,
  holding = false,
  onPlay,
  onGo,
  onFire,
  onCapture,
  onLeave,
  notes,
  tab,
  compact = false,
}: PerformStripProps) {
  const state = useSyncExternalStore(rig.subscribe, () => rig.snapshot)
  const clock = useValue(rig.clock)
  const hit = useHits(rig)
  const { set } = state
  // On a narrow screen one slider is all three dials: its name cell goes round them.
  const [turn, setTurn] = useState(0)
  const dials = compact ? [PERFORM_DIALS[turn % PERFORM_DIALS.length]] : PERFORM_DIALS
  const line = standingLine(state, playing ? clock.queuedInBeats : null)
  const lands = lineWords(set.quantize)

  // The row of scenes keeps the one that waits for its line, or the one the music is in, in sight: with more
  // scenes than the row shows, a key, a follow rule or the agent went to one that was off its end.
  const scenesRow = useRef<HTMLDivElement | null>(null)
  const sightId = state.queued ?? state.scene
  const sightAt = set.scenes.findIndex((scene) => scene.id === sightId)
  useEffect(() => {
    const row = scenesRow.current
    const cell = row?.children[sightAt]
    if (row && cell instanceof HTMLElement) bringIntoSight(row, cell)
  }, [sightId, sightAt])

  function pressScene(scene: PerformScene) {
    if (state.queued === scene.id) rig.cancel()
    else onGo(scene.id)
  }

  return (
    <div
      className="al-hand al-stage"
      data-testid="perform-strip"
      data-compact={compact ? '' : undefined}
      // As on the deck: Return held down is one press of the cell in focus, not a voice of a cue or a scene kept for
      // every repeat of the key.
      onKeyDown={(event) => {
        if (event.key === 'Enter' && event.repeat && (event.target as Element).closest('button') !== null) {
          event.preventDefault()
        }
      }}
      {...infoProps(
        'Perform',
        'Focus mode while the piece is performed: the field and this bar. The scenes are in the first cells; then the five sounds of the hand, each played once by a press; then Energy, Space and Tone. A press on a stroke on the field brings its sound in or takes it out. Nothing played here is written to the piece.',
      )}
    >
      <div className="al-hand__over">
        <p
          className="al-hand__say"
          role="status"
          data-testid="perform-strip-line"
          {...infoProps(
            'Where the performance stands',
            'The scene the music is in, and the one that is waiting for its line. As composed: nothing is being performed.',
          )}
        >
          <span>{line}</span>
          {holding && (
            <span
              className="al-deck__held"
              title="Freeze holds a moment: its pad is in Record, beside the Mic tab of the bottom bar"
              data-testid="perform-strip-holding"
              {...infoProps(
                'Holding',
                'A moment is held by Freeze and goes on sounding under the performance. It is let go where it was held: on the pad in Record, beside the Mic tab of the bottom bar outside focus mode, or with the pedal or the key that holds it. This only says so.',
              )}
            >
              <i aria-hidden="true" />
              Holding
            </span>
          )}
        </p>
        {(notes || tab) && (
          <div className="al-hand__notes">
            {notes}
            {tab}
          </div>
        )}
      </div>
      <div className="al-hand__group al-hand__sounds">
        <button
          type="button"
          onClick={onPlay}
          aria-pressed={playing}
          aria-label={playing ? 'Stop' : 'Play'}
          title={`${playing ? 'Stop' : 'Play the loop'} (${shortcutLabel('transport.spaceStop')})`}
          className={`al-cell al-hand__square ${playing ? 'al-cell--on' : ''}`}
          data-testid="perform-strip-play"
          {...infoProps(
            playing ? 'Stop' : 'Play',
            infoText(
              playing
                ? 'Stops the loop, and the playhead goes back to where it started. The performance stays as it is.'
                : 'Plays the loop from where the playhead was put. A press on a scene starts it too.',
              keyLine('transport.spaceStop'),
            ),
          )}
        >
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true" fill="currentColor">
            {playing ? <path d="M1.5 1.5H8.5V8.5H1.5Z" /> : <path d="M2 1L9 5L2 9Z" />}
          </svg>
        </button>
        <div ref={scenesRow} className="al-hand__slots al-stage__scenes al-hand__gap" role="radiogroup" aria-label="Scenes">
          {set.scenes.map((scene, index) => {
            const here = state.scene === scene.id
            const next = state.queued === scene.id
            const then = followWords(scene, set)
            return (
              <button
                key={scene.id}
                type="button"
                role="radio"
                aria-checked={here}
                onClick={() => pressScene(scene)}
                className={`al-cell al-hand__sound al-stage__scene ${here ? 'al-cell--on al-cell--here' : ''}`}
                data-testid={`perform-strip-scene-${index + 1}`}
                data-map-target={index < PERFORM_PLACES ? `${PERFORM_SCENE_ACTION}${index + 1}` : undefined}
                data-next={next ? '' : undefined}
                {...infoProps(
                  `Scene ${index + 1}: ${scene.name}`,
                  infoText(
                    // The scene in play waits as well once it is set again: the press is then the one that calls that off.
                    next
                      ? 'Waiting for its line. A press calls it off.'
                      : here
                        ? 'The music is in this scene. A press sets it again, which undoes what was moved by hand since.'
                        : `Goes to this scene ${lands}, ${morphWords(morphOf(scene, set))}.`,
                    then && `Then: ${then}.`,
                  ),
                )}
              >
                <span className="al-hand__kind">
                  <span className="al-stage__n">{index + 1}</span>
                  <span className="al-pad__dots" aria-hidden="true">
                    {sceneDots(scene, sounds).map((dot) => (
                      <i
                        key={dot.track}
                        data-stand={dot.stand}
                        style={{ color: dot.colour === null ? 'var(--lm-muted)' : `var(--lm-brush-${dot.colour})` }}
                      />
                    ))}
                  </span>
                </span>
                <span className="al-hand__name">{scene.name}</span>
              </button>
            )
          })}
          {set.scenes.length === 0 && (
            <p className="al-stage__none" data-testid="perform-strip-none">
              No scenes yet. Take sounds out on the field, then press +.
            </p>
          )}
        </div>
        <button
          type="button"
          onClick={onCapture}
          aria-label="Capture a scene"
          title="Keep what is sounding now as a scene"
          className="al-cell al-hand__square"
          data-testid="perform-strip-capture"
          {...infoProps(
            'Capture a scene',
            'Keeps what is sounding now as a new scene: which sounds are in, and where the dials stand. One undo step. Scenes are changed and deleted in the perform deck of the whole app.',
          )}
        >
          +
        </button>
      </div>
      <div className="al-hand__group al-hand__acts">
        <div className="al-hand__tools al-stage__cues al-hand__gap" role="group" aria-label="Cues">
          {HAND_KINDS.map((kind, slot) => {
            const sound = hand[slot] ?? null
            const label = GENERATED_KIND_LABELS[kind]
            return (
              <button
                key={kind}
                type="button"
                disabled={!sound}
                onClick={() => sound && onFire(sound)}
                aria-label={sound ? `Play ${sound.name}` : `No ${label.toLowerCase()}`}
                title={sound ? `${sound.name}: once, ${lineWords(set.cueQuantize)}` : `No ${label.toLowerCase()} in the hand`}
                className={`al-cell ${compact ? 'al-hand__glyph' : 'al-hand__sound al-stage__cue'}`}
                data-testid={`perform-strip-cue-${kind}`}
                data-hit={sound && hit.has(`sound-${sound.id}`) ? '' : undefined}
                {...infoProps(
                  sound ? sound.name : label,
                  sound
                    ? `Plays ${sound.name}, the ${label.toLowerCase()} of the hand, once, ${lineWords(set.cueQuantize)}. Each press is a voice of its own, and nothing is laid on the field.`
                    : `The hand has no ${label.toLowerCase()}.`,
                )}
              >
                <SoundIcon kind={kind} label={compact ? label : undefined} className="shrink-0" />
                {!compact && <span className="al-hand__name">{sound?.name ?? 'None'}</span>}
              </button>
            )
          })}
        </div>
        <div className="al-stage__dials al-hand__gap">
          {dials.map((dial) => (
            <DialSlider
              key={dial.id}
              rig={rig}
              dial={dial}
              value={state.dials[dial.id] ?? dial.rest}
              onName={compact ? () => setTurn((now) => now + 1) : undefined}
            />
          ))}
        </div>
        <button
          type="button"
          disabled={!resetHasWork(state)}
          onClick={() => rig.reset()}
          title="Reset: the piece as it was composed"
          className="al-cell al-hand__act al-hand__gap"
          data-testid="perform-strip-reset"
          data-map-target={PERFORM_RESET_ACTION}
          {...infoProps(
            'Reset',
            resetHasWork(state)
              ? 'Gives the piece back as it was composed: every sound in as the mix has it, the dials at rest and no scene in play, and calls off what waits for its line. The scenes stay.'
              : 'Nothing is being performed: the piece sounds as it was composed.',
          )}
        >
          Reset
        </button>
        <button
          type="button"
          onClick={onLeave}
          title="Leave focus mode: the top bar, the browser and the bottom bar come back"
          className="al-cell al-hand__act al-hand__leave"
          data-testid="perform-strip-leave"
          {...infoProps(
            'Leave',
            infoText(
              'Leaves focus mode: the whole app comes back, with the perform deck in its bottom bar. What is being performed goes on as it is.',
              keysLine(`Esc, or ${shortcutLabel('view.fullScreen')} twice`),
            ),
          )}
        >
          Leave
        </button>
      </div>
    </div>
  )
}

interface DialSliderProps {
  rig: PerformRig
  dial: (typeof PERFORM_DIALS)[number]
  value: number
  /** A press on the name goes to the next dial: one slider for all three. */
  onName?: () => void
}

/** A dial as a bar a finger drags along: filled from the left, or from the middle for one that rests there. */
function DialSlider({ rig, dial, value, onName }: DialSliderProps) {
  const ref = useRef<HTMLDivElement | null>(null)
  const held = useRef<number | null>(null)
  const middle = dial.rest === 0.5
  const from = middle ? Math.min(value, 0.5) : 0
  const to = middle ? Math.max(value, 0.5) : value

  function put(event: ReactPointerEvent) {
    const box = ref.current?.getBoundingClientRect()
    if (!box || box.width === 0) return
    rig.dial(dial.id, (event.clientX - box.left) / box.width)
  }

  const name = (
    <span className="al-stage__dialname" aria-hidden={onName ? undefined : true}>
      {dial.name}
    </span>
  )

  return (
    <div className="al-stage__dial">
      {onName ? (
        <button
          type="button"
          onClick={onName}
          className="al-cell al-stage__turn"
          data-testid="perform-strip-dial-turn"
          aria-label={`${dial.name}: press for the next dial`}
          {...infoProps(
            'Which dial',
            'The slider beside this is one dial at a time: Energy, Space or Tone. A press here goes to the next of the three.',
          )}
        >
          {name}
        </button>
      ) : null}
      <div
        ref={ref}
        role="slider"
        tabIndex={0}
        aria-label={dial.name}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={Math.round(value * 100)}
        className="al-stage__track"
        data-testid={`perform-strip-dial-${dial.id}`}
        data-map-macro={performDialMacro(dial.id)}
        onPointerDown={(event) => {
          if (event.button !== 0) return
          held.current = event.pointerId
          try {
            event.currentTarget.setPointerCapture(event.pointerId)
          } catch {
            // No such pointer to hold (a press made by a script): its moves over the bar are enough.
          }
          put(event)
        }}
        onPointerMove={(event) => {
          if (held.current === event.pointerId) put(event)
        }}
        onPointerUp={() => (held.current = null)}
        onPointerCancel={() => (held.current = null)}
        onDoubleClick={() => rig.dial(dial.id, dial.rest)}
        onKeyDown={(event) => {
          const by = (event.shiftKey ? 0.1 : 0.02) * (event.key === 'ArrowLeft' || event.key === 'ArrowDown' ? -1 : 1)
          if (!['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown'].includes(event.key)) return
          event.preventDefault()
          rig.dial(dial.id, value + by)
        }}
        {...infoProps(
          dial.name,
          infoText(DIAL_WORDS[dial.id], 'Drag along it, or move it with the arrow keys. Pressed twice quickly, or with Delete while the keys are on it, it goes back to rest. A scene can set it.'),
        )}
      >
        <i
          className="al-stage__fill"
          aria-hidden="true"
          style={{ insetInlineStart: `${from * 100}%`, inlineSize: `${Math.max(0, to - from) * 100}%` }}
        />
        {middle && <i className="al-stage__rest" aria-hidden="true" />}
        <i className="al-stage__thumb" aria-hidden="true" style={{ insetInlineStart: `clamp(1px, ${value * 100}%, calc(100% - 1px))` }} />
        {!onName && name}
      </div>
    </div>
  )
}

interface FocusBarTabProps {
  bar: FocusBar
  onChange: (bar: FocusBar) => void
}

/** The switch between focus mode's bars, on the bar's top edge at the right: Draw, Perform and Play. */
export function FocusBarTab({ bar, onChange }: FocusBarTabProps) {
  return (
    <div className="al-stage__tab" role="radiogroup" aria-label="Focus mode's bar" data-testid="focus-bar-tab">
      {(
        [
          ['hand', 'Draw', 'The hand: five sounds to draw with on the field, Deal, Scatter and the tools.'],
          [
            'perform',
            'Perform',
            'The perform bar: scenes, the hand as cues, and the dials. A press on a stroke brings its sound in or takes it out, and nothing is drawn.',
          ],
          ['play', 'Play', 'The glass: keys across the whole width, over the foot of the field, that every finger bends, presses and slides by itself.'],
        ] as const
      ).map(([id, label, text]) => (
        <button
          key={id}
          type="button"
          role="radio"
          aria-checked={bar === id}
          onClick={() => onChange(id)}
          className={`al-cell ${bar === id ? 'al-cell--on' : ''}`}
          data-testid={`focus-bar-${id}`}
          {...infoProps(label, infoText(text, id !== 'play' && keyLine('view.perform')))}
        >
          {label}
        </button>
      ))}
    </div>
  )
}
