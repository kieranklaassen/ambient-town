import fs from 'node:fs'
import path from 'node:path'

import { afterEach, describe, expect, it, vi } from 'vitest'

import { ANEW_LIMIT, fetchingAnew, scriptOf } from './fetch-anew'

const SCRIPT = 'https://ambient.town/assets/all-XQKFX5LA-DKyLQdpy.js'
// As Chromium words a dynamic import that failed, the first time and every time after without asking the network.
const kept = () => new TypeError(`Failed to fetch dynamically imported module: ${SCRIPT}`)

afterEach(() => vi.unstubAllGlobals())

describe('the script a failed fetch names', () => {
  it('is read from Chromium’s words and from Firefox’s', () => {
    expect(scriptOf(kept())).toBe(SCRIPT)
    expect(scriptOf(new TypeError(`error loading dynamically imported module: ${SCRIPT}`))).toBe(SCRIPT)
    expect(scriptOf(new TypeError('Failed to fetch dynamically imported module: app://ambient/assets/all.js?v=2'))).toBe('app://ambient/assets/all.js?v=2')
  })

  it('is none where the failure names no address, as Safari’s', () => {
    expect(scriptOf(new TypeError('Importing a module script failed.'))).toBeUndefined()
    expect(scriptOf(new Error('offline'))).toBeUndefined()
    expect(scriptOf('offline')).toBeUndefined()
  })
})

describe('a lazy script fetched anew', () => {
  it('leaves the first failure as it is and asks for nothing more', async () => {
    const importing = vi.fn(() => Promise.resolve({ PACK_CHAINS: ['a chain'] }))
    const load = fetchingAnew(() => Promise.reject(kept()), 'PACK_CHAINS', importing)
    await expect(load()).rejects.toThrow('Failed to fetch dynamically imported module')
    expect(importing).not.toHaveBeenCalled()
  })

  it('asks for the script under a fresh address when the browser hands the kept failure back, and answers with what it exports', async () => {
    const importing = vi.fn((_address: string) => Promise.resolve({ PACK_CHAINS: ['a chain'] }))
    const library = vi.fn(() => Promise.reject(kept()))
    const load = fetchingAnew<readonly string[]>(library, 'PACK_CHAINS', importing)
    await expect(load()).rejects.toThrow()
    expect(await load()).toEqual(['a chain'])
    expect(library).toHaveBeenCalledTimes(2)
    expect(importing).toHaveBeenCalledTimes(1)
    expect(importing.mock.calls[0][0]).toMatch(/^https:\/\/ambient\.town\/assets\/all-XQKFX5LA-DKyLQdpy\.js\?again=\d+$/)
  })

  it('never asks for one address twice, and adds to a query the address has', async () => {
    const importing = vi.fn((_address: string) => Promise.reject(new TypeError('still offline')))
    const load = fetchingAnew(() => Promise.reject(new TypeError(`Failed to fetch dynamically imported module: ${SCRIPT}?v=3`)), 'PACK_CHAINS', importing)
    await expect(load()).rejects.toThrow()
    await expect(load()).rejects.toThrow()
    await expect(load()).rejects.toThrow()
    const [first, second] = importing.mock.calls.map(([address]) => address)
    expect(first).toMatch(/\.js\?v=3&again=\d+$/)
    expect(second).toMatch(/\.js\?v=3&again=\d+$/)
    expect(second).not.toBe(first)
  })

  it('takes the library’s own answer where the browser asks again by itself', async () => {
    const importing = vi.fn(() => Promise.resolve({ PACK_CHAINS: ['from the fresh address'] }))
    const library = vi.fn<() => Promise<readonly string[]>>().mockRejectedValueOnce(kept()).mockResolvedValue(['from the library'])
    const load = fetchingAnew(library, 'PACK_CHAINS', importing)
    await expect(load()).rejects.toThrow()
    expect(await load()).toEqual(['from the library'])
    expect(importing).not.toHaveBeenCalled()
  })

  it('lets the failure stand where it names no script, where the script does not arrive and where it exports no such thing', async () => {
    const unnamed = fetchingAnew(() => Promise.reject(new TypeError('Importing a module script failed.')), 'PACK_CHAINS', vi.fn())
    await expect(unnamed()).rejects.toThrow('Importing a module script failed.')
    await expect(unnamed()).rejects.toThrow('Importing a module script failed.')

    const gone = fetchingAnew(() => Promise.reject(kept()), 'PACK_CHAINS', () => Promise.reject(new TypeError('404')))
    await expect(gone()).rejects.toThrow()
    await expect(gone()).rejects.toThrow('Failed to fetch dynamically imported module')

    const other = fetchingAnew(() => Promise.reject(kept()), 'PACK_CHAINS', () => Promise.resolve({ PACK_SOUNDS: [] }))
    await expect(other()).rejects.toThrow()
    await expect(other()).rejects.toThrow('Failed to fetch dynamically imported module')
  })

  it('asks for nothing while the page says it is offline, and that costs it no try', async () => {
    const importing = vi.fn((_address: string) => Promise.resolve({ PACK_CHAINS: ['a chain'] }))
    const load = fetchingAnew<readonly string[]>(() => Promise.reject(kept()), 'PACK_CHAINS', importing)
    vi.stubGlobal('navigator', { onLine: false })
    for (let call = 0; call < ANEW_LIMIT + 3; call += 1) await expect(load()).rejects.toThrow()
    expect(importing).not.toHaveBeenCalled()
    vi.stubGlobal('navigator', { onLine: true })
    expect(await load()).toEqual(['a chain'])
  })

  it('stops asking after a few tries that brought nothing: a script that cannot arrive so is not downloaded by every call', async () => {
    const importing = vi.fn((_address: string) => Promise.reject(new TypeError('a script it leans on is kept as failed')))
    const load = fetchingAnew(() => Promise.reject(kept()), 'PACK_CHAINS', importing)
    for (let call = 0; call < ANEW_LIMIT + 6; call += 1) await expect(load()).rejects.toThrow('Failed to fetch dynamically imported module')
    expect(importing).toHaveBeenCalledTimes(ANEW_LIMIT)
  })
})

describe('the library’s script of the packs’ chains', () => {
  // factory-packs.ts asks the fresh address for `PACK_CHAINS`. Where a later library fails this, a press on "fetch them
  // again" is back to fetching nothing in Chromium and the Chains list says to reload: mend the name in factory-packs.ts.
  it('exports them under the name the fresh address is asked for', () => {
    const dist = path.resolve('node_modules/@kieranklaassen/live-mix/dist')
    const scripts = fs
      .readdirSync(dist)
      .filter((file) => /^all-.*\.js$/.test(file))
      .map((file) => fs.readFileSync(path.join(dist, file), 'utf8'))
    expect(scripts.filter((source) => /export\s*\{[^}]*\bPACK_CHAINS\b[^}]*\}/.test(source))).toHaveLength(1)
  })
})
