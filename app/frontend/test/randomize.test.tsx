// @vitest-environment jsdom
//
// What is left to chance about a stroke, where it is met on a wide screen
// (`pages/live/randomize.tsx`): the block at the head of a painted sound's
// chain (`randomize-block.tsx`) with its two-by-two form and its fold, the
// menu of a sample in the list, and the right-click on a row of the list
// that opens it. The same section in the
// menu of a stroke is in stroke-menu.test.tsx, the block's place in the chain
// in device-strip.test.tsx, and what a small screen keeps in its bar in
// paint-toolbar.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { useState, type ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { VARY_KINDS, VARY_STEP, type VaryAmounts } from '@/audio/factory-sounds'
import { CHANCE_CHOICES } from '@/audio/passes'
import { shortcutLabel } from '@/pages/live/keymap'
import { PLAYS_AS_IT_IS, SampleMenu, VARY_FIELDS, type RandomizeTools } from '@/pages/live/randomize'
import RandomizeBlock from '@/pages/live/randomize-block'
import SampleBrowser, { type FactorySampleItem } from '@/pages/live/sample-browser'
import { SOUND_WAITS, type SoundTools } from '@/pages/live/sound-rows'
import { switchedOffNote } from '@/pages/live/station-words'
import { DEFAULT_VARY } from '@/pages/live/stroke-variants'
import { SwitchedOffContext } from '@/pages/live/use-station-notes'

import { undescribedControls } from './info-coverage'
import { drawn, sliderPart } from './pro-hand'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const VARY: VaryAmounts = { chords: 40, speed: 25, pattern: 50, touch: 50 }
const LABELS = VARY_KINDS.map((kind) => VARY_FIELDS[kind].label)

describe('the names of what varies', () => {
  it('are Chords, Speed, Pattern and Touch, in that order, and the amounts a browser starts with are steps', () => {
    expect(LABELS).toEqual(['Chords', 'Speed', 'Pattern', 'Touch'])
    for (const kind of VARY_KINDS) expect(DEFAULT_VARY[kind] % VARY_STEP, kind).toBe(0)
  })
})

// The block ----------------------------------------------------------------------------------------------------

interface BlockSpies {
  onChange: ReturnType<typeof vi.fn<(amounts: Partial<VaryAmounts>) => void>>
  onAgain: ReturnType<typeof vi.fn>
  onChance: ReturnType<typeof vi.fn<(chance: number) => void>>
}

/** The block on a page that keeps the amounts and the stroke's chance, as the live page does. */
function Block({ tools, spies }: { tools: Pick<RandomizeTools, 'sound' | 'stroke'>; spies: BlockSpies }) {
  const [amounts, setAmounts] = useState(VARY)
  const [stroke, setStroke] = useState(tools.stroke)
  return (
    <div data-lm-theme="graphite">
      <RandomizeBlock
        amounts={amounts}
        onChange={(changed) => {
          spies.onChange(changed)
          setAmounts((was) => ({ ...was, ...changed }))
        }}
        onAgain={spies.onAgain}
        sound={tools.sound}
        stroke={stroke}
        onChance={(chance) => {
          spies.onChance(chance)
          setStroke((was) => was && { ...was, chance })
        }}
      />
    </div>
  )
}

const FACTORY = { name: 'Low drone', varies: true }
const TAKE = { name: 'Rain on tin', varies: false }

function block(tools: Partial<Pick<RandomizeTools, 'sound' | 'stroke'>> = {}, main?: string | null) {
  const spies: BlockSpies = { onChange: vi.fn(), onAgain: vi.fn(), onChance: vi.fn() }
  const page = <Block tools={{ sound: FACTORY, stroke: null, ...tools }} spies={spies} />
  render(main === undefined ? page : <SwitchedOffContext value={{ main }}>{page}</SwitchedOffContext>)
  return spies
}

