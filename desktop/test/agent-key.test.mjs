// Where the shell finds the API key the agent window runs on, with a made-up
// home folder and made-up keys: nothing here reads the real one.

import assert from 'node:assert/strict'
import { chmodSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'

import {
  AgentKey,
  findKey,
  hintOf,
  kindOf,
  parseShellAnswer,
  readGiven,
  readShellEnvironment,
  writeGiven,
} from '../agent-key.mjs'

const KEY = 'sk-ant-api03-made-up-for-the-tests-0001'
const OTHER_KEY = 'sk-ant-api03-made-up-for-the-tests-0002'
const LOGIN = 'sk-ant-oat01-made-up-login-token-0003'
const ADMIN = 'sk-ant-admin01-made-up-admin-key-0004'

let home
let stateDir
/** A shell that exports nothing, and says how often it was asked. */
let asked
const noShell = async () => {
  asked += 1
  return {}
}

beforeEach(() => {
  home = mkdtempSync(join(tmpdir(), 'ambient-town-home-'))
  stateDir = join(home, '.ambient-live')
  asked = 0
})
afterEach(() => rmSync(home, { recursive: true, force: true }))

const look = (options = {}) => findKey({ env: {}, home, stateDir, shellEnvironment: noShell, ...options })

function claudeCodeSettings(settings, dir = join(home, '.claude')) {
  mkdirSync(dir, { recursive: true })
  writeFileSync(join(dir, 'settings.json'), JSON.stringify(settings))
}

describe('what counts as a key', () => {
  it('tells an API key from a Claude Code login and from an admin key', () => {
    assert.equal(kindOf(KEY), 'key')
    assert.equal(kindOf(`  ${KEY}\n`), 'key')
    assert.equal(kindOf(LOGIN), 'login')
    assert.equal(kindOf('sk-ant-ort01-made-up-refresh-0005'), 'login')
    assert.equal(kindOf(ADMIN), 'admin')
    assert.equal(kindOf('hunter2'), null)
    assert.equal(kindOf('sk-ant-api03 with spaces in it'), null)
    assert.equal(kindOf(''), null)
    assert.equal(kindOf(undefined), null)
  })

  it('shows the end of a key and nothing else', () => {
    assert.equal(hintOf(KEY), '…0001')
  })
})

describe('finding the key', () => {
  it('finds nothing in an empty home, and says it looked', async () => {
    assert.deepEqual(await look(), { key: null, source: null, automatic: true, passed: [] })
    assert.equal(asked, 1)
  })

  it('takes ANTHROPIC_API_KEY from the environment the app was started in, without asking a shell', async () => {
    const found = await look({ env: { ANTHROPIC_API_KEY: KEY } })
    assert.deepEqual(found, { key: KEY, source: 'environment', automatic: true, passed: [] })
    assert.equal(asked, 0)
  })

  it('asks a login shell when the app itself was started without one', async () => {
    const found = await look({
      env: { SHELL: '/bin/zsh' },
      shellEnvironment: async (names, { env }) => {
        assert.deepEqual(names, ['ANTHROPIC_API_KEY', 'ANTHROPIC_BASE_URL'])
        assert.equal(env.SHELL, '/bin/zsh')
        return { ANTHROPIC_API_KEY: KEY }
      },
    })
    assert.equal(found.key, KEY)
    assert.equal(found.source, 'shell')
  })

  it('reads the env block of Claude Code’s settings last', async () => {
    claudeCodeSettings({ theme: 'dark', env: { ANTHROPIC_API_KEY: KEY } })
    const found = await look()
    assert.equal(found.key, KEY)
    assert.equal(found.source, 'claude-code')
    assert.equal(asked, 1)
  })

  it('follows CLAUDE_CONFIG_DIR to the settings', async () => {
    const elsewhere = join(home, 'elsewhere')
    claudeCodeSettings({ env: { ANTHROPIC_API_KEY: KEY } }, elsewhere)
    assert.equal((await look()).key, null)
    assert.equal((await look({ env: { CLAUDE_CONFIG_DIR: elsewhere } })).source, 'claude-code')
  })

  it('prefers the environment to the shell, and the shell to Claude Code', async () => {
    claudeCodeSettings({ env: { ANTHROPIC_API_KEY: 'sk-ant-api03-from-claude-code-0009' } })
    const shellEnvironment = async () => ({ ANTHROPIC_API_KEY: OTHER_KEY })
    assert.equal((await look({ env: { ANTHROPIC_API_KEY: KEY }, shellEnvironment })).key, KEY)
    assert.equal((await look({ shellEnvironment })).key, OTHER_KEY)
  })

  it('survives settings that are not JSON, or hold no env', async () => {
    mkdirSync(join(home, '.claude'))
    writeFileSync(join(home, '.claude', 'settings.json'), '{ not json')
    assert.equal((await look()).key, null)
    claudeCodeSettings({ env: 'nope' })
    assert.equal((await look()).key, null)
  })
})

describe('what is left alone', () => {
  it('passes over a Claude Code login token where a key should be', async () => {
    const found = await look({ env: { ANTHROPIC_API_KEY: LOGIN } })
    assert.deepEqual(found, { key: null, source: null, automatic: true, passed: ['login'] })
  })

  it('notices a long-lived Claude Code login by its name and never takes it', async () => {
    const found = await look({ env: { CLAUDE_CODE_OAUTH_TOKEN: LOGIN } })
    assert.equal(found.key, null)
    assert.deepEqual(found.passed, ['login'])
    assert.ok(!JSON.stringify(found).includes(LOGIN))
  })

  it('never opens Claude Code’s credentials', async () => {
    // What a login leaves on Linux, and on a Mac whose Keychain was locked.
    mkdirSync(join(home, '.claude'))
    writeFileSync(
      join(home, '.claude', '.credentials.json'),
      JSON.stringify({ claudeAiOauth: { accessToken: LOGIN, refreshToken: 'sk-ant-ort01-made-up-refresh-0005' } }),
    )
    assert.deepEqual(await look(), { key: null, source: null, automatic: true, passed: [] })
  })

  it('passes over a key that is for a gateway, and takes one that names Anthropic', async () => {
    const gateway = await look({ env: { ANTHROPIC_API_KEY: KEY, ANTHROPIC_BASE_URL: 'https://llm.example.com' } })
    assert.equal(gateway.key, null)
    assert.deepEqual(gateway.passed, ['gateway'])
    const direct = await look({ env: { ANTHROPIC_API_KEY: KEY, ANTHROPIC_BASE_URL: 'https://api.anthropic.com' } })
    assert.equal(direct.key, KEY)
  })

  it('passes over an admin key, and goes on to the next place', async () => {
    claudeCodeSettings({ env: { ANTHROPIC_API_KEY: KEY } })
    const found = await look({ env: { ANTHROPIC_API_KEY: ADMIN } })
    assert.equal(found.key, KEY)
    assert.equal(found.source, 'claude-code')
  })
})

describe('a login shell', () => {
  it('reads the answer between its marks, whatever the shell’s files print around it', () => {
    const names = ['ANTHROPIC_API_KEY', 'ANTHROPIC_BASE_URL']
    assert.deepEqual(parseShellAnswer(`Welcome back!\nmark\n${KEY}\n\nmark\nbye\n`, 'mark', names), {
      ANTHROPIC_API_KEY: KEY,
    })
    assert.deepEqual(parseShellAnswer('mark\na\nb\nmark\n', 'mark', names), {
      ANTHROPIC_API_KEY: 'a',
      ANTHROPIC_BASE_URL: 'b',
    })
    assert.deepEqual(parseShellAnswer('no marks at all', 'mark', names), {})
    assert.deepEqual(parseShellAnswer('mark\nonly one line\nmark\n', 'mark', names), {})
  })

  it('finds what the person’s own shell files export, as an app opened from the Finder cannot', async (t) => {
    if (!existsSync('/bin/bash')) return t.skip('no bash here')
    writeFileSync(join(home, '.bash_profile'), `echo "a greeting from .bash_profile"\nexport ANTHROPIC_API_KEY=${KEY}\n`)
    const found = await readShellEnvironment(['ANTHROPIC_API_KEY', 'ANTHROPIC_BASE_URL'], {
      env: { SHELL: '/bin/bash', HOME: home, PATH: process.env.PATH },
    })
    assert.deepEqual(found, { ANTHROPIC_API_KEY: KEY })
  })

  it('finds it after a shell file that prints something and does not end the line', async (t) => {
    if (!existsSync('/bin/bash')) return t.skip('no bash here')
    // The terminal's title, set the way many shell files set it: nothing ends that line.
    writeFileSync(
      join(home, '.bash_profile'),
      `printf '\\033]0;%s\\007' "at home"\nexport ANTHROPIC_API_KEY=${KEY}\n`,
    )
    const found = await readShellEnvironment(['ANTHROPIC_API_KEY', 'ANTHROPIC_BASE_URL'], {
      env: { SHELL: '/bin/bash', HOME: home, PATH: process.env.PATH },
    })
    assert.deepEqual(found, { ANTHROPIC_API_KEY: KEY })
  })

  it('still answers in a shell whose own files turn on nounset', async (t) => {
    if (!existsSync('/bin/bash')) return t.skip('no bash here')
    writeFileSync(join(home, '.bash_profile'), `set -u\nexport ANTHROPIC_API_KEY=${KEY}\n`)
    const found = await readShellEnvironment(['ANTHROPIC_API_KEY', 'ANTHROPIC_BASE_URL'], {
      env: { SHELL: '/bin/bash', HOME: home, PATH: process.env.PATH },
    })
    assert.deepEqual(found, { ANTHROPIC_API_KEY: KEY })
  })

  it('gives up on a shell that never answers', async () => {
    const slow = join(home, 'slow-shell')
    writeFileSync(slow, '#!/bin/sh\nsleep 30\n')
    chmodSync(slow, 0o755)
    const started = Date.now()
    assert.deepEqual(await readShellEnvironment(['ANTHROPIC_API_KEY'], { env: { SHELL: slow }, timeoutMs: 200 }), {})
    assert.ok(Date.now() - started < 5000)
  })

  it('is not asked where there is none', async () => {
    assert.deepEqual(await readShellEnvironment(['ANTHROPIC_API_KEY'], { env: {} }), {})
    assert.deepEqual(await readShellEnvironment(['ANTHROPIC_API_KEY'], { env: { SHELL: '/bin/sh' }, platform: 'win32' }), {})
    assert.deepEqual(await readShellEnvironment(['ANTHROPIC_API_KEY'], { env: { SHELL: join(home, 'missing') } }), {})
  })
})

describe('what the person tells the app', () => {
  it('keeps a given key in a file only its owner can read', () => {
    writeGiven(stateDir, { key: KEY })
    assert.deepEqual(readGiven(stateDir), { key: KEY, automatic: true, model: null })
    assert.equal(statSync(join(stateDir, 'agent.json')).mode & 0o777, 0o600)
    assert.equal(statSync(stateDir).mode & 0o777, 0o700)
  })

  it('moves a file with a slip in it aside when it next writes, and does not write over it', () => {
    // The file is the person's to edit: a comma too many, and it reads as nothing given.
    mkdirSync(stateDir, { recursive: true })
    const typed = `{ "version": 1, "key": "${KEY}", }`
    writeFileSync(join(stateDir, 'agent.json'), typed)
    assert.deepEqual(readGiven(stateDir), { key: null, automatic: true, model: null })
    assert.equal(readFileSync(join(stateDir, 'agent.json'), 'utf8'), typed)
    writeGiven(stateDir, { automatic: false })
    assert.deepEqual(readGiven(stateDir), { key: null, automatic: false, model: null })
    const [aside] = readdirSync(stateDir).filter((name) => name.startsWith('agent.json.unread-'))
    assert.equal(readFileSync(join(stateDir, aside), 'utf8'), typed)
  })

  it('uses a given key ahead of any it finds, and with looking switched off', async () => {
    writeGiven(stateDir, { key: KEY, automatic: false })
    const found = await look({ env: { ANTHROPIC_API_KEY: OTHER_KEY } })
    assert.deepEqual(found, { key: KEY, source: 'given', automatic: false, passed: [] })
    assert.equal(asked, 0)
  })

  it('looks nowhere once looking is switched off', async () => {
    claudeCodeSettings({ env: { ANTHROPIC_API_KEY: KEY } })
    writeGiven(stateDir, { automatic: false })
    const found = await look({ env: { ANTHROPIC_API_KEY: OTHER_KEY } })
    assert.deepEqual(found, { key: null, source: null, automatic: false, passed: [] })
    assert.equal(asked, 0)
  })

  it('does not take a login token someone wrote into the file by hand', () => {
    mkdirSync(stateDir, { recursive: true })
    writeFileSync(join(stateDir, 'agent.json'), JSON.stringify({ key: LOGIN }))
    assert.deepEqual(readGiven(stateDir), { key: null, automatic: true, model: null })
  })
})

describe('the key as the shell holds it', () => {
  const holding = (options = {}) =>
    new AgentKey({ env: {}, home, stateDir, shellEnvironment: noShell, ...options })

  it('tells the page where the key came from and how it ends, never the key', async () => {
    const held = holding({ env: { ANTHROPIC_API_KEY: KEY } })
    const status = await held.status()
    assert.deepEqual(status, { available: true, source: 'environment', hint: '…0001', automatic: true, passed: [] })
    assert.ok(!JSON.stringify(status).includes(KEY))
    assert.equal(await held.key(), KEY)
  })

  it('looks once, and again only when asked', async () => {
    const held = holding()
    await held.status()
    await held.status()
    await held.key()
    assert.equal(asked, 1)
    claudeCodeSettings({ env: { ANTHROPIC_API_KEY: KEY } })
    assert.equal((await held.status()).available, false)
    assert.equal((await held.look()).source, 'claude-code')
  })

  it('keeps a key it is given, and goes back to what it finds once that is forgotten', async () => {
    const held = holding({ env: { ANTHROPIC_API_KEY: OTHER_KEY } })
    assert.deepEqual(await held.give(`${KEY}\n`), {
      available: true,
      source: 'given',
      hint: '…0001',
      automatic: true,
      passed: [],
      refused: null,
    })
    assert.equal(await held.key(), KEY)
    assert.ok(readFileSync(join(stateDir, 'agent.json'), 'utf8').includes(KEY))

    const after = await held.forget()
    assert.equal(after.source, 'environment')
    assert.equal(after.hint, '…0002')
    assert.ok(!readFileSync(join(stateDir, 'agent.json'), 'utf8').includes(KEY))
  })

  it('refuses a Claude Code login, an admin key and anything that is no key, and keeps none of them', async () => {
    const held = holding()
    assert.equal((await held.give(LOGIN)).refused, 'login')
    assert.equal((await held.give(ADMIN)).refused, 'admin')
    assert.equal((await held.give('a line of a song')).refused, 'nothing')
    assert.equal((await held.give('')).refused, 'nothing')
    assert.equal(await held.key(), null)
    assert.ok(!existsSync(join(stateDir, 'agent.json')))
  })

  it('stops looking when told to, and keeps that across launches', async () => {
    const held = holding({ env: { ANTHROPIC_API_KEY: KEY } })
    assert.deepEqual(await held.setAutomatic(false), {
      available: false,
      source: null,
      hint: null,
      automatic: false,
      passed: [],
    })
    assert.equal(await held.key(), null)
    assert.equal((await holding({ env: { ANTHROPIC_API_KEY: KEY } }).status()).available, false)
    assert.equal((await held.setAutomatic(true)).source, 'environment')
  })
})
