// @vitest-environment jsdom
//
// The menu of a stroke (`pages/live/stroke-menu.tsx`): the four things a
// stroke is told in one press, and its chords, which are set a turn at a
// time while the menu stays open. The strokes here are of factory sounds as
// the library has them, so the chords the menu offers and the names it gives
// them are the ones a person sees. The shell the menu stands in is in
// context-menu.test.tsx, and what chords are in stroke-chords.test.ts.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { infoProps, resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useRef, useState } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import {
  FACTORY_SAMPLES,
  FACTORY_SAMPLE_ID_BASE,
  VARY_KINDS,
  VARY_STEP,
  factorySample,
  isFactorySampleId,
  variantChanges,
  variantSampleId,
  type FactorySample,
  type VaryAmounts,
} from '@/audio/factory-sounds'
import { CHANCE_CHOICES } from '@/audio/passes'
import { leaveMenuPartsOpen } from '@/pages/live/context-menu'
import { shortcutLabel } from '@/pages/live/keymap'
import { SOUND_UNREADABLE, type SoundTools } from '@/pages/live/sound-rows'
import { switchedOffNote } from '@/pages/live/station-words'
import {
  CHORD_PASS_CHOICES,
  DEFAULT_CHORD_PASSES,
  MAX_STROKE_CHORDS,
  chordChoices,
  chordNameOf,
  chordStepWords,
  randomChords,
  strokesGivenChords,
  withChords,
  type StrokeChords,
} from '@/pages/live/stroke-chords'
import StrokeMenu, { chordToAdd } from '@/pages/live/stroke-menu'
import { wayShown } from '@/pages/live/stroke-ways'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { SwitchedOffContext } from '@/pages/live/use-station-notes'

import { undescribedControls } from './info-coverage'
import { openEveryStrokeMenuPart } from './stroke-menu-parts'

beforeEach(openEveryStrokeMenuPart)

// The chords the library stops offering in a test while it still plays them: what a change to how it names the
// chord a sound is on leaves a stroke saved before it. Empty outside the tests that say so.
const dropped = vi.hoisted(() => new Set<number>())
vi.mock('@kieranklaassen/live-mix/dsp', async (original) => {
  const actual = await original<typeof import('@kieranklaassen/live-mix/dsp')>()
  return {
    ...actual,
    chordMoves: (sound: Parameters<typeof actual.chordMoves>[0]) => actual.chordMoves(sound).filter((step) => !dropped.has(step)),
  }
})
afterEach(() => dropped.clear())

afterEach(cleanup)

// The first sound of the library, a drone: it can be put on its own chord and on five others.
const [pad] = FACTORY_SAMPLES
const CHOICES = chordChoices(pad.id)
/** Three chords the sound can be put on that are not its own, lowest first. */
const [LOW, MID, HIGH] = CHOICES.filter((step) => step !== 0)
/** A chord the sound is offered that the tests below do not otherwise press: the one the library stops offering in some. */
const WAS = CHOICES.find((step) => step !== 0 && ![LOW, MID, HIGH].includes(step))!
/** A chord in reach that the library cannot put the sound on: the one that would stand on the seventh of the key. */
const NEVER = [-3, -2, -1, 1, 2, 3].find((step) => !CHOICES.includes(step))!
/** A sound of the library that is made of another sound's audio: it has no chord to move. */
const cloud = FACTORY_SAMPLES.find((sample) => sample.sound.source !== undefined && chordChoices(sample.id).length === 0)!

/** The name of a chord of the sound in a piece left in its own key. */
const named = (step: number, shift = 0, sample: FactorySample = pad) => chordNameOf(sample.id, step, shift)!

let strokes = 0
function stroke(overrides: Partial<SampleRegion> = {}, sample: Pick<FactorySample, 'id' | 'name' | 'url'> = pad): SampleRegion {
  strokes += 1
  return {
    ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0 }),
    id: `s${strokes}`,
    ...overrides,
  }
}

interface Spies {
  onAgain: ReturnType<typeof vi.fn>
  onVary: ReturnType<typeof vi.fn<(amounts: Partial<VaryAmounts>) => void>>
  onChance: ReturnType<typeof vi.fn<(chance: number) => void>>
  onReverse: ReturnType<typeof vi.fn>
  onQuantize: ReturnType<typeof vi.fn>
  onMute: ReturnType<typeof vi.fn>
  onDelete: ReturnType<typeof vi.fn>
  onChords: ReturnType<typeof vi.fn<(chords: StrokeChords | undefined) => void>>
  onRandom: ReturnType<typeof vi.fn<() => StrokeChords | undefined>>
  onClose: ReturnType<typeof vi.fn>
}

/** Vary as a browser that never set it has it. */
const VARY: VaryAmounts = { chords: 40, speed: 25, pattern: 50, touch: 50 }

/**
 * The menu on a page that holds its stroke, as the live page does: the
 * stroke takes the chords it is given (`takes`; the page gives them once
 * their audio is made, and until then the stroke is as it was) and how often
 * it sounds, the page keeps the amounts of Vary, and the menu is there until
 * it asks to be shut.
 */
function Page({
  laid,
  shift,
  againHeld,
  quantizeHeld,
  byTempo,
  takes,
  vary: varyAtFirst,
  brief,
  sound,
  spies,
}: {
  laid: SampleRegion
  shift: number
  againHeld?: string
  quantizeHeld?: string
  byTempo?: boolean
  takes: boolean
  vary: VaryAmounts
  brief?: boolean
  sound?: SoundTools
  spies: Spies
}) {
  const [held, setHeld] = useState(laid)
  const [vary, setVary] = useState(varyAtFirst)
  const [open, setOpen] = useState(true)
  return (
    <div data-lm-theme="graphite">
      {open && (
        <StrokeMenu
          at={{ x: 100, y: 50 }}
          stroke={held}
          shift={shift}
          seed={0}
          pass={0}
          way={{ ...wayShown(held, { seed: 0 }), asksEnded: 0 }}
          onWay={() => {}}
          onHearPass={() => {}}
          onStay={() => {}}
          againHeld={againHeld}
          onAgain={spies.onAgain}
          vary={vary}
          onVary={(amounts) => {
            spies.onVary(amounts)
            setVary((was) => ({ ...was, ...amounts }))
          }}
          onChance={(chance) => {
            spies.onChance(chance)
            setHeld((was) => ({ ...was, chance }))
          }}
          brief={brief}
          onReverse={spies.onReverse}
          onQuantize={spies.onQuantize}
          quantizeHeld={quantizeHeld}
          byTempo={byTempo}
          onMute={spies.onMute}
          onDelete={spies.onDelete}
          onChords={(chords) => {
            spies.onChords(chords)
            if (takes) setHeld((was) => withChords(was, chords))
          }}
          onRandom={() => {
            const drawn = spies.onRandom()
            if (drawn && takes) setHeld((was) => withChords(was, drawn))
            return drawn
          }}
          sound={sound}
          onClose={() => {
            spies.onClose()
            setOpen(false)
          }}
        />
      )}
    </div>
  )
}

function setup({
  of = stroke(),
  shift = 0,
  againHeld,
  quantizeHeld,
  byTempo,
  takes = true,
  vary = VARY,
  brief,
  sound,
  random = () => undefined,
}: {
  of?: SampleRegion
  shift?: number
  againHeld?: string
  quantizeHeld?: string
  byTempo?: boolean
  takes?: boolean
  vary?: VaryAmounts
  /** A small screen, whose bar has Vary and Sounds. */
  brief?: boolean
  /** Clean audio and Pull instrument, where the page hands them: not on a remote. */
  sound?: SoundTools
  /** What Random draws; nothing unless the test says. */
  random?: () => StrokeChords | undefined
} = {}) {
  const spies: Spies = {
    onAgain: vi.fn(),
    onVary: vi.fn(),
    onChance: vi.fn(),
    onReverse: vi.fn(),
    onQuantize: vi.fn(),
    onMute: vi.fn(),
    onDelete: vi.fn(),
    onChords: vi.fn(),
    onRandom: vi.fn(random),
    onClose: vi.fn(),
  }
  const view = render(<Page laid={of} shift={shift} againHeld={againHeld} quantizeHeld={quantizeHeld} byTempo={byTempo} takes={takes} vary={vary} brief={brief} sound={sound} spies={spies} />)
  return { spies, view }
}

const cell = (id: string) => screen.getByTestId(`stroke-menu-${id}`) as HTMLButtonElement
const has = (id: string) => screen.queryByTestId(`stroke-menu-${id}`) !== null
const press = (id: string) => fireEvent.click(cell(id))
const isOpen = () => screen.queryByTestId('stroke-menu') !== null
const lit = (id: string) => cell(id).getAttribute('aria-checked') === 'true'
/** What the info view would say with the pointer on a row or a cell of the menu. */
const infoOf = (id: string) => resolveInfo(cell(id), document.body)

