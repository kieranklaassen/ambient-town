import { useEffect, useRef, useState, type ReactNode } from 'react'

import { Choice, Dropdown, Fader, infoProps, infoText, MainAction, PlainAction, Row, Says, Tick, Well } from '@kieranklaassen/live-mix/react'


import RecordNote from './record-mode-note'
import { KeepAction, WAY_ICONS, type WayState } from './record-way'
import { DYNAMICS_RANGE_DB } from '@/audio/sing-expression'
import { HIT_BANDS } from '@/audio/sing-hits'
import type { SingListener, SingMode } from '@/audio/sing-listener'
import type { SingFeel } from '@/audio/sing-notes'
import { VOICE_SOURCE_LABELS, type VoiceRange, type VoiceSource } from '@/audio/voice-map'
import { VOWELS, VOWEL_IDS, isVowelId, vowelLabel, type VowelEnd } from '@/audio/vowel'
import { keyLine } from './info-keys'
import { secondsShort } from './time-text'
import { SING_GRIDS, singGridSec, type SingChange, type SingLearning, type SingPitch, type SingView } from './use-sing'
import { movesLine, type VoiceMoveShown } from './use-voice-map'

/** Sing, as the page holds it and the panel shows it. */
export interface SingTools {
  /** Sing is listening to the live input. */
  on: boolean
  /** The live input is being opened for it. */
  busy: boolean
  /** A second input device is playing in: Sing listens to that one alone. */
  second?: boolean
  mode: SingMode
  /** Voice: what each note is pulled to, and how far (0 to 1). */
  pitch: SingPitch
  pull: number
  /** Voice: the step a note waits for, as steps in a beat; 0 for none. Hits: the step a kept hit moves to. */
  grid: number
  hitGrid: number
  /** How far a note or a hit goes towards its step, 0 to 1. */
  tight: number
  /** Voice: how readily a turn of the voice is a new note. */
  feel: SingFeel
  /** Voice: how much the loudness of the voice counts in how loud a note plays, 0 to 1. */
  dynamics: number
  /** Voice: sung notes play the instrument; off, the voice only moves its knobs. */
  notes: boolean
  /** Voice: Keep keeps the voice itself too. */
  voice: boolean
  /** The two vowels the voice is placed between. */
  vowelFrom: VowelEnd
  vowelTo: VowelEnd
  /** Learn is waiting for the first vowel or the second; null while it is not learning. */
  learning: SingLearning
  /** The knobs the vowel and the loudness move. */
  moves: readonly VoiceMoveShown[]
  /** The source that is being given a knob: the next knob clicked is its. */
  picking: VoiceSource | null
  /** Why Sing was not switched on, or why Keep kept nothing; null when there is nothing to say. */
  note: string | null
  /** A Keep is waiting for a sound to die away, or landing. */
  keeping: boolean
  /** The piece's key, as it is said: "C major". */
  keyName: string
  /** What was heard, read each frame by the drawing. */
  view: SingView
  onChange: (on: boolean) => void
  /** Changes what Sing is set to: any of its parts. */
  onSet: (change: SingChange) => void
  onKeep: () => void
  onNoteDismiss: () => void
  /** Learns the two ends of the vowel from the voice, and stops learning. */
  onLearn: () => void
  onLearnCancel: () => void
  /** Starts giving a source a knob (the next knob clicked is its), or stops (null). */
  onPick: (source: VoiceSource | null) => void
  /** The part of its travel a knob is moved over. */
  onRange: (move: VoiceMoveShown, range: VoiceRange) => void
  /** Takes every knob off a source. */
  onUnmove: (source: VoiceSource) => void
  /** Puts a filter on the Keys and gives its frequency to the vowel. Left out where that cannot be done. */
  onFilter?: () => void
}

/** The three sides of what Sing is set to: one shows at a time. */
export type SingSide = 'notes' | 'feel' | 'moves'

const SIDES: readonly { id: SingSide; label: string; says: string; info: string }[] = [
  {
    id: 'notes',
    label: 'Notes',
    says: 'What is heard, and what is kept',
    info: 'What Sing listens for, what a sung note is pulled to, and what Keep keeps.',
  },
  {
    id: 'feel',
    label: 'Feel',
    says: 'How far notes are pulled',
    info: 'How much Sing tidies what you sing: how far each note is pulled to its key, whether it waits for a step of the beat, how readily a turn of the voice is a new note, and how much the loudness of your voice is in how loud a note plays.',
  },
  {
    id: 'moves',
    label: 'Moves',
    says: 'What your voice moves',
    info: 'Your voice as a hand on a wheel: the vowel you shape and how loud you sing each move the knobs they are given, on any effect or the mixer.',
  },
]

