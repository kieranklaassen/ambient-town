// The Way part of Randomize in the bottom bar (`randomize-block.tsx`): the
// way the selected stroke is played (`stroke-ways.ts`), set where a stroke's
// settings are looked for. It has what the Way part of the stroke's menu has
// (`stroke-menu.tsx`): None, Another way, How far, Order and Holds. And it
// has the room the menu has not: every way of the library's table is listed,
// each with a picture of what it does (`way-pictures.ts`). The ways a press
// sets stand first, under a heading that counts them, so that what can be
// pressed is seen at once; the ways that have nothing to play on this
// stroke's notes follow, held, under what each lacks in words
// (`waysByPress`). A held sound of one note or two is lent notes of its
// key, so that its ways have a chord to deal, and the line over the list
// says so. Where no way can play the sound, that line says why, and that a
// sound with a pip on its row in the list is one a way can play. Over the
// list the stroke's own way is drawn on the stroke's own notes, a picture
// for each of its different passes as its pips stand, the one that sounds
// lit. A press keeps the row that is on in sight (`row-in-view.ts`). A row
// pointed at or come to by the keys is drawn there too, at that size, in place
// of the stroke's own way and of the line that says what to press: so what a
// way does can be read before it is pressed, and the list keeps every row it
// had. Both stand in one place, which is as tall as the taller of them, so
// that nothing moves under the pointer as it goes down the list.

import { Dropdown, Group, Hint, infoProps, infoText, PlainAction } from '@kieranklaassen/live-mix/react'
import { memo, useCallback, useEffect, useRef, useState } from 'react'

import { useListFade } from './list-fade'
import { useRoom } from './part-room'
import { useRowInView } from './row-in-view'
import { LENT_WORDS, NOT_FOR_STROKE, reasonOf, WAY_HOLD_CHOICES, WAY_ORDERS, wayHoldsWords, wayName, wayPassWord, wayRow, waysByPress, type WayAsk, type WayListed } from './stroke-ways'
import type { SampleRegion } from './timeline-model'
import { useWayDraft, type StrokeWayShown } from './use-way-draft'
import WayPicture from './way-picture'
import { wayExamplePictures, type PassPicture } from './way-pictures'

/** What the page hands down for the way the selected stroke is played. */
export interface RandomizeWay {
  /** The selected stroke. */
  stroke: Pick<SampleRegion, 'id' | 'name' | 'way'>
  /** What the model says of its way (`wayShown`), and how many asks for it have ended. */
  shown: StrokeWayShown
  /** The piece's seed: Another way goes through the listed ways in an order drawn from it. */
  seed: number
  /** The stroke's own way drawn on its own notes, a picture for each different pass as its pips stand; null with no way, and where its notes are not here. */
  passes: readonly PassPicture[] | null
  /** Every way the stroke can be given drawn on the stroke's own notes, by the way's id (`strokeListPictures`): a way not in it is drawn on a few notes written for the list. */
  here: ReadonlyMap<string, readonly PassPicture[]>
  /** Which of its different passes sounds now, from 0 as the pips stand; null with no way in force. */
  sounding: number | null
  /** The stroke's way as it is now to be (`WayAsk`): `way: null` takes it off. */
  onWay: (ask: WayAsk) => void
}

/** What every pass means here, said once where an order or a length is explained. */
const PASS_NOTE = 'A pass is one time round the stroke\'s lane.'

/** A pass of the stroke's own way as it is drawn over the list, in pixels, where the line has the room. */
const NOW_WIDE = 40
/**
 * A pass is drawn no narrower than this: narrower, its notes say nothing at
 * all, so a line with less room than that wraps as it did before and gives
 * the list the shorter read. No bar is that narrow — the settings measure
 * about 170 pixels at the block's own floor, on a phone, and a way has at
 * most eight passes.
 */
