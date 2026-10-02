import { readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs'
import { homedir } from 'node:os'
import { join } from 'node:path'

import { afterEach, describe, expect, it } from 'vitest'

import { ensureToken, readState, stateDirOf, stateFileOf, writeState } from './state.mjs'
import { harness } from './test-helpers.mjs'

const test = harness()
const home = process.env.AMBIENT_LIVE_HOME
afterEach(async () => {
  if (home === undefined) delete process.env.AMBIENT_LIVE_HOME
  else process.env.AMBIENT_LIVE_HOME = home
  await test.cleanup()
})

describe('where the state is kept', () => {
  it('is ~/.ambient-live, AMBIENT_LIVE_HOME, or the directory given, in that order', () => {
    delete process.env.AMBIENT_LIVE_HOME
    expect(stateDirOf()).toBe(join(homedir(), '.ambient-live'))
    process.env.AMBIENT_LIVE_HOME = '/somewhere/else'
    expect(stateDirOf()).toBe('/somewhere/else')
    expect(stateDirOf('/given')).toBe('/given')
    expect(stateFileOf('/given')).toBe(join('/given', 'bridge.json'))
  })
})

describe('the state file', () => {
  it('reads as null when it is missing or not JSON', () => {
    const dir = test.tempDir()
    expect(readState(dir)).toBeNull()
    writeFileSync(stateFileOf(dir), 'not json')
    expect(readState(dir)).toBeNull()
    writeFileSync(stateFileOf(dir), '[1]')
    expect(readState(dir)).toBeNull()
  })

  it('merges what is written into what is there', () => {
    const dir = join(test.tempDir(), 'not', 'made', 'yet')
    expect(writeState(dir, { port: 1, token: 't' })).toEqual({ version: 1, port: 1, token: 't' })
    expect(writeState(dir, { port: 2, tools: [] })).toEqual({ version: 1, port: 2, token: 't', tools: [] })
    expect(readState(dir)).toEqual({ version: 1, port: 2, token: 't', tools: [] })
    expect(JSON.parse(readFileSync(stateFileOf(dir), 'utf8'))).toEqual(readState(dir))
    // Nothing of the temporary file it was written through stays behind.
    expect(readdirSync(dir)).toEqual(['bridge.json'])
  })

  it('drops a key written as undefined', () => {
    const dir = test.tempDir()
    writeState(dir, { instructions: 'Be gentle.' })
    writeState(dir, { instructions: undefined })
    expect(readState(dir)).toEqual({ version: 1 })
  })

  it.skipIf(process.platform === 'win32')('is the owner’s alone', () => {
    const dir = join(test.tempDir(), 'home')
    ensureToken(dir)
    expect(statSync(stateFileOf(dir)).mode & 0o777).toBe(0o600)
    expect(statSync(dir).mode & 0o777).toBe(0o700)
    writeState(dir, { port: 3 })
    expect(statSync(stateFileOf(dir)).mode & 0o777).toBe(0o600)
  })
})

describe('the token', () => {
  it('is 32 random bytes as hex, made once', () => {
    const dir = test.tempDir()
    const token = ensureToken(dir)
    expect(token).toMatch(/^[0-9a-f]{64}$/)
    expect(ensureToken(dir)).toBe(token)
    expect(readState(dir).token).toBe(token)
    expect(ensureToken(test.tempDir())).not.toBe(token)
  })

  it('stays when the rest of the state changes', () => {
    const dir = test.tempDir()
    const token = ensureToken(dir)
    writeState(dir, { port: 47447, tools: [] })
    expect(ensureToken(dir)).toBe(token)
  })
})
