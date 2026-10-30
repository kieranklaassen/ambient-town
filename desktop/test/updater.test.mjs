// Looking for a newer build of the app, with a feed that answers what the
// test says, an installer that fetches nothing and a browser that opens
// nothing: no site is asked, nothing is downloaded, and the app's own folder
// is a temporary one.

import assert from 'node:assert/strict'
import { EventEmitter } from 'node:events'
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'

import { UPDATES_FILE, Updater, readBuild } from '../updater.mjs'

const SERVER = 'https://account.example'
const COMMIT = '975fef54f0165015c1358705dab446e733e3f907'
/** The stamp of a copy that can put a newer build in: signed with a Developer ID, built on a Mac. */
const STAMP = {
  version: '0.1.0',
  commit: COMMIT,
  arch: 'universal',
  platform: 'darwin',
  signed: 'developer-id',
  compat: 4,
  built_at: '2026-10-12T19:30:00.000Z',
}
/** What the feed says of a newer build a person is to download themselves. */
const NEWER = {
  version: '0.2.0',
  commit: 'c0ffee54f0165015c1358705dab446e733e3f907',
  built_at: '2026-10-14T07:45:00.000Z',
  published_at: '2026-10-14T08:00:00Z',
  notarized: true,
  compat: 4,
  page: `${SERVER}/download`,
  needed: false,
}
/** And of one the app may fetch: the same, with where the installer asks and what it fetches. The pass is made up. */
const FEED = `${SERVER}/desktop_update?platform=darwin&arch=arm64&built_at=2026-10-12T19%3A30%3A00.000Z&compat=4&pass=made-up-pass`
const FETCHABLE = {
  ...NEWER,
  feed: FEED,
  url: `${SERVER}/desktop_builds/13?pass=made-up-pass`,
  name: 'Ambient Town 0.2.0 (c0ffee5)',
  pub_date: '2026-10-14T08:00:00Z',
}
/** What the page is told of that build. */
const UPDATE = { version: '0.2.0', commit: 'c0ffee5', publishedAt: '2026-10-14T08:00:00Z', page: `${SERVER}/download`, needed: false }
const NOW = '2026-10-15T09:00:00.000Z'
const NOT_PUT_IN = 'The newer build could not be put in by itself. It is on the download page.'
const RESTART_HELD = 'The app did not restart: something is still being sent. The newer build goes in when you quit.'

/** Electron's updater, as far as it is asked anything: it keeps what it was asked, and says what the test has it say. */
class Installer extends EventEmitter {
  asked = []
  setFeedURL = (options) => {
    this.asked.push(['setFeedURL', options])
  }
  checkForUpdates = () => {
    this.asked.push(['checkForUpdates'])
  }
  quitAndInstall = () => {
    this.asked.push(['quitAndInstall'])
  }
}

/** An installer nothing may so much as look at: it keeps the name of whatever was reached for. */
function untouchable() {
  const touched = []
  const installer = new Proxy(
    {},
    {
      get: (_target, name) => {
        touched.push(String(name))
        throw new Error(`The installer was touched: ${String(name)}`)
      },
    },
  )
  return { installer, touched }
}

let dir
let installer
let opened
let changes
/** The feed: what it was asked with, and what it answers next (an answer, or a function that makes one). */
let asked
let answer
/** The timers set, in order: each with how long it waits, whether it was let go of, and whether it was cleared. */
let timers
let updater

const clock = {
  set: (kind) => (run, ms) => {
    const timer = { kind, run, ms, unrefd: false, cleared: false, unref: () => (timer.unrefd = true) }
    timers.push(timer)
    return timer
  },
  clear: (timer) => {
    timer.cleared = true
  },
}

function make(options = {}) {
  updater = new Updater({
    build: STAMP,
    platform: 'darwin',
    arch: 'arm64',
    packaged: true,
    ask: async (query) => {
      asked.push(query)
      return typeof answer === 'function' ? answer() : answer
    },
    installer,
    open: (url) => opened.push(url),
    dir,
    server: SERVER,
    onChange: (status) => changes.push(status),
    now: () => new Date(NOW),
    timers: { setTimeout: clock.set('once'), setInterval: clock.set('every'), clearTimeout: clock.clear, clearInterval: clock.clear },
    ...options,
  })
  return updater
}

