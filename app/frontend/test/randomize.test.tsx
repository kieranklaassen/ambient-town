// @vitest-environment jsdom
//
// What is left to chance about a stroke, where it is met on a wide screen
// (`pages/live/randomize.tsx`): the block at the head of a painted sound's
// chain (`randomize-block.tsx`), the menu of a sample in the list, and the
// right-click on a row of the list that opens it. The same section in the
// menu of a stroke is in stroke-menu.test.tsx, the block's place in the chain
// in device-strip.test.tsx, and what a small screen keeps in its bar in
// paint-toolbar.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState, type ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { VARY_KINDS, VARY_STEP, type VaryAmounts } from '@/audio/factory-sounds'
import { CHANCE_CHOICES } from '@/audio/passes'
import { shortcutLabel } from '@/pages/live/keymap'
import { PLAYS_AS_IT_IS, SampleMenu, VARY_FIELDS, type RandomizeTools } from '@/pages/live/randomize'
import RandomizeBlock from '@/pages/live/randomize-block'
import SampleBrowser, { type FactorySampleItem } from '@/pages/live/sample-browser'
import { switchedOffNote } from '@/pages/live/station-words'
import { DEFAULT_VARY } from '@/pages/live/stroke-variants'
import { SwitchedOffContext } from '@/pages/live/use-station-notes'

import { undescribedControls } from './info-coverage'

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
  const drawn = <Block tools={{ sound: FACTORY, stroke: null, ...tools }} spies={spies} />
  render(main === undefined ? drawn : <SwitchedOffContext value={{ main }}>{drawn}</SwitchedOffContext>)
  return spies
}

const knob = (label: string) => screen.getByRole('slider', { name: label })
const amountOf = (label: string) => Number(knob(label).getAttribute('aria-valuenow'))
const again = () => screen.getByTestId('randomize-again') as HTMLButtonElement
const chance = () => screen.getByTestId('randomize-chance') as HTMLSelectElement
const infoOf = (element: Element) => resolveInfo(element, document.body)

