// Rules of the shell that nothing else would notice being broken, each held
// here by reading the files: no window, no Electron.

import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { readFileSync, readdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'

const desktop = join(dirname(fileURLToPath(import.meta.url)), '..')
const read = (name) => readFileSync(join(desktop, name), 'utf8')

/** Every file of the shell and of its build, by name. */
const sources = readdirSync(desktop).filter((name) => /\.(mjs|cjs)$/.test(name)).sort()
/** The scripts that build, sign and publish the app: they run on the machine that builds it, never in the app. */
const BUILD_SCRIPTS = ['package.mjs', 'publish.mjs', 'release.mjs', 'signing.mjs']
/** What the running app is made of. */
const shell = sources.filter((name) => !BUILD_SCRIPTS.includes(name))

describe('the shell', () => {
  it('has the files this reads', () => {
    for (const name of ['main.mjs', 'preload.cjs', 'whole-file.mjs', ...BUILD_SCRIPTS]) assert.ok(sources.includes(name), name)
  })

  it('parses, every file of it: the build scripts and the preload have no other test that loads them', () => {
    for (const name of sources) {
      assert.doesNotThrow(() => execFileSync(process.execPath, ['--check', join(desktop, name)], { stdio: 'pipe' }), name)
    }
  })

  it('knows Electron in two files only, so the rest runs in a test as plain Node', () => {
    const knows = sources.filter((name) => /(from\s+|import\s*\(\s*|require\s*\(\s*)['"]electron(\/[\w-]+)?['"]/.test(read(name)))
    assert.deepEqual(knows, ['main.mjs', 'preload.cjs'])
  })

  it('writes the files it keeps through whole-file.mjs and no other way', () => {
    // By name, wherever it stands: a comment that names one fails too, and is put another way.
    const writes = /\b(writeFileSync|writeFile|appendFileSync|appendFile|createWriteStream|copyFileSync|copyFile|cpSync|writeSync)\b/
    const others = shell.filter((name) => name !== 'whole-file.mjs' && writes.test(read(name)))
    assert.deepEqual(others, [], 'a kept file is written whole: use writeWholeSync, writeWhole or keepJsonSync')
  })

  it('names the same channels on both sides: the preload asks nothing the shell does not answer, and is told nothing it does not hear', () => {
    const channels = (name) => [...new Set(read(name).match(/ambient-live:[a-z0-9-]+/g))].sort()
    const asked = channels('preload.cjs')
    assert.ok(asked.length > 0)
    assert.deepEqual(asked, channels('main.mjs'))
    // And no other file of the shell names one: the two files are the whole of it.
    for (const name of shell) {
      if (name !== 'main.mjs' && name !== 'preload.cjs') assert.deepEqual(channels(name), [], name)
    }
  })
})

describe('a packaged app', () => {
  it('shows the page and starts the plug-in host it carries: the two variables that name others are read from a checkout only', () => {
    const reads = read('main.mjs').split('\n').filter((line) => /process\.env\.AMBIENT_LIVE_(SITE|PLUGIN_HOST)\b/.test(line))
    assert.equal(reads.length, 2)
    assert.match(reads[0], /PACKAGED \? join\(process\.resourcesPath, 'site'\) : \(process\.env\.AMBIENT_LIVE_SITE \?\? /)
    assert.match(reads[1], /= PACKAGED \? undefined : process\.env\.AMBIENT_LIVE_PLUGIN_HOST$/)
  })
})

describe('the tests', () => {
  it('are all named in the test script, which is a list kept by hand: a file left out of it never runs', () => {
    const script = JSON.parse(read('package.json')).scripts.test
    const named = script.match(/test\/[\w.-]+\.test\.mjs/g).map((path) => path.slice('test/'.length)).sort()
    const there = readdirSync(join(desktop, 'test')).filter((name) => name.endsWith('.test.mjs')).sort()
    assert.deepEqual(named, there)
  })
})
