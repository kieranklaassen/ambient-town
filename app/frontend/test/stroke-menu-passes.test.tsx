// @vitest-environment jsdom
//
// The passes of a stroke in its menu (`pages/live/stroke-menu.tsx`): the
// cells that say what the stroke plays on the passes it is coming to, a press
// that hears one and picks it, and Stay, which keeps the stroke on the picked
// pass. The strokes here are of a factory sound as the library has it, and of
// a take, so the labels are the ones a person sees. What a stroke plays on a
// pass is in stroke-passes.test.ts, and the rest of the menu in
// stroke-menu.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES, isFactorySampleId, type FactorySample, type VaryAmounts } from '@/audio/factory-sounds'
import { leaveMenuPartsOpen } from '@/pages/live/context-menu'
import { chordChoices, chordNameOf } from '@/pages/live/stroke-chords'
import StrokeMenu from '@/pages/live/stroke-menu'
import { cellLabel, cellLine, passCells, stayRefusal, withStay } from '@/pages/live/stroke-passes'
import { wayShown } from '@/pages/live/stroke-ways'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import { undescribedControls } from './info-coverage'

// The menu's parts, as a person leaves them who has opened each of them once.
beforeEach(() => leaveMenuPartsOpen(['chords', 'way', 'randomize', 'passes']))

afterEach(cleanup)

const SEED = 7
/** A sound of the library that can be put on three chords beside its own. */
const pad = FACTORY_SAMPLES.find((each) => chordChoices(each.id).filter((step) => step !== 0).length >= 3) ?? FACTORY_SAMPLES[0]
const [ONE, TWO, THREE] = chordChoices(pad.id).filter((step) => step !== 0)
/** Its own chord and three others in turn, each for four passes: passes 1 to 16 are one round. */
const FOUR = { steps: [0, ONE, TWO, THREE], every: 4 }
/** A take: audio, with no chords to take. */
const rain = { id: 7, name: 'Rain', url: '/rain.wav' }

/** The name of a chord of the sound in a piece left in its own key. */
const named = (step: number) => chordNameOf(pad.id, step, 0)!

function stroke(overrides: Partial<SampleRegion> = {}, sample: Pick<FactorySample, 'id' | 'name' | 'url'> = pad): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0 }),
    id: 'a',
    ...overrides,
  }
}

interface Spies {
  onHearPass: ReturnType<typeof vi.fn<(pass: number) => void>>
  onStay: ReturnType<typeof vi.fn<(pass: number | null) => void>>
  onClose: ReturnType<typeof vi.fn>
}

/** Vary as a browser that never set it has it. */
const VARY: VaryAmounts = { chords: 40, speed: 25, pattern: 50, touch: 50 }

/**
 * The menu on a page that holds its stroke, as the live page does: the stroke
 * is kept on the pass Stay asks for and let move again (`takes`), the page
 * says which pass the stroke's lane is on, and the menu is there until it
 * asks to be shut.
 */
function Page({ laid, pass, takes, brief, spies }: { laid: SampleRegion; pass: number; takes: boolean; brief?: boolean; spies: Spies }) {
  const [held, setHeld] = useState(laid)
  const [open, setOpen] = useState(true)
  return (
    <div data-lm-theme="graphite">
      {open && (
        <StrokeMenu
          at={{ x: 100, y: 50 }}
          stroke={held}
          shift={0}
          seed={SEED}
          pass={pass}
          way={{ ...wayShown(held, { seed: SEED }), asksEnded: 0 }}
          onWay={() => {}}
          onAgain={() => {}}
          vary={VARY}
          onVary={() => {}}
          onChance={() => {}}
          brief={brief}
          onReverse={() => {}}
          onQuantize={() => {}}
          onMute={() => {}}
          onDelete={() => {}}
          onHearPass={spies.onHearPass}
          onStay={(kept) => {
            spies.onStay(kept)
            if (takes) setHeld((was) => withStay(was, kept ?? undefined))
          }}
          onChords={() => {}}
          onRandom={() => undefined}
          onClose={() => {
            spies.onClose()
            setOpen(false)
          }}
        />
      )}
    </div>
  )
}

function setup({ of = stroke({ chords: FOUR }), pass = 0, takes = true, brief }: { of?: SampleRegion; pass?: number; takes?: boolean; brief?: boolean } = {}) {
  const spies: Spies = { onHearPass: vi.fn(), onStay: vi.fn(), onClose: vi.fn() }
  const view = render(<Page laid={of} pass={pass} takes={takes} brief={brief} spies={spies} />)
  /** The piece moves on: the stroke's lane is on another pass. */
  const moveTo = (next: number) => view.rerender(<Page laid={of} pass={next} takes={takes} brief={brief} spies={spies} />)
  return { spies, moveTo }
}

