// @vitest-environment jsdom
//
// The Way part of Randomize in the bottom bar (`pages/live/randomize-way.tsx`):
// every way of the library's table listed and drawn for the selected stroke,
// the ones a press sets first, the ones with nothing to play on it held under
// what they lack, and the settings of the way that is on. The same settings in a stroke's menu are in
// stroke-menu-ways.test.tsx, and the pictures in pages/live/way-pictures.test.ts.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { WAYS } from '@kieranklaassen/live-mix/dsp'
import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES, type FactorySample } from '@/audio/factory-sounds'
import RandomizeBlock from '@/pages/live/randomize-block'
import { passWide, SET_WIDE_SQUARE } from '@/pages/live/randomize-way'
import { DEFAULT_VARY } from '@/pages/live/stroke-variants'
import { LENT_WORDS, NOT_FOR_STROKE, reasonOf, strokesGivenWay, wayPassOnPass, waysByPress, wayShown, type WayAsk } from '@/pages/live/stroke-ways'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { strokeListPictures, strokeWayPictures } from '@/pages/live/way-pictures'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  vi.unstubAllGlobals()
})

const SEED = 7

function strokeOf(sample: FactorySample, id = 'a'): SampleRegion {
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }), id }
}
const shownOf = (stroke: SampleRegion) => wayShown(stroke, { seed: SEED })
const pickable = (stroke: SampleRegion) => shownOf(stroke).all.families.flatMap((family) => family.ways).filter((way) => way.why === null)

// A sound some ways can play and some cannot, with a way of three different passes or more.
const phrase = FACTORY_SAMPLES.find((sample) => {
  const ways = pickable(strokeOf(sample))
  return !sample.sound.loopCrossfadeSec && ways.length >= 2 && ways.length < WAYS.length && ways.some((way) => way.passes >= 3)
})!
// A sound no way can play.
const drone = FACTORY_SAMPLES.find((sample) => pickable(strokeOf(sample)).length === 0)!
// A sound of one held note: a way lends it a chord of its key, and the ways of a held chord play it.
const held = FACTORY_SAMPLES.find((sample) => sample.sound.loopCrossfadeSec && sample.sound.phrase.notes.length === 1 && shownOf(strokeOf(sample)).all.lent > 0)!

/** The block on a page that gives the stroke the way asked for at once, as the live page does once the passes are made. */
function Block({ start, onAsk, pass = 0 }: { start: SampleRegion; onAsk?: (ask: WayAsk) => void; pass?: number }) {
  const [stroke, setStroke] = useState(start)
  const [asksEnded, setAsksEnded] = useState(0)
  return (
    <div data-lm-theme="graphite">
      <RandomizeBlock
        amounts={DEFAULT_VARY}
        onChange={() => {}}
        onAgain={() => {}}
        sound={{ name: stroke.name, varies: true }}
        stroke={{ name: stroke.name, varies: true, chance: 1 }}
        onChance={() => {}}
        square
        way={{
          stroke,
          shown: { ...shownOf(stroke), asksEnded },
          seed: SEED,
          passes: strokeWayPictures(stroke, {}),
          here: strokeListPictures(stroke, { seed: SEED }),
          sounding: wayPassOnPass(stroke, pass),
          onWay: (ask) => {
            onAsk?.(ask)
            const { given } = strokesGivenWay([stroke], [stroke.id], ask, { seed: SEED })
            if (given[0]) setStroke(given[0])
            setAsksEnded((count) => count + 1)
          },
        }}
      />
    </div>
  )
}

/** The same block lying flat, as a bar under the rows for one column draws it. */
function Flat({ start }: { start: SampleRegion }) {
  return (
    <div data-lm-theme="graphite">
      <RandomizeBlock
        amounts={DEFAULT_VARY}
        onChange={() => {}}
        onAgain={() => {}}
        sound={{ name: start.name, varies: true }}
        stroke={{ name: start.name, varies: true, chance: 1 }}
        onChance={() => {}}
        way={{
          stroke: start,
          shown: { ...shownOf(start), asksEnded: 0 },
          seed: SEED,
          passes: strokeWayPictures(start, {}),
          here: strokeListPictures(start, { seed: SEED }),
          sounding: wayPassOnPass(start, 0),
          onWay: () => {},
        }}
      />
    </div>
  )
}

const row = (id: string) => screen.getByTestId(`randomize-way-${id}`)
/** Opens the line the ways that do not fit are behind. */
const openRest = () => fireEvent.click(screen.getByTestId('randomize-way-rest'))

