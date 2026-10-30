// Publishing the packaged app, against a stand-in for the Rails app on this
// machine: nothing here reaches a real server, the "disk images" and "update
// archives" are a few thousand made-up bytes, and the password and tokens are
// made up.

import assert from 'node:assert/strict'
import { execFile, execFileSync } from 'node:child_process'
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
  ELECTRON_FUSES,
  KINDS,
  PublishError,
  SLICE_BYTES,
  accountFolders,
  archOf,
  buildVersion,
  builtFile,
  gitCommit,
  gitCommitCount,
  keptSignIn,
  manifestFor,
  packagedFiles,
  progressLine,
  publishBuild,
  readBuildManifest,
  sha256Of,
  signIn,
  signOut,
  stationCompat,
  updateArchiveFor,
  writeBuildManifest,
  writeBuildStamp,
} from '../publish.mjs'

const desktop = join(dirname(fileURLToPath(import.meta.url)), '..')
const PROGRAM = join(desktop, 'publish.mjs')

const OWNER = 'owner@example.com'
const SOMEONE = 'someone@example.com'
const PASSWORD = 'made-up-password'
const DMG = 'Ambient-Town-mac-universal.dmg'
const ZIP = 'Ambient-Town-mac-universal.zip'
const BUILT_AT = '2026-10-12T19:30:00.000Z'
const MANIFEST = { version: '0.1.0', commit: 'c'.repeat(40), arch: 'universal', notarized: false }

const NOT_SIGNED_IN = 'Sign in to save sessions and open them again.'
const OWNER_ONLY = "Only the owner's account can publish the app."
const NOT_THE_FILE = 'The bytes that arrived are not the file that was announced, so the server has thrown them away. Publish it again.'
const NOT_A_DISK_IMAGE = 'Filename must be the name of a .dmg file'
const NOT_AN_ARCHIVE = 'Filename must be the name of a .zip file'

const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex')

/**
 * A server that keeps one build as the Rails app does: a file is announced
 * with a form, its bytes follow in slices at their offsets, and the last
 * slice publishes it when the whole is the file that was announced. It keeps
 * one published file of each kind, the disk image and the update archive.
 */
