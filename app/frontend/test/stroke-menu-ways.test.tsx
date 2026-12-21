// @vitest-environment jsdom
//
// The Way part of a stroke's menu: the ways the stroke can be played, family
// by family, with None and Another way over them, and How far, Order and
// Holds once a way is on. What is listed, and the sentence that stands in
// place of the list, is the model's answer (pages/live/stroke-ways.ts, which
// has its own tests): the menu shows it and asks for what is pressed. The
// page's part (the audio of the passes, the undo step, the line that passes)
// is in live-page-way.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES, type FactorySample } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { leaveMenuPartsOpen } from '@/pages/live/context-menu'
import { chordChoices, withChords, type StrokeChords } from '@/pages/live/stroke-chords'
import StrokeMenu from '@/pages/live/stroke-menu'
import { cellLabel, keptPlays, passCells, withStay } from '@/pages/live/stroke-passes'
import { DEFAULT_VARY } from '@/pages/live/stroke-variants'
import {
  WAY_HOLD_CHOICES,
  WAY_ORDERS,
  anotherWay,
  strokesGivenWay,
  wayChordsRefusal,
  wayFarCells,
  wayHoldsWords,
  wayName,
  wayNow,
  wayPassWord,
  wayShown,
  waysOffered,
  withWay,
  type WayAsk,
  type WaySounds,
} from '@/pages/live/stroke-ways'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

// The menu's parts, as a person leaves them who has opened each of them once.
beforeEach(() => leaveMenuPartsOpen(['chords', 'way', 'randomize', 'passes']))

const SEED = 7
const SOUNDS: WaySounds = { seed: SEED }

function laid(sample: FactorySample, over: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }), id: 'a', ...over }
}
const listedOn = (stroke: SampleRegion, sounds: WaySounds = SOUNDS): string[] => waysOffered(stroke, sounds).families.flatMap((family) => family.ways.map((way) => way.id))

/** A sound with ways of more than one family to list. */
const phrase = FACTORY_SAMPLES.find((each) => waysOffered(laid(each), SOUNDS).families.length >= 2 && chordChoices(each.id).length >= 2)!
/** One that no way has two different passes on. */
const still = FACTORY_SAMPLES.find((each) => listedOn(laid(each)).length === 0)
/** The stroke with a way on it, as the model sets it. */
function played(stroke: SampleRegion, ask: WayAsk, sounds: WaySounds = SOUNDS): SampleRegion {
  const { given, refused } = strokesGivenWay([stroke], [stroke.id], ask, sounds)
  if (!given[0]) throw new Error(refused[0]?.why ?? 'no way was given')
  return given[0]
}

interface Spies {
  onWay: ReturnType<typeof vi.fn<(ask: WayAsk) => void>>
  onChords: ReturnType<typeof vi.fn<(chords: StrokeChords | undefined) => void>>
  onRandom: ReturnType<typeof vi.fn<() => StrokeChords | undefined>>
}

/**
 * The menu over a stroke the test holds. With `takes` the stroke takes what
 * is asked at once, as the page does once the passes are made; without, an
 * ask stays an ask until "arrive" ends it, taken or not.
 */
function Harness({ stroke: first, sounds, takes, startsOnWay, spies, onEveryWay }: { stroke: SampleRegion; sounds: WaySounds; takes: boolean; startsOnWay: boolean; spies: Spies; onEveryWay?: () => void }) {
  const [held, setHeld] = useState(first)
  const [ended, setEnded] = useState(0)
  return (
    <div data-lm-theme="graphite">
      <StrokeMenu
        at={{ x: 100, y: 50 }}
        stroke={held}
        shift={0}
        seed={SEED}
        pass={0}
        onHearPass={() => {}}
        onStay={(pass) => {
          if (takes) setHeld((was) => withStay(was, pass ?? undefined))
        }}
        onAgain={() => {}}
        vary={DEFAULT_VARY}
        onVary={() => {}}
        onChance={() => {}}
        onReverse={() => {}}
        onQuantize={() => {}}
        onMute={() => {}}
        onDelete={() => {}}
        onChords={(chords) => {
          spies.onChords(chords)
          if (takes) setHeld((was) => withChords(was, chords))
        }}
        onRandom={() => spies.onRandom()}
        way={{ ...wayShown(held, sounds), asksEnded: ended }}
        onWay={(ask) => {
          spies.onWay(ask)
          if (!takes) return
          setHeld((was) => strokesGivenWay([was], [was.id], ask, sounds).given[0] ?? was)
          setEnded((count) => count + 1)
        }}
        startsOnWay={startsOnWay}
        onEveryWay={onEveryWay}
        onClose={() => {}}
      />
      <button type="button" data-testid="arrive" onClick={() => setEnded((count) => count + 1)}>
        arrive
      </button>
    </div>
  )
}