// The rules of the round that gave the block its give ---------------------------------------------------------

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
const bar = readFileSync(join(here, '../pro/look/bar.css'), 'utf8')
/** One section of the stylesheet by its heading, up to the next heading: a rule of a later round is not this one's. */
function section(heading: string): string {
  const from = css.indexOf(heading)
  if (from < 0) return ''
  const next = css.indexOf('\n/* --- ', from + heading.length)
  return next < 0 ? css.slice(from) : css.slice(from, next)
}
const round8 = section('/* --- The Randomize block gives its width, and its list of ways fades where it is cut (round eight) --- */')
const round9 = section('/* --- The settings of a way draw no scroll bar either (round nine) --- */')
const round10 = section('/* --- The ways that fit stand under one heading, the rest behind one line (round ten) --- */')
const round11 = section('/* --- A way pointed at is drawn over the list (round eleven) --- */')

/** The declarations of the rule with this selector, in that section. */
/** What one of that section's container queries asks for. */
function query(ask: string): string {
  const at = round8.indexOf(`@container randomize ${ask} {`)
  return at < 0 ? '' : round8.slice(at, round8.indexOf('\n}', at))
}

function rule(selector: string, where: string = round8): string {
  // At the start of a line: a rule inside a query is written with its own selector before this one.
  const at = where.indexOf(`\n${selector} {`)
  return at < 0 ? '' : where.slice(at, where.indexOf('}', at))
}