const states = () => changes.map((status) => status.state)
const waiting = () => timers.filter((timer) => !timer.cleared)

beforeEach(() => {
  dir = mkdtempSync(join(tmpdir(), 'ambient-town-updater-'))
  installer = new Installer()
  opened = []
  changes = []
  asked = []
  answer = { status: 204, answer: null }
  timers = []
})
afterEach(() => {
  updater?.close()
  updater = null
  rmSync(dir, { recursive: true, force: true })
})

describe('the stamp a copy carries', () => {
  const file = () => join(dir, 'build.json')

  it('is read from its file, each thing by its name and its type', () => {
    writeFileSync(file(), JSON.stringify({ ...STAMP, token: 'not a stamp’s to say' }))
    assert.deepEqual(readBuild(file()), STAMP)
    // What it does not say, or says some other way, it is not taken to say.
    writeFileSync(file(), JSON.stringify({ version: '0.1.0', built_at: STAMP.built_at, commit: 'main', signed: 'by hand', compat: '4', arch: 7 }))
    assert.deepEqual(readBuild(file()), {
      version: '0.1.0',
      commit: '',
      arch: '',
      platform: '',
      signed: 'none',
      compat: null,
      built_at: STAMP.built_at,
    })
  })

  it('is none for a file that is not there, or that is not one', () => {
    assert.equal(readBuild(file()), null)
    for (const said of ['{ not json', 'null', '[]', '"0.1.0"', JSON.stringify({ built_at: STAMP.built_at }), JSON.stringify({ version: '0.1.0' })]) {
      writeFileSync(file(), said)
      assert.equal(readBuild(file()), null, said)
    }
    // Built at no time anyone can read: nothing newer could be told from it.
    writeFileSync(file(), JSON.stringify({ ...STAMP, built_at: 'yesterday' }))
    assert.equal(readBuild(file()), null)
    writeFileSync(file(), JSON.stringify({ ...STAMP, version: '' }))
    assert.equal(readBuild(file()), null)
  })
})

