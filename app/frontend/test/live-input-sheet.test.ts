// The line under Live input: how far a take is moved, and the four figures that comes from. The sheets decide
// whether the figures have a line of their own, and jsdom lays nothing out, so these read the rules.
import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

const here = dirname(fileURLToPath(import.meta.url))
const read = (path: string) => readFileSync(join(here, path), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '')

/** Every rule for `selector` in the steps of the input's own height and width: from how high to how high it holds, and what it sets. */
function steps(css: string, selector: string) {
  return [...css.matchAll(/@container input ([^{]+)\{((?:[^{}]*\{[^{}]*\})*)\s*\}/g)].flatMap(([, when, rules]) => {
    const from = Number(/min-height: (\d+)px/.exec(when)?.[1] ?? 0)
    const to = Number(/max-height: (\d+)px/.exec(when)?.[1] ?? Infinity)
    return [...rules.matchAll(/([^{}]+)\{([^{}]*)\}/g)]
      .filter(([, names]) => names.split(',').some((name) => name.trim().endsWith(selector)))
      .map(([, , sets]) => ({ from, to, sets }))
  })
}

const page = read('../entrypoints/application.css')
const bar = read('../pro/look/bar.css')
/** The least height of the input in a bar of fifteen rows, which is what the bar opens at in a window of up to a thousand pixels. */
const FIFTEEN_ROWS = 270

describe('the line of the timing under Live input', () => {
  it('has its figures on a line of their own from fifteen rows up', () => {
    const wraps = steps(page, '.al-input__timing').filter(({ sets }) => sets.includes('flex-wrap: wrap'))
    expect(wraps.map(({ from }) => from)).toEqual([FIFTEEN_ROWS])
    // Two lines have the height of two lines at every height from there.
    const tall = steps(bar, '.al-input__timing').filter(({ to }) => to >= FIFTEEN_ROWS)
    expect(tall.map(({ from }) => from).sort()).toEqual([270, 330])
    for (const { sets } of tall) expect(Number(/block-size: (\d+)px/.exec(sets)?.[1])).toBeGreaterThanOrEqual(40)
  })

  it('hides none of them: nothing else on the page says them', () => {
    for (const css of [page, bar])
      for (const { sets } of steps(css, '.al-input__readings').filter(({ to }) => to >= FIFTEEN_ROWS)) expect(sets).not.toContain('display: none')
  })
})

describe('the names of the groups under Live input', () => {
  /** From how low a bar down each name is out of sight. */
  const hides = (group: string) =>
    [page, bar].flatMap((css) => steps(css, `.al-input__${group} > .lm-group__name`)).filter(({ sets }) => sets.includes('display: none')).map(({ to }) => to)

  it('go one after another as the bar gets lower, and the numbers of the earlier layers keep theirs', () => {
    // Eight rows have room for all of them, which is 138 px of the input.
    expect(hides('source')).toEqual([129])
    expect(hides('mix')).toEqual([129])
    expect(hides('keeps')).toEqual([109])
    expect(hides('layer')).toEqual([])
    for (const css of [page, bar]) for (const name of ['.lm-group__name', '.lm-group__head']) expect(steps(css, `.al-input ${name}`)).toEqual([])
  })
})
