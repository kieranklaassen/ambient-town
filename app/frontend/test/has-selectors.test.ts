// What a selector may ask of the browser: two ways to write one that cost a frame, and nobody sees which.
//
// What a `:has()` may be asked of.
//
// The browser looks again at every element a `:has()` is asked of whenever a box is added to it or taken from
// it, however deep, and then at everything under it that any rule with a `:has()` in it could reach: every span
// and every drawing of the page. Asked of the shell, or of any of its parts whatever they are, that was some
// 22 ms for each box added anywhere. So a `:has()` is asked of a part by its own name, a strip or a line or a bar.
//
// What a selector may end in.
//
// The browser keeps the rules by the name their selectors end in, and asks of an element only those kept under a
// name it has. A selector that ends in `:is(.a, .b)` is kept under none, so it is asked of every element there is:
// with a hundred and fifty of them, matching took nearly twice as long while a piece played. So the names are
// written out, `.x .a, .x .b`. (One with `:focus` or `:focus-visible` at its end is kept under that.)
import { readdirSync, readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

const here = dirname(fileURLToPath(import.meta.url))
const sheet = (path: string) => readFileSync(join(here, path), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '')
/** Every sheet the live page's chrome is drawn by: the page's own, and one for each surface. */
const look = readdirSync(join(here, '../pro/look')).filter((name) => name.endsWith('.css'))
const app = [sheet('../entrypoints/application.css'), ...look.map((name) => sheet(`../pro/look/${name}`))].join('\n')

/** The part of a selector that ends at `end`, back to the combinator or the comma or the bracket before it. */
function partBefore(css: string, end: number): { part: string; from: number } {
  let from = end
  let depth = 0
  while (from > 0) {
    const char = css[from - 1]
    if (char === ')' || char === ']') depth += 1
    if (char === '(' || char === '[') {
      if (depth === 0) break
      depth -= 1
    }
    if (depth === 0 && /[\s>+~,{};]/.test(char)) break
    from -= 1
  }
  return { part: css.slice(from, end), from }
}

/** What each `:has()` of a sheet is asked of. One that stands alone in an `:is()` or a `:not()` is asked of what those are. */
function asked(css: string): string[] {
  const parts: string[] = []
  for (let at = css.indexOf(':has('); at !== -1; at = css.indexOf(':has(', at + 1)) {
    let { part, from } = partBefore(css, at)
    if (part === '') {
      let depth = 0
      while (from > 0 && !/[{};]/.test(css[from - 1])) {
        const char = css[from - 1]
        if (char === ')') depth += 1
        if (char === '(') {
          if (depth === 0) break
          depth -= 1
        }
        from -= 1
      }
      const pseudo = /:(is|not|where)\($/.exec(css.slice(0, from))
      if (pseudo) part = partBefore(css, from - pseudo[0].length).part
    }
    parts.push(part)
  }
  return parts
}

describe('a :has() in the sheet', () => {
  it('is found where it is written', () => {
    expect(
      asked('.a > .b:not(.c):has(> .d) .e, :is(.f:has(.g)) {} .h > :has(.i) {} .j .k:is(:hover, :has(.l)) .m {} .n:not(:has(.o)) {}'),
    ).toEqual(['.b:not(.c)', '.f', '', '.k', '.n'])
    expect(look).toContain('browser.css')
    expect(asked(app).length).toBeGreaterThan(20)
  })

  it('is never asked of the shell, nor of a part whatever it is', () => {
    expect(asked(app).filter((part) => !/^[.[\w&:]/.test(part) || /^(\*|main|body|html|:root|div|section)?(:|$)/.test(part))).toEqual([])
    expect(asked(app).filter((part) => part.includes('.workstation-shell') || part.includes('.workstation-region'))).toEqual([])
    expect(asked(app).filter((part) => part.includes('.al-bottom') || part.includes('.lm-pane') || part.includes('.lm-field'))).toEqual([])
  })
})

/** The selectors of a sheet, one by one: a comma inside brackets parts nothing. */
function selectors(css: string): string[] {
  return [...css.matchAll(/([^{};]+)\{/g)]
    .map(([, head]) => head.trim())
    .filter((head) => !head.startsWith('@'))
    .flatMap((head) => {
      const each: string[] = []
      let depth = 0
      let from = 0
      for (let at = 0; at <= head.length; at += 1) {
        if ('(['.includes(head[at] ?? ' ')) depth += 1
        if (')]'.includes(head[at] ?? ' ')) depth -= 1
        if (at === head.length || (head[at] === ',' && depth === 0)) {
          each.push(head.slice(from, at).trim())
          from = at + 1
        }
      }
      return each
    })
}

/** Those that end in a choice of names, with no name of their own beside it. */
const endsInAChoice = (css: string) =>
  selectors(css).filter((selector) => {
    const last = partBefore(selector, selector.length).part
    let own = last
    while (/\([^()]*\)/.test(own)) own = own.replace(/\([^()]*\)/g, '')
    return /:(is|where)\([^)]*[.\w][^)]*,/.test(last) && !/[.#[]|^\w|:focus/.test(own)
  })

describe('a selector of the look', () => {
  it('is found where it ends in a choice', () => {
    expect(
      endsInAChoice('.a :is(.b, .c) {} .a :is(.b, .c):hover {} .a :is(.b, .c) .d {} .a .b:is(:hover, .c) {} .a :is(.b, .c):focus {} .a > :is(.b, .c).d {} .a :where(.b) {} @media (width < 9px) { .a, .d > :is(p, i)::before {} }'),
    ).toEqual(['.a :is(.b, .c)', '.a :is(.b, .c):hover', '.d > :is(p, i)::before'])
  })

  it.each([...look.map((name) => `look/${name}`), 'tokens.css'])('ends in a name in %s', (name) => {
    expect(endsInAChoice(sheet(`../pro/${name}`))).toEqual([])
  })
})