const LEAST_PASS = 10
/**
 * The room that line is drawn at for its first paint and where nothing
 * reports a width (a test's page), before `useRoom` measures it. Upright it
 * is the settings over the list, 228 where the block has its own full width
 * and less as the block gives that width to the chain (`randomize-block.tsx`);
 * lying flat it is the column beside the list, which is 250 exactly, until
 * the block is too narrow for the two side by side and the settings stand
 * over the list at the whole part's width, which is more. Either way, the
 * room the line is drawn at is the measured one.
 */
export const SET_WIDE_SQUARE = 228
const SET_WIDE_FLAT = 250
/** The gap between two passes of a picture (`.al-way-picture`). */
const PASS_GAP = 2

/**
 * How wide one pass of the stroke's own way is drawn, where `room` pixels
 * hold `passes` of them: as wide as lets every pass stand in one line, since
 * a line that wraps costs the list a row of ways for nothing. Eight passes
 * are narrower than four, and none goes under `LEAST_PASS`.
 */
export function passWide(room: number, passes: number): number {
  return Math.max(LEAST_PASS, Math.min(NOW_WIDE, Math.floor((room - (passes - 1) * PASS_GAP) / passes)))
}

/** How many notes a sound is lent, in a word. */
const LENT_COUNT: readonly (string | undefined)[] = [undefined, 'one', 'two', 'three']

/** How a picture in the list is read, said where the list is explained. */
const PICTURE_NOTE = 'In a picture time runs left to right and pitch upward. A faint way is drawn on a few notes written for the list.'

/** Where to look for a sound a way can play, said where no way can play this one. */
const PIP_NOTE = 'A sound with a pip on its row in the list of sounds can be played a way.'

/** What the first press is, in the line over the list: the ways that can be pressed stand first there. */
const pressLine = (count: number): string => (count === 1 ? 'Press the way at the top of the list.' : `Press one of the ${count} ways at the top of the list.`)

interface WayPartProps extends RandomizeWay {
  /** The bar has the height for one column: the settings over the list. Left out, they stand beside it. */
  square?: boolean
}

