import {
  useEffect,
  useRef,
  useState,
  useSyncExternalStore,
  type CSSProperties,
  type PointerEvent as ReactPointerEvent,
  type ReactNode,
} from 'react'

import {
  sameQuantize,
  withCue,
  withScene,
  withoutCue,
  withoutScene,
  moveScene,
  type PerformCue,
  type PerformFollow,
  type PerformScene,
  type PerformSet,
  type SoundKind,
} from '@kieranklaassen/live-mix'
import { Knob, SoundIcon, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { familyHueClass } from './family-hue'
import { bringIntoSight, showsSomeOf } from './in-sight'
import { keyLine } from './info-keys'
import {
  PERFORM_CUE_ACTION,
  PERFORM_PLACES,
  PERFORM_RESET_ACTION,
  PERFORM_SCENE_ACTION,
  performDialMacro,
} from './map-targets'
import { asideTarget, moreAside } from './perform-aside'
import {
  ENERGY_DIAL,
  PERFORM_DIALS,
  TONE_DIAL,
  isIn,
  storableSet,
  type PerformDialId,
  type PerformRig,
  type PerformSnapshot,
} from './perform'
import {
  DEFAULT_FOLLOW,
  FOLLOW_TARGETS,
  MORPH_CHOICES,
  QUANTIZE_CHOICES,
  cueIdFor,
  cueSampleId,
  followBars,
  followTargetKey,
  followTargetOf,
  followWords,
  freeName,
  lineWords,
  morphOf,
  morphWords,
  resetHasWork,
  sceneDots,
  sceneIdFor,
  soundCells,
  standingLine,
  type DeckSound,
} from './perform-view'
import { DECK_CELL_PX, PLAIN_DECK_ROWS, deckSize } from './perform-size'
import { NUMBER_DRAG_INFO } from './number-drag'
import { BarFoldCell } from './shell-cells'
import { useValue } from './value-store'

// The perform deck: the bottom bar while a piece is performed. Scenes to go
// to, the sounds that are in, three dials and the cues, in one row of
// blocks under a head that says how moves land. With Edit on, the blocks
// beside the scenes are the scene that is picked: its name, what it brings
// in, the dials it sets and what follows it.
//
// What is played here rides on top of the piece and is not written to it:
// only the set (the scenes, the cues, how they land) is the piece's.

/** What a cue's sample is, for its pad: looked up among the sounds the page lists. */
export interface CueLook {
  name: string
  kind: SoundKind | null
  /** The sound is listed: the pad can be played. */
  known: boolean
}

interface PerformDeckProps {
  className?: string
  style?: CSSProperties
  /** The divider that sets the bar's height. */
  children?: ReactNode
  fillsFoot?: boolean
  /** The bar is open; folded, it is one row that says what it is. */
  open?: boolean
  onOpenChange?: (open: boolean) => void
  /**
   * The bar is under 36 cells wide, where its blocks stand one under another:
   * how moves land is then a block of its own under the cues, and the head keeps one row.
   */
  narrow?: boolean
  /**
   * The rows and the columns the bar has, in cells of the module. In a bar taller than the ten rows the deck was
   * drawn for, its pads are larger and more of them show (`perform-size.ts`). Left out, the deck is as it was drawn.
   */
  rows?: number
  cols?: number
  rig: PerformRig
  /** The painted sounds in the order they were first used, then the keys. */
  sounds: readonly DeckSound[]
  /** Writes the set into the piece: one undo step. */
  onSetChange: (next: PerformSet, label: string) => void
  /** Keeps what is sounding now as a new scene, and answers with it. */
  onCapture: () => PerformScene
  /** Go to a scene: the page starts the sound first if it is off. */
  onGo: (scene: string) => void
  /** Play a cue of the set: the page reads its sample first if it has not been. */
  onCue: (cue: PerformCue) => void
  cueLook: (cue: PerformCue) => CueLook
  /** The sample in hand, which Add makes a cue of; null with no brush. */
  brush: { id: number; name: string } | null
  playing: boolean
  /** Freeze holds a moment now: the deck has no places to say it, so its head does. */
  holding?: boolean
  /** Back to the Mix: the performance goes on as it is. */
  onLeave: () => void
}

/**
 * The deck's row of blocks and the arrow at each end of it. The arrows are there while the row is longer than
 * the bar is wide, and each can be pressed while there is more its way. Read from the row as it scrolls and as
 * its blocks change, and written straight to the elements: a scroll is not a render.
 */
function useAside() {
  const well = useRef<HTMLDivElement | null>(null)
  const row = useRef<HTMLDivElement | null>(null)
  const before = useRef<HTMLButtonElement | null>(null)
  const after = useRef<HTMLButtonElement | null>(null)

  useEffect(() => {
    const box = well.current
    const body = row.current
    if (!box || !body) return
    const read = () => {
      const view = { at: body.scrollLeft, size: body.clientWidth, full: body.scrollWidth }
      // Against the well, not the row: the arrows take their room from the row, and a row that fits without them has none.
      box.toggleAttribute('data-more', view.full > box.clientWidth + 1)
      const more = moreAside(view)
      if (before.current) before.current.disabled = !more.before
      if (after.current) after.current.disabled = !more.after
    }
    read()
    body.addEventListener('scroll', read, { passive: true })
    // No layout to watch where there is none to read (a test's document).
    if (typeof ResizeObserver === 'undefined') return () => body.removeEventListener('scroll', read)
    const sizes = new ResizeObserver(read)
    const watch = () => {
      sizes.disconnect()
      sizes.observe(box)
      sizes.observe(body)
      for (const block of body.children) sizes.observe(block)
    }
    // Edit puts other blocks in the row, and a scene picked puts its own.
    const blocks = new MutationObserver(watch)
    blocks.observe(body, { childList: true })
    watch()
    return () => {
      body.removeEventListener('scroll', read)
      sizes.disconnect()
      blocks.disconnect()
    }
  }, [])

  /** Turns the page: towards the row's end (1) or its start (-1). */
  const turn = (way: 1 | -1) => {
    const body = row.current
    if (!body) return
    const spans = Array.from(body.children, (block) => {
      const start = (block as HTMLElement).offsetLeft
      return { start, end: start + (block as HTMLElement).offsetWidth }
    })
    const left = asideTarget(spans, { at: body.scrollLeft, size: body.clientWidth, full: body.scrollWidth }, way)
    const calm = typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches
    if (typeof body.scrollTo === 'function') body.scrollTo({ left, behavior: calm ? 'auto' : 'smooth' })
    else body.scrollLeft = left
  }

  return { well, row, before, after, turn }
}

const FINGER_QUERY = '(pointer: coarse)'

function watchFinger(changed: () => void): () => void {
  if (typeof window === 'undefined' || !window.matchMedia) return () => {}
  const query = window.matchMedia(FINGER_QUERY)
  query.addEventListener?.('change', changed)
  return () => query.removeEventListener?.('change', changed)
}

function isFinger(): boolean {
  try {
    return typeof window !== 'undefined' && window.matchMedia?.(FINGER_QUERY).matches === true
  } catch {
    return false
  }
}

/** The screen is worked with a finger: there the stylesheet gives every cell of the deck 40px, and the deck keeps those. */
function useFinger(): boolean {
  return useSyncExternalStore(watchFinger, isFinger, () => false)
}

function usePerformState(rig: PerformRig): PerformSnapshot {
  return useSyncExternalStore(rig.subscribe, () => rig.snapshot)
}

/** The pads a cue flashes on for a moment after it was asked for. */
function useFlash(rig: PerformRig): ReadonlySet<string> {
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

const percent = (value: number) => `${Math.round(value * 100)}`

const DIAL_INFO: Readonly<Record<PerformDialId, string>> = {
  energy:
    'How much of the piece is in. All the way up, every sound the scene has in is heard. Turned down, the sounds leave one after another, the last one painted first, until only the first is left.',
  space:
    'How much of the master reverb the mix is given. In the middle it is as the piece has it; down from there the mix dries out, up from there it goes further into the room.',
  tone:
    'One filter over the whole mix. In the middle it is out of the way. Turned down it closes over the mix until only the low end is left; turned up it takes the low end away.',
}

export default function PerformDeck({
  className = '',
  style,
  children,
  fillsFoot = true,
  open = true,
  onOpenChange,
  narrow = false,
  rows = PLAIN_DECK_ROWS,
  cols = 0,
  rig,
  sounds,
  onSetChange,
  onCapture,
  onGo,
  onCue,
  cueLook,
  brush,
  playing,
  holding = false,
  onLeave,
}: PerformDeckProps) {
  const state = usePerformState(rig)
  const clock = useValue(rig.clock)
  const hit = useFlash(rig)
  const aside = useAside()
  const finger = useFinger()
  // Larger pads in a taller bar: null where the deck is as it was drawn (ten rows or fewer, stacked, under a finger).
  const size = open && !narrow ? deckSize(rows, cols, finger) : null
  const { set } = state
  const [editing, setEditing] = useState(false)
  const [pickedId, setPickedId] = useState<string | null>(null)
  // The scene the editor is on: the one picked, else the one in play, else the first.
  const picked =
    set.scenes.find((scene) => scene.id === pickedId) ??
    set.scenes.find((scene) => scene.id === state.scene) ??
    set.scenes[0] ??
    null
  const cells = soundCells(state, sounds)

  // The scene the list keeps in sight when it changes: in Edit the one that is picked, else the one that waits
  // for its line or the one the music is in. A key, a follow rule, the Push or the agent gets there with no press
  // on its pad, and with more scenes than the list shows it was out of sight.
  const scenesList = useRef<HTMLDivElement | null>(null)
  const sightId = editing ? picked?.id : (state.queued ?? state.scene)
  const sightAt = set.scenes.findIndex((scene) => scene.id === sightId)
  useEffect(() => {
    const list = scenesList.current
    const pad = list?.children[sightAt]
    if (!list || !(pad instanceof HTMLElement)) return
    bringIntoSight(list, pad)
    // Stacked (under 720px the stylesheet stands the blocks in a column), the list is as tall as its scenes and
    // the whole deck scrolls down instead. It follows the scene only while the scenes are what it shows: someone
    // down at the dials or the cues is left there. Side by side the body is the row of blocks, which is never
    // moved from here, whatever sticks out of it: only the column is, and only up and down.
    const body = aside.row.current
    if (body && getComputedStyle(body).flexDirection === 'column' && showsSomeOf(body, list))
      bringIntoSight(body, pad, 'down')
    // Edit and a narrow bar lay the list out anew, in fewer columns, which moves the scene as well; so does a bar
    // dragged taller or lower, whose pads change their height.
  }, [sightId, sightAt, open, editing, narrow, size?.scene])

  const change = (next: PerformSet, label: string) => onSetChange(storableSet(next), label)

  function capture() {
    setPickedId(onCapture().id)
  }

  function pressScene(scene: PerformScene) {
    if (editing) {
      setPickedId(scene.id)
      return
    }
    // Pressed again while it waits, a scene is called off.
    if (state.queued === scene.id) rig.cancel()
    else onGo(scene.id)
  }

  function addCue() {
    if (!brush) return
    change(
      withCue(set, { id: cueIdFor(set, brush.name), name: brush.name, sample: String(brush.id) }),
      'Add cue',
    )
  }

  const line = standingLine(state, playing ? clock.queuedInBeats : null)
  const lands = lineWords(set.quantize)

  // How moves land: cells of the head while it has the room, a block of their own under the cues in a narrow bar.
  const goCells = QUANTIZE_CHOICES.map((choice) => {
    const on = sameQuantize(choice.value, set.quantize)
    return (
      <button
        key={choice.label}
        type="button"
        role="radio"
        aria-checked={on}
        onClick={() => change({ ...set, quantize: choice.value }, 'Go on')}
        className={`al-cell ${on ? 'al-cell--on' : ''}`}
        data-testid={`perform-go-${choice.label.toLowerCase().replace(' ', '-')}`}
        {...infoProps(
          `Go on: ${choice.label}`,
          `A scene that is pressed, and a sound brought in or out, starts ${choice.says}. The piece keeps this, so a game that plays it goes the same way.`,
        )}
      >
        {choice.label}
      </button>
    )
  })
  const morphCells = MORPH_CHOICES.map((bars) => {
    const on = set.morphBars === bars
    return (
      <button
        key={bars}
        type="button"
        role="radio"
        aria-checked={on}
        aria-label={bars === 0 ? 'No morph' : `${bars} ${bars === 1 ? 'bar' : 'bars'}`}
        onClick={() => change({ ...set, morphBars: bars }, 'Morph over')}
        className={`al-cell al-deck__num ${on ? 'al-cell--on' : ''}`}
        data-testid={`perform-morph-${bars}`}
        {...infoProps(
          bars === 0 ? 'Morph: cut' : `Morph over ${bars} ${bars === 1 ? 'bar' : 'bars'}`,
          bars === 0
            ? 'A scene comes in at once, with no morph. A scene with a morph of its own keeps it.'
            : `A scene comes in ${morphWords(bars)}: its sounds rise and fall and its dials turn over that time. A scene with a morph of its own keeps it.`,
        )}
      >
        {bars === 0 ? 'Cut' : bars}
      </button>
    )
  })
  const followCell = (
    <button
      type="button"
      aria-pressed={state.following}
      onClick={() => change({ ...set, follow: !set.follow }, 'Follow rules')}
      className={`al-cell ${narrow ? '' : 'al-deck__gap'} ${state.following ? 'al-cell--on' : ''}`}
      data-testid="perform-follow"
      {...infoProps(
        'Follow rules',
        state.following
          ? 'The set plays itself: each scene hands over by its own rule when its time is up. The seed of the piece decides the draws, so the same seed plays the same evening again. A press of your own always wins.'
          : 'Lets the set play itself: each scene hands over by its own rule when its time is up (Edit, Then). Off, a scene stays until another is pressed.',
      )}
    >
      Follow rules
    </button>
  )

  return (
    <section
      className={`workstation-region lm-pane al-bottom al-deck ${className}`}
      style={size ? { ...style, ...sizeVars(size, editing) } : style}
      data-testid="perform-deck"
      data-fill-block-end={fillsFoot ? '' : undefined}
      data-narrow={narrow ? '' : undefined}
      // A taller bar: how many cells a scene pad, a sound's cell and a cue are tall, and where the knobs stand.
      data-tall={size ? '' : undefined}
      data-scene={size?.scene}
      // In Edit the cells under Sounds are a scene's settings, as its form's rows are, and keep their two cells.
      data-sound={size ? (editing ? 2 : size.sound) : undefined}
      data-cue={size?.cue}
      data-knobs={size?.knobs}
      aria-label="Perform"
      // Return held down comes again and again, and the browser presses the cell in focus for each one. A cue pad
      // then played a voice for every repeat, all of them on the one beat; Capture kept a scene for each; and a
      // scene pad went and was called off in turn. A press is one press: its repeats are kept from the browser.
      onKeyDown={(event) => {
        if (event.key === 'Enter' && event.repeat && (event.target as Element).closest('button') !== null) {
          event.preventDefault()
        }
      }}
      {...infoProps(
        'Perform',
        'The bottom bar while the piece is performed. Scenes to go to, the sounds that are in, three dials and the cues. What is played here rides on top of the piece and is not written to it: Reset gives it back as it was composed, and an export is the piece as composed.',
      )}
    >
      {children}
      {!open && (
        <div className="al-bar flex h-5 items-stretch" data-testid="perform-folded">
          <button
            type="button"
            onClick={() => onOpenChange?.(true)}
            title="Open the bottom bar"
            className="al-door min-w-0 flex-1 border-b-0"
            data-testid="perform-open"
            {...infoProps(
              'Bottom bar',
              'The bottom bar, folded to this row to leave the field the room. A press opens it on Perform: the scenes, the sounds that are in, the dials and the cues.',
            )}
          >
            <span className="min-w-0 flex-1 truncate">
              Perform · {line}
              {holding && ' · Holding'}
            </span>
          </button>
          {onOpenChange && <BarFoldCell open={false} onOpenChange={onOpenChange} className="al-deck__fold border-l border-r-0" />}
        </div>
      )}
      <div className={open ? 'al-deck__head' : 'hidden'} hidden={!open} data-testid="perform-head">
        <button
          type="button"
          onClick={onLeave}
          title="Back to the Mix: every channel as a strip"
          className="al-back al-deck__back"
          data-testid="perform-leave"
          {...infoProps(
            'Back to the Mix',
            'Leaves Perform for the Mix. What is being performed goes on as it is: a sound that is out stays out until it is brought in or Reset is pressed.',
          )}
        >
          <span aria-hidden="true" className="al-arrow al-arrow--back" />
          Mix
        </button>
        <h2
          className="al-here al-here--head al-deck__title"
          data-testid="perform-title"
          {...infoProps(
            'Perform',
            infoText(
              'The bottom bar while the piece is performed: scenes to go to, the sounds that are in, three dials and the cues. What is played here is not written to the piece.',
              keyLine('view.perform'),
            ),
          )}
        >
          Perform
        </h2>
        {onOpenChange && <BarFoldCell open onOpenChange={onOpenChange} className="al-deck__fold border-l" />}
        {/* How moves land. In a bar too narrow for one row these have a row of their own under it. */}
        {!narrow && (
          <div className="al-deck__options" data-testid="perform-options">
            <span className="al-deck__lab" id="perform-go-label">
              Go on
            </span>
            <div className="al-deck__row" role="radiogroup" aria-labelledby="perform-go-label">
              {goCells}
            </div>
            <span className="al-deck__lab" id="perform-morph-label">
              Morph over
            </span>
            <div className="al-deck__row" role="radiogroup" aria-labelledby="perform-morph-label">
              {morphCells}
              <span className="al-deck__unit">bars</span>
            </div>
            {followCell}
          </div>
        )}
        <p
          className="al-deck__line"
          aria-live="polite"
          data-testid="perform-line"
          {...infoProps(
            'Where the performance stands',
            'The scene the music is in, and the one that is waiting for its line. As composed: nothing is being performed. By hand: sounds or dials were moved with no scene in play.',
          )}
        >
          <span className="truncate">{line}</span>
          {holding && (
            <span
              className="al-deck__held"
              title="Freeze holds a moment: its pad is in Record, beside the Mic tab"
              data-testid="perform-holding"
              {...infoProps(
                'Holding',
                'A moment is held by Freeze and goes on sounding under the performance. It is let go where it was held: on the pad in Record, beside the Mic tab of the bottom bar, or with the pedal or the key that holds it. This only says so.',
              )}
            >
              <i aria-hidden="true" />
              Holding
            </span>
          )}
        </p>
        <button
          type="button"
          onClick={capture}
          className="al-cell al-deck__gap"
          data-testid="perform-capture"
          {...infoProps(
            'Capture',
            'Keeps what is sounding now as a new scene: which sounds are in and how far, and where the three dials stand. One undo step.',
          )}
        >
          Capture
        </button>
        <button
          type="button"
          aria-pressed={editing}
          // On, it can always be let go of: also once the last scene and the last cue are gone.
          disabled={!editing && set.scenes.length === 0 && set.cues.length === 0}
          onClick={() => setEditing((on) => !on)}
          className={`al-cell ${editing ? 'al-cell--on' : ''}`}
          data-testid="perform-edit"
          {...infoProps(
            'Edit',
            editing
              ? 'The blocks beside the scenes show the scene that is picked. A press on a scene picks it and does not go to it. Off, a press on a scene goes there again.'
              : 'Opens the scene that is picked: its name, the sounds it brings in, the dials it sets, and what follows it. Cues can be taken away there too.',
          )}
        >
          Edit
        </button>
        <button
          type="button"
          disabled={!resetHasWork(state)}
          onClick={() => rig.reset()}
          className="al-cell border-r-0"
          data-testid="perform-reset"
          data-map-target={PERFORM_RESET_ACTION}
          {...infoProps(
            'Reset',
            resetHasWork(state)
              ? 'Gives the piece back as it was composed: every sound as the mix has it, the three dials at rest and no scene in play, and calls off what waits for its line. The scenes and cues stay.'
              : 'Nothing is being performed: the piece sounds as it was composed.',
          )}
        >
          Reset
        </button>
      </div>
      <div ref={aside.well} className={open ? 'al-deck__well' : 'hidden'} hidden={!open}>
        <button
          ref={aside.before}
          type="button"
          tabIndex={-1}
          aria-label="Show what is to the left"
          onClick={() => aside.turn(-1)}
          className="al-cell al-deck__edge"
          data-testid="perform-more-before"
          {...infoProps(
            'More to the left',
            'The bar holds more than fits across it. A press turns back a page, to what is to the left of here; a swipe to the side, or the wheel with Shift held, does the same. Dim where the row starts.',
          )}
        >
          ‹
        </button>
        <div ref={aside.row} className="al-deck__body">
          <div className="al-deck__block al-deck__scenes">
            <h3 className="al-deck__label">
              Scenes
              <span>{editing ? 'press to pick' : lands}</span>
            </h3>
            <div ref={scenesList} className="al-deck__grid" role="radiogroup" aria-label="Scenes">
              {set.scenes.map((scene, index) => {
                const here = state.scene === scene.id
                const next = state.queued === scene.id
                const sel = editing && picked?.id === scene.id
                const then = followWords(scene, set)
                return (
                  <button
                    key={scene.id}
                    type="button"
                    role="radio"
                    aria-checked={editing ? sel : here}
                    onClick={() => pressScene(scene)}
                    className={`al-cell al-pad ${here ? 'al-cell--on al-cell--here' : ''}`}
                    data-testid={`perform-scene-${index + 1}`}
                    data-map-target={index < PERFORM_PLACES ? `${PERFORM_SCENE_ACTION}${index + 1}` : undefined}
                    data-here={here ? '' : undefined}
                    data-next={next ? '' : undefined}
                    data-sel={sel ? '' : undefined}
                    {...infoProps(
                      `Scene ${index + 1}: ${scene.name}`,
                      infoText(
                        // The scene in play waits as well once it is set again: the press is then the one that calls that off.
                        editing
                          ? 'A press picks this scene for the blocks at the right.'
                          : next
                            ? 'Waiting for its line. A press calls it off.'
                            : here
                              ? 'The music is in this scene. A press sets it again, which undoes what was moved by hand since.'
                              : `Goes to this scene ${lands}, ${morphWords(morphOf(scene, set))}.`,
                        'The dots are the sounds: filled for one the scene brings in, hollow for one it takes out, faint for one it leaves as it is.',
                        then && `Then: ${then}.`,
                      ),
                    )}
                  >
                    <span className="al-pad__top">
                      <span className="al-pad__n">{index + 1}</span>
                      <span className="al-pad__title truncate">{scene.name}</span>
                    </span>
                    <span className="al-pad__dots" aria-hidden="true">
                      {sceneDots(scene, sounds).map((dot) => (
                        <i
                          key={dot.track}
                          data-stand={dot.stand}
                          style={{ color: dot.colour === null ? 'var(--lm-muted)' : `var(--lm-brush-${dot.colour})` }}
                        />
                      ))}
                    </span>
                    <span className="al-pad__sub truncate">{then}</span>
                  </button>
                )
              })}
              <button
                type="button"
                onClick={capture}
                aria-label="Capture a scene"
                className="al-cell al-pad al-pad--empty"
                data-testid="perform-scene-add"
                {...infoProps(
                  'Capture a scene',
                  'Keeps what is sounding now as a new scene, here at the end of the row. Set the sounds and the dials as the scene should be, then press.',
                )}
              >
                +
              </button>
            </div>
          </div>
          {editing && picked ? (
            <SceneEditor
              key={picked.id}
              set={set}
              scene={picked}
              index={set.scenes.findIndex((scene) => scene.id === picked.id)}
              sounds={sounds}
              state={state}
              rig={rig}
              onChange={change}
              onPick={setPickedId}
              onGo={onGo}
            />
          ) : (
            <>
              <div className="al-deck__block al-deck__sounds">
                <h3 className="al-deck__label">
                  Sounds in
                  <span>{lands}</span>
                </h3>
                <div className="al-deck__grid al-deck__grid--two">
                  {cells.map((cell) => {
                    const pressed = cell.stand === 'in' || cell.stand === 'coming' || cell.stand === 'low'
                    return (
                      <button
                        key={cell.track}
                        type="button"
                        aria-pressed={pressed}
                        onClick={() => rig.toggle(cell.track)}
                        className={`al-cell al-pad al-pad--row ${pressed ? 'al-cell--on' : ''}`}
                        data-testid={`perform-sound-${cell.sampleId ?? 'keys'}`}
                        data-stand={cell.stand}
                        {...infoProps(
                          cell.name,
                          infoText(
                            cell.sampleId === null
                              ? 'The keys: the chords and what is played on the instrument.'
                              : 'A painted sound of the piece: all its strokes.',
                            {
                              in: `It is in. A press takes it out ${lands}.`,
                              out: `It is out: its strokes are drawn faint and nothing of it is heard. A press brings it in ${lands}.`,
                              coming: 'It is waiting to come in. A press calls that off.',
                              going: 'It is waiting to go out. A press calls that off.',
                              low: 'The scene has it in, and the Energy dial is holding it down. Turn Energy up to hear it.',
                            }[cell.stand],
                            'Its fader in the Mix stays where it is: the piece is not changed.',
                          ),
                        )}
                      >
                        <i
                          className="al-pad__dot"
                          aria-hidden="true"
                          data-in={isIn(cell.level) ? '' : undefined}
                          style={{
                            color: cell.colour === null ? 'var(--lm-muted)' : `var(--lm-brush-${cell.colour})`,
                          }}
                        />
                        {cell.kind && <SoundIcon kind={cell.kind} className={`shrink-0 ${familyHueClass(cell.sampleId)}`} />}
                        <span className="al-pad__name min-w-0 flex-1">{cell.name}</span>
                        <span className="al-pad__sub">{cell.word}</span>
                      </button>
                    )
                  })}
                </div>
              </div>
              <div className="al-deck__block al-deck__dials">
                <h3 className="al-deck__label">Dials</h3>
                <div className="al-deck__dialrow">
                  <DialPad rig={rig} state={state} inset={size?.puckInsetPx ?? PUCK_INSET} />
                  <div className="al-deck__knobs">
                    {PERFORM_DIALS.map((dial) => (
                      <div key={dial.id} data-map-macro={performDialMacro(dial.id)} aria-label={`${dial.name} dial`}>
                        <Knob
                          label={dial.name}
                          value={Math.round((state.dials[dial.id] ?? dial.rest) * 100)}
                          defaultValue={dial.rest * 100}
                          min={0}
                          max={100}
                          step={1}
                          size={size?.knobPx ?? 28}
                          hideValue
                          bipolar={dial.rest === 0.5}
                          info={infoText(DIAL_INFO[dial.id], 'A scene can set it. A double click, or Delete with the keys on it, puts it back at rest.')}
                          onChange={(value) => rig.dial(dial.id, value / 100)}
                          data-testid={`perform-dial-${dial.id}`}
                        />
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            </>
          )}
          <div className="al-deck__block al-deck__cues">
            <h3 className="al-deck__label">
              Cues
              <span>{lineWords(set.cueQuantize)}</span>
            </h3>
            <div className="al-deck__grid">
              {set.cues.map((cue, index) => {
                const look = cueLook(cue)
                return (
                  <div key={cue.id} className="al-pad__pair">
                    <button
                      type="button"
                      onClick={() => onCue(cue)}
                      disabled={!look.known}
                      className="al-cell al-pad"
                      data-testid={`perform-cue-${index + 1}`}
                      data-map-target={index < PERFORM_PLACES ? `${PERFORM_CUE_ACTION}${index + 1}` : undefined}
                      data-hit={hit.has(cue.id) ? '' : undefined}
                      {...infoProps(
                        `Cue ${index + 1}: ${cue.name}`,
                        look.known
                          ? `Plays ${look.name} once, ${lineWords(cue.quantize ?? set.cueQuantize)}, through the same effects as the painted sounds. Each press is a voice of its own. A game plays it by this name.`
                          : 'Its sound is not among the ones the page lists now, so it cannot be played here.',
                      )}
                    >
                      <span className="al-pad__top">
                        {look.kind && <SoundIcon kind={look.kind} className={`shrink-0 ${familyHueClass(cueSampleId(cue))}`} />}
                        <span className="al-pad__name min-w-0">{cue.name}</span>
                      </span>
                    </button>
                    {editing && (
                      <button
                        type="button"
                        aria-label={`Take the cue ${cue.name} away`}
                        onClick={() => change(withoutCue(set, cue.id), 'Remove cue')}
                        className="al-cell al-pad__x"
                        data-testid={`perform-cue-remove-${index + 1}`}
                        {...infoProps(
                          'Take the cue away',
                          `Takes ${cue.name} out of the cues. The sound itself stays where it was. One undo step.`,
                        )}
                      >
                        ×
                      </button>
                    )}
                  </div>
                )
              })}
              <button
                type="button"
                onClick={addCue}
                disabled={!brush}
                aria-label="Add a cue"
                className="al-cell al-pad al-pad--empty"
                data-testid="perform-cue-add"
                {...infoProps(
                  'Add a cue',
                  brush
                    ? `Makes ${brush.name}, the sample in hand, a cue: a pad that plays it once ${lineWords(set.cueQuantize)}. One undo step.`
                    : 'Makes the sample in hand a cue. Pick one as the brush first.',
                )}
              >
                +
              </button>
            </div>
          </div>
          {narrow && (
            <div className="al-deck__block al-deck__form al-deck__moves" data-testid="perform-options">
              <h3 className="al-deck__label">How moves land</h3>
              <div className="al-deck__field al-deck__field--choice">
                <span id="perform-go-label">Go on</span>
                <div className="al-deck__row" role="radiogroup" aria-labelledby="perform-go-label">
                  {goCells}
                </div>
              </div>
              <div className="al-deck__field al-deck__field--choice">
                <span id="perform-morph-label">Morph over</span>
                <div className="al-deck__row" role="radiogroup" aria-labelledby="perform-morph-label">
                  {morphCells}
                </div>
              </div>
              <div className="al-deck__acts">{followCell}</div>
            </div>
          )}
        </div>
        <button
          ref={aside.after}
          type="button"
          tabIndex={-1}
          aria-label="Show what is to the right"
          onClick={() => aside.turn(1)}
          className="al-cell al-deck__edge"
          data-testid="perform-more-after"
          {...infoProps(
            'More to the right',
            'The bar holds more than fits across it. A press turns the page, to the first block that is cut here or out of sight to the right; a swipe to the side, or the wheel with Shift held, does the same. Dim where the row ends.',
          )}
        >
          ›
        </button>
      </div>
    </section>
  )
}

/** How far in from the pad's edges the ends of its two dials are, in pixels: half the puck and a little air. */
const PUCK_INSET = 8

/** The deck's sizes for the stylesheet: the heights of its pads and the square of its dial pad. */
function sizeVars(size: NonNullable<ReturnType<typeof deckSize>>, editing: boolean): CSSProperties {
  const vars: CSSProperties & Record<string, string> = {
    '--deck-scene': `${size.scene * DECK_CELL_PX}px`,
    '--deck-scene-col': `${size.sceneColPx}px`,
    '--deck-sound': `${(editing ? 2 : size.sound) * DECK_CELL_PX}px`,
    '--deck-cue': `${size.cue * DECK_CELL_PX}px`,
    '--deck-cue-col': `${size.cueColPx}px`,
    '--deck-xy': `${size.padPx}px`,
    // The column the knobs have beside the pad: wider for a larger knob.
    '--deck-knobs': `${size.knobPx > 28 ? 80 : 64}px`,
    '--deck-knob-gap': `${size.knobGapPx}px`,
  }
  return vars
}

/** Energy across and Tone up: one finger on both. `inset` is how far in from the pad's edges the dials end. */
function DialPad({ rig, state, inset }: { rig: PerformRig; state: PerformSnapshot; inset: number }) {
  const ref = useRef<HTMLDivElement | null>(null)
  const held = useRef<number | null>(null)
  const energy = state.dials[ENERGY_DIAL] ?? 1
  const tone = state.dials[TONE_DIAL] ?? 0.5

  function put(event: ReactPointerEvent) {
    const box = ref.current?.getBoundingClientRect()
    if (!box || box.width <= 2 * inset || box.height <= 2 * inset) return
    // The puck stays whole inside the pad, so the ends of each dial are that far in from its edges.
    rig.dial(ENERGY_DIAL, (event.clientX - box.left - inset) / (box.width - 2 * inset))
    rig.dial(TONE_DIAL, 1 - (event.clientY - box.top - inset) / (box.height - 2 * inset))
  }

  function step(event: { key: string; shiftKey: boolean; preventDefault: () => void }) {
    const by = event.shiftKey ? 0.1 : 0.02
    const moves: Readonly<Record<string, [string, number]>> = {
      ArrowLeft: [ENERGY_DIAL, -by],
      ArrowRight: [ENERGY_DIAL, by],
      ArrowDown: [TONE_DIAL, -by],
      ArrowUp: [TONE_DIAL, by],
    }
    const move = moves[event.key]
    if (!move) return
    event.preventDefault()
    rig.dial(move[0], (move[0] === ENERGY_DIAL ? energy : tone) + move[1])
  }

  return (
    <div
      ref={ref}
      role="slider"
      tabIndex={0}
      aria-label="Energy and Tone"
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={Math.round(energy * 100)}
      aria-valuetext={`Energy ${percent(energy)}, Tone ${percent(tone)}`}
      className="al-deck__xy"
      data-testid="perform-pad"
      onPointerDown={(event) => {
        if (event.button !== 0) return
        held.current = event.pointerId
        try {
          event.currentTarget.setPointerCapture(event.pointerId)
        } catch {
          // No such pointer to hold (a press made by a script): its moves over the pad are enough.
        }
        put(event)
      }}
      onPointerMove={(event) => {
        if (held.current === event.pointerId) put(event)
      }}
      onPointerUp={() => (held.current = null)}
      onPointerCancel={() => (held.current = null)}
      onDoubleClick={() => {
        rig.dial(ENERGY_DIAL, 1)
        rig.dial(TONE_DIAL, 0.5)
      }}
      onKeyDown={step}
      {...infoProps(
        'Energy and Tone',
        'Two dials under one finger. Across is Energy: to the left the sounds leave one by one, at the right all of them are in. Up and down is Tone: the middle is the mix as it is, down closes a filter over it, up takes the low end away. A double click, or Delete with the keys on it, puts both back at rest. The arrow keys move it.',
      )}
    >
      <i className="al-deck__xy-rest" aria-hidden="true" />
      <span className="al-deck__xy-x" aria-hidden="true">
        Energy
      </span>
      <span className="al-deck__xy-y" aria-hidden="true">
        Tone
      </span>
      <i
        className="al-deck__puck"
        aria-hidden="true"
        style={{
          insetInlineStart: `calc(${inset}px + (100% - ${2 * inset}px) * ${energy})`,
          insetBlockStart: `calc(${inset}px + (100% - ${2 * inset}px) * ${1 - tone})`,
        }}
      />
    </div>
  )
}

interface SceneEditorProps {
  set: PerformSet
  scene: PerformScene
  index: number
  sounds: readonly DeckSound[]
  state: PerformSnapshot
  rig: PerformRig
  onChange: (next: PerformSet, label: string) => void
  onPick: (scene: string | null) => void
  /** Go to the scene as a press on its pad does: the page starts the sound first if it is off. */
  onGo: (scene: string) => void
}

/** The scene that is picked, in four blocks: what it is, what it brings in, the dials it sets, what follows it. */
function SceneEditor({ set, scene, index, sounds, state, rig, onChange, onPick, onGo }: SceneEditorProps) {
  const [name, setName] = useState(scene.name)
  useEffect(() => setName(scene.name), [scene.name])
  const put = (next: PerformScene, label: string) => onChange(withScene(set, next), label)
  const rule = scene.follow ?? null
  const number = index + 1

  /** The names the other scenes have: a scene is gone to by name from outside the page, so no two share one. */
  const otherNames = set.scenes.filter((other) => other.id !== scene.id).map((other) => other.name)

  // Esc puts the name back and leaves the field: the blur that follows it keeps nothing of what was typed.
  const leaving = useRef(false)

  function rename() {
    if (leaving.current) return
    const typed = name.trim()
    if (typed === '' || typed === scene.name) {
      setName(scene.name)
      return
    }
    const next = freeName(otherNames, typed)
    setName(next)
    put({ ...scene, name: next }, 'Rename scene')
  }

  function setRule(next: PerformFollow | null, label = 'Scene follow rule') {
    const { follow: _was, ...rest } = scene
    put(next ? { ...rest, follow: next } : rest, label)
  }

  function cycleSound(track: string) {
    const ride = scene.rides[track]
    const rides = { ...scene.rides }
    // In, then out, then left as it is.
    if (ride === undefined) rides[track] = 1
    else if (isIn(ride)) rides[track] = 0
    else delete rides[track]
    put({ ...scene, rides }, 'Scene sounds')
  }

  function duplicate() {
    const copyName = freeName([scene.name, ...otherNames], scene.name)
    const copy = { ...scene, id: sceneIdFor(set, copyName), name: copyName }
    onChange(moveScene(withScene(set, copy), copy.id, index + 1), 'Duplicate scene')
    onPick(copy.id)
  }

  function move(to: number) {
    onChange(moveScene(set, scene.id, to), 'Move scene')
    // Still the scene picked in its new place, also where it was only shown for being the first.
    onPick(scene.id)
  }

  return (
    <>
      <div className="al-deck__block al-deck__form al-deck__scene" data-testid="perform-scene-editor">
        <h3 className="al-deck__label">Scene {number}</h3>
        <label className="al-deck__field">
          <span>Name</span>
          <input
            value={name}
            onChange={(event) => setName(event.target.value)}
            onBlur={rename}
            onKeyDown={(event) => {
              // While a word of the name is being composed, Enter takes the word and Esc calls it off: the name goes on.
              if (event.nativeEvent.isComposing) return
              if (event.key === 'Enter') event.currentTarget.blur()
              if (event.key === 'Escape') {
                leaving.current = true
                setName(scene.name)
                event.currentTarget.blur()
                leaving.current = false
              }
            }}
            maxLength={40}
            className="al-field"
            data-testid="perform-scene-name"
            {...infoProps(
              'Scene name',
              'What the scene is called on its pad. A game goes to a scene by this name, so a name that says where in the game it belongs is worth having.',
            )}
          />
        </label>
        <div className="al-deck__field al-deck__field--choice">
          <span id="perform-scene-morph">Morph over</span>
          <div className="al-deck__row" role="radiogroup" aria-labelledby="perform-scene-morph">
            <button
              type="button"
              role="radio"
              aria-checked={scene.morphBars === undefined}
              onClick={() => {
                const { morphBars: _own, ...rest } = scene
                put(rest, 'Scene morph')
              }}
              className={`al-cell ${scene.morphBars === undefined ? 'al-cell--on' : ''}`}
              data-testid="perform-scene-morph-set"
              {...infoProps(
                'Morph: as the set',
                `This scene comes in as the head of the deck says: ${morphWords(set.morphBars)} now.`,
              )}
            >
              Set
            </button>
            {MORPH_CHOICES.map((bars) => (
              <button
                key={bars}
                type="button"
                role="radio"
                aria-checked={scene.morphBars === bars}
                aria-label={bars === 0 ? 'No morph' : `${bars} ${bars === 1 ? 'bar' : 'bars'}`}
                onClick={() => put({ ...scene, morphBars: bars }, 'Scene morph')}
                className={`al-cell al-deck__num ${scene.morphBars === bars ? 'al-cell--on' : ''}`}
                data-testid={`perform-scene-morph-${bars}`}
                {...infoProps(
                  bars === 0 ? 'Morph: cut' : `Morph over ${bars} ${bars === 1 ? 'bar' : 'bars'}`,
                  `This scene comes in ${morphWords(bars)}, whatever the head of the deck says.`,
                )}
              >
                {bars === 0 ? 'Cut' : bars}
              </button>
            ))}
          </div>
        </div>
        <div className="al-deck__acts">
          <button
            type="button"
            onClick={() =>
              put({ ...rig.capture({ id: scene.id, name: scene.name }), ...optional(scene) }, 'Update scene')
            }
            className="al-cell"
            data-testid="perform-scene-update"
            {...infoProps(
              'Update from now',
              'Makes this scene what is sounding now: the sounds that are in and how far, and the three dials as they stand. Its name, its morph and what follows it stay.',
            )}
          >
            Update
          </button>
          <button
            type="button"
            onClick={duplicate}
            className="al-cell"
            data-testid="perform-scene-duplicate"
            {...infoProps('Duplicate', 'A copy of this scene, after it in the row: a place to start a variation from.')}
          >
            Duplicate
          </button>
          <button
            type="button"
            onClick={() => {
              onChange(withoutScene(set, scene.id), 'Delete scene')
              onPick(null)
            }}
            className="al-cell"
            data-testid="perform-scene-delete"
            {...infoProps(
              'Delete',
              'Takes this scene out of the set. A rule that went to it stays where it is instead. One undo step brings it back.',
            )}
          >
            Delete
          </button>
        </div>
        <div className="al-deck__acts">
          <button
            type="button"
            disabled={index <= 0}
            aria-label="Move the scene earlier"
            onClick={() => move(index - 1)}
            className="al-cell al-deck__num"
            data-testid="perform-scene-earlier"
            {...infoProps('Move earlier', 'Moves this scene one place towards the start of the row. Next and Previous in a follow rule go by this order, as do the keys and pads mapped to a place.')}
          >
            ‹
          </button>
          <button
            type="button"
            disabled={index >= set.scenes.length - 1}
            aria-label="Move the scene later"
            onClick={() => move(index + 1)}
            className="al-cell al-deck__num"
            data-testid="perform-scene-later"
            {...infoProps('Move later', 'Moves this scene one place towards the end of the row. Next and Previous in a follow rule go by this order, as do the keys and pads mapped to a place.')}
          >
            ›
          </button>
          <button
            type="button"
            onClick={() => onGo(scene.id)}
            className="al-cell"
            data-testid="perform-scene-go"
            {...infoProps('Go', `Goes to this scene ${lineWords(set.quantize)}, to hear it as it now is.`)}
          >
            Go
          </button>
        </div>
      </div>
      <div className="al-deck__block al-deck__sounds">
        <h3 className="al-deck__label">
          Sounds it sets
          <span>in, out, leaves</span>
        </h3>
        <div className="al-deck__grid al-deck__grid--two">
          {sounds.map((sound) => {
            const ride = scene.rides[sound.track]
            const stand = ride === undefined ? 'leaves' : isIn(ride) ? 'in' : 'out'
            return (
              <button
                key={sound.track}
                type="button"
                onClick={() => cycleSound(sound.track)}
                className={`al-cell al-pad al-pad--row ${stand === 'in' ? 'al-cell--on' : ''}`}
                aria-pressed={stand === 'in'}
                data-testid={`perform-scene-sound-${sound.sampleId ?? 'keys'}`}
                data-stand={stand}
                {...infoProps(
                  sound.name,
                  infoText(
                    { in: 'This scene brings it in.', out: 'This scene takes it out.', leaves: 'This scene leaves it as it is: in if it was in, out if it was out.' }[stand],
                    'A press goes round: in, out, leaves.',
                  ),
                )}
              >
                <i
                  className="al-pad__dot"
                  aria-hidden="true"
                  data-in={stand === 'in' ? '' : undefined}
                  style={{ color: sound.colour === null ? 'var(--lm-muted)' : `var(--lm-brush-${sound.colour})` }}
                />
                {sound.kind && <SoundIcon kind={sound.kind} className={`shrink-0 ${familyHueClass(sound.sampleId)}`} />}
                <span className="al-pad__name min-w-0 flex-1">{sound.name}</span>
                <span className="al-pad__sub">{{ in: 'In', out: 'Out', leaves: 'Leaves' }[stand]}</span>
              </button>
            )
          })}
        </div>
      </div>
      <div className="al-deck__block al-deck__form al-deck__sets">
        <h3 className="al-deck__label">Dials it sets</h3>
        {PERFORM_DIALS.map((dial) => {
          const value = scene.dials[dial.id]
          const sets = value !== undefined
          return (
            <div key={dial.id} className="al-deck__field">
              <span>{dial.name}</span>
              <input
                type="number"
                min={0}
                max={100}
                step={1}
                disabled={!sets}
                value={Math.round((value ?? state.dials[dial.id] ?? dial.rest) * 100)}
                onChange={(event) => {
                  const next = Math.min(100, Math.max(0, Number(event.target.value) || 0)) / 100
                  put({ ...scene, dials: { ...scene.dials, [dial.id]: next } }, 'Scene dials')
                }}
                aria-label={`${dial.name} in this scene`}
                className="al-field al-deck__value"
                data-testid={`perform-scene-dial-${dial.id}`}
                {...infoProps(
                  `${dial.name} in this scene`,
                  sets
                    ? `Where this scene puts ${dial.name}, from 0 to 100. It turns there over the scene's morph. ${NUMBER_DRAG_INFO}`
                    : `This scene leaves ${dial.name} where it is. Sets, beside it, has the scene put it somewhere.`,
                )}
              />
              <button
                type="button"
                aria-pressed={sets}
                onClick={() => {
                  const dials = { ...scene.dials }
                  if (sets) delete dials[dial.id]
                  else dials[dial.id] = state.dials[dial.id] ?? dial.rest
                  put({ ...scene, dials }, 'Scene dials')
                }}
                className={`al-cell ${sets ? 'al-cell--on' : ''}`}
                data-testid={`perform-scene-dial-sets-${dial.id}`}
                {...infoProps(
                  sets ? 'Sets' : 'Leaves',
                  sets
                    ? `This scene puts ${dial.name} where the field beside this says. A press has it leave the dial alone.`
                    : `This scene leaves ${dial.name} where a hand or a game last put it. A press has the scene set it, starting from where it stands now.`,
                )}
              >
                {sets ? 'Sets' : 'Leaves'}
              </button>
            </div>
          )
        })}
      </div>
      <div className="al-deck__block al-deck__form al-deck__then">
        <h3 className="al-deck__label">Then</h3>
        <div className="al-deck__field">
          <span>After</span>
          <input
            type="number"
            min={1}
            max={256}
            step={1}
            data-drag-px={6}
            disabled={!rule}
            value={rule ? followBars(rule) : followBars(DEFAULT_FOLLOW)}
            onChange={(event) => {
              if (!rule) return
              const bars = Math.min(256, Math.max(1, Math.round(Number(event.target.value) || 1)))
              setRule({ ...rule, after: { unit: 'bars', value: bars } })
            }}
            aria-label="Bars before the scene hands over"
            className="al-field al-deck__value"
            data-testid="perform-scene-after"
            {...infoProps(
              'After',
              'How many bars this scene plays before its rule is drawn, counted from the line it came in on. With Follow rules off nothing is drawn. Drag it up or down, or type it.',
            )}
          />
          <span className="al-deck__unit">bars</span>
          <button
            type="button"
            aria-pressed={!rule}
            onClick={() => setRule(rule ? null : DEFAULT_FOLLOW)}
            className={`al-cell ${rule ? '' : 'al-cell--on'}`}
            data-testid="perform-scene-never"
            {...infoProps(
              'Never',
              rule
                ? 'This scene hands over by its rule. A press takes the rule away: the scene then stays until another is pressed.'
                : 'This scene stays until another is pressed. A press gives it a rule: on to the next scene after eight bars, to change from there.',
            )}
          >
            Never
          </button>
        </div>
        <label className="al-deck__field">
          <span>Go to</span>
          <FollowTarget
            value={rule?.a ?? 'next'}
            disabled={!rule}
            set={set}
            scene={scene}
            testId="perform-scene-goto"
            info="Where this scene goes when its time is up, as often as the chance beside it says."
            onChange={(a) => rule && setRule({ ...rule, a })}
          />
          <input
            type="number"
            min={0}
            max={100}
            step={5}
            disabled={!rule}
            value={Math.round((rule?.chance ?? 1) * 100)}
            onChange={(event) => {
              if (!rule) return
              const chance = Math.min(100, Math.max(0, Number(event.target.value) || 0)) / 100
              setRule({ ...rule, chance })
            }}
            aria-label="Chance, in percent"
            className="al-field al-deck__value"
            data-testid="perform-scene-chance"
            {...infoProps(
              'Chance',
              'How often, in a hundred, the scene goes where Go to says. The rest of the time it goes where Or else says. The seed of the piece decides each draw. Drag it up or down, or type it.',
            )}
          />
          <span className="al-deck__unit">%</span>
        </label>
        <label className="al-deck__field">
          <span>Or else</span>
          <FollowTarget
            value={rule?.b ?? 'stay'}
            disabled={!rule || rule.chance >= 1}
            set={set}
            scene={scene}
            testId="perform-scene-else"
            info="Where this scene goes the rest of the time. Stay keeps it, and the rule is drawn again after the same number of bars."
            onChange={(b) => rule && setRule({ ...rule, b })}
          />
        </label>
      </div>
    </>
  )
}

/** What of a scene Update from now keeps: its morph and its rule. */
function optional(scene: PerformScene): Partial<PerformScene> {
  return {
    ...(scene.morphBars === undefined ? {} : { morphBars: scene.morphBars }),
    ...(scene.follow ? { follow: scene.follow } : {}),
  }
}

interface FollowTargetProps {
  value: PerformFollow['a']
  disabled: boolean
  set: PerformSet
  scene: PerformScene
  testId: string
  info: string
  onChange: (target: PerformFollow['a']) => void
}

function FollowTarget({ value, disabled, set, scene, testId, info, onChange }: FollowTargetProps) {
  const others = set.scenes.filter((other) => other.id !== scene.id)
  // A rule can name a scene that has since been deleted, or the scene itself: the music stays then, and the pad says
  // so. The list has no line for either and would show its first one, Next, so it shows Stay as well.
  const named = typeof value === 'string' || others.some((other) => other.id === value.scene)
  return (
    <select
      value={named ? followTargetKey(value) : 'stay'}
      disabled={disabled}
      onChange={(event) => onChange(followTargetOf(event.target.value))}
      className="al-field al-deck__select"
      data-testid={testId}
      {...infoProps(testId === 'perform-scene-goto' ? 'Go to' : 'Or else', info)}
    >
      {FOLLOW_TARGETS.map((target) => (
        <option key={target.value as string} value={target.value as string}>
          {target.label}
        </option>
      ))}
      {others.map((other) => (
        <option key={other.id} value={`scene:${other.id}`}>
          {other.name}
        </option>
      ))}
    </select>
  )
}