function standIn() {
  const state = {
    /** Who each token is. */
    tokens: new Map(),
    builds: new Map(),
    asked: [],
    /** False for the site from before it kept an update archive: it knows of disk images alone and reads past `kind`. */
    takesUpdates: true,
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
    kind: build.kind,
    filename: build.filename,
    byte_size: build.byte_size,
    bytes_received: build.bytes.length,
    sha256: build.sha256,
    version: build.version,
    commit: build.commit,
    arch: build.arch,
    notarized: build.notarized,
    built_at: build.built_at ?? null,
    compat: build.compat ?? null,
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
      const kind = state.takesUpdates ? (sent.kind ?? 'image') : 'image'
      if (!KINDS.includes(kind)) return answer(422, { error: 'Kind must be image or update' })
      if (!sent.filename.endsWith(kind === 'update' ? '.zip' : '.dmg')) {
        return answer(422, { error: kind === 'update' ? NOT_AN_ARCHIVE : NOT_A_DISK_IMAGE })
      }
      // A new build takes the place of any of its kind that is still arriving.
      for (const [id, build] of state.builds) if (!build.published_at && build.kind === kind) state.builds.delete(id)
      made += 1
      const build = { ...sent, kind, id: made, bytes: Buffer.alloc(0), published_at: null }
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
            // It takes the place of the published file of its own kind, and leaves the other kind alone.
            for (const [other, kept] of state.builds) if (other !== build.id && kept.kind === build.kind) state.builds.delete(other)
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
    hold: (bytes, upTo, published = false, kind = 'image') => {
      made += 1
      const build = {
        ...MANIFEST,
        id: made,
        kind,
        filename: kind === 'update' ? ZIP : DMG,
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
  rails.state.takesUpdates = true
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
      kind: 'image',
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

describe('the two files of a build', () => {
  /** What `build.json` says of a signed build, as it is handed to a publish. */
  const SIGNED = { ...MANIFEST, notarized: true, built_at: BUILT_AT, compat: 4, signed: 'developer-id' }
  const announcement = () => JSON.parse(rails.state.asked.find((asked) => asked.method === 'POST').body.toString())

  it('says which of the two a file is, when the build was made, its compat and how it is signed', async () => {
    const { file, bytes } = image(2500, ZIP)
    const build = await publish(file, { kind: 'update', manifest: SIGNED })

    assert.deepEqual(announcement(), {
      filename: ZIP,
      byte_size: 2500,
      sha256: sha256(bytes),
      version: '0.1.0',
      commit: 'c'.repeat(40),
      arch: 'universal',
      notarized: true,
      kind: 'update',
      built_at: BUILT_AT,
      compat: 4,
      signed: 'developer-id',
    })
    assert.deepEqual([build.status, build.kind, build.built_at, build.compat], ['published', 'update', BUILT_AT, 4])
    assert.deepEqual(offsets(), [0, 1000, 2000])
  })

  it('is a disk image unless it is said to be the archive', async () => {
    const { file } = image(100)
    const build = await publish(file, { manifest: { ...SIGNED, signed: 'ad-hoc' } })
    assert.equal(build.kind, 'image')
    assert.deepEqual([announcement().kind, announcement().signed], ['image', 'ad-hoc'])
  })

  it('leaves unsaid what the manifest does not say, or says in a way the site has no word for', async () => {
    const { file } = image(100)
    const said = ['filename', 'byte_size', 'sha256', 'version', 'commit', 'arch', 'notarized', 'kind']
    await publish(file, { manifest: { ...MANIFEST, built_at: 'the other day', compat: '4', signed: 'none' } })
    assert.deepEqual(Object.keys(announcement()), said)

    // A time is said the way `build.json` writes one, or not at all: the site reads no other.
    rails.state.asked.length = 0
    rails.state.builds.clear()
    await publish(file, { manifest: { ...MANIFEST, built_at: 'October 12, 2026 19:30:00', compat: 4.5 } })
    assert.deepEqual(Object.keys(announcement()), said)
    rails.state.asked.length = 0
    rails.state.builds.clear()
    await publish(file, { manifest: { ...MANIFEST, built_at: '2026-10-12T21:30:00+02:00' } })
    assert.equal(announcement().built_at, '2026-10-12T21:30:00+02:00')
  })

  it('is kept one of each kind: an image replaces the image, an archive the archive', async () => {
    const first = { dmg: image(1500), zip: image(1200, ZIP) }
    await publish(first.dmg.file)
    await publish(first.zip.file, { kind: 'update' })
    assert.deepEqual(published().map((kept) => kept.kind), ['image', 'update'])

    const next = image(1700, ZIP)
    await publish(next.file, { kind: 'update' })
    assert.deepEqual(
      published().map((kept) => [kept.kind, kept.bytes.length]),
      [['image', 1500], ['update', 1700]],
    )

    const newer = image(2500)
    await publish(newer.file)
    assert.deepEqual(
      published().map((kept) => [kept.kind, kept.bytes.length]).sort(),
      [['image', 2500], ['update', 1700]],
    )
  })

  it('carries on with an archive that was cut off, and leaves an image that is still arriving alone', async () => {
    const dmg = image(3000)
    const arriving = rails.hold(dmg.bytes, 1000)
    const zip = image(2500, ZIP)
    const held = rails.hold(zip.bytes, 1200, false, 'update')

    const build = await publish(zip.file, { kind: 'update' })
    assert.deepEqual([build.id, build.status], [held.id, 'published'])
    assert.deepEqual(offsets(), [1200, 2200])
    // The image is given up only for a newer image.
    assert.equal(rails.state.builds.get(arriving.id).bytes.length, 1000)
  })

  it('sends nothing for an archive the site already has', async () => {
    const { file, bytes } = image(2500, ZIP)
    rails.hold(bytes, 2500, true, 'update')
    assert.equal((await publish(file, { kind: 'update' })).status, 'published')
    assert.deepEqual(slices(), [])
  })

  it('says what the server said when it takes no archive under that name, or none at all yet', async () => {
    const dmg = image(1500)
    await publish(dmg.file)
    const wrong = image(100, 'Ambient-Town-mac-universal.tar')
    await assert.rejects(publish(wrong.file, { kind: 'update' }), (error) => {
      assert.deepEqual([error.status, error.message], [422, NOT_AN_ARCHIVE])
      return true
    })

    // The site from before it kept one: it knows a disk image and nothing else, and keeps the one it has.
    rails.state.takesUpdates = false
    const zip = image(1200, ZIP)
    await assert.rejects(publish(zip.file, { kind: 'update' }), (error) => {
      assert.equal(error instanceof PublishError, true)
      assert.deepEqual([error.status, error.message], [422, NOT_A_DISK_IMAGE])
      return true
    })
    assert.deepEqual(slices().length, 2)
    assert.deepEqual(published().map((kept) => kept.bytes.equals(dmg.bytes)), [true])
  })

  it('is one of the two kinds, or nobody is asked', async () => {
    assert.deepEqual(KINDS, ['image', 'update'])
    const { file } = image(100)
    await assert.rejects(publish(file, { kind: 'patch' }), { message: 'A file is published as image or update, not as patch.' })
    assert.deepEqual(rails.state.asked, [])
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

describe('the version a build carries', () => {
  it('takes the major and the minor from the file and the patch from the number of commits', () => {
    assert.equal(buildVersion('0.1.0', 573), '0.1.573')
    assert.equal(buildVersion('1.4.9', 12), '1.4.12')
    // A build of a later commit is a higher version than the one before it.
    assert.ok(Number(buildVersion('0.1.0', 574).split('.')[2]) > Number(buildVersion('0.1.0', 573).split('.')[2]))
  })

  it('leaves the file’s version as it is where the count or its form says nothing', () => {
    assert.equal(buildVersion('0.1.0', null), '0.1.0')
    assert.equal(buildVersion('0.1.0', 0), '0.1.0')
    assert.equal(buildVersion('0.1.0', 2.5), '0.1.0')
    assert.equal(buildVersion('0.1.0-beta', 5), '0.1.0-beta')
    assert.equal(buildVersion(undefined, 5), '')
  })

  describe('counting a checkout’s commits', () => {
    let folder
    const git = (...args) => execFileSync('git', ['-c', 'user.name=Test', '-c', 'user.email=test@example.com', ...args], { cwd: folder, stdio: 'ignore' })
    beforeEach(() => {
      folder = mkdtempSync(join(tmpdir(), 'ambient-live-count-'))
    })
    afterEach(() => rmSync(folder, { recursive: true, force: true }))

    it('counts the commits that lead to the one it is at', () => {
      git('init', '-q')
      // No commit yet: nothing to count.
      assert.equal(gitCommitCount(folder), null)
      git('commit', '-q', '--allow-empty', '-m', 'one')
      assert.equal(gitCommitCount(folder), 1)
      git('commit', '-q', '--allow-empty', '-m', 'two')
      git('commit', '-q', '--allow-empty', '-m', 'three')
      assert.equal(gitCommitCount(folder), 3)
    })

    it('says nothing of a folder that is not a checkout', () => {
      assert.equal(gitCommitCount(folder), null)
    })

    it('says nothing of a shallow checkout, which would count too few', () => {
      git('init', '-q')
      for (const name of ['one', 'two', 'three']) git('commit', '-q', '--allow-empty', '-m', name)
      const shallow = mkdtempSync(join(tmpdir(), 'ambient-live-shallow-'))
      try {
        execFileSync('git', ['clone', '-q', '--depth', '1', `file://${folder}`, shallow], { stdio: 'ignore' })
        assert.equal(gitCommitCount(shallow), null)
      } finally {
        rmSync(shallow, { recursive: true, force: true })
      }
    })
  })
})

describe('the build’s manifest', () => {
  it('is written beside the build and read back', () => {
    const dist = join(dir, 'dist')
    const path = writeBuildManifest(dist, {
      file: join(dist, DMG),
      updateFile: join(dist, ZIP),
      version: '0.1.0',
      commit: 'a'.repeat(40),
      arch: 'universal',
      platform: 'darwin',
      notarized: true,
      signed: 'developer-id',
      compat: 4,
      builtAt: new Date('2026-10-03T08:00:00Z'),
    })
    assert.equal(path, join(dist, BUILD_MANIFEST))
    assert.equal(readFileSync(path, 'utf8').endsWith('}\n'), true)
    assert.deepEqual(readBuildManifest(dist), {
      file: DMG,
      update_file: ZIP,
      version: '0.1.0',
      commit: 'a'.repeat(40),
      arch: 'universal',
      platform: 'darwin',
      notarized: true,
      signed: 'developer-id',
      compat: 4,
      built_at: '2026-10-03T08:00:00.000Z',
    })
  })

  it('has a stamp to go inside the app that says the same instant, and how the build is being signed', () => {
    const stage = join(dir, 'app')
    const builtAt = new Date(BUILT_AT)
    const facts = { version: '0.1.0', commit: '975fef54f0165015c1358705dab446e733e3f907', arch: 'universal', platform: 'darwin', compat: 4, builtAt }
    const path = writeBuildStamp(stage, { ...facts, signed: 'developer-id' })

    // Beside `main.mjs` in the folder that is packed, under the name the shell looks for.
    assert.equal(path, join(stage, 'build.json'))
    assert.equal(readFileSync(path, 'utf8').endsWith('}\n'), true)
    assert.deepEqual(JSON.parse(readFileSync(path, 'utf8')), {
      version: '0.1.0',
      commit: '975fef54f0165015c1358705dab446e733e3f907',
      arch: 'universal',
      platform: 'darwin',
      signed: 'developer-id',
      compat: 4,
      built_at: BUILT_AT,
    })
    writeBuildManifest(dir, { ...facts, file: DMG, signed: 'developer-id' })
    assert.equal(readBuildManifest(dir).built_at, readBuildManifest(stage).built_at)

    // Outside a checkout, with a page whose number could not be read, on a machine that is no Mac.
    writeBuildStamp(stage, { version: '0.1.0', arch: 'x64', compat: undefined })
    const bare = readBuildManifest(stage)
    assert.deepEqual([bare.commit, bare.platform, bare.signed, bare.compat], ['', process.platform, 'none', null])
    assert.match(bare.built_at, /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z$/)
  })

  it('reads the number stations pair on out of the page’s source, and holds to the real file', () => {
    // The real file, read another way: the line that sets the number, and what follows its `=`.
    const source = readFileSync(join(desktop, '..', 'app', 'frontend', 'station', 'compat.ts'), 'utf8')
    const line = source.split('\n').find((text) => text.startsWith('export const STATION_COMPAT'))
    const real = Number(line.split('=')[1])
    assert.equal(Number.isInteger(real) && real > 0, true)
    assert.equal(stationCompat(), real)

    const file = join(dir, 'compat.ts')
    writeFileSync(file, '// STATION_COMPAT = 9 was the old one\n/** Raised by hand. */\nexport const STATION_COMPAT = 12\n')
    assert.equal(stationCompat(file), 12)
    writeFileSync(file, 'export const STATION_COMPAT: number = 7;\n')
    assert.equal(stationCompat(file), 7)
    // Not a plain number on that line: nothing is said, rather than something wrong.
    writeFileSync(file, 'export const STATION_COMPAT = BASE + 1\n')
    assert.equal(stationCompat(file), null)
    writeFileSync(file, 'export const OTHER = 4\n')
    assert.equal(stationCompat(file), null)
    assert.equal(stationCompat(join(dir, 'nowhere.ts')), null)
  })

  it('tells what the packager made apart by ending, whatever order it lists them in', () => {
    // What electron-builder writes for a zip and a disk image on a Mac, by its sources: the blockmap comes with the zip.
    const out = '/somewhere/dist'
    const dmg = join(out, DMG)
    const zip = join(out, ZIP)
    const blockmap = `${zip}.blockmap`
    for (const made of [[zip, blockmap, dmg], [dmg, blockmap, zip], [blockmap, dmg, zip]]) {
      assert.deepEqual(packagedFiles(made, { platform: 'darwin', developerId: true }), { file: dmg, updateFile: zip, unwanted: [blockmap] })
    }
    // With somewhere to publish to it would write these too.
    const feed = join(out, 'latest-mac.yml')
    assert.deepEqual(packagedFiles([zip, blockmap, feed, dmg, `${dmg}.blockmap`], { platform: 'darwin', developerId: true }), {
      file: dmg,
      updateFile: zip,
      unwanted: [blockmap, feed, `${dmg}.blockmap`],
    })

    // An ad-hoc build is the disk image alone, and a zip that is there all the same is not its update archive.
    assert.deepEqual(packagedFiles([dmg], { platform: 'darwin' }), { file: dmg, updateFile: null, unwanted: [] })
    assert.equal(packagedFiles([zip, dmg], { platform: 'darwin', developerId: false }).updateFile, null)
    // Signed, and the zip did not come out: package.mjs stops on that.
    assert.equal(packagedFiles([dmg], { platform: 'darwin', developerId: true }).updateFile, null)
    // Only the app in a folder.
    assert.deepEqual(packagedFiles([], { platform: 'darwin', developerId: true }), { file: null, updateFile: null, unwanted: [] })

    // Elsewhere the one archive is the build, and nothing updates itself.
    const tar = join(out, 'Ambient-Town-linux-x64.tar.gz')
    assert.deepEqual(packagedFiles([tar], { platform: 'linux', developerId: true }), { file: tar, updateFile: null, unwanted: [] })
    const win = join(out, 'Ambient-Town-win-x64.zip')
    assert.deepEqual(packagedFiles([win], { platform: 'win32' }), { file: win, updateFile: null, unwanted: [] })
  })

  it('turns off the two fuses that let another program run a script as the app, and names no other', () => {
    // `--inspect` is not among them: the launch test drives a packaged app with it (desktop.test.mjs).
    assert.deepEqual(ELECTRON_FUSES, { runAsNode: false, enableNodeOptionsEnvironmentVariable: false })

    // Each is a fuse the packager that is installed knows by that name: it stops a build over one it does not.
    const known = JSON.parse(readFileSync(join(desktop, 'node_modules', 'app-builder-lib', 'scheme.json'), 'utf8')).definitions.FuseOptionsV1
    assert.equal(known.additionalProperties, false)
    for (const fuse of Object.keys(ELECTRON_FUSES)) assert.equal(known.properties[fuse]?.type, 'boolean', fuse)

    // package.mjs builds when it is imported, so it is read here, not run: the packager is handed these.
    assert.match(readFileSync(join(desktop, 'package.mjs'), 'utf8'), /^\s*electronFuses: ELECTRON_FUSES,$/m)
  })

  it('says a build is notarized only when it was told exactly that, and names no file when none was made', () => {
    writeBuildManifest(dir, { version: '0.1.0', arch: 'x64', notarized: 'yes' })
    const manifest = readBuildManifest(dir)
    assert.deepEqual(
      [manifest.file, manifest.update_file, manifest.commit, manifest.notarized, manifest.signed, manifest.compat, manifest.platform],
      [null, null, '', false, 'none', null, process.platform],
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
    const built = { version: '0.2.0', commit: 'b'.repeat(40), arch: 'universal', notarized: true, signed: 'developer-id' }
    writeBuildManifest(dir, { ...built, file, updateFile: join(dir, ZIP), compat: 4, builtAt: new Date(BUILT_AT) })
    assert.deepEqual(manifestFor(file), { ...built, built_at: BUILT_AT, compat: 4 })
    // The archive is the same build, and is announced with the same.
    assert.deepEqual(manifestFor(join(dir, ZIP)), manifestFor(file))

    // A page whose number could not be read, and a `build.json` from before there was more to say.
    writeBuildManifest(dir, { ...built, file, builtAt: new Date(BUILT_AT) })
    assert.deepEqual(manifestFor(file), { ...built, built_at: BUILT_AT })
    writeFileSync(join(dir, BUILD_MANIFEST), JSON.stringify({ file: DMG, version: '0.2.0', commit: 'b'.repeat(40), arch: 'universal', notarized: true }))
    assert.deepEqual(manifestFor(file), { version: '0.2.0', commit: 'b'.repeat(40), arch: 'universal', notarized: true })

    // Another file than the one the manifest is about: nothing in it is said of this one.
    const other = manifestFor(join(dir, 'Ambient-Town-mac-arm64.dmg'))
    assert.deepEqual(Object.keys(other), ['version', 'commit', 'arch', 'notarized'])
    assert.equal(other.version, JSON.parse(readFileSync(join(desktop, 'package.json'), 'utf8')).version)
    assert.equal(other.arch, 'arm64')
    assert.equal(other.notarized, false)
    assert.match(other.commit, /^([0-9a-f]{40})?$/)
    assert.equal(other.commit, gitCommit(desktop))
    // Not a checkout: no commit, and no error.
    assert.equal(manifestFor(join(dir, 'Ambient-Town-mac-x64.dmg'), { repo: dir }).commit, '')
  })

  it('names the update archive that goes with a disk image, for a build signed with a Developer ID alone', () => {
    const file = join(dir, DMG)
    const zip = join(dir, ZIP)
    const built = { file, updateFile: zip, version: '0.2.0', arch: 'universal', signed: 'developer-id' }
    // No `build.json`, so nothing says there is one.
    writeFileSync(zip, 'a')
    assert.equal(updateArchiveFor(file), null)

    writeBuildManifest(dir, built)
    assert.deepEqual(updateArchiveFor(file), { file: zip })
    // Named and not there.
    rmSync(zip)
    assert.deepEqual(updateArchiveFor(file), { missing: ZIP })

    // An ad-hoc build cannot put a newer one in, so a zip beside it is nobody's update.
    writeFileSync(zip, 'a')
    writeBuildManifest(dir, { ...built, signed: 'ad-hoc' })
    assert.equal(updateArchiveFor(file), null)
    writeBuildManifest(dir, { ...built, updateFile: null })
    assert.equal(updateArchiveFor(file), null)
    // The manifest is about another disk image.
    writeBuildManifest(dir, built)
    assert.equal(updateArchiveFor(join(dir, 'Ambient-Town-mac-arm64.dmg')), null)
    // Only a file beside the image is ever named.
    writeFileSync(join(dir, BUILD_MANIFEST), JSON.stringify({ file: DMG, update_file: `../${ZIP}`, signed: 'developer-id' }))
    assert.deepEqual(updateArchiveFor(file), { file: zip })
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

  /** A build folder as package.mjs leaves a signed build: the disk image, the zip of the app, and the `build.json` that names both. */
  const signedBuild = (says = {}) => {
    const dmg = image(40_000)
    const zip = image(30_000, ZIP)
    writeBuildManifest(dir, {
      file: dmg.file,
      updateFile: zip.file,
      version: '0.9.0',
      commit: 'd'.repeat(40),
      arch: 'universal',
      platform: 'darwin',
      notarized: true,
      signed: 'developer-id',
      compat: 4,
      builtAt: new Date(BUILT_AT),
      ...says,
    })
    return { dmg, zip }
  }
  const host = () => new URL(url).host

  it('publishes the disk image and then the update archive of a build signed with a Developer ID', async () => {
    const { dmg, zip } = signedBuild()
    const folder = await appSignedIn()
    const { code, stdout, stderr } = await run([dmg.file, '--account', folder])

    assert.equal(stderr, '')
    assert.equal(code, 0)
    const kept = published()
    assert.deepEqual(kept.map((build) => [build.kind, build.filename]), [['image', DMG], ['update', ZIP]])
    assert.deepEqual(kept.map((build) => build.bytes.equals(build.kind === 'image' ? dmg.bytes : zip.bytes)), [true, true])
    // Both are the one build, and say so.
    for (const build of kept) {
      assert.deepEqual(
        [build.version, build.commit, build.arch, build.notarized, build.built_at, build.compat, build.signed],
        ['0.9.0', 'd'.repeat(40), 'universal', true, BUILT_AT, 4, 'developer-id'],
      )
    }
    assert.deepEqual(stdout.trimEnd().split('\n'), [
      `Publishing ${DMG} (0.9.0, universal, 0.0 MB) to ${host()} as ${OWNER}.`,
      'Sent 0.0 of 0.0 MB (0%)',
      'Sent 0.0 of 0.0 MB (100%)',
      `Published ${DMG}.`,
      `Publishing ${ZIP} (0.0 MB), the archive the app updates itself from.`,
      'Sent 0.0 of 0.0 MB (0%)',
      'Sent 0.0 of 0.0 MB (100%)',
      `Published ${ZIP}.`,
      'Both files are published: the disk image for the download, and the archive the app updates itself from.',
      `It can be downloaded at ${url}/download`,
    ])
    assert.equal(stdout.includes('made-up-token'), false)

    // Again: the site has both, and nothing is sent.
    rails.state.asked.length = 0
    const again = await run([dmg.file, '--account', folder])
    assert.equal(again.code, 0)
    assert.equal(again.stderr, '')
    assert.deepEqual(slices(), [])
    assert.deepEqual(again.stdout.trimEnd().split('\n'), [
      `Publishing ${DMG} (0.9.0, universal, 0.0 MB) to ${host()} as ${OWNER}.`,
      `${host()} has exactly this file already: nothing was sent.`,
      `Publishing ${ZIP} (0.0 MB), the archive the app updates itself from.`,
      `${host()} has exactly this file already: nothing was sent.`,
      'Both files were there already: there was nothing to send.',
      `It can be downloaded at ${url}/download`,
    ])
  })

  it('says the image is published and the archive was refused, and why, at a site that takes no archive yet', async () => {
    const { dmg, zip } = signedBuild()
    const folder = await appSignedIn()
    rails.state.takesUpdates = false
    const { code, stdout, stderr } = await run([dmg.file, '--account', folder])

    assert.equal(code, 1)
    assert.deepEqual(published().map((build) => build.bytes.equals(dmg.bytes)), [true])
    assert.deepEqual(stderr.trimEnd().split('\n'), [
      `The disk image is published. ${host()} refused the update archive: ${NOT_A_DISK_IMAGE}`,
      'If the site does not take update archives yet, that is why. Until one is published the app says where this build is and cannot fetch it by itself. ' +
        'Run this again once the site takes them: only the archive is sent then.',
    ])
    const lines = stdout.trimEnd().split('\n')
    assert.equal(lines.includes(`Published ${DMG}.`), true)
    assert.equal(lines.includes(`Published ${ZIP}.`), false)
    assert.equal(lines.at(-1), `It can be downloaded at ${url}/download`)

    // The site is deployed and takes them: the same command sends the archive alone.
    rails.state.takesUpdates = true
    rails.state.asked.length = 0
    const again = await run([dmg.file, '--account', folder])
    assert.equal(again.code, 0)
    assert.equal(again.stderr, '')
    const archive = published().find((build) => build.kind === 'update')
    assert.equal(archive.bytes.equals(zip.bytes), true)
    assert.deepEqual(slices().map((asked) => new URL(asked.path, url).pathname), [`/desktop_builds/${archive.id}/file`])
    assert.deepEqual(again.stdout.trimEnd().split('\n').slice(1, 2), [`${host()} has exactly this file already: nothing was sent.`])
    assert.match(again.stdout, /\nBoth files are published: /)
  })

  it('sends the disk image alone for an ad-hoc build, and when the archive that is named is not there', async () => {
    // Ad-hoc: a zip that lies beside it is nobody's update.
    const { dmg } = signedBuild({ signed: 'ad-hoc', notarized: false, updateFile: null })
    const folder = await appSignedIn()
    const adhoc = await run([dmg.file, '--account', folder])
    assert.equal(adhoc.code, 0)
    assert.equal(adhoc.stderr, '')
    assert.deepEqual(published().map((build) => [build.kind, build.signed]), [['image', 'ad-hoc']])
    const lines = adhoc.stdout.trimEnd().split('\n')
    assert.deepEqual(lines.slice(-3), [
      'No update archive was sent: only a build signed with a Developer ID has one.',
      `It can be downloaded at ${url}/download`,
      'This build is not notarized: a Mac asks its owner to allow it once. docs/desktop-download.md says how.',
    ])

    // Signed, and its zip has gone from the folder.
    const signed = signedBuild()
    rmSync(signed.zip.file)
    const gone = await run([signed.dmg.file, '--account', folder])
    assert.equal(gone.code, 0)
    assert.deepEqual(published().map((build) => build.kind), ['image'])
    assert.equal(
      gone.stdout.includes(`build.json names the update archive ${ZIP}, and it is not beside the disk image: only the disk image was sent. Build again to have both.`),
      true,
    )
  })

  it('says the image is published when the archive fails for another reason', async () => {
    const { dmg } = signedBuild()
    const folder = await appSignedIn()
    // The archive arrives damaged: the server took its announcement and throws the bytes away.
    rails.state.faults.push(undefined, 'damaged')
    const damaged = await run([dmg.file, '--account', folder])
    assert.equal(damaged.code, 1)
    assert.deepEqual(published().map((build) => build.kind), ['image'])
    assert.deepEqual(damaged.stderr.trimEnd().split('\n'), ['The disk image is published. The update archive is not:', NOT_THE_FILE])

    // The sign-in ends between the two files.
    rails.state.builds.clear()
    rails.state.beforeSlice = () => rails.state.tokens.clear()
    const ended = await run([dmg.file, '--account', folder])
    assert.equal(ended.code, 1)
    const said = ended.stderr.trimEnd().split('\n')
    assert.equal(said[0], 'The disk image is published. The update archive is not:')
    assert.match(said[1], /^The sign-in to .+ has ended\. /)
  })

  it('takes the disk image for the file to name, not the archive', async () => {
    const { zip } = signedBuild()
    const { code, stdout, stderr } = await run([zip.file])
    assert.equal(code, 1)
    assert.equal(stdout, '')
    assert.equal(stderr.trim(), `${zip.file} is an update archive, not a disk image. Name the disk image: the archive its build.json names goes with it.`)
    assert.deepEqual(rails.state.asked, [])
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