/** How readily a turn of the voice is a new note: the three there are, as cells and as a list. */
const FEELS: readonly { id: SingFeel; label: string; title: string; info: string }[] = [
  {
    id: 'quick',
    label: 'Quick',
    title: 'Quick: a note is found sooner, and a short turn is a note of its own',
    info: 'A note is found a little sooner and let go of sooner: a short ornament is a note of its own, and a slow slide is heard as steps. For a clear voice or a whistle and a fast line.',
  },
  {
    id: 'even',
    label: 'Even',
    title: 'Even: notes are found as they always were',
    info: 'A note begins once the pitch has stayed put for a moment, and vibrato is sung through. A turn shorter than a twentieth of a second is passed over.',
  },
  {
    id: 'steady',
    label: 'Steady',
    title: 'Steady: a note is held through a wide vibrato and an unsure pitch',
    info: 'A note is found later and held on to: a wide vibrato and a pitch that wobbles stay one note, where Even would flicker between two. Short turns are passed over, and a note begins a moment later.',
  },
]

/** Steps in a beat as a note's length: a beat is a quarter note. */
const GRID_NAMES: Readonly<Record<number, string>> = { 0: 'Free', 1: '1/4', 2: '1/8', 4: '1/16' }

const percent = (share: number) => `${Math.round(share * 100)}%`

/**
 * The part of a knob's travel a range dropdown offers: every tenth, and
 * where the range stands now. The value now is among them as it is, to the
 * last digit: a list whose value is none of its options shows its first.
 */
export function rangeSteps(now: number): number[] {
  const steps = Array.from({ length: 11 }, (_, index) => index / 10)
  // A tenth that would read as the value does is left out: two entries that read the same are one too many.
  return [...steps.filter((step) => rangeLabel(step) !== rangeLabel(now)), now].sort((a, b) => a - b)
}

/** A share of a knob's travel as it is listed: whole percents, and a tenth more where two would read the same. */
function rangeLabel(share: number): string {
  const hundredths = share * 100
  return Math.abs(hundredths - Math.round(hundredths)) < 0.05 ? percent(share) : `${hundredths.toFixed(1)}%`
}

interface SingBodyProps {
  /** Audio has started. */
  enabled: boolean
  /** What Voice plays: the instrument under the keys, by name. */
  instrument: string
  sing: SingTools
}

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

/** What Sing is doing now: at the head of its controls, and on its row in the list. */
export function singState(sing: SingTools): WayState {
  return {
    text: sing.busy ? 'Opening the input' : sing.on ? 'Listening' : 'Not listening',
    lit: sing.on,
    title: 'Sing, now',
    info: sing.on
      ? sing.mode === 'hits'
        ? 'Listening for mouth sounds: a thump, a knock, a hiss. Each one found is a tick in the drawing.'
        : 'Listening for one voice: a hum, a sung line, a whistle. Two notes at once have no single pitch and are not heard.'
      : 'Sing is off: nothing is listened to.',
  }
}

/**
 * How loud the voice is, or where its vowel stands, as a bar that fills from
 * the left. It moves every frame, so it is drawn straight onto the page from
 * what the listener holds, and React is not told. `data-value` says where it
 * stands, to two places, for whoever reads the page instead of seeing it.
 */
function Gauge({ view, on, source }: { view: SingView; on: boolean; source: VoiceSource }) {
  const ref = useRef<HTMLSpanElement>(null)
  const viewRef = useRef(view)
  viewRef.current = view

  useEffect(() => {
    const gauge = ref.current
    if (!gauge) return
    const put = (value: number | null) => {
      const shown = value === null ? '' : value.toFixed(2)
      if (gauge.dataset.value === shown) return
      gauge.dataset.value = shown
      gauge.style.setProperty('--al-gauge', String(value ?? 0))
    }
    if (!on || typeof requestAnimationFrame === 'undefined') {
      put(null)
      return
    }
    let frame = 0
    const draw = () => {
      const now = viewRef.current.read()
      if (now) put(source === 'vowel' ? now.listener.expression.vowel : now.listener.expression.loudness)
      frame = requestAnimationFrame(draw)
    }
    draw()
    return () => cancelAnimationFrame(frame)
  }, [on, source])

  return (
    <span
      ref={ref}
      className="al-way__gauge"
      aria-hidden="true"
      data-testid={`sing-${source}-meter`}
      data-value=""
      {...infoProps(
        source === 'vowel' ? 'Where your vowel stands' : 'How loud you are',
        source === 'vowel'
          ? 'Empty at the first of the two vowels, full at the second, and anywhere between as your mouth moves from one to the other. It holds where it was while you breathe.'
          : 'Empty with no voice, full for as loud as you have sung lately: the range follows your own voice, so a quiet microphone reaches the top too.',
      )}
    >
      <i />
    </span>
  )
}