/** The cells of a row of the menu, by what follows `stroke-menu-` in their test ids: `chord` is the chords offered, not the row they stand in. */
function cells(prefix: string): HTMLButtonElement[] {
  return [...screen.getByTestId('stroke-menu').querySelectorAll<HTMLButtonElement>(`button[data-testid^="stroke-menu-${prefix}-"]`)]
}
/** The turns the menu shows, as the chords' names in order. */
const turns = () => cells('turn').filter((each) => /-turn-\d+$/.test(each.dataset.testid ?? '')).map((each) => each.textContent)
/** Which turn is the picked one. */
const pickedTurn = () => cells('turn').findIndex((each) => each.getAttribute('aria-checked') === 'true')
/** The chords the menu offers, as steps, in the order of their cells. */
const offered = () => cells('chord').map((each) => Number(each.dataset.testid?.replace('stroke-menu-chord-', '')))
/** The lengths of a chord the menu offers, in passes. */
const everies = () => cells('every').map((each) => Number(each.textContent))
const aside = () => screen.queryByTestId('stroke-menu-chords-aside')?.textContent ?? null
/** One chord says that it stays: its letter alone would be read as a key. */
const everyPass = (chord: string) => `${chord} every pass`
/** What `onChords` was last called with. */
const asked = (spies: Spies) => spies.onChords.mock.calls.at(-1)?.[0]

describe('the sound these strokes are of', () => {
  it('is a factory sound with several chords to be put on, its own among them', () => {
    expect(isFactorySampleId(pad.id)).toBe(true)
    expect(CHOICES.length).toBeGreaterThanOrEqual(4)
    expect(CHOICES).toContain(0)
    expect(new Set(CHOICES.map((step) => named(step))).size).toBe(CHOICES.length)
    expect([LOW, MID, HIGH].every((step) => step !== 0 && CHOICES.includes(step))).toBe(true)
    expect(CHOICES).toContain(WAS)
    expect(NEVER).toBeDefined()
    expect(CHOICES).not.toContain(NEVER)
    expect(chordChoices(cloud.id)).toEqual([])
  })
})

describe('StrokeMenu, the rows', () => {
  // What is told a stroke most often is first: how it sounds, then where it lies, then Delete.
  // A piece read by BPM has Quantize among those; one read by time has no grid.
  const ROWS = [
    ['reverse', 'onReverse', 'Reverse', 'stroke.reverse'],
    ['mute', 'onMute', 'Mute', 'stroke.mute'],
    ['again', 'onAgain', 'Vary again', 'stroke.vary'],
    ['quantize', 'onQuantize', 'Quantize', 'stroke.quantize'],
    ['delete', 'onDelete', 'Delete', 'stroke.delete'],
  ] as const
  const ROWS_BY_TIME = ROWS.filter(([id]) => id !== 'quantize')

  it('is the menu of that stroke, with reverse, mute, again and delete in that order, each with its key, and quantize among them in a piece read by BPM', () => {
    for (const byTempo of [false, true]) {
      const shown = byTempo ? ROWS : ROWS_BY_TIME
      setup({ of: stroke({ name: 'Low hum' }), byTempo })
      expect(screen.getByRole('menu', { name: 'Stroke Low hum' })).toBe(screen.getByTestId('stroke-menu'))
      // The rows, and then the four parts, each with the row that opens it and the cells in it that do a thing: every other cell is a choice.
      const rows = [...screen.getByTestId('stroke-menu').querySelectorAll('[role="menuitem"]')]
      expect(rows.map((row) => row.getAttribute('data-testid'))).toEqual([
        ...shown.map(([id]) => `stroke-menu-${id}`),
        'stroke-menu-chords-fold',
        'stroke-menu-turn-add',
        'stroke-menu-turn-remove',
        'stroke-menu-chords-random',
        'stroke-menu-chords-reset',
        'stroke-menu-way-fold',
        // The sound holds a note or two, and is lent a chord: it has ways to go through.
        'stroke-menu-way-another',
        'stroke-menu-randomize-fold',
        ...VARY_KINDS.flatMap((kind) => [`stroke-menu-randomize-${kind}-less`, `stroke-menu-randomize-${kind}-more`]),
        'stroke-menu-passes-fold',
      ])
      for (const choice of screen.getByTestId('stroke-menu').querySelectorAll('[role="menuitemradio"]')) {
        expect(['true', 'false']).toContain(choice.getAttribute('aria-checked'))
      }
      for (const [id, , label, action] of shown) {
        expect([...cell(id).children].map((part) => part.textContent), id).toEqual([label, shortcutLabel(action)])
        expect(cell(id).disabled, id).toBe(false)
      }
      expect(undescribedControls(document.body)).toEqual([])
      cleanup()
    }
  })

  it('does the one thing each row says, once, and shuts the menu', () => {
    for (const [id, handler] of ROWS) {
      const { spies } = setup({ byTempo: true })
      press(id)
      for (const [, each] of ROWS) expect(spies[each], `${id}: ${each}`).toHaveBeenCalledTimes(each === handler ? 1 : 0)
      expect(spies.onClose, id).toHaveBeenCalledTimes(1)
      expect(isOpen(), id).toBe(false)
      // None of them is about the chords.
      expect(spies.onChords, id).not.toHaveBeenCalled()
      expect(spies.onRandom, id).not.toHaveBeenCalled()
      cleanup()
    }
  })

  it('holds Quantize on a stroke that is on the grid already, and says why', () => {
    const why = 'This stroke is on the grid already.'
    const { spies } = setup({ quantizeHeld: why, byTempo: true })
    expect(cell('quantize').disabled).toBe(true)
    expect(cell('quantize').title).toBe(why)
    expect(infoOf('quantize')).toEqual({ title: 'Quantize', text: why })
    press('quantize')
    expect(spies.onQuantize).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
  })

  it('has Quantize in a piece read by BPM only: one read by time has no grid to put a stroke on', () => {
    setup({ byTempo: true })
    expect(infoOf('quantize')?.text).toMatch(/^Puts this stroke on the grid as it now stands/)
    cleanup()
    setup({ quantizeHeld: 'This stroke is on the grid already.' })
    expect(screen.queryByTestId('stroke-menu-quantize')).toBeNull()
  })

  it('holds Again on a stroke whose sound does not vary, and says why', () => {
    const why = 'This stroke plays as it is: only factory sounds vary.'
    const { spies } = setup({ of: stroke({}, { id: 7, name: 'Rain', url: '/rain.wav' }), againHeld: why })
    expect(cell('again').disabled).toBe(true)
    expect(cell('again').title).toBe(why)
    expect(infoOf('again')).toEqual({ title: 'Vary again', text: why })
    press('again')
    expect(spies.onAgain).not.toHaveBeenCalled()
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // The other three are the stroke's whatever its sound is.
    for (const id of ['reverse', 'mute', 'delete']) expect(cell(id).disabled, id).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says what Again does where it can be pressed, and that the chords stay', () => {
    setup()
    expect(cell('again').title).toBe('')
    expect(infoOf('again')?.title).toBe('Vary again')
    expect(infoOf('again')?.text).toContain('another variant of its sound')
    expect(infoOf('again')?.text).toContain('Its chords stay as they are set here')
  })

  it('reads Reverse and Mute for a stroke that is neither, and says what each would do', () => {
    setup()
    expect(cell('reverse').firstElementChild?.textContent).toBe('Reverse')
    expect(cell('mute').firstElementChild?.textContent).toBe('Mute')
    expect(infoOf('reverse')).toEqual({ title: 'Reverse', text: 'Plays this stroke backwards.' })
    expect(infoOf('mute')).toEqual({ title: 'Mute', text: 'Leaves this stroke out of playback. It stays on the field.' })
    expect(infoOf('delete')?.text).toContain('Undo brings it back')
  })

  it('reads Play forwards for a reversed stroke and Unmute for a muted one, and still calls the same handlers', () => {
    const { spies } = setup({ of: stroke({ reversed: true, muted: true }) })
    expect(cell('reverse').firstElementChild?.textContent).toBe('Play forwards')
    expect(cell('mute').firstElementChild?.textContent).toBe('Unmute')
    expect(infoOf('reverse')).toEqual({ title: 'Reverse', text: 'Plays this stroke forwards again.' })
    expect(infoOf('mute')).toEqual({ title: 'Unmute', text: 'Lets this stroke sound again.' })
    expect(undescribedControls(document.body)).toEqual([])
    press('reverse')
    expect(spies.onReverse).toHaveBeenCalledTimes(1)
    cleanup()
    const muted = setup({ of: stroke({ muted: true }) })
    // One of the two alone changes that row alone.
    expect(cell('reverse').firstElementChild?.textContent).toBe('Reverse')
    press('mute')
    expect(muted.spies.onMute).toHaveBeenCalledTimes(1)
  })
})