describe('a copy that looks for a newer build', () => {
  it('says what it is before it has looked, and asks nobody anything', () => {
    make()
    assert.deepEqual(updater.status(), {
      current: { version: '0.1.0', commit: '975fef5', builtAt: STAMP.built_at },
      canInstall: true,
      automatic: true,
      state: 'idle',
      update: null,
      error: null,
      checkedAt: null,
    })
    assert.deepEqual([asked, installer.asked, changes, timers, opened], [[], [], [], [], []])
    // A stamp made outside a checkout names no commit.
    assert.equal(make({ build: { ...STAMP, commit: '' } }).status().current.commit, null)
  })

  it('asks the feed with the machine and with what its stamp says', async () => {
    // The machine's own chips and system, whatever the stamp says the build was made for.
    await make({ platform: 'linux', arch: 'x64' }).check()
    assert.deepEqual(asked, [{ platform: 'linux', arch: 'x64', built_at: STAMP.built_at, compat: '4', commit: COMMIT }])
    // A stamp that could say no number and no commit sends neither.
    asked = []
    await make({ build: { ...STAMP, compat: null, commit: '' } }).check()
    assert.deepEqual(asked, [{ platform: 'darwin', arch: 'arm64', built_at: STAMP.built_at }])
  })

  it('is current when the feed says there is nothing newer', async () => {
    make()
    const status = await updater.check()
    assert.deepEqual([status.state, status.update, status.error, status.checkedAt], ['current', null, null, NOW])
    assert.deepEqual(states(), ['checking', 'current'])
    assert.deepEqual(changes.at(-1), status)
    assert.deepEqual(installer.asked, [])
  })

  it('has the installer fetch a newer build, and is ready once it has come down', async () => {
    make()
    answer = { status: 200, answer: FETCHABLE }
    // The look is answered once the site has answered, not when the build is here.
    const status = await updater.check()
    assert.deepEqual([status.state, status.update, status.error, status.checkedAt], ['downloading', UPDATE, null, NOW])
    assert.deepEqual(installer.asked, [['setFeedURL', { url: FEED }], ['checkForUpdates']])

    installer.emit('update-downloaded', {}, '', 'Ambient Town 0.2.0 (c0ffee5)', new Date(NOW), FETCHABLE.url)
    assert.deepEqual([updater.status().state, updater.status().update, updater.status().error], ['ready', UPDATE, null])
    assert.deepEqual(states(), ['checking', 'downloading', 'ready'])
    // It goes in when the app next quits: nothing here quits or restarts by itself.
    assert.deepEqual(installer.asked.map(([what]) => what), ['setFeedURL', 'checkForUpdates'])
  })

  it('changes nothing by another look once a build is on its way down, or has come', async () => {
    make()
    answer = { status: 200, answer: FETCHABLE }
    await updater.check()
    answer = { status: 204, answer: null }
    assert.equal((await updater.check({ asked: true })).state, 'downloading')
    installer.emit('update-downloaded')
    assert.equal((await updater.check({ asked: true })).state, 'ready')
    assert.equal((await updater.check()).state, 'ready')
    // The feed was asked the once, and the installer was not asked to fetch again.
    assert.equal(asked.length, 1)
    assert.equal(installer.asked.length, 2)
    assert.deepEqual(states(), ['checking', 'downloading', 'ready'])
  })

  it('says where the newer build is when the feed hands no address to fetch it from', async () => {
    make()
    answer = { status: 200, answer: NEWER }
    const status = await updater.check()
    assert.deepEqual([status.state, status.update, status.error, status.checkedAt], ['available', UPDATE, null, NOW])
    assert.deepEqual(installer.asked, [])
  })

  it('never touches the installer in a copy that cannot put a build in', async () => {
    for (const cannot of [
      { build: { ...STAMP, signed: 'ad-hoc' } },
      { build: { ...STAMP, signed: 'none' } },
      { platform: 'linux' },
      { platform: 'win32' },
      { packaged: false },
      { packaged: undefined },
    ]) {
      const { installer: untouched, touched } = untouchable()
      make({ installer: untouched, ...cannot })
      assert.equal(updater.canInstall, false, JSON.stringify(cannot))
      assert.equal(updater.status().canInstall, false)
      // Everything it can be asked, with a feed that offers a build to fetch.
      answer = { status: 200, answer: FETCHABLE }
      updater.start()
      const status = await updater.check({ asked: true })
      assert.deepEqual([status.state, status.update, status.error], ['available', UPDATE, null], JSON.stringify(cannot))
      updater.restart()
      updater.page()
      updater.setAutomatic(false)
      updater.close()
      assert.deepEqual(touched, [], JSON.stringify(cannot))
    }
  })

  it('says the build is on the download page when the installer gives up on it', async () => {
    make()
    answer = { status: 200, answer: FETCHABLE }
    await updater.check()
    installer.emit('error', new Error('Could not get code signature for running application'))
    // In plain words, and nothing of what the installer said.
    assert.deepEqual([updater.status().state, updater.status().update, updater.status().error], ['available', UPDATE, NOT_PUT_IN])
    assert.deepEqual(states(), ['checking', 'downloading', 'available'])

    // A look of the app's own does not start the download again: what stopped it may stop it every time.
    await updater.check()
    assert.deepEqual([updater.status().state, updater.status().update, updater.status().error], ['available', UPDATE, NOT_PUT_IN])
    assert.equal(installer.asked.length, 2)
    // The person asking has it tried again.
    await updater.check({ asked: true })
    assert.deepEqual([updater.status().state, updater.status().error], ['downloading', null])
    assert.equal(installer.asked.length, 4)
    // The installer finding nothing where the feed had just offered something is the same to the person.
    installer.emit('update-not-available')
    assert.deepEqual([updater.status().state, updater.status().error], ['available', NOT_PUT_IN])
  })

  it('has a later build fetched by itself though the installer gave up on the one before', async () => {
    make()
    answer = { status: 200, answer: FETCHABLE }
    await updater.check()
    installer.emit('error', new Error('The network connection was lost'))
    await updater.check()
    assert.deepEqual([updater.status().state, installer.asked.length], ['available', 2])

    // Another build is another try: what stopped the first one says nothing of this one.
    const later = { ...FETCHABLE, version: '0.3.0', commit: 'decade54f0165015c1358705dab446e733e3f907', published_at: '2026-10-16T08:00:00Z' }
    answer = { status: 200, answer: later }
    await updater.check()
    assert.deepEqual([updater.status().state, updater.status().update.version, updater.status().error], ['downloading', '0.3.0', null])
    assert.equal(installer.asked.length, 4)
  })

  it('says the same when the installer cannot be asked at all, or fails once the build was here', async () => {
    installer.setFeedURL = () => {
      throw new Error('Update feed URL is not set')
    }
    make()
    answer = { status: 200, answer: FETCHABLE }
    assert.deepEqual([(await updater.check()).state, updater.status().error], ['available', NOT_PUT_IN])

    installer = new Installer()
    make()
    await updater.check()
    installer.emit('update-downloaded')
    installer.emit('error', new Error('No update available, can’t quit and install'))
    assert.deepEqual([updater.status().state, updater.status().error], ['available', NOT_PUT_IN])
  })

  it('takes no word from the installer for anything while it has asked nothing of it', () => {
    make()
    installer.emit('update-downloaded')
    installer.emit('update-not-available')
    installer.emit('error', new Error('Something of its own'))
    assert.equal(updater.status().state, 'idle')
    assert.deepEqual(changes, [])
  })

  it('joins a look that is under way', async () => {
    let release
    answer = () => new Promise((resolve) => (release = resolve))
    make()
    const first = updater.check()
    const second = updater.check()
    assert.equal(updater.status().state, 'checking')
    await new Promise((resolve) => setImmediate(resolve))
    release({ status: 200, answer: NEWER })
    assert.deepEqual(await first, await second)
    assert.equal((await first).state, 'available')
    assert.equal(asked.length, 1)
    assert.deepEqual(states(), ['checking', 'available'])
  })

  it('leaves things as they were when the site cannot be reached, and says so only to a person who asked', async () => {
    make()
    answer = { status: 0, answer: null }
    // By itself: nothing is said, the app may be off the network for a while.
    assert.deepEqual([(await updater.check()).state, updater.status().error, updater.status().checkedAt], ['idle', null, null])
    assert.deepEqual([(await updater.check({ asked: true })).state, updater.status().error], ['idle', 'account.example could not be reached.'])
    assert.equal(updater.status().checkedAt, null)

    // A newer build that was known stays known, and the next look that gets through says no more of the last.
    answer = { status: 200, answer: NEWER }
    assert.deepEqual([(await updater.check()).state, updater.status().error], ['available', null])
    answer = { status: 0, answer: null }
    assert.deepEqual([(await updater.check()).state, updater.status().update, updater.status().error], ['available', UPDATE, null])
    assert.deepEqual([(await updater.check({ asked: true })).state, updater.status().update], ['available', UPDATE])
    assert.equal(updater.status().error, 'account.example could not be reached.')
    // What a look by itself cannot better, it leaves said.
    assert.equal((await updater.check()).error, 'account.example could not be reached.')
    assert.equal(updater.status().checkedAt, NOW)
  })

  it('says so to a person who asked while a look of the app’s own was under way', async () => {
    let release
    answer = () => new Promise((resolve) => (release = resolve))
    make()
    const byItself = updater.check()
    const asking = updater.check({ asked: true })
    await new Promise((resolve) => setImmediate(resolve))
    release({ status: 0, answer: null })
    await byItself
    assert.equal((await asking).error, 'account.example could not be reached.')
    // And the next look by itself is again one nobody asked for.
    answer = { status: 204, answer: null }
    await updater.check()
    answer = { status: 0, answer: null }
    assert.equal((await updater.check()).error, null)
  })

  it('takes an answer that is neither “nothing newer” nor a newer build for no answer', async () => {
    make()
    const failed = async (said) => {
      answer = said
      const status = await updater.check({ asked: true })
      assert.equal(status.state, 'idle', JSON.stringify(said))
      assert.equal(status.checkedAt, null)
      return status.error
    }
    assert.equal(await failed({ status: 500, answer: null }), 'account.example answered 500.')
    assert.equal(await failed({ status: 401, answer: { error: 'Sign in.' } }), 'account.example answered 401.')
    // A 200 that names no build: a network's own sign-in page, or a site that says something else there.
    for (const said of [null, '<html></html>', [], {}, { version: 2 }, { version: '' }, { page: `${SERVER}/download` }]) {
      assert.equal(await failed({ status: 200, answer: said }), 'account.example did not say whether there is a newer build.', JSON.stringify(said))
    }
    // A request that fell over, and one that answered nothing a status could be read from.
    assert.equal(
      await failed(() => {
        throw new Error('fetch failed')
      }),
      'account.example could not be reached.',
    )
    for (const said of [undefined, null, {}, { status: '204' }]) {
      assert.equal(await failed(said), 'account.example could not be reached.', JSON.stringify(said))
    }
    assert.deepEqual(installer.asked, [])
  })

  it('uses an address the feed gives only when it is the server’s own', async () => {
    const elsewhere = [
      'https://elsewhere.example/desktop_update?pass=made-up-pass',
      // The same name over another scheme or port, and one that only begins as the server's does.
      'http://account.example/desktop_update',
      'https://account.example:8443/desktop_update',
      'https://account.example.elsewhere.example/desktop_update',
      'https://account.example@elsewhere.example/desktop_update',
      '/desktop_update',
      'javascript:alert(1)',
      'file:///Applications',
      '',
      7,
      null,
      undefined,
    ]
    for (const address of elsewhere) {
      // A feed that is not the server's is not handed to the installer, and neither is one whose archive is somewhere else.
      for (const said of [{ ...FETCHABLE, feed: address }, { ...FETCHABLE, url: address }]) {
        make()
        answer = { status: 200, answer: said }
        const status = await updater.check()
        assert.deepEqual([status.state, status.error], ['available', null], String(address))
        assert.deepEqual(installer.asked, [], String(address))
      }
      // And a page that is not the server's is not one to open: the site's download page is.
      make()
      answer = { status: 200, answer: { ...NEWER, page: address } }
      assert.equal((await updater.check()).update.page, `${SERVER}/download`, String(address))
      updater.page()
      assert.equal(opened.at(-1), `${SERVER}/download`, String(address))
    }
    // The server's own, however it is written, is used.
    make()
    answer = { status: 200, answer: { ...NEWER, page: 'https://ACCOUNT.example:443/download/mac?from=app' } }
    assert.equal((await updater.check()).update.page, `${SERVER}/download/mac?from=app`)
  })

  it('tells the page of a newer build what it names by name, each thing as the kind it is', async () => {
    make()
    answer = { status: 200, answer: { version: '0.2.0', commit: 'not a commit', published_at: 20261014, needed: 'yes', notes: '<b>new</b>', token: 'nobody’s' } }
    assert.deepEqual((await updater.check()).update, { version: '0.2.0', commit: null, publishedAt: null, page: `${SERVER}/download`, needed: false })
    // A copy that no longer pairs with the site is told so.
    make()
    answer = { status: 200, answer: { ...NEWER, needed: true } }
    assert.deepEqual((await updater.check()).update, { ...UPDATE, needed: true })
  })

  it('lets a build that came down while it was looking stand', async () => {
    make()
    answer = { status: 200, answer: FETCHABLE }
    await updater.check()
    installer.emit('error', new Error('The network connection was lost'))
    // Looking again, and the installer has the build after all before the site has answered.
    let release
    answer = () => new Promise((resolve) => (release = resolve))
    const looking = updater.check()
    await new Promise((resolve) => setImmediate(resolve))
    installer.emit('update-downloaded')
    release({ status: 204, answer: null })
    assert.deepEqual([(await looking).state, updater.status().update, updater.status().error], ['ready', UPDATE, null])
    assert.equal(installer.asked.length, 2)
  })

  it('tells of a change once, and of nothing that is none', async () => {
    make()
    await updater.check()
    await updater.check()
    // Looking and finding the same again is two changes: it was looking, and it is as it was.
    assert.deepEqual(states(), ['checking', 'current', 'checking', 'current'])
    changes = []
    updater.setAutomatic(true)
    updater.restart()
    updater.page()
    updater.start()
    updater.close()
    assert.deepEqual(changes, [])
  })
})

