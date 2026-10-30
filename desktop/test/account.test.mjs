// The account, from the desktop app, against a stand-in for the Rails app on
// this machine: nothing here reaches a real server, and the password, the
// tokens and the API keys are made up.

import assert from 'node:assert/strict'
import { existsSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { after, afterEach, before, beforeEach, describe, it } from 'node:test'

import { ACCOUNT_FILE, Account, DEFAULT_SERVER, isAccountAudio, multipart, serverName, serverOrigin } from '../account.mjs'

const EMAIL = 'owner@example.com'
/** What the server says of that account: its address, the name other people see, an id that is not the address, and whether it makes invitations. */
const ACCOUNT = { email: EMAIL, name: 'Sam', id: '5f2a9c0b7d1e4a36', invites: true }
/** What the server says once a share of a piece has ended: piece 7 here. */
const SHARE_ENDED = { error: 'This piece is no longer shared with you.', share: 'ended' }
const PASSWORD = 'made-up-password'
const KEY = 'sk-ant-api03-made-up-for-the-tests-0001'
const OTHER_KEY = 'sk-ant-api03-made-up-for-the-tests-0002'
/** Shaped as a Claude Code login is: the server keeps none of those. */
const LOGIN = 'sk-ant-oat01-made-up-login-token-0003'
/** An export the account keeps, by the id the page gave it, and the audio the server has of it and of a library sound. */
const EXPORT = 'made-up-export-0001'
const AUDIO = Buffer.from(Array.from({ length: 64 }, (_, at) => at))
const NOT_A_KEY = 'A Claude Code login is not an API key. Create an API key in the Claude Console and send that.'

/** A server that answers as the Rails app does for a device, and keeps what it was asked. */
function standIn() {
  const state = {
    tokens: new Set(),
    asked: [],
    // What `/device` says of who is signed in.
    account: { ...ACCOUNT },
    arrangements: [{ id: 1, name: 'Dusk', updated_at: '2026-10-02T21:00:00Z', revision: 0 }],
    published: [{ uid: '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11', title: 'Dusk', status: 'published' }],
    takes: new Map(),
    files: new Map(),
    library: [],
    up: true,
    // The API key the account keeps, whether the server's model is Anthropic's
    // (it keeps no key otherwise), and where it sends a request for the key on to, if anywhere.
    agentKey: null,
    anthropic: true,
    moved: null,
    // What the feed of newer builds says: a newer build, or null for nothing newer. And whether the
    // site is its owner's alone, where the feed is behind the sign-in like everything else.
    newer: null,
    ownerOnly: false,
  }
  let issued = 0
  const server = createServer(async (request, response) => {
    const chunks = []
    for await (const chunk of request) chunks.push(chunk)
    const body = Buffer.concat(chunks)
    state.asked.push({ method: request.method, path: request.url, headers: request.headers, body })
    const answer = (status, value, type = 'application/json') => {
      response.writeHead(status, { 'Content-Type': type })
      response.end(value === null ? undefined : type === 'application/json' ? JSON.stringify(value) : value)
    }
    if (request.url === '/up') return state.up ? answer(200, '<html></html>', 'text/html') : answer(503, '', 'text/html')
    if (request.url === '/device' && request.method === 'POST') {
      const sent = JSON.parse(body.toString())
      if (sent.email_address !== EMAIL || sent.password !== PASSWORD) {
        return answer(401, { error: 'Try another email address or password.' })
      }
      issued += 1
      const token = `made-up-token-${issued}`
      state.tokens.add(token)
      return answer(201, { account: state.account, token })
    }
    const token = /^Bearer (.+)$/.exec(request.headers.authorization ?? '')?.[1]
    // The feed of newer builds answers anyone, signed in or not, unless the site is its owner's alone.
    if (request.url.startsWith('/desktop_update') && request.method === 'GET' && (!state.ownerOnly || state.tokens.has(token))) {
      if (state.newer) return answer(200, state.newer)
      response.writeHead(204)
      return response.end()
    }
    if (!token || !state.tokens.has(token)) return answer(401, { error: 'Sign in to save sessions and open them again.' })
    if (request.url === '/device' && request.method === 'GET') return answer(200, { account: state.account })
    if (request.url === '/device' && request.method === 'DELETE') {
      state.tokens.delete(token)
      response.writeHead(204)
      return response.end()
    }
    if (request.url === '/agent/key') {
      if (state.moved) {
        response.writeHead(307, { Location: state.moved })
        return response.end()
      }
      // Never the key: whose key the agent would ask with, and how the account's own ends.
      const kept = () => ({
        available: state.anthropic,
        model: 'claude-haiku-4-5',
        key: state.anthropic
          ? { source: state.agentKey ? 'account' : 'server', hint: state.agentKey ? `…${state.agentKey.slice(-4)}` : null }
          : null,
      })
      if (request.method === 'GET') return answer(200, kept())
      if (request.method === 'POST') {
        const sent = JSON.parse(body.toString()).api_key
        if (typeof sent !== 'string' || sent.startsWith('sk-ant-oat')) return answer(422, { error: NOT_A_KEY })
        state.agentKey = sent
        return answer(201, kept())
      }
      if (request.method === 'DELETE') {
        state.agentKey = null
        return answer(200, kept())
      }
    }
    // Piece 7 was shared with this account, and that share has ended.
    if (request.url.startsWith('/arrangements/7')) return answer(403, SHARE_ENDED)
    if (request.url === '/arrangements' && request.method === 'GET') return answer(200, { arrangements: state.arrangements })
    if (request.url === '/arrangements' && request.method === 'POST') {
      const saved = { id: 2, name: JSON.parse(body.toString()).name, updated_at: '2026-10-02T22:00:00Z', revision: 0 }
      state.arrangements.unshift(saved)
      return answer(201, saved)
    }
    if (request.url === '/arrangements/1' && request.method === 'PATCH') {
      return answer(409, { error: 'This session was saved from somewhere else since it was opened here.', current: state.arrangements.at(-1) })
    }
    if (request.url === '/takes' && request.method === 'POST') {
      state.takes.set('uploaded', body)
      return answer(201, { uid: 'uploaded' })
    }
    if (request.url === '/takes/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11') {
      return answer(200, Buffer.from([82, 73, 70, 70, 0, 255, 1]), 'audio/wav')
    }
    if (request.url === '/sound_files' && request.method === 'GET') return answer(200, { sound_files: [...state.files.keys()] })
    if (request.url === '/sound_files' && request.method === 'POST') {
      state.files.set('uploaded', body)
      return answer(201, { uid: 'uploaded' })
    }
    if (request.url === '/sound_files/9f86d081884c7d659a2feaa0c55ad015') {
      return answer(200, Buffer.from([0x49, 0x44, 0x33, 0, 255, 1]), 'application/octet-stream')
    }
    // What the account publishes: the server keeps what it was sent, and answers as the Rails app would.
    if (request.url === '/published' && request.method === 'GET') return answer(200, { pieces: state.published })
    if (request.url === '/published' && request.method === 'POST') return answer(201, { uid: 'announced', status: 'receiving' })
    if (request.url === '/soundcloud/uploads' && request.method === 'POST') return answer(201, { uid: 'created', status: 'receiving' })
    if (/^\/((published|soundcloud\/uploads)\/[^/]+\/audio|published\/[^/]+\/piece)\?offset=\d+$/.test(request.url) && request.method === 'PUT') {
      return answer(200, { bytes_received: Number(new URL(request.url, 'http://x').searchParams.get('offset')) + body.length })
    }
    if (/^\/published\/[^/]+$/.test(request.url) && request.method === 'DELETE') return answer(200, { pieces: [] })
    if (request.url.startsWith('/soundcloud/')) return answer(200, { configured: true })
    // The account's library of sounds, and the exports it keeps.
    if (request.url === '/library' && request.method === 'GET') return answer(200, { samples: state.library })
    if (request.url === '/library' && request.method === 'POST') {
      const sample = { id: 12, name: 'Rain', bytes: body.length, type: 'audio/wav', url: '/library/12/audio' }
      state.library = [sample]
      return answer(201, { sample, samples: state.library })
    }
    if (request.url === '/library/12' && request.method === 'DELETE') {
      state.library = []
      return answer(200, { samples: [] })
    }
    if (request.url === '/exports' && request.method === 'GET') return answer(200, { exports: [], limits: {}, used: {} })
    if (request.url === '/exports' && request.method === 'POST') return answer(201, { ...JSON.parse(body.toString()), status: 'receiving', bytes_received: 0 })
    if (request.url === `/exports/${EXPORT}/audio?offset=0` && request.method === 'PUT') {
      return answer(200, { uid: EXPORT, status: 'kept', bytes_received: body.length })
    }
    if (request.url === `/exports/${EXPORT}` && request.method === 'DELETE') return answer(200, { exports: [] })
    // A file the server sends a part of when a part is asked for, slowly enough to be seen arriving.
    if ((request.url === '/library/12/audio' || request.url === `/exports/${EXPORT}/audio`) && request.method === 'GET') {
      const part = /^bytes=(\d+)-(\d+)$/.exec(request.headers.range ?? '')
      const sent = part ? AUDIO.subarray(Number(part[1]), Number(part[2]) + 1) : AUDIO
      response.writeHead(part ? 206 : 200, {
        'Content-Type': 'audio/wav',
        'Content-Length': sent.length,
        'Accept-Ranges': 'bytes',
        'Content-Disposition': 'attachment; filename="Rain.wav"',
        'Set-Cookie': 'not=for-the-page',
        ...(part ? { 'Content-Range': `bytes ${part[1]}-${part[2]}/${AUDIO.length}` } : {}),
      })
      response.write(sent.subarray(0, 4))
      return setTimeout(() => response.end(sent.subarray(4)), 20)
    }
    return answer(404, { error: 'That saved session is gone.' })
  })
  return {
    state,
    start: () => new Promise((done) => server.listen(0, '127.0.0.1', () => done(`http://127.0.0.1:${server.address().port}`))),
    stop: () => new Promise((done) => server.close(done)),
  }
}

let rails
let url
let dir
const make = (options = {}) => new Account({ dir, server: url, device: 'Ambient Town desktop test', ...options })
const text = (answer) => JSON.parse(Buffer.from(answer.body).toString())

before(async () => {
  rails = standIn()
  url = await rails.start()
})
after(() => rails.stop())
beforeEach(() => {
  dir = mkdtempSync(join(tmpdir(), 'ambient-town-account-'))
  rails.state.asked.length = 0
  rails.state.tokens.clear()
  rails.state.account = { ...ACCOUNT }
  rails.state.up = true
  rails.state.library = []
  rails.state.agentKey = null
  rails.state.anthropic = true
  rails.state.moved = null
  rails.state.newer = null
  rails.state.ownerOnly = false
})
afterEach(() => rmSync(dir, { recursive: true, force: true }))

describe('the server', () => {
  it('is named as a person would name it, and is an http address or the app’s own', () => {
    assert.equal(serverName(DEFAULT_SERVER), 'ambient.town')
    assert.equal(serverName('http://localhost:3000'), 'localhost:3000')
    assert.equal(serverOrigin(' https://ambient.town/live?x=1 '), 'https://ambient.town')
    assert.equal(serverOrigin('file:///etc/passwd'), null)
    assert.equal(serverOrigin('ambient.town'), null)
    assert.equal(serverOrigin(undefined), null)
    // Told something that is no address, the app keeps to its own server.
    assert.equal(new Account({ dir, server: 'not an address' }).status().server, 'ambient.town')
    // The page is handed the address too, for a link to the site: an origin, with nothing after the host.
    assert.equal(new Account({ dir, server: 'not an address' }).status().address, 'https://ambient.town')
    assert.equal(new Account({ dir, server: 'https://studio.example/live?x=1' }).status().address, 'https://studio.example')
  })
})

describe('before anyone signs in', () => {
  it('has no account, and offers a sign-in only once the server has answered', async () => {
    const account = make()
    assert.deepEqual(account.status(), { server: new URL(url).host, address: url, available: false, account: null })
    assert.deepEqual(await account.look(), { server: new URL(url).host, address: url, available: true, account: null })
    assert.equal(rails.state.asked[0].path, '/up')
    // Remembered: the next launch offers it without asking again, on the network or off it.
    rails.state.asked.length = 0
    const next = make()
    assert.equal(next.status().available, true)
    await next.look()
    assert.deepEqual(rails.state.asked, [])
  })

  it('offers nothing while the server is not there', async () => {
    rails.state.up = false
    assert.equal((await make().look()).available, false)
    const nowhere = new Account({ dir, server: 'http://127.0.0.1:9' })
    assert.equal((await nowhere.look()).available, false)
    assert.equal(existsSync(join(dir, ACCOUNT_FILE)), false)
  })

  it('answers the page’s requests itself: nobody is signed in', async () => {
    const answer = await make().request({ method: 'GET', path: '/arrangements' })
    assert.equal(answer.status, 401)
    assert.equal(text(answer).error, 'Sign in to save sessions and open them again.')
    assert.deepEqual(rails.state.asked, [])
  })

  it('answers the shell’s questions about the account’s key itself, and sends no key anywhere', async () => {
    const account = make()
    const signIn = { error: 'Sign in to keep an API key with the account.', status: 401 }
    assert.deepEqual(await account.agentKey(), signIn)
    assert.deepEqual(await account.keepAgentKey(KEY), signIn)
    assert.deepEqual(await account.forgetAgentKey(), signIn)
    assert.deepEqual(rails.state.asked, [])
  })
})

describe('signing in', () => {
  it('sends the address and password once, and keeps the token and never the password', async () => {
    const account = make()
    assert.deepEqual(await account.signIn(EMAIL, PASSWORD), { account: ACCOUNT })
    assert.deepEqual(account.status(), { server: new URL(url).host, address: url, available: true, account: ACCOUNT })

    const [asked] = rails.state.asked
    assert.equal(`${asked.method} ${asked.path}`, 'POST /device')
    assert.equal(asked.headers['user-agent'], 'Ambient Town desktop test')
    assert.deepEqual(JSON.parse(asked.body.toString()), { email_address: EMAIL, password: PASSWORD })

    const file = join(dir, ACCOUNT_FILE)
    const kept = readFileSync(file, 'utf8')
    assert.match(JSON.parse(kept).token, /^made-up-token-\d+$/)
    assert.equal(kept.includes(PASSWORD), false)
    if (process.platform !== 'win32') assert.equal(statSync(file).mode & 0o777, 0o600)
    // What the page is told has no token in it.
    assert.equal(JSON.stringify(account.status()).includes('made-up-token'), false)
  })

  it('tells the page four things of who is signed in, and nothing else the server says of them', async () => {
    // A server that says more of an account than the page is to know.
    rails.state.account = { ...ACCOUNT, sessions: 3 }
    const account = make()
    const told = [await account.signIn(EMAIL, PASSWORD), account.status(), await account.look(), make().status()]
    assert.deepEqual(told[0], { account: ACCOUNT })
    for (const status of told.slice(1)) assert.deepEqual(status.account, ACCOUNT)
    // The token is the shell's: in none of it.
    const [token] = rails.state.tokens
    assert.equal(JSON.stringify(told).includes(token), false)
  })

  it('reads a sign-in kept before an account had a name with none, until the server is asked', async () => {
    writeFileSync(
      join(dir, ACCOUNT_FILE),
      JSON.stringify({ version: 1, server: url, seen: true, email: EMAIL, token: 'made-up-token-on-file' }),
    )
    rails.state.tokens.add('made-up-token-on-file')
    const account = make()
    assert.deepEqual(account.status().account, { email: EMAIL, name: null, id: null, invites: false })
    assert.deepEqual((await account.look()).account, ACCOUNT)
    // What the server said is kept: the next launch knows it without asking.
    assert.deepEqual(make().status().account, ACCOUNT)
  })

  it('says no more of the account than the server does, once it is one from before accounts had names', async () => {
    const account = make()
    await account.signIn(EMAIL, PASSWORD)
    rails.state.account = { email: EMAIL }
    assert.deepEqual((await account.look()).account, { email: EMAIL, name: null, id: null, invites: false })
    assert.deepEqual(make().status().account, { email: EMAIL, name: null, id: null, invites: false })
  })

  it('says what the server said about a wrong password, and signs nobody in', async () => {
    const account = make()
    assert.deepEqual(await account.signIn(EMAIL, 'wrong'), {
      error: 'Try another email address or password.',
      status: 401,
    })
    assert.equal(account.status().account, null)
    assert.deepEqual(await account.signIn(EMAIL), { error: 'Give an email address and a password.', status: 422 })
  })

  it('says so when the server cannot be reached', async () => {
    const account = new Account({ dir, server: 'http://127.0.0.1:9' })
    assert.deepEqual(await account.signIn(EMAIL, PASSWORD), { error: '127.0.0.1:9 could not be reached.', status: 0 })
  })

  it('is still signed in at the next launch, and signed out when pointed at another server', async () => {
    await make().signIn(EMAIL, PASSWORD)
    assert.deepEqual(make().status().account, ACCOUNT)
    assert.equal(new Account({ dir, server: 'https://elsewhere.example' }).status().account, null)
  })

  it('finds out at a look that the sign-in was ended somewhere else', async () => {
    const account = make()
    await account.signIn(EMAIL, PASSWORD)
    assert.deepEqual((await account.look()).account, ACCOUNT)
    rails.state.tokens.clear()
    assert.equal((await account.look()).account, null)
    assert.equal(make().status().account, null)
    // Signed out, the sign-in is still offered.
    assert.equal(account.status().available, true)
  })

  it('stays signed in while the server cannot be reached', async () => {
    await make().signIn(EMAIL, PASSWORD)
    writeFileSync(
      join(dir, ACCOUNT_FILE),
      JSON.stringify({ ...JSON.parse(readFileSync(join(dir, ACCOUNT_FILE), 'utf8')), server: 'http://127.0.0.1:9' }),
    )
    const offline = new Account({ dir, server: 'http://127.0.0.1:9' })
    assert.deepEqual((await offline.look()).account, ACCOUNT)
    assert.equal((await offline.request({ method: 'GET', path: '/arrangements' })).status, 0)
    assert.deepEqual(offline.status().account, ACCOUNT)
  })
})

describe('signed in', () => {
  let account
  beforeEach(async () => {
    account = make()
    await account.signIn(EMAIL, PASSWORD)
    rails.state.asked.length = 0
  })

  it('asks the server with the token, and hands the page the answer as it came', async () => {
    const listed = await account.request({ method: 'GET', path: '/arrangements' })
    assert.equal(listed.status, 200)
    assert.match(listed.type, /^application\/json/)
    assert.equal(text(listed).arrangements[0].name, 'Dusk')
    assert.match(rails.state.asked[0].headers.authorization, /^Bearer made-up-token-\d+$/)
    assert.equal(rails.state.tokens.has(rails.state.asked[0].headers.authorization.slice(7)), true)

    const saved = await account.request({ method: 'POST', path: '/arrangements', json: { name: 'Dawn', score: { tracks: [] } } })
    assert.equal(saved.status, 201)
    assert.equal(rails.state.asked[1].headers['content-type'], 'application/json')
    assert.deepEqual(JSON.parse(rails.state.asked[1].body.toString()), { name: 'Dawn', score: { tracks: [] } })

    // A refusal is the page's to read too.
    const refused = await account.request({ method: 'PATCH', path: '/arrangements/1', json: '{"name":"Dusk","revision":0}' })
    assert.equal(refused.status, 409)
    assert.equal(text(refused).current.name, 'Dusk')
    assert.equal(rails.state.asked[2].body.toString(), '{"name":"Dusk","revision":0}')
  })

  it('sends a take’s audio as a form, and brings one back as bytes', async () => {
    const audio = Uint8Array.from([82, 73, 70, 70, 0, 13, 10, 255, 45, 45])
    const sent = await account.request({
      method: 'POST',
      path: '/takes',
      form: { fields: { uid: '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11' }, files: [{ field: 'audio', name: 'take.wav', type: 'audio/wav', bytes: audio }] },
    })
    assert.equal(sent.status, 201)
    const [asked] = rails.state.asked
    const [, boundary] = /^multipart\/form-data; boundary=(.+)$/.exec(asked.headers['content-type'])
    // As a browser's form: read back with the web's own parser.
    const form = await new Response(asked.body, { headers: { 'Content-Type': asked.headers['content-type'] } }).formData()
    assert.equal(form.get('uid'), '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11')
    assert.equal(form.get('audio').name, 'take.wav')
    assert.equal(form.get('audio').type, 'audio/wav')
    assert.deepEqual(new Uint8Array(await form.get('audio').arrayBuffer()), audio)
    assert.ok(boundary.length > 20)

    const fetched = await account.request({ method: 'GET', path: '/takes/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11' })
    assert.equal(fetched.type, 'audio/wav')
    assert.deepEqual(fetched.body, Uint8Array.from([82, 73, 70, 70, 0, 255, 1]))

    // A form of nothing, one whose file has no bytes and one whose field is no text are not sent.
    for (const form of [
      { fields: {} },
      { fields: {}, files: [] },
      { fields: { uid: 'x' }, files: [{ field: 'audio', name: 'take.wav', type: 'audio/wav', bytes: 'RIFF' }] },
      { fields: { uid: { toString: () => 'x' } } },
      { fields: { uid: ['x', 1] } },
    ]) {
      assert.equal((await account.request({ method: 'POST', path: '/takes', form })).status, 422)
    }
    assert.equal(rails.state.asked.length, 2)
  })

  it('sends an audio file as it is, lists the ones the account has, and brings one back as bytes', async () => {
    const uid = '9f86d081884c7d659a2feaa0c55ad015'
    const mp3 = Uint8Array.from([0x49, 0x44, 0x33, 0, 13, 10, 255, 45, 45])
    const sent = await account.request({
      method: 'POST',
      path: '/sound_files',
      form: { fields: { uid }, files: [{ field: 'audio', name: uid, type: 'audio/mpeg', bytes: mp3 }] },
    })
    assert.equal(sent.status, 201)
    const [asked] = rails.state.asked
    const form = await new Response(asked.body, { headers: { 'Content-Type': asked.headers['content-type'] } }).formData()
    assert.equal(form.get('uid'), uid)
    assert.equal(form.get('audio').type, 'audio/mpeg')
    // Byte for byte: an MP3 stays an MP3.
    assert.deepEqual(new Uint8Array(await form.get('audio').arrayBuffer()), mp3)

    assert.deepEqual(text(await account.request({ method: 'GET', path: '/sound_files' })), { sound_files: ['uploaded'] })
    const fetched = await account.request({ method: 'GET', path: `/sound_files/${uid}` })
    assert.equal(fetched.type, 'application/octet-stream')
    assert.deepEqual(fetched.body, Uint8Array.from([0x49, 0x44, 0x33, 0, 255, 1]))
    // One the page worked out without a hash, and a second sound of the same audio kept as a take.
    assert.equal((await account.request({ method: 'GET', path: '/sound_files/crc-0a1b2c3d-4f00' })).status, 404)
    assert.equal((await account.request({ method: 'GET', path: `/takes/${uid}-2` })).status, 404)
  })

  it('asks for a piece’s shares, its copy and its audio, the account’s name and the invitations, and for nothing beside each', async () => {
    const take = '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'
    const file = '9f86d081884c7d659a2feaa0c55ad015'
    // Each with the paths beside it that are not asked for: an id that is not all digits, a uid that is no uid.
    const asks = [
      ['GET', '/arrangements/1/shares', '/arrangements/1a/shares'],
      ['POST', '/arrangements/1/shares', '/arrangements/1a/shares'],
      ['DELETE', '/arrangements/1/shares/2', '/arrangements/1a/shares/2', '/arrangements/1/shares/2a'],
      ['DELETE', '/arrangements/1/shares/mine', '/arrangements/1a/shares/mine'],
      ['POST', '/arrangements/1/copy', '/arrangements/1a/copy'],
      ['GET', '/arrangements/1/takes', '/arrangements/1a/takes'],
      ['POST', '/arrangements/1/takes', '/arrangements/1a/takes'],
      ['GET', `/arrangements/1/takes/${take}`, `/arrangements/1a/takes/${take}`, '/arrangements/1/takes/0B0E7F52'],
      ['GET', '/arrangements/1/sound_files', '/arrangements/1a/sound_files'],
      ['POST', '/arrangements/1/sound_files', '/arrangements/1a/sound_files'],
      ['GET', `/arrangements/1/sound_files/${file}`, `/arrangements/1a/sound_files/${file}`, '/arrangements/1/sound_files/9F86D081'],
      ['PATCH', '/account'],
      ['GET', '/invitations'],
      ['POST', '/invitations'],
      ['DELETE', '/invitations/3', '/invitations/3a'],
    ]

    for (const [method, path] of asks) await account.request({ method, path })
    assert.deepEqual(
      rails.state.asked.map(({ method, path }) => `${method} ${path}`),
      asks.map(([method, path]) => `${method} ${path}`),
    )
    const [token] = rails.state.tokens
    for (const asked of rails.state.asked) assert.equal(asked.headers.authorization, `Bearer ${token}`, `${asked.method} ${asked.path}`)

    rails.state.asked.length = 0
    for (const [method, path, ...beside] of asks) {
      // With a query, with a slash after it, and with a segment more, which is no uid so that it is none after a list of takes either.
      for (const other of [`${path}?x=1`, `${path}/`, `${path}/x.wav`, ...beside]) {
        const answer = await account.request({ method, path: other })
        assert.equal(answer.status, 403, `${method} ${other}`)
        assert.equal(text(answer).error, 'The app does not ask the account for that.', `${method} ${other}`)
      }
    }
    assert.deepEqual(rails.state.asked, [])
  })

  it('asks for the account’s published pieces and its SoundCloud, and for nothing beside each', async () => {
    const uid = '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'
    // Each with the paths beside it that are not asked for: a uid that is no uid, an offset that is no count.
    const asks = [
      // Which pieces are the visitor's own is the Square's pages' to ask, in a browser.
      ['GET', '/published', '/published/mine'],
      ['POST', '/published'],
      ['PUT', `/published/${uid}/audio?offset=0`, `/published/${uid}/audio?offset=`, `/published/a b/audio?offset=0`, `/published/${uid}/audio?offset=1e3`],
      ['PUT', `/published/${uid}/audio?offset=8388608`],
      // The file of a playable piece that has audio beside it, which then goes to the address above.
      ['PUT', `/published/${uid}/piece?offset=0`, `/published/${uid}/piece?offset=`, `/published/${uid}/piece`, `/published/${uid}/cover?offset=0`],
      ['PUT', `/published/${uid}/piece?offset=8388608`],
      ['DELETE', `/published/${uid}`, '/published/short', `/published/${uid}%2Faudio`],
      ['GET', '/soundcloud/connection'],
      ['DELETE', '/soundcloud/connection'],
      ['POST', '/soundcloud/draft'],
      ['POST', '/soundcloud/uploads'],
      ['GET', `/soundcloud/uploads/${uid}`, '/soundcloud/uploads/short'],
      ['PUT', `/soundcloud/uploads/${uid}/audio?offset=0`, `/soundcloud/uploads/${uid}/audio?offset=x`],
      ['POST', `/soundcloud/uploads/${uid}/retry`, `/soundcloud/uploads/short/retry`],
    ]
    const slice = Uint8Array.from([1])
    for (const [method, path] of asks) await account.request({ method, path, ...(method === 'PUT' ? { bytes: slice } : {}) })
    assert.deepEqual(
      rails.state.asked.map(({ method, path }) => `${method} ${path}`),
      asks.map(([method, path]) => `${method} ${path}`),
    )
    const [token] = rails.state.tokens
    for (const asked of rails.state.asked) assert.equal(asked.headers.authorization, `Bearer ${token}`, `${asked.method} ${asked.path}`)

    rails.state.asked.length = 0
    for (const [method, path, ...beside] of asks) {
      // With something after it, with a slash after it, and with a segment more.
      for (const other of [`${path}&x=1`, `${path}#x`, `${path}/`, `${path}/x`, ...beside]) {
        const answer = await account.request({ method, path: other, bytes: slice })
        assert.equal(answer.status, 403, `${method} ${other}`)
        assert.equal(text(answer).error, 'The app does not ask the account for that.', `${method} ${other}`)
      }
    }
    assert.deepEqual(rails.state.asked, [])
  })

  it('announces a piece as a form with its lists and both covers, and sends its audio as the bytes they are', async () => {
    const uid = '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'
    const cover = Uint8Array.from([0xff, 0xd8, 0, 13, 10, 45, 45, 1])
    const small = Uint8Array.from([0xff, 0xd8, 2])
    const announced = await account.request({
      method: 'POST',
      path: '/published',
      form: {
        fields: { uid, kind: 'audio', title: 'Dusk, “again”', 'tags[]': ['ambient', 'rain'], 'wave[]': ['0', '50', '100'], byte_size: '9' },
        files: [
          { field: 'cover', name: 'cover.jpg', type: 'image/jpeg', bytes: cover },
          { field: 'cover_small', name: 'cover-small.jpg', type: 'image/jpeg', bytes: small },
        ],
      },
    })
    assert.equal(announced.status, 201)
    const [asked] = rails.state.asked
    // As a browser's form: read back with the web's own parser.
    const form = await new Response(asked.body, { headers: { 'Content-Type': asked.headers['content-type'] } }).formData()
    assert.equal(form.get('title'), 'Dusk, “again”')
    assert.deepEqual(form.getAll('tags[]'), ['ambient', 'rain'])
    assert.deepEqual(form.getAll('wave[]'), ['0', '50', '100'])
    assert.equal(form.get('cover').type, 'image/jpeg')
    assert.deepEqual(new Uint8Array(await form.get('cover').arrayBuffer()), cover)
    assert.equal(form.get('cover_small').name, 'cover-small.jpg')
    assert.deepEqual(new Uint8Array(await form.get('cover_small').arrayBuffer()), small)

    // A form of fields alone, as a piece with no cover and an upload's are.
    rails.state.asked.length = 0
    const plain = await account.request({ method: 'POST', path: '/soundcloud/uploads', form: { fields: { uid, 'tags[]': 'ambient' }, files: [] } })
    assert.equal(plain.status, 201)
    const fields = await new Response(rails.state.asked[0].body, { headers: { 'Content-Type': rails.state.asked[0].headers['content-type'] } }).formData()
    assert.deepEqual([...fields.entries()], [['uid', uid], ['tags[]', 'ambient']])

    // A slice goes as it is, to the byte, and is counted by the server.
    rails.state.asked.length = 0
    const audio = Uint8Array.from([0x49, 0x44, 0x33, 0, 13, 10, 255, 45, 45])
    // A view into a larger buffer sends its own bytes and no others.
    const within = new Uint8Array(Uint8Array.from([9, 9, ...audio, 9]).buffer, 2, audio.length)
    const put = await account.request({ method: 'PUT', path: `/published/${uid}/audio?offset=4`, bytes: within })
    assert.equal(text(put).bytes_received, 4 + audio.length)
    assert.equal(rails.state.asked[0].headers['content-type'], 'application/octet-stream')
    assert.equal(rails.state.asked[0].headers['content-length'], String(audio.length))
    assert.deepEqual(new Uint8Array(rails.state.asked[0].body), audio)

    // Nothing, or what is no bytes, is not sent.
    rails.state.asked.length = 0
    for (const bytes of [new Uint8Array(), 'ID3', [1, 2, 3]]) {
      assert.equal((await account.request({ method: 'PUT', path: `/published/${uid}/audio?offset=0`, bytes })).status, 422)
    }
    assert.deepEqual(rails.state.asked, [])
  })

  it('signs out when a publish finds the sign-in ended somewhere else', async () => {
    rails.state.tokens.clear()
    const answer = await account.request({ method: 'GET', path: '/published' })
    assert.equal(answer.status, 401)
    assert.equal(account.status().account, null)
  })

  it('hands the page the server’s word that a share has ended, as it came', async () => {
    for (const [method, path] of [
      ['PATCH', '/arrangements/7'],
      ['GET', '/arrangements/7/takes/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'],
      ['POST', '/arrangements/7/copy'],
    ]) {
      const answer = await account.request({ method, path })
      assert.equal(answer.status, 403, `${method} ${path}`)
      assert.match(answer.type, /^application\/json/)
      assert.equal(Buffer.from(answer.body).toString(), JSON.stringify(SHARE_ENDED), `${method} ${path}`)
    }
    // The end of a share is not the end of the sign-in.
    assert.deepEqual(account.status().account, ACCOUNT)
  })

  it('lists the library, adds a sound to it as a form and takes one out', async () => {
    const audio = Uint8Array.from([82, 73, 70, 70, 0, 13, 10, 255])
    const added = await account.request({
      method: 'POST',
      path: '/library',
      form: { fields: { name: 'Rain' }, files: [{ field: 'audio', name: 'Rain.wav', type: 'audio/wav', bytes: audio }] },
    })
    assert.equal(added.status, 201)
    const form = await new Response(rails.state.asked[0].body, { headers: { 'Content-Type': rails.state.asked[0].headers['content-type'] } }).formData()
    assert.equal(form.get('name'), 'Rain')
    assert.deepEqual(new Uint8Array(await form.get('audio').arrayBuffer()), audio)
    assert.equal(text(await account.request({ method: 'GET', path: '/library' })).samples[0].url, '/library/12/audio')
    assert.deepEqual(text(await account.request({ method: 'DELETE', path: '/library/12' })), { samples: [] })
  })

  it('announces an export, sends a slice of it as it is at its offset, lists the kept ones and deletes one', async () => {
    const announced = await account.request({ method: 'POST', path: '/exports', json: { uid: EXPORT, name: 'Dusk.wav', content_type: 'audio/wav', byte_size: 6 } })
    assert.equal(announced.status, 201)
    const slice = Uint8Array.from([82, 73, 70, 70, 13, 10])
    // A slice that is a part of a longer file: only its own bytes are sent.
    const whole = new Uint8Array(12)
    whole.set(slice, 3)
    const sent = await account.request({ method: 'PUT', path: `/exports/${EXPORT}/audio?offset=0`, bytes: whole.subarray(3, 9) })
    assert.equal(sent.status, 200)
    assert.equal(text(sent).status, 'kept')
    const asked = rails.state.asked[1]
    assert.equal(asked.headers['content-type'], 'application/octet-stream')
    assert.deepEqual(new Uint8Array(asked.body), slice)
    assert.match(asked.headers.authorization, /^Bearer made-up-token-\d+$/)

    assert.equal((await account.request({ method: 'GET', path: '/exports' })).status, 200)
    assert.equal((await account.request({ method: 'DELETE', path: `/exports/${EXPORT}` })).status, 200)
    // Nothing to send, and what is no slice of a file, are refused here.
    rails.state.asked.length = 0
    assert.equal((await account.request({ method: 'PUT', path: `/exports/${EXPORT}/audio?offset=0`, bytes: new Uint8Array(0) })).status, 422)
    assert.equal((await account.request({ method: 'PUT', path: `/exports/${EXPORT}/audio?offset=0`, bytes: 'RIFF' })).status, 422)
    assert.deepEqual(rails.state.asked, [])
  })

  it('fetches a library sound and a kept export for the page’s own request, whole or in part, as it arrives', async () => {
    for (const path of ['/library/12/audio', `/exports/${EXPORT}/audio`]) {
      assert.equal(isAccountAudio(path), true)
      const whole = await account.audio(path)
      assert.equal(whole.status, 200)
      assert.equal(whole.headers.get('content-type'), 'audio/wav')
      assert.equal(whole.headers.get('content-length'), '64')
      assert.equal(whole.headers.get('accept-ranges'), 'bytes')
      assert.match(whole.headers.get('content-disposition'), /Rain\.wav/)
      // Nothing else the server said goes to the page with the file.
      assert.equal(whole.headers.get('set-cookie'), null)
      // The file is handed on as it comes: the first read has its first bytes only.
      const reader = whole.body.getReader()
      const first = await reader.read()
      assert.equal(first.value.length < 64, true)
      const rest = []
      for (let next = await reader.read(); !next.done; next = await reader.read()) rest.push(...next.value)
      assert.deepEqual([...first.value, ...rest], [...AUDIO])
    }
    assert.match(rails.state.asked[0].headers.authorization, /^Bearer made-up-token-\d+$/)
    assert.equal(rails.state.asked[0].headers.range, undefined)

    const part = await account.audio('/library/12/audio', 'bytes=8-15')
    assert.equal(part.status, 206)
    assert.equal(part.headers.get('content-range'), 'bytes 8-15/64')
    assert.deepEqual([...new Uint8Array(await part.arrayBuffer())], [8, 9, 10, 11, 12, 13, 14, 15])
    assert.equal(rails.state.asked.at(-1).headers.range, 'bytes=8-15')
  })

  it('fetches no other file that way, and none for a sign-in that has ended', async () => {
    for (const path of ['/library/12', '/library/12/audio?x=1', '/library/../device', '/exports/short/audio', '/takes/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11', '/agent/key', undefined]) {
      assert.equal(isAccountAudio(path), false, String(path))
      assert.equal((await account.audio(path)).status, 403, String(path))
    }
    assert.deepEqual(rails.state.asked, [])

    rails.state.tokens.clear()
    assert.equal((await account.audio('/library/12/audio')).status, 401)
    assert.equal(account.status().account, null)
    assert.equal((await account.audio('/library/12/audio')).status, 401)
    assert.equal(rails.state.asked.length, 1)
  })

  it('says so when the server cannot be reached for a file, and stays signed in', async () => {
    // The same sign-in, kept for a server nothing answers at.
    writeFileSync(join(dir, ACCOUNT_FILE), readFileSync(join(dir, ACCOUNT_FILE), 'utf8').replace(url, 'http://127.0.0.1:9'))
    const away = make({ server: 'http://127.0.0.1:9' })
    assert.deepEqual(away.status().account, ACCOUNT)
    const answer = await away.audio('/library/12/audio')
    assert.equal(answer.status, 502)
    assert.match((await answer.json()).error, /could not be reached/)
    assert.deepEqual(away.status().account, ACCOUNT)
  })

  it('asks for nothing but the saved sessions, their audio and their shares, the account’s name, the invitations, what it publishes, its library and the exports it keeps', async () => {
    for (const [method, path] of [
      ['GET', '/'],
      ['GET', '/device'],
      ['DELETE', '/device'],
      ['POST', '/session'],
      ['POST', '/samples'],
      ['GET', '/arrangements/1/../../device'],
      ['GET', '/arrangements?x=1'],
      ['GET', '//elsewhere.example/arrangements'],
      ['PUT', '/arrangements/1'],
      ['GET', '/takes/../device'],
      ['GET', '/sound_files/../device'],
      ['GET', '/sound_files/9F86D081'],
      ['DELETE', '/sound_files/9f86d081884c7d659a2feaa0c55ad015'],
      ['GET', '/sound_files?x=1'],
      // Connecting to SoundCloud is a browser's, on the site: SoundCloud sends the person back to a page there.
      ['POST', '/soundcloud/connection'],
      ['GET', '/soundcloud/callback'],
      ['GET', '/soundcloud/callback?code=x&state=y'],
      ['GET', '/soundcloud/uploads'],
      ['DELETE', '/soundcloud/uploads/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'],
      // What anyone sees of a published piece is a page of the site, not the account's to ask for.
      ['GET', '/square'],
      ['GET', '/radio/pieces'],
      ['GET', '/published/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'],
      ['PUT', '/published/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11/audio'],
      ['PUT', '/published/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11/audio?offset=-1'],
      ['PUT', '/published/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11/audio?offset=0&x=1'],
      ['PUT', '/published/../device/audio?offset=0'],
      ['PUT', '/published/short/audio?offset=0'],
      ['PUT', '/published/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11/piece?offset=-1'],
      ['POST', '/published/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11/piece?offset=0'],
      // An upload to SoundCloud is audio and nothing else.
      ['PUT', '/soundcloud/uploads/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11/piece?offset=0'],
      ['POST', '/published/0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11/audio?offset=0'],
      // The library and the kept exports: nothing after a path but a slice's offset, and no file by this way.
      ['GET', '/library?x=1'],
      ['PATCH', '/library/12'],
      ['DELETE', '/library/12/audio'],
      ['GET', '/library/12/audio'],
      ['GET', `/exports/${EXPORT}/audio`],
      ['PUT', `/exports/${EXPORT}/audio`],
      ['PUT', `/exports/${EXPORT}/audio?offset=0&x=1`],
      ['PUT', `/exports/${EXPORT}/audio?offset=-1`],
      ['PUT', '/exports/../device/audio?offset=0'],
      ['DELETE', '/exports/short'],
      // The account's API key is the shell's to ask about, never the page's.
      ['GET', '/agent/key'],
      ['POST', '/agent/key'],
      ['DELETE', '/agent/key'],
      // Whether there is a newer build of the app is the shell's to ask too.
      ['GET', '/desktop_update'],
      ['GET', '/desktop_update?platform=darwin&arch=arm64'],
      // One invitation by itself, the page an invitation is accepted on, the sign-in of a page,
      // a share changed, and a share ended under another word than the one for the person's own.
      ['GET', '/invitations/1'],
      ['POST', '/join'],
      ['GET', '/session'],
      ['PATCH', '/arrangements/1/shares/2'],
      ['DELETE', '/arrangements/1/shares/yours'],
      [undefined, undefined],
    ]) {
      const answer = await account.request({ method, path })
      assert.equal(answer.status, 403, `${method} ${path}`)
    }
    assert.equal((await account.request()).status, 403)
    assert.deepEqual(rails.state.asked, [])
  })

  it('is signed out here when the server says the token is no good', async () => {
    rails.state.tokens.clear()
    assert.equal((await account.request({ method: 'GET', path: '/arrangements' })).status, 401)
    assert.equal(account.status().account, null)
  })

  it('is signed out here when it is a save the server refuses for the token', async () => {
    rails.state.tokens.clear()
    const answer = await account.request({ method: 'POST', path: '/arrangements', json: { name: 'Dusk' } })
    assert.equal(answer.status, 401)
    assert.match(Buffer.from(answer.body).toString(), /Sign in/)
    assert.equal(account.status().account, null)
    assert.equal(readFileSync(join(dir, ACCOUNT_FILE), 'utf8').includes('made-up-token'), false)
  })

  it('signs out here and on the server', async () => {
    assert.deepEqual(await account.signOut(), { server: new URL(url).host, address: url, available: true, account: null })
    assert.equal(rails.state.tokens.size, 0)
    assert.equal(readFileSync(join(dir, ACCOUNT_FILE), 'utf8').includes('made-up-token'), false)
    assert.equal(make().status().account, null)
    // Again changes nothing and asks nothing.
    rails.state.asked.length = 0
    await account.signOut()
    assert.deepEqual(rails.state.asked, [])
  })
})

describe('the API key the account keeps', () => {
  let account
  beforeEach(async () => {
    account = make()
    await account.signIn(EMAIL, PASSWORD)
    rails.state.asked.length = 0
  })

  it('says whether the account keeps one, and how it ends once it does', async () => {
    assert.deepEqual(await account.agentKey(), { kept: false, hint: null })
    assert.deepEqual(await account.keepAgentKey(KEY), { kept: true, hint: '…0001' })
    assert.deepEqual(await account.agentKey(), { kept: true, hint: '…0001' })
    assert.equal(rails.state.agentKey, KEY)
    // Another key takes the place of the one that was there.
    assert.deepEqual(await account.keepAgentKey(OTHER_KEY), { kept: true, hint: '…0002' })
    assert.equal(rails.state.agentKey, OTHER_KEY)

    assert.deepEqual(
      rails.state.asked.map(({ method, path }) => `${method} ${path}`),
      ['GET /agent/key', 'POST /agent/key', 'GET /agent/key', 'POST /agent/key'],
    )
    const [, sent] = rails.state.asked
    assert.match(sent.headers.authorization, /^Bearer made-up-token-\d+$/)
    assert.equal(sent.headers['content-type'], 'application/json')
    assert.deepEqual(JSON.parse(sent.body.toString()), { api_key: KEY })
  })

  it('says what the server said when it will not keep what it was sent', async () => {
    assert.deepEqual(await account.keepAgentKey(LOGIN), { error: NOT_A_KEY, status: 422 })
    assert.equal(rails.state.agentKey, null)
    // A refusal is not the end of the sign-in.
    assert.deepEqual(account.status().account, ACCOUNT)
    // Nothing to send is not sent.
    rails.state.asked.length = 0
    assert.deepEqual(await account.keepAgentKey(''), { error: 'There was no API key to send.', status: 422 })
    assert.deepEqual(await account.keepAgentKey(undefined), { error: 'There was no API key to send.', status: 422 })
    assert.deepEqual(rails.state.asked, [])
  })

  it('has the account forget its key', async () => {
    await account.keepAgentKey(KEY)
    assert.deepEqual(await account.forgetAgentKey(), { kept: false, hint: null })
    assert.equal(rails.state.agentKey, null)
    assert.equal(`${rails.state.asked.at(-1).method} ${rails.state.asked.at(-1).path}`, 'DELETE /agent/key')
    assert.equal(rails.state.asked.at(-1).body.length, 0)
    assert.deepEqual(await account.agentKey(), { kept: false, hint: null })
  })

  it('keeps none where the server’s model is not one a key of the account’s would ask', async () => {
    rails.state.anthropic = false
    assert.deepEqual(await account.agentKey(), { kept: false, hint: null })
  })

  it('is signed out here when the server says the token is no good', async () => {
    rails.state.tokens.clear()
    assert.deepEqual(await account.keepAgentKey(KEY), { error: 'Sign in to save sessions and open them again.', status: 401 })
    assert.equal(rails.state.agentKey, null)
    assert.equal(account.status().account, null)
    assert.equal(readFileSync(join(dir, ACCOUNT_FILE), 'utf8').includes('made-up-token'), false)
    // Signed out, the server is not asked again.
    rails.state.asked.length = 0
    assert.equal((await account.agentKey()).status, 401)
    assert.equal((await account.forgetAgentKey()).status, 401)
    assert.deepEqual(rails.state.asked, [])
  })

  it('says so when the server cannot be reached, and stays signed in', async () => {
    writeFileSync(
      join(dir, ACCOUNT_FILE),
      JSON.stringify({ ...JSON.parse(readFileSync(join(dir, ACCOUNT_FILE), 'utf8')), server: 'http://127.0.0.1:9' }),
    )
    const offline = new Account({ dir, server: 'http://127.0.0.1:9' })
    const unreached = { error: '127.0.0.1:9 could not be reached.', status: 0 }
    assert.deepEqual(await offline.agentKey(), unreached)
    assert.deepEqual(await offline.keepAgentKey(KEY), unreached)
    assert.deepEqual(await offline.forgetAgentKey(), unreached)
    assert.deepEqual(offline.status().account, ACCOUNT)
  })

  it('does not take an answer that says nothing for an account that keeps no key', async () => {
    // What a network's own sign-in page puts where the answer should be.
    const asked = []
    const behindAPage = make({
      fetch: async (input, init) => {
        asked.push({ input, init })
        return new Response('<html></html>', { status: 200, headers: { 'Content-Type': 'text/html' } })
      },
    })
    assert.deepEqual(await behindAPage.keepAgentKey(KEY), {
      error: `${new URL(url).host} did not say whether the account keeps a key.`,
      status: 502,
    })
    // Asked as every request to the account is: followed nowhere, and not waited on for ever.
    assert.equal(asked[0].input, `${url}/agent/key`)
    assert.equal(asked[0].init.redirect, 'error')
    assert.ok(asked[0].init.signal instanceof AbortSignal)

    const answering = (status) => make({ fetch: async () => new Response('', { status }) })
    assert.deepEqual(await answering(429).agentKey(), { error: `${new URL(url).host} answered 429.`, status: 429 })
  })

  it('sends the key to that server in the one request, and leaves it nowhere else', async () => {
    const went = []
    const watched = make({
      fetch: (input, init) => {
        went.push({ to: String(input), carried: `${JSON.stringify(init.headers)} ${init.body ?? ''}` })
        return fetch(input, init)
      },
    })
    const answers = [await watched.agentKey(), await watched.keepAgentKey(KEY), await watched.agentKey(), await watched.forgetAgentKey()]

    // Every request went to the account's server, and one of them carried the key: in its body.
    assert.deepEqual([...new Set(went.map(({ to }) => to))], [`${url}/agent/key`])
    assert.deepEqual(went.map(({ carried }) => carried.includes(KEY)), [false, true, false, false])
    assert.deepEqual(rails.state.asked.map(({ path }) => path), ['/agent/key', '/agent/key', '/agent/key', '/agent/key'])
    for (const asked of rails.state.asked) {
      assert.equal(`${asked.path} ${JSON.stringify(asked.headers)}`.includes(KEY), false)
    }
    assert.deepEqual(JSON.parse(rails.state.asked[1].body.toString()), { api_key: KEY })

    // Not in what the shell is answered, and so not in what the page can be told.
    assert.equal(JSON.stringify(answers).includes(KEY), false)
    assert.equal(JSON.stringify(watched.status()).includes(KEY), false)
    // Not on disk: the app's folder holds the sign-in and nothing of the key.
    assert.deepEqual(readdirSync(dir), [ACCOUNT_FILE])
    assert.equal(readFileSync(join(dir, ACCOUNT_FILE), 'utf8').includes(KEY), false)
  })

  it('does not follow the server to another one with the key', async () => {
    const elsewhere = standIn()
    rails.state.moved = `${await elsewhere.start()}/agent/key`
    try {
      assert.deepEqual(await account.keepAgentKey(KEY), { error: `${new URL(url).host} could not be reached.`, status: 0 })
      assert.deepEqual(elsewhere.state.asked, [])
      assert.deepEqual(account.status().account, ACCOUNT)
    } finally {
      await elsewhere.stop()
    }
  })

  it('says nothing of the key when a request fails with it in hand', async () => {
    const failing = make({
      fetch: async (_input, init) => {
        throw new Error(`could not send ${init.body}`)
      },
    })
    const answer = await failing.keepAgentKey(KEY)
    assert.deepEqual(answer, { error: `${new URL(url).host} could not be reached.`, status: 0 })
  })
})

describe('the feed of newer builds', () => {
  /** What a copy says of itself, as `updater.mjs` gives it. */
  const COPY = { platform: 'darwin', arch: 'arm64', built_at: '2026-10-12T19:30:00.000Z', compat: '4', commit: '975fef54f0165015c1358705dab446e733e3f907' }
  const ASKED = '/desktop_update?platform=darwin&arch=arm64&built_at=2026-10-12T19%3A30%3A00.000Z&compat=4&commit=975fef54f0165015c1358705dab446e733e3f907'
  const NEWER = { version: '0.2.0', page: 'https://ambient.town/download', needed: false }

  it('is asked without a sign-in while nobody is signed in, and says nothing when there is nothing newer', async () => {
    const account = make()
    assert.deepEqual(await account.desktopUpdate(COPY), { status: 204, answer: null })
    const [asked] = rails.state.asked
    assert.equal(`${asked.method} ${asked.path}`, `GET ${ASKED}`)
    assert.equal(asked.headers.authorization, undefined)
    assert.equal(asked.headers.accept, 'application/json')
    assert.equal(asked.body.length, 0)

    rails.state.newer = NEWER
    assert.deepEqual(await account.desktopUpdate(COPY), { status: 200, answer: NEWER })
    // Asking it signed nobody in and kept nothing.
    assert.equal(account.status().account, null)
    assert.equal(existsSync(join(dir, ACCOUNT_FILE)), false)
  })

  it('is asked with the sign-in while someone is signed in', async () => {
    const account = make()
    await account.signIn(EMAIL, PASSWORD)
    rails.state.asked.length = 0
    rails.state.newer = NEWER
    assert.deepEqual(await account.desktopUpdate(COPY), { status: 200, answer: NEWER })
    const [token] = rails.state.tokens
    assert.equal(rails.state.asked[0].path, ASKED)
    assert.equal(rails.state.asked[0].headers.authorization, `Bearer ${token}`)
    // The token is in the request and not in what is answered.
    assert.equal(JSON.stringify(await account.desktopUpdate(COPY)).includes(token), false)
  })

  it('says what a site that is its owner’s alone answers, and leaves the sign-in as it is', async () => {
    rails.state.ownerOnly = true
    const account = make()
    assert.equal((await account.desktopUpdate(COPY)).status, 401)
    await account.signIn(EMAIL, PASSWORD)
    assert.deepEqual(await account.desktopUpdate(COPY), { status: 204, answer: null })
    // A token the server no longer takes: the feed's answer is no word about who is signed in.
    rails.state.tokens.clear()
    assert.equal((await account.desktopUpdate(COPY)).status, 401)
    assert.deepEqual(account.status().account, ACCOUNT)
  })

  it('says so when the server cannot be reached, signed in or not', async () => {
    assert.deepEqual(await new Account({ dir, server: 'http://127.0.0.1:9' }).desktopUpdate(COPY), { status: 0, answer: null })
    await make().signIn(EMAIL, PASSWORD)
    writeFileSync(
      join(dir, ACCOUNT_FILE),
      JSON.stringify({ ...JSON.parse(readFileSync(join(dir, ACCOUNT_FILE), 'utf8')), server: 'http://127.0.0.1:9' }),
    )
    const offline = new Account({ dir, server: 'http://127.0.0.1:9' })
    assert.deepEqual(await offline.desktopUpdate(COPY), { status: 0, answer: null })
    assert.deepEqual(offline.status().account, ACCOUNT)
  })

  it('is asked as every question of the shell’s is: followed nowhere, and not waited on for ever', async () => {
    const asked = []
    // What a network's own sign-in page puts where the answer should be.
    const behindAPage = make({
      fetch: async (input, init) => {
        asked.push({ input, init })
        return new Response('<html></html>', { status: 200, headers: { 'Content-Type': 'text/html' } })
      },
    })
    assert.deepEqual(await behindAPage.desktopUpdate({ platform: 'darwin' }), { status: 200, answer: null })
    assert.equal(asked[0].input, `${url}/desktop_update?platform=darwin`)
    assert.equal(asked[0].init.method, 'GET')
    assert.equal(asked[0].init.redirect, 'error')
    assert.ok(asked[0].init.signal instanceof AbortSignal)
    // With nothing to say of the copy, the feed is asked bare; what is said is said as a query says it.
    await behindAPage.desktopUpdate()
    await behindAPage.desktopUpdate({ commit: 'a b&c=d' })
    assert.deepEqual(asked.slice(1).map(({ input }) => input), [`${url}/desktop_update`, `${url}/desktop_update?commit=a+b%26c%3Dd`])
  })
})

describe('the line to the account’s other stations', () => {
  /** Signed in at `server` as an earlier launch left it: nothing asks that server. */
  const signedInAt = (server) => {
    writeFileSync(
      join(dir, ACCOUNT_FILE),
      JSON.stringify({ version: 1, server, seen: true, email: EMAIL, token: 'made-up-token-on-file' }),
    )
    return new Account({ dir, server })
  }

  it('has an address for the page’s socket once someone is signed in, and none before', async () => {
    const account = make()
    const address = `${url.replace(/^http/, 'ws')}/cable`
    assert.equal(account.cable(), null)
    await account.signIn(EMAIL, PASSWORD)
    assert.equal(account.cable(), address)
    await account.signOut()
    assert.equal(account.cable(), null)
    // The shell watches that address whoever is signed in.
    assert.equal(account.cableAddress, address)
    // Asking for it asked the server nothing.
    assert.deepEqual(
      rails.state.asked.map(({ method, path }) => `${method} ${path}`),
      ['POST /device', 'DELETE /device'],
    )
  })

  it('is the server’s own address as a socket’s: secure where the server is', () => {
    assert.equal(signedInAt('https://account.example').cable(), 'wss://account.example/cable')
    assert.equal(signedInAt('https://account.example:8443').cable(), 'wss://account.example:8443/cable')
    assert.equal(signedInAt('http://localhost:3000').cable(), 'ws://localhost:3000/cable')
  })

  it('adds the sign-in to a socket for that address, and to nothing else', async () => {
    const account = make()
    await account.signIn(EMAIL, PASSWORD)
    const [token] = rails.state.tokens
    const address = account.cable()
    assert.deepEqual(account.cableSignIn(address), { Authorization: `Bearer ${token}` })
    for (const other of [
      `${address}?x=1`,
      `${address}/`,
      `${address}2`,
      `${address}#x`,
      // The same place asked as a page asks, and the cable of another server.
      `${url}/cable`,
      'ws://elsewhere.example/cable',
      `${url}/arrangements`,
      '',
      undefined,
    ]) {
      assert.equal(account.cableSignIn(other), null, String(other))
    }
    // What the page is told has no token in it.
    assert.equal(JSON.stringify([account.status(), account.cable()]).includes(token), false)
  })

  it('adds nothing while nobody is signed in', async () => {
    const account = make()
    assert.equal(account.cableSignIn(account.cableAddress), null)
    await account.signIn(EMAIL, PASSWORD)
    await account.signOut()
    assert.equal(account.cableSignIn(account.cableAddress), null)
  })
})

describe('what the menu bar is told', () => {
  it('hears of each change in who is signed in and whether there is a server, once, and of nothing else', async () => {
    const heard = []
    const account = make({ onChange: (status) => heard.push(status) })
    const server = new URL(url).host
    const out = { server, address: url, available: true, account: null }
    const signedIn = { server, address: url, available: true, account: ACCOUNT }

    // The server answers for the first time; a second look finds nothing new.
    await account.look()
    await account.look()
    assert.deepEqual(heard, [out])

    assert.equal((await account.signIn(EMAIL, 'not it')).status, 401)
    await account.signIn(EMAIL, PASSWORD)
    await account.look()
    await account.request({ method: 'GET', path: '/arrangements' })
    assert.deepEqual(heard, [out, signedIn])

    await account.signOut()
    await account.signOut()
    assert.deepEqual(heard, [out, signedIn, out])

    // A sign-in the server ended is heard of when the app finds out.
    await account.signIn(EMAIL, PASSWORD)
    rails.state.tokens.clear()
    await account.request({ method: 'GET', path: '/arrangements' })
    assert.deepEqual(heard, [out, signedIn, out, signedIn, out])
  })

  it('hears nothing of a name the account is given, which the page is told at the next look', async () => {
    const heard = []
    const account = make({ onChange: (status) => heard.push(status) })
    await account.signIn(EMAIL, PASSWORD)
    assert.equal(heard.length, 1)

    rails.state.account = { ...ACCOUNT, name: 'Sam K' }
    assert.deepEqual((await account.look()).account, { ...ACCOUNT, name: 'Sam K' })
    // The same person, signed in as before: what the shell knew of them is not about someone else now.
    assert.equal(heard.length, 1)
  })
})

describe('a form', () => {
  it('keeps a name with quotes or line ends in it from breaking out of its header', () => {
    const { body } = multipart({ uid: 'x' }, [{ field: 'audio', name: 'a"\r\nX-Evil: 1.wav', type: 'audio/wav', bytes: Uint8Array.from([1]) }])
    assert.equal(body.toString('latin1').includes('X-Evil: 1.wav"\r\nContent-Type'), true)
    assert.equal(/\r\nX-Evil/.test(body.toString('latin1')), false)
  })
})