describe('StrokeMenu, the parts that open', () => {
  const PARTS = ['chords', 'way', 'randomize', 'passes'] as const
  /** The menu as it is asked for with a pointer, at a place on the stroke. */
  const openAt = (props: Partial<Parameters<typeof StrokeMenu>[0]> = {}) =>
    render(
      <div data-lm-theme="graphite">
        <StrokeMenu
          at={{ x: 100, y: 50 }}
          stroke={stroke()}
          shift={0}
          seed={0}
          pass={0}
          splitHere
          way={{ ...wayShown(stroke(), { seed: 0 }), asksEnded: 0 }}
          onWay={() => {}}
          onHearPass={() => {}}
          onStay={() => {}}
          onAgain={() => {}}
          vary={VARY}
          onVary={() => {}}
          onChance={() => {}}
          onReverse={() => {}}
          onQuantize={() => {}}
          onMute={() => {}}
          onDelete={() => {}}
          onChords={() => {}}
          onRandom={() => undefined}
          onClose={() => {}}
          {...props}
        />
      </div>,
    )
  const open = (part: string) => cell(`${part}-fold`).getAttribute('aria-expanded') === 'true'
  beforeEach(() => leaveMenuPartsOpen([]))

  it('are each one row that says how the part stands, until one is pressed', () => {
    openAt()
    expect(PARTS.map(open)).toEqual([false, false, false, false])
    expect(PARTS.map((part) => screen.getByTestId(`stroke-menu-${part}-aside`).textContent)).toEqual([everyPass(named(0)), 'as written', 'sounds every pass', 'all the same'])
    // Nothing here was set by anybody: all of it is said quietly.
    expect(PARTS.map((part) => screen.getByTestId(`stroke-menu-${part}-aside`).dataset.usual)).toEqual(['true', 'true', 'true', 'true'])
    // Shut, a part has nothing in the page: neither the arrow keys nor a screen reader comes to what is in it.
    expect(screen.getByTestId('stroke-menu').querySelectorAll('[role="menuitemradio"]')).toHaveLength(0)
    expect(undescribedControls(document.body)).toEqual([])
    press('randomize-fold')
    expect(PARTS.map(open)).toEqual([false, false, true, false])
    expect(has('randomize-speed-more')).toBe(true)
    expect(isOpen()).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
    press('randomize-fold')
    expect(has('randomize-speed-more')).toBe(false)
  })

  it('open as they were left the next time a menu is asked for', () => {
    openAt()
    press('way-fold')
    press('passes-fold')
    cleanup()
    openAt()
    expect(PARTS.map(open)).toEqual([false, true, false, true])
    press('way-fold')
    cleanup()
    openAt()
    expect(PARTS.map(open)).toEqual([false, false, false, true])
  })

  it('have the one open that the menu was asked for, and leave it as it was the next time', () => {
    // Chords on the stroke's row, and the command: neither has a place on the stroke.
    openAt({ splitHere: false })
    expect(PARTS.map(open)).toEqual([true, false, false, false])
    cleanup()
    openAt({ splitHere: false, startsOnWay: true })
    expect(PARTS.map(open)).toEqual([false, true, false, false])
    expect(document.activeElement).toBe(cell('way-none'))
    cleanup()
    openAt()
    expect(PARTS.map(open)).toEqual([false, false, false, false])
  })
})