/** One of the two vowels the voice is placed between, as a list to pick it from: the five vowels, and the voice's own once it was learned. */
function VowelPick({
  end,
  which,
  disabled,
  onChange,
}: {
  end: VowelEnd
  which: 'from' | 'to'
  disabled: boolean
  onChange: (end: VowelEnd) => void
}) {
  const learned = !isVowelId(end)
  return (
    <Dropdown
      label={which === 'from' ? 'The vowel a knob starts at' : 'The vowel a knob ends at'}
      value={learned ? 'own' : end}
      disabled={disabled}
      onChange={(event) => {
        if (isVowelId(event.target.value)) onChange(event.target.value)
      }}
      title={which === 'from' ? 'The vowel a knob starts at' : 'The vowel a knob ends at'}
      data-testid={`sing-vowel-${which}`}
      {...infoProps(
        which === 'from' ? 'First vowel' : 'Second vowel',
        infoText(
          which === 'from'
            ? 'The vowel at which a knob your vowel moves stands at the start of its range.'
            : 'The vowel at which a knob your vowel moves stands at the end of its range.',
          learned
            ? `Yours: learned from your voice (its two lowest resonances at ${Math.round(end.f1)} and ${Math.round(end.f2)} Hz). Picking a vowel from the list lets go of it.`
            : `${VOWELS[end].label}, as in "${VOWELS[end].as}". Learn takes the two from your own voice instead, which fits it better than any list.`,
        ),
      )}
    >
      {learned && <option value="own">{vowelLabel(end)}</option>}
      {VOWEL_IDS.map((id) => (
        <option key={id} value={id}>
          {VOWELS[id].label}
        </option>
      ))}
    </Dropdown>
  )
}

/**
 * Sing, in the Record panel: what it does in a sentence, the switch that
 * starts the listening with Keep beside it, what it is set to as rows on
 * three sides (Notes, Feel, Moves), what it hears drawn under them, and a
 * line that says what it plays.
 */