const cell = (id: string) => screen.getByTestId(`stroke-menu-${id}`) as HTMLButtonElement
const press = (id: string) => fireEvent.click(cell(id))
const isOpen = () => screen.queryByTestId('stroke-menu') !== null
const lit = (id: string) => cell(id).getAttribute('aria-checked') === 'true'
/** What the info view would say with the pointer on a cell of the menu. */
const infoOf = (id: string) => resolveInfo(cell(id), document.body)

/** The cells of the passes, in order. */
const passes = () => [...screen.getByTestId('stroke-menu-pass-cells').querySelectorAll<HTMLButtonElement>('button')]
const labels = () => passes().map((each) => each.textContent)
/** The picked cells, by what follows `stroke-menu-` in their test ids. */
const picked = () => passes().filter((each) => each.getAttribute('aria-checked') === 'true').map((each) => each.dataset.testid?.replace('stroke-menu-', ''))
const aside = () => screen.queryByTestId('stroke-menu-passes-aside')?.textContent ?? null

describe('the strokes these passes are of', () => {
  it('are of a factory sound with three chords to go to beside its own, each with a name, and of a take', () => {
    expect(isFactorySampleId(pad.id)).toBe(true)
    expect([ONE, TWO, THREE].every((step) => step !== undefined && step !== 0)).toBe(true)
    expect(new Set(FOUR.steps.map(named)).size).toBe(4)
    expect(isFactorySampleId(rain.id)).toBe(false)
  })
})