export default function WayPart({ stroke, shown, seed, passes, here, sounding, onWay, square = false }: WayPartProps) {
  const { wayId, ownShown, order, holds, askedFar, next, aside, ask } = useWayDraft(stroke, shown, seed, onWay)
  const list = useRef<HTMLDivElement | null>(null)
  useListFade(list)
  // A press on a way gives its settings the room over the list: the row pressed
  // stays in sight, clear of the end the list fades. Another stroke's list
  // shows its top.
  useRowInView(list, { of: stroke.id, on: wayId })
  const set = useRef<HTMLDivElement | null>(null)
  const room = useRoom(set)
  const none = shown.all.why
  const lent = shown.all.lent
  const parts = waysByPress(shown.all, wayId)
  const farCells = wayId !== null && ownShown ? shown.far : []
  const farLit = askedFar ?? farCells.find((cell) => cell.lit)?.far
  const drawn = ownShown && passes && passes.length >= 2 ? passes : null
  // The way of the row pointed at or come to by the keys, and what that row
  // draws: its passes on the stroke's own notes where it has them, the few
  // notes written for the list where it has not. A way of one pass has no
  // picture written for the list at all (`wayExamplePictures`), and then the
  // line keeps what it had.
  const [pointed, setPointed] = useState<string | null>(null)
  // A press gives the settings of the way room over the list and the list
  // scrolls to the row that is on, so another row can come to stand under a
  // pointer that never moved, and the browser tells that row it is pointed
  // at: the way just set would be drawn over at once by a way nobody asked
  // for. So from a press until the pointer moves again, a row that says it is
  // pointed at is not taken at its word; a move, a key and the pointer
  // leaving the list are.
  const still = useRef(false)
  // The rows of another stroke are not pointed at: the part is not built anew
  // when the selection changes, and a row can be taken from under the pointer
  // without the pointer leaving it.
  useEffect(() => {
    setPointed(null)
    still.current = false
  }, [stroke.id])
  // The row of the way that is on is left to the stroke's own way below: a
  // way of `here` is drawn at its own default of how far it goes and at most
  // four passes of it are counted (`strokeListPictures`), where the stroke's
  // own picture is the true one, as its pips stand, with the pass that sounds
  // lit.
  const reads = pointed !== null && pointed !== wayId ? pointed : null
  // What that row draws, by the row's own test: the way on the stroke's own
  // notes where it can play them, a few notes written for the list where it
  // cannot. A way of one pass has no picture written for the list at all
  // (`wayExamplePictures`), and then the line keeps what it had.
  const pointedWay = reads === null ? undefined : shown.all.families.flatMap((family) => family.ways).find((way) => way.id === reads)
  const pointedOwn = reads !== null && pointedWay?.why === null ? here.get(reads) : undefined
  const pointedHere = pointedOwn && pointedOwn.length >= 2 ? pointedOwn : undefined
  const pointedDrawn = reads === null ? null : (pointedHere ?? wayExamplePictures(reads))
  const reading = pointedDrawn && pointedDrawn.length > 0 ? pointedDrawn : null
  const line = reading ?? drawn
  const nowWide = line ? passWide(room ?? (square ? SET_WIDE_SQUARE : SET_WIDE_FLAT), line.length) : NOW_WIDE
  // Every row is given the same press and the same point, so that a point
  // draws the line over the list and leaves the rows as they are: the list is
  // every way of the library, each with a picture of its own, and the pointer
  // goes down them.
  const asking = useRef(ask)
  useEffect(() => {
    asking.current = ask
  }, [ask])
  const pick = useCallback((id: string) => {
    still.current = true
    asking.current({ id })
  }, [])
  const point = useCallback((id: string | null, moved = false) => {
    if (moved) still.current = false
    else if (id !== null && still.current) return
    setPointed(id)
  }, [])
  return (
    <Group name="Way" note={aside} className="al-ways" data-square={square ? '' : undefined} data-testid="randomize-way">
      <div ref={set} className="al-ways__set">
        <div className="al-ways__line">
          <PlainAction
            onClick={() => {
              if (wayId !== null) ask({ id: null })
            }}
            data-on={wayId === null ? '' : undefined}
            aria-pressed={wayId === null}
            data-testid="randomize-way-none"
            {...infoProps('No way', 'Plays the selected stroke as written: the same notes on every pass of its lane. One undo step.')}
          >
            None
          </PlainAction>
          <PlainAction
            onClick={() => {
              if (next !== undefined) ask({ id: next })
            }}
            disabled={next === undefined}
            title={next === undefined ? (none ?? 'This stroke has no other way to be played: one way alone has two different passes on it.') : undefined}
            data-testid="randomize-way-another"
            {...infoProps(
              'Another way',
              next === undefined
                ? (none ?? 'This stroke has no other way to be played: one way alone has two different passes on it.')
                : 'Sets the next of the ways this stroke can be played, in an order drawn from the seed of the piece, and never the one that is on: pressed again and again it goes through them all. One undo step each.',
            )}
          >
            Another way
          </PlainAction>
        </div>
        {/* One place for what a way does: the stroke's own, or the one pointed at over it. It is as tall as the taller of the two, so a point moves nothing. */}
        <div className="al-ways__read">
          {line && (
            <span
              className="al-ways__now"
              data-pointed={reading ? '' : undefined}
              data-testid="randomize-way-now"
              {...infoProps(
                `${wayName(reading ? (reads ?? '') : (wayId ?? ''))}: its passes`,
                reading
                  ? infoText(
                      pointedHere
                        ? `What the selected stroke would play were the way pointed at set, one picture for each of its ${line.length} different passes.`
                        : `The way pointed at, drawn on a few notes written for the list: it has nothing of its own to play on this stroke's notes.`,
                      'Time runs left to right and pitch upward. A note in the accent is one the way wrote or moved, a faint one is a written note the pass leaves out.',
                      'A press on its row sets it.',
                    )
                  : infoText(
                      `What the selected stroke plays, one picture for each of its ${line.length} different passes, in the order of its pips: time runs left to right and pitch upward.`,
                      'A note in the accent is one the way wrote or moved, a faint one is a written note the pass leaves out.',
                      sounding === null ? '' : `The lit one, the ${wayPassWord(sounding)}, sounds now.`,
                      'A row pointed at in the list is drawn here instead.',
                    ),
              )}
            >
              <WayPicture passes={line} lit={reading ? null : sounding} width={nowWide} height={Math.round(nowWide * 0.7)} testId="randomize-way-passes" />
            </span>
          )}
          {none === null && wayId === null && lent === 0 && (
            <Hint data-testid="randomize-way-pick" {...infoProps('Way', infoText('A way plays the notes of the selected stroke by a rule, so that the passes of its lane differ in their notes. The ways that can play this stroke stand first in the list: the number is how many different passes, the picture those passes on its own notes.', PICTURE_NOTE))}>
              {pressLine(parts.can.length)} The stroke then plays its notes by that rule, another pass each time round.
            </Hint>
          )}
          {none === null && wayId === null && lent > 0 && (
            <Hint data-testid="randomize-way-pick" data-lent={lent} {...infoProps('Way', infoText('A way plays the notes of the selected stroke by a rule, so that the passes of its lane differ.', LENT_WORDS))}>
              {pressLine(parts.can.length)} "{stroke.name}" holds too few notes for a chord, so a way lends it {LENT_COUNT[lent] ?? lent} of its key.
            </Hint>
          )}
          {none !== null && wayId === null && (
            <Hint data-testid="randomize-way-held" data-of-sound={shown.all.ofSound ? '' : undefined} {...infoProps('Way', infoText(none, shown.all.ofSound ? PIP_NOTE : '', 'The list shows every way all the same, under what it needs of a sound.'))}>
              {none}
              {shown.all.ofSound ? ` ${PIP_NOTE}` : ''}
            </Hint>
          )}
        </div>
        {wayId !== null && (
          <div className="al-ways__choices">
            {farCells.length >= 2 && (
              <label className="al-ways__choice">
                <Hint>How far</Hint>
                <Dropdown
                  label="How far the way goes"
                  value={String(farLit ?? farCells[0].far)}
                  onChange={(event) => ask({ far: Number(event.target.value) })}
                  data-testid="randomize-way-far"
                  {...infoProps('How far', `${wayRow(wayId)?.far.words ?? 'How far the way goes.'} The passes are counted anew at another amount. One undo step.`)}
                >
                  {farCells.map((cell) => (
                    <option key={cell.far} value={String(cell.far)}>
                      {cell.far}%
                    </option>
                  ))}
                </Dropdown>
              </label>
            )}
            <label className="al-ways__choice">
              <Hint>Order</Hint>
              <Dropdown
                label="The order the different passes come in"
                value={order}
                onChange={(event) => {
                  const to = WAY_ORDERS.find((each) => each.id === event.target.value)
                  if (to && to.id !== order) ask({ order: to.id })
                }}
                data-testid="randomize-way-order"
                {...infoProps('Order', `${WAY_ORDERS.find((each) => each.id === order)?.words ?? ''} ${PASS_NOTE}`)}
              >
                {WAY_ORDERS.map((each) => (
                  <option key={each.id} value={each.id}>
                    {each.name}
                  </option>
                ))}
              </Dropdown>
            </label>
            <label className="al-ways__choice">
              <Hint>Holds</Hint>
              <Dropdown
                label="How many passes a place of the order lasts"
                value={String(holds)}
                onChange={(event) => {
                  const to = Number(event.target.value)
                  if (to !== holds) ask({ holds: to })
                }}
                data-testid="randomize-way-holds"
                {...infoProps('Holds', wayHoldsWords(holds))}
              >
                {(WAY_HOLD_CHOICES.includes(holds) ? WAY_HOLD_CHOICES : [...WAY_HOLD_CHOICES, holds].sort((a, b) => a - b)).map((each) => (
                  <option key={each} value={String(each)}>
                    {each === 1 ? '1 pass' : `${each} passes`}
                  </option>
                ))}
              </Dropdown>
            </label>
          </div>
        )}
      </div>
      <div ref={list} className="al-ways__list" onPointerLeave={() => point(null)} data-testid="randomize-way-list">
        {parts.can.length > 0 && (
          <div role="group" aria-label="Ways that can play this stroke" className="al-ways__part" data-testid="randomize-way-can">
            <span className="al-ways__part-name">
              Can play this stroke
              <span className="al-ways__part-count">{parts.can.length}</span>
            </span>
            {parts.can.map((each) => (
              <WayRowCell key={each.id} way={each} on={wayId === each.id} drawn={here.get(each.id)} forAll={false} onPick={pick} onPoint={point} />
            ))}
          </div>
        )}
        {parts.held.map((group) => (
          <div key={group.lacks} role="group" aria-label={group.lacks} className="al-ways__part" data-held="" data-testid="randomize-way-lacks">
            <span className="al-ways__part-name">{group.lacks}</span>
            {group.ways.map((each) => (
              <WayRowCell key={each.id} way={each} on={false} drawn={here.get(each.id)} forAll={group.lacks === NOT_FOR_STROKE} onPick={pick} onPoint={point} />
            ))}
          </div>
        ))}
      </div>
    </Group>
  )
}