function setup(
  stroke: SampleRegion,
  { sounds = SOUNDS, takes = true, startsOnWay = false, onEveryWay }: { sounds?: WaySounds; takes?: boolean; startsOnWay?: boolean; onEveryWay?: () => void } = {},
) {
  const spies: Spies = { onWay: vi.fn(), onChords: vi.fn(), onRandom: vi.fn(() => undefined) }
  render(<Harness stroke={stroke} sounds={sounds} takes={takes} startsOnWay={startsOnWay} spies={spies} onEveryWay={onEveryWay} />)
  return spies
}

const part = () => screen.getByTestId('stroke-menu-way')
const cell = (id: string) => screen.getByTestId(`stroke-menu-way-${id}`) as HTMLButtonElement
const hasCell = (id: string) => screen.queryByTestId(`stroke-menu-way-${id}`) !== null
const lit = (id: string) => cell(id).getAttribute('aria-checked') === 'true'
const press = (id: string) => act(() => void fireEvent.click(cell(id)))
/** The cells of the part: all that is in it but the row that opens it. */
const buttons = () => [...part().querySelectorAll('button')].filter((each) => each.dataset.testid !== 'stroke-menu-way-fold')
/** The cells of the part that are lit, by what they say. */
const litCells = () => buttons().filter((each) => each.getAttribute('aria-checked') === 'true').map((each) => each.textContent)
const aside = () => screen.queryByTestId('stroke-menu-way-aside')?.textContent ?? null
const held = () => screen.queryByTestId('stroke-menu-way-held')?.textContent ?? null
const info = (id: string) => resolveInfo(cell(id))!

afterEach(cleanup)

