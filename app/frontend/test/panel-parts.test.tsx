// @vitest-environment jsdom
//
// The parts every panel is made of: what each says to a screen reader, and
// that the sheet draws each state the parts can be in. jsdom lays nothing out,
// so the sheet is read as text.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { infoProps } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { PanelAsk, PanelChoice, PanelItem, PanelLine, PanelList, PanelMenu, PanelStatus, PanelSwitch } from '@/pages/live/panel-parts'
import SchemeSwitch, { SCHEMES } from '@/pages/live/scheme-switch'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const here = dirname(fileURLToPath(import.meta.url))
const css = readFileSync(join(here, '../pro/look/panels.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '')
/** Every rule of the sheet, those in an `@media` too: its selectors and what it sets. */
const rules = [...css.matchAll(/([^{}]+)\{([^{}]*)\}/g)].map(([, selector, body]) => ({ selector: selector.trim(), body }))
/** The selectors of a rule: one to a line, as the sheet has them. */
const each = (selector: string) => selector.split(/,\s*\n/)

describe('the parts of a panel', () => {
  it('say which of several is on, and draw the same one', () => {
    const onChoose = vi.fn()
    const { container } = render(
      <PanelChoice
        aria-label="Shape"
        value="loop"
        onChoose={onChoose}
        options={[
          { value: 'once', label: 'Once', testId: 'once', info: infoProps('Once', 'Plays it once.') },
          { value: 'loop', label: 'Loop', testId: 'loop', info: infoProps('Loop', 'Plays it round.') },
        ]}
      />,
    )
    expect(screen.getByRole('radiogroup', { name: 'Shape' })).toBeTruthy()
    const [once, loop] = screen.getAllByRole('radio')
    expect([once, loop].map((option) => option.getAttribute('aria-checked'))).toEqual(['false', 'true'])
    expect([once, loop].map((option) => option.className.includes('al-panel__option--on'))).toEqual([false, true])
    fireEvent.click(once)
    expect(onChoose).toHaveBeenCalledExactlyOnceWith('once')
    expect(undescribedControls(container)).toEqual([])
  })

  it('mark the one that stands for nothing done, which is lifted where the others are filled', () => {
    render(
      <PanelChoice
        aria-label="Fade in"
        value="off"
        onChoose={() => {}}
        options={[
          { value: 'off', label: 'Off', neutral: true, testId: 'off', info: infoProps('Off', 'No fade.') },
          { value: 'piece', label: 'Whole piece', testId: 'piece', info: infoProps('Whole piece', 'Fades all of it in.') },
        ]}
      />,
    )
    expect(screen.getAllByRole('radio').map((option) => option.hasAttribute('data-neutral'))).toEqual([true, false])
    const lifted = rules.find(({ selector }) => each(selector).some((one) => one.endsWith('.al-panel__option--on[data-neutral]')))
    expect(lifted?.body).not.toContain('accent')
  })

  it('say a switch as pressed or as checked, in a word too, and draw it on either way', () => {
    const { container } = render(
      <>
        <PanelSwitch label="Click" on data-testid="pressed" {...infoProps('Click', 'A click on each beat.')} />
        <PanelSwitch label="Snap" on={false} data-testid="off" {...infoProps('Snap', 'Holds to the grid.')} />
        <PanelSwitch label="Place" on role="switch" aria-checked aria-pressed={undefined} data-testid="checked" {...infoProps('Place', 'Lays it down.')} />
      </>,
    )
    const says = (id: string) => screen.getByTestId(id).querySelector('.al-panel__says')?.textContent
    expect(['pressed', 'off', 'checked'].map(says)).toEqual(['On', 'Off', 'On'])
    expect(screen.getByTestId('pressed').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByRole('switch').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByRole('switch').hasAttribute('aria-pressed')).toBe(false)
    // The slide is drawn by one rule for both, so neither is said to be on and shown off.
    const slide = rules.filter(({ selector }) => selector.endsWith("> .al-panel__says::after") && selector.includes('aria-'))
    expect(slide.map(({ selector }) => selector)).toEqual([".workstation-shell.sg-grid .al-panel__switch:is([aria-pressed='true'], [aria-checked='true']) > .al-panel__says::after"])
    expect(undescribedControls(container)).toEqual([])
  })

  it('keep the words of a menu in line, whether a line has its mark or not', () => {
    render(
      <PanelMenu>
        <li>
          <PanelLine tick {...infoProps('One', 'The first.')}>
            One
          </PanelLine>
        </li>
        <li>
          <PanelLine tick={false} aside="Ctrl+T" {...infoProps('Two', 'The second.')}>
            Two
          </PanelLine>
        </li>
      </PanelMenu>,
    )
    const lines = screen.getAllByRole('button')
    expect(lines.map((line) => line.firstElementChild?.getAttribute('class'))).toEqual(['al-panel__tick', 'al-panel__tick'])
    expect(lines.map((line) => line.querySelector('path') !== null)).toEqual([true, false])
    expect(lines[1].lastElementChild?.textContent).toBe('Ctrl+T')
  })

  it('ask in the place of the row they are about, with the answer that does it first for the keyboard', () => {
    const done = vi.fn()
    const cancel = vi.fn()
    render(
      <PanelList>
        <PanelItem name="Dusk" note="Saved on Friday" />
        <li>
          <PanelAsk question="Delete Dawn?">
            <button type="button" onClick={done}>
              Delete
            </button>
            <button type="button" onClick={cancel}>
              Cancel
            </button>
          </PanelAsk>
        </li>
      </PanelList>,
    )
    expect(screen.getAllByRole('button').map((button) => button.textContent)).toEqual(['Delete', 'Cancel'])
    // Drawn at the right end, where a panel's foot has the answer that does it.
    expect(rules.find(({ selector }) => selector.endsWith('.al-panel__ask > .al-panel__action:first-of-type'))?.body).toContain('order: 1;')
  })

  it('say that something went wrong with a sign, in the danger colour, and nothing else in it', () => {
    render(
      <>
        <PanelStatus>Saved.</PanelStatus>
        <PanelStatus tone="error" role="alert">
          It could not be saved.
        </PanelStatus>
      </>,
    )
    expect(screen.getByText('Saved.').className).toBe('al-panel__status')
    expect(screen.getByRole('alert').className).toContain('al-panel__status--error')
    expect(rules.find(({ selector }) => selector.endsWith('.al-panel__status--error::before'))?.body).toContain("content: '!' / '';")
  })
})

describe('the schemes in the settings', () => {
  it('are nine pictures, each in its own scheme, with its name under it and an entry of its own', () => {
    const onSchemeChange = vi.fn()
    const { container } = render(<SchemeSwitch scheme="dusk" onSchemeChange={onSchemeChange} />)
    const pictures = screen.getAllByRole('radio')
    expect(pictures).toHaveLength(9)
    expect(pictures.map((picture) => picture.textContent)).toEqual(SCHEMES.map(({ label }) => label))
    expect(pictures.map((picture) => picture.getAttribute('data-lm-info-title'))).toEqual(SCHEMES.map(({ label }) => label))
    // The picture is drawn in the tokens of the scheme it stands for, and is no more than a picture to a screen reader.
    expect(pictures.map((picture) => picture.querySelector('svg')?.getAttribute('data-lm-theme'))).toEqual(SCHEMES.map(({ scheme }) => scheme))
    for (const picture of pictures) expect(picture.querySelector('svg')?.getAttribute('aria-hidden')).toBe('true')
    // One is in use, and says so.
    expect(pictures.filter((picture) => picture.getAttribute('aria-checked') === 'true').map((picture) => picture.textContent)).toEqual(['Dusk'])
    fireEvent.click(screen.getByTestId('scheme-water'))
    expect(onSchemeChange).toHaveBeenCalledExactlyOnceWith('water')
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('the sheet of the panels', () => {
  it('is all under the shell, so nothing of it reaches another page', () => {
    expect(rules.length).toBeGreaterThan(100)
    for (const { selector } of rules) {
      for (const one of each(selector)) expect(one.trim()).toMatch(/^\.workstation-shell\.sg-grid\b/)
    }
  })

  it('takes every colour from a token, so each scheme draws it', () => {
    for (const { selector, body } of rules) expect(body, selector).not.toMatch(/#[0-9a-f]{3,8}\b|\brgba?\(|\bhsla?\(/i)
  })

  it('marks what can be given a key by an edge alone, so a switch that is on is drawn as ever in a map mode', () => {
    const boxes = rules.filter(({ selector }) => /\.al-map-box(--mapped|--selected)?$/.test(selector))
    expect(boxes).toHaveLength(3)
    for (const { selector, body } of boxes) {
      expect(body, selector).toContain('border')
      expect(body, selector).not.toContain('background')
    }
  })

  it('keeps a window and the settings inside the screen, scrolling inside themselves', () => {
    const of = (name: string) => rules.find(({ selector }) => selector === `.workstation-shell.sg-grid ${name}`)!.body
    expect(of('.al-window')).toMatch(/max-block-size: 100%;\s*overflow-y: auto;/)
    expect(of('.al-settings')).toContain('inline-size: min(760px, calc(100% - 16px));')
    expect(of('.al-settings__page')).toContain('overflow-y: auto;')
  })
})