describe('the Way part of Randomize', () => {
  it('is not there with no stroke selected', () => {
    render(<RandomizeBlock amounts={DEFAULT_VARY} onChange={() => {}} onAgain={() => {}} sound={{ name: 'Pad', varies: true }} stroke={null} onChance={() => {}} />)
    expect(screen.queryByTestId('randomize-way')).toBeNull()
  })

  it('lists every way of the table once, each with a picture, whatever the sound', () => {
    for (const sample of [phrase, drone, held]) {
      const { unmount } = render(<Block start={strokeOf(sample)} />)
      const list = screen.getByTestId('randomize-way-list')
      openRest()
      const rows = within(list).getAllByRole('button').filter((each) => each !== screen.getByTestId('randomize-way-rest'))
      expect(rows.map((each) => each.dataset.testid).sort(), sample.name).toEqual(WAYS.map((way) => `randomize-way-${way.id}`).sort())
      for (const each of rows) expect(each.querySelectorAll('svg.al-way-pass').length, each.dataset.testid).toBeGreaterThanOrEqual(2)
      unmount()
    }
  })

  // A quieter ink says "as written" beside what the way wrote. With nothing beside it, it says "not on offer".
  it('says of a picture with no note of the way\'s own that it has none, so its notes are drawn whole', () => {
    render(<Block start={strokeOf(phrase)} />)
    openRest()
    const pictures = [...screen.getByTestId('randomize-way').querySelectorAll<HTMLElement>('.al-way-picture')]
    const some = (picture: HTMLElement, kind: string) => picture.querySelector(`.al-way-pass__${kind}`) !== null
    for (const picture of pictures) expect('noneNew' in picture.dataset, picture.closest<HTMLElement>('[data-testid]')?.dataset.testid).toBe(!some(picture, 'new'))
    // Both are there to be told apart: a way that only leaves notes out, and one that writes its own.
    expect(pictures.some((picture) => some(picture, 'same') && !some(picture, 'new'))).toBe(true)
    expect(pictures.some((picture) => some(picture, 'new'))).toBe(true)
    expect(bar).toMatch(/\.al-way-picture\[data-none-new\] \.al-way-pass > \.al-way-pass__same \{\s*fill: var\(--al-way-ink\);/)
  })

  it('says over the list what the inks of the notes drawn there are, for a way that writes notes and for one that only leaves some out', () => {
    render(<Block start={strokeOf(phrase)} />)
    const now = () => screen.getByTestId('randomize-way-now')
    const own = () => now().querySelector('.al-way-pass__new') !== null
    const says = () => resolveInfo(now())!.text
    const said = { own: 0, none: 0 }
    const asDrawn = (what: string) => {
      said[own() ? 'own' : 'none']++
      expect(says().includes('A note in the whole colour is one the way wrote or moved'), what).toBe(own())
      expect(says().includes('The notes are as written, and a faint one is left out in that pass.'), what).toBe(!own())
      expect(says().length, what).toBeLessThanOrEqual(340)
    }
    for (const way of pickable(strokeOf(phrase))) {
      // Pointed at, and then set: the first draws four passes at most, the second every one there is.
      fireEvent.pointerMove(row(way.id))
      asDrawn(`${way.id} pointed at`)
      fireEvent.click(row(way.id))
      asDrawn(`${way.id} set`)
    }
    expect(Math.min(said.own, said.none)).toBeGreaterThan(0)
    // The heading says it of every picture in the list, the ones with no new note among them.
    expect(resolveInfo(screen.getByTestId('randomize-way-pick'))?.text).toContain('where a way only leaves notes out, its notes are as written.')
  })

  it('has the ways that fit, counted, and the rest behind one line, under what each lacks', () => {
    for (const sample of [phrase, held]) {
      const parts = waysByPress(shownOf(strokeOf(sample)).all)
      const { unmount } = render(<Block start={strokeOf(sample)} />)
      const list = screen.getByTestId('randomize-way-list')
      // The heading over the list counts them and says what the figures at the ends of the rows are of.
      const said = screen.getByTestId('randomize-way-pick')
      expect(said.firstElementChild?.textContent, sample.name).toContain(`${parts.can.length} ways fit`)
      expect(said.lastElementChild?.textContent).toBe('passes')
      // The list holds them and no row that takes no press.
      const can = screen.getByTestId('randomize-way-can')
      expect(within(list).getAllByRole('group')).toEqual([can])
      expect(within(can).getAllByRole('button').map((each) => each.dataset.testid)).toEqual(parts.can.map((way) => `randomize-way-${way.id}`))
      expect(within(can).getAllByRole('button').every((each) => each.getAttribute('aria-disabled') === null)).toBe(true)
      // One line says how many do not fit, and opens them.
      const rest = screen.getByTestId('randomize-way-rest')
      const held = parts.held.reduce((sum, group) => sum + group.ways.length, 0)
      expect(rest.textContent).toBe(`${held} do not fit, and why`)
      expect(rest.getAttribute('aria-expanded')).toBe('false')
      expect(undescribedControls(document.body)).toEqual([])
      fireEvent.click(rest)
      expect(rest.getAttribute('aria-expanded')).toBe('true')
      const groups = within(list).getAllByRole('group')
      expect(groups[0]).toBe(can)
      // Then a group for each thing a way can lack, with the reason as its heading and every row of it held.
      const lacks = screen.getAllByTestId('randomize-way-lacks')
      expect(groups.slice(1)).toEqual(lacks)
      expect(lacks.map((each) => each.querySelector('.al-ways__part-name')?.textContent)).toEqual(parts.held.map((group) => group.lacks))
      lacks.forEach((each, index) => {
        expect(each.getAttribute('aria-label')).toBe(parts.held[index].lacks)
        expect(each.hasAttribute('data-held')).toBe(true)
        const rows = within(each).getAllByRole('button')
        expect(rows.map((cell) => cell.dataset.testid)).toEqual(parts.held[index].ways.map((way) => `randomize-way-${way.id}`))
        expect(rows.every((cell) => cell.getAttribute('aria-disabled') === 'true')).toBe(true)
        // The heading is in words, and is what each of its rows says in its info text.
        for (const cell of rows) expect(resolveInfo(cell)?.text, cell.dataset.testid).toContain(`Not for this stroke. ${parts.held[index].lacks}.`)
      })
      // A second press puts them away again.
      fireEvent.click(rest)
      expect(screen.queryAllByTestId('randomize-way-lacks')).toEqual([])
      unmount()
    }
  })

  it('has None over the heading that counts the ways, which so stands right over the figures it is of', () => {
    render(<Block start={strokeOf(phrase)} />)
    const [none, heading, list] = [...screen.getByTestId('randomize-way-none').parentElement!.children]
    expect(none).toBe(screen.getByTestId('randomize-way-none'))
    expect(heading).toBe(screen.getByTestId('randomize-way-pick'))
    expect(list).toBe(screen.getByTestId('randomize-way-list'))
  })

  it('draws the ways as a bare list in the colour of the sound, and a held one with no colour in it', () => {
    // A row has no edge of its own: the lit one is filled, as in every list of the page, and None, which stands for nothing, is lifted.
    expect(bar).toMatch(/\.al-ways__row\[data-on\] \{[^}]*background: var\(--al-accent-fill\);/)
    expect(bar).toMatch(/\.al-ways__row--none\[data-on\] \{\s*background: var\(--al-press-chosen\);/)
    // The heading over them has what is counted at the other end of the line, in the bar's one grey for a heading.
    expect(rule('.al-ways__pick > .al-ways__part-name', round10)).toContain('justify-content: space-between;')
    expect(bar).toMatch(/ \.al-ways__part-name,[^{]*\{\s*color: var\(--pro-muted\);/)
    // A note wears the sound's own colour, as its stroke does on the field; a way that does not fit has the ink of what is off.
    expect(bar).toMatch(/\.al-ways \{\s*--al-way-ink: color-mix\(in srgb, var\(--al-sound-hue/)
    expect(bar).toMatch(/\.al-way-pass__new \{\s*fill: var\(--al-way-ink\);/)
    expect(bar).toMatch(/\.al-ways__row\[aria-disabled='true'\] \{\s*--al-way-ink: var\(--pro-off\);/)
    // The earlier rounds are as they were: a new rule is in its own section.
    expect(round8).not.toContain('al-ways__part')
    expect(round9).not.toContain('al-ways__part')
  })

  it('holds a way that has nothing to play on the stroke, and says why', () => {
    render(<Block start={strokeOf(phrase)} />)
    openRest()
    const all = shownOf(strokeOf(phrase)).all.families.flatMap((family) => family.ways)
    for (const way of all) {
      const cell = row(way.id)
      if (way.why === null) {
        expect(cell.getAttribute('aria-disabled'), way.id).toBeNull()
        expect(cell.textContent, way.id).toContain(String(way.passes))
        // Drawn on the stroke's own notes: as many pictures as it has different passes, four at most.
        expect(cell.querySelectorAll('svg.al-way-pass'), way.id).toHaveLength(Math.min(way.passes, 4))
        expect(resolveInfo(cell)?.text, way.id).toContain(`${way.passes} different passes here, as drawn.`)
      } else {
        expect(cell.getAttribute('aria-disabled'), way.id).toBe('true')
        // The tooltip has the whole sentence; the info text the library's words and the reason in a few.
        expect(cell.title, way.id).toBe(way.why)
        expect(resolveInfo(cell)?.text, way.id).toContain(`Not for this stroke. ${reasonOf(way.why)}`)
      }
      expect(resolveInfo(cell)?.text, way.id).toContain(way.words)
      expect(resolveInfo(cell)!.text.length, way.id).toBeLessThanOrEqual(340)
    }
  })

  it('says of a sound no way can play why none is its to take, and still lists them all', () => {
    const onAsk = vi.fn()
    render(<Block start={strokeOf(drone)} onAsk={onAsk} />)
    const said = screen.getByTestId('randomize-way-held')
    expect(said.textContent).toBe(`${shownOf(strokeOf(drone)).all.why} A sound with a pip on its row in the list of sounds can be played a way.`)
    expect(said.textContent).toContain(`No way can play "${drone.name}"`)
    expect(said.hasAttribute('data-of-sound')).toBe(true)
    expect(resolveInfo(said)!.text.length).toBeLessThanOrEqual(340)
    // Nothing is offered to press: no group of ways that can play it, no heading that counts them, and every row held.
    expect(screen.queryByTestId('randomize-way-can')).toBeNull()
    expect(screen.queryByTestId('randomize-way-pick')).toBeNull()
    openRest()
    const rows = within(screen.getByTestId('randomize-way-list')).getAllByRole('button').filter((cell) => cell !== screen.getByTestId('randomize-way-rest'))
    expect(rows).toHaveLength(WAYS.length)
    expect(rows.every((cell) => cell.getAttribute('aria-disabled') === 'true')).toBe(true)
    expect((screen.getByTestId('randomize-way-another') as HTMLButtonElement).disabled).toBe(true)
    for (const cell of rows) expect(resolveInfo(cell)!.text.length, cell.dataset.testid).toBeLessThanOrEqual(340)
    // A press on a held way asks for nothing.
    fireEvent.click(row(WAYS[0].id))
    expect(onAsk).not.toHaveBeenCalled()
  })

  it('sets the way a press picks, lights its row, and draws its passes with the sounding one lit', () => {
    const onAsk = vi.fn()
    const way = pickable(strokeOf(phrase)).find((each) => each.passes >= 3)!
    render(<Block start={strokeOf(phrase)} onAsk={onAsk} pass={1} />)
    expect(screen.getByTestId('randomize-way-none').getAttribute('aria-pressed')).toBe('true')
    // With no way the notes as written are drawn over the list, one picture for every pass.
    expect(screen.getByTestId('randomize-way-now').dataset.written).toBe('')
    expect(screen.getByTestId('randomize-way-passes').querySelectorAll('svg.al-way-pass')).toHaveLength(1)
    expect(screen.queryByTestId('randomize-way-order')).toBeNull()
    fireEvent.click(row(way.id))
    expect(onAsk).toHaveBeenLastCalledWith({ way: way.id })
    expect(row(way.id).getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('randomize-way-now').dataset.written).toBeUndefined()
    expect(screen.getByTestId('randomize-way-none').getAttribute('aria-pressed')).toBe('false')
    const passes = screen.getByTestId('randomize-way-passes').querySelectorAll('svg.al-way-pass')
    expect(passes).toHaveLength(way.passes)
    // In turn, each place one pass: on the second pass of its lane the second of its different passes sounds.
    expect([...passes].map((each) => each.hasAttribute('data-lit'))).toEqual(Array.from({ length: way.passes }, (_, index) => index === 1))
    // Its row has its name and its count, and nothing over the list says them again.
    expect(row(way.id).textContent).toBe(`${way.name}${way.passes}`)
  })

  it('says what a way lends a sound of one held note, and gives it the ways of a held chord', () => {
    const onAsk = vi.fn()
    const stroke = strokeOf(held)
    expect(shownOf(stroke).all.lent).toBe(3)
    render(<Block start={stroke} onAsk={onAsk} />)
    const pick = screen.getByTestId('randomize-way-pick')
    expect(pick.dataset.lent).toBe('3')
    expect(pick.firstElementChild?.textContent).toBe('6 ways fit with three lent notes')
    expect(resolveInfo(pick)?.text).toContain(LENT_WORDS)
    expect(resolveInfo(pick)!.text.length).toBeLessThanOrEqual(340)
    expect(screen.queryByTestId('randomize-way-held')).toBeNull()
    // The six ways that play a held chord can be pressed, each drawn on the stroke's notes with the lent ones marked as new.
    const can = pickable(stroke)
    expect(can.map((way) => way.id)).toEqual(['rising', 'there-and-back', 'outside-in', 'staggered-entries', 'voices-come-and-go', 'unequal-rounds'])
    for (const way of can) {
      expect(row(way.id).getAttribute('aria-disabled'), way.id).toBeNull()
      expect(row(way.id).querySelectorAll('.al-way-pass__new').length, way.id).toBeGreaterThan(0)
    }
    fireEvent.click(row('rising'))
    expect(onAsk).toHaveBeenLastCalledWith({ way: 'rising' })
    expect(row('rising').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('randomize-way-passes').querySelectorAll('svg.al-way-pass')).toHaveLength(can[0].passes)
  })

  it('says nothing of lent notes for a sound with a chord or a phrase of its own', () => {
    render(<Block start={strokeOf(phrase)} />)
    expect(screen.getByTestId('randomize-way-pick').dataset.lent).toBeUndefined()
    expect(screen.getByTestId('randomize-way-pick').textContent).not.toContain('lent')
  })

  it('sets the order and how long a place lasts from the stroke\'s own word, and None takes the way off', () => {
    const onAsk = vi.fn()
    const way = pickable(strokeOf(phrase)).find((each) => each.passes >= 3)!
    render(<Block start={strokeOf(phrase)} onAsk={onAsk} />)
    fireEvent.click(row(way.id))
    fireEvent.change(screen.getByTestId('randomize-way-order'), { target: { value: 'dealt' } })
    expect(onAsk).toHaveBeenLastCalledWith({ order: 'dealt' })
    expect((screen.getByTestId('randomize-way-order') as HTMLSelectElement).value).toBe('dealt')
    fireEvent.change(screen.getByTestId('randomize-way-holds'), { target: { value: '4' } })
    // The order is the stroke's own by now, so only what changes is asked for.
    expect(onAsk).toHaveBeenLastCalledWith({ holds: 4 })
    expect((screen.getByTestId('randomize-way-holds') as HTMLSelectElement).value).toBe('4')
    expect((screen.getByTestId('randomize-way-order') as HTMLSelectElement).value).toBe('dealt')
    fireEvent.click(screen.getByTestId('randomize-way-none'))
    expect(onAsk).toHaveBeenLastCalledWith({ way: null })
    expect(screen.queryByTestId('randomize-way-order')).toBeNull()
    expect(row(way.id).getAttribute('aria-pressed')).toBe('false')
  })

  it('goes through the ways the stroke can be played with Another way, and never a held one', () => {
    const onAsk = vi.fn()
    const can = pickable(strokeOf(phrase)).map((way) => way.id)
    render(<Block start={strokeOf(phrase)} onAsk={onAsk} />)
    const seen = new Set<string>()
    for (let press = 0; press < can.length; press += 1) {
      fireEvent.click(screen.getByTestId('randomize-way-another'))
      const asked = (onAsk.mock.lastCall as [WayAsk])[0].way as string
      expect(can).toContain(asked)
      seen.add(asked)
    }
    expect(seen.size).toBe(can.length)
  })

  it('shows another stroke as that stroke has it, with nothing left of what was asked of the one before', () => {
    const way = pickable(strokeOf(phrase)).find((each) => each.passes >= 3)!
    const [played] = strokesGivenWay([strokeOf(phrase)], ['a'], { way: way.id }, { seed: SEED }).given
    const other = strokeOf(phrase, 'b')
    const tools = (stroke: SampleRegion) => ({ stroke, shown: { ...shownOf(stroke), asksEnded: 0 }, seed: SEED, passes: strokeWayPictures(stroke, {}), here: strokeListPictures(stroke, { seed: SEED }), sounding: wayPassOnPass(stroke, 0), onWay: () => {} })
    const block = (stroke: SampleRegion) => (
      <RandomizeBlock amounts={DEFAULT_VARY} onChange={() => {}} onAgain={() => {}} sound={{ name: stroke.name, varies: true }} stroke={{ name: stroke.name, varies: true, chance: 1 }} onChance={() => {}} square way={tools(stroke)} />
    )
    const { rerender } = render(block(played))
    fireEvent.change(screen.getByTestId('randomize-way-holds'), { target: { value: '8' } })
    expect((screen.getByTestId('randomize-way-holds') as HTMLSelectElement).value).toBe('8')
    rerender(block(other))
    expect(screen.getByTestId('randomize-way-none').getAttribute('aria-pressed')).toBe('true')
    expect(screen.queryByTestId('randomize-way-holds')).toBeNull()
  })

  it("shows the top of another stroke's list, and brings the row that is on clear of the end the list fades", () => {
    const way = pickable(strokeOf(phrase)).find((each) => each.passes >= 3)!
    const tools = (stroke: SampleRegion) => ({ stroke, shown: { ...shownOf(stroke), asksEnded: 0 }, seed: SEED, passes: strokeWayPictures(stroke, {}), here: strokeListPictures(stroke, { seed: SEED }), sounding: wayPassOnPass(stroke, 0), onWay: () => {} })
    const block = (stroke: SampleRegion) => (
      <RandomizeBlock amounts={DEFAULT_VARY} onChange={() => {}} onAgain={() => {}} sound={{ name: stroke.name, varies: true }} stroke={{ name: stroke.name, varies: true, chance: 1 }} onChance={() => {}} square way={tools(stroke)} />
    )
    const { rerender } = render(block(strokeOf(phrase)))
    const list = screen.getByTestId('randomize-way-list')
    // Turned to the end of one stroke's list, another stroke's shows its top: the ways a press sets stand there, which is what the line over the list says.
    list.scrollTop = 120
    rerender(block(strokeOf(drone, 'b')))
    expect(list.scrollTop).toBe(0)
    // The same stroke's list, turned by hand, is left where it was put: taking the way off is not another stroke's list.
    cleanup()
    const own = render(<Block start={strokeOf(phrase)} />)
    const kept = screen.getByTestId('randomize-way-list')
    fireEvent.click(row(way.id))
    kept.scrollTop = 90
    fireEvent.click(screen.getByTestId('randomize-way-none'))
    expect(screen.getByTestId('randomize-way-none').getAttribute('aria-pressed')).toBe('true')
    expect(kept.scrollTop).toBe(90)
    own.unmount()

    // The list fades the end it cuts, and says how much as its own scroll padding (round eight): a row brought no further than that end would be whole and drawn half out, so the room it is brought into is the list's less that.
    cleanup()
    const seen = (top: number, height: number) => ({ top, bottom: top + height, height, left: 0, right: 0, width: 300, x: 0, y: top, toJSON: () => ({}) }) as DOMRect
    render(<Block start={strokeOf(phrase)} />)
    const rows = screen.getByTestId('randomize-way-list')
    const another = pickable(strokeOf(phrase)).find((each) => each.id !== way.id)!
    vi.spyOn(rows, 'getBoundingClientRect').mockReturnValue(seen(100, 100))
    for (const each of [way, another]) vi.spyOn(row(each.id), 'getBoundingClientRect').mockReturnValue(seen(180, 20))
    const real = getComputedStyle
    vi.stubGlobal('getComputedStyle', (each: Element) => (each === rows ? { scrollPaddingBlockStart: '24px', scrollPaddingBlockEnd: '24px' } : real(each)))
    // Cut at its end, the list fades its foot and nothing at its top: the row ends where the room does, so the room alone asks for nothing, and clear of the fade it asks for 24.
    rows.dataset.cut = 'end'
    rows.scrollTop = 0
    fireEvent.click(row(way.id))
    expect(rows.scrollTop).toBe(24)
    // Cut at its top alone, its foot fades nothing: the row is left where the room ends, and the room is not shortened at an end that fades nothing.
    rows.dataset.cut = 'start'
    rows.scrollTop = 0
    fireEvent.click(row(another.id))
    expect(rows.scrollTop).toBe(0)
    // What it fades it says in the stylesheet, at the ends it cuts (round eight): the hook reads how much from there and which ends from the list.
    expect(rule('.al-ways__list[data-cut]', round8)).toContain('scroll-padding-block: 24px;')
  })

  it('gives its width before the bar scrolls, and its list says which end it cuts', () => {
    const { container } = render(<Block start={strokeOf(phrase)} />)
    const frame = screen.getByTestId('device-randomize')
    // The widths the ways want, which the block gives back where the bar is narrower (application.css, round eight).
    expect(frame.className).toContain('al-randomize-block--square')
    expect(frame.className).not.toContain('shrink-0')
    expect(rule('.al-randomize-block--square')).toContain('min-inline-size: 300px;')
    expect(rule('.al-randomize-block--flat')).toContain('min-inline-size: 500px;')
    // No scroll bar is drawn in the list, in the box around it, or where the two outgrow the bar.
    expect(rule('.al-ways__list')).toContain('scrollbar-width: none;')
    expect(rule('.al-randomize-room .al-ways')).toContain('scrollbar-width: none;')
    expect(round8).toContain(".al-ways__list[data-cut='end']")
    expect(container.querySelector('.al-ways__list')).toBeTruthy()
    // The block lying flat says so too, and keeps no fixed width of its own.
    cleanup()
    render(<Flat start={strokeOf(phrase)} />)
    expect(screen.getByTestId('device-randomize').className).toContain('al-randomize-block--flat')
    expect(screen.getByTestId('device-randomize').className).not.toContain('shrink-0')
    // The flat form is laid out by the block's width; the bar's height says only whether the list keeps its rows.
    expect(query('(max-width: 690px)')).toContain('flex-direction: column;')
    expect(query('(max-width: 690px) and (min-height: 140px)')).toContain('flex: 1 0 72px;')
    expect(query('(max-width: 690px) and (min-height: 140px)')).toContain('flex: 0 1 auto;')
    expect(round8).not.toContain('max-height')
    // The settings scroll too where the block is too narrow for them beside the list: no part of the bar draws a scroll bar.
    expect(rule('.al-randomize-room .al-ways__set::-webkit-scrollbar', round9)).toContain('display: none;')
  })

  it('draws the stroke\'s own passes at the room the settings are measured at', async () => {
    // jsdom lays nothing out and reports no resize: the settings are given a width, and whoever reads them is told.
    const told = new Map<Element, () => void>()
    class SaysWhenResized {
      constructor(private watch: () => void) {}
      observe(part: Element) {
        told.set(part, this.watch)
      }
      unobserve() {}
      disconnect() {}
    }
    vi.stubGlobal('ResizeObserver', SaysWhenResized)
    const way = pickable(strokeOf(phrase)).reduce((most, each) => (each.passes > most.passes ? each : most))
    const { container } = render(<Block start={strokeOf(phrase)} />)
    fireEvent.click(row(way.id))
    const set = container.querySelector<HTMLElement>('.al-ways__set')!
    const drawn = () => [...screen.getByTestId('randomize-way-passes').querySelectorAll('svg')].map((each) => Number(each.getAttribute('width')))
    // Two rooms the settings really take, neither of them the width drawn at before any is measured.
    for (const room of [25 * way.passes, 15 * way.passes]) {
      Object.defineProperty(set, 'clientWidth', { configurable: true, value: room })
      await act(async () => void told.get(set)?.())
      const wide = drawn()
      expect(wide).toHaveLength(way.passes)
      expect(new Set(wide).size).toBe(1)
      const line = (each: number) => each * way.passes + (way.passes - 1)
      // The line stands in the room measured, and is as wide as does: a pass wider and it would wrap, costing the list a row.
      expect(line(wide[0])).toBeLessThanOrEqual(room)
      expect(line(wide[0] + 1)).toBeGreaterThan(room)
    }
    expect(drawn()[0]).toBeLessThan(passWide(SET_WIDE_SQUARE, way.passes))
  })

  it('draws the passes as wide as their place, and none narrower than it is read', () => {
    // One pass or two have the whole of the place, which is as wide whatever a way shows.
    expect(passWide(257, 1)).toBe(257)
    expect(passWide(700, 2)).toBe(349)
    expect(passWide(228, 7)).toBe(31)
    expect(passWide(250, 8)).toBe(30)
    // A room too small for even the least wraps rather than drawing passes nothing can be read from.
    expect(passWide(20, 8)).toBe(10)
  })

  it("draws the way of the row pointed at over the list, in place of the stroke's own", () => {
    const ways = pickable(strokeOf(phrase))
    const one = ways.reduce((most, each) => (each.passes > most.passes ? each : most))
    const other = ways.find((each) => each.id !== one.id)!
    const wide = (part: Element) => Number(part.querySelector('svg.al-way-pass')!.getAttribute('width'))
    const { container } = render(<Block start={strokeOf(phrase)} />)
    // With no way set, the place over the list has the stroke's notes as written.
    const place = container.querySelector('.al-ways__read')!
    const now = () => screen.getByTestId('randomize-way-now')
    const asWritten = () => {
      expect(place.contains(now())).toBe(true)
      expect(now().dataset.written).toBe('')
      expect(resolveInfo(now())?.title).toBe('As written')
    }
    asWritten()
    // Pointed at, a row is drawn there, named, and larger than in its own row.
    fireEvent.pointerEnter(row(one.id))
    expect(now().dataset.pointed).toBe('')
    expect(resolveInfo(now())?.title).toBe(`${one.name}: its passes`)
    // The same passes as its own row has, drawn larger: a row draws what the way has to play on this stroke (`strokeListPictures`).
    const asRow = (each: { id: string }) => row(each.id).querySelectorAll('svg.al-way-pass').length
    expect(now().querySelectorAll('svg.al-way-pass')).toHaveLength(asRow(one))
    expect(wide(now())).toBeGreaterThan(wide(row(one.id)))
    expect(resolveInfo(now())?.text).toContain('would play')
    // Another row is drawn in its place, and the notes as written once the pointer is off the list.
    fireEvent.pointerLeave(row(one.id))
    fireEvent.pointerEnter(row(other.id))
    expect(resolveInfo(now())?.title).toBe(`${other.name}: its passes`)
    expect(now().querySelectorAll('svg.al-way-pass')).toHaveLength(asRow(other))
    fireEvent.pointerLeave(row(other.id))
    asWritten()
    // A row come to by the keys is drawn the same (the keys are a move), and a held row with it: what it has to play is the few notes written for the list.
    const lacking = shownOf(strokeOf(phrase)).all.families.flatMap((family) => family.ways).find((each) => each.why !== null)!
    openRest()
    fireEvent.focus(row(lacking.id))
    expect(resolveInfo(now())?.title).toBe(`${lacking.name}: its passes`)
    expect(resolveInfo(now())?.text).toContain('notes written for the list')
    fireEvent.blur(row(lacking.id))
    asWritten()
    // With a way set, that way is drawn there with no name of its own; a point draws the way pointed at over it, and a press leaves the stroke's own drawn.
    fireEvent.click(row(one.id))
    expect(now().dataset.pointed).toBeUndefined()
    expect(resolveInfo(now())?.title).toBe(`${one.name}: its passes`)
    expect(resolveInfo(now())?.text).toContain(`${one.passes} different passes`)
    // A press scrolls the list under the pointer, so a row that says it is pointed at without the pointer having moved is not taken at its word: the way just set stays drawn.
    fireEvent.pointerEnter(row(other.id))
    expect(now().dataset.pointed).toBeUndefined()
    expect(resolveInfo(now())?.title).toBe(`${one.name}: its passes`)
    // The pointer moving is taken at its word.
    fireEvent.pointerMove(row(other.id))
    expect(now().dataset.pointed).toBe('')
    expect(resolveInfo(now())?.title).toBe(`${other.name}: its passes`)
    fireEvent.click(row(other.id))
    expect(now().dataset.pointed).toBeUndefined()
    // The row of the way that is on is left to the stroke's own way: the list's picture is drawn at the way's own default and counts at most four passes, and has no pass lit.
    fireEvent.pointerMove(row(other.id))
    expect(now().dataset.pointed).toBeUndefined()
    expect(resolveInfo(now())?.title).toBe(`${other.name}: its passes`)
    expect(resolveInfo(now())?.text).not.toContain('would play')
    // Every state of that line says what it is, and says it in the room the Info view has.
    for (const title of ['pointed', 'own']) {
      if (title === 'pointed') fireEvent.pointerMove(row(one.id))
      else fireEvent.pointerLeave(row(one.id))
      expect(resolveInfo(now())!.text.length, title).toBeLessThanOrEqual(340)
    }
  })

  it('reads a way in one place, which a point does not change the height of', () => {
    // Where no way fits, the words that say why and the way pointed at stand in one cell of a grid, so the place is as tall as the taller of them whichever is shown.
    expect(rule('.al-ways__read', round11)).toContain('display: grid;')
    // And as tall as a picture is drawn there (`NOW_HIGH` in randomize-way.tsx), of however many passes.
    expect(rule('.al-ways__read', round11)).toContain('min-block-size: 34px;')
    expect(rule('.al-ways__read > *', round11)).toContain('grid-area: 1 / 1;')
    expect(rule('.al-ways__read:has(.al-ways__now[data-pointed]) > .lm-hint', round11)).toContain('visibility: hidden;')
    // The picture hangs from the top of its line, with no height of the letters under it.
    expect(rule('.al-ways__now', round11)).toContain('line-height: 0;')
    // A bar a few cells high still has no room for the picture (round eight): nothing here takes that line's display back.
    expect(rule('.al-ways__now', round11)).not.toContain('display:')
    expect(css.slice(css.indexOf('@container randomize (max-height: 118px)'), css.indexOf('@container randomize (max-height: 118px)') + 120)).toContain('.al-ways__now')
    // And there the words are all the place has, so a point does not take them: the rule that gives them back is written with the whole of the hiding selector, since a query carries no weight of its own and `:has()` carries what it asks for.
    const low = round11.slice(round11.indexOf('@container randomize (max-height: 118px)'))
    expect(low).toContain('.al-ways__read:has(.al-ways__now[data-pointed]) > .lm-hint {\n    visibility: visible;')
    expect(low).toContain('min-block-size: 0;')
    // The place holding nothing holds no room either: between a press and the stroke taking the way there is neither picture nor words.
    expect(rule('.al-ways__read:empty', round11)).toContain('min-block-size: 0;')
    // The earlier rounds are as they were: a new rule is in its own section.
    expect(round8).not.toContain('al-ways__read')
    expect(round10).not.toContain('al-ways__read')
  })

  it('has an info text on every control, with a way on and with none', () => {
    const way = pickable(strokeOf(phrase)).find((each) => each.passes >= 3)!
    const { container } = render(<Block start={strokeOf(phrase)} />)
    expect(undescribedControls(container)).toEqual([])
    openRest()
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(row(way.id))
    expect(undescribedControls(container)).toEqual([])
    expect(resolveInfo(screen.getByTestId('randomize-way-now'))?.text).toContain(`${way.passes} different passes`)
    // And with a row pointed at, where that line draws the way pointed at instead.
    const other = pickable(strokeOf(phrase)).find((each) => each.id !== way.id)!
    fireEvent.pointerMove(row(other.id))
    expect(screen.getByTestId('randomize-way-now').dataset.pointed).toBe('')
    expect(undescribedControls(container)).toEqual([])
    cleanup()
    const held = render(<Block start={strokeOf(drone)} />)
    expect(undescribedControls(held.container)).toEqual([])
    openRest()
    expect(undescribedControls(held.container)).toEqual([])
  })
})