describe('StrokeMenu, Sound', () => {
  const tools = (held?: string) => ({ onClean: vi.fn(), onPull: vi.fn(), held })

  it('has Clean audio and Pull instrument for the stroke\'s sound, under its name, at the foot of the menu', () => {
    setup({ sound: tools() })
    const section = screen.getByTestId('stroke-menu-sound')
    expect(section.getAttribute('aria-label')).toBe('Sound')
    expect(screen.getByTestId('stroke-menu-sound-aside').textContent).toBe(pad.name)
    expect([...section.querySelectorAll('button')].map((row) => row.textContent)).toEqual(['Clean audio', 'Pull instrument'])
    const order = [...screen.getByTestId('stroke-menu').querySelectorAll('[data-testid]')].map((each) => each.getAttribute('data-testid'))
    expect(order.slice(order.indexOf('stroke-menu-sound'))).toEqual(['stroke-menu-sound', 'stroke-menu-sound-aside', 'stroke-menu-clean', 'stroke-menu-pull'])
    expect(infoOf('clean')).toMatchObject({ title: 'Clean', text: expect.stringContaining('Opens the sound of this stroke in a window with its sudden loud parts ringed') })
    expect(infoOf('clean')?.text).toContain('The stroke and its sound stay as they are.')
    expect(infoOf('pull')).toMatchObject({ title: 'Pull instrument', text: expect.stringContaining('every note and hit in it marked and named') })
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('opens the window that was pressed, and shuts', () => {
    for (const id of ['clean', 'pull'] as const) {
      const sound = tools()
      const { spies } = setup({ sound })
      press(id)
      expect(sound.onClean, id).toHaveBeenCalledTimes(id === 'clean' ? 1 : 0)
      expect(sound.onPull, id).toHaveBeenCalledTimes(id === 'pull' ? 1 : 0)
      expect(spies.onClose, id).toHaveBeenCalledTimes(1)
      expect(isOpen(), id).toBe(false)
      cleanup()
    }
  })

  it('holds both at a sound that cannot be opened, and says why', () => {
    const sound = tools(SOUND_UNREADABLE)
    setup({ sound })
    for (const id of ['clean', 'pull'] as const) {
      expect(cell(id).disabled, id).toBe(true)
      expect(infoOf(id)?.text, id).toBe(SOUND_UNREADABLE)
    }
    expect(cell('delete').disabled).toBe(false)
  })

  it('is left out where the page hands the menu no way to open a sound, as on a remote', () => {
    setup()
    expect(has('sound')).toBe(false)
    expect(has('clean')).toBe(false)
    expect(has('pull')).toBe(false)
  })
})

describe('StrokeMenu, Randomize', () => {
  const amount = (kind: string) => screen.getByTestId(`stroke-menu-randomize-${kind}-amount`).textContent

  it('stands between the way and the passes, with the four amounts of Vary and how often the stroke sounds, which its row says too', () => {
    setup()
    const section = screen.getByTestId('stroke-menu-randomize')
    expect(section.getAttribute('aria-label')).toBe('Randomize')
    const order = [...screen.getByTestId('stroke-menu').querySelectorAll('[data-testid]')].map((each) => each.getAttribute('data-testid'))
    expect(order.indexOf('stroke-menu-way')).toBeLessThan(order.indexOf('stroke-menu-randomize'))
    expect(order.indexOf('stroke-menu-randomize')).toBeLessThan(order.indexOf('stroke-menu-passes'))
    // Again does its one thing in one press: it is a row among the first, and not inside a part that may be shut.
    expect(section.contains(cell('again'))).toBe(false)
    expect(screen.getByTestId('stroke-menu-randomize-aside').textContent).toBe('sounds every pass')
    expect(VARY_KINDS.map(amount)).toEqual(VARY_KINDS.map((kind) => String(VARY[kind])))
    expect(section.contains(screen.getByTestId('stroke-menu-randomize-chance'))).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('steps an amount by a press on its − or +, one kind at a time, and leaves the menu open', () => {
    const { spies } = setup()
    press('randomize-speed-more')
    expect(spies.onVary).toHaveBeenLastCalledWith({ speed: VARY.speed + VARY_STEP })
    expect(amount('speed')).toBe(String(VARY.speed + VARY_STEP))
    press('randomize-speed-less')
    press('randomize-speed-less')
    expect(spies.onVary).toHaveBeenLastCalledWith({ speed: VARY.speed - VARY_STEP })
    expect(amount('speed')).toBe(String(VARY.speed - VARY_STEP))
    // The other three are as they were, and nothing else was asked of the stroke.
    expect(['chords', 'pattern', 'touch'].map(amount)).toEqual([VARY.chords, VARY.pattern, VARY.touch].map(String))
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(spies.onAgain).not.toHaveBeenCalled()
    expect(spies.onChords).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
  })

  it('jumps to 0, 50 or 100 under a press, lights the place an amount is at, and holds the step past either end', () => {
    const { spies } = setup()
    // Pattern and Touch are at 50 as they come.
    expect(['0', '50', '100'].map((place) => lit(`randomize-pattern-${place}`))).toEqual([false, true, false])
    expect(['0', '50', '100'].map((place) => lit(`randomize-chords-${place}`))).toEqual([false, false, false])
    press('randomize-chords-100')
    expect(spies.onVary).toHaveBeenLastCalledWith({ chords: 100 })
    expect(lit('randomize-chords-100')).toBe(true)
    expect(cell('randomize-chords-more').disabled).toBe(true)
    expect(cell('randomize-chords-less').disabled).toBe(false)
    press('randomize-chords-0')
    expect(spies.onVary).toHaveBeenLastCalledWith({ chords: 0 })
    expect(amount('chords')).toBe('0')
    expect(cell('randomize-chords-less').disabled).toBe(true)
    expect(cell('randomize-chords-more').disabled).toBe(false)
    expect(isOpen()).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('sets an amount by a drag along its scale, in steps, and takes a press that does not move for the place it is on', () => {
    const { spies } = setup()
    const scale = cell('randomize-chords-50').parentElement!
    scale.getBoundingClientRect = () => ({ left: 100, width: 200 }) as DOMRect
    const half = cell('randomize-chords-50')

    fireEvent.pointerDown(half, { button: 0, buttons: 1, clientX: 200 })
    fireEvent.pointerMove(half, { buttons: 1, clientX: 202 })
    expect(spies.onVary).not.toHaveBeenCalled()
    fireEvent.pointerMove(half, { buttons: 1, clientX: 253 })
    expect(spies.onVary).toHaveBeenLastCalledWith({ chords: 75 })
    expect(amount('chords')).toBe('75')
    // Where the step is the same nothing is set again, and past an end the amount is that end's.
    const set = spies.onVary.mock.calls.length
    fireEvent.pointerMove(scale, { buttons: 1, clientX: 251 })
    expect(spies.onVary).toHaveBeenCalledTimes(set)
    fireEvent.pointerMove(scale, { buttons: 1, clientX: 900 })
    expect(spies.onVary).toHaveBeenLastCalledWith({ chords: 100 })
    fireEvent.pointerUp(scale, { clientX: 900 })
    // The click a browser sends after the drag is no press on the place under it.
    fireEvent.click(half)
    expect(amount('chords')).toBe('100')
    expect(isOpen()).toBe(true)

    // With no button held the pointer only passes over it, also when it was let go outside.
    fireEvent.pointerDown(half, { button: 0, buttons: 1, clientX: 200 })
    fireEvent.pointerMove(scale, { buttons: 0, clientX: 120 })
    fireEvent.pointerMove(scale, { buttons: 1, clientX: 140 })
    expect(amount('chords')).toBe('100')
  })

  it('offers every share of the passes a stroke can sound on, with the stroke\'s own lit, and sets it under a press', () => {
    const { spies } = setup({ of: stroke({ chance: 0.5 }) })
    const ids = CHANCE_CHOICES.map((choice) => `randomize-chance-${choice.short || 'every'}`)
    expect(cells('randomize-chance').map((each) => each.dataset.testid)).toEqual(ids.map((id) => `stroke-menu-${id}`))
    expect(ids.filter(lit)).toEqual(['randomize-chance-1/2'])
    press('randomize-chance-1/4')
    expect(spies.onChance).toHaveBeenCalledTimes(1)
    expect(spies.onChance).toHaveBeenLastCalledWith(0.25)
    expect(ids.filter(lit)).toEqual(['randomize-chance-1/4'])
    press('randomize-chance-every')
    expect(spies.onChance).toHaveBeenLastCalledWith(1)
    expect(ids.filter(lit)).toEqual(['randomize-chance-every'])
    expect(spies.onVary).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
  })

  it('says why in place of the amounts on a stroke whose sound does not vary, and still sets how often it sounds', () => {
    const why = 'This stroke plays as it is: only factory sounds vary.'
    const { spies } = setup({ of: stroke({}, { id: 7, name: 'Rain', url: '/rain.wav' }), againHeld: why })
    expect(screen.getByTestId('stroke-menu-randomize-held').textContent).toBe(why)
    for (const kind of VARY_KINDS) expect(has(`randomize-${kind}`), kind).toBe(false)
    press('randomize-chance-1/3')
    expect(spies.onChance).toHaveBeenLastCalledWith(CHANCE_CHOICES.find((choice) => choice.short === '1/3')!.value)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is left out on a small screen, whose bar has the amounts and how often the stroke sounds, and Again stays', () => {
    const { spies } = setup({ brief: true })
    expect(has('randomize')).toBe(false)
    expect(cells('randomize')).toEqual([])
    press('again')
    expect(spies.onAgain).toHaveBeenCalledTimes(1)
  })

  it('names each cell for what is read out: a − is one of four, and a share of the passes is said in words', () => {
    setup({ of: stroke({ chance: 0.5 }) })
    expect(cell('randomize-chords-less').getAttribute('aria-label')).toBe(`Chords, now ${VARY.chords}: ${VARY_STEP} less`)
    expect(cell('randomize-touch-more').getAttribute('aria-label')).toBe(`Touch, now ${VARY.touch}: ${VARY_STEP} more`)
    expect(cell('randomize-pattern-50').getAttribute('aria-label')).toBe('Pattern at 50')
    expect(cell('randomize-chance-every').getAttribute('aria-label')).toBe('Sounds on every pass')
    expect(cell('randomize-chance-1/2').getAttribute('aria-label')).toBe('Sounds 1 in 2 passes')
    // The row says what it sets, as the rows of Vary do.
    expect(screen.getByTestId('stroke-menu-randomize-chance').textContent).toMatch(/^Sounds/)
  })

  it('says on a remote that Vary is off there, and leaves Again to be pressed: the main station answers it', () => {
    const spies = { onAgain: vi.fn() }
    render(
      <SwitchedOffContext value={{ main: 'Studio' }}>
        <div data-lm-theme="graphite">
          <StrokeMenu
            at={{ x: 100, y: 50 }}
            stroke={stroke()}
            shift={0}
            seed={0}
            pass={0}
            way={{ ...wayShown(stroke(), { seed: 0 }), asksEnded: 0 }}
            onWay={() => {}}
            onHearPass={() => {}}
            onStay={() => {}}
            onAgain={spies.onAgain}
            vary={VARY}
            onVary={() => {}}
            onChance={() => {}}
            onReverse={() => {}}
            onMute={() => {}}
            onDelete={() => {}}
            onChords={() => {}}
            onRandom={() => undefined}
            onClose={() => {}}
          />
        </div>
      </SwitchedOffContext>,
    )
    expect(screen.getByTestId('stroke-menu-randomize-held').textContent).toBe(switchedOffNote('vary', 'Studio').text)
    for (const kind of VARY_KINDS) expect(has(`randomize-${kind}`), kind).toBe(false)
    expect(has('randomize-chance')).toBe(true)
    expect(cell('again').disabled).toBe(false)
    press('again')
    expect(spies.onAgain).toHaveBeenCalledTimes(1)
  })
})

describe('StrokeMenu, the chords of a stroke that has none of its own', () => {
  it('shows one turn, on the sound\'s own chord, and nothing about how long a chord lasts', () => {
    setup()
    expect(screen.getByTestId('stroke-menu-chords').getAttribute('aria-label')).toBe('Chords')
    expect(turns()).toEqual([named(0)])
    expect(pickedTurn()).toBe(0)
    expect(has('turn-1')).toBe(false)
    expect(has('every')).toBe(false)
    expect(everies()).toEqual([])
    expect(aside()).toBe(everyPass(named(0)))
    expect(has('chords-held')).toBe(false)
  })

  it('offers every chord the sound can be put on, lowest first, by its name, with the one it is on lit', () => {
    setup()
    expect(offered()).toEqual(CHOICES)
    expect(cells('chord').map((each) => each.textContent)).toEqual(CHOICES.map((step) => named(step)))
    for (const step of CHOICES) expect(lit(`chord-${step}`), String(step)).toBe(step === 0)
  })

  it('holds what has nothing to do yet: there is no turn to take away and no chords to take off', () => {
    const { spies } = setup()
    expect(cell('turn-remove').disabled).toBe(true)
    expect(cell('turn-remove').title).toBe('There is one chord: it has no turn to take away.')
    expect(infoOf('turn-remove')).toEqual({ title: 'Take a turn away', text: 'There is one chord: it has no turn to take away.' })
    expect(cell('chords-reset').disabled).toBe(true)
    expect(cell('chords-reset').title).toBe('This stroke has no chords of its own to take off.')
    expect(infoOf('chords-reset')?.text).toBe('This stroke has no chords of its own to take off.')
    press('turn-remove')
    press('chords-reset')
    expect(spies.onChords).not.toHaveBeenCalled()
    // Adding a turn and drawing chords are open to it.
    expect(cell('turn-add').disabled).toBe(false)
    expect(cell('chords-random').disabled).toBe(false)
  })

  it('says in the info view what every row and cell does', () => {
    setup()
    expect(undescribedControls(document.body)).toEqual([])
    expect(infoOf('turn-0')?.title).toBe('Turn 1')
    expect(infoOf('turn-0')?.text).toContain(`on every pass: ${named(0)}, its own chord.`)
    expect(infoOf(`chord-${HIGH}`)?.title).toBe(named(HIGH))
    expect(infoOf(`chord-${HIGH}`)?.text).toContain(`Puts this stroke on ${named(HIGH)}: ${chordStepWords(HIGH)} from the chord its sound is written on`)
    expect(infoOf('chord-0')?.text).toContain(`Puts this stroke on ${named(0)}: the chord its sound is written on`)
    expect(infoOf('turn-add')?.title).toBe('Add a turn')
    expect(infoOf('turn-add')?.text).toContain('A pass is one time round the loop')
    expect(infoOf('chords-random')?.title).toBe('Random chords')
    expect(infoOf('chords-random')?.text).toContain(`changing every ${DEFAULT_CHORD_PASSES} passes`)
  })

  it('starts a stroke that plays a variant on the chord its variant drew', () => {
    // The first seed whose variant is on another chord than the sound's, one the menu offers.
    const variants = Array.from({ length: 200 }, (_, n) => variantSampleId(pad.sound, n + 1, { chords: 100 }))
    const variant = variants.find((id) => {
      const drew = variantChanges(id)?.chordSteps ?? 0
      return drew !== 0 && CHOICES.includes(drew)
    })!
    const drew = variantChanges(variant)!.chordSteps
    expect(drew).not.toBe(0)
    setup({ of: stroke({ variant }) })
    expect(turns()).toEqual([named(drew)])
    expect(lit(`chord-${drew}`)).toBe(true)
    expect(lit('chord-0')).toBe(false)
    expect(aside()).toBe(everyPass(named(drew)))
    // It is the variant's chord, not chords of the stroke's own: there is nothing to take off.
    expect(cell('chords-reset').disabled).toBe(true)
  })
})

describe('StrokeMenu, a chord pressed', () => {
  it('puts the stroke on that chord for every pass, and leaves the menu open', () => {
    const { spies } = setup()
    press(`chord-${HIGH}`)
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [HIGH], every: 1 })
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // The menu shows it: the turn is on that chord, its cell is lit, and the heading says so.
    expect(turns()).toEqual([named(HIGH)])
    expect(lit(`chord-${HIGH}`)).toBe(true)
    expect(lit('chord-0')).toBe(false)
    expect(aside()).toBe(everyPass(named(HIGH)))
    // Set by hand, it is read down the menu before what nobody set.
    expect(screen.getByTestId('stroke-menu-chords-aside').dataset.usual).toBeUndefined()
    expect(has('every')).toBe(false)
    // The stroke has chords of its own now, which Reset would take off.
    expect(cell('chords-reset').disabled).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('goes on to another chord under the next press, each press its own ask', () => {
    const { spies } = setup()
    press(`chord-${HIGH}`)
    press(`chord-${LOW}`)
    press('chord-0')
    expect(spies.onChords.mock.calls.map(([chords]) => chords)).toEqual([
      { steps: [HIGH], every: 1 },
      { steps: [LOW], every: 1 },
      { steps: [0], every: 1 },
    ])
    expect(turns()).toEqual([named(0)])
    expect(isOpen()).toBe(true)
  })

  it('shows what was asked for here before the stroke has taken it, while its audio is made', () => {
    const { spies } = setup({ takes: false })
    press(`chord-${MID}`)
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [MID], every: 1 })
    expect(turns()).toEqual([named(MID)])
    expect(lit(`chord-${MID}`)).toBe(true)
    expect(aside()).toBe(everyPass(named(MID)))
  })
})

describe('StrokeMenu, turns', () => {
  it('adds a turn on a chord the stroke is not on, lasting four passes, and shows how long a chord lasts', () => {
    const { spies } = setup()
    const added = chordToAdd([0], CHOICES)
    expect(added).not.toBe(0)
    expect(DEFAULT_CHORD_PASSES).toBe(4)
    press('turn-add')
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [0, added], every: 4 })
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // The new turn is the picked one: a chord pressed next is its chord.
    expect(turns()).toEqual([named(0), named(added)])
    expect(pickedTurn()).toBe(1)
    expect(lit(`chord-${added}`)).toBe(true)
    expect(lit('chord-0')).toBe(false)
    // The Every row is there now, at four, with the word that says what the figures count.
    expect(has('every')).toBe(true)
    expect(everies()).toEqual([...CHORD_PASS_CHOICES])
    expect(everies()).toEqual([1, 2, 4, 8])
    expect(everies().filter((every) => lit(`every-${every}`))).toEqual([4])
    expect(screen.getByTestId('stroke-menu-every').textContent).toBe('Every1248passes')
    expect(aside()).toBe(`${named(0)} ${named(added)} · every 4`)
    expect(cell('turn-remove').disabled).toBe(false)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('keeps how long a chord lasts when a further turn is added', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [0, HIGH], every: 2 } }) })
    const added = chordToAdd([0, HIGH], CHOICES)
    press('turn-add')
    expect(asked(spies)).toEqual({ steps: [0, HIGH, added], every: 2 })
    expect(pickedTurn()).toBe(2)
    expect(lit('every-2')).toBe(true)
  })

  it('shows the turns a stroke has, the first of them picked', () => {
    setup({ of: stroke({ chords: { steps: [0, HIGH, LOW, HIGH], every: 8 } }) })
    expect(turns()).toEqual([named(0), named(HIGH), named(LOW), named(HIGH)])
    expect(pickedTurn()).toBe(0)
    expect(lit('chord-0')).toBe(true)
    expect(lit('every-8')).toBe(true)
    expect(aside()).toBe(`${named(0)} ${named(HIGH)} ${named(LOW)} ${named(HIGH)} · every 8`)
    expect(infoOf('turn-2')?.title).toBe('Turn 3')
    expect(infoOf('turn-2')?.text).toContain(`on turn 3 of 4: ${named(LOW)}, ${chordStepWords(LOW)} from the sound's own.`)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('picks a turn under a press, which asks nothing of the stroke, and lights the chord that turn is on', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [0, HIGH, LOW], every: 4 } }) })
    press('turn-2')
    expect(pickedTurn()).toBe(2)
    expect(CHOICES.filter((step) => lit(`chord-${step}`))).toEqual([LOW])
    press('turn-1')
    expect(pickedTurn()).toBe(1)
    expect(CHOICES.filter((step) => lit(`chord-${step}`))).toEqual([HIGH])
    expect(spies.onChords).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // A chord then says which turn it would move.
    expect(infoOf(`chord-${MID}`)?.text).toContain(`Puts turn 2 on ${named(MID)}`)
  })

  it('puts the picked turn on the chord pressed, and leaves the other turns and their length alone', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [0, HIGH, LOW], every: 4 } }) })
    press('turn-1')
    press(`chord-${MID}`)
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [0, MID, LOW], every: 4 })
    expect(turns()).toEqual([named(0), named(MID), named(LOW)])
    // The turn stays picked, so the next chord is its chord again.
    expect(pickedTurn()).toBe(1)
    press(`chord-${HIGH}`)
    expect(asked(spies)).toEqual({ steps: [0, HIGH, LOW], every: 4 })
    press('turn-0')
    press(`chord-${MID}`)
    expect(asked(spies)).toEqual({ steps: [MID, HIGH, LOW], every: 4 })
    press('turn-2')
    press('chord-0')
    expect(asked(spies)).toEqual({ steps: [MID, HIGH, 0], every: 4 })
    expect(spies.onChords).toHaveBeenCalledTimes(4)
    expect(aside()).toBe(`${named(MID)} ${named(HIGH)} ${named(0)} · every 4`)
    expect(isOpen()).toBe(true)
  })

  it('takes the picked turn away, and picks the one before it', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [0, HIGH, LOW], every: 4 } }) })
    press('turn-1')
    press('turn-remove')
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [0, LOW], every: 4 })
    expect(turns()).toEqual([named(0), named(LOW)])
    expect(pickedTurn()).toBe(0)
    expect(has('every')).toBe(true)
    expect(isOpen()).toBe(true)
  })

  it('goes back to one chord on every pass when one turn is left, and has no turn more to take away', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [0, HIGH, LOW], every: 8 } }) })
    // The first turn is the picked one: it goes, and the first of what is left is picked.
    press('turn-remove')
    expect(asked(spies)).toEqual({ steps: [HIGH, LOW], every: 8 })
    expect(pickedTurn()).toBe(0)
    press('turn-remove')
    expect(asked(spies)).toEqual({ steps: [LOW], every: 1 })
    expect(turns()).toEqual([named(LOW)])
    expect(has('every')).toBe(false)
    expect(aside()).toBe(everyPass(named(LOW)))
    expect(cell('turn-remove').disabled).toBe(true)
    press('turn-remove')
    expect(spies.onChords).toHaveBeenCalledTimes(2)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('adds turns up to eight, none on the chord of the turn before it, and holds + there', () => {
    const { spies } = setup()
    expect(MAX_STROKE_CHORDS).toBe(8)
    for (let n = 1; n < MAX_STROKE_CHORDS; n += 1) {
      expect(cell('turn-add').disabled, `${n} turns`).toBe(false)
      press('turn-add')
    }
    const { steps, every } = asked(spies)!
    expect(steps).toHaveLength(8)
    expect(every).toBe(4)
    expect(steps.every((step) => CHOICES.includes(step))).toBe(true)
    expect(steps.filter((step, index) => index > 0 && step === steps[index - 1])).toEqual([])
    // Each chord the sound has is used before one comes round again.
    expect(new Set(steps.slice(0, CHOICES.length)).size).toBe(CHOICES.length)
    expect(turns()).toHaveLength(8)
    expect(pickedTurn()).toBe(7)
    expect(cell('turn-add').disabled).toBe(true)
    expect(cell('turn-add').title).toBe('A stroke takes 8 chords in turn at the most.')
    expect(infoOf('turn-add')).toEqual({ title: 'Add a turn', text: 'A stroke takes 8 chords in turn at the most.' })
    press('turn-add')
    expect(spies.onChords).toHaveBeenCalledTimes(7)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('holds + on a stroke that came with eight turns, and lets one go again', () => {
    const steps = [0, HIGH, 0, LOW, 0, MID, 0, HIGH]
    const { spies } = setup({ of: stroke({ chords: { steps, every: 2 } }) })
    expect(cell('turn-add').disabled).toBe(true)
    press('turn-remove')
    expect(asked(spies)).toEqual({ steps: steps.slice(1), every: 2 })
    expect(cell('turn-add').disabled).toBe(false)
  })
})