describe('StrokeMenu, the ways a stroke can be played', () => {
  it('is about a sound with ways in more than one family, and one with none', () => {
    expect(phrase).toBeDefined()
    expect(waysOffered(laid(phrase), SOUNDS).families.length).toBeGreaterThanOrEqual(2)
  })

  it('stands after the chords, and lists the ways the model offers, each a row of its own under its family\'s line', () => {
    setup(laid(phrase))
    expect(part().previousElementSibling).toBe(screen.getByTestId('stroke-menu-chords'))
    const offered = waysOffered(laid(phrase), SOUNDS)
    expect(held()).toBeNull()
    // None stands first and is lit, with Another way beside it.
    expect(buttons().slice(0, 2).map((each) => each.textContent)).toEqual(['None', 'Another way'])
    expect(litCells()).toEqual(['None'])
    expect(aside()).toBe('none')
    // Each family that has a way is a line with its name, in the library's order, and under it its ways by their names.
    const families = [...part().querySelectorAll('[data-testid^="stroke-menu-way-family-"]')]
    expect(families.map((each) => each.querySelector('p')!.textContent)).toEqual(offered.families.map((family) => family.name))
    families.forEach((each, index) => {
      expect([...each.querySelectorAll('button')].map((way) => way.textContent)).toEqual(offered.families[index].ways.map((way) => way.name))
      // A way is a row to itself: it stands in the list and not in a row of cells.
      for (const way of each.querySelectorAll('button')) expect(way.parentElement).toBe(each)
    })
    // With no way on there is nothing to set further.
    expect(screen.queryByTestId('stroke-menu-way-far')).toBeNull()
    expect(screen.queryByTestId('stroke-menu-way-order')).toBeNull()
    expect(screen.queryByTestId('stroke-menu-way-holds')).toBeNull()
  })

  it('says every control in the info view, a way in the library\'s words and within 300 characters', () => {
    const stroke = played(laid(phrase), { way: listedOn(laid(phrase))[0] })
    setup(stroke)
    expect(undescribedControls(screen.getByTestId('stroke-menu'))).toEqual([])
    const offered = waysOffered(stroke, SOUNDS)
    for (const way of offered.families.flatMap((family) => family.ways)) {
      expect(info(way.id)).toEqual({ title: way.name, text: way.words })
    }
    for (const each of buttons()) {
      const said = resolveInfo(each)!
      expect(said.text.length, each.textContent ?? '').toBeGreaterThan(0)
      expect(said.text.length, each.textContent ?? '').toBeLessThanOrEqual(300)
      // A pass of a way is never a "take" on screen, and nothing a person reads has an em-dash.
      expect(said.text).not.toMatch(/\btakes?\b/i)
      expect(said.text).not.toContain('—')
    }
    for (const order of WAY_ORDERS) expect(info(`order-${order.id}`).text).toContain(order.words)
    for (const holds of WAY_HOLD_CHOICES) expect(info(`holds-${holds}`).text).toBe(wayHoldsWords(holds))
  })

  it('lights the way that is pressed at once, asks for it alone, and shows what the stroke then has', () => {
    const [first, second] = listedOn(laid(phrase))
    const spies = setup(laid(phrase))
    press(second)
    expect(spies.onWay.mock.calls).toEqual([[{ way: second }]])
    expect(litCells()).toContain(wayName(second))
    expect(lit('none')).toBe(false)
    // The stroke took it: the heading says the way and how many different passes it has.
    const now = played(laid(phrase), { way: second })
    expect(aside()).toBe(`${wayName(second)} · ${now.way!.takes} passes`)
    // In turn, each place one pass long.
    expect(lit('order-in-turn')).toBe(true)
    expect(lit('holds-1')).toBe(true)
    // The lit way pressed again asks for nothing.
    press(second)
    expect(spies.onWay).toHaveBeenCalledTimes(1)
    // Another way on a stroke that has one keeps the order and the length of a place: only the way is said.
    press('order-dealt')
    press('holds-4')
    press(first)
    expect(spies.onWay.mock.calls.slice(1)).toEqual([[{ order: 'dealt' }], [{ holds: 4 }], [{ way: first }]])
    expect(lit(first)).toBe(true)
    expect(lit('order-dealt')).toBe(true)
    expect(lit('holds-4')).toBe(true)
    // None takes it off, and is then lit alone.
    press('none')
    expect(spies.onWay.mock.calls.at(-1)).toEqual([{ way: null }])
    expect(litCells()).toEqual(['None'])
    expect(screen.queryByTestId('stroke-menu-way-holds')).toBeNull()
    press('none')
    expect(spies.onWay).toHaveBeenCalledTimes(5)
  })

  it('goes through every listed way with Another way, never the one that is on', () => {
    const listed = listedOn(laid(phrase))
    const spies = setup(laid(phrase))
    const gone: string[] = []
    let on: string | undefined
    for (let presses = 0; presses < listed.length; presses += 1) {
      const next = anotherWay(listed, SEED, on)!
      press('another')
      expect(spies.onWay.mock.calls.at(-1)).toEqual([{ way: next }])
      expect(lit(next)).toBe(true)
      expect(next).not.toBe(on)
      gone.push(next)
      on = next
    }
    expect([...gone].sort()).toEqual([...listed].sort())
  })

  it('shows How far where the model has two amounts or more, the one that holds the stroke\'s lit, with four orders and four lengths', () => {
    // A way whose How far gives other passes at another amount, where there is one.
    const base = laid(phrase)
    const wide = listedOn(base).find((id) => wayFarCells(played(base, { way: id }), SOUNDS).length >= 2)
    expect(wide).toBeDefined()
    const stroke = played(base, { way: wide! })
    const cells = wayFarCells(stroke, SOUNDS)
    const spies = setup(stroke)
    const far = [...screen.getByTestId('stroke-menu-way-far').querySelectorAll('button')]
    expect(far.map((each) => each.textContent)).toEqual(cells.map((each) => `${each.far}%`))
    expect(far.filter((each) => each.getAttribute('aria-checked') === 'true').map((each) => each.textContent)).toEqual(
      cells.filter((each) => each.lit).map((each) => `${each.far}%`),
    )
    expect(cells.filter((each) => each.lit)).toHaveLength(1)
    const other = cells.find((each) => !each.lit)!
    press(`far-${other.far}`)
    expect(spies.onWay.mock.calls).toEqual([[{ far: other.far }]])
    expect(lit(`far-${other.far}`)).toBe(true)

    const orders = [...screen.getByTestId('stroke-menu-way-order').querySelectorAll('button'), ...screen.getByTestId('stroke-menu-way-order-more').querySelectorAll('button')]
    expect(orders.map((each) => each.textContent)).toEqual(['In turn', 'Dealt', 'Mostly stays', 'Grows'])
    expect([...screen.getByTestId('stroke-menu-way-holds').querySelectorAll('button')].map((each) => each.textContent)).toEqual(['1', '2', '4', '8'])
  })

  it('has no How far row for a way with one amount to offer, and lights no length the menu does not offer', () => {
    const base = laid(phrase)
    const narrow = listedOn(base).find((id) => wayFarCells(played(base, { way: id }), SOUNDS).length < 2)
    const stroke = played(base, { way: narrow ?? listedOn(base)[0], holds: 3 })
    setup(stroke)
    if (narrow) expect(screen.queryByTestId('stroke-menu-way-far')).toBeNull()
    expect(stroke.way!.holds).toBe(3)
    expect([...screen.getByTestId('stroke-menu-way-holds').querySelectorAll('button')].filter((each) => each.getAttribute('aria-checked') === 'true')).toEqual([])
  })

  it('goes back to what the stroke has when an ask ends and the stroke did not take it', () => {
    const [first, second] = listedOn(laid(phrase))
    const stroke = played(laid(phrase), { way: first })
    const spies = setup(stroke, { takes: false })
    press(second)
    // What was asked is lit, and the stroke's own amounts are not shown for a way it does not have.
    expect(lit(second)).toBe(true)
    expect(lit(first)).toBe(false)
    expect(screen.queryByTestId('stroke-menu-way-far')).toBeNull()
    // A length asked for meanwhile goes with the way that was asked: the stroke has neither yet.
    press('holds-2')
    expect(spies.onWay.mock.calls).toEqual([[{ way: second }], [{ way: second, holds: 2 }]])
    // The ask ended and the stroke is as it was: no cell is lit that it did not take.
    act(() => void fireEvent.click(screen.getByTestId('arrive')))
    expect(lit(first)).toBe(true)
    expect(lit(second)).toBe(false)
    expect(lit('holds-1')).toBe(true)
    expect(lit('holds-2')).toBe(false)
  })
})

