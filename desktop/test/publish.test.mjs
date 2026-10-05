// Publishing the packaged app, against a stand-in for the Rails app on this
// machine: nothing here reaches a real server, the "disk images" are a few
// thousand made-up bytes, and the password and tokens are made up.

import assert from 'node:assert/strict'
import { execFile } from 'node:child_process'
import { createHash, randomBytes } from 'node:crypto'
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { after, afterEach, before, beforeEach, describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'

import { Account } from '../account.mjs'
import {
  BUILD_MANIFEST,
  PublishError,
  SLICE_BYTES,
  accountFolders,
  archOf,
  builtFile,
  gitCommit,
  keptSignIn,
  manifestFor,
  progressLine,
  publishBuild,
  readBuildManifest,
  sha256Of,
  signIn,
  signOut,
  writeBuildManifest,
} from '../publish.mjs'

const desktop = join(dirname(fileURLToPath(import.meta.url)), '..')
const PROGRAM = join(desktop, 'publish.mjs')

const OWNER = 'owner@example.com'
const SOMEONE = 'someone@example.com'
const PASSWORD = 'made-up-password'
const DMG = 'Ambient-Town-mac-universal.dmg'
const MANIFEST = { version: '0.1.0', commit: 'c'.repeat(40), arch: 'universal', notarized: false }

const NOT_SIGNED_IN = 'Sign in to save sessions and open them again.'
const OWNER_ONLY = "Only the owner's account can publish the app."
const NOT_THE_FILE = 'The bytes that arrived are not the file that was announced, so the server has thrown them away. Publish it again.'

const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex')

/**
 * A server that keeps one build as the Rails app does: a file is announced
 * with a form, its bytes follow in slices at their offsets, and the last
 * slice publishes it when the whole is the file that was announced.
 */
function standIn() {
  const state = {
    /** Who each token is. */
    tokens: new Map(),
    builds: new Map(),
    asked: [],
    /** Things to go wrong, one for each slice that arrives, first first. */
    faults: [],
    /** Run once before the next slice is looked at: another run getting in between. */
    beforeSlice: null,
  }
  let issued = 0
  let made = 0

  const summary = (build) => ({
    id: build.id,
    status: build.published_at ? 'published' : 'receiving',
    filename: build.filename,
    byte_size: build.byte_size,
    bytes_received: build.bytes.length,
    sha256: build.sha256,
    version: build.version,
    commit: build.commit,
    arch: build.arch,
    notarized: build.notarized,
    published_at: build.published_at,
    url: `/desktop_builds/${build.id}`,
  })

  const server = createServer(async (request, response) => {
    const chunks = []
    try {
      for await (const chunk of request) chunks.push(chunk)
    } catch {
      // The sender let go in the middle of a request.
      return
    }
    const body = Buffer.concat(chunks)
    const url = new URL(request.url, 'http://stand-in')
    state.asked.push({ method: request.method, path: request.url, headers: request.headers, body })
    const answer = (status, value) => {
      response.writeHead(status, { 'Content-Type': 'application/json' })
      response.end(value === undefined ? undefined : JSON.stringify(value))
    }

    if (url.pathname === '/device' && request.method === 'POST') {
      const sent = JSON.parse(body.toString())
      if (![OWNER, SOMEONE].includes(sent.email_address) || sent.password !== PASSWORD) {
        return answer(401, { error: 'Try another email address or password.' })
      }
      issued += 1
      const token = `made-up-token-${issued}`
      state.tokens.set(token, sent.email_address)
      return answer(201, { account: { email: sent.email_address }, token })
    }
    const token = /^Bearer (.+)$/.exec(request.headers.authorization ?? '')?.[1]
    if (!token || !state.tokens.has(token)) return answer(401, { error: NOT_SIGNED_IN })
    if (url.pathname === '/device' && request.method === 'GET') return answer(200, { account: { email: state.tokens.get(token) } })
    if (url.pathname === '/device' && request.method === 'DELETE') {
      state.tokens.delete(token)
      response.writeHead(204)
      return response.end()
    }
    if (state.tokens.get(token) !== OWNER) return answer(403, { error: OWNER_ONLY })

    if (url.pathname === '/desktop_builds' && request.method === 'POST') {
      const sent = JSON.parse(body.toString())
      const known = [...state.builds.values()].find((build) => build.sha256 === sent.sha256)
      if (known) return answer(200, summary(known))
      if (!/^[0-9a-f]{64}$/.test(sent.sha256)) return answer(422, { error: 'Sha256 must be the SHA-256 of the file, in hex' })
      if (!['universal', 'arm64', 'x64'].includes(sent.arch)) return answer(422, { error: 'Arch must be universal, arm64 or x64' })
      // A new build takes the place of any that is still arriving.
      for (const [id, build] of state.builds) if (!build.published_at) state.builds.delete(id)
      made += 1
      const build = { ...sent, id: made, bytes: Buffer.alloc(0), published_at: null }
      state.builds.set(build.id, build)
      return answer(201, summary(build))
    }

    const [, id] = /^\/desktop_builds\/(\d+)\/file$/.exec(url.pathname) ?? []
    if (id !== undefined && request.method === 'PUT') {
      state.beforeSlice?.()
      state.beforeSlice = null
      const fault = state.faults.shift()
      // The request never got here.
      if (fault === 'lost') return request.socket.destroy()
      if (fault === 'stumble') return answer(503, { error: 'The server is starting.' })

      const build = state.builds.get(Number(id))
      if (!build) return answer(404, { error: 'That build is not on the server. Publish it again.' })
      const offset = Number(url.searchParams.get('offset'))
      const end = offset + body.length
      const taken = !build.published_at && body.length > 0 && offset === build.bytes.length && end <= build.byte_size
      if (taken) {
        build.bytes = Buffer.concat([build.bytes, fault === 'damaged' ? Buffer.alloc(body.length, 1) : body])
        if (build.bytes.length === build.byte_size) {
          if (sha256(build.bytes) === build.sha256) {
            build.published_at = '2026-10-03T09:00:00Z'
            for (const other of state.builds.keys()) if (other !== build.id) state.builds.delete(other)
          } else {
            state.builds.delete(build.id)
            return answer(422, { error: NOT_THE_FILE })
          }
        }
      }
      // The slice is in, and the answer never got back.
      if (fault === 'answer-lost') return request.socket.destroy()
      if (taken || end <= build.bytes.length) return answer(200, summary(build))
      if (end > build.byte_size) return answer(422, { error: 'That is more than the file that was announced.' })
      return answer(409, {
        error: `The server has ${build.bytes.length} bytes of this file. Carry on from there.`,
        bytes_received: build.bytes.length,
      })
    }
    return answer(404, { error: 'Nothing is there.' })
  })
  return {
    state,
    /** A token as a sign-in would have handed it out. */
    token: (email = OWNER) => {
      issued += 1
      const token = `made-up-token-${issued}`
      state.tokens.set(token, email)
      return token
    },
    /** A build the server already holds some of, as an earlier run would have left it. */
    hold: (bytes, upTo, published = false) => {
      made += 1
      const build = {
        ...MANIFEST,
        id: made,
        filename: DMG,
        byte_size: bytes.length,
        sha256: sha256(bytes),
        bytes: Buffer.from(bytes.subarray(0, upTo)),
        published_at: published ? '2026-10-02T09:00:00Z' : null,
      }
      state.builds.set(build.id, build)
      return build
    },
    start: () => new Promise((done) => server.listen(0, '127.0.0.1', () => done(`http://127.0.0.1:${server.address().port}`))),
    stop: () => new Promise((done) => server.close(done)),
  }
}

let rails
let url
let dir
let token

/** A made-up disk image of so many bytes, in a folder of its own. */
function image(size, name = DMG) {
  const bytes = randomBytes(size)
  const file = join(dir, name)
  writeFileSync(file, bytes)
  return { file, bytes }
}
const slices = () => rails.state.asked.filter((asked) => asked.method === 'PUT')
const offsets = () => slices().map((asked) => Number(new URL(asked.path, url).searchParams.get('offset')))
const lengths = () => slices().map((asked) => asked.body.length)
const published = () => [...rails.state.builds.values()].filter((build) => build.published_at)
/** What every publish here is given, unless it says otherwise. */
const publish = (file, options = {}) =>
  publishBuild({ file, manifest: MANIFEST, server: url, token, sliceBytes: 1000, backoffMs: 1, ...options })

before(async () => {
  rails = standIn()
  url = await rails.start()
})
after(() => rails.stop())
beforeEach(() => {
  dir = mkdtempSync(join(tmpdir(), 'ambient-town-publish-'))
  rails.state.asked.length = 0
  rails.state.faults.length = 0
  rails.state.beforeSlice = null
  rails.state.builds.clear()
  rails.state.tokens.clear()
  token = rails.token()
})
afterEach(() => rmSync(dir, { recursive: true, force: true }))

describe('publishing a file', () => {
  it('announces it, sends it in slices and answers the published build', async () => {
    const { file, bytes } = image(2500)
    const progress = []
    const build = await publish(file, { onProgress: (now) => progress.push(now.sent) })

    assert.equal(build.status, 'published')
    assert.equal(build.bytes_received, 2500)
    assert.equal(build.sha256, sha256(bytes))
    assert.deepEqual(published().map((kept) => kept.bytes.equals(bytes)), [true])

    const [announced, ...sent] = rails.state.asked
    assert.equal(`${announced.method} ${announced.path}`, 'POST /desktop_builds')
    assert.equal(announced.headers['content-type'], 'application/json')
    assert.equal(announced.headers.authorization, `Bearer ${token}`)
    assert.deepEqual(JSON.parse(announced.body.toString()), {
      filename: DMG,
      byte_size: 2500,
      sha256: sha256(bytes),
      version: '0.1.0',
      commit: 'c'.repeat(40),
      arch: 'universal',
      notarized: false,
    })
    assert.deepEqual(
      sent.map((asked) => `${asked.method} ${asked.path}`),
      [0, 1000, 2000].map((offset) => `PUT /desktop_builds/${build.id}/file?offset=${offset}`),
    )
    for (const asked of sent) {
      assert.equal(asked.headers['content-type'], 'application/octet-stream')
      assert.equal(asked.headers.authorization, `Bearer ${token}`)
    }
    assert.deepEqual(lengths(), [1000, 1000, 500])
    assert.deepEqual(progress, [0, 1000, 2000, 2500])
  })

  it('never holds more than a slice of the file at a time', async () => {
    const { file } = image(10_000)
    // What is handed to `fetch` is the whole of what is in memory: one slice, the same buffer each time.
    const handed = []
    await publish(file, {
      sliceBytes: 512,
      fetch: (input, init) => {
        if (init.method === 'PUT') handed.push(init.body)
        return fetch(input, init)
      },
    })
    assert.equal(handed.length, 20)
    assert.equal(Math.max(...handed.map((body) => body.byteLength)), 512)
    assert.equal(new Set(handed.map((body) => body.buffer)).size, 1)
    assert.equal(handed[0].buffer.byteLength < 10_000, true)
    assert.equal(Math.max(...lengths()), 512)
    assert.equal(lengths().reduce((sum, length) => sum + length, 0), 10_000)
  })

  it('sends no slice larger than the server takes, whatever it is asked for', async () => {
    assert.equal(SLICE_BYTES, 8 * 1024 * 1024)
    const { file, bytes } = image(16_000_000 + 5)
    await publish(file, { sliceBytes: Number.MAX_SAFE_INTEGER })
    assert.deepEqual(lengths(), [16_000_000, 5])
    assert.equal(published()[0].bytes.equals(bytes), true)
  })

  it('carries on from the bytes the server holds after a run that was cut off', async () => {
    const { file, bytes } = image(2500)
    const held = rails.hold(bytes, 1200)
    const progress = []
    const build = await publish(file, { onProgress: (now) => progress.push(now.sent) })

    assert.equal(build.id, held.id)
    assert.equal(build.status, 'published')
    assert.deepEqual(offsets(), [1200, 2200])
    assert.deepEqual(lengths(), [1000, 300])
    assert.deepEqual(progress, [1200, 2200, 2500])
    assert.equal(published()[0].bytes.equals(bytes), true)
  })

  it('carries on from where the server says it is when a slice is out of step', async () => {
    const { file, bytes } = image(2500)
    // Another run of the same file gets 700 bytes in after this one announced it.
    rails.state.beforeSlice = () => {
      const [build] = rails.state.builds.values()
      build.bytes = Buffer.from(bytes.subarray(0, 700))
    }
    const progress = []
    const build = await publish(file, { onProgress: (now) => progress.push(now.sent) })

    assert.equal(build.status, 'published')
    assert.deepEqual(offsets(), [0, 700, 1700])
    assert.deepEqual(progress, [0, 700, 1700, 2500])
    assert.equal(published()[0].bytes.equals(bytes), true)
  })

  it('sends nothing when the site has exactly this file already', async () => {
    const { file, bytes } = image(2500)
    const held = rails.hold(bytes, 2500, true)
    const progress = []
    const build = await publish(file, { onProgress: (now) => progress.push(now) })

    assert.equal(build.id, held.id)
    assert.equal(build.status, 'published')
    assert.equal(build.published_at, '2026-10-02T09:00:00Z')
    assert.deepEqual(slices(), [])
    assert.deepEqual(progress, [])
  })

  it('takes the place of the build the site had', async () => {
    const before = image(1500, 'Ambient-Town-mac-arm64.dmg')
    await publish(before.file)
    const { file, bytes } = image(2500)
    await publish(file)
    assert.deepEqual(published().map((kept) => kept.bytes.equals(bytes)), [true])
  })
})

describe('when the network or the server lets go', () => {
  it('sends a slice again when it never arrived, when its answer was lost, and when the server stumbled', async () => {
    const { file, bytes } = image(4500)
    rails.state.faults.push('lost', undefined, 'answer-lost', undefined, 'stumble')
    const build = await publish(file)

    assert.equal(build.status, 'published')
    // The first slice twice, the second twice (it was in the first time), the third twice, then the rest.
    assert.deepEqual(offsets(), [0, 0, 1000, 1000, 2000, 2000, 3000, 4000])
    assert.equal(published()[0].bytes.equals(bytes), true)
  })

  it('gives up with a sentence when the server cannot be reached', async () => {
    const { file } = image(100)
    await assert.rejects(publish(file, { server: 'http://127.0.0.1:9' }), (error) => {
      assert.equal(error instanceof PublishError, true)
      assert.equal(error.message, '127.0.0.1:9 could not be reached.')
      assert.equal(error.status, 0)
      return true
    })
    await assert.rejects(publish(file, { server: 'not an address' }), { message: 'not an address is not the address of a server.' })
  })

  it('gives up when the server never takes a slice', async () => {
    const { file } = image(2500)
    // A server that says the same place over and over.
    const stuck = (input, init) =>
      init.method === 'PUT'
        ? Promise.resolve(Response.json({ error: 'The server has 0 bytes of this file.', bytes_received: 0 }, { status: 409 }))
        : fetch(input, init)
    await assert.rejects(publish(file, { fetch: stuck }), /is not taking the file: it stays at 0 bytes\.$/)
  })

  it('stops when it is told to, and says the next run carries on', async () => {
    const { file } = image(2500)
    const stop = new AbortController()
    await assert.rejects(publish(file, { signal: stop.signal, onProgress: (now) => now.sent === 1000 && stop.abort() }), (error) => {
      assert.equal(error.stopped, true)
      assert.match(error.message, /^Stopped\. Run it again/)
      return true
    })
    assert.deepEqual(offsets(), [0])
    assert.equal((await publish(file)).status, 'published')
    assert.deepEqual(offsets(), [0, 1000, 2000])
  })

  it('says it was stopped, and not that the server answered badly, when the stop comes while an answer is still coming in', async () => {
    const { file } = image(2500)
    const stop = new AbortController()
    // The first slice is there and the head of its answer is back; its body has not been read yet.
    const stoppedMidAnswer = async (input, init) => {
      const response = await fetch(input, init)
      if (init.method === 'PUT') stop.abort()
      return response
    }
    await assert.rejects(publish(file, { fetch: stoppedMidAnswer, signal: stop.signal }), (error) => {
      assert.match(error.message, /^Stopped\. Run it again/)
      assert.equal(error.stopped, true)
      return true
    })
    assert.deepEqual(offsets(), [0])
  })
})

describe('when the server refuses', () => {
  it('says what the server said when nobody is signed in, or the token has ended', async () => {
    const { file } = image(100)
    await assert.rejects(publish(file, { token: 'made-up-token-that-ended' }), (error) => {
      assert.equal(error instanceof PublishError, true)
      assert.deepEqual([error.status, error.message], [401, NOT_SIGNED_IN])
      return true
    })
    assert.deepEqual(slices(), [])
  })

  it('says only the owner may publish', async () => {
    const { file } = image(100)
    await assert.rejects(publish(file, { token: rails.token(SOMEONE) }), (error) => {
      assert.deepEqual([error.status, error.message], [403, OWNER_ONLY])
      return true
    })
    assert.deepEqual(slices(), [])
  })

  it('says which field is wrong', async () => {
    const { file } = image(100)
    await assert.rejects(publish(file, { manifest: { ...MANIFEST, arch: 'ppc' } }), (error) => {
      assert.deepEqual([error.status, error.message], [422, 'Arch must be universal, arm64 or x64'])
      return true
    })
  })

  it('says so when the bytes that arrived are not the file, and the next run starts over', async () => {
    const { file, bytes } = image(2500)
    rails.state.faults.push(undefined, 'damaged')
    await assert.rejects(publish(file), (error) => {
      assert.deepEqual([error.status, error.message], [422, NOT_THE_FILE])
      return true
    })
    assert.deepEqual(published(), [])

    rails.state.asked.length = 0
    const build = await publish(file)
    assert.equal(build.status, 'published')
    assert.deepEqual(offsets(), [0, 1000, 2000])
    assert.equal(published()[0].bytes.equals(bytes), true)
  })

  it('refuses a file with nothing in it before asking anyone', async () => {
    const file = join(dir, DMG)
    writeFileSync(file, '')
    await assert.rejects(publish(file), /is empty\.$/)
    assert.deepEqual(rails.state.asked, [])
  })
})

describe('the build’s manifest', () => {
  it('is written beside the build and read back', () => {
    const dist = join(dir, 'dist')
    const path = writeBuildManifest(dist, {
      file: join(dist, DMG),
      version: '0.1.0',
      commit: 'a'.repeat(40),
      arch: 'universal',
      notarized: true,
      signed: 'developer-id',
      builtAt: new Date('2026-10-03T08:00:00Z'),
    })
    assert.equal(path, join(dist, BUILD_MANIFEST))
    assert.equal(readFileSync(path, 'utf8').endsWith('}\n'), true)
    assert.deepEqual(readBuildManifest(dist), {
      file: DMG,
      version: '0.1.0',
      commit: 'a'.repeat(40),
      arch: 'universal',
      notarized: true,
      signed: 'developer-id',
      built_at: '2026-10-03T08:00:00.000Z',
    })
  })

  it('says a build is notarized only when it was told exactly that, and names no file when none was made', () => {
    writeBuildManifest(dir, { version: '0.1.0', arch: 'x64', notarized: 'yes' })
    const manifest = readBuildManifest(dir)
    assert.deepEqual(
      [manifest.file, manifest.commit, manifest.notarized, manifest.signed],
      [null, '', false, 'none'],
    )
    assert.match(manifest.built_at, /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z$/)
    assert.equal(readBuildManifest(join(dir, 'nowhere')), null)
  })

  it('names the file to publish, and the one disk image stands in where there is no manifest', () => {
    const dist = join(dir, 'dist')
    assert.deepEqual(builtFile(dist), { error: `There is no disk image in ${dist}. Run npm run desktop:package first.` })
    mkdirSync(dist)
    assert.match(builtFile(dist).error, /Run npm run desktop:package first\.$/)

    writeFileSync(join(dist, DMG), 'a')
    assert.deepEqual(builtFile(dist), { file: join(dist, DMG) })
    writeFileSync(join(dist, 'Ambient-Town-mac-arm64.dmg'), 'b')
    assert.equal(builtFile(dist).error, `There are 2 disk images in ${dist}. Name the one to publish.`)

    writeBuildManifest(dist, { file: 'Ambient-Town-mac-arm64.dmg', version: '0.1.0', arch: 'arm64' })
    assert.deepEqual(builtFile(dist), { file: join(dist, 'Ambient-Town-mac-arm64.dmg') })
    // Only the app in a folder was made: there is no file to send.
    rmSync(join(dist, DMG))
    rmSync(join(dist, 'Ambient-Town-mac-arm64.dmg'))
    writeBuildManifest(dist, { version: '0.1.0', arch: 'arm64' })
    assert.match(builtFile(dist).error, /^There is no disk image/)
  })

  it('is what is announced when it names the file, and is worked out when it does not', () => {
    const file = join(dir, DMG)
    writeBuildManifest(dir, { file, version: '0.2.0', commit: 'b'.repeat(40), arch: 'universal', notarized: true, signed: 'developer-id' })
    assert.deepEqual(manifestFor(file), { version: '0.2.0', commit: 'b'.repeat(40), arch: 'universal', notarized: true })

    // Another file than the one the manifest is about: nothing in it is said of this one.
    const other = manifestFor(join(dir, 'Ambient-Town-mac-arm64.dmg'))
    assert.equal(other.version, JSON.parse(readFileSync(join(desktop, 'package.json'), 'utf8')).version)
    assert.equal(other.arch, 'arm64')
    assert.equal(other.notarized, false)
    assert.match(other.commit, /^([0-9a-f]{40})?$/)
    assert.equal(other.commit, gitCommit(desktop))
    // Not a checkout: no commit, and no error.
    assert.equal(manifestFor(join(dir, 'Ambient-Town-mac-x64.dmg'), { repo: dir }).commit, '')
  })

  it('reads the chips from a file’s name', () => {
    assert.equal(archOf('Ambient-Town-mac-universal.dmg'), 'universal')
    assert.equal(archOf('/somewhere/Ambient-Town-mac-arm64.dmg'), 'arm64')
    assert.equal(archOf('Ambient-Town-mac-x64.dmg'), 'x64')
    assert.equal(archOf('Ambient-Town.dmg'), null)
    assert.equal(archOf('Ambient-Town-linux-x64.tar.gz'), 'x64')
  })

  it('works out the SHA-256 of a file from the disk', async () => {
    const { file, bytes } = image(3_000_000)
    assert.equal(await sha256Of(file), sha256(bytes))
  })
})

describe('who is publishing', () => {
  it('looks where the app keeps its sign-in, packaged and from a checkout, on each system', () => {
    assert.deepEqual(accountFolders({ platform: 'darwin', env: {}, home: '/Users/someone' }), [
      join('/Users/someone', 'Library', 'Application Support', 'Ambient Live'),
      join('/Users/someone', 'Library', 'Application Support', 'ambient-live-desktop'),
    ])
    assert.deepEqual(accountFolders({ platform: 'linux', env: {}, home: '/home/someone' }), [
      join('/home/someone', '.config', 'Ambient Live'),
      join('/home/someone', '.config', 'ambient-live-desktop'),
    ])
    assert.deepEqual(accountFolders({ platform: 'linux', env: { XDG_CONFIG_HOME: '/elsewhere' }, home: '/home/someone' })[0], join('/elsewhere', 'Ambient Live'))
    assert.deepEqual(accountFolders({ platform: 'win32', env: { APPDATA: 'C:\\Users\\someone\\AppData\\Roaming' }, home: 'C:\\Users\\someone' }), [
      join('C:\\Users\\someone\\AppData\\Roaming', 'Ambient Live'),
      join('C:\\Users\\someone\\AppData\\Roaming', 'ambient-live-desktop'),
    ])
    assert.equal(accountFolders({ platform: 'win32', env: {}, home: '/home/someone' })[1], join('/home/someone', 'AppData', 'Roaming', 'ambient-live-desktop'))
  })

  it('takes the sign-in the app wrote, for the server it is to and no other', async () => {
    const packaged = join(dir, 'Ambient Live')
    const checkout = join(dir, 'ambient-live-desktop')
    assert.equal(keptSignIn([packaged, checkout], url), null)

    // Written by the app's own code, so the two agree on what the file is.
    await new Account({ dir: checkout, server: url }).signIn(OWNER, PASSWORD)
    const kept = keptSignIn([packaged, checkout], url)
    assert.equal(kept.email, OWNER)
    assert.equal(kept.dir, checkout)
    assert.equal(rails.state.tokens.get(kept.token), OWNER)
    assert.equal(keptSignIn([packaged, checkout], 'https://ambient.town'), null)

    // The packaged app's comes first.
    await new Account({ dir: packaged, server: url }).signIn(SOMEONE, PASSWORD)
    assert.equal(keptSignIn([packaged, checkout], url).email, SOMEONE)
    // Signed out, the file is there without a token.
    await new Account({ dir: packaged, server: url }).signOut()
    assert.equal(keptSignIn([packaged, checkout], url).email, OWNER)
    writeFileSync(join(packaged, 'account.json'), 'not json')
    assert.equal(keptSignIn([packaged], url), null)
  })

  it('signs in as a device with the password, once, and signs that device out again', async () => {
    const signedIn = await signIn({ server: url, email: OWNER, password: PASSWORD })
    assert.equal(signedIn.email, OWNER)
    assert.equal(rails.state.tokens.get(signedIn.token), OWNER)
    const asked = rails.state.asked.at(-1)
    assert.equal(`${asked.method} ${asked.path}`, 'POST /device')
    assert.deepEqual(JSON.parse(asked.body.toString()), { email_address: OWNER, password: PASSWORD })

    assert.equal(await signOut({ server: url, token: signedIn.token }), true)
    assert.equal(rails.state.tokens.has(signedIn.token), false)
    // Again: a token that has ended is signed out, and a server that is not there cannot be told.
    assert.equal(await signOut({ server: url, token: signedIn.token }), true)
    assert.equal(await signOut({ server: 'http://127.0.0.1:9', token: signedIn.token }), false)

    await assert.rejects(signIn({ server: url, email: OWNER, password: 'wrong' }), (error) => {
      assert.deepEqual([error.status, error.message], [401, 'Try another email address or password.'])
      return true
    })
    await assert.rejects(signIn({ server: 'http://127.0.0.1:9', email: OWNER, password: PASSWORD }), {
      message: '127.0.0.1:9 could not be reached.',
    })
  })
})

describe('how much has gone', () => {
  it('is said in megabytes and percent', () => {
    assert.equal(progressLine({ sent: 0, total: 251_300_000 }), 'Sent 0.0 of 251.3 MB (0%)')
    assert.equal(progressLine({ sent: 8_388_608, total: 251_300_000 }), 'Sent 8.4 of 251.3 MB (3%)')
    assert.equal(progressLine({ sent: 251_299_999, total: 251_300_000 }), 'Sent 251.3 of 251.3 MB (99%)')
    assert.equal(progressLine({ sent: 251_300_000, total: 251_300_000 }), 'Sent 251.3 of 251.3 MB (100%)')
  })
})

describe('run as a program', () => {
  /** Runs `node publish.mjs …` with no terminal and a home of its own, and answers how it ended and what it printed. */
  const run = (args, env = {}) =>
    new Promise((done) => {
      execFile(
        process.execPath,
        [PROGRAM, ...args],
        {
          env: {
            ...process.env,
            AMBIENT_LIVE_SERVER: url,
            // The folders the app keeps its sign-in in are looked for under here, and are not there.
            HOME: dir,
            USERPROFILE: dir,
            APPDATA: join(dir, 'AppData'),
            XDG_CONFIG_HOME: join(dir, '.config'),
            ...env,
          },
        },
        (error, stdout, stderr) => done({ code: error ? error.code : 0, stdout, stderr }),
      )
    })
  /** The app, signed in: its folder with `account.json` in it. */
  const appSignedIn = async (email = OWNER) => {
    const folder = join(dir, 'app')
    await new Account({ dir: folder, server: url }).signIn(email, PASSWORD)
    return folder
  }

  it('publishes with the app’s own sign-in, says where the download is, and prints no token', async () => {
    const { file, bytes } = image(40_000)
    const folder = await appSignedIn()
    const { code, stdout, stderr } = await run([file, '--account', folder])

    assert.equal(stderr, '')
    assert.equal(code, 0)
    assert.equal(published()[0].bytes.equals(bytes), true)
    assert.equal(published()[0].filename, DMG)
    assert.equal(published()[0].arch, 'universal')
    assert.equal(published()[0].notarized, false)
    const lines = stdout.trimEnd().split('\n')
    // No manifest beside the file: the version is the desktop package's.
    const { version } = JSON.parse(readFileSync(join(desktop, 'package.json'), 'utf8'))
    assert.equal(lines[0], `Publishing ${DMG} (${version}, universal, 0.0 MB) to ${new URL(url).host} as ${OWNER}.`)
    assert.equal(published()[0].version, version)
    assert.equal(lines.includes('Sent 0.0 of 0.0 MB (100%)'), true)
    assert.equal(lines.includes(`Published ${DMG}.`), true)
    assert.equal(lines.includes(`It can be downloaded at ${url}/download`), true)
    assert.equal(stdout.includes('made-up-token'), false)
    // The app's sign-in is the app's: it still holds afterwards.
    assert.equal(rails.state.tokens.size, 2)

    // Again: the site has it, and nothing is sent.
    rails.state.asked.length = 0
    const again = await run([file, '--account', folder])
    assert.equal(again.code, 0)
    assert.match(again.stdout, /has exactly this file already: nothing was sent\./)
    assert.deepEqual(slices(), [])
  })

  it('announces what the manifest beside the file says of it', async () => {
    const { file } = image(3000)
    writeBuildManifest(dir, { file, version: '0.9.0', commit: 'd'.repeat(40), arch: 'universal', notarized: true, signed: 'developer-id' })
    const { code, stdout } = await run([file, '--account', await appSignedIn()])
    assert.equal(code, 0)
    const [build] = published()
    assert.deepEqual([build.version, build.commit, build.notarized], ['0.9.0', 'd'.repeat(40), true])
    assert.equal(stdout.includes('not notarized'), false)
  })

  it('says how to sign in when the app is not signed in and there is no terminal to ask in', async () => {
    const { file } = image(3000)
    const { code, stdout, stderr } = await run([file])
    assert.equal(code, 1)
    assert.equal(stdout, '')
    assert.match(stderr, /is not signed in to .+\. Sign in in the app \(File, Sign in to .+…\), or run this in a terminal/)
    assert.deepEqual(rails.state.asked, [])

    // A sign-in the server has ended is no sign-in.
    const folder = await appSignedIn()
    rails.state.tokens.clear()
    const ended = await run([file, '--account', folder])
    assert.equal(ended.code, 1)
    assert.match(ended.stderr, /is not signed in to/)
    assert.deepEqual(published(), [])
  })

  it('says only the owner’s account can publish', async () => {
    const { file } = image(3000)
    const { code, stderr } = await run([file, '--account', await appSignedIn(SOMEONE)])
    assert.equal(code, 1)
    assert.equal(stderr.trim(), `Only the owner's account can publish the app, and ${SOMEONE} is not it.`)
    assert.deepEqual(published(), [])
  })

  it('says so when there is no file, and when the server named is no address', async () => {
    const missing = join(dir, 'nothing.dmg')
    const none = await run([missing])
    assert.equal(none.code, 1)
    assert.equal(none.stderr.trim(), `There is no file at ${missing}.`)

    const { file } = image(3000)
    const nowhere = await run([file], { AMBIENT_LIVE_SERVER: 'ambient.town' })
    assert.equal(nowhere.code, 1)
    assert.match(nowhere.stderr, /AMBIENT_LIVE_SERVER is "ambient\.town", which is not the address of a site\./)

    const unnamed = await run([image(10, 'Ambient-Town.dmg').file])
    assert.equal(unnamed.code, 1)
    assert.match(unnamed.stderr, /does not say which chips it is for/)
    assert.deepEqual(rails.state.asked, [])
  })

  it('says so when a folder is named in place of the file, and asks the server nothing', async () => {
    // The folder the packager leaves the app in, beside the disk image: its name says the chips too.
    const folder = join(dir, 'mac-arm64')
    mkdirSync(folder)
    const account = await appSignedIn()
    rails.state.asked.length = 0
    const { code, stdout, stderr } = await run([folder, '--account', account])
    assert.equal(stderr.trim(), `${folder} is a folder, not a disk image.`)
    assert.equal(stdout, '')
    assert.equal(code, 1)
    assert.deepEqual(rails.state.asked, [])
  })
})