describe('RandomizeBlock, the block at the head of a painted sound\'s chain', () => {
  it('is a device named Randomize with a knob for each kind of Vary, at the amounts it is given', () => {
    block()
    const frame = screen.getByTestId('device-randomize')
    expect(within(frame).getByRole('heading').textContent).toBe('Randomize')
    expect(within(screen.getByTestId('randomize-vary')).getAllByRole('slider').map((each) => each.getAttribute('aria-label'))).toEqual(LABELS)
    expect(LABELS.map(amountOf)).toEqual(VARY_KINDS.map((kind) => VARY[kind]))
    for (const label of LABELS) {
      expect(knob(label).getAttribute('aria-valuemin'), label).toBe('0')
      expect(knob(label).getAttribute('aria-valuemax'), label).toBe('100')
    }
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('moves one amount a step under a key on its knob, and leaves the others', () => {
    const spies = block()
    fireEvent.keyDown(knob('Speed'), { key: 'ArrowUp' })
    expect(spies.onChange).toHaveBeenLastCalledWith({ speed: VARY.speed + VARY_STEP })
    expect(amountOf('Speed')).toBe(VARY.speed + VARY_STEP)
    fireEvent.keyDown(knob('Touch'), { key: 'ArrowDown' })
    expect(spies.onChange).toHaveBeenLastCalledWith({ touch: VARY.touch - VARY_STEP })
    expect(LABELS.map(amountOf)).toEqual([VARY.chords, VARY.speed + VARY_STEP, VARY.pattern, VARY.touch - VARY_STEP])
    // Each call names the one kind that changed: the page keeps the rest.
    for (const [changed] of spies.onChange.mock.calls) expect(Object.keys(changed)).toHaveLength(1)
  })

  it('says of each knob what its kind does, and that the amounts are one setting for every sound', () => {
    block()
    for (const kind of VARY_KINDS) {
      const { label, says } = VARY_FIELDS[kind]
      const text = infoOf(knob(label))?.text ?? ''
      expect(text, kind).toContain(says)
      expect(text, kind).toContain('One setting for every sound')
    }
    // The block's name says where else the same settings are.
    expect(infoOf(within(screen.getByTestId('device-randomize')).getByRole('heading'))?.text).toContain('right-click menu of a stroke and of a sample in the list')
  })

  it('has Again for the strokes just laid while no stroke is selected, and says to select one for how often it sounds', () => {
    const spies = block()
    expect(again().disabled).toBe(false)
    expect(again().title).toBe(`Again: another variant of its sound for the strokes just laid (${shortcutLabel('stroke.vary')})`)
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

  it('holds the knobs at a sound that does not vary and says why, and still sets how often its stroke sounds', () => {
    const spies = block({ sound: TAKE, stroke: { name: 'Rain on tin', varies: false, chance: 1 } })
    const why = `Rain on tin plays as it is: ${PLAYS_AS_IT_IS}`
    for (const label of LABELS) {
      expect(knob(label).getAttribute('aria-disabled'), label).toBe('true')
      expect(infoOf(knob(label))?.text, label).toContain(why)
      fireEvent.keyDown(knob(label), { key: 'ArrowUp' })
    }
    expect(spies.onChange).not.toHaveBeenCalled()
    expect(again().disabled).toBe(true)
    expect(again().title).toBe(`This stroke plays as it is: ${PLAYS_AS_IT_IS}`)
    fireEvent.change(chance(), { target: { value: '0.5' } })
    expect(spies.onChance).toHaveBeenLastCalledWith(0.5)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('leaves Again to the selected stroke, whatever the sound in hand is: a stroke that varies is varied where the knobs are held', () => {
    const spies = block({ sound: TAKE, stroke: { name: 'Low drone', varies: true, chance: 1 } })
    for (const label of LABELS) expect(knob(label).getAttribute('aria-disabled'), label).toBe('true')
    expect(again().disabled).toBe(false)
    fireEvent.click(again())
    expect(spies.onAgain).toHaveBeenCalledTimes(1)
  })

  it('moves an amount a whole step under a key with Shift too: a tenth of a step would be rounded away', () => {
    const spies = block()
    fireEvent.keyDown(knob('Chords'), { key: 'ArrowUp', shiftKey: true })
    expect(spies.onChange).toHaveBeenLastCalledWith({ chords: VARY.chords + VARY_STEP })
    expect(amountOf('Chords')).toBe(VARY.chords + VARY_STEP)
  })

  it('holds the knobs on a remote, where Vary is switched off, and leaves Again to be pressed: the main station answers it', () => {
    const spies = block({ stroke: { name: 'Low drone', varies: true, chance: 1 } }, 'Studio')
    for (const label of LABELS) {
      expect(knob(label).getAttribute('aria-disabled'), label).toBe('true')
      expect(infoOf(knob(label))?.text, label).toContain(switchedOffNote('vary', 'Studio').info)
    }
    expect(again().disabled).toBe(false)
    fireEvent.click(again())
    expect(spies.onAgain).toHaveBeenCalledTimes(1)
  })
})

// The menu of a sample -----------------------------------------------------------------------------------------

interface MenuSpies {
  onChange: ReturnType<typeof vi.fn<(amounts: Partial<VaryAmounts>) => void>>
  onPaint: ReturnType<typeof vi.fn>
  onOpenChain: ReturnType<typeof vi.fn>
  onClose: ReturnType<typeof vi.fn>
}

function Menu({ sample, spies }: { sample: { name: string; varies: boolean }; spies: MenuSpies }) {
  const [amounts, setAmounts] = useState(VARY)
  const [open, setOpen] = useState(true)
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
          onClose={() => {
            spies.onClose()
            setOpen(false)
          }}
        />
      )}
    </div>
  )
}

function menu(sample = FACTORY) {
  const spies: MenuSpies = { onChange: vi.fn(), onPaint: vi.fn(), onOpenChain: vi.fn(), onClose: vi.fn() }
  render(<Menu sample={sample} spies={spies} />)
  return spies
}

const cell = (id: string) => screen.getByTestId(`sample-menu-${id}`) as HTMLButtonElement
const press = (id: string) => fireEvent.click(cell(id))
const isOpen = () => screen.queryByTestId('sample-menu') !== null
const shown = (kind: string) => screen.getByTestId(`sample-menu-randomize-${kind}-amount`).textContent

describe('SampleMenu, the menu of a sample in the list', () => {
  it('is the menu of that sample: what a click and a double-click on its row do, then Randomize', () => {
    menu()
    expect(screen.getByRole('menu', { name: 'Sample Low drone' })).toBe(screen.getByTestId('sample-menu'))
    const rows = [...screen.getByTestId('sample-menu').querySelectorAll('[role="menuitem"]')].map((row) => row.getAttribute('data-testid'))
    expect(rows).toEqual([
      'sample-menu-paint',
      'sample-menu-chain',
      ...VARY_KINDS.flatMap((kind) => [`sample-menu-randomize-${kind}-less`, `sample-menu-randomize-${kind}-more`]),
    ])
    expect(cell('paint').textContent).toBe('Paint with it')
    expect(cell('chain').textContent).toBe('Open its effects')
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

  it('makes it the brush, or opens its effects, and shuts', () => {
    for (const [id, handler] of [['paint', 'onPaint'], ['chain', 'onOpenChain']] as const) {
      const spies = menu()
      press(id)
      expect(spies[handler], id).toHaveBeenCalledTimes(1)
      expect(spies[handler === 'onPaint' ? 'onOpenChain' : 'onPaint'], id).not.toHaveBeenCalled()
      expect(spies.onClose, id).toHaveBeenCalledTimes(1)
      expect(isOpen(), id).toBe(false)
      cleanup()
    }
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
    localFolderName: null,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<BrowserProps['onPlay']>(),
    onStop: vi.fn<BrowserProps['onStop']>(),
    onLocalSamplesChange: vi.fn<BrowserProps['onLocalSamplesChange']>(),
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

  it('says in the info view that the row has a menu, only where it has one', () => {
    showBrowser({ onRowMenu: vi.fn() })
    expect(resolveInfo(row('Shipped drone'), document.body)?.text).toContain('A right-click opens its menu: Randomize')
    cleanup()
    showBrowser()
    expect(resolveInfo(row('Shipped drone'), document.body)?.text).not.toContain('right-click')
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