/** The knob of the kind with this name, as the page holds it: what the info view and a mapped key are told of. */
const host = (label: string) => screen.getByTestId(`randomize-${VARY_KINDS[LABELS.indexOf(label)]}`)
const knob = (label: string) => sliderPart(host(label))
/** A key on it, and the knob drawn again after it. */
async function keys(label: string, key: string, more: { shiftKey?: boolean } = {}): Promise<void> {
  fireEvent.keyDown(knob(label), { key, ...more })
  await drawn()
}
const amountOf = (label: string) => Number(knob(label).getAttribute('aria-valuenow'))
const again = () => screen.getByTestId('randomize-again') as HTMLButtonElement
const chance = () => screen.getByTestId('randomize-chance') as HTMLSelectElement
const infoOf = (element: Element) => resolveInfo(element, document.body)

describe('RandomizeBlock, the block at the head of a painted sound\'s chain', () => {
  it('is a device named Randomize with a line to drag for each kind of Vary, at the amounts it is given', async () => {
    block()
    await drawn()
    const frame = screen.getByTestId('device-randomize')
    expect(within(frame).getByRole('heading').textContent).toBe('Randomize')
    expect([...screen.getByTestId('randomize-vary').querySelectorAll<HTMLElement>('pro-slider')].map((each) => sliderPart(each).getAttribute('aria-label'))).toEqual(LABELS)
    expect(LABELS.map((label) => knob(label).getAttribute('aria-valuetext'))).toEqual(VARY_KINDS.map((kind) => `${VARY[kind]}%`))
    expect(LABELS.map(amountOf)).toEqual(VARY_KINDS.map((kind) => VARY[kind]))
    for (const label of LABELS) {
      expect(knob(label).getAttribute('aria-valuemin'), label).toBe('0')
      expect(knob(label).getAttribute('aria-valuemax'), label).toBe('100')
    }
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('moves one amount a step under a key on its knob, and leaves the others', async () => {
    const spies = block()
    await drawn()
    await keys('Speed', 'ArrowUp')
    expect(spies.onChange).toHaveBeenLastCalledWith({ speed: VARY.speed + VARY_STEP })
    expect(amountOf('Speed')).toBe(VARY.speed + VARY_STEP)
    await keys('Touch', 'ArrowDown')
    expect(spies.onChange).toHaveBeenLastCalledWith({ touch: VARY.touch - VARY_STEP })
    expect(LABELS.map(amountOf)).toEqual([VARY.chords, VARY.speed + VARY_STEP, VARY.pattern, VARY.touch - VARY_STEP])
    // Each call names the one kind that changed: the page keeps the rest.
    for (const [changed] of spies.onChange.mock.calls) expect(Object.keys(changed)).toHaveLength(1)
  })

  it('says of each knob what its kind does, and that the amounts are one setting for every sound', async () => {
    block()
    await drawn()
    for (const kind of VARY_KINDS) {
      const { label, says } = VARY_FIELDS[kind]
      const text = infoOf(host(label))?.text ?? ''
      expect(text, kind).toContain(says)
      expect(text, kind).toContain('One setting for every sound')
    }
    // The block's name says where else the same settings are.
    expect(infoOf(within(screen.getByTestId('device-randomize')).getByRole('heading'))?.text).toContain('right-click menu of a stroke and of a sample in the list')
  })

  it('has Again for the strokes just laid while no stroke is selected, and says to select one for how often it sounds', () => {
    const spies = block()
    expect(again().disabled).toBe(false)
    expect(again().title).toBe(`Vary again: another variant of its sound for the strokes just laid (${shortcutLabel('stroke.vary')})`)
    expect(infoOf(again())?.text).toContain('Gives the strokes just laid another variant of their sounds')
    fireEvent.click(again())
    expect(spies.onAgain).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('randomize-chance')).toBeNull()
    expect(screen.getByTestId('randomize-no-stroke').textContent).toBe('Select a stroke to set how often it sounds.')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('has Again and how often it sounds for the selected stroke, every share of the passes among the choices', () => {
    const spies = block({ stroke: { name: 'Low drone', varies: true, chance: 2 / 3 } })
    expect(again().title).toContain('the selected stroke')
    expect(infoOf(again())?.text).toContain('Gives the selected stroke another variant of its sound')
    expect([...chance().options].map((option) => option.textContent)).toEqual(CHANCE_CHOICES.map((choice) => choice.label))
    expect(chance().selectedOptions[0].textContent).toBe('2 in 3')
    expect(infoOf(chance())?.text).toContain('2 in 3 passes of the loop now')
    fireEvent.change(chance(), { target: { value: String(1 / 4) } })
    expect(spies.onChance).toHaveBeenLastCalledWith(1 / 4)
    expect(chance().selectedOptions[0].textContent).toBe('1 in 4')
    expect(screen.queryByTestId('randomize-no-stroke')).toBeNull()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('holds the knobs at a sound that does not vary and says why, and still sets how often its stroke sounds', async () => {
    const spies = block({ sound: TAKE, stroke: { name: 'Rain on tin', varies: false, chance: 1 } })
    await drawn()
    const why = `Rain on tin plays as it is: ${PLAYS_AS_IT_IS}`
    for (const label of LABELS) {
      expect(knob(label).getAttribute('aria-disabled'), label).toBe('true')
      expect(infoOf(host(label))?.text, label).toContain(why)
      await keys(label, 'ArrowUp')
    }
    expect(spies.onChange).not.toHaveBeenCalled()
    expect(again().disabled).toBe(true)
    expect(again().title).toBe(`This stroke plays as it is: ${PLAYS_AS_IT_IS}`)
    fireEvent.change(chance(), { target: { value: '0.5' } })
    expect(spies.onChance).toHaveBeenLastCalledWith(0.5)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('leaves Again to the selected stroke, whatever the sound in hand is: a stroke that varies is varied where the knobs are held', async () => {
    const spies = block({ sound: TAKE, stroke: { name: 'Low drone', varies: true, chance: 1 } })
    await drawn()
    for (const label of LABELS) expect(knob(label).getAttribute('aria-disabled'), label).toBe('true')
    expect(again().disabled).toBe(false)
    fireEvent.click(again())
    expect(spies.onAgain).toHaveBeenCalledTimes(1)
  })

  it('moves an amount a whole step under a key with Shift too: a tenth of a step would be rounded away', async () => {
    const spies = block()
    await drawn()
    await keys('Chords', 'ArrowUp', { shiftKey: true })
    expect(spies.onChange).toHaveBeenLastCalledWith({ chords: VARY.chords + VARY_STEP })
    expect(amountOf('Chords')).toBe(VARY.chords + VARY_STEP)
  })

  it('holds the knobs on a remote, where Vary is switched off, and leaves Again to be pressed: the main station answers it', async () => {
    const spies = block({ stroke: { name: 'Low drone', varies: true, chance: 1 } }, 'Studio')
    await drawn()
    for (const label of LABELS) {
      expect(knob(label).getAttribute('aria-disabled'), label).toBe('true')
      expect(infoOf(host(label))?.text, label).toContain(switchedOffNote('vary', 'Studio').info)
    }
    expect(again().disabled).toBe(false)
    fireEvent.click(again())
    expect(spies.onAgain).toHaveBeenCalledTimes(1)
  })
})

// The block where it takes less room ----------------------------------------------------------------------------

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
/** That one section of the stylesheet: later rounds have sections of their own after it. */
const lessRoom = (() => {
  const from = css.indexOf('/* --- Randomize at the head of a chain takes less room (round four) --- */')
  const next = css.indexOf('\n/* --- ', from + 1)
  return next < 0 ? css.slice(from) : css.slice(from, next)
})()

/** The declarations of the rule with this selector, in that section. */
function rule(selector: string): string {
  const at = lessRoom.indexOf(`${selector} {`)
  return at < 0 ? '' : lessRoom.slice(at, lessRoom.indexOf('}', at))
}

/** The block on a page that keeps whether it is open, as the live page does. */
function Folding({ starts = true, square = false, onOpenChange = () => {} }: { starts?: boolean; square?: boolean; onOpenChange?: (open: boolean) => void }) {
  const [open, setOpen] = useState(starts)
  return (
    <div data-lm-theme="graphite">
      <RandomizeBlock
        amounts={VARY}
        onChange={() => {}}
        onAgain={() => {}}
        sound={FACTORY}
        stroke={{ name: 'Low drone', varies: true, chance: 1 }}
        onChance={() => {}}
        square={square}
        open={open}
        onOpenChange={(next) => {
          onOpenChange(next)
          setOpen(next)
        }}
      />
    </div>
  )
}

const frame = () => screen.getByTestId('device-randomize')

describe('RandomizeBlock where the bar has the rows: its amounts in one column', () => {
  it('is about half as wide and says so to the stylesheet, and keeps them two by two where the strip does not ask', () => {
    render(<Folding square />)
    expect(frame().className).toContain('w-[132px]')
    expect(frame().querySelector('.al-randomize')?.hasAttribute('data-square')).toBe(true)
    // Every control is there as it was.
    for (const id of ['randomize-vary', 'randomize-chords', 'randomize-speed', 'randomize-pattern', 'randomize-touch', 'randomize-again', 'randomize-chance']) {
      expect(within(frame()).getByTestId(id), id).toBeTruthy()
    }
    cleanup()
    render(<Folding />)
    expect(frame().className).toContain('w-[240px]')
    expect(frame().querySelector('.al-randomize')?.hasAttribute('data-square')).toBe(false)
  })

  it('has a rule that stands the amounts in one column, with Vary again over How often and the word over its choice', () => {
    expect(rule('.al-randomize[data-square] .al-randomize__amounts')).toContain('grid-template-columns: minmax(0, 1fr);')
    expect(rule('.al-randomize[data-square] .al-randomize__line')).toContain('flex-direction: column;')
    expect(rule('.al-randomize[data-square] .al-randomize__sounds')).toContain('flex-direction: column;')
    // The flat forms are the bar's own, measured by the block: the square one is not laid out by a height of its own.
    expect(lessRoom).not.toContain('@container randomize (')
  })
})

describe('RandomizeBlock folded to a spine', () => {
  it('has no fold where the page gives it none, and is open', () => {
    block()
    expect(screen.queryByTestId('randomize-fold')).toBeNull()
    expect(screen.queryByTestId('randomize-spine')).toBeNull()
    expect(screen.getByTestId('randomize-vary')).toBeTruthy()
  })

  it('folds on the cell in its head to a spine that names it, and a press on the spine opens it again', () => {
    const onOpenChange = vi.fn()
    render(<Folding onOpenChange={onOpenChange} />)
    const cell = screen.getByTestId('randomize-fold')
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    expect(cell.getAttribute('aria-label')).toBe('Fold Randomize')
    fireEvent.click(cell)
    expect(onOpenChange).toHaveBeenLastCalledWith(false)
    // The spine is the block still, by the same name, with nothing of its controls on it.
    expect(frame().hasAttribute('data-folded')).toBe(true)
    expect(frame().getAttribute('aria-label')).toBe('Randomize')
    expect(screen.queryByTestId('randomize-vary')).toBeNull()
    expect(screen.queryByTestId('randomize-fold')).toBeNull()
    const spine = screen.getByTestId('randomize-spine')
    expect(spine.textContent).toBe('Randomize')
    expect(spine.getAttribute('aria-expanded')).toBe('false')
    // The cell that was pressed is gone: the keys are on what stands in for it.
    expect(document.activeElement).toBe(spine)
    fireEvent.click(spine)
    expect(onOpenChange).toHaveBeenLastCalledWith(true)
    expect(frame().hasAttribute('data-folded')).toBe(false)
    expect(screen.getByTestId('randomize-vary')).toBeTruthy()
    expect(document.activeElement).toBe(screen.getByTestId('randomize-fold'))
  })

  it('comes up folded where the page says so, and does not take the focus for it', () => {
    render(<Folding starts={false} />)
    expect(screen.getByTestId('randomize-spine')).toBeTruthy()
    expect(document.activeElement).toBe(document.body)
  })

  it('says in the info view what the cell and the spine do, and where the settings are meanwhile', () => {
    render(<Folding />)
    expect(undescribedControls(frame())).toEqual([])
    const cell = infoOf(screen.getByTestId('randomize-fold'))
    expect(cell?.title).toBe('Fold Randomize')
    expect(cell?.text).toContain('gives its room to the effects')
    fireEvent.click(screen.getByTestId('randomize-fold'))
    expect(undescribedControls(frame())).toEqual([])
    const spine = infoOf(screen.getByTestId('randomize-spine'))
    expect(spine?.title).toBe('Randomize')
    expect(spine?.text).toContain('A press opens it again')
    expect(spine?.text).toContain('right-click menu of a stroke')
  })

  it('is a spine 28 wide with its name upright, which gives way where the bar is too low for it', () => {
    expect(rule('.al-randomize-spine')).toContain('inline-size: 28px;')
    expect(rule('.al-randomize-spine__name')).toContain('writing-mode: vertical-rl;')
    expect(lessRoom).toMatch(/@container randomize-spine \(max-height: 96px\) \{\s*\.al-randomize-spine__name \{\s*display: none;/)
  })
})

// The menu of a sample -----------------------------------------------------------------------------------------

interface MenuSpies {
  onChange: ReturnType<typeof vi.fn<(amounts: Partial<VaryAmounts>) => void>>
  onPaint: ReturnType<typeof vi.fn>
  onOpenChain: ReturnType<typeof vi.fn>
  onClean: ReturnType<typeof vi.fn>
  onPull: ReturnType<typeof vi.fn>
  onClose: ReturnType<typeof vi.fn>
}

/** What the page hands the menu for the sound's two windows: both, both held, or neither (a remote). */
type Sound = 'opens' | 'none' | { held: string }

function Menu({ sample, spies, sound }: { sample: { name: string; varies: boolean }; spies: MenuSpies; sound: Sound }) {
  const [amounts, setAmounts] = useState(VARY)
  const [open, setOpen] = useState(true)
  const tools: SoundTools | undefined = sound === 'none' ? undefined : { onClean: spies.onClean, onPull: spies.onPull, held: sound === 'opens' ? undefined : sound.held }
  return (
    <div data-lm-theme="graphite">
      {open && (
        <SampleMenu
          at={{ x: 80, y: 40 }}
          sample={sample}
          amounts={amounts}
          onChange={(changed) => {
            spies.onChange(changed)
            setAmounts((was) => ({ ...was, ...changed }))
          }}
          onPaint={spies.onPaint}
          onOpenChain={spies.onOpenChain}
          sound={tools}
          onClose={() => {
            spies.onClose()
            setOpen(false)
          }}
        />
      )}
    </div>
  )
}

function menu(sample = FACTORY, sound: Sound = 'opens') {
  const spies: MenuSpies = { onChange: vi.fn(), onPaint: vi.fn(), onOpenChain: vi.fn(), onClean: vi.fn(), onPull: vi.fn(), onClose: vi.fn() }
  render(<Menu sample={sample} spies={spies} sound={sound} />)
  return spies
}

const cell = (id: string) => screen.getByTestId(`sample-menu-${id}`) as HTMLButtonElement
const press = (id: string) => fireEvent.click(cell(id))
const isOpen = () => screen.queryByTestId('sample-menu') !== null
const shown = (kind: string) => screen.getByTestId(`sample-menu-randomize-${kind}-amount`).textContent

describe('SampleMenu, the menu of a sample in the list', () => {
  it('is the menu of that sample: what a click and a double-click on its row do, its two windows, then Randomize', () => {
    menu()
    expect(screen.getByRole('menu', { name: 'Sample Low drone' })).toBe(screen.getByTestId('sample-menu'))
    const rows = [...screen.getByTestId('sample-menu').querySelectorAll('[role="menuitem"]')].map((row) => row.getAttribute('data-testid'))
    expect(rows).toEqual([
      'sample-menu-paint',
      'sample-menu-chain',
      'sample-menu-clean',
      'sample-menu-pull',
      ...VARY_KINDS.flatMap((kind) => [`sample-menu-randomize-${kind}-less`, `sample-menu-randomize-${kind}-more`]),
    ])
    expect(cell('paint').textContent).toBe('Paint with it')
    expect(cell('chain').textContent).toBe('Open its effects')
    expect(cell('clean').textContent).toBe('Clean audio')
    expect(cell('pull').textContent).toBe('Pull instrument')
    expect(resolveInfo(cell('clean'), document.body)).toMatchObject({ title: 'Clean', text: expect.stringContaining('its sudden loud parts ringed') })
    expect(resolveInfo(cell('pull'), document.body)).toMatchObject({ title: 'Pull instrument', text: expect.stringContaining('every note and hit in it marked and named') })
    // A − is one of four: each cell is read out with its kind and where the amount is.
    expect(cell('randomize-speed-less').getAttribute('aria-label')).toBe(`Speed, now ${VARY.speed}: ${VARY_STEP} less`)
    expect(cell('randomize-speed-more').getAttribute('aria-label')).toBe(`Speed, now ${VARY.speed}: ${VARY_STEP} more`)
    expect(cell('randomize-speed-100').getAttribute('aria-label')).toBe('Speed at 100')
    const names = [...screen.getByTestId('sample-menu-randomize').querySelectorAll('button')].map((each) => each.getAttribute('aria-label'))
    expect(new Set(names).size).toBe(names.length)
    expect(screen.getByTestId('sample-menu-randomize').getAttribute('aria-label')).toBe('Randomize')
    expect(VARY_KINDS.map(shown)).toEqual(VARY_KINDS.map((kind) => String(VARY[kind])))
    // A sample is no stroke: it has none to vary again and none whose passes to share out.
    expect(screen.queryByTestId('sample-menu-randomize-chance')).toBeNull()
    expect(screen.getByTestId('sample-menu').textContent).not.toContain('Again')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('makes it the brush, opens its effects, or opens it in Clean or in Pull instrument, and shuts', () => {
    const rows = [['paint', 'onPaint'], ['chain', 'onOpenChain'], ['clean', 'onClean'], ['pull', 'onPull']] as const
    for (const [id, handler] of rows) {
      const spies = menu()
      press(id)
      expect(spies[handler], id).toHaveBeenCalledTimes(1)
      for (const [, other] of rows) if (other !== handler) expect(spies[other], `${id}: ${other}`).not.toHaveBeenCalled()
      expect(spies.onClose, id).toHaveBeenCalledTimes(1)
      expect(isOpen(), id).toBe(false)
      cleanup()
    }
  })

  it('holds Clean audio and Pull instrument until a sound can be opened, and says why', () => {
    const spies = menu(TAKE, { held: SOUND_WAITS })
    for (const id of ['clean', 'pull'] as const) {
      expect(cell(id).disabled, id).toBe(true)
      expect(resolveInfo(cell(id), document.body)?.text, id).toBe(SOUND_WAITS)
      press(id)
    }
    expect(spies.onClean).not.toHaveBeenCalled()
    expect(spies.onPull).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
    // What needs no sound opened is not held with them.
    expect(cell('paint').disabled).toBe(false)
  })

  it('has neither where the page hands it no way to open a sound, as on a remote', () => {
    menu(FACTORY, 'none')
    expect(screen.queryByTestId('sample-menu-clean')).toBeNull()
    expect(screen.queryByTestId('sample-menu-pull')).toBeNull()
    expect(cell('paint').textContent).toBe('Paint with it')
  })

  it('sets how far new strokes vary and stays open while it is set', () => {
    const spies = menu()
    press('randomize-pattern-more')
    press('randomize-pattern-more')
    expect(spies.onChange).toHaveBeenLastCalledWith({ pattern: VARY.pattern + 2 * VARY_STEP })
    expect(shown('pattern')).toBe(String(VARY.pattern + 2 * VARY_STEP))
    press('randomize-touch-0')
    expect(spies.onChange).toHaveBeenLastCalledWith({ touch: 0 })
    expect(cell('randomize-touch-0').getAttribute('aria-checked')).toBe('true')
    expect(cell('randomize-touch-less').disabled).toBe(true)
    expect(spies.onClose).not.toHaveBeenCalled()
    expect(spies.onPaint).not.toHaveBeenCalled()
    expect(isOpen()).toBe(true)
  })

  it('says why in place of the amounts at a sound that does not vary, and still paints with it', () => {
    const spies = menu(TAKE)
    expect(screen.getByTestId('sample-menu-randomize-held').textContent).toBe(`Rain on tin plays as it is: ${PLAYS_AS_IT_IS}`)
    for (const kind of VARY_KINDS) expect(screen.queryByTestId(`sample-menu-randomize-${kind}`), kind).toBeNull()
    press('paint')
    expect(spies.onPaint).toHaveBeenCalledTimes(1)
  })
})

// The right-click on a row of the list -----------------------------------------------------------------------

const DRONE: FactorySampleItem = {
  id: 1_000_000_000,
  name: 'Shipped drone',
  url: '/shipped-drone',
  kind: 'drone',
  durationSec: 16,
  description: 'Ships with the app.',
}

type BrowserProps = ComponentProps<typeof SampleBrowser>

function showBrowser(overrides: Partial<BrowserProps> = {}) {
  const props = {
    samples: [],
    factorySamples: [DRONE],
    localSamples: [],
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<BrowserProps['onPlay']>(),
    onStop: vi.fn<BrowserProps['onStop']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<BrowserProps['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    ...overrides,
  } satisfies BrowserProps
  render(<SampleBrowser {...props} />)
  return props
}

const row = (name: string) => screen.getAllByTestId('sample-row').find((item) => item.textContent.includes(name))!

describe('a right-click on a sample in the list', () => {
  it('asks for that sample\'s menu where the pointer is, and is not the browser\'s own', () => {
    const onRowMenu = vi.fn<NonNullable<BrowserProps['onRowMenu']>>()
    const props = showBrowser({ onRowMenu })
    const notPrevented = fireEvent.contextMenu(row('Shipped drone'), { clientX: 140, clientY: 260 })
    expect(notPrevented).toBe(false)
    expect(onRowMenu).toHaveBeenCalledExactlyOnceWith(expect.objectContaining({ id: DRONE.id, name: 'Shipped drone' }), { x: 140, y: 260 })
    // It asks for the menu and nothing else: the brush is whatever it was.
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(props.onPlay).not.toHaveBeenCalled()
  })

  it('opens at the row for the menu key, which has no place of its own', () => {
    const onRowMenu = vi.fn<NonNullable<BrowserProps['onRowMenu']>>()
    showBrowser({ onRowMenu })
    const item = row('Shipped drone')
    item.getBoundingClientRect = () => ({ left: 10, top: 300, right: 230, bottom: 320, width: 220, height: 20, x: 10, y: 300, toJSON: () => ({}) })
    fireEvent.contextMenu(item, { clientX: 0, clientY: 0 })
    expect(onRowMenu).toHaveBeenCalledExactlyOnceWith(expect.objectContaining({ id: DRONE.id }), { x: 34, y: 320 })
  })

  it('opens the picked row\'s menu for the menu key on the list, whose focus is the list\'s own and no row\'s', () => {
    const onRowMenu = vi.fn<NonNullable<BrowserProps['onRowMenu']>>()
    showBrowser({ onRowMenu, brushSampleId: DRONE.id })
    const item = row('Shipped drone')
    item.getBoundingClientRect = () => ({ left: 10, top: 300, right: 230, bottom: 320, width: 220, height: 20, x: 10, y: 300, toJSON: () => ({}) })
    // The key's event comes to what has the focus, with no button of a mouse behind it.
    const notPrevented = fireEvent.contextMenu(screen.getByTestId('sample-keys'), { button: 0, clientX: 120, clientY: 40 })
    expect(notPrevented).toBe(false)
    expect(onRowMenu).toHaveBeenCalledExactlyOnceWith(expect.objectContaining({ id: DRONE.id }), { x: 34, y: 320 })
  })

  it('leaves the list to the browser where no row is picked, and under a mouse on its empty part', () => {
    const onRowMenu = vi.fn<NonNullable<BrowserProps['onRowMenu']>>()
    showBrowser({ onRowMenu })
    expect(fireEvent.contextMenu(screen.getByTestId('sample-keys'), { button: 0 })).toBe(true)
    cleanup()
    showBrowser({ onRowMenu, brushSampleId: DRONE.id })
    expect(fireEvent.contextMenu(screen.getByTestId('sample-keys'), { button: 2, clientX: 120, clientY: 500 })).toBe(true)
    expect(onRowMenu).not.toHaveBeenCalled()
  })

  it('says in the info view that the row has a menu and what is in it, only where it has one', () => {
    showBrowser({ onRowMenu: vi.fn() })
    expect(resolveInfo(row('Shipped drone'), document.body)?.text).toContain('A right-click: Clean audio, Pull instrument and Randomize.')
    cleanup()
    // On a remote the two windows are the main station's to work, and the menu has neither.
    showBrowser({ onRowMenu: vi.fn(), remote: { main: 'Studio', library: false } })
    expect(resolveInfo(row('Shipped drone'), document.body)?.text).toContain('A right-click: Randomize.')
    cleanup()
    showBrowser()
    expect(resolveInfo(row('Shipped drone'), document.body)?.text).not.toContain('right-click')
  })

  it('has a cell on the row for a finger, which has no right-click: it asks for the menu under itself and picks nothing', () => {
    const onRowMenu = vi.fn<NonNullable<BrowserProps['onRowMenu']>>()
    const props = showBrowser({ onRowMenu })
    const more = within(row('Shipped drone')).getByTestId('sample-more')
    expect(more.getAttribute('aria-label')).toBe('Menu of Shipped drone')
    expect(more.getAttribute('aria-haspopup')).toBe('menu')
    // Shown under a coarse pointer alone: a mouse has the right-click, and the row keeps its room.
    expect(more.classList.contains('al-row__menu')).toBe(true)
    const look = readFileSync(join(here, '../pro/look/browser.css'), 'utf8')
    expect(look).toMatch(/\.al-row__cells > \.al-row__menu \{\s*display: none;/)
    const finger = look.slice(look.indexOf('@media (hover: none), (pointer: coarse) {'))
    expect(finger).toMatch(/\.al-row__cells > \.al-row__menu \{\s*display: inline-flex;/)
    // What the cell does is said on it, and what is in the menu.
    expect(resolveInfo(more, document.body)).toMatchObject({ title: 'Menu', text: expect.stringContaining('Clean audio') })
    more.getBoundingClientRect = () => ({ left: 190, top: 300, right: 210, bottom: 320, width: 20, height: 20, x: 190, y: 300, toJSON: () => ({}) })
    fireEvent.click(more)
    expect(onRowMenu).toHaveBeenCalledExactlyOnceWith(expect.objectContaining({ id: DRONE.id, name: 'Shipped drone' }), { x: 190, y: 320 })
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(props.onPlay).not.toHaveBeenCalled()
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    // No menu, no cell.
    showBrowser()
    expect(screen.queryByTestId('sample-more')).toBeNull()
  })

  it('is left to the browser where the page gives the list no menu, and under a finger, which is carrying the row', () => {
    showBrowser()
    expect(fireEvent.contextMenu(row('Shipped drone'), { clientX: 140, clientY: 260 })).toBe(true)
    cleanup()
    const onRowMenu = vi.fn<NonNullable<BrowserProps['onRowMenu']>>()
    showBrowser({ onRowMenu })
    const event = new MouseEvent('contextmenu', { bubbles: true, cancelable: true, clientX: 140, clientY: 260 })
    Object.defineProperty(event, 'pointerType', { value: 'touch' })
    expect(fireEvent(row('Shipped drone'), event)).toBe(true)
    expect(onRowMenu).not.toHaveBeenCalled()
  })
})