describe('StrokeMenu, the passes of a stroke that takes chords in turn', () => {
  it('shows each chord once, in order, with its passes and its name, and the pass that sounds now picked', () => {
    setup()
    expect(screen.getByTestId('stroke-menu-passes').getAttribute('aria-label')).toBe('Passes')
    expect(labels()).toEqual([`1–4 ${named(0)}`, `5–8 ${named(ONE)}`, `9–12 ${named(TWO)}`, `13–16 ${named(THREE)}`])
    expect(passes().map((each) => each.dataset.testid)).toEqual(['stroke-menu-pass-1', 'stroke-menu-pass-5', 'stroke-menu-pass-9', 'stroke-menu-pass-13'])
    expect(picked()).toEqual(['pass-1'])
    expect(aside()).toBe('pass 1')
    // Stay can be pressed, and is not lit: the stroke moves.
    expect(cell('pass-stay').textContent).toBe('Stay')
    expect(cell('pass-stay').disabled).toBe(false)
    expect(lit('pass-stay')).toBe(false)
  })

  it('stands under what it comes from, at the foot of the menu, and every cell of it is a choice', () => {
    setup()
    const section = screen.getByTestId('stroke-menu-passes')
    // The chords, the way and what is left to chance are what a stroke moves by: the passes they come to are under them.
    expect([...section.parentElement!.children].map((each) => (each as HTMLElement).dataset.testid)).toEqual(['stroke-menu-chords', 'stroke-menu-way', 'stroke-menu-randomize', 'stroke-menu-passes'])
    expect([...section.querySelectorAll('button')].map((each) => each.getAttribute('role'))).toEqual(['menuitem', ...Array.from({ length: 5 }, () => 'menuitemradio')])
    expect([...screen.getByTestId('stroke-menu-pass-actions').querySelectorAll('button')].map((each) => each.dataset.testid)).toEqual(['stroke-menu-pass-stay'])
  })

  it('says in the info view what each cell plays and what a press does', () => {
    const of = stroke({ chords: FOUR })
    setup({ of })
    const [first, , third] = passCells(of, 0, SEED)
    expect(infoOf('pass-1')).toEqual({
      title: 'Passes 1 to 4',
      text: `${cellLine(first, pad.id, 0)} A press plays it once beside the piece, at the preview volume, and picks it for Stay.`,
    })
    expect(infoOf('pass-9')?.title).toBe('Passes 9 to 12')
    expect(infoOf('pass-9')?.text).toContain(cellLine(third, pad.id, 0))
    expect(infoOf('pass-stay')?.title).toBe('Stay')
    expect(infoOf('pass-stay')?.text).toMatch(/^Keeps this stroke on the picked pass/)
    expect(infoOf('pass-stay')?.text).toContain('Pressed again while lit, the stroke moves from pass to pass as before')
    expect(infoOf('pass-stay')?.text).toContain('One undo step.')
    for (const each of screen.getByTestId('stroke-menu-passes').querySelectorAll('button')) {
      expect(resolveInfo(each, document.body)?.text.length, each.getAttribute('data-testid') ?? '').toBeLessThanOrEqual(400)
    }
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('names a cell of one pass as that pass', () => {
    setup({ of: stroke({ chords: { steps: [0, ONE], every: 1 } }), pass: 3 })
    expect(labels()).toEqual([`4 ${named(ONE)}`, `5 ${named(0)}`])
    expect(infoOf('pass-4')?.title).toBe('Pass 4')
    expect(aside()).toBe('pass 4')
  })

  it('plays a pass once under a press on its cell, picks it, and leaves the menu open', () => {
    const { spies } = setup()
    press('pass-9')
    expect(spies.onHearPass).toHaveBeenCalledExactlyOnceWith(8)
    expect(picked()).toEqual(['pass-9'])
    expect(spies.onStay).not.toHaveBeenCalled()
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // Pressed again it is heard again, and another cell is another pass.
    press('pass-9')
    press('pass-5')
    expect(spies.onHearPass.mock.calls).toEqual([[8], [8], [4]])
    expect(picked()).toEqual(['pass-5'])
    // The stroke moves as it did: the heading still says the pass that sounds now.
    expect(aside()).toBe('pass 1')
  })
})

describe('StrokeMenu, Stay', () => {
  it('keeps the stroke on the picked pass, says so beside the heading, and lets it move under a press while lit', () => {
    const { spies } = setup()
    press('pass-9')
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(8)
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // The stroke has it: Stay is lit, and the cells are the stroke's as it would move.
    expect(lit('pass-stay')).toBe(true)
    expect(aside()).toBe(`stays on ${named(TWO)}`)
    expect(labels()).toEqual([`1–4 ${named(0)}`, `5–8 ${named(ONE)}`, `9–12 ${named(TWO)}`, `13–16 ${named(THREE)}`])
    expect(picked()).toEqual(['pass-9'])
    expect(infoOf('pass-9')?.text).toContain('It is what the stroke stays on.')
    expect(infoOf('pass-5')?.text).not.toContain('It is what the stroke stays on.')
    expect(undescribedControls(document.body)).toEqual([])
    press('pass-stay')
    expect(spies.onStay).toHaveBeenLastCalledWith(null)
    expect(spies.onStay).toHaveBeenCalledTimes(2)
    expect(lit('pass-stay')).toBe(false)
    expect(aside()).toBe('pass 1')
    expect(isOpen()).toBe(true)
  })

  it('is not lit until the stroke has taken the pass', () => {
    const { spies } = setup({ takes: false })
    press('pass-5')
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(4)
    expect(lit('pass-stay')).toBe(false)
    expect(aside()).toBe('pass 1')
  })

  it('opens on a stroke that stays with the cell it stays on picked, and Stay lit', () => {
    const { spies } = setup({ of: stroke({ chords: FOUR, stay: 8 }) })
    expect(picked()).toEqual(['pass-9'])
    expect(lit('pass-stay')).toBe(true)
    expect(aside()).toBe(`stays on ${named(TWO)}`)
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(null)
  })

  it('is not lit with another cell picked than the one the stroke stays on, and a press asks for that pass', () => {
    const { spies } = setup({ of: stroke({ chords: FOUR, stay: 8 }) })
    press('pass-13')
    expect(spies.onHearPass).toHaveBeenCalledExactlyOnceWith(12)
    expect(picked()).toEqual(['pass-13'])
    expect(lit('pass-stay')).toBe(false)
    expect(cell('pass-stay').disabled).toBe(false)
    // The stroke still stays where it did until Stay is pressed.
    expect(aside()).toBe(`stays on ${named(TWO)}`)
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(12)
    expect(lit('pass-stay')).toBe(true)
    expect(aside()).toBe(`stays on ${named(THREE)}`)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('StrokeMenu, Stay on a pass that is not among the cells', () => {
  // Chords in turn, each for eight passes, and left to chance: the cells are the passes it is coming to, and the
  // chord it stays on, its third, need not be on any of them.
  const kept = withStay(stroke({ chords: { ...FOUR, every: 8 }, chance: 0.5 }), 16)
  const from = Array.from({ length: 64 }, (_, pass) => pass).find((pass) => !passCells(kept, pass, SEED).some((each) => each.kept))

  it('is lit with no cell picked, and a press lets the stroke move', () => {
    expect(from).toBeDefined()
    const { spies } = setup({ of: kept, pass: from })
    expect(aside()).toBe(`stays on ${named(TWO)}`)
    expect(picked()).toEqual([])
    expect(lit('pass-stay')).toBe(true)
    expect(cell('pass-stay').disabled).toBe(false)
    press('pass-stay')
    expect(spies.onStay).toHaveBeenLastCalledWith(null)
    expect(lit('pass-stay')).toBe(false)
    expect(aside()).toBe(`pass ${(from ?? 0) + 1}`)
  })

  it('is about a cell again once one is pressed', () => {
    const { spies } = setup({ of: kept, pass: from, takes: false })
    const sounding = passCells(kept, from ?? 0, SEED).find((each) => each.sounds)
    expect(sounding).toBeDefined()
    press(`pass-${(sounding?.pass ?? 0) + 1}`)
    expect(picked()).toEqual([`pass-${(sounding?.pass ?? 0) + 1}`])
    expect(lit('pass-stay')).toBe(false)
    press('pass-stay')
    expect(spies.onStay).toHaveBeenLastCalledWith(sounding?.pass)
  })
})

describe('StrokeMenu, the passes of a stroke that plays the same on every pass', () => {
  it('has one cell that says so, and holds Stay with the reason', () => {
    const of = stroke({ name: 'Rain' }, rain)
    const { spies } = setup({ of })
    const why = stayRefusal(of, 0, SEED)
    expect(why).toBe('"Rain" plays the same on every pass: it has no pass to stay on.')
    expect(labels()).toEqual(['every pass'])
    expect(picked()).toEqual(['pass-1'])
    expect(aside()).toBe('all the same')
    expect(infoOf('pass-1')).toEqual({ title: 'Every pass', text: 'On every pass the stroke plays the same. A press plays it once beside the piece, at the preview volume.' })
    expect(cell('pass-stay').disabled).toBe(true)
    expect(cell('pass-stay').title).toBe(why)
    expect(infoOf('pass-stay')).toEqual({ title: 'Stay', text: why })
    expect(lit('pass-stay')).toBe(false)
    press('pass-stay')
    expect(spies.onStay).not.toHaveBeenCalled()
    // What it plays can be heard all the same.
    press('pass-1')
    expect(spies.onHearPass).toHaveBeenCalledExactlyOnceWith(0)
    expect(isOpen()).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is so for a stroke of a factory sound with no chords in turn, from whatever pass its lane is on', () => {
    setup({ of: stroke(), pass: 4 })
    expect(labels()).toEqual(['every pass'])
    expect(passes().map((each) => each.dataset.testid)).toEqual(['stroke-menu-pass-5'])
    expect(aside()).toBe('all the same')
    expect(cell('pass-stay').disabled).toBe(true)
  })
})

describe('StrokeMenu, the passes of a stroke left to chance', () => {
  const of = stroke({ name: 'Rain', id: 'r', chance: 0.5 }, rain)
  const cells = passCells(of, 0, SEED)
  /** The first passes the seed has it sit out, and the first it sounds on. */
  const out = cells.find((each) => !each.sounds)!
  const on = cells.find((each) => each.sounds)!

  it('shows the passes it sounds on and the ones it sits out, as the seed has them', () => {
    expect(out).toBeDefined()
    expect(on).toBeDefined()
    setup({ of })
    expect(labels()).toEqual(cells.map((each) => cellLabel(each, rain.id, 0)))
    expect(labels()).toContain(cellLabel(out, rain.id, 0))
    expect(cellLabel(out, rain.id, 0)).toMatch(/ sits out$/)
    expect(cellLabel(on, rain.id, 0)).toMatch(/ plays$/)
    expect(aside()).toBe('pass 1')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('picks a cell that sits out under a press, plays nothing, and holds Stay while it is picked', () => {
    const { spies } = setup({ of })
    const id = `pass-${out.pass + 1}`
    expect(cell(id).disabled).toBe(false)
    expect(infoOf(id)?.text).toBe(`${cellLine(out, rain.id, 0)} A press picks it, and there is nothing to hear.`)
    press(id)
    expect(picked()).toEqual([id])
    expect(spies.onHearPass).not.toHaveBeenCalled()
    const why = stayRefusal(of, out.pass, SEED)
    expect(why).toBe(`"Rain" sits pass ${out.pass + 1} out: Stay keeps a pass it sounds on.`)
    expect(cell('pass-stay').disabled).toBe(true)
    expect(infoOf('pass-stay')).toEqual({ title: 'Stay', text: why })
    press('pass-stay')
    expect(spies.onStay).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('keeps it on a pass it sounds on, and then says only that it stays: it has no chord to name', () => {
    const { spies } = setup({ of })
    const id = `pass-${on.pass + 1}`
    press(id)
    expect(spies.onHearPass).toHaveBeenCalledExactlyOnceWith(on.pass)
    expect(cell('pass-stay').disabled).toBe(false)
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(on.pass)
    expect(lit('pass-stay')).toBe(true)
    expect(aside()).toBe('stays')
    // A pass it would have sat out is still none to stay on.
    press(`pass-${out.pass + 1}`)
    expect(lit('pass-stay')).toBe(false)
    expect(cell('pass-stay').disabled).toBe(true)
  })
})

describe('StrokeMenu, the passes as the piece moves on', () => {
  it('start at the pass the stroke is on, and keep the pick on its pass while that is shown', () => {
    const { spies, moveTo } = setup()
    press('pass-9')
    moveTo(6)
    // The turn the stroke is in from where it is, then the others, and the first round again.
    expect(labels()).toEqual([`7–8 ${named(ONE)}`, `9–12 ${named(TWO)}`, `13–16 ${named(THREE)}`, `17–20 ${named(0)}`])
    expect(picked()).toEqual(['pass-9'])
    expect(aside()).toBe('pass 7')
    // Stay still asks for the pass that was picked.
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(8)
    expect(spies.onHearPass).toHaveBeenCalledTimes(1)
  })

  it('keep the pick on its cell while any of the cell is still to come', () => {
    const { spies, moveTo } = setup()
    press('pass-9')
    // The piece is inside the picked cell: what is left of it is still the pick.
    moveTo(9)
    expect(labels()[0]).toBe(`10–12 ${named(TWO)}`)
    expect(picked()).toEqual(['pass-10'])
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(9)
  })

  it('pick the pass that sounds now once the piece has moved past the one that was picked', () => {
    const { spies, moveTo } = setup({ takes: false })
    press('pass-5')
    moveTo(10)
    expect(labels()).toEqual([`11–12 ${named(TWO)}`, `13–16 ${named(THREE)}`, `17–20 ${named(0)}`, `21–24 ${named(ONE)}`])
    expect(picked()).toEqual(['pass-11'])
    press('pass-stay')
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(10)
  })

  it('pick what the stroke stays on, where it stays, once the pick is no longer shown', () => {
    const { moveTo } = setup({ of: stroke({ chords: FOUR, stay: 12 }) })
    expect(picked()).toEqual(['pass-13'])
    press('pass-1')
    expect(picked()).toEqual(['pass-1'])
    expect(lit('pass-stay')).toBe(false)
    moveTo(5)
    expect(picked()).toEqual(['pass-13'])
    expect(lit('pass-stay')).toBe(true)
    expect(aside()).toBe(`stays on ${named(THREE)}`)
  })
})

describe('StrokeMenu, the keys on a cell of the passes', () => {
  it('stay in the menu as the piece moves on to the next pass, on the cell in the same place', () => {
    const { moveTo } = setup()
    passes()[0].focus()
    expect(document.activeElement).toBe(cell('pass-1'))
    moveTo(1)
    // The first cell is of other passes now, and is the same cell: the keys are still the menu's.
    expect(passes()[0].dataset.testid).toBe('stroke-menu-pass-2')
    expect(document.activeElement).toBe(passes()[0])
    expect(screen.getByTestId('stroke-menu').contains(document.activeElement)).toBe(true)
    moveTo(9)
    expect(document.activeElement).toBe(passes()[0])
  })

  it('stay on the one cell of a stroke that plays the same on every pass', () => {
    const { moveTo } = setup({ of: stroke({}, rain) })
    passes()[0].focus()
    moveTo(3)
    expect(document.activeElement).toBe(passes()[0])
  })
})

describe('StrokeMenu, the passes on a small screen', () => {
  it('are there as on any other, under the chords and the way', () => {
    const { spies } = setup({ brief: true })
    const section = screen.getByTestId('stroke-menu-passes')
    expect(section.previousElementSibling?.previousElementSibling).toBe(screen.getByTestId('stroke-menu-chords'))
    expect(labels()).toEqual([`1–4 ${named(0)}`, `5–8 ${named(ONE)}`, `9–12 ${named(TWO)}`, `13–16 ${named(THREE)}`])
    press('pass-5')
    press('pass-stay')
    expect(spies.onHearPass).toHaveBeenCalledExactlyOnceWith(4)
    expect(spies.onStay).toHaveBeenCalledExactlyOnceWith(4)
    expect(aside()).toBe(`stays on ${named(ONE)}`)
    expect(undescribedControls(document.body)).toEqual([])
  })
})