describe('StrokeMenu, a stroke that no way can be picked for', () => {
  /** A stroke of audio: a file, a recording, a merged stroke. */
  const rain = (): SampleRegion => ({ ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 }), id: 'r' })
  const made = (): SampleRegion => ({
    ...createSampleRegion({ sampleId: MADE_SAMPLE_ID_BASE + 1, name: 'Made pad', url: madeSoundUrl(MADE_SAMPLE_ID_BASE + 1), startSec: 0, sourceDurationSec: 10 }),
    id: 'm',
  })
  /** A stroke of a factory sound this page has not got yet: its pack is still on its way. */
  const arriving = (): SampleRegion => ({
    ...createSampleRegion({ sampleId: phrase.id, name: 'Later', url: 'factory:not-here-yet', startSec: 0, sourceDurationSec: 10 }),
    id: 'l',
  })

  function sentence(stroke: SampleRegion, sounds: WaySounds = SOUNDS): string {
    setup(stroke, { sounds })
    const said = held()
    expect(said).toBe(waysOffered(stroke, sounds).why)
    // The sentence stands in place of the list: a stroke with no way has no cell here at all.
    expect(buttons()).toEqual([])
    expect(said).not.toContain('—')
    cleanup()
    return said!
  }

  it('says why in one sentence, with no cells: audio, chords in turn, a made sound on a remote, one made by hand', () => {
    expect(sentence(rain())).toBe('"Rain" is audio: only a sound with notes of its own can be played a way.')
    expect(sentence(laid(phrase, { chords: { steps: [0, chordChoices(phrase.id)[1]], every: 1 } }))).toContain('has chords in turn')
    // On a remote the made sounds are the main station's, and so are their notes: the sentence points there.
    expect(sentence(made())).toContain('on the main station')
    // Where the made sounds are kept and this one is not among them, or was made by hand.
    expect(sentence(made(), { seed: SEED, made: () => undefined })).toContain('no longer among the made sounds')
  })

  it('says a sound is still arriving where its notes are not here yet, and that no way can play it where none can', () => {
    const late = waysOffered(arriving(), SOUNDS).why
    if (late?.includes('still arriving')) expect(sentence(arriving())).toContain('still arriving')
    if (still) expect(sentence(laid(still))).toBe(waysOffered(laid(still), SOUNDS).why)
    if (still) expect(sentence(laid(still))).toContain(`No way can play "${still.name}"`)
    expect(late !== null || still !== undefined).toBe(true)
  })

  it('shows None and the stroke\'s own way, lit, where the stroke has a way that is not listed', () => {
    // A stroke of a made sound that was given its way on the main station, seen on a remote.
    const word = played(laid(phrase), { way: listedOn(laid(phrase))[0] }).way!
    const stroke = withWay(made(), word)
    const spies = setup(stroke, { takes: false })
    expect(held()).toContain('on the main station')
    expect(buttons().slice(0, 2).map((each) => each.textContent)).toEqual(['None', wayName(word.id)])
    expect(litCells()).toContain(wayName(word.id))
    expect(hasCell('another')).toBe(false)
    expect(aside()).toBe(wayName(word.id))
    // Its notes are not read here: the cell says so, and the order and the length can still be set from the word.
    expect(info(word.id).text).toContain('not read here')
    expect(screen.queryByTestId('stroke-menu-way-far')).toBeNull()
    press('order-grows')
    press('none')
    expect(spies.onWay.mock.calls).toEqual([[{ order: 'grows' }], [{ way: null }]])
  })

  it('says in the lit cell that the way has nothing different to play, where it has fewer than two passes now', () => {
    // A way kept on a stroke whose notes no longer give it two different passes: the sound no way plays, with a word.
    if (!still) return
    const word = played(laid(phrase), { way: listedOn(laid(phrase))[0] }).way!
    const stroke = withWay(laid(still), word)
    const now = wayNow(stroke, SOUNDS)
    expect(now?.passes).toBe(0)
    setup(stroke)
    expect(litCells()).toContain(wayName(word.id))
    expect(info(word.id).text).toBe(now!.why)
    expect(info(word.id).text).toContain('nothing different to play')
    expect(aside()).toBe(wayName(word.id))
  })
})

