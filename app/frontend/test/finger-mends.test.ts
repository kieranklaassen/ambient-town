import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../entrypoints/application.css'), 'utf8')
const bar = readFileSync(join(here, '../pro/look/bar.css'), 'utf8')
const section = css.slice(css.indexOf('/* --- Small mends after the join (round three) --- */'))

/** The declarations of the rule with this selector, in the section. */
function rule(selector: string): string {
  const at = section.indexOf(`${selector} {`)
  return at < 0 ? '' : section.slice(at, section.indexOf('}', at))
}

describe('what a finger presses, mended at the end of the stylesheet', () => {
  it("gives the Mic strip's switch a press a finger tall under a finger only, and moves nothing of the strip", () => {
    const press = '.workstation-shell.sg-grid .al-strip__head .lm-tick::after {'
    const coarse = bar.slice(bar.indexOf('@media (pointer: coarse) {'), bar.indexOf('As narrow as a phone'))
    // The bar's sheet has it once, under a finger.
    expect(bar.split(press)).toHaveLength(2)
    const at = coarse.indexOf(press)
    expect(at).toBeGreaterThan(0)
    // 8 px of the head over the switch, its own 20 and the head's 12 under it: 40 px.
    expect(coarse.slice(at, coarse.indexOf('}', at))).toContain('inset: -8px -4px -12px;')
    // The press is laid over the head: it is held to the switch, and no rule there gives the switch or its head a size.
    expect(coarse).toMatch(/\.al-strip__head \.lm-tick,[^{]*\{\s*position: relative;\s*\}/)
    expect(coarse).not.toMatch(/\.al-strip__head[^{]*\{[^}]*(?:block-size|padding|margin)/)
  })

  it("makes a row of Sing's with a fader a finger tall, and the fader's track pressed anywhere in it", () => {
    expect(rule('.al-recway__body.lm-finger .lm-block-row:has(> .lm-fader--horizontal)')).toContain(
      'min-block-size: 40px;',
    )
    // The track is 8 px, 6 within its edges: 17 over them and 17 under make the 40.
    expect(rule('.al-recway__body.lm-finger .lm-block-row > .lm-fader--horizontal .lm-fader__track::after')).toContain(
      'inset: -17px 0;',
    )
  })

  it('keeps a row with a fader a line of its own, with its name, in a bar too low for the names of the rows', () => {
    const low = section.slice(section.indexOf('@container record (max-height: 229px) {'), section.indexOf('Focus mode'))
    expect(low).toMatch(
      /\.al-recway__body\.lm-finger \.al-way__rows > \.lm-block-row:has\(> \.lm-fader--horizontal\) \{\s*display: flex;\s*flex: 1 1 100%;/,
    )
    expect(low).toMatch(
      /\.lm-block-row:has\(> \.lm-fader--horizontal\) > \.lm-block-row__name \{\s*display: block;/,
    )
  })

  it("keeps Freeze's pad whole in the lowest bar of a phone, with Latch and Keep scrolling under it", () => {
    const low = section.slice(section.indexOf('@container record (max-height: 149px) {'))
    // The action's row is 51 px of the 91 there, so a row of 40 is whole under it.
    expect(low).toMatch(/\.al-recway__body\.lm-finger \.al-way > \.al-way__acts \{\s*padding-block: 5px 6px;/)
    expect(low).toMatch(/\.al-recway__body\.lm-finger \.al-way > \.al-way__pad \{\s*min-block-size: 42px;/)
    expect(low).toMatch(
      /\.al-recway__body\.lm-finger \.al-way:has\(> \.al-way__pad\) > \.al-way__acts \{\s*position: static;/,
    )
  })

  it('leaves every part of a way in Record whole somewhere in a bar as low as a small phone has it', () => {
    const finger = '\\.workstation-shell\\.sg-grid (?:\\.al-bar-view )?\\.al-recway__body\\.lm-finger'
    const says = (rest: string) => expect(bar).toMatch(new RegExp(rest.replaceAll('FINGER', finger)))
    says('FINGER > \\.lm-block-head \\{\\s*block-size: 44px;')
    // The action and Keep are 40 px and stay at the head: on one row, as the longest of them (Stop and make it, with Let it go) then fits, there is room under them.
    says('FINGER \\.al-way__acts > \\.lm-main-action,\\s*FINGER \\.al-way__acts > \\.lm-plain-action \\{\\s*padding-inline: 6px;')
    // Under 135 px (44 of the head, 51 of their row, 40 of a part) they scroll with the rest, and under 84 the head is low.
    says('@container record \\(max-height: 134px\\) \\{\\s*FINGER \\.al-way > \\.al-way__acts \\{\\s*position: static;')
    says('@container record \\(max-height: 83px\\) \\{\\s*FINGER > \\.lm-block-head,[^{]*\\.lm-block-head__back \\{\\s*block-size: 22px;')
  })
})

describe("what a finger presses in the phone's opened menu, in the settings and in Sing", () => {
  const from = css.indexOf("/* --- Finger sizes for the phone's opened menu and Settings (round five) --- */")
  const next = css.indexOf('\n/* --- ', from + 1)
  const five = css.slice(from, next < 0 ? undefined : next)
  const menu = five.slice(five.indexOf('@media (pointer: coarse) {'), five.indexOf('Sing in a narrow panel under a finger'))
  const sing = five.slice(five.indexOf('Sing in a narrow panel under a finger'), five.indexOf('The Play block of the Keys under a finger'))
  const play = five.slice(five.indexOf('The Play block of the Keys under a finger'))

  it('sizes the menu for a finger alone', () => {
    expect(from).toBeGreaterThan(0)
    // Every rule of the menu and the Play block is inside a query for a finger: a mouse has the rows of the module.
    for (const part of [menu, play]) {
      const outer = part.slice(part.indexOf('@media')).split('\n').filter((line) => /^\S/.test(line))
      expect(outer.filter((line) => !['/*', '*/', '}'].includes(line))).toEqual(['@media (pointer: coarse) {'])
    }
  })

  it('makes the rows under the leading row of the open menu 40 px tall, and leaves the leading row as it is', () => {
    expect(menu).toMatch(
      /\.al-top\[data-menu='open'\] > \.al-topbar > :not\(\[data-lead\]\),\n[^{]*\.al-topbar__cells > \*,\n[^{]*\.al-topbar__end > \* \{\s*block-size: 40px;/,
    )
    // The cells that lead are told apart from the rest by a break of no height after them.
    expect(menu).toMatch(/\.al-top\[data-menu='open'\] > \.al-topbar::before \{\s*flex: 0 0 100%;\s*block-size: 0;/)
    expect(menu).toMatch(/\.al-cell:not\(\[data-lead\]\) \{\s*min-inline-size: 40px;/)
    // Nothing here is said of a menu that is shut, or of a part that leads.
    expect(menu).not.toMatch(/\[data-menu\](?!=)|data-menu='closed'/)
    for (const selector of menu.match(/^ {2}\.al-top[^{]*(?:plain-action|joined|figure)[^{]*\{/gm) ?? []) {
      expect(/:not\(\[data-lead\]\)|\.lm-joined|\.lm-figure > input/.test(selector)).toBe(true)
    }
  })

  it('draws a part of a group 28 px tall in such a row, and lays its press over the 40', () => {
    expect(menu).toMatch(/> :is\(\.lm-plain-action, \.lm-joined, \.lm-figure\):not\(\[data-lead\]\) \{\s*block-size: 28px;/)
    // 26 px within the part's edges, and 7 over and under them.
    expect(menu).toMatch(/\.lm-bar-group > \.lm-plain-action:not\(\[data-lead\]\)::after \{\s*position: absolute;\s*inset: -7px 0;/)
    expect(menu).toMatch(/\.lm-joined > ::after \{\s*position: absolute;\s*inset: -7px 0;/)
    // A choice cannot have such an area: it is 40 px itself, drawn 6 px inside that.
    expect(menu).toMatch(/\.lm-dropdown \{\s*block-size: 40px;[^}]*border-width: 6px 0;\s*background-clip: padding-box;/)
    // So is one that stands in a frame of its own there, as the three of the key do.
    const top = readFileSync(join(here, '../pro/look/top.css'), 'utf8')
    expect(top).toMatch(
      /@media \(pointer: coarse\) \{(?:(?!\n\}).)*\[data-menu='open'\] \.al-topbar \.lm-bar-group \.lm-dropdown \{\s*block-size: var\(--al-menu-row\);[^}]*border-width: 6px 0;/s,
    )
    expect(top).toMatch(/\[data-menu='open'\] \{\s*--al-menu-row: 40px;/)
  })

  it('makes what is pressed in a panel or the settings 40 px tall, and the settings no taller than the screen', () => {
    const panels = readFileSync(join(here, '../pro/look/panels.css'), 'utf8')
    const finger = panels.slice(panels.indexOf('@media (pointer: coarse) {'), panels.indexOf('@media (max-width: 640px) {'))
    // A cell, a segment, a stepper and a list's press all take the height a part has.
    expect(finger).toMatch(/ \.al-panel,\s+\S+ \.al-parts,\s+\S+ \.al-window__foot \{\s*--al-part: 40px;/)
    expect(panels).toMatch(/\.al-panel__action \{[^}]*block-size: var\(--al-part\);/)
    // A place of the settings and a line of a menu are rows of their own.
    expect(finger).toMatch(/ \.al-panel__line,\s+\S+ \.al-settings__place,[^{]*\{\s*min-block-size: 40px;/)
    expect(finger).toMatch(/\.al-field:not\(\.al-field--lines\) \{\s*block-size: 40px;/)
    expect(finger).toMatch(/\.al-panel__close \{\s*inline-size: 40px;\s*block-size: 40px;/)
    expect(panels).toMatch(/\.al-settings \{[^}]*max-block-size: min\(640px, calc\(100% - 16px\)\);/)
  })

  it('says what Sing listens for between Stop and Keep in a narrow panel, so that switching it on moves nothing', () => {
    expect(sing).toMatch(
      /@container record \(max-width: 299px\) \{\s*\.al-recway__body\.lm-finger \.al-sing \.al-way__acts:has\(> \[aria-pressed='true'\]\) > \.al-way__now \{\s*flex: 1 1 0;\s*order: 0;/,
    )
    // It is not shown again where a low bar hides it: the rule says nothing of whether it shows.
    expect(sing).not.toMatch(/display:/)
  })

  it('has Tap and the cells beside it as tall as their row of the opened menu', () => {
    const source = readFileSync(join(here, '../pages/live/time-controls.tsx'), 'utf8')
    const cells = source.slice(source.indexOf('export function TimeCells'), source.indexOf('const TAP_INFO'))
    // The group is a part of the bar that does not lead, so the rule of the rows makes it 40 px,
    expect(cells).toMatch(/<div className="flex shrink-0 items-stretch" role="group"[^>]*data-testid="time-cells">/)
    expect(cells).not.toContain('data-lead')
    expect(menu).toMatch(/\.al-top\[data-menu='open'\] > \.al-topbar > :not\(\[data-lead\]\),/)
    // and its cells fill it: Tap is a cell, 40 px wide at the least there.
    expect(cells).toMatch(/className="al-cell al-gap w-8"[^>]*data-testid="tempo-tap"/s)
    expect(cells).not.toMatch(/\bh-\d/)
  })

  it("lays a press of 40 px over a tick of the Play block where the names of its groups show, and moves nothing", () => {
    const tall = play.slice(0, play.indexOf('@container play'))
    // A tick is 24 px at the least: 8 over and under it make the 40.
    expect(tall).toMatch(/\.al-play \.lm-tick::after \{\s*position: absolute;\s*inset: -8px 0;/)
    expect(tall).not.toMatch(/block-size|padding|margin|gap/)
  })

  it('shares out a flat bar between the ticks of the Play block', () => {
    const flat = play.slice(play.indexOf('@container play (max-height: 170px) {'), play.indexOf('@container play (max-height: 130px) {'))
    const least = play.slice(play.indexOf('@container play (max-height: 130px) {'))
    // Between the two rows of ticks are only the lamps, which nobody presses: each row reaches 12 px over them, and 4 over what it has on its other side. 40 px each.
    expect(flat).toMatch(/\.al-play \.lm-tick::after \{\s*inset: -4px 0 -12px;/)
    expect(flat).toMatch(/\.al-play__from \.lm-tick::after \{\s*inset: -12px 0 -4px;/)
    expect(flat).not.toMatch(/margin|gap/)
    // With the lamps gone the two rows stand 4 px apart: that is at the height the lamps go.
    expect(css).toMatch(/\n@container play \(max-height: 130px\) \{(?:(?!\n\}).)*\.al-play__lamps \{\s*display: none;/s)
    expect(least).toMatch(/\.al-play \.lm-tick::after \{\s*inset: -4px 0 -2px;/)
    expect(least).toMatch(/\.al-play__from \.lm-tick::after \{\s*inset: -2px 0 -4px;/)
  })

  it('makes the tick that sorts a picker as tall as the chips beside it, and shows it on a phone without scrolling', () => {
    const over = readFileSync(join(here, '../pro/look/over.css'), 'utf8')
    const narrow = over.indexOf('@container (max-width: 479px) {')
    const finger = over.slice(over.indexOf('@media (pointer: coarse) {', narrow))
    expect(finger).toMatch(/ \.al-pick-chip,\s+\S+ \.al-tag \{\s*block-size: 30px;/)
    expect(finger).toMatch(/ \.al-pick \.al-pick-tick \{\s*block-size: 30px;/)
    // The kinds go on sideways there. The row with the tick at its end breaks, so its end is never out of sight.
    const phone = over.slice(narrow, over.indexOf('@media (pointer: coarse) {', narrow))
    expect(phone).toMatch(/ \.al-pick__rail \{\s*flex-wrap: nowrap;[^}]*overflow: auto hidden;/)
    expect(phone).not.toMatch(/\.al-pick__chips[^-{]*\{[^}]*(?:nowrap|overflow)/)
    expect(over).toMatch(/ \.al-pick__chips \{[^}]*flex-wrap: wrap;/)
  })

  it('makes what is pressed in the sheet of what plays the Keys 40 px tall, as in any panel', () => {
    const strip = readFileSync(join(here, '../pages/live/device-strip.tsx'), 'utf8')
    const over = readFileSync(join(here, '../pro/look/over.css'), 'utf8')
    const own = over.slice(over.indexOf('---- What plays the Keys'), over.indexOf('---- The agent (`agent-window.tsx`) ----'))
    // The window is a panel and its cross is a panel's, whose sizes under a finger are held above.
    expect(strip).toMatch(/className="al-panel al-inputs"/)
    expect(strip).toMatch(/className: 'al-panel__close',/)
    // Its own rules leave those sizes as they are.
    const close = own.slice(own.indexOf('.lm-kept-sheet__close {'), own.indexOf('@container al-inputs'))
    expect(close).not.toMatch(/\.lm-kept-sheet__close \{[^}]*(?:inline|block)-size/)
    expect(own).not.toMatch(/--al-part:/)
    // What stands beside a list or a switch is on a line as tall as they are.
    expect(own).toMatch(/\.al-panel__stands \{\s*min-block-size: var\(--al-part\);/)
  })

  it('keeps every kind of the browser whole: what has no room is on a line under the first, brought up a line at a time', () => {
    const look = readFileSync(join(here, '../pro/look/browser.css'), 'utf8')
    const line = /\.sg-grid \.al-kinds__line \{([^}]*)\}/.exec(look)?.[1]
    expect(line).toMatch(/flex-wrap: wrap;/)
    // A line of chips is 22px high with 4px under it, and the box is as high as its lines.
    expect(line).toMatch(/max-block-size: calc\(var\(--al-lines\) \* 26px - 4px\);/)
    expect(line).toMatch(/overflow: hidden auto;/)
    expect(line).toMatch(/scroll-snap-type: y mandatory;/)
    expect(look).toMatch(/\.al-kinds \.lm-named-chip \{[^}]*scroll-snap-align: start;/)
    // One line, and as many as they need only in a pane tall enough for a head that is not folded.
    expect(look).toMatch(/\.sg-grid \.al-kinds \{\s*--al-lines: 1;/)
    expect(look).toMatch(/\.al-browser:not\(\.al-browser--folds\) \.al-kinds \{\s*--al-lines: 3;/)
  })
})
