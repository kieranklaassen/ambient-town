// @vitest-environment jsdom
//
// The paint toolbar's hint line, what it offers for a selected stroke and its
// depth field, the handles and automation guides laid over a stroke on the
// field, and the depth ruler beside it. Last, the Chords cell of the selected
// stroke's row, which opens the stroke's menu (stroke-menu.test.tsx).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { findInfo, resolveInfo } from '@kieranklaassen/live-mix/react'
import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useEffect, useState, type ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { SOUND_FAMILIES, soundFamily } from '@/audio/families'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { LOOP_LENGTH_SEC } from '@/audio/tempo'
import { NO_VIBE, VIBES } from '@/audio/vibes'
import { Arrangement } from '@/pages/live/arrangement'
import DepthRuler, { depthMarks, depthWeavePath, panX } from '@/pages/live/depth-ruler'
import { DEPTH_ROWS, placeAt, strokePlace } from '@/pages/live/paint-depth'
import PaintToolbar, { inHandOf } from '@/pages/live/paint-toolbar'
import { PAINT_TOOLS, TOOL_HINTS, toolHint } from '@/pages/live/paint-tools'
import { proposalHint, type Proposal } from '@/pages/live/proposals'
import { chordsLine } from '@/pages/live/stroke-chords'
import StrokeHandles, {
  AutomationGuide,
  FADE_KNOB_PX,
  HANDLE_INFO,
  LEVEL_POINT_INFO,
} from '@/pages/live/stroke-handles'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Timeline, { fieldInfo, proposalInfo, strokeInfo, strokePeaks, type SampleInfo } from '@/pages/live/timeline'
import { strokeNotes } from '@/pages/live/timeline-clip'
import { ROW_PX, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { TOOL_RANKS, TOOLS_SHOW_FROM } from '@/pages/live/tool-ranks'
import {
  LEVEL_GRIP_HALF_PX,
  LEVEL_GRIP_HEIGHT_PX,
  LEVEL_NAME_GAP_PX,
  clipHandles,
  clipShape,
  strokeNamePlace,
} from '@/pages/live/use-clip-drag'
import { shownAt } from '@/pro/bar-row'

import { undescribedControls } from './info-coverage'
import { doubleClicks, drawn, handSets, numberHost, pulls, sliderPart } from './pro-hand'

afterEach(cleanup)

/** What the info view would say with the pointer on the element with this test id. */
function infoOf(testId: string) {
  return resolveInfo(screen.getAllByTestId(testId)[0], document.body)
}

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4, row: 3 }),
    durationSec: 8,
    sourceDurationSec: 8,
    ...overrides,
  }
}

/** A toolbar's props with nothing picked and nothing listening. */
const BARE: ComponentProps<typeof PaintToolbar> = {
  tool: 'select',
  onToolChange: () => {},
  brushName: 'pad',
  brushColour: 1,
  brushKind: null,
  brushRows: 2,
  onBrushRowsChange: () => {},
  selected: null,
  onMuteSelected: () => {},
  onReverseSelected: () => {},
  onDuplicateSelected: () => {},
  onDeleteSelected: () => {},
  onClearAutomation: () => {},
  onFadeInSelected: () => {},
  onFadeOutSelected: () => {},
  onChanceSelected: () => {},
  onLevelSelected: () => {},
  onAutomateSelected: () => {},
  depth: 1,
  onDepthChange: () => {},
  vibe: NO_VIBE,
  onVibeChange: () => {},
  age: 0,
  onAgeChange: () => {},
  proposed: 0,
  onKeepProposed: () => {},
  onDropProposed: () => {},
}

function toolbar(overrides: Partial<ComponentProps<typeof PaintToolbar>> = {}) {
  const props: ComponentProps<typeof PaintToolbar> = {
    tool: 'select',
    onToolChange: vi.fn(),
    brushName: 'pad',
    brushColour: 1,
    brushKind: null,
    brushRows: 2,
    onBrushRowsChange: vi.fn(),
    selected: null,
    onMuteSelected: vi.fn(),
    onReverseSelected: vi.fn(),
    onDuplicateSelected: vi.fn(),
    onDeleteSelected: vi.fn(),
    onClearAutomation: vi.fn(),
    onFadeInSelected: vi.fn(),
    onFadeOutSelected: vi.fn(),
    onLevelSelected: vi.fn(),
    onAutomateSelected: vi.fn(),
    depth: 1,
    onDepthChange: vi.fn(),
    vibe: NO_VIBE,
    onVibeChange: vi.fn(),
    age: 0,
    onAgeChange: vi.fn(),
    proposed: 0,
    onKeepProposed: vi.fn(),
    onDropProposed: vi.fn(),
    ...overrides,
  }
  render(<PaintToolbar {...props} />)
  return props
}