/**
 * A way in the list: its picture, its name, and how many different passes it
 * has on the stroke; held where it has none. A way the stroke can be given is
 * drawn on the stroke's own notes, the others on a few notes written for the
 * list. Its tooltip has the whole reason it is held; its info text the
 * library's words for the way and the reason in a few words, since the two
 * together are what the Info view has room for; the heading it stands under
 * has the reason too. `forAll`: the reason is the same for every way, and
 * stands over the list. Pointed at, or come to by the keys, it says which way
 * it is (`onPoint`, and whether the pointer moved to it or the list moved
 * under the pointer), and the line over the list draws it large; a press says
 * so no longer, since the way it set is then the stroke's own and is drawn
 * there with the pass that sounds. Drawn again only where its own way changed,
 * so that going down the list draws that line and nothing else.
 */
const WayRowCell = memo(function WayRowCell({ way, on, drawn, forAll, onPick, onPoint }: { way: WayListed; on: boolean; drawn: readonly PassPicture[] | undefined; forAll: boolean; onPick: (id: string) => void; onPoint: (id: string | null, moved?: boolean) => void }) {
  const held = way.why !== null && !on
  const own = way.why === null && drawn !== undefined && drawn.length >= 2
  // "Rising has nothing different to play on "Pad": Needs a phrase." is "Needs a phrase." here: the row says which way and the bar which stroke.
  const reason = way.why === null ? null : forAll ? 'The line over the list says why.' : reasonOf(way.why)
  return (
    <button
      type="button"
      className="al-ways__row"
      aria-pressed={on}
      aria-disabled={held || undefined}
      data-on={on ? '' : undefined}
      title={held ? (way.why ?? undefined) : undefined}
      onPointerEnter={() => onPoint(way.id)}
      onPointerMove={() => onPoint(way.id, true)}
      onPointerLeave={() => onPoint(null)}
      onFocus={() => onPoint(way.id, true)}
      onBlur={() => onPoint(null)}
      onClick={() => {
        onPoint(null)
        if (!held && !on) onPick(way.id)
      }}
      data-testid={`randomize-way-${way.id}`}
      {...infoProps(
        way.name,
        infoText(
          way.words,
          reason === null ? `${way.passes} different passes here, as drawn. ${on ? 'It is played this way.' : 'A press sets it.'}` : `Not for this stroke. ${reason}`,
        ),
      )}
    >
      <WayPicture passes={own ? drawn : wayExamplePictures(way.id)} />
      <span className="al-ways__name">{way.name}</span>
      {way.why === null && <span className="al-ways__count">{way.passes}</span>}
    </button>
  )
})