describe('StrokeMenu, how long a chord lasts', () => {
  it('is set by a press on its cell, for all the turns, with the menu left open', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [0, HIGH], every: 4 } }) })
    press('every-8')
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [0, HIGH], every: 8 })
    expect(everies().filter((every) => lit(`every-${every}`))).toEqual([8])
    expect(aside()).toBe(`${named(0)} ${named(HIGH)} · every 8`)
    expect(isOpen()).toBe(true)
    press('every-1')
    expect(asked(spies)).toEqual({ steps: [0, HIGH], every: 1 })
    expect(lit('every-1')).toBe(true)
    // One pass is a pass.
    expect(screen.getByTestId('stroke-menu-every').textContent).toBe('Every1248pass')
    expect(aside()).toBe(`${named(0)} ${named(HIGH)} · every 1`)
  })

  it('says in the info view what each length means, in passes', () => {
    setup({ of: stroke({ chords: { steps: [0, HIGH], every: 4 } }) })
    expect(infoOf('every-1')?.title).toBe('Every pass')
    expect(infoOf('every-1')?.text).toContain('moves to its next chord every pass.')
    expect(infoOf('every-4')?.title).toBe('Every 4 passes')
    expect(infoOf('every-4')?.text).toContain('moves to its next chord every 4 passes.')
    expect(infoOf('every-4')?.text).toContain('Passes are counted from Stop')
  })

  it('offers a length nobody set here, beside the usual four, on a stroke that has it', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [0, HIGH], every: 3 } }) })
    expect(everies()).toEqual([1, 2, 3, 4, 8])
    expect(lit('every-3')).toBe(true)
    expect(infoOf('every-3')?.title).toBe('Every 3 passes')
    // Once another is picked it is one of the usual four, and the odd one is gone.
    press('every-2')
    expect(asked(spies)).toEqual({ steps: [0, HIGH], every: 2 })
    expect(everies()).toEqual([1, 2, 4, 8])
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('StrokeMenu, Random and Reset', () => {
  /** What Random draws for this sound from numbers that are always the same. */
  const drawn = randomChords(pad.id, () => 0.5)!

  it('asks for chords nobody chose and shows what was drawn, from its first turn', () => {
    expect(drawn.steps).toHaveLength(4)
    expect(drawn.steps[0]).toBe(0)
    const { spies } = setup({ of: stroke({ chords: { steps: [LOW, HIGH], every: 2 } }), random: () => drawn })
    press('turn-1')
    press('chords-random')
    expect(spies.onRandom).toHaveBeenCalledTimes(1)
    // The page gives the stroke what it drew: the menu asks for no chords of its own.
    expect(spies.onChords).not.toHaveBeenCalled()
    expect(turns()).toEqual(drawn.steps.map((step) => named(step)))
    expect(pickedTurn()).toBe(0)
    expect(everies().filter((every) => lit(`every-${every}`))).toEqual([drawn.every])
    expect(aside()).toBe(`${drawn.steps.map((step) => named(step)).join(' ')} · every ${drawn.every}`)
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('draws again under each press, and shows the last', () => {
    const second: StrokeChords = { steps: [0, LOW, MID], every: 4 }
    const draws = [drawn, second]
    const { spies } = setup({ random: () => draws.shift() })
    press('chords-random')
    expect(turns()).toEqual(drawn.steps.map((step) => named(step)))
    press('chords-random')
    expect(spies.onRandom).toHaveBeenCalledTimes(2)
    expect(turns()).toEqual(second.steps.map((step) => named(step)))
    // What is set next starts from what was drawn.
    press('turn-2')
    press(`chord-${HIGH}`)
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [0, LOW, HIGH], every: 4 })
  })

  it('shows what it did where nothing was drawn', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [LOW, HIGH], every: 2 } }), random: () => undefined })
    press('chords-random')
    expect(spies.onRandom).toHaveBeenCalledTimes(1)
    expect(turns()).toEqual([named(LOW), named(HIGH)])
    expect(lit('every-2')).toBe(true)
    expect(spies.onChords).not.toHaveBeenCalled()
  })

  it('keeps the keyboard when a press holds the cell it was on: Escape still shuts the menu', async () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [LOW, HIGH], every: 4 } }) })
    const reset = cell('chords-reset')
    // As a click with the mouse does it: the cell has the focus, and is held once it has taken the chords off.
    reset.focus()
    expect(document.activeElement).toBe(reset)
    press('chords-reset')
    expect(reset.disabled).toBe(true)
    await vi.waitFor(() => expect(document.activeElement).toBe(screen.getByTestId('stroke-menu')))
    fireEvent.keyDown(document.activeElement!, { key: 'Escape' })
    expect(spies.onClose).toHaveBeenCalledTimes(1)
    expect(isOpen()).toBe(false)
  })

  it('lets Reset take back a chord the stroke has not taken yet: its audio is still being made', () => {
    // The page gives the stroke its chords once their audio is there: until then the stroke is as it was laid.
    const { spies } = setup({ takes: false })
    expect(cell('chords-reset').disabled).toBe(true)
    press(`chord-${HIGH}`)
    expect(turns()).toEqual([named(HIGH)])
    expect(cell('chords-reset').disabled).toBe(false)
    press('chords-reset')
    expect(spies.onChords.mock.calls).toEqual([[{ steps: [HIGH], every: 1 }], [undefined]])
    expect(turns()).toEqual([named(0)])
    expect(cell('chords-reset').disabled).toBe(true)
  })

  it('takes the chords off with Reset: the stroke is on its own chord again, on every pass', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [LOW, HIGH, MID], every: 8 } }) })
    expect(cell('chords-reset').disabled).toBe(false)
    expect(cell('chords-reset').title).toBe('')
    expect(infoOf('chords-reset')).toEqual({
      title: 'Reset chords',
      text: 'Takes the chords off: the stroke plays the one chord its sound, or its variant, is on, on every pass.',
    })
    press('turn-2')
    press('chords-reset')
    expect(spies.onChords).toHaveBeenCalledTimes(1)
    expect(spies.onChords.mock.calls[0]).toEqual([undefined])
    expect(turns()).toEqual([named(0)])
    expect(pickedTurn()).toBe(0)
    expect(lit('chord-0')).toBe(true)
    expect(has('every')).toBe(false)
    expect(aside()).toBe(everyPass(named(0)))
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // With none left to take off it is held again.
    expect(cell('chords-reset').disabled).toBe(true)
    press('chords-reset')
    expect(spies.onChords).toHaveBeenCalledTimes(1)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('takes off a chord the stroke is held on, as it does chords in turn', () => {
    const { spies } = setup({ of: stroke({ chords: { steps: [HIGH], every: 1 } }) })
    expect(turns()).toEqual([named(HIGH)])
    expect(cell('chords-reset').disabled).toBe(false)
    press('chords-reset')
    expect(spies.onChords.mock.calls).toEqual([[undefined]])
    expect(turns()).toEqual([named(0)])
  })

  it('takes off turns that were added here before the stroke has taken them', () => {
    const { spies } = setup({ takes: false })
    press('turn-add')
    expect(cell('chords-reset').disabled).toBe(false)
    press('chords-reset')
    expect(asked(spies)).toBeUndefined()
    expect(spies.onChords).toHaveBeenCalledTimes(2)
    expect(turns()).toEqual([named(0)])
  })
})