describe('PaintToolbar in a narrow shell', () => {
  it('keeps the tools in one row and folds the piece\'s settings behind Piece', () => {
    toolbar({ compact: true })
    const bar = screen.getByTestId('tool-bar')
    expect(bar.className).toContain('al-toolrows')
    for (const { tool } of PAINT_TOOLS) expect(screen.getByTestId(`tool-${tool}`)).toBeTruthy()
    // Folded until asked for: the field has the rows.
    const piece = screen.getByTestId('piece-toggle')
    expect(piece.getAttribute('aria-expanded')).toBe('false')
    expect(screen.queryByTestId('depth-field')).toBeNull()
    expect(screen.queryByTestId('vibe-field')).toBeNull()
    // The bottom bar goes between the Mix and a chain by its own rows there.
    expect(screen.queryByTestId('mixer-toggle')).toBeNull()
    expect(infoOf('piece-toggle')?.text).toContain('Opens what belongs to the whole piece')

    fireEvent.click(piece)
    expect(piece.getAttribute('aria-expanded')).toBe('true')
    expect(piece.className).toContain('al-cell--on')
    expect(screen.getByTestId('depth-field')).toBeTruthy()
    expect(screen.getByTestId('vibe-field')).toBeTruthy()
    // They start a row of their own under the tools.
    expect(bar.querySelectorAll('.al-toolrows__break')).toHaveLength(1)
    expect(infoOf('piece-toggle')?.text).toContain('Folds away')
    expect(undescribedControls(document.body)).toEqual([])

    fireEvent.click(piece)
    expect(screen.queryByTestId('depth-field')).toBeNull()
  })

  it('shows the row of the selected stroke only while there is one', () => {
    toolbar({ compact: true })
    expect(screen.queryByTestId('stroke-bar')).toBeNull()
    cleanup()
    toolbar({ compact: true, selected: stroke() })
    expect(screen.getByTestId('stroke-bar')).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is one row on a wide one, with the piece in hand while nothing else is', () => {
    toolbar()
    const bar = screen.getByTestId('tool-bar')
    expect(bar.dataset.inHand).toBe('piece')
    expect(screen.getByTestId('piece-toggle').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('depth-field')).toBeTruthy()
    // The stroke has no row of its own, and the Mix and the hint are the status bar's.
    expect(screen.queryByTestId('stroke-bar')).toBeNull()
    expect(screen.queryByTestId('mixer-toggle')).toBeNull()
    expect(screen.queryByTestId('tool-hint')).toBeNull()
    expect(bar.querySelector('.al-toolrows__break')).toBeNull()
    expect(screen.getByTestId('paint-toolbar').children).toHaveLength(1)
  })

  it('has the piece folded out on rows of its own, and never a second row on a wide screen', () => {
    toolbar({ compact: true, selected: stroke() })
    fireEvent.click(screen.getByTestId('piece-toggle'))
    const bar = screen.getByTestId('tool-bar')
    // What folds out is after the break, in the rows of the tools; the stroke's row is its own.
    const [turn] = bar.querySelectorAll('.al-toolrows__break')
    expect(turn.getAttribute('aria-hidden')).toBe('true')
    expect(turn.previousElementSibling?.classList.contains('al-toolbar__view')).toBe(true)
    expect(turn.compareDocumentPosition(screen.getByTestId('vibe-field')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    // Nothing is put behind More there: the rows have a way of their own.
    expect(screen.queryByTestId('tools-more')).toBeNull()
    expect(bar.classList.contains('al-fold')).toBe(false)
    cleanup()

    for (const inHand of [{}, { tool: 'paint' as const }, { selected: stroke() }]) {
      toolbar(inHand)
      expect(screen.getByTestId('tool-bar').classList.contains('al-fold')).toBe(true)
      expect(screen.getByTestId('tool-bar').querySelector('.al-toolrows__break')).toBeNull()
      cleanup()
    }
  })

  it('is one bar high whatever is in hand: what has no room goes behind More', () => {
    const look = (file: string) => readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look', file), 'utf8')
    const rule = (css: string, selector: string) => {
      const at = css.indexOf(`\n.workstation-shell.sg-grid ${selector} {`)
      return css.slice(css.indexOf('{', at), css.indexOf('}', at))
    }
    // The room of the row has the height of a bar, and the row lies in it and never wraps.
    expect(rule(look('base.css'), '.al-fold-room')).toContain('block-size: var(--al-bar-h);')
    expect(rule(look('base.css'), '.al-fold')).toContain('flex-wrap: nowrap;')
    const tools = look('tools.css')
    // The joined tools are 28 px high, and every other control of the row 24, as the bar over it has them.
    expect(rule(tools, '.al-toolbar.al-fold')).toContain('--al-part: 24px;')
    expect(rule(tools, '.al-toolbar .al-tools')).toContain('--al-part: 28px;')
    expect(rule(tools, '.al-toolbar.al-fold > *')).toContain('flex: none;')
    // No rule asks what is in hand, and none turns the shut row onto a second line.
    expect(tools).not.toContain('data-in-hand')
    expect(tools).not.toMatch(/\.al-toolbar\.al-fold(?!\[data-open\])[^{,]*\{[^}]*flex-wrap: wrap/)
    // And none gives up the name of one of the piece's groups in the one row.
    expect(tools).not.toMatch(/\.al-toolbar\.al-fold[^{]*\.lm-bar-group__name[^{]*\{[^}]*display: none/)
  })
})

describe('PaintToolbar, the tool cells', () => {
  it('are each a picture, a name and a key, joined as one, and named to a reader by the name alone', () => {
    toolbar({ tool: 'erase' })
    expect(PAINT_TOOLS).toHaveLength(5)
    const cells = screen.getAllByRole('radio')
    expect(cells.map((cell) => cell.getAttribute('aria-label'))).toEqual(PAINT_TOOLS.map((entry) => entry.label))
    expect(new Set(cells.map((cell) => cell.parentElement))).toEqual(new Set([screen.getByRole('radiogroup', { name: 'Tool' })]))
    const pictures = new Set<string>()
    for (const { tool, label, key } of PAINT_TOOLS) {
      const cell = screen.getByTestId(`tool-${tool}`)
      const [picture, name, letter] = [...cell.children]
      expect(picture.tagName, tool).toBe('svg')
      expect(picture.getAttribute('aria-hidden'), tool).toBe('true')
      pictures.add(picture.innerHTML)
      expect([name.textContent, letter.textContent], tool).toEqual([label, key])
      expect(letter.getAttribute('aria-hidden'), tool).toBe('true')
      // None of it goes with the rest of the row: it would move the tools as something is picked or let go.
      expect(cell.closest('[data-rank]') ?? cell.querySelector('[data-rank]'), tool).toBeNull()
      expect(cell.getAttribute('aria-checked'), tool).toBe(String(tool === 'erase'))
    }
    expect(pictures.size).toBe(PAINT_TOOLS.length)
  })

  it('show their names and keys by the width of the row alone, whatever is in hand', () => {
    const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/tools.css'), 'utf8')
    for (const [part, name] of [['.al-tool__name', 'names'], ['.al-tool__key', 'keys']]) {
      expect(css, part).toContain(`.al-toolbar.al-fold:not([data-shows~='${name}']) ${part}`)
    }
    const wide = vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get')
    try {
      for (const width of [TOOLS_SHOW_FROM.answers - 1, TOOLS_SHOW_FROM.names - 1, TOOLS_SHOW_FROM.keys - 1, TOOLS_SHOW_FROM.keys]) {
        wide.mockReturnValue(width)
        const shown = [{}, { tool: 'paint' as const }, { selected: stroke() }, { selected: stroke(), proposed: 2 }].map((inHand) => {
          toolbar(inHand)
          const shows = screen.getByTestId('tool-bar').dataset.shows
          cleanup()
          return shows
        })
        expect(new Set(shown), String(width)).toEqual(new Set([shownAt(width, TOOLS_SHOW_FROM) || undefined]))
      }
    } finally {
      wide.mockRestore()
    }
    // And what is on is no heavier than what is off, so no word of it is wider.
    expect(css).toMatch(/ \.al-toolbar,\s+\S+ \.al-strokebar \{\s*--al-on-weight: 400;/)
  })

  it('say the one in hand in a word beside them, for a screen that is touched', () => {
    for (const compact of [false, true]) {
      toolbar({ tool: 'sketch', compact })
      const said = screen.getByTestId('tool-said')
      expect(said.textContent).toBe('Sketch')
      // A reader has been told already.
      expect(said.getAttribute('aria-hidden')).toBe('true')
      expect(said.previousElementSibling).toBe(screen.getByRole('radiogroup', { name: 'Tool' }))
      cleanup()
    }
  })
})

describe('PaintToolbar, what goes behind More', () => {
  /** The rank a thing goes with, its own or that of the group it is in; null for one that never goes. */
  const rank = (el: Element | null) => {
    if (!el) throw new Error('the row does not have it')
    const at = el.closest<HTMLElement>('[data-rank]')?.dataset.rank
    return at === undefined ? null : Number(at)
  }
  const cell = (name: string) => screen.getByRole('button', { name })
  const id = (testId: string) => screen.getByTestId(testId)
  const PIECE: Partial<ComponentProps<typeof PaintToolbar>> = {
    length: { bars: 16, bpm: 120, onChange: () => {}, onDuplicate: () => {} },
    realign: { value: '10m', onChange: () => {}, loopEnabled: true, playhead: createPlayheadStore(), meetsEverySec: 0, lanes: [] },
  }

  it('is, of the piece, first what is set once, then its vibe, its depth and its length: never the tools', () => {
    toolbar(PIECE)
    for (const { tool } of PAINT_TOOLS) expect(rank(id(`tool-${tool}`)), tool).toBeNull()
    expect(rank(id('tools-more'))).toBeNull()
    const goes = ['length-double', 'realign', 'age-0', 'vibe-amount', 'depth-field', 'length-field', 'piece-toggle'].map((one) => rank(id(one))!)
    expect(goes).toEqual([
      TOOL_RANKS.double,
      TOOL_RANKS.repeats,
      TOOL_RANKS.age,
      TOOL_RANKS.vibe,
      TOOL_RANKS.depth,
      TOOL_RANKS.length,
      TOOL_RANKS.piece,
    ])
    expect(goes).toEqual([...goes].sort((a, b) => a - b))
    expect(rank(id('vibe-select'))).toBe(TOOL_RANKS.vibe)
    // Alone on More's line Double says what it doubles.
    expect([...id('length-double').querySelectorAll('.al-more-word')].map((word) => word.textContent)).toEqual(['the length'])
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is, of a stroke, first what is asked for least, then its fades, and Mute and Duplicate after them: never Delete', () => {
    toolbar({
      selected: stroke({ automation: [[0.5, 0.5]] }),
      onChordsSelected: vi.fn(),
      onCleanSelected: vi.fn(),
    })
    expect(rank(cell('Delete'))).toBeNull()
    const goes = [
      cell('Clear auto'),
      id('clean-stroke'),
      id('stroke-chords'),
      id('reverse-stroke'),
      id('fade-in-field'),
      cell('Duplicate'),
      cell('Mute'),
      id('level-field'),
      id('stroke-name'),
      id('brush-size-3'),
    ]
    expect(goes.map(rank)).toEqual([
      TOOL_RANKS.clearAuto,
      TOOL_RANKS.clean,
      TOOL_RANKS.chords,
      TOOL_RANKS.reverse,
      TOOL_RANKS.fades,
      TOOL_RANKS.duplicate,
      TOOL_RANKS.mute,
      TOOL_RANKS.level,
      TOOL_RANKS.inHand,
      TOOL_RANKS.size,
    ])
    const order = goes.map((one) => rank(one)!)
    expect(order).toEqual([...order].sort((a, b) => a - b))
    // Of what is asked for least the last to stand in the row goes first, so what is left never closes up over a cell a hand was going for.
    for (let index = 1; index < 4; index += 1) {
      expect(goes[index].compareDocumentPosition(goes[index - 1]) & Node.DOCUMENT_POSITION_FOLLOWING, String(index)).toBeTruthy()
    }
    expect(rank(id('fade-out-field'))).toBe(TOOL_RANKS.fades)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('leaves the answer to an agent\'s proposals in the row', () => {
    toolbar({ proposed: 4, proposedPastEnd: 1 })
    for (const never of ['proposals-keep', 'proposals-drop']) expect(rank(id(never)), never).toBeNull()
    // How many they are goes with the names, where there is no room for the word.
    expect(rank(id('proposals-count'))).toBe(TOOL_RANKS.inHand)
    expect(rank(id('proposals-past-end'))).toBe(TOOL_RANKS.hints)
  })

  it('is told by a dot on More where it is on: the row names each such rank', () => {
    const lit = () => id('tool-bar').dataset.lit
    toolbar(PIECE)
    expect(lit()).toBe(String(TOOL_RANKS.repeats))
    cleanup()
    toolbar({ age: 2 })
    expect(lit()).toBe(String(TOOL_RANKS.age))
    cleanup()
    toolbar({ vibe: { id: 'tape', amount: 0.5 } })
    expect(lit()).toBe(String(TOOL_RANKS.vibe))
    cleanup()
    toolbar({ selected: stroke({ muted: true, reversed: true }), onChordsSelected: vi.fn(), selectedChords: 'held on F' })
    expect(lit()?.split(' ').sort()).toEqual([TOOL_RANKS.mute, TOOL_RANKS.reverse, TOOL_RANKS.chords].map(String).sort())
    cleanup()
    // What is not in the row is not told of: the brush is in hand, and the piece ages behind it.
    toolbar({ tool: 'paint', age: 2, selected: stroke({ muted: true }) })
    expect(lit()).toBeUndefined()
    // Each of them has its rule in the sheet, or the dot would not be drawn.
    const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/tools.css'), 'utf8')
    for (const one of [TOOL_RANKS.mute, TOOL_RANKS.reverse, TOOL_RANKS.chords, TOOL_RANKS.repeats, TOOL_RANKS.age, TOOL_RANKS.vibe]) {
      expect(css, String(one)).toContain(`[data-away~='${one}'][data-lit~='${one}'] > .al-more::after`)
    }
  })

  it('opens from More with the row as it stands, each control still there once', () => {
    toolbar({ selected: stroke(), onChordsSelected: vi.fn() })
    const more = id('tools-more')
    expect(more.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(more)
    expect(more.getAttribute('aria-expanded')).toBe('true')
    expect(id('tool-bar').hasAttribute('data-open')).toBe(true)
    expect(screen.getAllByTestId('stroke-chords')).toHaveLength(1)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('PaintToolbar, what is in hand', () => {
  it('is the brush with the Paint tool, the picked stroke with another, and the piece otherwise', () => {
    expect(inHandOf('select', false, false)).toBe('piece')
    expect(inHandOf('erase', false, false)).toBe('piece')
    expect(inHandOf('paint', false, false)).toBe('brush')
    expect(inHandOf('paint', true, false)).toBe('brush')
    expect(inHandOf('select', true, false)).toBe('stroke')
    expect(inHandOf('automate', true, false)).toBe('stroke')
    // Piece, pressed, keeps the piece's settings up over either.
    expect(inHandOf('paint', true, true)).toBe('piece')
    expect(inHandOf('select', true, true)).toBe('piece')
  })

  it('gives the brush\'s glyph the colour of its family where the brush is a factory bass, drum loop or glitch loop', () => {
    const glyph = () => screen.getByTestId('brush-readout').querySelector('.lm-sound-icon')!
    for (const family of SOUND_FAMILIES) {
      const one = FACTORY_SAMPLES.find((sample) => soundFamily(sample.id) === family)!
      toolbar({ tool: 'paint', brushName: one.name, brushKind: 'beat', brushSampleId: one.id })
      expect(glyph().classList.contains(`al-family--${family}`), family).toBe(true)
      // The glyph is still its kind's, which the family's colour is laid over.
      expect(glyph().classList.contains('lm-sound-icon--beat')).toBe(true)
      cleanup()
    }
    // Any other brush, and one whose sample is not told, has its kind's colour alone.
    const plain = FACTORY_SAMPLES.find((sample) => soundFamily(sample.id) === undefined)!
    toolbar({ tool: 'paint', brushKind: 'pad', brushSampleId: plain.id })
    expect(glyph().getAttribute('class')).not.toContain('al-family--')
    cleanup()
    toolbar({ tool: 'paint', brushKind: 'pad' })
    expect(glyph().getAttribute('class')).not.toContain('al-family--')
  })

  it('shows the brush and its sizes while painting, and nothing of the piece', () => {
    toolbar({ tool: 'paint' })
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('brush')
    expect(screen.getByTestId('brush-readout').textContent).toBe('pad')
    expect(screen.getByTestId('brush-size-2').getAttribute('aria-checked')).toBe('true')
    expect(screen.queryByTestId('depth-field')).toBeNull()
    expect(screen.queryByTestId('selection-actions')).toBeNull()
    expect(screen.getByTestId('piece-toggle').getAttribute('aria-pressed')).toBe('false')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('shows the picked stroke, with the sizes that set how tall it is under Select only', () => {
    toolbar({ selected: stroke() })
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('stroke')
    expect(screen.getByTestId('selection-actions')).toBeTruthy()
    expect(screen.getByTestId('brush-size-3')).toBeTruthy()
    expect(screen.queryByTestId('brush-readout')).toBeNull()
    expect(screen.queryByTestId('depth-field')).toBeNull()
    cleanup()
    toolbar({ selected: stroke(), tool: 'automate' })
    expect(screen.getByTestId('selection-actions')).toBeTruthy()
    expect(screen.queryByTestId('brush-size-3')).toBeNull()
  })

  it('has Piece bring the piece\'s settings up over the brush or a stroke, and give the row back', () => {
    toolbar({ selected: stroke() })
    const piece = screen.getByTestId('piece-toggle')
    expect(infoOf('piece-toggle')?.text).toMatch(/^Shows the piece's settings in this row, in place of the picked stroke/)
    fireEvent.click(piece)
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('piece')
    expect(piece.getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('depth-field')).toBeTruthy()
    expect(screen.queryByTestId('selection-actions')).toBeNull()
    expect(infoOf('piece-toggle')?.text).toMatch(/A press gives the row back to the picked stroke\.$/)
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.click(piece)
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('stroke')
  })

  it('lets go of Piece when another tool or another stroke is picked', () => {
    const props: ComponentProps<typeof PaintToolbar> = { ...BARE, selected: stroke({ id: 'a' }) }
    const view = render(<PaintToolbar {...props} />)
    fireEvent.click(screen.getByTestId('piece-toggle'))
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('piece')
    view.rerender(<PaintToolbar {...props} selected={stroke({ id: 'b' })} />)
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('stroke')
    // And over a stroke, it goes when the Paint tool is picked up.
    fireEvent.click(screen.getByTestId('piece-toggle'))
    view.rerender(<PaintToolbar {...props} selected={stroke({ id: 'b' })} tool="paint" />)
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('brush')
  })

  it('has the seed among the piece\'s settings and the view at the end of the row, where it is handed them', () => {
    toolbar({ seed: <span data-testid="the-seed" />, view: <span data-testid="the-view" /> })
    const bar = screen.getByTestId('tool-bar')
    // After it stands only More, which has the row's end wherever something is behind it.
    const more = screen.getByTestId('tools-more')
    expect(bar.lastElementChild).toBe(more)
    expect(more.previousElementSibling?.contains(screen.getByTestId('the-view'))).toBe(true)
    expect(more.previousElementSibling?.previousElementSibling?.className).toBe('al-toolbar__space')
    expect(screen.getByTestId('age-field').compareDocumentPosition(screen.getByTestId('the-seed')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    cleanup()
    // The seed is the piece's: it goes with the piece's cells.
    toolbar({ tool: 'paint', seed: <span data-testid="the-seed" />, view: <span data-testid="the-view" /> })
    expect(screen.queryByTestId('the-seed')).toBeNull()
    expect(screen.getByTestId('the-view')).toBeTruthy()
  })

  it('has the view at the end of its row on a narrow screen too: the way into focus mode is there', () => {
    toolbar({ compact: true, view: <span data-testid="the-view" /> })
    const view = screen.getByTestId('the-view')
    expect(view).toBeTruthy()
    // After every tool cell, across what room the row has left.
    expect(screen.getByTestId('tool-sketch').compareDocumentPosition(view) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(view.parentElement?.previousElementSibling?.className).toBe('al-toolbar__space')
  })
})

describe('PaintToolbar info', () => {
  it('says what the count of ghosts and Keep all and Drop all do, while ghosts wait', () => {
    toolbar({ proposed: 3 })
    expect(undescribedControls(document.body)).toEqual([])
    expect(infoOf('proposals-count')).toMatchObject({
      title: 'Proposed strokes',
      text: expect.stringMatching(/^How many strokes an agent has proposed/),
    })
    expect(infoOf('proposals-keep')?.text).toMatch(/one undo step\.$/)
    expect(infoOf('proposals-drop')?.text).toMatch(/^Drops every proposed stroke/)
  })

  it('says what each rate of aging does to the strokes left alone', () => {
    toolbar()
    expect(undescribedControls(document.body)).toEqual([])
    expect(infoOf('age-0')).toEqual({
      title: 'Never',
      text: 'Strokes do not age: every stroke stays where it was put, however often the loop comes round.',
    })
    expect(infoOf('age-2')?.text).toMatch(/sinks 2 rows back through the room.*\nThe aging is part of the piece/)
    expect(infoOf('age-1')?.text).toMatch(/sinks 1 row back/)
    // The word Age beside them is the field's.
    expect(infoOf('age-field')?.title).toBe('Age')
  })
})

describe('PaintToolbar proposals', () => {
  it('says nothing of proposals while none wait', () => {
    toolbar()
    expect(screen.queryByTestId('proposals-bar')).toBeNull()
  })

  it('counts the ghosts on the field and answers them all at once', () => {
    const props = toolbar({ proposed: 3 })
    expect(screen.getByTestId('proposals-count').textContent).toBe('3 proposed')
    expect(screen.getByTestId('proposals-keep').textContent).toBe('Keep all')
    expect(screen.getByTestId('proposals-drop').textContent).toBe('Drop all')

    fireEvent.click(screen.getByTestId('proposals-keep'))
    expect(props.onKeepProposed).toHaveBeenCalledTimes(1)
    expect(props.onDropProposed).not.toHaveBeenCalled()
    fireEvent.click(screen.getByTestId('proposals-drop'))
    expect(props.onDropProposed).toHaveBeenCalledTimes(1)
  })

  // The answer to a proposal stands in the row at every width, so the count beside it says no more than it must:
  // how many wait past the end is a note of its own, and is the first thing let go where the row is short.
  it('says how many wait past the end in a note that is let go first, so the count cell is no wider for it', () => {
    toolbar({ proposed: 4, proposedPastEnd: 1 })
    const count = screen.getByTestId('proposals-count')
    // What the cell shows is the count alone; the rest of the sentence is in it for a reader that reads it out.
    const [shown, spoken] = [...count.childNodes]
    expect(shown.textContent).toBe('4 proposed')
    expect((spoken as HTMLElement).className).toBe('sr-only')
    expect(count.textContent).toBe('4 proposed, 1 past the end')
    // The note comes after the two answers, and says no more than the count does.
    const note = screen.getByTestId('proposals-past-end')
    expect(note.textContent).toBe('1 past the end')
    expect(note.previousElementSibling).toBe(screen.getByTestId('proposals-drop'))
    expect(note.parentElement).toBe(screen.getByTestId('proposals-bar'))
    expect(note.getAttribute('aria-hidden')).toBe('true')
    expect(note.title).toBe(count.title)
    expect(infoOf('proposals-past-end')).toEqual(infoOf('proposals-count'))
    // It goes with the words that only help, before any control does.
    expect(note.dataset.rank).toBe(String(TOOL_RANKS.hints))
    cleanup()

    // On a small screen too, and none where nothing waits past the end.
    toolbar({ proposed: 4, proposedPastEnd: 2, compact: true })
    expect(screen.getByTestId('proposals-past-end').textContent).toBe('2 past the end')
    expect(screen.getByTestId('tool-bar').contains(screen.getByTestId('proposals-past-end'))).toBe(true)
    cleanup()
    toolbar({ proposed: 4 })
    expect(screen.queryByTestId('proposals-past-end')).toBeNull()
    expect(screen.getByTestId('proposals-count').childNodes).toHaveLength(1)
  })

  // A ghost that starts past the end of a piece made shorter is not on the field and Keep all leaves it:
  // the count named it with the rest, and with only such ghosts left Keep all was a press that did nothing.
  it('says how many ghosts wait past the end, and holds Keep all when they all do', () => {
    const some = toolbar({ proposed: 3, proposedPastEnd: 1 })
    const count = screen.getByTestId('proposals-count')
    expect(count.textContent).toBe('3 proposed, 1 past the end')
    expect(count.title).toContain('1 starts past the end of the piece')
    expect(infoOf('proposals-count')?.text).toMatch(/\n1 of them starts past the end of the piece/)
    // The ones on the field are still kept, and the cell says which are not.
    const keep = () => screen.getByTestId('proposals-keep') as HTMLButtonElement
    expect(keep().disabled).toBe(false)
    expect(infoOf('proposals-keep')?.text).toMatch(/\nOne that starts past the end of the piece is not kept: it goes on waiting\.$/)
    fireEvent.click(keep())
    expect(some.onKeepProposed).toHaveBeenCalledTimes(1)
    cleanup()

    const all = toolbar({ proposed: 2, proposedPastEnd: 2 })
    expect(screen.getByTestId('proposals-count').textContent).toBe('2 proposed, 2 past the end')
    expect(keep().disabled).toBe(true)
    expect(keep().title).toBe(
      'Held: every proposed stroke starts past the end of the piece. Make the piece longer to keep them, or drop them.',
    )
    expect(infoOf('proposals-keep')?.text.split('\n').at(-1)).toBe(keep().title)
    fireEvent.click(keep())
    expect(all.onKeepProposed).not.toHaveBeenCalled()
    // Drop all still lets them go.
    const drop = screen.getByTestId('proposals-drop') as HTMLButtonElement
    expect(drop.disabled).toBe(false)
    fireEvent.click(drop)
    expect(all.onDropProposed).toHaveBeenCalledTimes(1)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('PaintToolbar brush', () => {
  it('says in the info view what every control does, with a brush and without one', () => {
    toolbar({ tool: 'paint' })
    expect(undescribedControls(document.body)).toEqual([])
    // A tool's entry is its hint, under its name, with its key last.
    for (const { tool, label, key, usualKey } of PAINT_TOOLS) {
      const keys = usualKey ? `${key}, or ${usualKey}` : key
      expect(infoOf(`tool-${tool}`)).toEqual({ title: label, text: `${TOOL_HINTS[tool]}\nKey: ${keys}.` })
    }
    expect(infoOf('brush-readout')?.text).toMatch(/^The sample the Paint tool lays down/)
    cleanup()
    toolbar({ tool: 'paint', brushName: null, brushColour: null })
    expect(undescribedControls(document.body)).toEqual([])
    expect(infoOf('tool-paint')?.text).toBe(
      `${TOOL_HINTS.paint}\n${toolHint('paint', null, { hasBrush: false })}\nKey: 2, or B.`,
    )
    expect(infoOf('brush-readout')?.text).toMatch(/^No sample is picked as the brush/)
  })

  it('says how loud each brush size paints, and when it resizes the selected stroke', () => {
    toolbar({ tool: 'paint' })
    expect(infoOf('brush-size-1')).toEqual({
      title: 'Brush size',
      text: "Sets the brush 1 row tall. Height is loudness: a stroke this tall plays at -6 dB against the sample's own level.",
    })
    expect(infoOf('brush-size-2')?.text).toMatch(/2 rows tall.*plays the sample at its own level\.$/)
    expect(infoOf('brush-size-4')?.text).toMatch(/at \+6 dB against/)
    cleanup()
    toolbar({ selected: stroke() })
    expect(infoOf('brush-size-3')?.text).toMatch(/The selected stroke takes this size too, and the one that is lit is its own\.$/)
    expect(screen.getByRole('radiogroup', { name: 'Stroke size' })).toBeTruthy()
    cleanup()
    // Only the select tool resizes the selection.
    toolbar({ selected: stroke(), tool: 'paint' })
    expect(infoOf('brush-size-3')?.text).not.toMatch(/selected stroke/)
    expect(screen.getByRole('radiogroup', { name: 'Brush size' })).toBeTruthy()
  })

  it('shows the size of what it sets: the picked stroke\'s own, and none where several differ', () => {
    const lit = () => [1, 2, 3, 4].filter((rows) => screen.getByTestId(`brush-size-${rows}`).getAttribute('aria-checked') === 'true')
    toolbar({ brushRows: 3, selected: stroke({ rows: 2 }) })
    expect(lit()).toEqual([2])
    cleanup()
    toolbar({ brushRows: 3, selected: stroke({ rows: 2 }), selectedCount: 2, selectedMixed: true })
    expect(lit()).toEqual([])
    expect(infoOf('brush-size-3')?.text).toMatch(/not all of one size, so none is lit\.$/)
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    // Another tool in hand sizes the brush, whatever is picked.
    toolbar({ brushRows: 3, selected: stroke({ rows: 2 }), tool: 'paint' })
    expect(lit()).toEqual([3])
  })
})

describe('PaintToolbar selection', () => {
  it('has nothing to offer without a selected stroke', () => {
    toolbar()
    expect(screen.queryByTestId('selection-actions')).toBeNull()
    expect(screen.queryByTestId('fade-in-field')).toBeNull()
    // The row is the piece's meanwhile, so the field does not jump when a stroke is picked.
    expect(screen.getByTestId('tool-bar').dataset.inHand).toBe('piece')
  })

  it('names the picked stroke in the row of the tools, in place of the piece', () => {
    toolbar({ selected: stroke({ name: 'Organ drone C' }) })
    const row = screen.getByTestId('tool-bar')
    expect(screen.getByTestId('stroke-name').textContent).toBe('Organ drone C')
    expect(row.contains(screen.getByTestId('selection-actions'))).toBe(true)
    expect(screen.queryByTestId('depth-field')).toBeNull()
  })

  it('shows the picked stroke as the field and the browser do: a small stroke of its colour with the glyph of its kind in it, its name', () => {
    const drone = FACTORY_SAMPLES.find((sample) => soundFamily(sample.id) !== undefined)!
    toolbar({ selected: stroke({ name: 'Organ drone C', sampleId: drone.id }), selectedLook: { colour: 3, kind: 'beat' } })
    const [small, name] = [...screen.getByTestId('stroke-name').children]
    expect((small as HTMLElement).style.background).toBe('var(--lm-brush-3)')
    expect(small.getAttribute('aria-hidden')).toBe('true')
    const glyph = small.firstElementChild!
    expect(glyph.classList.contains('lm-sound-icon--beat')).toBe(true)
    expect(glyph.classList.contains(`al-family--${soundFamily(drone.id)}`)).toBe(true)
    expect(name.textContent).toBe('Organ drone C')
    cleanup()
    // A sound the library no longer has is its name alone.
    toolbar({ selected: stroke({ name: 'Organ drone C' }), selectedLook: null })
    expect(screen.getByTestId('stroke-name').children).toHaveLength(1)
  })

  it('has Delete apart from what else is done to a stroke: past the spare room of the row, at its end', () => {
    toolbar({ selected: stroke(), onChordsSelected: vi.fn(), onCleanSelected: vi.fn(), view: <span data-testid="the-view" /> })
    const remove = screen.getByRole('button', { name: 'Delete' })
    expect(remove.previousElementSibling?.className).toBe('al-toolbar__space')
    expect(screen.getByTestId('selection-actions').contains(remove)).toBe(false)
    expect(remove.nextElementSibling?.contains(screen.getByTestId('the-view'))).toBe(true)
    cleanup()
    // On a small screen, whose row is pulled along, it stands after the name and stays in sight.
    toolbar({ compact: true, selected: stroke() })
    expect(screen.getByTestId('stroke-name').nextElementSibling).toBe(screen.getByRole('button', { name: 'Delete' }))
    expect(screen.getAllByRole('button', { name: 'Delete' })).toHaveLength(1)
    const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/tools.css'), 'utf8')
    expect(css).toMatch(/\.al-strokebar > \.al-delete \{\s*position: sticky;/)
  })

  it('says how many strokes are selected with the one the row is about, in the cell of its name', () => {
    toolbar({ selected: stroke({ name: 'Organ drone C' }), selectedCount: 4 })
    const name = screen.getByTestId('stroke-name')
    const count = screen.getByTestId('stroke-count')
    expect(name.contains(count)).toBe(true)
    // "+3" to the eye, "and 3 more" read out.
    expect(count.textContent).toBe('+3 and 3 more')
    expect(count.children[0].getAttribute('aria-hidden')).toBe('true')
    expect(count.children[1].className).toBe('sr-only')
    // The count is whole and the name gives way to it: the name alone is cut short, with three dots.
    expect(count.className).toBe('al-in-hand__count')
    expect(count.previousElementSibling?.className).toBe('al-in-hand__name')
    expect(count.previousElementSibling?.textContent).toBe('Organ drone C')
    const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/tools.css'), 'utf8')
    expect(css).toMatch(/\.al-in-hand__name,\s+[^{,]*\.al-in-hand__none \{[^}]*text-overflow: ellipsis/)
    expect(css).toMatch(/\.al-in-hand > \* \{[^}]*flex: none/)
    // And it is whole until Mute is behind More: what a key or the stroke's menu does as well goes first.
    expect(name.classList.contains('al-in-hand--last')).toBe(true)
    expect(css).toMatch(new RegExp(`:not\\(\\[data-away~='${TOOL_RANKS.mute}'\\]\\) > \\.al-in-hand\\.al-in-hand--last \\{\\s*flex: none;`))
    expect(name.textContent).toBe('Organ drone C+3 and 3 more')
    expect(name.title).toBe('Organ drone C, picked last, and 3 more: 4 strokes are selected')
    expect(infoOf('stroke-name')?.text).toMatch(/^4 strokes are selected/)
    expect(infoOf('stroke-name')?.text).toContain('Mute, Reverse and Delete work on all of them')
    expect(infoOf('stroke-count')).toEqual(infoOf('stroke-name'))
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()

    // One stroke alone has no count, on a small screen as on a wide one.
    toolbar({ selected: stroke({ name: 'Organ drone C' }), selectedCount: 1 })
    expect(screen.queryByTestId('stroke-count')).toBeNull()
    expect(screen.getByTestId('stroke-name').title).toBe('Organ drone C')
    cleanup()
    toolbar({ compact: true, selected: stroke(), selectedCount: 2 })
    expect(screen.getByTestId('stroke-bar').contains(screen.getByTestId('stroke-count'))).toBe(true)
    expect(screen.getByTestId('stroke-count').textContent).toBe('+1 and 1 more')
  })

  it('keeps the picked stroke on a row of its own on a small screen', () => {
    toolbar({ compact: true, selected: stroke({ name: 'Organ drone C' }) })
    const row = screen.getByTestId('stroke-bar')
    expect(row.contains(screen.getByTestId('stroke-name'))).toBe(true)
    expect(row.contains(screen.getByTestId('selection-actions'))).toBe(true)
    expect(infoOf('stroke-bar')?.text).toMatch(/^What can be set on the selected stroke/)
  })

  it('shows the selected stroke’s fades in seconds, stepped by half a second up to the room it has', () => {
    toolbar({ selected: stroke({ fadeInSec: 1.5, fadeOutSec: 0.25 }) })
    const fadeIn = screen.getByTestId('fade-in-field') as HTMLInputElement
    const fadeOut = screen.getByTestId('fade-out-field') as HTMLInputElement
    expect(fadeIn.value).toBe('1.5')
    expect(fadeOut.value).toBe('0.25')
    for (const field of [fadeIn, fadeOut]) {
      expect(field.type).toBe('number')
      expect(field.min).toBe('0')
      expect(field.step).toBe('0.5')
    }
    // Each fade has the stroke's length less the other fade to grow into.
    expect(fadeIn.max).toBe('7.75')
    expect(fadeOut.max).toBe('6.5')
    expect(screen.getByLabelText('Fade in')).toBe(fadeIn)
    expect(screen.getByLabelText('Fade out')).toBe(fadeOut)
  })

  it('hands a typed fade on in seconds and waits out a number half typed', () => {
    const props = toolbar({ selected: stroke() })
    const fadeIn = screen.getByTestId('fade-in-field') as HTMLInputElement
    fireEvent.change(fadeIn, { target: { value: '2' } })
    expect(props.onFadeInSelected).toHaveBeenLastCalledWith(2)
    fireEvent.change(fadeIn, { target: { value: '' } })
    expect(props.onFadeInSelected).toHaveBeenCalledTimes(1)
    // The stroke still has no fade; the field shows that again once it is left.
    fireEvent.blur(fadeIn)
    expect(fadeIn.value).toBe('0')

    fireEvent.change(screen.getByTestId('fade-out-field'), { target: { value: '0.5' } })
    expect(props.onFadeOutSelected).toHaveBeenLastCalledWith(0.5)
    expect(props.onFadeInSelected).toHaveBeenCalledTimes(1)
  })

  it('takes a fade typed past the room left by the other one as far as it goes', () => {
    const props = toolbar({ selected: stroke({ fadeOutSec: 3 }) })
    const fadeIn = screen.getByTestId('fade-in-field') as HTMLInputElement
    fireEvent.change(fadeIn, { target: { value: '7' } })
    expect(props.onFadeInSelected).toHaveBeenLastCalledWith(5)
    // The field goes back to what the stroke holds, not the number typed.
    expect(fadeIn.value).toBe('0')
  })

  it('shows the selected stroke\u2019s level in dB beside its fades, stepped by one over its range', () => {
    toolbar({ selected: stroke({ gainDb: -7.5 }) })
    const level = screen.getByTestId('level-field') as HTMLInputElement
    expect(level.value).toBe('-7.5')
    expect(level.type).toBe('number')
    expect(level.min).toBe('-36')
    expect(level.max).toBe('6')
    expect(level.step).toBe('1')
    expect(screen.getByLabelText('Level')).toBe(level)
    // After the fades, in the same group.
    const fields = [...screen.getByTestId('selection-actions').querySelectorAll('input')]
    expect(fields.map((field) => field.dataset.testid)).toEqual([
      'fade-in-field',
      'fade-out-field',
      'level-field',
    ])
    cleanup()
    toolbar({ selected: stroke() })
    expect((screen.getByTestId('level-field') as HTMLInputElement).value).toBe('0')
  })

  it('hands a typed level on in dB, waits out a number half typed, and keeps it in range', () => {
    const props = toolbar({ selected: stroke() })
    const level = screen.getByTestId('level-field') as HTMLInputElement
    fireEvent.change(level, { target: { value: '-6' } })
    expect(props.onLevelSelected).toHaveBeenLastCalledWith(-6)
    fireEvent.change(level, { target: { value: '' } })
    expect(props.onLevelSelected).toHaveBeenCalledTimes(1)
    fireEvent.blur(level)
    expect(level.value).toBe('0')

    fireEvent.change(level, { target: { value: '-80' } })
    expect(props.onLevelSelected).toHaveBeenLastCalledWith(-36)
    fireEvent.change(level, { target: { value: '12' } })
    expect(props.onLevelSelected).toHaveBeenLastCalledWith(6)
    // The field goes back to what the stroke holds, not the number typed.
    expect(level.value).toBe('0')
    expect(props.onFadeInSelected).not.toHaveBeenCalled()
  })

  it('switches to the automate tool for the selected stroke, from its own row on a small screen', () => {
    // In the one row the Automate tool is beside it, and the row does not say it twice.
    toolbar({ selected: stroke() })
    expect(screen.queryByTestId('automate-stroke')).toBeNull()
    cleanup()
    const props = toolbar({ compact: true, selected: stroke() })
    const automate = screen.getByTestId('automate-stroke')
    expect(automate.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(automate)
    expect(props.onAutomateSelected).toHaveBeenCalledTimes(1)
  })

  it('keeps mute, reverse, duplicate and delete, and clear auto once there is automation', () => {
    const props = toolbar({ selected: stroke({ automation: [[0.5, 0.5]] }) })
    for (const [name, handler] of [
      ['Mute', props.onMuteSelected],
      ['Reverse', props.onReverseSelected],
      ['Duplicate', props.onDuplicateSelected],
      ['Clear auto', props.onClearAutomation],
      ['Delete', props.onDeleteSelected],
    ] as const) {
      fireEvent.click(screen.getByRole('button', { name }))
      expect(handler, name).toHaveBeenCalledTimes(1)
    }
    cleanup()
    toolbar({ selected: stroke() })
    expect(screen.queryByRole('button', { name: 'Clear auto' })).toBeNull()
  })

  it('says in the info view what every control does, with no stroke selected and with one', () => {
    toolbar()
    expect(undescribedControls(document.body)).toEqual([])
    // The row says what is in hand.
    expect(infoOf('paint-toolbar')).toMatchObject({ title: 'In hand', text: expect.stringMatching(/\nThe piece is in hand/) })
    cleanup()
    toolbar({ selected: stroke() })
    expect(undescribedControls(document.body)).toEqual([])
    expect(infoOf('paint-toolbar')?.text).toMatch(/\nThe picked stroke is in hand/)
    for (const [id, title] of [
      ['stroke-name', 'Stroke name'],
      ['fade-in-field', 'Fade in'],
      ['fade-out-field', 'Fade out'],
      ['level-field', 'Level'],
      ['reverse-stroke', 'Reverse'],
    ] as const) {
      expect(infoOf(id)?.title, id).toBe(title)
      expect(infoOf(id)?.text.length, id).toBeGreaterThan(20)
    }
    cleanup()
    // Everything a stroke can show at once: automation to clear, muted, reversed, the automate tool.
    toolbar({
      tool: 'automate',
      selected: stroke({ automation: [[0.5, 0.5]], muted: true, reversed: true }),
    })
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('has the info view follow what a click on a lit cell would do', () => {
    const text = (name: string) => resolveInfo(screen.getByRole('button', { name }), document.body)?.text
    toolbar({ compact: true, selected: stroke() })
    expect(text('Mute')).toMatch(/^Silences the selected stroke.*\nKey: 0\.$/)
    expect(text('Reverse')).toMatch(/^Plays the selected stroke backwards.*\nKey: R\.$/)
    expect(text('Automate')).toMatch(/^Switches to the Automate tool.*\nKey: 4\.$/)
    expect(text('Delete')).toMatch(/\nKey: Delete\.$/)
    cleanup()
    toolbar({ compact: true, tool: 'automate', selected: stroke({ muted: true, reversed: true }) })
    expect(text('Mute')).toMatch(/^The selected stroke is muted/)
    expect(text('Reverse')).toMatch(/plays it forwards again/)
    expect(text('Automate')).toMatch(/^The Automate tool is on/)
  })
})

describe('StrokeHandles', () => {
  const pxPerSec = 25
  const left = (testId: string) => parseFloat(screen.getByTestId(testId).style.left)

  it('lies over the stroke and takes no pointer events from it', () => {
    const clip = stroke()
    render(<StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot={null} dragging={null} />)
    const overlay = screen.getByTestId('stroke-handles')
    expect(overlay.style.left).toBe('100px')
    expect(overlay.style.top).toBe(`${3 * ROW_PX}px`)
    expect(overlay.style.width).toBe('200px')
    expect(overlay.style.height).toBe(`${2 * ROW_PX}px`)
    expect(overlay.className).toContain('pointer-events-none')
    expect(overlay.getAttribute('aria-hidden')).toBe('true')
  })

  it('centres each fade knob where that fade is grabbed', () => {
    for (const fades of [
      { fadeInSec: 0, fadeOutSec: 0 },
      { fadeInSec: 2, fadeOutSec: 3 },
    ]) {
      const clip = stroke(fades)
      render(<StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot={null} dragging={null} />)
      const { fadeInX, fadeOutX } = clipHandles(clipShape(clip, clip, 200, 2 * ROW_PX, 1 / pxPerSec))
      expect(Math.abs(left('fade-handle-in') + FADE_KNOB_PX / 2 - fadeInX)).toBeLessThanOrEqual(0.5)
      expect(Math.abs(left('fade-handle-out') + FADE_KNOB_PX / 2 - fadeOutX)).toBeLessThanOrEqual(0.5)
      // One grip at each end, half way down the edge a trim is dragged from, and inside the stroke.
      const [start] = screen.getAllByTestId('trim-grip-start')
      const [end] = screen.getAllByTestId('trim-grip-end')
      expect(screen.getAllByTestId(/^trim-grip-/)).toEqual([start, end])
      expect(start.style.top).toBe(end.style.top)
      expect(parseFloat(start.style.top) + parseFloat(start.style.height) / 2).toBe(ROW_PX)
      expect(parseFloat(start.style.left)).toBeGreaterThan(0)
      expect(end.style.right).toBe(start.style.left)
      expect(end.style.width).toBe(start.style.width)
      cleanup()
    }
  })

  it('follows the fade the stroke draws when a crossfade made it longer', () => {
    const clip = stroke()
    render(
      <StrokeHandles
        clip={clip}
        fades={{ fadeInSec: 4, fadeOutSec: 0 }}
        pxPerSec={pxPerSec}
        hot={null}
        dragging={null}
      />,
    )
    expect(Math.abs(left('fade-handle-in') + FADE_KNOB_PX / 2 - 100)).toBeLessThanOrEqual(0.5)
  })

  it('reads the length out beside the fade being dragged, and no other time', () => {
    const clip = stroke({ fadeInSec: 1.5, fadeOutSec: 0.5 })
    const view = render(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="fade-in" dragging={null} />,
    )
    expect(screen.queryByTestId('fade-readout')).toBeNull()
    view.rerender(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="fade-in" dragging="fade-in" />,
    )
    expect(screen.getByTestId('fade-readout').textContent).toBe('1.5 s')
    view.rerender(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="fade-out" dragging="fade-out" />,
    )
    expect(screen.getByTestId('fade-readout').textContent).toBe('0.5 s')
    view.rerender(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="move" dragging="move" />,
    )
    expect(screen.queryByTestId('fade-readout')).toBeNull()
  })

  it('draws the level line across the stroke with its grip in the middle, where a press takes it', () => {
    for (const [rows, gainDb] of [
      [1, 0],
      [2, 0],
      [2, -18],
      [4, -36],
      [4, 6],
    ] as const) {
      const clip = stroke({ rows, gainDb })
      render(<StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot={null} dragging={null} />)
      const { level } = clipHandles(clipShape(clip, clip, 200, rows * ROW_PX, 1 / pxPerSec))
      if (!level) throw new Error('a drawn stroke has a level line')
      const line = screen.getByTestId('level-line')
      const grip = screen.getByTestId('level-grip')
      expect(Math.abs(parseFloat(line.style.top) - level.y), `${rows} rows`).toBeLessThanOrEqual(0.5)
      // The grip's middle is on the line, and in the middle of the stroke's length.
      const middle = parseFloat(grip.style.top) + (LEVEL_GRIP_HEIGHT_PX - 1) / 2
      expect(middle).toBe(parseFloat(line.style.top))
      expect(parseFloat(grip.style.left) + LEVEL_GRIP_HALF_PX).toBe(level.x)
      expect(grip.style.width).toBe(`${2 * LEVEL_GRIP_HALF_PX}px`)
      // Nothing is read out while the pointer is somewhere else.
      expect(screen.queryByTestId('level-readout')).toBeNull()
      cleanup()
    }
  })

  it('passes the line behind the stroke\u2019s name and stands the grip beside it', () => {
    const clip = stroke()
    // The stroke as the kit draws it under the overlay: 200 by 40 px at 100, 60, its name 14 to 120 px in.
    const rects = new Map<string, Partial<DOMRect>>([
      ['stroke-handles', { left: 100, right: 300, top: 60, bottom: 100 }],
      ['kit-stroke', { left: 100, right: 300, top: 60, bottom: 100 }],
      ['kit-name', { left: 114, right: 220, top: 72, bottom: 86 }],
    ])
    const measure = vi
      .spyOn(HTMLElement.prototype, 'getBoundingClientRect')
      .mockImplementation(function (this: HTMLElement) {
        return { left: 0, right: 0, top: 0, bottom: 0, ...rects.get(this.dataset.testid ?? '') } as DOMRect
      })
    try {
      render(
        <div>
          <div data-region={clip.id} data-testid="kit-stroke">
            <span className="lm-stroke__tag" data-testid="kit-name" />
          </div>
          <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot={null} dragging={null} />
        </div>,
      )
      const name = { endPx: 120, topPx: 12, bottomPx: 26 }
      expect(strokeNamePlace(screen.getByTestId('kit-stroke'))).toEqual(name)
      // 0 dB on two rows is 15 px down: inside the name's 12 to 26.
      const spans = screen.getAllByTestId('level-line').map((line) => [
        parseFloat(line.style.left),
        parseFloat(line.style.left) + parseFloat(line.style.width),
      ])
      expect(spans).toEqual([
        [0, 14],
        [120, 200],
      ])
      const grip = screen.getByTestId('level-grip')
      expect(parseFloat(grip.style.left)).toBe(120 + LEVEL_NAME_GAP_PX)
      const { level } = clipHandles(clipShape(clip, clip, 200, 2 * ROW_PX, 1 / pxPerSec, name))
      expect(parseFloat(grip.style.left) + LEVEL_GRIP_HALF_PX).toBe(level?.x)
      cleanup()

      // In a drag the name grows with the level it shows; the grip stays where it was taken.
      const held = (dragging: 'gain' | null, gainDb: number) => {
        const dragged = { ...clip, gainDb }
        return (
          <div>
            <div data-region={clip.id} data-testid="kit-stroke">
              <span className="lm-stroke__tag" data-testid="kit-name" />
            </div>
            <StrokeHandles
              clip={dragged}
              fades={dragged}
              pxPerSec={pxPerSec}
              hot={dragging}
              dragging={dragging}
            />
          </div>
        )
      }
      const view = render(held('gain', 0))
      const gripLeft = () => parseFloat(screen.getByTestId('level-grip').style.left)
      expect(gripLeft()).toBe(120 + LEVEL_NAME_GAP_PX)
      rects.set('kit-name', { left: 114, right: 250, top: 72, bottom: 86 })
      view.rerender(held('gain', -6))
      expect(gripLeft()).toBe(120 + LEVEL_NAME_GAP_PX)
      // Let go, it stands beside the name again.
      view.rerender(held(null, -6))
      expect(gripLeft()).toBe(150 + LEVEL_NAME_GAP_PX)
      rects.set('kit-name', { left: 114, right: 220, top: 72, bottom: 86 })
      cleanup()

      // Turned down under the name, the line is whole again.
      const quiet = stroke({ gainDb: -30 })
      render(
        <div>
          <div data-region={quiet.id} data-testid="kit-stroke">
            <span className="lm-stroke__tag" data-testid="kit-name" />
          </div>
          <StrokeHandles clip={quiet} fades={quiet} pxPerSec={pxPerSec} hot={null} dragging={null} />
        </div>,
      )
      expect(screen.getAllByTestId('level-line')).toHaveLength(1)
      expect(screen.getByTestId('level-line').style.width).toBe('200px')
    } finally {
      measure.mockRestore()
    }
  })

  it('has no name to step round on a stroke that shows none', () => {
    render(<div data-testid="bare" />)
    expect(strokeNamePlace(screen.getByTestId('bare'))).toBeUndefined()
  })

  it('reads the level out while the pointer is on the grip and while it is dragged', () => {
    const clip = stroke({ gainDb: -6 })
    const view = render(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="gain" dragging={null} />,
    )
    expect(screen.getByTestId('level-readout').textContent).toBe('\u22126.0 dB')
    expect(screen.getByTestId('level-grip').hasAttribute('data-hot')).toBe(true)
    expect(screen.getByTestId('fade-handle-in').hasAttribute('data-hot')).toBe(false)
    const dragged = { ...clip, gainDb: -17.5 }
    view.rerender(
      <StrokeHandles clip={dragged} fades={dragged} pxPerSec={pxPerSec} hot="gain" dragging="gain" />,
    )
    expect(screen.getByTestId('level-readout').textContent).toBe('\u221217.5 dB')
    view.rerender(
      <StrokeHandles clip={dragged} fades={dragged} pxPerSec={pxPerSec} hot="move" dragging="move" />,
    )
    expect(screen.queryByTestId('level-readout')).toBeNull()
    expect(screen.getByTestId('level-grip').hasAttribute('data-hot')).toBe(false)
  })

  it('leaves the grip off a stroke with no room for it, and keeps the line', () => {
    // One row and under two seconds: the fade handles take the whole top band.
    const low = stroke({ rows: 1, durationSec: 2 })
    const view = render(
      <StrokeHandles clip={low} fades={low} pxPerSec={pxPerSec} hot={null} dragging={null} />,
    )
    expect(screen.getByTestId('level-line')).toBeTruthy()
    expect(screen.queryByTestId('level-grip')).toBeNull()
    expect(screen.getByTestId('fade-handle-in')).toBeTruthy()
    // A drag that began where there was room keeps its grip to the end.
    view.rerender(
      <StrokeHandles clip={low} fades={low} pxPerSec={pxPerSec} hot="gain" dragging="gain" />,
    )
    expect(screen.getByTestId('level-grip')).toBeTruthy()
  })

  it('draws its handles once a stroke that could only be moved has decoded', () => {
    const waiting = stroke({ sourceDurationSec: null })
    const view = render(
      <StrokeHandles clip={waiting} fades={waiting} pxPerSec={pxPerSec} hot={null} dragging={null} />,
    )
    expect(screen.queryByTestId('stroke-handles')).toBeNull()
    const decoded = stroke()
    view.rerender(
      <StrokeHandles clip={decoded} fades={decoded} pxPerSec={pxPerSec} hot={null} dragging={null} />,
    )
    expect(screen.getByTestId('level-grip')).toBeTruthy()
    expect(screen.getByTestId('fade-handle-in')).toBeTruthy()
  })

  it('draws nothing on a stroke that can only be moved, and no grips on a short one', () => {
    const waiting = stroke({ sourceDurationSec: null })
    render(
      <StrokeHandles clip={waiting} fades={waiting} pxPerSec={pxPerSec} hot={null} dragging={null} />,
    )
    expect(screen.queryByTestId('stroke-handles')).toBeNull()
    cleanup()

    const short = stroke({ durationSec: 1 })
    render(<StrokeHandles clip={short} fades={short} pxPerSec={pxPerSec} hot={null} dragging={null} />)
    expect(screen.getByTestId('fade-handle-in')).toBeTruthy()
    expect(screen.queryByTestId('trim-grip-start')).toBeNull()
  })

  it('says in the info view what dragging each handle changes', () => {
    const clip = stroke({ fadeInSec: 1 })
    const { container } = render(
      <StrokeHandles clip={clip} fades={clip} pxPerSec={pxPerSec} hot="gain" dragging="fade-in" />,
    )
    expect(undescribedControls(container)).toEqual([])
    for (const [id, part] of [
      ['fade-handle-in', 'fade-in'],
      ['fade-handle-out', 'fade-out'],
      ['trim-grip-start', 'trim-start'],
      ['trim-grip-end', 'trim-end'],
      ['level-grip', 'gain'],
    ] as const) {
      expect(infoOf(id), id).toEqual(HANDLE_INFO[part])
      expect(HANDLE_INFO[part].text, id).toMatch(/^Drag /)
    }
    for (const id of ['level-line', 'level-readout', 'fade-readout']) {
      expect(infoOf(id)?.text.length, id).toBeGreaterThan(20)
    }
  })
})

describe('AutomationGuide', () => {
  it('draws the rest line only while the stroke has no points', () => {
    const view = render(<AutomationGuide clip={stroke()} pxPerSec={25} ghost={null} hotNode={-1} />)
    expect(screen.getByTestId('automation-rest-line').getAttribute('stroke-dasharray')).toBe('3 3')
    view.rerender(
      <AutomationGuide
        clip={stroke({ automation: [[0.5, 0.5]] })}
        pxPerSec={25}
        ghost={null}
        hotNode={-1}
      />,
    )
    expect(screen.queryByTestId('automation-rest-line')).toBeNull()
  })

  it('shows a ghost where a click would add a point and marks the point under the pointer', () => {
    const clip = stroke({ automation: [[0.5, 0.5]] })
    const view = render(<AutomationGuide clip={clip} pxPerSec={25} ghost={[60, 12]} hotNode={-1} />)
    const ghost = screen.getByTestId('automation-ghost')
    expect(ghost.tagName).toBe('circle')
    expect([ghost.getAttribute('cx'), ghost.getAttribute('cy')]).toEqual(['60', '12'])
    expect(screen.queryByTestId('automation-hot-point')).toBeNull()

    view.rerender(<AutomationGuide clip={clip} pxPerSec={25} ghost={null} hotNode={0} />)
    expect(screen.queryByTestId('automation-ghost')).toBeNull()
    const hot = screen.getByTestId('automation-hot-point')
    // The one point sits half way along a 200 px stroke, at half level.
    expect([hot.getAttribute('cx'), hot.getAttribute('cy')]).toEqual(['100', '20'])
    // It is drawn larger than the ghost: the one a press takes.
    expect(Number(hot.getAttribute('r'))).toBeGreaterThan(Number(ghost.getAttribute('r')))
  })

  it('says in the info view what its line, its ghost and its marked point are', () => {
    const view = render(<AutomationGuide clip={stroke()} pxPerSec={25} ghost={[60, 12]} hotNode={-1} />)
    expect(undescribedControls(view.container)).toEqual([])
    expect(infoOf('automation-rest-line')?.title).toBe('Level line')
    expect(infoOf('automation-ghost')?.title).toBe('New level point')
    view.rerender(
      <AutomationGuide
        clip={stroke({ automation: [[0.5, 0.5]] })}
        pxPerSec={25}
        ghost={null}
        hotNode={0}
      />,
    )
    expect(infoOf('automation-hot-point')).toEqual(LEVEL_POINT_INFO)
  })
})

describe('PaintToolbar depth', () => {
  it('shows the depth in whole percent along a line, stepped by one', async () => {
    const props = toolbar({ depth: 0.5 })
    await drawn()
    const slider = sliderPart(screen.getByTestId('depth-field'))
    expect(slider.getAttribute('aria-label')).toBe('Depth')
    expect(['aria-valuemin', 'aria-valuemax', 'aria-valuenow'].map((name) => slider.getAttribute(name))).toEqual(['0', '100', '50'])
    fireEvent.keyDown(slider, { key: 'ArrowUp' })
    await drawn()
    expect(props.onDepthChange).toHaveBeenLastCalledWith(0.51)
    // What the page did not take is not shown.
    expect(numberHost(screen.getByTestId('depth-field')).value).toBe(50)
    cleanup()
    // With a stroke picked the row is the stroke's; Piece brings the depth back.
    toolbar({ depth: 1, selected: stroke() })
    expect(screen.queryByTestId('depth-field')).toBeNull()
    fireEvent.click(screen.getByTestId('piece-toggle'))
    await drawn()
    expect(numberHost(screen.getByTestId('depth-field')).value).toBe(100)
  })

  it('hands the depth on as a part of one, and says when a hand takes it and lets go so one drag is one undo step', async () => {
    const told: string[] = []
    toolbar({
      depth: 1,
      onDepthChange: (depth) => told.push(`depth ${depth}`),
      turning: { begin: () => told.push('begin'), end: (kept) => told.push(`end ${kept}`) },
    })
    await drawn()
    await handSets(screen.getByTestId('depth-field'), 40)
    expect(told).toEqual(['begin', 'depth 0.4', 'end true'])
    // Past its ends it is taken as far as it goes.
    told.length = 0
    await handSets(screen.getByTestId('depth-field'), -20)
    expect(told).toEqual(['begin', 'depth 0', 'end true'])
  })

  it('is quiet at the whole depth, where a piece starts, and not once it is moved', async () => {
    toolbar({ depth: 1 })
    await drawn()
    expect(numberHost(screen.getByTestId('depth-field')).hasAttribute('data-usual')).toBe(true)
    cleanup()
    toolbar({ depth: 0.99 })
    await drawn()
    expect(numberHost(screen.getByTestId('depth-field')).hasAttribute('data-usual')).toBe(false)
  })

  it('says in the info view what the depth does to a stroke low on the field', () => {
    toolbar({ depth: 0.5 })
    expect(undescribedControls(document.body)).toEqual([])
    expect(infoOf('depth-field')).toMatchObject({
      title: 'Depth',
      text: expect.stringMatching(/up to 12 dB quieter.*At 0 every row sounds the same\.\nDrag it, or press the line where it should go\. Shift is finer, a double-click puts it back, and a click on the number types one\. The arrow keys step by one\. One drag is one undo step\.$/),
    })
  })
})

// A field keeps what is typed until it is left. One that had the focus went on showing it after an undo
// or an agent's change had set the value to something else, and so said what the stroke no longer held.
describe('PaintToolbar, a number field set from elsewhere while it is typed in', () => {
  /** A toolbar whose fields hold what is typed into them, as the page's do, and can be set from outside. */
  function live(picked = true) {
    let set: (change: { stroke?: Partial<SampleRegion>; depth?: number; vibe?: number }) => void = () => {}
    function Held() {
      const [selected, setSelected] = useState(stroke())
      const [depth, setDepth] = useState(1)
      const [vibe, setVibe] = useState({ id: 'tape', amount: 0.5 })
      set = (change) => {
        if (change.stroke) setSelected((was) => ({ ...was, ...change.stroke }))
        if (change.depth !== undefined) setDepth(change.depth)
        if (change.vibe !== undefined) setVibe((was) => ({ ...was, amount: change.vibe! }))
      }
      return (
        <PaintToolbar
          {...BARE}
          selected={picked ? selected : null}
          onFadeInSelected={(fadeInSec) => setSelected((was) => ({ ...was, fadeInSec }))}
          onFadeOutSelected={(fadeOutSec) => setSelected((was) => ({ ...was, fadeOutSec }))}
          onLevelSelected={(gainDb) => setSelected((was) => ({ ...was, gainDb }))}
          depth={depth}
          onDepthChange={setDepth}
          vibe={vibe}
          onVibeChange={(change) => setVibe((was) => ({ ...was, ...change }))}
        />
      )
    }
    render(<Held />)
    return (change: Parameters<typeof set>[0]) => act(() => set(change))
  }
  const field = (id: string) => screen.getByTestId<HTMLInputElement>(id)

  it('shows the value an undo or an agent set, and still waits out a number on its way', () => {
    type Outside = ReturnType<typeof live>
    const cases: [string, string, Parameters<Outside>[0], string][] = [
      ['fade-in-field', '2.50', { stroke: { fadeInSec: 0.5 } }, '0.5'],
      ['fade-out-field', '1.50', { stroke: { fadeOutSec: 0 } }, '0'],
      ['level-field', '-6.0', { stroke: { gainDb: 3 } }, '3'],
    ]
    const outside: Outside = live(true)
    for (const [id, typed, change, after] of cases) {
      fireEvent.focus(field(id))
      fireEvent.change(field(id), { target: { value: typed } })
      // What was typed gave the value, so it stays as it was typed.
      expect(field(id).value, id).toBe(typed)
      // Set from elsewhere, with the field never left: it shows what the piece holds now.
      outside(change)
      expect(field(id).value, id).toBe(after)
      // And goes on taking what is typed.
      fireEvent.change(field(id), { target: { value: typed } })
      expect(field(id).value, id).toBe(typed)
      fireEvent.blur(field(id))
    }
  })

  it('has the two lines of the piece go where an undo or an agent puts them', async () => {
    const outside = live(false)
    await drawn()
    for (const [id, change, after] of [
      ['depth-field', { depth: 0.9 }, 90],
      ['vibe-amount', { vibe: 1 }, 100],
    ] as const) {
      await handSets(screen.getByTestId(id), 40)
      expect(numberHost(screen.getByTestId(id)).value, id).toBe(40)
      outside(change)
      await drawn()
      expect(numberHost(screen.getByTestId(id)).value, id).toBe(after)
      expect(sliderPart(screen.getByTestId(id)).getAttribute('aria-valuenow'), id).toBe(String(after))
    }
  })

  it('lets go of a field cleared to type when the value is set from elsewhere, and of nothing when another value is', () => {
    const outside = live()
    fireEvent.change(field('level-field'), { target: { value: '' } })
    expect(field('level-field').value).toBe('')
    // Another field's value changing is not this one's: the cleared field stays cleared.
    outside({ stroke: { fadeInSec: 1 } })
    expect(field('level-field').value).toBe('')
    expect(field('fade-in-field').value).toBe('1')
    outside({ stroke: { gainDb: -12 } })
    expect(field('level-field').value).toBe('-12')
  })
})

// While it is held the strokes wait to age, as under a drag on the field, and what anyone else does meanwhile is a
// step of its own.
describe('PaintToolbar, a hand on Depth and on the vibe’s amount', () => {
  /** The toolbar over a real arrangement with one stroke and a vibe, as the page wires it. */
  async function wired() {
    const arrangement = new Arrangement()
    arrangement.commit([stroke({ row: 3 })], 'Paint stroke')
    arrangement.setAge(1)
    arrangement.setVibe({ id: 'tape', amount: 0.7 })
    // The pass the stroke sits out for having just been laid.
    arrangement.age()
    const turning = { begin: () => arrangement.beginTurn(), end: (kept: boolean) => arrangement.endTurn(kept) }
    function Wired() {
      const [, draw] = useState(0)
      useEffect(() => arrangement.onChange(() => draw((count) => count + 1)), [])
      const { depth, vibe, age } = arrangement.snapshot
      return (
        <PaintToolbar
          {...BARE}
          depth={depth}
          onDepthChange={(amount) => arrangement.setDepth(amount)}
          vibe={vibe}
          onVibeChange={(change) => arrangement.setVibe(change)}
          age={age}
          turning={turning}
        />
      )
    }
    const { unmount } = render(<Wired />)
    await drawn()
    const values = () => [arrangement.snapshot.depth, arrangement.snapshot.vibe.amount]
    return { arrangement, values, unmount }
  }
  const letsGo = () => act(async () => void fireEvent.pointerUp(window, { pointerId: 1, pointerType: 'mouse', isPrimary: true }))

  it.each(['depth-field', 'vibe-amount'])('%s holds the strokes where they are until it is let go of, and is one step', async (id) => {
    const { arrangement, values } = await wired()
    const [before, was, row] = [arrangement.undoSteps, values(), arrangement.strokes[0].row]
    act(() => pulls(screen.getByTestId(id), { x: -40 }))
    expect(values()).not.toEqual(was)
    act(() => void arrangement.age())
    expect(arrangement.strokes[0].row).toBe(row)
    act(() => {
      fireEvent.pointerMove(window, { pointerId: 1, pointerType: 'mouse', isPrimary: true, buttons: 1, clientX: 0, clientY: 300 })
    })
    await letsGo()
    // The pass that came round meanwhile lands now.
    expect(arrangement.strokes[0].row).toBeGreaterThan(row)
    expect(arrangement.gestureOpen).toBe(false)
    expect(arrangement.undoSteps).toHaveLength(before.length + 1)
    act(() => void arrangement.undo())
    expect(values()).toEqual(was)
    expect(arrangement.undoSteps).toEqual(before)
  })

  it.each(['depth-field', 'vibe-amount'])('%s leaves what lands under the hand a step of its own', async (id) => {
    const { arrangement, values } = await wired()
    const [before, was] = [arrangement.undoSteps, values()]
    act(() => pulls(screen.getByTestId(id), { x: -40 }))
    const held = values()
    // A stroke an agent lays.
    act(() => arrangement.commit([...arrangement.strokes, stroke({ id: 'b', startSec: 20 })], 'Paint stroke'))
    act(() => {
      fireEvent.pointerMove(window, { pointerId: 1, pointerType: 'mouse', isPrimary: true, buttons: 1, clientX: 100000, clientY: 300 })
    })
    expect(values()).not.toEqual(held)
    await letsGo()
    expect(arrangement.undoSteps).toHaveLength(before.length + 3)
    act(() => void arrangement.undo())
    expect(values()).toEqual(held)
    expect(arrangement.strokes).toHaveLength(2)
    act(() => void arrangement.undo())
    expect(values()).toEqual(held)
    expect(arrangement.strokes).toHaveLength(1)
    act(() => void arrangement.undo())
    expect(values()).toEqual(was)
  })

  it.each(['depth-field', 'vibe-amount'])('%s keeps a value given in one go: typed, or put back by a double click', async (id) => {
    const { arrangement, values } = await wired()
    const [before, was] = [arrangement.undoSteps, values()]
    await handSets(screen.getByTestId(id), 40)
    expect(values()).toContain(0.4)
    expect(arrangement.undoSteps).toHaveLength(before.length + 1)
    await handSets(screen.getByTestId(id), 55)
    expect(values()).toContain(0.55)
    expect(arrangement.undoSteps).toHaveLength(before.length + 2)
    await doubleClicks(screen.getByTestId(id))
    // Where the double click puts each is where it stood here.
    expect(values()).toEqual(was)
    expect(arrangement.undoSteps).toHaveLength(before.length + 3)
  })

  it.each(['depth-field', 'vibe-amount'])('%s called off with Escape is as it was, with no step', async (id) => {
    const { arrangement } = await wired()
    const [before, score] = [arrangement.undoSteps, arrangement.score]
    const host = screen.getByTestId(id)
    act(() => pulls(host, { x: -40 }))
    act(() => sliderPart(host).focus())
    await act(async () => void fireEvent.keyDown(sliderPart(host), { key: 'Escape' }))
    await letsGo()
    expect(arrangement.score).toEqual(score)
    expect(arrangement.undoSteps).toEqual(before)
    expect(arrangement.snapshot.canRedo).toBe(false)
    expect(arrangement.gestureOpen).toBe(false)
  })

  it.each(['depth-field', 'vibe-amount'])('%s called off, or let go of where it was taken, takes back nothing that was done under the hand', async (id) => {
    const { arrangement, values } = await wired()
    // Between two of the percents the slider shows.
    act(() => {
      arrangement.setDepth(0.157)
      arrangement.setVibe({ amount: 0.314 })
    })
    const [was, host] = [values(), screen.getByTestId(id)]
    const lays = (stroked: string) => act(() => arrangement.commit([...arrangement.strokes, stroke({ id: stroked, startSec: 20 })], 'Paint stroke'))
    act(() => pulls(host, { x: 40 }))
    expect(values()).not.toEqual(was)
    lays('b')
    act(() => sliderPart(host).focus())
    await act(async () => void fireEvent.keyDown(sliderPart(host), { key: 'Escape' }))
    await letsGo()
    expect(values()).toEqual(was)
    expect(arrangement.strokes.map((each) => each.id)).toContain('b')

    act(() => numberHost(host).begin())
    expect(arrangement.gestureOpen).toBe(true)
    lays('c')
    await act(async () => numberHost(host).commit())
    expect(arrangement.gestureOpen).toBe(false)
    expect(values()).toEqual(was)
    expect(arrangement.strokes.map((each) => each.id)).toContain('c')
  })

  it('closes the gesture of one taken off the page while it is held', async () => {
    const { arrangement, unmount } = await wired()
    act(() => pulls(screen.getByTestId('depth-field'), { x: -40 }))
    expect(arrangement.gestureOpen).toBe(true)
    unmount()
    await letsGo()
    expect(arrangement.gestureOpen).toBe(false)
  })
})

// Each key typed into a stroke's field handed its value on as a step of its own: "2.25" took three undos.
describe('PaintToolbar, a figure typed into a field of the selected stroke', () => {
  /** The toolbar over a real arrangement with one stroke, selected, as the page wires it. */
  function wired() {
    const arrangement = new Arrangement()
    arrangement.commit([stroke()], 'Paint stroke')
    const typing = { begin: () => arrangement.beginTyping(), end: (kept: boolean) => arrangement.endTyping(kept) }
    const edit = (change: (was: SampleRegion) => SampleRegion) =>
      arrangement.commit(arrangement.strokes.map(change), 'Edit stroke')
    function Wired() {
      const [, draw] = useState(0)
      useEffect(() => arrangement.onChange(() => draw((count) => count + 1)), [])
      const selected = arrangement.strokes[0] ?? null
      return (
        <PaintToolbar
          {...BARE}
          selected={selected}
          onFadeInSelected={(fadeInSec) => edit((was) => ({ ...was, fadeInSec }))}
          onFadeOutSelected={(fadeOutSec) => edit((was) => ({ ...was, fadeOutSec }))}
          onLevelSelected={(gainDb) => edit((was) => ({ ...was, gainDb }))}
          typing={typing}
        />
      )
    }
    render(<Wired />)
    return arrangement
  }
  const field = (id: string) => screen.getByTestId<HTMLInputElement>(id)
  /** The keys of a figure, one at a time, in the field that has the keys. */
  function type(id: string, figure: string) {
    act(() => field(id).focus())
    for (let keys = 1; keys <= figure.length; keys += 1) {
      fireEvent.change(field(id), { target: { value: figure.slice(0, keys) } })
    }
  }

  it.each([
    ['fade-out-field', '2.25', 'fadeOutSec', 2.25, 0],
    ['fade-in-field', '1.5', 'fadeInSec', 1.5, 0],
    ['level-field', '-12', 'gainDb', -12, 0],
  ] as const)('makes one undo step of %s typed as %s and left', (id, figure, key, value, was) => {
    const arrangement = wired()
    const before = arrangement.undoSteps
    type(id, figure)
    // Heard and shown as it is typed.
    expect(arrangement.strokes[0][key]).toBe(value)
    expect(field(id).value).toBe(figure)
    act(() => field(id).blur())
    expect(arrangement.undoSteps).toHaveLength(before.length + 1)
    act(() => void arrangement.undo())
    expect(arrangement.strokes[0][key]).toBe(was)
    expect(arrangement.undoSteps).toEqual(before)
    expect(field(id).value).toBe(String(was))
  })

  it('makes a second figure a second step, and shows an undo made while the field has the keys', () => {
    const arrangement = wired()
    const before = arrangement.undoSteps
    type('fade-out-field', '2.25')
    act(() => field('fade-out-field').blur())
    type('fade-out-field', '3.5')
    expect(arrangement.undoSteps).toHaveLength(before.length + 2)
    // Undone with the field never left: the whole of the second figure goes, and the field says so.
    act(() => void arrangement.undo())
    expect(arrangement.strokes[0].fadeOutSec).toBe(2.25)
    expect(field('fade-out-field').value).toBe('2.25')
    expect(arrangement.undoSteps).toHaveLength(before.length + 1)
    act(() => field('fade-out-field').blur())
  })

  it('puts back what was there on Escape and leaves no step', () => {
    const arrangement = wired()
    const before = arrangement.undoSteps
    type('level-field', '-12')
    fireEvent.keyDown(field('level-field'), { key: 'Escape' })
    expect(arrangement.strokes[0].gainDb).toBe(0)
    expect(field('level-field').value).toBe('0')
    expect(arrangement.undoSteps).toEqual(before)
    expect(arrangement.snapshot.canRedo).toBe(false)
    // Escape in a field nothing was typed into takes back nothing of what came before.
    act(() => field('level-field').blur())
    type('level-field', '-6')
    act(() => field('level-field').blur())
    act(() => field('level-field').focus())
    fireEvent.keyDown(field('level-field'), { key: 'Escape' })
    expect(arrangement.strokes[0].gainDb).toBe(-6)
  })

  it('closes the step of a field taken off the page while it is typed in', () => {
    const arrangement = wired()
    const before = arrangement.undoSteps
    type('fade-in-field', '1.5')
    // The stroke goes (an agent removes it): the field hears no blur.
    act(() => arrangement.commit([], 'Delete stroke'))
    expect(screen.queryByTestId('fade-in-field')).toBeNull()
    act(() => arrangement.commit([stroke({ id: 'next' })], 'Paint stroke'))
    act(() => arrangement.commit([stroke({ id: 'next', muted: true })], 'Edit stroke'))
    // The figure and the removal under it are one step, and the two edits after the field went are two.
    expect(arrangement.undoSteps).toHaveLength(before.length + 3)
  })

  it('says in the info view that a typed value is one undo step', () => {
    wired()
    for (const id of ['fade-in-field', 'fade-out-field', 'level-field']) {
      expect(infoOf(id)?.text, id).toMatch(/\nA typed value is one undo step, and Esc while typing puts back what was there\.$/)
    }
    expect(undescribedControls(screen.getByTestId('tool-bar'))).toEqual([])
  })
})

describe('PaintToolbar vibe', () => {
  const select = () => screen.getByTestId<HTMLSelectElement>('vibe-select')
  const amount = () => numberHost(screen.getByTestId('vibe-amount'))
  const off = () => screen.getByTestId('vibe-amount').hasAttribute('disabled')

  it('offers every vibe by name, clean first, and shows the one the piece has', () => {
    toolbar()
    expect([...select().options].map((option) => [option.value, option.textContent])).toEqual(
      VIBES.map((vibe) => [vibe.id, vibe.name]),
    )
    expect(select().value).toBe('clean')
    expect(screen.getByTestId('vibe-field').dataset.vibe).toBe('clean')
    expect(screen.getByRole('combobox', { name: 'Vibe' })).toBe(select())
    cleanup()
    toolbar({ vibe: { id: 'dust', amount: 0.4 } })
    expect(select().value).toBe('dust')
    expect(screen.getByTestId('vibe-field').dataset.vibe).toBe('dust')
  })

  it('says what the picked vibe sounds like, and what each one does', () => {
    toolbar({ vibe: { id: 'cassette', amount: 1 } })
    const cassette = VIBES.find((vibe) => vibe.id === 'cassette')!
    expect(select().title).toContain(cassette.text)
    for (const option of select().options) {
      expect(option.title).toBe(VIBES.find((vibe) => vibe.id === option.value)!.text)
    }
  })

  it('hands the picked vibe on by its id, and leaves the amount to stay as it is', () => {
    const props = toolbar()
    fireEvent.change(select(), { target: { value: 'tape' } })
    expect(props.onVibeChange).toHaveBeenLastCalledWith({ id: 'tape' })
    fireEvent.change(select(), { target: { value: 'clean' } })
    expect(props.onVibeChange).toHaveBeenLastCalledWith({ id: 'clean' })
  })

  it('shows how much of the vibe there is in whole percent along a line', async () => {
    toolbar({ vibe: { id: 'tape', amount: 0.35 } })
    await drawn()
    const slider = sliderPart(screen.getByTestId('vibe-amount'))
    expect(slider.getAttribute('aria-label')).toBe('Vibe amount')
    expect(['aria-valuemin', 'aria-valuemax', 'aria-valuenow'].map((name) => slider.getAttribute(name))).toEqual(['0', '100', '35'])
    expect(off()).toBe(false)
  })

  it('hands the amount on as a part of one, kept from 0 to 1, and says when a hand takes it and lets go', async () => {
    const turning = { begin: vi.fn(), end: vi.fn() }
    const props = toolbar({ vibe: { id: 'tape', amount: 0.7 }, turning })
    await drawn()
    await handSets(screen.getByTestId('vibe-amount'), 40)
    expect(props.onVibeChange).toHaveBeenLastCalledWith({ amount: 0.4 })
    expect(turning.begin).toHaveBeenCalledTimes(1)
    expect(turning.end.mock.calls).toEqual([[true]])
    await handSets(screen.getByTestId('vibe-amount'), 250)
    expect(props.onVibeChange).toHaveBeenLastCalledWith({ amount: 1 })
    await handSets(screen.getByTestId('vibe-amount'), -5)
    expect(props.onVibeChange).toHaveBeenLastCalledWith({ amount: 0 })
  })

  it('has no amount to turn while the piece is clean, and says why', () => {
    toolbar({ vibe: NO_VIBE })
    expect(off()).toBe(true)
    expect(amount().closest<HTMLElement>('[title]')?.title).toMatch(/pick a vibe first/)
  })

  it('shows the clean vibe for one this build does not know', () => {
    toolbar({ vibe: { id: 'vaporwave', amount: 0.5 } })
    expect(select().value).toBe('clean')
    expect(off()).toBe(true)
  })
})

describe('PaintToolbar age', () => {
  it('keeps the strokes until a speed is picked, and says which is', () => {
    toolbar({ age: 0 })
    const group = screen.getByRole('group', { name: 'Age' })
    expect(group.dataset.age).toBe('0')
    expect(screen.getByTestId('age-0').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('age-0').textContent).toBe('Never')
    // Its numbers have their unit beside them.
    expect(group.textContent).toBe('AgeNever124rows a pass')
    expect(['age-1', 'age-2', 'age-4'].map((id) => screen.getByTestId(id).textContent)).toEqual([
      '1',
      '2',
      '4',
    ])
    cleanup()
    toolbar({ age: 2 })
    expect(screen.getByTestId('age-2').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('age-0').getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByRole('button', { name: '2 rows a pass' })).toBe(screen.getByTestId('age-2'))
  })

  it('hands the rows a pass on when one is picked', () => {
    const props = toolbar({ age: 0 })
    fireEvent.click(screen.getByTestId('age-4'))
    expect(props.onAgeChange).toHaveBeenLastCalledWith(4)
    fireEvent.click(screen.getByTestId('age-0'))
    expect(props.onAgeChange).toHaveBeenLastCalledWith(0)
  })
})

describe('DepthRuler', () => {
  const fieldPx = 30 * ROW_PX

  it('marks the level in even steps from where a top stroke has its middle, down to the back', () => {
    expect(depthMarks(fieldPx, 1)).toEqual([
      { y: 1 * ROW_PX, label: '0' },
      { y: 6.5 * ROW_PX, label: '-3' },
      { y: 12 * ROW_PX, label: '-6' },
      { y: 17.5 * ROW_PX, label: '-9' },
      { y: 23 * ROW_PX, label: '-12' },
    ])
    // Half the depth is half the fall; a short field has the marks that fit it.
    expect(depthMarks(fieldPx, 0.5).map((mark) => mark.label)).toEqual(['0', '-1.5', '-3', '-4.5', '-6'])
    expect(depthMarks(10 * ROW_PX, 1).map((mark) => mark.label)).toEqual(['0', '-3'])
    // On a flat field every row plays the same.
    expect(depthMarks(fieldPx, 0)).toEqual([{ y: ROW_PX, label: '0' }])
  })

  it('draws the line the pan follows down the field, straight on a flat one', () => {
    const points = (path: string) =>
      path.split(/[ML]/).filter(Boolean).map((point) => point.trim().split(' ').map(Number))
    const weave = points(depthWeavePath(fieldPx, 1))
    expect(weave[0]).toEqual([panX(0), 0])
    expect(weave.at(-1)?.[1]).toBe(fieldPx)
    for (const [x, y] of weave) {
      // Written to a tenth of a px.
      expect(Math.abs(x - panX(placeAt(y / ROW_PX).pan))).toBeLessThanOrEqual(0.051)
    }
    // It reaches both sides, further at the back than near the front.
    const xs = weave.map(([x]) => x)
    expect(Math.max(...xs)).toBeGreaterThan(panX(0.6))
    expect(Math.min(...xs)).toBeLessThan(panX(-0.6))
    expect(points(depthWeavePath(fieldPx, 0)).every(([x]) => x === panX(0))).toBe(true)
  })

  it('points out where the selected stroke sits, and nothing without one', () => {
    const low = { row: DEPTH_ROWS - 4, rows: 2 }
    const place = strokePlace(low)
    render(<DepthRuler amount={1} heightPx={fieldPx} marked={low} />)
    const marker = screen.getByTestId('depth-marker')
    expect(Number(marker.getAttribute('cy'))).toBe((low.row + 1) * ROW_PX)
    expect(Number(marker.getAttribute('cx'))).toBeCloseTo(panX(place.pan), 6)
    expect(marker.getAttribute('data-level')).toBe(String(place.levelDb))
    expect(screen.getAllByTestId('depth-mark')).toHaveLength(5)
    cleanup()
    render(<DepthRuler amount={1} heightPx={fieldPx} marked={null} />)
    expect(screen.queryByTestId('depth-marker')).toBeNull()
  })

  it('says in the info view what the ruler draws, and where the selected stroke stands on it', () => {
    const { container } = render(<DepthRuler amount={1} heightPx={fieldPx} marked={null} />)
    expect(undescribedControls(container)).toEqual([])
    expect(infoOf('depth-ruler')).toMatchObject({
      title: 'Depth ruler',
      text: expect.stringMatching(/^What a stroke's height on the field does to its sound/),
    })
    expect(infoOf('depth-ruler')?.text).not.toMatch(/The dot/)
    // The line is the ruler's; a mark says the level at its own height.
    expect(infoOf('depth-weave')).toEqual(infoOf('depth-ruler'))
    expect(screen.getAllByTestId('depth-mark').map((mark) => resolveInfo(mark)?.text)[1]).toMatch(
      /plays at -3 dB against one at the top/,
    )
    cleanup()

    // Seven rows under the top is between 3 and 4 dB down and, most of the way round the weave, off to the left.
    const low = { row: 7, rows: 2 }
    const place = strokePlace(low)
    expect(place.levelDb).toBeLessThan(-3)
    expect(place.levelDb).toBeGreaterThan(-4)
    expect(place.pan).toBeLessThan(0)
    render(<DepthRuler amount={1} heightPx={fieldPx} marked={low} />)
    // The ruler writes a level whole where it is whole, else to one decimal.
    const level = `${Number(place.levelDb.toFixed(1))} dB`
    const side = `${Math.round(-place.pan * 100)}% to the left`
    expect(infoOf('depth-ruler')?.text).toMatch(new RegExp(`\\nThe dot is the selected stroke: ${level}, ${side}\\.$`))
    expect(infoOf('depth-marker')).toMatchObject({
      title: 'Selected stroke',
      text: expect.stringContaining(`${level}, ${side}.`),
    })
    cleanup()

    // A flat field says so, and a stroke on it is in the middle at 0 dB.
    render(<DepthRuler amount={0} heightPx={fieldPx} marked={low} />)
    expect(infoOf('depth-ruler')?.text).toMatch(
      /^Depth is at 0, so a stroke sounds the same on every row\..*\nThe dot is the selected stroke: 0 dB, in the middle\.$/,
    )
  })
})

describe('The field in the info view', () => {
  function field(overrides: Partial<ComponentProps<typeof Timeline>> = {}) {
    const props: ComponentProps<typeof Timeline> = {
      regions: [],
      clipFades: new Map(),
      sampleInfo: new Map(),
      brushColours: new Map(),
      tool: 'select',
      brush: { sampleId: 1, name: 'pad', url: '/u', rows: 2 },
      selectedId: null,
      depth: 1,
      playhead: createPlayheadStore(),
      startSec: 0,
      onSeek: vi.fn(),
      zoom: 1,
      onZoomChange: vi.fn(),
      follow: false,
      onFollowHold: vi.fn(),
      onDropSample: vi.fn(),
      onClipAdd: vi.fn(),
      onClipChange: vi.fn(),
      onClipRemove: vi.fn(),
      onErase: vi.fn(),
      onGestureStart: vi.fn(),
      onGestureEnd: vi.fn(),
      onSelect: vi.fn(),
      onPaintStart: vi.fn(),
      onPaintEnd: vi.fn(),
      ...overrides,
    }
    return { props, view: render(<Timeline {...props} />) }
  }

  /** jsdom lays nothing out: the field is given a size, so it draws its strokes. */
  function laidOut(run: () => void) {
    const width = vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(800)
    const height = vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(30 * ROW_PX)
    try {
      run()
    } finally {
      width.mockRestore()
      height.mockRestore()
    }
  }

  it('says over the open field what the tool in hand does there, under the tool\u2019s name', () => {
    for (const { tool, label } of PAINT_TOOLS) {
      const entry = fieldInfo(tool, { hasBrush: true, depth: 1 })
      expect(entry.title).toBe(label)
      // The toolbar's own words first, then what a press on the open field does.
      const [hint, open, depth, ...rest] = entry.text.split('\n')
      expect(hint).toBe(toolHint(tool))
      expect(open).toMatch(/open field|from that point/)
      expect(rest).toEqual([])
      // Depth is where a stroke is put: the select tool has it added, the paint
      // tool's hint already says what lower means, and the others place nothing.
      if (tool === 'select') expect(depth).toMatch(/^Height is depth: .*further into the room\.$/)
      else expect(depth).toBeUndefined()
    }
    // Without a brush the paint tool says how to get one, and what a click does until then.
    const bare = fieldInfo('paint', { hasBrush: false, depth: 1 }).text.split('\n')
    expect(bare[0]).toBe(toolHint('paint', null, { hasBrush: false }))
    expect(bare[1]).toMatch(/puts the playhead there/)
    expect(bare[2]).toMatch(/^Height is depth/)
    // On a flat field no tool that places a stroke promises a depth.
    for (const tool of ['select', 'paint'] as const) {
      expect(fieldInfo(tool, { hasBrush: true, depth: 0 }).text.split('\n').at(-1)).toBe(
        'Depth is at 0, so a stroke sounds the same on every row.',
      )
    }
  })

  it('puts that entry on the field, and the ruler and the pane say what they are', () => {
    const { props, view } = field()
    expect(undescribedControls(view.container)).toEqual([])
    expect(infoOf('timeline-surface')).toEqual(fieldInfo('select', { hasBrush: true, depth: 1 }))
    // The empty field's own line is read as the field.
    expect(infoOf('timeline-empty')).toEqual(infoOf('timeline-surface'))
    expect(infoOf('paint-timeline')?.title).toBe('Paint field')
    expect(infoOf('timeline-ruler')).toMatchObject({
      title: 'Time ruler',
      text: expect.stringMatching(/^The time along the loop, from 0:00 to its end at 0:32\. A click puts the playhead there/),
    })
    expect(infoOf('timeline-ruler')?.text).not.toMatch(/The ring/)
    expect(infoOf('playhead')?.title).toBe('Playhead')
    expect(infoOf('depth-ruler')?.title).toBe('Depth ruler')

    view.rerender(<Timeline {...props} tool="paint" brush={null} depth={0} startSec={4} playhead={createPlayheadStore(6)} />)
    expect(infoOf('timeline-surface')).toEqual(fieldInfo('paint', { hasBrush: false, depth: 0 }))
    // The place the playhead was put shows once it has run on: the ruler says what the second mark is.
    expect(infoOf('timeline-ruler')?.text).toMatch(/\nThe ring left behind marks where the playhead was last put\.$/)
    expect(infoOf('start-marker')?.title).toBe('Start marker')
  })

  it('says what a press does to a stroke with each tool, and to each part of it with the select tool', () => {
    const whole = { hasBrush: true, trimmable: true }
    expect(strokeInfo('select', null, whole)).toEqual(strokeInfo('select', 'move', whole))
    expect(strokeInfo('select', 'move', whole).infoTitle).toBeUndefined()
    expect(strokeInfo('select', 'move', whole).info.split('\n')[0]).toBe(HANDLE_INFO.move.text)
    expect(strokeInfo('select', 'move', whole).info).toMatch(/Ctrl drags a copy and leaves the stroke where it is/)
    expect(strokeInfo('select', 'move', whole).info).toMatch(
      /double-click opens the effects of its sound; on a knob or the grip it resets that/,
    )
    for (const part of ['trim-start', 'trim-end', 'fade-in', 'fade-out', 'gain'] as const) {
      expect(strokeInfo('select', part, whole)).toEqual({
        info: HANDLE_INFO[part].text,
        infoTitle: HANDLE_INFO[part].title,
      })
    }
    // Until its sound has decoded a stroke can only be moved, whatever is under the pointer.
    expect(strokeInfo('select', 'move', { hasBrush: true, trimmable: false }).info).toMatch(
      /still loading.*can only be moved\.$/,
    )
    expect(strokeInfo('paint', null, whole).info).toMatch(
      /^The brush paints over what is there.*\n.*double-click on a stroke lays nothing: it opens the effects/,
    )
    expect(strokeInfo('paint', null, { hasBrush: false, trimmable: true }).info).toMatch(
      /^No brush is picked.*puts the playhead there/,
    )
    expect(strokeInfo('erase', null, whole).info).toMatch(/^A click removes the stroke\. A drag cuts a gap/)
    expect(strokeInfo('automate', 'level', whole).info).toMatch(/^A click adds a level point.*\nAlt-click on a point removes it/)
    expect(strokeInfo('automate', 'point', whole)).toEqual({
      info: LEVEL_POINT_INFO.text,
      infoTitle: LEVEL_POINT_INFO.title,
    })
    // Every one of them is about a click, a drag and Alt, and names no stroke.
    for (const { tool } of PAINT_TOOLS) {
      const { info } = strokeInfo(tool, null, whole)
      expect(info, tool).toMatch(/click/)
      expect(info, tool).toMatch(/drag/i)
      expect(info, tool).toMatch(/Alt/)
    }
  })

  it('writes that entry on the stroke as it is drawn, with what its marks mean', () => {
    const plain = stroke()
    const marked = stroke({ muted: true, reversed: true, rows: 4, durationSec: 12 })
    expect(strokeNotes(plain)).toBe('')
    expect(strokeNotes(marked, { crossfade: true, bpm: 90 })).toBe(
      'Muted: it stays on the field and is left out of playback. It plays backwards. It is longer than its sound, so it repeats it. It crossfades with a stroke it overlaps. 90 bpm is the tempo found in its sound. +6 dB is how loud it plays against its sample, from its size and its level.',
    )
    laidOut(() => {
      const { props, view } = field({ regions: [plain, marked], selectedId: plain.id })
      const entries = () =>
        screen.getAllByTestId('timeline-clip').map((clip) => resolveInfo(clip, document.body))
      expect(undescribedControls(view.container)).toEqual([])
      const select = strokeInfo('select', null, { hasBrush: true, trimmable: true }).info
      expect(entries()).toEqual([
        { title: 'Stroke', text: select },
        { title: 'Stroke', text: `${select}\n${strokeNotes(marked)}` },
      ])
      // Its name and its wave are the stroke too.
      expect(resolveInfo(screen.getAllByTestId('timeline-clip')[0].querySelector('svg'), document.body)).toEqual(
        entries()[0],
      )
      // The handles over a selected stroke carry what the stroke says for the part under the pointer.
      expect(infoOf('fade-handle-in')).toEqual(HANDLE_INFO['fade-in'])

      view.rerender(<Timeline {...props} tool="erase" />)
      expect(entries()[0]).toEqual({
        title: 'Stroke',
        text: strokeInfo('erase', null, { hasBrush: true, trimmable: true }).info,
      })
      expect(infoOf('timeline-surface')?.title).toBe('Erase')
    })
  })

  it('has a stroke say what the part of it under the pointer does, since its handles take no pointer', () => {
    // 8 s from 4 s on row 3 of a field 800 px wide: 200 by 40 px at 100, 60.
    const clip = stroke()
    const measure = vi
      .spyOn(HTMLElement.prototype, 'getBoundingClientRect')
      .mockImplementation(function (this: HTMLElement) {
        const box =
          this.dataset.testid === 'timeline-surface'
            ? { left: 0, top: 0, width: 800, height: 30 * ROW_PX }
            : this.dataset.testid === 'timeline-clip'
              ? { left: 100, top: 60, width: 200, height: 40 }
              : { left: 0, top: 0, width: 0, height: 0 }
        return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
      })
    try {
      laidOut(() => {
        const { props, view } = field({ regions: [clip] })
        const drawn = () => screen.getByTestId('timeline-clip')
        const entry = () => resolveInfo(drawn(), document.body)
        const over = (clientX: number, clientY: number) =>
          fireEvent.pointerMove(drawn(), { clientX, clientY, pointerId: 1 })
        const whole = { hasBrush: true, trimmable: true }

        over(200, 85)
        expect(entry()).toEqual({ title: 'Stroke', text: strokeInfo('select', 'move', whole).info })
        over(121, 62)
        expect(entry()).toEqual(HANDLE_INFO['fade-in'])
        over(279, 62)
        expect(entry()).toEqual(HANDLE_INFO['fade-out'])
        over(103, 90)
        expect(entry()).toEqual(HANDLE_INFO['trim-start'])
        over(297, 90)
        expect(entry()).toEqual(HANDLE_INFO['trim-end'])
        // The grip stands in the middle of a stroke that shows no name, on its level line.
        const { level } = clipHandles(clipShape(clip, clip, 200, 40, 1 / 25))
        if (!level?.grip) throw new Error('a stroke this long has a level grip')
        over(100 + level.x, 60 + level.y)
        expect(entry()).toEqual(HANDLE_INFO.gain)

        // With the automate tool the stroke is where a click adds a point.
        view.rerender(<Timeline {...props} tool="automate" />)
        over(200, 85)
        expect(entry()).toEqual({ title: 'Stroke', text: strokeInfo('automate', 'level', whole).info })
        view.rerender(
          <Timeline {...props} tool="automate" regions={[{ ...clip, automation: [[0.5, 0.5]] }]} />,
        )
        over(200, 80)
        expect(entry()).toEqual(LEVEL_POINT_INFO)
      })
    } finally {
      measure.mockRestore()
    }
  })

  it('has the field and a stroke under a ghost speak for the ghost while the pointer is over it', () => {
    // A ghost over the same place as the stroke: 8 s from 4 s on rows 3 and 4, 100 to 300 px across.
    const clip = stroke()
    const proposal: Proposal = {
      id: 'ghost-1',
      stroke: stroke({ id: 'ghost-1', name: 'swell' }),
      note: 'a swell into the second half.',
      by: 'Claude Code',
      at: 0,
    }
    expect(proposalInfo('paint', proposal)).toEqual({
      title: 'Proposed stroke',
      text: 'swell, proposed: a ghost that does not sound and is not saved until you keep it.\nClaude Code: a swell into the second half. Click or drag over it to keep it.',
    })
    for (const { tool } of PAINT_TOOLS) {
      expect(proposalInfo(tool, proposal).text.split('\n')[1], tool).toBe(proposalHint(proposal, tool))
      expect(proposalInfo(tool, { ...proposal, note: 'x'.repeat(140) }).text.length, tool).toBeLessThanOrEqual(310)
    }

    const measure = vi
      .spyOn(HTMLElement.prototype, 'getBoundingClientRect')
      .mockImplementation(function (this: HTMLElement) {
        const box =
          this.dataset.testid === 'timeline-surface'
            ? { left: 0, top: 0, width: 800, height: 30 * ROW_PX }
            : { left: 0, top: 0, width: 0, height: 0 }
        return { ...box, right: box.left + box.width, bottom: box.top + box.height } as DOMRect
      })
    try {
      laidOut(() => {
        const onProposalHover = vi.fn()
        const { view } = field({ regions: [clip], proposals: [proposal], tool: 'erase', onProposalHover })
        expect(undescribedControls(view.container)).toEqual([])
        const whole = { hasBrush: true, trimmable: true }
        const stood = { title: 'Stroke', text: strokeInfo('erase', null, whole).info }
        expect(infoOf('timeline-clip')).toEqual(stood)
        expect(infoOf('timeline-surface')).toEqual(fieldInfo('erase', { hasBrush: true, depth: 1 }))

        // The ghost draws over the stroke and takes no pointer: the pointer is on the stroke, and on the ghost.
        // A row is as high as the pane makes it, so the place is counted in rows.
        const rowPx = Number(screen.getByTestId('timeline-surface').dataset.rowPx)
        fireEvent.pointerMove(screen.getByTestId('timeline-clip'), { clientX: 200, clientY: 3.5 * rowPx, pointerId: 1 })
        expect(onProposalHover).toHaveBeenLastCalledWith(proposal)
        expect(infoOf('timeline-clip')).toEqual(proposalInfo('erase', proposal))
        expect(infoOf('timeline-surface')).toEqual(proposalInfo('erase', proposal))

        // Off the ghost, each says what it is again.
        fireEvent.pointerMove(screen.getByTestId('timeline-surface'), { clientX: 600, clientY: 10 * rowPx, pointerId: 1 })
        expect(onProposalHover).toHaveBeenLastCalledWith(null)
        expect(infoOf('timeline-clip')).toEqual(stood)
        expect(infoOf('timeline-surface')).toEqual(fieldInfo('erase', { hasBrush: true, depth: 1 }))
      })
    } finally {
      measure.mockRestore()
    }
  })

  // A ghost that starts past the end of a piece made shorter waits, as a sketch there does: Keep all does not
  // lay it. The field drew it all the same, where it was proposed, out past the end of the loop.
  it('does not draw a ghost that starts past the end of the piece, and has it again once the piece is as long', () => {
    const ghost = (id: string, startSec: number): Proposal => ({
      id,
      stroke: stroke({ id, name: id, startSec, durationSec: 4 }),
      by: 'Claude Code',
      at: 0,
    })
    const before = ghost('before-the-end', LOOP_LENGTH_SEC - 2)
    const past = ghost('past-the-end', LOOP_LENGTH_SEC + 2)
    const drawn = () => screen.queryAllByTestId('proposed-stroke').map((node) => node.dataset.proposal)
    laidOut(() => {
      // One that starts on the field and runs over its end is on it whole.
      const { props, view } = field({ proposals: [before, past] })
      expect(drawn()).toEqual([before.id])
      // Alone, it leaves the field as empty as it looks.
      view.rerender(<Timeline {...props} proposals={[past]} />)
      expect(drawn()).toEqual([])
      expect(screen.queryByTestId('timeline-empty')).not.toBeNull()
      view.rerender(<Timeline {...props} proposals={[ghost('at-the-end', LOOP_LENGTH_SEC)]} />)
      expect(drawn()).toEqual([])
      view.rerender(<Timeline {...props} proposals={[before]} />)
      expect(drawn()).toEqual([before.id])
    })
  })
})

describe('PaintToolbar Repeats', () => {
  it('sits with the piece\'s length, before Depth and Age, and hands over the choice picked', () => {
    const onChange = vi.fn()
    toolbar({ realign: { value: '10m', onChange, loopEnabled: true, playhead: createPlayheadStore(18.6), meetsEverySec: 600, lanes: [] } })
    const select = screen.getByTestId('realign')
    expect(select.dataset.realign).toBe('10m')
    expect(select.textContent).toBe('10 minutes')
    expect(screen.getByTestId('realign-meets').textContent).toBe('meets in9:41')
    fireEvent.click(select)
    fireEvent.click(screen.getByTestId('realign-never'))
    expect(onChange).toHaveBeenCalledWith('never')
    // How long the piece is and when it comes round stand together, before its sound.
    const order = (testId: string) => screen.getByTestId(testId).compareDocumentPosition(select)
    expect(order('piece-toggle') & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(order('age-field') & Node.DOCUMENT_POSITION_PRECEDING).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says in the info view what the choice does, as it stands', () => {
    toolbar({
      realign: {
        value: '10m',
        onChange: vi.fn(),
        loopEnabled: true,
        playhead: createPlayheadStore(18.6), meetsEverySec: 600,
        lanes: [{ name: 'Glass', lengthSec: 38 }],
      },
    })
    const choice = findInfo(screen.getByTestId('realign'), document.body)
    expect(choice?.entry.title).toBe('Repeats')
    expect(choice?.entry.text).toContain('Set to 10 minutes')
    expect(choice?.entry.text).toContain('Stop starts the sounds together again')
    const meets = findInfo(screen.getByTestId('realign-meets'), document.body)
    expect(meets?.entry.title).toBe('Meets in')
    expect(meets?.entry.text).toContain('Glass 38 s')
  })

  it('says it is locked while the loop is off', () => {
    toolbar({ realign: { value: 'off', onChange: vi.fn(), loopEnabled: false, playhead: createPlayheadStore(), meetsEverySec: 0, lanes: [] } })
    expect(findInfo(screen.getByTestId('realign'), document.body)?.entry.text).toContain('Locked while the loop is off')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is left out where nothing sets it', () => {
    toolbar()
    expect(screen.queryByTestId('realign')).toBeNull()
  })
})

// A small screen keeps Vary in the bar, folded under Piece: a finger has no right-click on the list. A wide one has
// it under Randomize, in the menu of a stroke or a sample and at the head of a sound's chain (randomize.test.tsx).
describe('the Vary fields', () => {
  const amounts = { chords: 10, speed: 0, pattern: 15, touch: 25 }
  const field = (kind: string) => screen.getByTestId(`vary-${kind}`) as HTMLInputElement
  /** The bar of a small screen with Piece folded out, where the fields are. */
  function folded(overrides: Partial<ComponentProps<typeof PaintToolbar>> = {}) {
    const props = toolbar({ compact: true, tool: 'paint', ...overrides })
    fireEvent.click(screen.getByTestId('piece-toggle'))
    return props
  }

  it('show how far a new stroke is from its sound, kind by kind, and send the one that changed, kept within 0 to 100', () => {
    const onChange = vi.fn()
    folded({ vary: { amounts, onChange } })
    expect(['chords', 'speed', 'pattern', 'touch'].map((kind) => field(kind).value)).toEqual(['10', '0', '15', '25'])
    fireEvent.change(field('touch'), { target: { value: '60' } })
    expect(onChange).toHaveBeenLastCalledWith({ touch: 60 })
    fireEvent.change(field('chords'), { target: { value: '140' } })
    expect(onChange).toHaveBeenLastCalledWith({ chords: 100 })
    // An amount is a step of five.
    fireEvent.change(field('speed'), { target: { value: '12' } })
    expect(onChange).toHaveBeenLastCalledWith({ speed: 10 })
    fireEvent.change(field('pattern'), { target: { value: '' } })
    expect(onChange).toHaveBeenCalledTimes(3)
  })

  it('leave a figure as it is typed: 25 is a 2 first, and the field shows the amount kept when it is left', () => {
    let setFromElsewhere: (next: typeof amounts) => void = () => {}
    function Held() {
      const [held, setHeld] = useState(amounts)
      setFromElsewhere = setHeld
      return <PaintToolbar {...BARE} compact tool="paint" vary={{ amounts: held, onChange: (changed) => setHeld((now) => ({ ...now, ...changed })) }} />
    }
    render(<Held />)
    fireEvent.click(screen.getByTestId('piece-toggle'))
    // The 2 is not rewritten to the step it is nearest (0), so the 5 comes after it.
    fireEvent.change(field('touch'), { target: { value: '2' } })
    expect(field('touch').value).toBe('2')
    fireEvent.change(field('touch'), { target: { value: '25' } })
    expect(field('touch').value).toBe('25')
    fireEvent.blur(field('touch'))
    expect(field('touch').value).toBe('25')
    // A figure between two steps stays while it is typed and is the step once the field is left.
    fireEvent.change(field('speed'), { target: { value: '12' } })
    expect(field('speed').value).toBe('12')
    fireEvent.blur(field('speed'))
    expect(field('speed').value).toBe('10')
    // One out of range is the limit at once.
    fireEvent.change(field('chords'), { target: { value: '140' } })
    expect(field('chords').value).toBe('100')
    // An amount set from elsewhere while a figure stands typed is shown, not the figure.
    fireEvent.change(field('pattern'), { target: { value: '12' } })
    act(() => setFromElsewhere({ ...amounts, pattern: 50 }))
    expect(field('pattern').value).toBe('50')
  })

  it('are one group under one name, in the order chords, speed, pattern, touch', () => {
    folded({ vary: { amounts, onChange: vi.fn() } })
    const group = screen.getByTestId('vary-field')
    expect(group.getAttribute('role')).toBe('group')
    expect([...group.querySelectorAll('input')].map((input) => input.dataset.testid)).toEqual([
      'vary-chords',
      'vary-speed',
      'vary-pattern',
      'vary-touch',
    ])
    expect(group.textContent).toBe('VaryChords%Speed%Pattern%Touch%')
  })

  it('are cells of the bar: each a cell high, and onto the next row one by one where the bar is narrower than the four', () => {
    folded({ vary: { amounts, onChange: vi.fn() } })
    const group = screen.getByTestId('vary-field')
    // Held whole, Touch would lie past the edge of a phone 320 wide.
    expect(group.className).toBe('al-vary')
    const css = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/tools.css'), 'utf8')
    expect(css).toMatch(/\.al-vary \{[^}]*flex-wrap: wrap/)
    expect([...group.children].slice(1).map((one) => one.className)).toEqual(['al-named', 'al-named', 'al-named', 'al-named'])
  })

  it('say what each does in the info view, and that at 0 in all every stroke is the sound as listed', () => {
    folded({ vary: { amounts, onChange: vi.fn() } })
    expect(infoOf('vary-label')?.title).toBe('Vary')
    expect(infoOf('vary-label')?.text).toContain('plays the sound once more, that much differently')
    expect(infoOf('vary-label')?.text).toContain('With all four at 0 every stroke plays its sound exactly as it is listed.')
    expect(infoOf('vary-label')?.text).toContain('Strokes already on the field stay as they are')
    expect(infoOf('vary-chords')?.title).toBe('Vary: Chords')
    expect(infoOf('vary-chords')?.text).toContain('another chord of the key')
    expect(infoOf('vary-speed')?.text).toContain('from half to twice as fast')
    expect(infoOf('vary-pattern')?.text).toContain('rests, spread evenly through the phrase')
    expect(infoOf('vary-touch')?.text).toContain('each note a little harder or softer, early or late, a few cents off')
    for (const kind of ['chords', 'speed', 'pattern', 'touch']) {
      expect(infoOf(`vary-${kind}`)?.text).toMatch(/^In percent\. /)
      expect(infoOf(`vary-${kind}`)?.text).toContain('With all four at 0 every stroke plays its sound exactly as it is listed.')
    }
  })

  it('say no more of a field than the info view holds: what is true of all four alike is said at their name', () => {
    folded({ vary: { amounts, onChange: vi.fn() } })
    // The view is 240 px high and about forty letters wide. Chords, the longest, ran a line past it (254 px), and Speed and Pattern ended on its last line.
    expect(infoOf('vary-label')?.text).toContain('Sounds made here, files and recordings play as they are.')
    for (const kind of ['chords', 'speed', 'pattern', 'touch']) {
      const text = infoOf(`vary-${kind}`)?.text ?? ''
      expect(text).not.toContain('files and recordings')
      // 719 letters filled the view to its last line; a line less than that leaves room for a face that runs wider.
      expect(text.length).toBeLessThanOrEqual(680)
    }
  })

  it('are not there where the page has none', () => {
    folded()
    // Piece is folded out, with the piece's own settings, and no Vary among them.
    expect(screen.getByTestId('depth-field')).toBeTruthy()
    expect(screen.queryByTestId('vary-field')).toBeNull()
  })

  it('are not in the one row of a wide screen, whatever is in hand: the row says where they are', () => {
    const vary = { amounts, onChange: vi.fn(), onAgain: vi.fn(), selectedVaries: true }
    toolbar({ tool: 'paint', vary })
    expect(screen.queryByTestId('vary-field')).toBeNull()
    expect(screen.queryByTestId('vary-again')).toBeNull()
    expect(infoOf('paint-toolbar')?.text).toContain('How far each stroke it lays varies from its sound is under Randomize: a right-click on the sample in the list')
    cleanup()
    toolbar({ tool: 'select', selected: stroke(), vary })
    expect(screen.queryByTestId('vary-field')).toBeNull()
    expect(screen.queryByTestId('vary-stroke')).toBeNull()
    expect(screen.queryByTestId('stroke-chance')).toBeNull()
    expect(infoOf('paint-toolbar')?.text).toContain('How often it sounds, and Vary again, are under Randomize: a right-click on the stroke')
    cleanup()
    toolbar({ tool: 'select', vary })
    expect(screen.queryByTestId('vary-field')).toBeNull()
  })

  it('fold out under Piece in a narrow shell, where the tools keep their one row', () => {
    toolbar({ compact: true, tool: 'paint', vary: { amounts, onChange: vi.fn() } })
    expect(screen.queryByTestId('vary-field')).toBeNull()
    expect(infoOf('piece-toggle')?.text).toContain('Vary, how far each new stroke is from its sound in its chords, speed, pattern and touch, is there too.')
    fireEvent.click(screen.getByTestId('piece-toggle'))
    expect(screen.getByTestId('vary-field')).toBeTruthy()
    expect(field('touch').value).toBe('25')
  })
})

describe('the wave a stroke shows', () => {
  const peaks = (level: number) => ({ min: new Float32Array([-level]), max: new Float32Array([level]) }) as NonNullable<SampleInfo['peaks']>
  const read = (wave: SampleInfo['peaks']): SampleInfo => ({ peaks: wave, analysis: null, durationSec: 8 })
  const listed = peaks(0.5)
  const varied = peaks(0.25)

  it('is its variant\u2019s once that is read, for a stroke and for a ghost that waits alike', () => {
    const info = new Map([[7, read(listed)], [1_000_000_000_000_123, read(varied)]])
    expect(strokePeaks(info, { sampleId: 7 })).toBe(listed)
    expect(strokePeaks(info, { sampleId: 7, variant: 1_000_000_000_000_123 })).toBe(varied)
  })

  it('is its sound\u2019s until then, and none while neither is read', () => {
    expect(strokePeaks(new Map([[7, read(listed)]]), { sampleId: 7, variant: 1_000_000_000_000_123 })).toBe(listed)
    expect(strokePeaks(new Map([[7, read(listed)], [1_000_000_000_000_123, read(null)]]), { sampleId: 7, variant: 1_000_000_000_000_123 })).toBe(listed)
    expect(strokePeaks(new Map(), { sampleId: 7, variant: 1_000_000_000_000_123 })).toBeNull()
  })
})

describe('Vary again', () => {
  const amounts = { chords: 40, speed: 25, pattern: 50, touch: 50 }

  // On a small screen, which keeps Vary in the bar. A wide one has Again under Randomize (randomize.test.tsx).
  it('stands at the end of Vary for the strokes just laid, and on the selected stroke\'s row for that stroke', () => {
    const onAgain = vi.fn()
    toolbar({ compact: true, tool: 'paint', vary: { amounts, onChange: vi.fn(), onAgain } })
    fireEvent.click(screen.getByTestId('piece-toggle'))
    const group = screen.getByTestId('vary-field')
    expect(group.textContent).toBe('VaryChords%Speed%Pattern%Touch%Vary again')
    expect(group.lastElementChild).toBe(screen.getByTestId('vary-again'))
    expect(screen.queryByTestId('vary-stroke')).toBeNull()
    fireEvent.click(screen.getByTestId('vary-again'))
    expect(onAgain).toHaveBeenCalledTimes(1)
    cleanup()
    toolbar({ compact: true, selected: stroke(), vary: { amounts, onChange: vi.fn(), onAgain, selectedVaries: true } })
    const cell = screen.getByTestId('vary-stroke') as HTMLButtonElement
    expect(cell.disabled).toBe(false)
    // Beside Reverse, which also changes how the sound is played.
    expect(cell.previousElementSibling).toBe(screen.getByTestId('reverse-stroke'))
    fireEvent.click(cell)
    expect(onAgain).toHaveBeenCalledTimes(2)
  })

  it('is held on a stroke whose sound does not vary, and says why', () => {
    const onAgain = vi.fn()
    toolbar({ compact: true, selected: stroke(), vary: { amounts, onChange: vi.fn(), onAgain, selectedVaries: false } })
    const cell = screen.getByTestId('vary-stroke') as HTMLButtonElement
    expect(cell.disabled).toBe(true)
    expect(cell.title).toContain('only factory sounds vary')
    expect(infoOf('vary-stroke')?.text).toContain('only factory sounds vary')
    fireEvent.click(cell)
    expect(onAgain).not.toHaveBeenCalled()
  })

  it('is left out where nothing varies a stroke again', () => {
    toolbar({ compact: true, selected: stroke(), vary: { amounts, onChange: vi.fn() } })
    expect(screen.queryByTestId('vary-stroke')).toBeNull()
    cleanup()
    toolbar({ compact: true, tool: 'paint', vary: { amounts, onChange: vi.fn() } })
    fireEvent.click(screen.getByTestId('piece-toggle'))
    expect(screen.getByTestId('vary-field')).toBeTruthy()
    expect(screen.queryByTestId('vary-again')).toBeNull()
  })

  it('says what it does and names its key in the info view, within what the view holds', () => {
    toolbar({ compact: true, tool: 'paint', vary: { amounts, onChange: vi.fn(), onAgain: vi.fn() } })
    fireEvent.click(screen.getByTestId('piece-toggle'))
    expect(infoOf('vary-again')?.title).toBe('Vary again')
    expect(infoOf('vary-again')?.text).toContain('the strokes just laid')
    expect(infoOf('vary-again')?.text).toContain('one undo step')
    expect(infoOf('vary-again')?.text).toContain('V')
    expect((screen.getByTestId('vary-again') as HTMLButtonElement).title).toContain('(V)')
    expect((infoOf('vary-again')?.text ?? '').length).toBeLessThanOrEqual(400)
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()
    toolbar({ compact: true, selected: stroke(), vary: { amounts, onChange: vi.fn(), onAgain: vi.fn(), selectedVaries: true } })
    expect(infoOf('vary-stroke')?.text).toContain('the selected stroke another variant of its sound')
    expect((infoOf('vary-stroke')?.text ?? '').length).toBeLessThanOrEqual(400)
    expect(undescribedControls(document.body)).toEqual([])
  })
})

describe('Chords', () => {
  // A factory sound, so the chords are said by name as the page says them.
  const [drone] = FACTORY_SAMPLES
  /** The line the page hands the cell for a stroke of that sound with these chords, in a piece left in its own key. */
  const line = (steps: number[], every: number) => chordsLine({ sampleId: drone.id, chords: { steps, every } }, 0)
  /** What the cell says it opens, last in its info text whatever the stroke plays. */
  const OPENS = "Opens the stroke's menu, where its chords are set: the same menu a right-click on the stroke, or a finger held on it, opens."

  it('stands on the selected stroke\'s row after Reverse, before Clean, and hands over the cell that was pressed', () => {
    const onChordsSelected = vi.fn()
    toolbar({ selected: stroke(), onChordsSelected, onCleanSelected: vi.fn() })
    const cell = screen.getByTestId('stroke-chords') as HTMLButtonElement
    expect(cell.textContent).toBe('Chords')
    expect(cell.disabled).toBe(false)
    expect(cell.getAttribute('aria-haspopup')).toBe('menu')
    expect(screen.getByTestId('selection-actions').contains(cell)).toBe(true)
    expect(cell.previousElementSibling).toBe(screen.getByTestId('reverse-stroke'))
    expect(cell.nextElementSibling).toBe(screen.getByTestId('clean-stroke'))
    // The menu opens under the cell: the page is told which element that is.
    fireEvent.click(cell)
    expect(onChordsSelected).toHaveBeenCalledExactlyOnceWith(cell)
    cleanup()
    const amounts = { chords: 40, speed: 25, pattern: 50, touch: 50 }
    // Again is the menu's on a wide screen, so the cell stays beside Reverse; a small one has Again between them.
    toolbar({ selected: stroke(), onChordsSelected, vary: { amounts, onChange: vi.fn(), onAgain: vi.fn(), selectedVaries: true } })
    expect(screen.getByTestId('stroke-chords').previousElementSibling).toBe(screen.getByTestId('reverse-stroke'))
    cleanup()
    toolbar({ compact: true, selected: stroke(), onChordsSelected, vary: { amounts, onChange: vi.fn(), onAgain: vi.fn(), selectedVaries: true } })
    expect(screen.getByTestId('stroke-chords').previousElementSibling).toBe(screen.getByTestId('vary-stroke'))
  })

  it('is on the stroke\'s own row on a small screen', () => {
    const onChordsSelected = vi.fn()
    toolbar({ compact: true, selected: stroke(), onChordsSelected })
    const cell = screen.getByTestId('stroke-chords')
    expect(screen.getByTestId('stroke-bar').contains(cell)).toBe(true)
    fireEvent.click(cell)
    expect(onChordsSelected).toHaveBeenCalledExactlyOnceWith(cell)
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is left out where nothing opens the stroke\'s menu, and where no stroke is in hand', () => {
    toolbar({ selected: stroke(), selectedChords: line([0, 3], 4) })
    expect(screen.queryByTestId('stroke-chords')).toBeNull()
    cleanup()
    toolbar({ onChordsSelected: vi.fn() })
    expect(screen.queryByTestId('stroke-chords')).toBeNull()
    cleanup()
    // With the Paint tool the brush is in hand, and the row is the brush's.
    toolbar({ tool: 'paint', selected: stroke(), onChordsSelected: vi.fn() })
    expect(screen.queryByTestId('stroke-chords')).toBeNull()
  })

  it('is unlit on a stroke that stays on one chord, and says what chords would do', () => {
    for (const none of [{}, { selectedChords: null }]) {
      toolbar({ selected: stroke(), onChordsSelected: vi.fn(), ...none })
      const cell = screen.getByTestId('stroke-chords')
      expect(cell.className).not.toContain('al-cell--on')
      expect(cell.title).toBe('Set the chords the selected stroke plays')
      expect(infoOf('stroke-chords')).toEqual({
        title: 'Chords',
        text: `The selected stroke stays on one chord. It can take several in turn, a new one every few passes of the loop, or be held on another chord of the key.\n${OPENS}`,
      })
      expect(undescribedControls(document.body)).toEqual([])
      cleanup()
    }
  })

  it('is lit on a stroke that takes chords in turn, and says which and how long each lasts', () => {
    const chords = line([0, 3, 2, -1], 4)
    // Four chords by name, as the page says them.
    expect(chords).toMatch(/^\S+, \S+, \S+, \S+, changing every 4 passes$/)
    toolbar({ selected: stroke(), onChordsSelected: vi.fn(), selectedChords: chords })
    const cell = screen.getByTestId('stroke-chords')
    expect(cell.className).toContain('al-cell--on')
    expect(cell.textContent).toBe('Chords')
    expect(cell.title).toBe(`The selected stroke's chords: ${chords}`)
    expect(infoOf('stroke-chords')).toEqual({ title: 'Chords', text: `The selected stroke's chords: ${chords}.\n${OPENS}` })
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('is lit on a stroke held on another chord, and says which in a sentence that reads', () => {
    const chords = line([3], 1)
    expect(chords).toMatch(/^held on \S+$/)
    toolbar({ selected: stroke(), onChordsSelected: vi.fn(), selectedChords: chords })
    expect(screen.getByTestId('stroke-chords').className).toContain('al-cell--on')
    expect(screen.getByTestId('stroke-chords').title).toBe(`The selected stroke's chords: ${chords}`)
    expect(infoOf('stroke-chords')?.text).toBe(`The selected stroke's chords: ${chords}.\n${OPENS}`)
    // "Plays held on" is no sentence.
    expect(infoOf('stroke-chords')?.text).not.toContain('plays held on')
  })

  it('says no more than the info view holds of a stroke with as many chords as it may have', () => {
    const chords = line([0, 3, 2, -1, 0, 3, 2, -1], 64)
    toolbar({ selected: stroke(), onChordsSelected: vi.fn(), selectedChords: chords })
    expect(infoOf('stroke-chords')?.text).toContain(chords)
    expect((infoOf('stroke-chords')?.text ?? '').length).toBeLessThanOrEqual(400)
    expect(undescribedControls(document.body)).toEqual([])
  })
})