export default function SingBody({ enabled, instrument, sing }: SingBodyProps) {
  const {
    on,
    busy,
    second = false,
    mode,
    pitch,
    pull,
    grid,
    hitGrid,
    tight,
    feel,
    dynamics,
    notes,
    voice,
    vowelFrom,
    vowelTo,
    learning,
    moves,
    picking,
    note,
    keeping,
    keyName,
    view,
    onChange,
    onSet,
    onKeep,
    onNoteDismiss,
    onLearn,
    onLearnCancel,
    onPick,
    onRange,
    onUnmove,
    onFilter,
  } = sing
  const [side, setSide] = useState<SingSide>('notes')
  const hits = mode === 'hits'
  const hitStep = hitGrid > 0 ? singGridSec(hitGrid) : 0
  const step = grid > 0 ? singGridSec(grid) : 0
  const pulled = pitch === 'free' ? 1 : pull
  const where = pitch === 'key' ? keyName : 'the nearest key'
  const plays = hits
    ? `Slices of your voice, ${hitGrid > 0 ? `on the grid (${secondsShort(hitStep)})` : 'where they fell'}`
    : !notes
      ? 'No notes: your voice moves its knobs'
      : `${instrument}, ${pitch === 'key' ? `in ${keyName}` : pitch === 'keys' ? 'any key' : 'where you sing'}`
  const now = singState(sing)
  const shown = SIDES.find((one) => one.id === side)!

  /** A source's row on the Moves side: where it stands, the knob it moves, over what range, and the way to take it off. */
  const moveRow = (source: VoiceSource): ReactNode => {
    const own = moves.filter((move) => move.source === source)
    // A knob that is gone (its effect was removed) moves nothing: the row reads as it does with no knob,
    // and says that one waits, with the way to take it off.
    const first = own.find((move) => !move.gone)
    const lost = own.find((move) => move.gone)
    const line = movesLine(moves, source)
    const name = VOICE_SOURCE_LABELS[source]
    const what = source === 'vowel' ? 'your vowel' : 'how loud you sing'
    const waits = picking === source
    return (
      <Row
        name={source === 'vowel' ? 'Vowel' : 'Loud'}
        className="al-way__move"
        hint={
          hits
            ? 'For Voice'
            : waits
              ? 'Click a marked knob or fader. Esc leaves.'
              : first
                ? undefined
                : lost
                  ? `${lost.label} is gone`
                  : source === 'vowel'
                    ? 'Open your mouth'
                    : 'Sing louder'
        }
      >
        <Gauge view={view} on={on && !hits} source={source} />
        <PlainAction
          aria-pressed={waits}
          disabled={hits}
          title={waits ? 'Stop picking' : first ? `${name} moves ${line}: pick another knob for it as well` : `Give ${what} a knob to move`}
          onClick={() => onPick(waits ? null : source)}
          className="al-way__pick-knob"
          data-testid={`sing-move-${source}`}
          {...infoProps(
            first ? `${name} moves ${line}` : `${name}: pick a knob`,
            infoText(
              source === 'vowel'
                ? 'The vowel you shape moves the knob it is given, as a hand on a mod wheel would: at the first vowel the knob stands at the start of its range, at the second at the end, and between them as your mouth moves.'
                : 'How loud you sing moves the knob it is given: with no voice it stands at the start of its range, at your loudest at the end.',
              waits
                ? 'Picking: every knob and fader that can be moved is marked. Click one and it is this one\'s; buttons work as they always do. Esc, or this again, leaves.'
                : 'A press marks every knob and fader that can be moved: an effect\'s knobs, the instrument\'s, the mixer\'s faders and pans, the master, the reverb. Click one and it is this one\'s. It is moved from where it stands then to the top of its travel; the two lists beside it set another range.',
              first && 'A knob stays where your voice left it, and is saved there with the piece. Where your voice puts it is no step for undo: undo goes to the last thing done by hand.',
              hits && 'For Voice only: Hits follows no voice.',
            ),
          )}
        >
          {waits ? 'Click a knob' : (line ?? 'Pick a knob')}
        </PlainAction>
        {first && !waits && (
          <>
            {(['from', 'to'] as const).map((end) => (
              <Dropdown
                key={end}
                label={`${name}: where ${first.label} stands at the ${end === 'from' ? 'start' : 'end'}`}
                value={String(first.range[end])}
                onChange={(event) => onRange(first, { ...first.range, [end]: Number(event.target.value) })}
                title={`Where ${first.label} stands at the ${end === 'from' ? 'start' : 'end'}, as a share of its travel`}
                className="al-way__range"
                data-testid={`sing-move-${source}-${end}`}
                {...infoProps(
                  end === 'from' ? 'Range, from' : 'Range, to',
                  infoText(
                    source === 'vowel'
                      ? `Where ${first.label} stands at the ${end === 'from' ? 'first' : 'second'} vowel, as a share of its travel.`
                      : `Where ${first.label} stands ${end === 'from' ? 'with no voice' : 'at your loudest'}, as a share of its travel.`,
                    'With the second below the first the knob turns the other way.',
                  ),
                )}
              >
                {rangeSteps(first.range[end]).map((share) => (
                  <option key={share} value={String(share)}>
                    {rangeLabel(share)}
                  </option>
                ))}
              </Dropdown>
            ))}
            <PlainAction
              aria-label={`Take ${line} off ${name.toLowerCase()}`}
              title={`${name} moves nothing any more`}
              onClick={() => onUnmove(source)}
              className="al-way__off"
              data-testid={`sing-move-${source}-clear`}
              {...infoProps('Take it off', `${name} moves nothing any more. ${own.length === 1 ? 'The knob stays' : 'The knobs stay'} where your voice left ${own.length === 1 ? 'it' : 'them'}.`)}
            >
              ×
            </PlainAction>
          </>
        )}
        {!first && !waits && source === 'vowel' && onFilter && !hits && (
          <PlainAction
            disabled={!enabled}
            title={enabled ? 'Put a filter on the Keys and give its frequency to your vowel' : 'Audio has not started yet: click anywhere on the page once'}
            onClick={onFilter}
            className="al-sing__filter"
            data-testid="sing-filter"
            {...infoProps(
              'Add a filter',
              infoText(
                'Puts a low-pass filter at the end of the Keys\' effects, closed to a dark sound, and gives its frequency to your vowel: O is dark, and opening to A opens the filter. Undo takes the filter away again.',
                !enabled && 'Audio has not started yet: click anywhere on the page once, and the filter can be added.',
              ),
            )}
          >
            {/* On a phone held on its side the row has room for the one word. */}
            <span>
              <span className="al-sing__more">Add a </span>filter
            </span>
          </PlainAction>
        )}
        {!first && lost && !waits && (
          <PlainAction
            aria-label={`Forget ${lost.label}, which is gone`}
            title={`${lost.label} is not in the piece any more: forget it`}
            onClick={() => onUnmove(source)}
            className="al-way__off"
            data-testid={`sing-move-${source}-clear`}
            {...infoProps(
              'Forget it',
              infoText(
                `${name} was given ${lost.label}, which is not in the piece any more: its effect or its channel was removed. It waits: an undo that brings the knob back gives it to your voice again, and so does an effect added later that takes its place.`,
                'A press forgets it.',
              ),
            )}
          >
            ×
          </PlainAction>
        )}
      </Row>
    )
  }

  return (
    <div className="al-way al-sing" data-side={side} data-testid="sing-body">
      {side === 'notes' && (
        <Says>Hum, whistle or sing into the live input and the line plays the instrument under the keys. Make mouth sounds and they become percussion.</Says>
      )}
      <div className="al-way__acts">
        <MainAction
          icon={on ? WAY_ICONS.stop : WAY_ICONS.sing}
          tone={on ? 'fill' : 'line'}
          aria-pressed={on}
          disabled={!enabled || busy}
          title="Sing it in: listen to the live input for a sung line or for mouth percussion"
          onClick={() => onChange(!on)}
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
                    : 'With a second input device on (Second input, on the Live input block), Sing listens to that one alone.',
                ),
          )}
        >
          {on ? 'Stop' : 'Start listening'}
        </MainAction>
        {(on || busy) && (
          <span className="al-way__now" data-testid="sing-status" {...infoProps(now.title, now.info)}>
            <span className="min-w-0 truncate">
              {busy
                ? 'Opening the input'
                : second
                  ? hits
                    ? 'Boom, ka, tss · Second input'
                    : 'Sing into the Second input'
                  : hits
                    ? 'Boom, ka, tss'
                    : 'Hum, sing or whistle'}
            </span>
          </span>
        )}
        <KeepAction
          keeping={keeping}
          disabled={!enabled || keeping}
          title={hits ? 'Keep the hits as slices of your voice' : 'Keep the sung notes as the instrument played them'}
          onClick={onKeep}
          data-testid="sing-keep"
          {...infoProps(
            'Keep what was sung',
            infoText(
              hits
                ? 'Lays what was just sung on the field: each phrase of the last pass of the loop as a take of slices, one for each hit, where it was made. One undo step.'
                : 'Lays what was just sung on the field: each phrase of the last pass of the loop as a take of what the instrument played, where it was sung. One undo step.',
              hits
                ? 'Keep in the top bar keeps everything played instead, the voice as it came in.'
                : 'Keep in the top bar keeps everything played instead: the same notes, and the voice as it came in only with Keep my voice too on.',
              keyLine('transport.keep'),
            ),
          )}
        />
      </div>
      <div className="al-way__rows">
        <Row name="Set" hint={shown.says} className="al-sing__sides">
          <Choice
            label="Which of Sing's settings show"
            value={side}
            onChange={setSide}
            className="al-sing__side-cells"
            options={SIDES.map((one) => ({
              value: one.id,
              label: one.label,
              props: {
                title: `${one.label}: ${one.says.charAt(0).toLowerCase()}${one.says.slice(1)}`,
                'data-testid': `sing-side-${one.id}`,
                ...infoProps(one.label, one.info),
              },
            }))}
          />
          {/* Where three cells have no room (a low bar, a phone) the platform's own list picks the side. */}
          <Dropdown
            label="Which of Sing's settings show"
            value={side}
            onChange={(event) => setSide(event.target.value as SingSide)}
            className="al-sing__side-list"
            title="Which of Sing's settings show"
            data-testid="sing-side"
            {...infoProps('Settings', `${shown.label}: ${shown.info}`)}
          >
            {SIDES.map((one) => (
              <option key={one.id} value={one.id}>
                {one.label}
              </option>
            ))}
          </Dropdown>
        </Row>
        {side === 'notes' && (
          <>
            <Row name="Hears" hint={hits ? 'Mouth sounds become percussion' : 'What you sing becomes notes'}>
              <Choice
                label="What Sing hears"
                value={mode}
                onChange={(next) => onSet({ mode: next })}
                options={[
                  {
                    value: 'voice',
                    label: 'Voice',
                    props: {
                      title: 'Voice: what you sing becomes notes on the instrument',
                      'data-testid': 'sing-voice',
                      ...infoProps(
                        'Voice',
                        'What you hum, sing or whistle becomes notes: the pitch is followed as a thin line, and where it settles a note plays the instrument under the keys. A slide between two notes is nobody\'s note, and vibrato is sung through.',
                      ),
                    },
                  },
                  {
                    value: 'hits',
                    label: 'Hits',
                    props: {
                      title: 'Hits: mouth sounds become percussion cut from your own voice',
                      'data-testid': 'sing-hits-mode',
                      ...infoProps(
                        'Hits',
                        'Mouth sounds become percussion: each hit is found and sorted by its sound into low, middle and high. Kept, each is a short slice of your own voice at that moment, cut hard, with silence between: a thump rings longest, a hiss is a tick.',
                      ),
                    },
                  },
                ]}
              />
            </Row>
            {hits ? (
              <Row name="Hits" hint={hitGrid > 0 ? `Each hit moves to a step, ${secondsShort(hitStep)} apart` : 'Hits stay where they fell'}>
                <Choice
                  label="The grid a kept hit moves to"
                  value={hitGrid}
                  onChange={(next) => onSet({ hitGrid: next })}
                  options={[0, 2, 4].map((perBeat) => ({
                    value: perBeat,
                    label: GRID_NAMES[perBeat],
                    props: {
                      title: perBeat === 0 ? 'Free: hits stay where they fell' : `${GRID_NAMES[perBeat]}: move each hit onto a grid of ${GRID_NAMES[perBeat]} notes`,
                      // The finest grid is what the snap was when it was a switch: it keeps its name.
                      'data-testid': perBeat === 4 ? 'sing-snap' : `sing-hit-grid-${perBeat}`,
                      'data-neutral': perBeat === 0 ? '' : undefined,
                      ...infoProps(
                        perBeat === 0 ? 'Free' : `Grid, ${GRID_NAMES[perBeat]}`,
                        perBeat === 0
                          ? 'Kept hits stay where they fell.'
                          : `Each kept hit is moved to the nearest step of a grid of ${GRID_NAMES[perBeat]} notes, ${secondsShort(singGridSec(perBeat))} apart at this tempo. Tight, on the Feel side, says how far it goes: all the way, or part of it.`,
                      ),
                    },
                  }))}
                />
              </Row>
            ) : (
              <Row
                name="Notes"
                hint={
                  pitch === 'free'
                    ? 'Each note sounds where you sing it'
                    : pulled < 1
                      ? `${percent(pulled)} of the way ${pitch === 'key' ? `into ${keyName}` : 'to the nearest key'}`
                      : pitch === 'key'
                        ? `Every note lands in ${keyName}`
                        : 'The nearest key of the keyboard'
                }
              >
                <Choice
                  label="What a sung note is pulled to"
                  value={pitch}
                  onChange={(next) => onSet({ pitch: next })}
                  options={[
                    {
                      value: 'free',
                      label: 'Free',
                      props: {
                        title: 'Free: each note sounds where you sing it, between the keys too',
                        'data-testid': 'sing-pitch-free',
                        'data-neutral': '',
                        ...infoProps(
                          'Free',
                          'Each note sounds at the pitch you settle on, between two keys too: nothing is pulled. The pitch is taken when the note begins and held, so a slide is a new note once it has gone more than half a semitone. An instrument that is a hosted plug-in plays the nearest key.',
                        ),
                      },
                    },
                    {
                      value: 'keys',
                      label: 'Keys',
                      props: {
                        title: 'Keys: each note goes to the nearest key of the keyboard',
                        'data-testid': 'sing-pitch-keys',
                        ...infoProps('Keys', 'Each note is pulled to the nearest key of the keyboard, in the piece\'s key or not. Pull, on the Feel side, says how far.'),
                      },
                    },
                    {
                      value: 'key',
                      label: 'Key',
                      props: {
                        title: `Key: each note goes to the nearest note of the piece's key, ${keyName}`,
                        // What the snap was when it was a switch: it keeps its name.
                        'data-testid': 'sing-snap',
                        ...infoProps(
                          'Key',
                          `Each note is pulled to the nearest note of the piece's key, ${keyName}, set in the Play block of the Keys: a wrong note is not possible. Pull, on the Feel side, says how far.`,
                        ),
                      },
                    },
                  ]}
                />
              </Row>
            )}
            <Row name="Kept" hint={hits ? 'The hits are your voice already' : voice ? 'A take of your voice beside the notes' : 'Only what the instrument played'}>
              <Tick
                on={!hits && voice}
                onChange={() => onSet({ voice: !voice })}
                disabled={hits}
                title="Keep the voice itself too, as a take beside the notes"
                data-testid="sing-keep-voice"
                {...infoProps(
                  'Keep my voice too',
                  hits
                    ? 'For Voice only: in Hits what is kept is made of the voice already.'
                    : voice
                      ? 'On: the voice itself is kept too. Keep here lays it as a take of the input beside the notes, in the same step, and Keep and Record in the top bar take the microphone as ever. Off, the microphone is in no take while it plays the Keys: only what the instrument played is kept and recorded.'
                      : 'Off: while your voice plays the Keys the microphone itself is in no take. Keep, here and in the top bar, and Record take what the instrument played. On, the voice itself is kept too, as a take of the input beside the notes, and Record records the microphone.',
                )}
              >
                Keep my voice too
              </Tick>
            </Row>
          </>
        )}
        {side === 'feel' && (
          <>
            {!hits && (
              <Row name="Pull">
                <Fader
                  label="How far each note is pulled to its key"
                  orientation="horizontal"
                  hideLabel
                  value={pulled}
                  defaultValue={1}
                  min={0}
                  max={1}
                  step={0.01}
                  format={percent}
                  disabled={pitch === 'free'}
                  info={infoText(
                    `How far each sung note is pulled to ${where}: at 100% all the way, at 0% not at all, and between them part of the way, so a note keeps some of how you sang it.`,
                    pitch === 'free' ? 'Locked while Notes is Free: there is nothing to pull to.' : `Notes, on the Notes side, says what it is pulled to: now ${where}.`,
                  )}
                  onChange={(next) => onSet({ pull: next })}
                  data-testid="sing-pull"
                />
              </Row>
            )}
            {!hits && (
              <Row name="Time" hint={grid > 0 ? `Waits for a step of ${secondsShort(step)}` : 'Notes play as you sing'}>
                <Choice
                  label="The step a sung note waits for"
                  value={grid}
                  onChange={(next) => onSet({ grid: next })}
                  className="al-sing__grid-cells"
                  options={SING_GRIDS.map((perBeat) => ({
                    value: perBeat,
                    label: GRID_NAMES[perBeat],
                    props: {
                      title: perBeat === 0 ? 'Free: notes play when you sing them' : `${GRID_NAMES[perBeat]}: a note sung ahead of a step waits for it`,
                      'data-testid': `sing-grid-${perBeat}`,
                      'data-neutral': perBeat === 0 ? '' : undefined,
                      ...infoProps(
                        perBeat === 0 ? 'Time, free' : `Time, ${GRID_NAMES[perBeat]}`,
                        perBeat === 0
                          ? 'Notes play as soon as their pitch is known, and are kept where you sang them.'
                          : `While the piece plays, a note you sing a little ahead of a step of ${GRID_NAMES[perBeat]} notes (${secondsShort(singGridSec(perBeat))} apart at this tempo) waits for that step, so it is kept on it. A note sung after its step plays at once: what has been sung cannot be moved back. Tight says how far a note goes to its step.`,
                      ),
                    },
                  }))}
                />
                {/* Four cells a finger can press do not fit the narrow block: there the platform's own list picks the step. */}
                <Dropdown
                  label="The step a sung note waits for"
                  value={String(grid)}
                  onChange={(event) => {
                    const next = SING_GRIDS.find((perBeat) => String(perBeat) === event.target.value)
                    if (next !== undefined) onSet({ grid: next })
                  }}
                  className="al-sing__grid-list"
                  title="The step a sung note waits for"
                  data-testid="sing-grid"
                  {...infoProps(
                    'Time',
                    grid === 0
                      ? 'Free: notes play as soon as their pitch is known, and are kept where you sang them. With a step picked, a note sung a little ahead of it waits for it while the piece plays.'
                      : `While the piece plays, a note you sing a little ahead of a step of ${GRID_NAMES[grid]} notes (${secondsShort(step)} apart at this tempo) waits for that step, so it is kept on it. A note sung after its step plays at once: what has been sung cannot be moved back. Tight says how far a note goes to its step.`,
                  )}
                >
                  {SING_GRIDS.map((perBeat) => (
                    <option key={perBeat} value={String(perBeat)}>
                      {GRID_NAMES[perBeat]}
                    </option>
                  ))}
                </Dropdown>
              </Row>
            )}
            <Row name="Tight">
              <Fader
                label="How far a note or a hit goes to its step"
                orientation="horizontal"
                hideLabel
                value={tight}
                defaultValue={1}
                min={0}
                max={1}
                step={0.01}
                format={percent}
                disabled={hits ? hitGrid === 0 : grid === 0}
                info={infoText(
                  hits
                    ? 'How far each kept hit is moved to its step of the grid: at 100% all the way, at 50% half way, so the hits keep some of their own timing.'
                    : 'How far a sung note goes to the step it waits for: at 100% all the way, at 50% half way, so a line keeps some of its own timing.',
                  (hits ? hitGrid === 0 : grid === 0) &&
                    (hits ? 'Locked while Hits, on the Notes side, is Free: there is no grid to go to.' : 'Locked while Time is Free: there is no step to wait for.'),
                )}
                onChange={(next) => onSet({ tight: next })}
                data-testid="sing-tight"
              />
            </Row>
            {!hits && (
              <Row name="Follows" hint={feel === 'quick' ? 'Every turn of the voice' : feel === 'steady' ? 'Holds through a wobble' : 'Notes, not ornaments'}>
                <Choice
                  label="How readily a turn of the voice is a new note"
                  value={feel}
                  onChange={(next) => onSet({ feel: next })}
                  className="al-sing__feel-cells"
                  options={FEELS.map((one) => ({
                    value: one.id,
                    label: one.label,
                    props: { title: one.title, 'data-testid': `sing-feel-${one.id}`, ...infoProps(one.label, one.info) },
                  }))}
                />
                {/* On a phone held on its side the three cells have a line of their own to pay for: there a list picks one, beside Time's. */}
                <Dropdown
                  label="How readily a turn of the voice is a new note"
                  value={feel}
                  onChange={(event) => {
                    const next = FEELS.find((one) => one.id === event.target.value)
                    if (next) onSet({ feel: next.id })
                  }}
                  className="al-sing__feel-list"
                  title="How readily a turn of the voice is a new note"
                  data-testid="sing-feel"
                  {...infoProps('Follows', FEELS.find((one) => one.id === feel)?.info ?? '')}
                >
                  {FEELS.map((one) => (
                    <option key={one.id} value={one.id}>
                      {one.label}
                    </option>
                  ))}
                </Dropdown>
              </Row>
            )}
            {!hits && (
              <Row name="Loud">
                <Fader
                  label="How much the loudness of your voice is in how loud a note plays"
                  orientation="horizontal"
                  hideLabel
                  value={dynamics}
                  defaultValue={0.5}
                  min={0}
                  max={1}
                  step={0.01}
                  format={percent}
                  info={`How much the loudness of your voice is in how loud each note plays. At 0% every note is as loud as a key press. At 100% a note sung as softly as you sing plays ${DYNAMICS_RANGE_DB} dB softer than one sung at your loudest, and at 50% half of that. Loud and soft are measured against your own voice as it has been lately, not against the microphone.`}
                  onChange={(next) => onSet({ dynamics: next })}
                  data-testid="sing-dynamics"
                />
              </Row>
            )}
          </>
        )}
        {side === 'moves' && (
          <>
            {moveRow('vowel')}
            {moveRow('loudness')}
            <Row
              name="Vowels"
              className="al-way__ends-row"
              hint={
                hits
                  ? 'For Voice'
                  : learning === 'from'
                    ? 'Hold one vowel on a note'
                    : learning === 'to'
                      ? 'Now hold the other'
                      : `From ${vowelLabel(vowelFrom)} to ${vowelLabel(vowelTo)}`
              }
            >
              <VowelPick end={vowelFrom} which="from" disabled={hits || learning !== null} onChange={(end) => onSet({ vowelFrom: end })} />
              <VowelPick end={vowelTo} which="to" disabled={hits || learning !== null} onChange={(end) => onSet({ vowelTo: end })} />
              <PlainAction
                aria-pressed={learning !== null}
                disabled={hits}
                title={learning !== null ? 'Stop learning' : 'Learn the two vowels from your own voice: hold one, then the other'}
                onClick={() => (learning !== null ? onLearnCancel() : onLearn())}
                data-testid="sing-learn"
                {...infoProps(
                  'Learn',
                  infoText(
                    'Takes the two vowels from your own voice, with no hand needed: with Sing listening, press Learn, hold one vowel on a note for a moment, then the other. Each is taken as it is held, and a knob then goes from one to the other exactly as your mouth does.',
                    learning === 'from' && 'Waiting for the first vowel: hold it on one note.',
                    learning === 'to' && 'The first is taken. Waiting for the second: hold another vowel.',
                    'A vowel shows best on a low or middle note: very high up there is too little of it to read, and the knob holds where it was.',
                  ),
                )}
              >
                {learning !== null ? 'Stop' : 'Learn'}
              </PlainAction>
            </Row>
            <Row name="Plays" hint={hits ? 'For Voice' : notes ? 'Notes, and the knobs' : 'Only the knobs: play the keys yourself'}>
              <Tick
                on={!hits && notes}
                onChange={() => onSet({ notes: !notes })}
                disabled={hits}
                title="Sung notes play the instrument"
                data-testid="sing-notes-play"
                {...infoProps(
                  'Play notes',
                  hits
                    ? 'For Voice only.'
                    : notes
                      ? 'On: what you sing plays the instrument, and moves the knobs it was given. Off, your voice only moves the knobs: play the keys with your hands and shape the sound with your mouth.'
                      : 'Off: your voice plays no notes and only moves the knobs it was given, so the keys are for your hands and the sound for your mouth. On, what you sing plays the instrument too.',
                )}
              >
                Play notes
              </Tick>
            </Row>
          </>
        )}
      </div>
      <Well
        className="al-way__well"
        caption={
          on
            ? hits
              ? 'Each tick is a hit: hisses on top, knocks in the middle, thumps underneath.'
              : 'The thin line is your voice. Each bar is a note it played.'
            : hits
              ? 'What Sing hears shows here: a tick for each hit, in three lanes.'
              : 'What Sing hears shows here: your pitch as a line, the notes it plays as bars.'
        }
        data-testid="sing-display"
        {...infoProps(
          'What Sing hears',
          hits
            ? 'The last few seconds, newest at the right: a tick for each hit, in three lanes. Hisses on top, knocks in the middle, thumps underneath.'
            : 'The last few seconds, newest at the right: the thin line is the pitch as it went, higher notes higher, and the bars over it are the notes it settled into.',
        )}
      >
        <Heard view={view} on={on} />
      </Well>
      <p
        className="al-way__foot"
        data-testid="sing-plays"
        {...infoProps(
          'What it plays',
          hits
            ? 'Hits play slices of your own voice: what is kept is cut from what came in, with no instrument in it.'
            : 'Voice plays the instrument that is loaded under the keys, through its effects. Another instrument, picked in the chain of the Keys, is played from the next note on.',
        )}
      >
        <span className="al-way__foot-name">Plays</span>
        <span className="min-w-0 truncate">{plays}</span>
      </p>
      <RecordNote note={note} testId="sing-note" closes="Shuts this note and shows the controls it stands over again. The next press on Sing or Keep tries again." onDismiss={onNoteDismiss} />
    </div>
  )
}
