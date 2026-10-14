import { describe, expect, it } from 'vitest'

import { newScreenId, screenAddress, screenLine, screenLineOf, screenPage } from './visual-screen'

describe('the picture in a window of its own', () => {
  it('names a page with twelve letters and digits, another each time', () => {
    const one = newScreenId()
    const other = newScreenId()
    expect(one).toMatch(/^[a-z0-9]{12}$/)
    expect(other).toMatch(/^[a-z0-9]{12}$/)
    expect(one).not.toBe(other)
  })

  it('makes the name from the bytes it is given', () => {
    expect(newScreenId((bytes) => void bytes.fill(0))).toBe('000000000000')
    expect(newScreenId((bytes) => bytes.forEach((_, index) => (bytes[index] = index + 10)))).toBe('abcdefghijkl')
    // A byte past the last letter comes round again.
    expect(newScreenId((bytes) => void bytes.fill(36 + 35))).toBe('zzzzzzzzzzzz')
  })

  it('a screen listens on the line its address names', () => {
    const id = newScreenId()
    const address = screenAddress('./screen.html', id, 'https://example.test/app/index.html?x=1#old')
    expect(address).toBe(`https://example.test/app/screen.html#${id}`)
    expect(screenLineOf(new URL(address).hash)).toBe(screenLine(id))
  })

  it('stands at the root of the site, and beside the page everywhere else', () => {
    expect(screenAddress(screenPage(true), 'abcdefgh1234', 'https://example.test/arrangements/12')).toBe(
      'https://example.test/screen.html#abcdefgh1234',
    )
    expect(screenAddress(screenPage(false), 'abcdefgh1234', 'app://ambient-live/')).toBe('app://ambient-live/screen.html#abcdefgh1234')
    expect(screenAddress(screenPage(false), 'abcdefgh1234', 'file:///site/dist/index.html')).toBe(
      'file:///site/dist/screen.html#abcdefgh1234',
    )
  })

  it('takes nothing but letters and digits for a name', () => {
    expect(screenLineOf('')).toBeNull()
    expect(screenLineOf('#')).toBeNull()
    expect(screenLineOf('#short')).toBeNull()
    expect(screenLineOf('#abcdefgh1234')).toBe('ambient-town.visuals.abcdefgh1234')
    expect(screenLineOf('abcdefgh1234')).toBe('ambient-town.visuals.abcdefgh1234')
    expect(screenLineOf('#ABCDEFGH1234')).toBeNull()
    expect(screenLineOf('#abcdefgh-1234')).toBeNull()
    expect(screenLineOf('#line=abcdefgh1234')).toBeNull()
    expect(screenLineOf(`#${'a'.repeat(33)}`)).toBeNull()
  })
})