describe('restarting into a newer build', () => {
  it('is done only once the build has come down, and only when asked', async () => {
    make()
    assert.equal(updater.restart().state, 'idle')
    answer = { status: 200, answer: NEWER }
    await updater.check()
    assert.equal(updater.restart().state, 'available')
    answer = { status: 200, answer: FETCHABLE }
    await updater.check()
    assert.equal(updater.restart().state, 'downloading')
    assert.equal(installer.asked.some(([what]) => what === 'quitAndInstall'), false)

    installer.emit('update-downloaded')
    // Ready, and still nothing quits until the person says so.
    assert.equal(installer.asked.some(([what]) => what === 'quitAndInstall'), false)
    assert.equal(updater.restart().state, 'ready')
    assert.deepEqual(installer.asked.at(-1), ['quitAndInstall'])
    assert.equal(installer.asked.filter(([what]) => what === 'quitAndInstall').length, 1)
  })

  it('says why nothing happened when the page would not let its window go, and restarts when asked again', async () => {
    make()
    // Nothing to hold while no build has come down.
    updater.restartHeld()
    assert.equal(updater.status().error, null)

    answer = { status: 200, answer: FETCHABLE }
    await updater.check()
    installer.emit('update-downloaded')
    updater.restart()
    updater.restartHeld()
    assert.deepEqual([updater.status().state, updater.status().error], ['ready', RESTART_HELD])
    // The build is still here: the next press asks the installer again, and what the last one came to is gone.
    assert.deepEqual([updater.restart().state, updater.status().error], ['ready', null])
    assert.equal(installer.asked.filter(([what]) => what === 'quitAndInstall').length, 2)
  })

  it('says the build is on the download page when the installer will not', async () => {
    installer.quitAndInstall = () => {
      throw new Error('No update available, can’t quit and install')
    }
    make()
    answer = { status: 200, answer: FETCHABLE }
    await updater.check()
    installer.emit('update-downloaded')
    assert.deepEqual([updater.restart().state, updater.status().error], ['available', NOT_PUT_IN])
  })
})