describe('StrokeMenu, the row that opens every way in the bottom bar', () => {
  it('ends the Way part where the page has the bar to open, also where no way can be picked, and says what it opens', () => {
    for (const stroke of [laid(phrase), { ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 }), id: 'r' }]) {
      const onEveryWay = vi.fn()
      setup(stroke, { onEveryWay })
      const row = screen.getByTestId('stroke-menu-way-every')
      expect(part().contains(row)).toBe(true)
      expect(buttons().at(-1)).toBe(row)
      expect(resolveInfo(row)?.text).toContain('Randomize there lists every way of playing with a picture of what it does')
      fireEvent.click(row)
      expect(onEveryWay).toHaveBeenCalledTimes(1)
      cleanup()
    }
  })

  it('is not there where the page gave no bar to open', () => {
    setup(laid(phrase))
    expect(screen.queryByTestId('stroke-menu-way-every')).toBeNull()
  })
})

describe('StrokeMenu, the chords of a stroke that is played a way', () => {
  it('holds a second chord and Random with the way\'s sentence, and still moves the one chord', () => {
    const stroke = played(laid(phrase), { way: listedOn(laid(phrase))[0] })
    const why = wayChordsRefusal(stroke, { steps: [0, 1], every: 1 })!
    const spies = setup(stroke, { takes: false })
    const add = screen.getByTestId('stroke-menu-turn-add') as HTMLButtonElement
    const random = screen.getByTestId('stroke-menu-chords-random') as HTMLButtonElement
    expect(add.disabled).toBe(true)
    expect(add.title).toBe(why)
    expect(random.disabled).toBe(true)
    expect(random.title).toBe(why)
    expect(why).toContain(wayName(stroke.way!.id))
    // One chord and a way go together: a chord of the key puts the stroke there.
    const step = chordChoices(phrase.id).find((each) => each !== 0)!
    act(() => void fireEvent.click(screen.getByTestId(`stroke-menu-chord-${step}`)))
    expect(spies.onChords).toHaveBeenCalledWith({ steps: [step], every: 1 })
    expect(spies.onRandom).not.toHaveBeenCalled()
  })

  it('has both to press on a stroke with no way', () => {
    setup(laid(phrase))
    expect((screen.getByTestId('stroke-menu-turn-add') as HTMLButtonElement).disabled).toBe(false)
    expect((screen.getByTestId('stroke-menu-chords-random') as HTMLButtonElement).disabled).toBe(false)
  })
})