describe('StrokeMenu, when the stroke changes under it', () => {
  /**
   * The menu on a page where the stroke can be put back as it was laid while
   * the menu is open (an undo), where an ask can come to nothing (`refuses`:
   * the stroke stays as it was), and where the audio can take its time
   * (`waits`: the newest ask ends on a press of "arrive", the ones before it
   * let go). The page counts every ask that ends, as the Live page does.
   */
  function Changing({ laid, refuses, waits, onChords, random }: { laid: SampleRegion; refuses: boolean; waits: boolean; onChords: (chords: StrokeChords | undefined) => void; random?: StrokeChords }) {
    const [held, setHeld] = useState(laid)
    const [ended, setEnded] = useState(0)
    const newest = useRef<{ chords: StrokeChords | undefined } | null>(null)
    const end = (chords: StrokeChords | undefined) => {
      if (!refuses) setHeld((was) => withChords(was, chords))
      setEnded((count) => count + 1)
    }
    const give = (chords: StrokeChords | undefined) => {
      if (waits) newest.current = { chords }
      else end(chords)
    }
    const arrive = () => {
      const ask = newest.current
      newest.current = null
      if (ask) end(ask.chords)
    }
    return (
      <div data-lm-theme="graphite">
        <button type="button" onClick={() => setHeld(laid)} data-testid="undo" {...infoProps('Undo', 'Puts the stroke back as it was laid.')}>
          Undo
        </button>
        <button type="button" onClick={arrive} data-testid="arrive" {...infoProps('Arrive', 'Ends the newest ask: its audio is made.')}>
          Arrive
        </button>
        <StrokeMenu
          at={{ x: 100, y: 50 }}
          stroke={held}
          shift={0}
          seed={0}
          pass={0}
          way={{ ...wayShown(held, { seed: 0 }), asksEnded: 0 }}
          onWay={() => {}}
          onHearPass={() => {}}
          onStay={() => {}}
          asksEnded={ended}
          onAgain={() => {}}
          vary={VARY}
          onVary={() => {}}
          onChance={() => {}}
          onReverse={() => {}}
          onMute={() => {}}
          onDelete={() => {}}
          onChords={(chords) => {
            onChords(chords)
            give(chords)
          }}
          onRandom={() => {
            if (random) give(random)
            return random
          }}
          onClose={() => {}}
        />
      </div>
    )
  }

  function changing({ laid = stroke(), refuses = false, waits = false, random }: { laid?: SampleRegion; refuses?: boolean; waits?: boolean; random?: StrokeChords } = {}) {
    const onChords = vi.fn<(chords: StrokeChords | undefined) => void>()
    render(<Changing laid={laid} refuses={refuses} waits={waits} onChords={onChords} random={random} />)
    return { onChords, undo: () => fireEvent.click(screen.getByTestId('undo')), arrive: () => fireEvent.click(screen.getByTestId('arrive')) }
  }

  it('says what the stroke has after an undo, and the next press builds on that', () => {
    const { onChords, undo } = changing({ random: { steps: [0, HIGH, LOW, MID], every: DEFAULT_CHORD_PASSES } })
    press('chords-random')
    expect(turns()).toEqual([0, HIGH, LOW, MID].map((step) => named(step)))
    undo()
    // The stroke is on its own chord again, and so is the menu.
    expect(turns()).toEqual([named(0)])
    expect(has('every-4')).toBe(false)
    press('turn-add')
    // Two turns, not the four that were undone and one more.
    expect(onChords).toHaveBeenLastCalledWith({ steps: [0, chordToAdd([0], CHOICES)], every: DEFAULT_CHORD_PASSES })
    expect(turns()).toHaveLength(2)
  })

  it('follows an undo back to the chords the stroke had before, and how long each lasted', () => {
    const laid = stroke({ chords: { steps: [0, LOW], every: 2 } })
    const { undo } = changing({ laid })
    press('every-8')
    press('turn-add')
    expect(turns()).toHaveLength(3)
    expect(lit('every-8')).toBe(true)
    undo()
    expect(turns()).toEqual([named(0), named(LOW)])
    expect(lit('every-2')).toBe(true)
  })

  it('keeps the turn that was picked where the stroke still has it, and the last one where it has fewer', () => {
    const laid = stroke({ chords: { steps: [0, LOW], every: 2 } })
    const { undo } = changing({ laid })
    press('turn-add')
    press('turn-add')
    expect(pickedTurn()).toBe(3)
    undo()
    expect(pickedTurn()).toBe(1)
  })

  it('goes back to what the stroke has when an ask comes to nothing', () => {
    const { onChords } = changing({ refuses: true })
    press('turn-add')
    // It was asked for, the stroke did not take it, and the menu does not say it has.
    expect(onChords).toHaveBeenCalledTimes(1)
    expect(turns()).toEqual([named(0)])
    press(`chord-${HIGH}`)
    expect(onChords).toHaveBeenLastCalledWith({ steps: [HIGH], every: 1 })
    expect(lit('chord-0')).toBe(true)
  })

  it('goes back when what Random drew is not taken either', () => {
    changing({ refuses: true, random: { steps: [0, HIGH, LOW, MID], every: DEFAULT_CHORD_PASSES } })
    press('chords-random')
    expect(turns()).toEqual([named(0)])
  })

  it('says one chord once turns that are all the sound\'s own have arrived as none', () => {
    const { onChords, arrive } = changing({ waits: true })
    press('turn-add')
    // The turn that was added is put on the sound's own chord before the first ask has arrived.
    press('chord-0')
    expect(onChords).toHaveBeenLastCalledWith({ steps: [0, 0], every: DEFAULT_CHORD_PASSES })
    expect(turns()).toEqual([named(0), named(0)])
    arrive()
    // The stroke took that as no chords of its own, which is what it had: the menu says so all the same.
    expect(turns()).toEqual([named(0)])
    expect(has('every-4')).toBe(false)
    press('turn-add')
    expect(onChords).toHaveBeenLastCalledWith({ steps: [0, chordToAdd([0], CHOICES)], every: DEFAULT_CHORD_PASSES })
  })

  it('says what was asked for until it arrives, and the same once it has', () => {
    const { arrive } = changing({ waits: true })
    press('turn-add')
    press(`chord-${HIGH}`)
    expect(turns()).toEqual([named(0), named(HIGH)])
    arrive()
    expect(turns()).toEqual([named(0), named(HIGH)])
    expect(lit('every-4')).toBe(true)
    expect(pickedTurn()).toBe(1)
  })

  it('still says what was asked for while the stroke has not taken it yet', () => {
    setup({ takes: false })
    press('turn-add')
    expect(turns()).toHaveLength(2)
    press(`chord-${HIGH}`)
    expect(turns()[1]).toBe(named(HIGH))
  })

  it('leaves no control without its Info text', () => {
    changing()
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('StrokeMenu, a turn on a chord the sound is no longer offered', () => {
  // A piece saved when the sound was offered that chord: the library still plays it there, and the stroke keeps it.
  beforeEach(() => dropped.add(WAS))
  const laid = () => stroke({ chords: { steps: [WAS, MID], every: 4 } })
  const offeredNow = () => chordChoices(pad.id)
  /** Whether the stroke would take what the menu last asked for it. */
  const taken = (of: SampleRegion, spies: Spies) => strokesGivenChords([of], [{ id: of.id, chords: asked(spies) }], 0)
  const said = (step: number) => `${named(step)} is not among the chords this sound is offered: the turn stays there until it is put on one of the chords below.`

  it('names the turn like any other, lights no chord for it, and offers the chords the sound is offered now', () => {
    setup({ of: laid() })
    expect(offeredNow()).toEqual(CHOICES.filter((step) => step !== WAS))
    expect(turns()).toEqual([named(WAS), named(MID)])
    expect(pickedTurn()).toBe(0)
    expect(aside()).toBe(`${named(WAS)} ${named(MID)} · every 4`)
    expect(offered()).toEqual(offeredNow())
    expect(offeredNow().filter((step) => lit(`chord-${step}`))).toEqual([])
    press('turn-1')
    expect(offeredNow().filter((step) => lit(`chord-${step}`))).toEqual([MID])
  })

  it('says in the info view that the chord is not one the sound is offered, on that turn and no other', () => {
    setup({ of: laid() })
    expect(infoOf('turn-0')?.text).toBe(
      `The chord this stroke plays on turn 1 of 2: ${named(WAS)}, ${chordStepWords(WAS)} from the sound's own. A press picks this turn, and a chord below then puts it somewhere else. ${said(WAS)}`,
    )
    expect(infoOf('turn-1')?.text).not.toContain('is not among the chords')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('changes the other turns around it, and the stroke takes each ask', () => {
    const of = laid()
    const { spies } = setup({ of })
    press('turn-1')
    press(`chord-${HIGH}`)
    expect(asked(spies)).toEqual({ steps: [WAS, HIGH], every: 4 })
    expect(taken(of, spies)).toMatchObject({ given: [{ chords: { steps: [WAS, HIGH], every: 4 } }], refused: [] })
    press('turn-add')
    expect(asked(spies)?.steps.slice(0, 2)).toEqual([WAS, HIGH])
    expect(asked(spies)?.steps).toHaveLength(3)
    // A turn is never added on it: it is not one of the chords offered.
    expect(asked(spies)?.steps[2]).not.toBe(WAS)
    expect(taken(of, spies).refused).toEqual([])
    press('every-2')
    expect(asked(spies)).toMatchObject({ every: 2 })
    expect(taken(of, spies).refused).toEqual([])
    expect(turns()[0]).toBe(named(WAS))
  })

  it('puts that turn somewhere else under a chord pressed, after which the menu has no cell to put it back', () => {
    const of = laid()
    const { spies } = setup({ of })
    press(`chord-${LOW}`)
    expect(spies.onChords).toHaveBeenCalledExactlyOnceWith({ steps: [LOW, MID], every: 4 })
    expect(taken(of, spies).refused).toEqual([])
    expect(turns()).toEqual([named(LOW), named(MID)])
    expect(offered()).toEqual(offeredNow())
    expect(has(`chord-${WAS}`)).toBe(false)
    expect(infoOf('turn-0')?.text).not.toContain('is not among the chords')
  })

  it('holds a stroke that is on it alone, and lets a turn be added beside it', () => {
    const of = stroke({ chords: { steps: [WAS], every: 1 } })
    const { spies } = setup({ of })
    expect(turns()).toEqual([named(WAS)])
    expect(aside()).toBe(everyPass(named(WAS)))
    press('turn-add')
    expect(asked(spies)).toMatchObject({ every: DEFAULT_CHORD_PASSES })
    expect(asked(spies)?.steps[0]).toBe(WAS)
    expect(taken(of, spies).refused).toEqual([])
  })

  it('says the same of a turn on a chord the library cannot put the sound on, which the stroke keeps only until its turns change', () => {
    // As a piece written by hand has it: that turn is the sound's own chord under another name.
    const of = stroke({ chords: { steps: [NEVER, MID], every: 4 } })
    const { spies } = setup({ of })
    expect(turns()).toEqual([named(NEVER), named(MID)])
    expect(infoOf('turn-0')?.text).toContain(said(NEVER))
    // Its other turn changed with that one left: the stroke takes none of it.
    press('turn-1')
    press(`chord-${HIGH}`)
    expect(asked(spies)).toEqual({ steps: [NEVER, HIGH], every: 4 })
    expect(taken(of, spies).given).toEqual([])
    expect(taken(of, spies).refused[0].why).toContain(`cannot be put ${chordStepWords(NEVER)} (${NEVER})`)
    // That turn put on a chord below, it does.
    press('turn-0')
    press(`chord-${LOW}`)
    expect(asked(spies)).toEqual({ steps: [LOW, HIGH], every: 4 })
    expect(taken(of, spies).refused).toEqual([])
  })
})

describe('StrokeMenu, a stroke whose sound has no chords', () => {
  it('says that a stroke of audio has none, and offers no chord, turn or length', () => {
    const rain = { id: 7, name: 'Rain', url: '/rain.wav' }
    expect(isFactorySampleId(rain.id)).toBe(false)
    const { spies } = setup({ of: stroke({}, rain), againHeld: 'This stroke plays as it is: only factory sounds vary.' })
    expect(screen.getByTestId('stroke-menu-chords-held').textContent).toBe('"Rain" is audio: only factory sounds have chords to change.')
    expect(offered()).toEqual([])
    expect(cells('turn')).toEqual([])
    expect(everies()).toEqual([])
    expect(has('chords-random')).toBe(false)
    expect(has('chords-reset')).toBe(false)
    // The part stays, so the menu says where chords would be, and its row says there are none.
    expect(screen.getByTestId('stroke-menu-chords').firstElementChild?.textContent).toBe('Chordsnone')
    expect(undescribedControls(document.body)).toEqual([])
    // What is not about chords is the stroke's all the same.
    press('mute')
    expect(spies.onMute).toHaveBeenCalledTimes(1)
    expect(isOpen()).toBe(false)
  })

  it('says so of audio that was given chords somewhere else too, and shows none of them', () => {
    setup({ of: stroke({ chords: { steps: [0, 3], every: 4 } }, { id: 42, name: 'Take 3', url: '/take.wav' }) })
    expect(isFactorySampleId(42)).toBe(false)
    expect(screen.getByTestId('stroke-menu-chords-held').textContent).toContain('"Take 3" is audio')
    expect(offered()).toEqual([])
    expect(aside()).toBe('none')
  })

  it('says why of a factory sound made of another sound\'s audio, and of one that has not arrived', () => {
    setup({ of: stroke({}, cloud) })
    expect(isFactorySampleId(cloud.id)).toBe(true)
    expect(screen.getByTestId('stroke-menu-chords-held').textContent).toBe(
      `"${cloud.name}" is made of another sound's audio and has no chord to move.`,
    )
    expect(offered()).toEqual([])
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    // A sound of a pack that is not fetched yet: its number is the library's, its notes are not here.
    const later = { id: FACTORY_SAMPLE_ID_BASE + 900_000, name: 'Far bell', url: 'factory:far-bell' }
    expect(isFactorySampleId(later.id)).toBe(true)
    expect(factorySample(later.id)).toBeUndefined()
    setup({ of: stroke({}, later) })
    expect(screen.getByTestId('stroke-menu-chords-held').textContent).toBe(
      '"Far bell" is still arriving: its chords can be changed once it is here.',
    )
    expect(offered()).toEqual([])
  })

  it('says of a loop played on a kit that its keys are drums, and offers no chord', () => {
    const beat = FACTORY_SAMPLES.find((sample) => sample.sound.kit)!
    setup({ of: stroke({}, beat) })
    expect(screen.getByTestId('stroke-menu-chords-held').textContent).toBe(
      `"${beat.name}" is played on a kit: its keys are drums, so it has no chord to change.`,
    )
    expect(offered()).toEqual([])
    expect(cells('turn')).toEqual([])
    expect(has('chords-random')).toBe(false)
    expect(aside()).toBe('none')
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('StrokeMenu, the names of the chords', () => {
  it('are said beside the heading in the key of the piece, in order', () => {
    const chords: StrokeChords = { steps: [0, HIGH, LOW], every: 2 }
    setup({ of: stroke({ chords }) })
    expect(aside()).toBe(`${chords.steps.map((step) => chordNameOf(pad.id, step, 0)).join(' ')} · every 2`)
    cleanup()
    // The same stroke in a piece two semitones up: every chord is named a tone higher.
    setup({ of: stroke({ chords }), shift: 2 })
    expect(aside()).toBe(`${chords.steps.map((step) => chordNameOf(pad.id, step, 2)).join(' ')} · every 2`)
    expect(chordNameOf(pad.id, 0, 2)).not.toBe(chordNameOf(pad.id, 0, 0))
  })

  it('are the same on the turns and on the chords offered, whatever the key', () => {
    for (const shift of [0, 2, -5]) {
      setup({ of: stroke({ chords: { steps: [LOW, 0], every: 4 } }), shift })
      expect(turns(), String(shift)).toEqual([chordNameOf(pad.id, LOW, shift), chordNameOf(pad.id, 0, shift)])
      expect(cells('chord').map((each) => each.textContent), String(shift)).toEqual(CHOICES.map((step) => chordNameOf(pad.id, step, shift)))
      expect(infoOf(`chord-${LOW}`)?.title, String(shift)).toBe(chordNameOf(pad.id, LOW, shift))
      cleanup()
    }
  })

  it('are one chord\'s name alone for a stroke on one chord', () => {
    setup({ of: stroke({ chords: { steps: [HIGH], every: 1 } }), shift: 2 })
    expect(aside()).toBe(everyPass(chordNameOf(pad.id, HIGH, 2)))
  })
})

describe('chordToAdd', () => {
  /** Every list of up to four turns of these chords. */
  function lists(choices: readonly number[], longest: number): number[][] {
    let last: number[][] = [[]]
    const all: number[][] = []
    for (let length = 1; length <= longest; length += 1) {
      last = last.flatMap((list) => choices.map((step) => [...list, step]))
      all.push(...last)
    }
    return all
  }
  /** The chords of every sound of the library that has more than one, each set once. */
  const SOUNDS = [...new Map(FACTORY_SAMPLES.map((sample) => chordChoices(sample.id)).filter((choices) => choices.length > 1).map((choices) => [choices.join(), choices])).values()]

  it('is a fourth up from the sound\'s own chord where the sound can go there, the nearest of the usual moves', () => {
    expect(chordToAdd([0], [-3, -2, -1, 0, 1, 2, 3])).toBe(3)
    // Then a third down, a third up, a fourth down, a step either way.
    expect(chordToAdd([0, 3], [-3, -2, -1, 0, 1, 2, 3])).toBe(-2)
    expect(chordToAdd([0, 3, -2], [-3, -2, -1, 0, 1, 2, 3])).toBe(2)
    expect(chordToAdd([0, 3, -2, 2], [-3, -2, -1, 0, 1, 2, 3])).toBe(-3)
    expect(chordToAdd([0, 3, -2, 2, -3], [-3, -2, -1, 0, 1, 2, 3])).toBe(1)
    expect(chordToAdd([0, 3, -2, 2, -3, 1], [-3, -2, -1, 0, 1, 2, 3])).toBe(-1)
    // A sound that cannot go a fourth up starts on the next of them it can.
    expect(chordToAdd([0], [-2, 0, 1])).toBe(-2)
    expect(chordToAdd([0], [0, 1])).toBe(1)
    // And its own chord is the last it comes to.
    expect(chordToAdd([3, -2, 2, -3, 1, -1], [-3, -2, -1, 0, 1, 2, 3])).toBe(0)
  })

  it('never repeats the turn before it, for any turns of any sound of the library', () => {
    expect(SOUNDS.length).toBeGreaterThan(1)
    for (const choices of SOUNDS) {
      for (const steps of lists(choices, 4)) {
        const added = chordToAdd(steps, choices)
        expect(added, `${steps} of ${choices}`).not.toBe(steps[steps.length - 1])
        expect(choices, `${steps} of ${choices}`).toContain(added)
      }
    }
  })

  it('prefers a chord the turns do not have, while the sound has one', () => {
    for (const choices of SOUNDS) {
      for (const steps of lists(choices, 4)) {
        const added = chordToAdd(steps, choices)
        const unused = choices.filter((step) => !steps.includes(step))
        if (unused.length > 0) expect(unused, `${steps} of ${choices}`).toContain(added)
      }
    }
  })

  it('comes round to a chord the turns have once they have them all, still not the last one', () => {
    const all = [-3, -1, 0, 1, 2, 3]
    expect(chordToAdd([0, 3, 2, -3, 1, -1], all)).toBe(3)
    expect(chordToAdd([0, 2, -3, 1, -1, 3], all)).toBe(2)
    // Two chords take turns with each other.
    expect(chordToAdd([0, 1], [0, 1])).toBe(0)
    expect(chordToAdd([0, 1, 0], [0, 1])).toBe(1)
  })

  it('has only the chord there is where the sound has one, and its own where there are no turns', () => {
    expect(chordToAdd([0], [0])).toBe(0)
    expect(chordToAdd([2], [])).toBe(2)
    expect(chordToAdd([], [])).toBe(0)
    expect(chordToAdd([], [-3, 0, 3])).toBe(3)
  })
})
