// Choosing a tuning, for the piece or for one instrument alone: the cell that
// shows the one there is, and the panel it opens. A column of kinds, the
// tunings with the shape of each, and beside them the one in hand: its
// picture, what one hears, a chord and a scale in it to listen to before it
// is taken, and the root it is set on (docs/tuning.md).

import { KEY_TUNING_LABELS, KEY_TUNING_NOTES, KEY_TUNING_SCALES, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { Dropdown, PlainAction, Tick, infoProps, infoText } from '@kieranklaassen/live-mix/react'
import { useEffect, useEffectEvent, useId, useMemo, useRef, useState } from 'react'

import type { Tunes } from '@/audio/own-tuning'
import { NOTE_NAMES, type ScaleLock } from '@/audio/play-tools'
import { tuningSteps, type TuningHeard, type TuningPhraseAsk } from '@/audio/tuning-phrase'

import { Matched, PlayCell } from './browser-list'
import { keysLine } from './info-keys'
import { searchRows } from './pick-search'
import {
  ActionCell,
  KindRail,
  PICKER_PHONE_WIDTH,
  PickGroup,
  PickerPanel,
  PickerSearch,
  StaysOpen,
  cursorStep,
  useRowInView,
} from './picker'
import { TUNING_KINDS, centsText, tunedSteps, tunesNote, tuningKind, tuningName, tuningScaleName } from './tuning-info'
import { TuningMark, TuningPicture } from './tuning-picture'

/** A tuning on a root; `root` null follows: the piece's stands on its key, an instrument's own on the piece's root. */
export interface TuningPick {
  tuning: KeyTuningId
  root: number | null
}

/** Hearing a tuning before it is taken. */
export interface TuningHearing {
  /** What it is heard on, by name; null where that is the plain tone and nothing else. */
  on: string | null
  /** The one sounding, and the one being made ready, by `tuningHeardId`. */
  playingId: string | null
  renderingId: string | null
  play: (ask: TuningPhraseAsk, plain: boolean) => void
  /** Has one ready before it is asked for. */
  warm: (ask: TuningPhraseAsk, plain: boolean) => void
  stop: () => void
}

/** What a chord or a scale in a tuning goes by among everything that can be heard before it is taken. */
export function tuningHeardId(ask: TuningPhraseAsk, plain: boolean): string {
  return `tuning:${ask.heard}:${ask.tuning}@${ask.root}:${ask.scale}:${plain ? 'plain' : 'instrument'}`
}

export interface TuningPickerProps {
  /** Whose tuning it is, in the panel's words: `null` is the piece's, a name is an instrument's or a sound's own. */
  of: string | null
  /** What is picked; null where an instrument follows the piece. */
  picked: TuningPick | null
  /** The piece's tuning on the root it stands on: what one that follows is in. */
  piece: { tuning: KeyTuningId; root: number }
  /** The key of the piece: the root the piece's tuning stands on by itself, and the scale one is heard in. */
  scale: ScaleLock
  /** What a tuning does to what is under it. Left out, it moves its notes. */
  tunes?: Tunes
  /** The tuning a sound was made in, where its recipe names one: with none of its own it is in that, and not in the piece's. */
  madeIn?: KeyTuningId
  /** It came with the preset that is loaded, and goes with it. */
  fromPreset?: boolean
  onPick: (next: TuningPick | null) => void
  /** Null where nothing can be heard: before audio runs, and on a remote. */
  hearing: TuningHearing | null
  /** How the cell looks: `list` as the lists beside it, `mark` with the shape of the tuning in it. */
  look?: 'list' | 'mark'
  /** Where the panel hangs: over the bar its cell is in, or under the cell. */
  hangs?: 'over-bar' | 'under'
  /** The cell's test id, which everything in the panel starts with too. */
  testId: string
  className?: string
}

/** Whose tuning a cell is of, and what it takes to choose it: the page makes one for each place there is. */
export type TuningChoice = Omit<TuningPickerProps, 'look' | 'hangs' | 'testId' | 'className'>

/** The row of an instrument that has no tuning of its own. */
const FOLLOW = 'follow'
type RowId = KeyTuningId | typeof FOLLOW

const SIZE = { width: 700, height: 560 } as const
const PHONE_HEIGHT = 720

interface Row {
  id: KeyTuningId
  kind: string
  name: string
  more: readonly string[]
}

const ROWS: readonly Row[] = TUNING_KINDS.flatMap((kind) =>
  kind.tunings.map((id) => ({ id, kind: kind.id, name: KEY_TUNING_LABELS[id], more: [kind.label, KEY_TUNING_NOTES[id].about] })),
)

const NO_STEPS: ReadonlySet<number> = new Set()

/** The keys above the root that sound now, while a phrase plays from its start. */
function useLitSteps(ask: TuningPhraseAsk, sounds: boolean): { lit: ReadonlySet<number>; line: number | null } {
  const [now, setNow] = useState<{ lit: ReadonlySet<number>; line: number | null }>({ lit: NO_STEPS, line: null })
  const key = JSON.stringify(ask)
  useEffect(() => {
    if (!sounds) return
    const steps = tuningSteps(JSON.parse(key) as TuningPhraseAsk)
    const turns = [...new Set(steps.flatMap(({ atSec, endSec }) => [atSec, endSec]))].sort((a, b) => a - b)
    const timers = turns.map((sec) =>
      window.setTimeout(() => {
        const on = steps.filter(({ atSec, endSec }) => atSec <= sec && endSec > sec)
        const over = on.filter(({ drone }) => !drone)
        // Of a chord no one note is told: it is heard as one.
        setNow({ lit: new Set(on.map(({ step }) => step)), line: over.length === 1 ? over[0].step : null })
      }, sec * 1000),
    )
    return () => {
      timers.forEach((timer) => window.clearTimeout(timer))
      setNow({ lit: NO_STEPS, line: null })
    }
  }, [key, sounds])
  return now
}

const rootWords = (root: number) => NOTE_NAMES[((root % 12) + 12) % 12]

export default function TuningPicker({
  of,
  picked,
  piece,
  scale,
  tunes = 'notes',
  madeIn,
  fromPreset = false,
  onPick,
  hearing,
  look = 'list',
  hangs = 'over-bar',
  testId,
  className = '',
}: TuningPickerProps) {
  const panelId = useId()
  const cellRef = useRef<HTMLButtonElement>(null)
  const searchRef = useRef<HTMLInputElement>(null)
  const listRef = useRef<HTMLDivElement>(null)
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [kind, setKind] = useState<string | null>(null)
  const [cursorId, setCursorId] = useState<RowId | null>(null)
  const [root, setRoot] = useState<number | null>(picked?.root ?? null)
  const [plain, setPlain] = useState(false)
  const [pointed, setPointed] = useState<number | null>(null)

  const own = of !== null
  const whose = of ?? 'the piece'
  /** What it is in now, followed or its own. */
  const now: TuningPick = picked ?? { tuning: madeIn ?? piece.tuning, root: null }
  /** What it is in with none of its own, and what that is called. */
  const home = { tuning: madeIn ?? piece.tuning, root: piece.root }
  const homeName = madeIn ? 'As it was made' : 'As the piece'
  /** The root a tuning stands on with none of its own. */
  const homeRoot = own ? piece.root : scale.root
  const nowRoot = now.root ?? homeRoot
  const usual = own ? picked === null : now.tuning === 'equal'

  const found = useMemo(() => searchRows(ROWS, query), [query])
  const counts = useMemo(() => {
    const by = new Map<string, number>()
    for (const row of found) by.set(row.kind, (by.get(row.kind) ?? 0) + 1)
    return by
  }, [found])
  const listed = kind === null ? found : found.filter((row) => row.kind === kind)
  // With a word typed the best answer leads; without one the kinds stand in their order.
  const groups = TUNING_KINDS.map((entry) => ({ kind: entry, rows: listed.filter((row) => row.kind === entry.id) }))
    .filter(({ rows }) => rows.length > 0)
    .sort((a, b) => (query.trim() ? listed.indexOf(a.rows[0]) - listed.indexOf(b.rows[0]) : 0))
  const follows = own && query.trim() === '' && kind === null
  const order: RowId[] = [...(follows ? [FOLLOW as RowId] : []), ...groups.flatMap(({ rows }) => rows.map(({ id }) => id))]
  const pickedId: RowId = picked ? picked.tuning : own ? FOLLOW : now.tuning
  const at = Math.max(0, cursorId === null ? order.indexOf(pickedId) : order.indexOf(cursorId))
  const cursor: RowId | undefined = order[at]
  const rowId = (id: RowId) => `${panelId}-${id}`
  const activeId = cursor && rowId(cursor)
  useRowInView(activeId, open)

  /** The tuning in hand as it would sound, and the root it stands on. */
  const shown: { tuning: KeyTuningId; root: number } =
    cursor === FOLLOW || cursor === undefined ? home : { tuning: cursor, root: root ?? homeRoot }
  const askOf = (heard: TuningHeard, tuning = shown.tuning, on = shown.root): TuningPhraseAsk => ({ heard, tuning, root: on, scale: scale.scale })
  const onPlain = plain || hearing?.on === null
  const idOf = (heard: TuningHeard) => tuningHeardId(askOf(heard), onPlain)
  const sounding = (['chord', 'scale'] as const).find((heard) => hearing?.playingId === idOf(heard)) ?? null
  const { lit, line } = useLitSteps(askOf(sounding ?? 'scale'), open && sounding !== null)

  // The one in hand is made ready to be heard: the panel is where it is listened to.
  const warm = useEffectEvent(() => {
    hearing?.warm(askOf('chord'), onPlain)
    hearing?.warm(askOf('scale'), onPlain)
  })
  const warmKey = open && cursor ? `${shown.tuning}@${shown.root}:${onPlain}` : null
  useEffect(() => {
    if (warmKey === null) return
    const timer = window.setTimeout(warm, 80)
    return () => window.clearTimeout(timer)
  }, [warmKey])

  const steps = useMemo(() => tunedSteps(shown.tuning, shown.root), [shown.tuning, shown.root])
  // The note that sounds is said as it goes by; the pointer asks for one by itself.
  const told = pointed ?? line
  const step = told === null ? null : steps[told]

  /** Whether taking what is in hand would change nothing. */
  const same =
    cursor === undefined ||
    (cursor === FOLLOW
      ? picked === null
      : cursor === pickedId && (cursor === 'equal' || (picked ? picked.root : now.root) === root))

  function openPanel() {
    setQuery('')
    setKind(null)
    setCursorId(null)
    setRoot(now.root)
    setPointed(null)
    setOpen(true)
  }

  function close() {
    // Only what was heard here is stopped: something else may be playing.
    if (hearing?.playingId?.startsWith('tuning:') || hearing?.renderingId?.startsWith('tuning:')) hearing.stop()
    setOpen(false)
  }

  function take(id: RowId | undefined, keepOpen: boolean) {
    if (id === undefined) return
    if (id === FOLLOW) {
      if (picked !== null) onPick(null)
    } else {
      const next: TuningPick = { tuning: id, root: id === 'equal' ? null : root }
      if (id !== pickedId || next.root !== now.root) onPick(next)
    }
    if (!keepOpen) close()
  }

  function play(heard: TuningHeard, tuning = shown.tuning, on = shown.root) {
    if (!hearing) return
    const ask = askOf(heard, tuning, on)
    const id = tuningHeardId(ask, onPlain)
    if (hearing.playingId === id || hearing.renderingId === id) hearing.stop()
    else hearing.play(ask, onPlain)
  }

  function search(value: string) {
    setQuery(value)
    const best = searchRows(ROWS, value).find((row) => kind === null || row.kind === kind)
    setCursorId(value.trim() ? (best?.id ?? null) : null)
    if (listRef.current) listRef.current.scrollTop = 0
  }

  const nowName = tuningName(now.tuning, now.root)
  const cellText = own && picked === null ? homeName : nowName
  const cellInfo = infoText(
    own
      ? picked === null
        ? `${whose} is in ${madeIn ? 'the tuning it was made in' : 'the tuning of the piece'}, ${tuningName(home.tuning, home.root)}${madeIn ? '' : ', and follows it'}. A press opens the list of tunings, to give ${whose} one of its own.`
        : `${whose} has a tuning of its own, ${tuningName(now.tuning, nowRoot)}${fromPreset ? ', which came with its preset and goes when another is loaded' : ''}. A press opens the list of tunings, where ${homeName} gives it up.`
      : `The piece is in ${tuningName(now.tuning, nowRoot)}. ${KEY_TUNING_NOTES[now.tuning].about} A press opens the list of tunings, where each can be heard before it is taken.`,
    own ? tunesNote(tunes, whose) : 'What has a tuning of its own keeps it.',
  )

  const said = cursor === FOLLOW ? madeIn ? `The tuning its recipe names, ${tuningName(home.tuning, home.root)}. It does not go along with the piece's.` : `Follows the tuning of the piece, which is ${tuningName(piece.tuning, piece.root)} now, and goes along when that changes.` : KEY_TUNING_NOTES[shown.tuning].about
  const laidScale = cursor !== FOLLOW ? KEY_TUNING_SCALES[shown.tuning] : undefined
  const scaleName = tuningScaleName(shown.tuning)
  const otherScale = laidScale !== undefined && laidScale !== scale.scale && scaleName !== null
  const fine = [
    otherScale &&
      (own
        ? `It lies on the keys of ${rootWords(shown.root)} ${scaleName?.toLowerCase()}. The scale of the piece stays as it is.`
        : cursor !== pickedId && `The piece goes to its scale, ${scaleName?.toLowerCase()}, in the same step.`),
    own ? tunesNote(tunes, whose) : null,
  ].filter((entry): entry is string => typeof entry === 'string')

  const name = cursor === FOLLOW ? homeName : KEY_TUNING_LABELS[shown.tuning]
  const action = same
    ? cursor === FOLLOW
      ? madeIn ? `${whose} is as it was made` : `${whose} follows the piece`
      : `${name} is on ${whose}`
    : cursor === FOLLOW
      ? madeIn ? 'Leave it as it was made' : 'Follow the piece'
      : cursor === pickedId
        ? `Set it on ${rootWords(shown.root)}`
        : `Tune ${whose} to ${name}`

  const hearCell = (heard: TuningHeard, label: string, info: string) => {
    const id = idOf(heard)
    const on = hearing?.playingId === id
    const rendering = hearing?.renderingId === id
    return (
      <PlainAction
        aria-pressed={on || rendering}
        onClick={() => play(heard)}
        className="al-tuning__hear"
        data-testid={`${testId}-hear-${heard}`}
        icon={
          <svg viewBox="0 0 10 10" width="9" height="9" aria-hidden="true" fill="currentColor">
            {on || rendering ? <rect x="1.5" y="1.5" width="7" height="7" rx="1" /> : <path d="M2 1L9 5L2 9Z" />}
          </svg>
        }
        {...infoProps(label, on ? 'Stops it. Nothing else changes.' : info)}
      >
        {label}
      </PlainAction>
    )
  }

  const row = (id: RowId) => {
    const tuning = id === FOLLOW ? home.tuning : id
    const label = id === FOLLOW ? homeName : KEY_TUNING_LABELS[id]
    const selected = id === cursor
    const loaded = id === pickedId
    const on = id === FOLLOW ? piece.root : (root ?? homeRoot)
    const heardId = tuningHeardId(askOf('chord', tuning, on), onPlain)
    const playing = hearing?.playingId === heardId
    const rendering = hearing?.renderingId === heardId
    return (
      <div
        key={id}
        id={rowId(id)}
        role="option"
        aria-selected={selected}
        title={`${label}. Click to see it, double-click to take it.`}
        onClick={() => setCursorId(id)}
        onDoubleClick={(event) => {
          if (!(event.target as HTMLElement).closest('button')) take(id, false)
        }}
        className={`al-pick__row al-tuning__row ${selected ? 'al-pick__row--cursor' : ''} ${loaded ? 'al-pick__row--loaded' : ''}`}
        data-testid={`${testId}-row-${id}`}
        {...infoProps(
          'Tuning',
          infoText(
            id === FOLLOW ? `${homeName}: ${whose} has no tuning of its own and is in ${madeIn ? 'the one it was made in' : 'the piece’s'}, ${KEY_TUNING_LABELS[home.tuning]}.` : `${label}. ${KEY_TUNING_NOTES[id].about}`,
            loaded ? `It is what ${whose} is in now.` : selected ? `Return takes it for ${whose}.` : `A click shows it on the right, a double-click takes it for ${whose}.`,
          ),
        )}
      >
        {hearing && (
          <PlayCell
            playing={playing || rendering}
            rendering={rendering}
            onClick={() => {
              setCursorId(id)
              play('chord', tuning, on)
            }}
            label={playing || rendering ? `Stop ${label}` : `Hear a chord in ${label}`}
            title={playing || rendering ? 'Stop' : `Hear a chord in ${label}, without taking it`}
            testId={`${testId}-play-${id}`}
            info={
              playing || rendering
                ? 'Stops it. Nothing else changes.'
                : `Plays a chord in ${label}, at the level the browser's previews have. The piece stays as it is, and the cursor goes to the row.`
            }
          />
        )}
        <span className="al-pick__name">
          <Matched text={label} query={id === FOLLOW ? '' : query} />
        </span>
        {loaded && <span className="al-pick__on">{own ? 'on' : 'in use'}</span>}
        <TuningMark tuning={tuning} />
      </div>
    )
  }

  const phone = typeof document !== 'undefined' && (document.documentElement.clientWidth || SIZE.width) < PICKER_PHONE_WIDTH

  return (
    <>
      <button
        ref={cellRef}
        type="button"
        aria-label={own ? `Tuning of ${whose}` : 'Tuning of the piece'}
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls={open ? panelId : undefined}
        onClick={() => (open ? close() : openPanel())}
        title={own ? `The tuning of ${whose}: ${picked === null ? tuningName(home.tuning, home.root) : cellText}` : `The tuning of the piece: ${cellText}`}
        className={`lm-dropdown al-tuning-cell ${className}`}
        // The usual is said quietly; any other is something this piece has.
        data-usual={usual || undefined}
        data-look={look}
        data-testid={testId}
        {...infoProps('Tuning', cellInfo)}
      >
        <span className="al-tuning-cell__name">{cellText}</span>
        {look === 'mark' && now.tuning !== 'equal' && <TuningMark tuning={now.tuning} />}
      </button>
      <PickerPanel
        open={open}
        anchorRef={cellRef}
        onClose={close}
        label={own ? `Tuning of ${whose}` : 'Tuning of the piece'}
        id={panelId}
        width={SIZE.width}
        height={phone ? PHONE_HEIGHT : SIZE.height}
        over={hangs === 'under' ? 'under' : 'bar'}
        searchRef={searchRef}
        onType={(char) => search(query + char)}
        onMove={(delta) => {
          const next = order[cursorStep(at, delta, order.length)]
          if (next) setCursorId(next)
        }}
        onEnter={(keepOpen) => take(cursor, keepOpen)}
        testId={`${testId}-panel`}
        info={infoProps(
          'Tunings',
          `Every tuning there is, by kind: the list with the shape of each, and on the right the one under the cursor with its picture, a chord and a scale to hear it in, and its root. Return takes it for ${whose}. Nothing changes until then. Escape or a press outside closes it.`,
        )}
      >
        <div className="al-pick__top">
          <PickerSearch
            inputRef={searchRef}
            value={query}
            onChange={search}
            placeholder="Search tunings"
            label="Search tunings"
            hint="Type a name, a kind or what it is for: drone, bells, organ. Up and down move, return takes."
            shown={listed.length}
            total={ROWS.length}
            controls={`${panelId}-list`}
            activeId={activeId}
            testId={`${testId}-search`}
            info={infoProps(
              'Search tunings',
              'Finds tunings as you type by their name, their kind and what is said of them: drone, bells, organ, maqam. Up and Down move the cursor, Return takes its row.',
            )}
            countInfo={infoProps('Count', 'How many tunings the search and the kind that is on leave, out of all there are.')}
          />
        </div>
        <div className="al-pick__body al-pick__body--tuning">
          <KindRail
            label="Kind of tuning"
            one="kind"
            many="tunings"
            kinds={TUNING_KINDS.map(({ id, label, short }) => ({ id, label, short, testId: `${testId}-kind-${id}` }))}
            counts={counts}
            on={kind}
            here={cursor && cursor !== FOLLOW ? tuningKind(cursor).id : undefined}
            onChange={(next) => {
              setKind(next)
              setCursorId(null)
              if (listRef.current) listRef.current.scrollTop = 0
            }}
          />
          <div
            ref={listRef}
            id={`${panelId}-list`}
            role="listbox"
            aria-label="Tunings"
            className="al-pick__list"
            tabIndex={-1}
            data-testid={`${testId}-list`}
            {...infoProps(
              'Tunings',
              infoText(
                'The tunings under their kinds. The small picture at a row’s end is the shape of it: twelve keys from the root up, each as far over or under the line as it lies above or below Equal.',
                keysLine('↑ / ↓'),
              ),
            )}
          >
            {follows && row(FOLLOW)}
            {groups.map(({ kind: group, rows }) => (
              <div key={group.id} role="group" aria-label={group.label}>
                <PickGroup label={group.label} testId={`${testId}-group-${group.id}`} info={infoProps(group.label, `Heads one kind of tuning: ${group.about}.`)} />
                {rows.map(({ id }) => row(id))}
              </div>
            ))}
            {order.length === 0 && (
              <p
                className="al-pick__line"
                data-testid={`${testId}-empty`}
                {...infoProps('Nothing to list', 'No tuning has every typed word in its name, its kind or what is said of it. Fewer letters find more, and a second press on a kind that is on brings the others back.')}
              >
                {`No tuning answers “${query.trim()}”.`}
              </p>
            )}
          </div>
          <div
            className="al-pick__detail al-tuning__detail"
            data-testid={`${testId}-detail`}
            {...infoProps('About the tuning', `The tuning the cursor is on, to look at and to hear before it is taken. Nothing here changes ${own ? whose : 'the piece'} until it is.`)}
          >
            {cursor && (
              <>
                <h4 className="al-pick__title al-tuning__title" data-testid={`${testId}-name`}>
                  <span className="min-w-0 truncate">{name}</span>
                </h4>
                <div
                  className="al-tuning__picture"
                  {...infoProps(
                    'Picture of the tuning',
                    'The twelve keys from the root up. Each dot stands as far over or under the middle line as its key lies above or below Equal, with the cents under it, and small distances are drawn larger than large ones. A key drawn faint is not one of the tuning’s own. What sounds lights up, and the pointer on a key says where it lies.',
                  )}
                >
                  <TuningPicture tuning={shown.tuning} root={shown.root} lit={lit} onPoint={setPointed} />
                  <p className="al-tuning__told" data-testid={`${testId}-told`}>
                    {step
                      ? step.step === 0
                        ? `${step.name} is the root`
                        : step.laid
                          ? `${step.name} lies ${step.written.replace(' c', ' cents')} over ${steps[0].name}${Math.round(step.cents) === 0 ? ', as in Equal' : `, ${centsText(step.cents)} from Equal`}`
                          : `${step.name} is not one of its keys`
                      : shown.tuning === 'by-ear'
                        ? 'Cents from Equal, over the root of each chord'
                        : 'Cents from Equal'}
                  </p>
                </div>
                <p className="al-pick__says al-tuning__says" data-testid={`${testId}-says`}>
                  {said}
                </p>
                <div className="al-tuning__choose">
                  {hearing && (
                    <div className="al-tuning__hears">
                      {hearCell(
                        'chord',
                        'Chord',
                        `Plays a chord in ${KEY_TUNING_LABELS[shown.tuning]} over ${rootWords(shown.root)}, without taking it: listen whether it stands still or beats. It plays at the level of the browser's previews.`,
                      )}
                      {hearCell(
                        'scale',
                        'Scale',
                        `Plays the keys of ${KEY_TUNING_LABELS[shown.tuning]} up and down over a low ${rootWords(shown.root)}, without taking it. The picture lights each as it sounds.`,
                      )}
                      {hearing.on !== null && (
                        <Tick
                          on={plain}
                          onChange={setPlain}
                          className="al-tuning__plain"
                          data-testid={`${testId}-plain`}
                          title={plain ? `Heard on a plain tone. Click to hear it on ${hearing.on}.` : `Heard on ${hearing.on}. Click to hear it on a plain tone.`}
                          {...infoProps(
                            'Plain tone',
                            plain
                              ? `On: the chord and the scale are heard on a plain held tone, where a wide third beats and a pure one stands still. Off, they are heard on ${hearing.on}.`
                              : `Off: the chord and the scale are heard on ${hearing.on}, dry. On, they are heard on a plain held tone, where a wide third beats and a pure one stands still.`,
                          )}
                        >
                          Plain tone
                        </Tick>
                      )}
                    </div>
                  )}
                  {cursor !== FOLLOW && cursor !== 'equal' && (
                    <div className="al-tuning__root">
                      <span aria-hidden="true">Root</span>
                      <Dropdown
                        label="Root of the tuning"
                        value={root ?? ''}
                        onChange={(event) => setRoot(event.target.value === '' ? null : Number(event.target.value))}
                        data-usual={root === null || undefined}
                        data-testid={`${testId}-root`}
                        {...infoProps(
                          'Root',
                          infoText(
                            `The note the tuning is built on: the picture starts there, and chords near it are the purest. ${own ? 'The piece’s, on top, goes along with the root the piece is tuned on.' : 'The key, on top, goes along with the key of the piece.'}`,
                            'It is taken with the tuning.',
                          ),
                        )}
                      >
                        <option value="">{own ? `${rootWords(homeRoot)}, the piece’s` : `${rootWords(homeRoot)}, the key`}</option>
                        {NOTE_NAMES.map((note, value) => (
                          <option key={note} value={value}>
                            {note}
                          </option>
                        ))}
                      </Dropdown>
                    </div>
                  )}
                </div>
                {fine.length > 0 && (
                  <p className="al-tuning__fine" data-testid={`${testId}-fine`} {...infoProps('Good to know', fine.join(' '))}>
                    {fine.join(' ')}
                  </p>
                )}
              </>
            )}
            <div className="al-pick__does">
              <ActionCell
                onClick={() => take(cursor, false)}
                disabled={same}
                title={same ? `${whose} is in it already` : `Take it for ${whose}, and close this`}
                testId={`${testId}-take`}
                info={infoProps(
                  'Take it',
                  infoText(
                    same
                      ? `${of ?? 'The piece'} is in it already, so there is nothing to take.`
                      : cursor === FOLLOW
                        ? `Gives up the tuning ${whose} has of its own: it is ${madeIn ? 'as it was made' : 'in the piece’s'} from here on. One undo takes it back.`
                        : own
                          ? `Gives ${whose} this tuning of its own. The piece and everything else in it stay as they are. One undo takes it back.`
                          : 'Puts the piece in this tuning: the keys, the chords, and every sound that plays notes and has no tuning of its own. One undo takes it back.',
                    !same && `${keysLine('Enter')} With Shift held the panel stays open.`,
                  ),
                )}
              >
                {action}
              </ActionCell>
              <StaysOpen
                info={infoProps('Take and keep open', infoText('Takes what the cursor is on and leaves the panel open, to try another after it.', keysLine('Shift+Enter')))}
              >
                takes and stays open
              </StaysOpen>
            </div>
          </div>
        </div>
      </PickerPanel>
    </>
  )
}
