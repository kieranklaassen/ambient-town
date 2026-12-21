// What the sheet of the shell, the top bar and the status bar promises the rest of the page, and jsdom cannot
// lay out: what a cell may take at most, and what has the same room whatever it says, so nothing beside it moves.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

import { TOOL_RANKS } from '@/pages/live/tool-ranks'
import { LIT_RANKS, TOP_BAR_RANKS } from '@/pages/live/top-bar-ranks'

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../pro/look/top.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '')
/** Every rule of the sheet, those in an `@media` too: its selectors and what it sets. */
const rules = [...css.matchAll(/([^{}]+)\{([^{}]*)\}/g)].map(([, selector, body]) => ({ selector: selector.trim(), body }))

/** What the rules whose selector ends on this set the property to. */
const sets = (end: string, property: string) =>
  rules
    .filter(({ selector }) => selector.split(/,\s*\n/).some((each) => each.endsWith(end)))
    .flatMap(({ body }) => [...body.matchAll(new RegExp(`(?:^|[;\\s])${property}:\\s*([^;]+);`, 'g'))].map(([, value]) => value))

describe('the sheet of the top bar and the status bar', () => {
  it('holds a session’s name to a cell in both forms of the bar', () => {
    expect(sets('.al-session__name', 'max-inline-size')).toEqual(['168px', '160px'])
  })

  it('takes the dot of Perform out of the row, and gives the load the room of its longest figure', () => {
    expect(sets('.al-statusbar__perform > .al-perform-dot', 'position')).toEqual(['absolute'])
    expect(sets('.al-load__figure', 'min-inline-size')).toEqual(['24px'])
  })

  it('draws the load and the mapping modes behind More as in the status bar', () => {
    // The scale and its figure are drawn by no rule that asks which bar they stand in.
    for (const part of ['.al-load__scale', '.al-load__line']) {
      expect(rules.filter(({ selector }) => selector.endsWith(part)).map(({ selector }) => selector)).toEqual([`.workstation-shell.sg-grid ${part}`])
    }
    // As high as its cells: as high as the bar it would stand out of the line of what is behind More with it.
    expect(sets('.al-topbar.al-fold .al-topbar__maps', 'block-size')).toEqual(['auto'])
  })

  it('drops the name of the agent’s line where it would lie under Stop and Undo', () => {
    // The dot, the name and what parts them take 59 px, and Undo with the cross beside it 69.
    expect(sets('.al-statusbar > .al-agent-line', 'container')).toEqual(['al-agent-line / inline-size'])
    expect(css).toMatch(/@container al-agent-line \(max-width: 169px\) \{\s*\.workstation-shell\.sg-grid \.al-agent-line__who \{\s*display: none;/)
  })

  it('makes what comes before Play as wide as the browser, less what stands round it, and only out of room that is left', () => {
    // 8 px before it and 16 after it: Play then begins 8 px past the browser, where the tools do.
    expect(sets('.al-topbar__lead[data-beside]', 'max-inline-size')).toEqual(['calc(var(--al-browser-cols) * 20px - 16px)'])
    // It grows from nothing and gives way to its cells: never a reason to put one behind More.
    expect(sets('.al-topbar__lead[data-beside]', 'flex')).toEqual(['999 1 0'])
    expect(sets('.al-topbar__lead[data-beside]', 'min-inline-size')).toEqual(['min-content'])
    // No higher than its cells: as high as the bar it would push the row down by the bar's own padding.
    expect(sets('.al-topbar__lead[data-beside]', 'block-size')).toEqual(['auto'])
    // It keeps the pixel that is let go as More opens, and the room between the two ends has none then: Play stands still.
    expect(sets('.al-topbar__lead[data-beside]', 'padding-inline-end')).toEqual(['1px', '0'])
    expect(sets('.al-topbar__lead[data-beside] ~ .al-topbar__room', 'min-inline-size')).toEqual(['0'])
  })

  it('has one filled thing in the transport while it plays, and Loop is not it', () => {
    expect(sets("[data-testid='transport-play-pause'][data-on]", 'background')).toEqual(['var(--al-accent-fill)'])
    // The soft ground of a switch that is on, on the bar's own ground and not on the group's, where its word would not read.
    expect(sets("[data-testid='transport-loop'][data-on]", 'background')).toEqual(['linear-gradient(var(--pro-accent-soft), var(--pro-accent-soft)) var(--pro-panel)'])
  })

  it('marks More for each thing that is on behind it, Keep with something held among them', () => {
    const dot = rules.filter(({ selector }) => selector.includes('> .al-more::after'))
    expect(dot).toHaveLength(1)
    const bar = '.workstation-shell.sg-grid .al-topbar.al-fold'
    expect(dot[0].selector.split(/,\s*\n/).map((each) => each.trim())).toEqual([
      ...Object.values(LIT_RANKS).map((rank) => `${bar}[data-away~='${rank}'][data-lit~='${rank}'] > .al-more::after`),
      `${bar}[data-away~='${TOP_BAR_RANKS.keep}']:has(.al-transport__keep[data-held='true']) > .al-more::after`,
    ])
    expect(dot[0].body).toContain('var(--pro-accent)')
  })

  it('means by the rank of each rule what the bar means by it', () => {
    // The sheet can only write ranks as figures: each rule that asks for one, by what it is about.
    const about: Record<string, number[]> = {
      '.al-topbar__lead': [TOP_BAR_RANKS.session, TOP_BAR_RANKS.session],
      '.al-says-itself > .lm-bar-group__name': [TOP_BAR_RANKS.markers, TOP_BAR_RANKS.link, TOP_BAR_RANKS.tuning],
      '.al-fold [words]': [TOP_BAR_RANKS.words],
      '.al-topbar__name': [TOP_BAR_RANKS.name],
      // The dot on More while something is held that Keep could keep: the button knows it, and not the page.
      '.al-transport__keep': [TOP_BAR_RANKS.keep],
      '.al-transport__source': [TOP_BAR_RANKS.keepSource],
      '.al-key-control__last': [TOP_BAR_RANKS.tuning],
      '.al-more': [TOP_BAR_RANKS.longListen, TOP_BAR_RANKS.link],
    }
    const found: Record<string, number[]> = {}
    for (const each of rules.flatMap(({ selector }) => selector.split(/,\s*\n/))) {
      const rank = /\[data-away~='(\d+)'\]/.exec(each)?.[1]
      if (rank === undefined) continue
      const own = /\[data-(?:rank|lit)~?='(\d+)'\]/.exec(each)?.[1]
      if (own !== undefined) expect(own, each).toBe(rank)
      const subject = Object.keys(about).find((name) => each.includes(name)) ?? '.al-fold [words]'
      ;(found[subject] ??= []).push(Number(rank))
    }
    expect(found).toEqual(about)
  })
})

describe('the sheet of a bar of one row', () => {
  it('has a rule for every rank a bar gives, shut and open, or its cell would be told to go and stay', () => {
    const base = readFileSync(join(here, '../pro/look/base.css'), 'utf8')
    for (const rank of [...Object.values(TOP_BAR_RANKS), ...Object.values(TOOL_RANKS)]) {
      expect(base).toContain(`.al-fold:not([data-open])[data-away~='${rank}'] [data-rank='${rank}']`)
      expect(base).toContain(`.al-fold[data-open][data-away~='${rank}'] [data-rank='${rank}']`)
    }
  })
})