describe('StrokeMenu, opened on its Way part', () => {
  it('has the keyboard on the part\'s lit cell once the menu is placed, and the arrows go on from there', async () => {
    const stroke = played(laid(phrase), { way: listedOn(laid(phrase))[1] })
    setup(stroke, { startsOnWay: true })
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, 30))))
    expect(document.activeElement).toBe(cell(stroke.way!.id))
    const all = buttons()
    fireEvent.keyDown(document.activeElement!, { key: 'ArrowDown' })
    expect(document.activeElement).toBe(all[all.indexOf(cell(stroke.way!.id)) + 1])
  })

  it('has it on None where no way is on, on the menu where the part is a sentence, and on the menu when opened as ever', async () => {
    setup(laid(phrase), { startsOnWay: true })
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, 30))))
    expect(document.activeElement).toBe(cell('none'))
    cleanup()

    const rain: SampleRegion = { ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 }), id: 'r' }
    setup(rain, { startsOnWay: true })
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, 30))))
    expect(document.activeElement).toBe(screen.getByTestId('stroke-menu'))
    cleanup()

    setup(laid(phrase))
    await act(async () => void (await new Promise((resolve) => setTimeout(resolve, 30))))
    expect(document.activeElement).toBe(screen.getByTestId('stroke-menu'))
  })
})

describe('StrokeMenu, the passes of a stroke that is played a way', () => {
  /** A sound with a way that has three different passes or more on it, and that way. */
  const [sound, long] = FACTORY_SAMPLES.flatMap((each) => {
    const way = waysOffered(laid(each), SOUNDS).families.flatMap((family) => family.ways).find((choice) => choice.passes >= 3)
    return way ? [[each, way] as const] : []
  })[0]
  const passLabels = () => [...screen.getByTestId('stroke-menu-pass-cells').querySelectorAll('button')].map((each) => each.textContent)
  const passesAside = () => screen.queryByTestId('stroke-menu-passes-aside')?.textContent ?? null
  const passButton = (id: string | number) => screen.getByTestId(`stroke-menu-pass-${id}`) as HTMLButtonElement
  const pressPass = (id: string | number) => act(() => void fireEvent.click(passButton(id)))

  it('names each pass by which of the way\'s different passes it plays, in the cells and in the info view', () => {
    const stroke = played(laid(sound), { way: long.id })
    setup(stroke)
    const cells = passCells(stroke, 0, SEED)
    expect(cells.length).toBeGreaterThanOrEqual(3)
    expect(passLabels()).toEqual(cells.map((each) => cellLabel(each, stroke.sampleId, 0)))
    expect(passLabels()[0]).toBe(`1 ${wayPassWord(cells[0].which!)}`)
    expect(resolveInfo(passButton(1))!.text).toContain('of the different passes its way gives it')
    expect(resolveInfo(passButton(1))!.text).not.toMatch(/\btakes?\b/i)
    expect(passesAside()).toBe('pass 1')
    expect(undescribedControls(screen.getByTestId('stroke-menu'))).toEqual([])
  })

  it('stays on the picked pass, keeps it under another order, and no longer stays once the way is off', () => {
    const stroke = played(laid(sound), { way: long.id })
    const word = wayPassWord(passCells(stroke, 0, SEED)[2].which!)
    setup(stroke)
    pressPass(3)
    pressPass('stay')
    expect(passButton('stay').getAttribute('aria-checked')).toBe('true')
    expect(passesAside()).toBe(`stays on the ${word}`)
    press('order-dealt')
    expect(lit('order-dealt')).toBe(true)
    expect(passesAside()).toBe(`stays on the ${word}`)
    expect(passButton('stay').getAttribute('aria-checked')).toBe('true')
    press('none')
    expect(passLabels()).toEqual(['every pass'])
    expect(passesAside()).toBe('all the same')
    expect(passButton('stay').getAttribute('aria-checked')).toBe('false')
    expect(undescribedControls(screen.getByTestId('stroke-menu'))).toEqual([])
  })

  it('is the stroke the model keeps: the one audio of the kept pass', () => {
    const stroke = withStay(played(laid(sound), { way: long.id }), 2)
    expect(keptPlays(stroke)!.which).toBe(passCells(stroke, 0, SEED)[2].which)
  })
})