describe('the page a newer build is downloaded from', () => {
  it('is opened in the browser: the one the feed named, or the download page when no newer build is known', async () => {
    make()
    assert.equal(updater.page().state, 'idle')
    assert.deepEqual(opened, [`${SERVER}/download`])
    answer = { status: 200, answer: { ...NEWER, page: `${SERVER}/download?build=13` } }
    await updater.check()
    updater.page()
    assert.deepEqual(opened, [`${SERVER}/download`, `${SERVER}/download?build=13`])
  })

  it('answers the page whether or not there is a browser to open it', async () => {
    make({
      open: () => {
        throw new Error('No browser')
      },
    })
    assert.equal(updater.page().state, 'idle')
    make({ open: () => Promise.reject(new Error('No browser')) })
    assert.equal(updater.page().state, 'idle')
    // Nothing is left to fall over later.
    await new Promise((resolve) => setImmediate(resolve))
  })

  it('is the app’s own server’s when it is told of no server that is one', () => {
    make({ server: 'not an address' })
    updater.page()
    make({ server: undefined })
    updater.page()
    assert.deepEqual(opened, ['https://ambient.town/download', 'https://ambient.town/download'])
  })
})

describe('whether the app looks by itself', () => {
  const kept = () => JSON.parse(readFileSync(join(dir, UPDATES_FILE), 'utf8'))

  it('is on until the person says otherwise, and is kept for the next launch', () => {
    make()
    assert.equal(updater.status().automatic, true)
    // Nothing is written down for a choice nobody made.
    assert.equal(existsSync(join(dir, UPDATES_FILE)), false)

    assert.equal(updater.setAutomatic(false).automatic, false)
    assert.deepEqual(kept(), { version: 1, automatic: false })
    assert.deepEqual(changes.map((status) => status.automatic), [false])
    // Written whole: nothing else is left in the app's folder.
    assert.deepEqual(readdirSync(dir), [UPDATES_FILE])
    assert.equal(make().status().automatic, false)

    assert.equal(updater.setAutomatic(true).automatic, true)
    assert.deepEqual(kept(), { version: 1, automatic: true })
    assert.equal(make().status().automatic, true)
    // Only "on" is on.
    assert.equal(updater.setAutomatic('yes').automatic, false)
  })

  it('is on when what was kept cannot be read, and holds until the app closes when it cannot be kept', () => {
    writeFileSync(join(dir, UPDATES_FILE), '{ not json')
    assert.equal(make().status().automatic, true)
    writeFileSync(join(dir, UPDATES_FILE), JSON.stringify({ automatic: 'no' }))
    assert.equal(make().status().automatic, true)

    // The app's own folder is where a file is: nothing can be written there.
    const nowhere = join(dir, 'a-file')
    writeFileSync(nowhere, '')
    make({ dir: join(nowhere, 'app') })
    assert.equal(updater.setAutomatic(false).automatic, false)
    assert.equal(updater.status().automatic, false)
  })

  it('looks a little after the app has started and then every six hours, with timers that keep no app open', async () => {
    make()
    assert.deepEqual(timers, [])
    updater.start()
    assert.deepEqual(
      timers.map(({ kind, ms, unrefd, cleared }) => ({ kind, ms, unrefd, cleared })),
      [
        { kind: 'once', ms: 20_000, unrefd: true, cleared: false },
        { kind: 'every', ms: 6 * 60 * 60 * 1000, unrefd: true, cleared: false },
      ],
    )
    assert.deepEqual(asked, [])

    // Each is a look nobody asked for: one that fails says nothing.
    answer = { status: 0, answer: null }
    timers[0].run()
    await updater.check()
    assert.deepEqual([asked.length, updater.status().state, updater.status().error], [1, 'idle', null])
    answer = { status: 200, answer: NEWER }
    timers[1].run()
    await updater.check()
    assert.deepEqual([asked.length, updater.status().state], [2, 'available'])
  })

  it('sets no timer while it is off, stops them when it is switched off and starts them when it is switched on', () => {
    mkdirSync(dir, { recursive: true })
    writeFileSync(join(dir, UPDATES_FILE), JSON.stringify({ version: 1, automatic: false }))
    make()
    updater.start()
    assert.deepEqual(timers, [])

    updater.setAutomatic(true)
    assert.deepEqual(waiting().map(({ kind, ms }) => [kind, ms]), [['once', 20_000], ['every', 21_600_000]])
    updater.setAutomatic(false)
    assert.deepEqual(waiting(), [])
    assert.equal(timers.length, 2)

    // Switched on before the app is up, the looks wait for it to be.
    make()
    updater.setAutomatic(true)
    assert.equal(timers.length, 2)
    updater.start()
    assert.equal(waiting().length, 2)
  })

  it('looks no more once the app is closing', () => {
    make()
    updater.start()
    updater.close()
    assert.deepEqual(waiting(), [])
    // And a choice made after that starts nothing again.
    updater.setAutomatic(false)
    updater.setAutomatic(true)
    assert.deepEqual(waiting(), [])
  })

  it('goes by the system’s own clock when it is handed none', async () => {
    make({ timers: undefined, firstMs: 5, everyMs: 3_600_000 })
    updater.start()
    for (let tries = 0; asked.length === 0; tries += 1) {
      assert.ok(tries < 200, 'the app never looked by itself')
      await new Promise((resolve) => setTimeout(resolve, 10))
    }
    assert.equal(asked.length, 1)
  })
})
