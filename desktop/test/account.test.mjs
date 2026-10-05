// The account, from the desktop app, against a stand-in for the Rails app on
// this machine: nothing here reaches a real server, and the password, the
// tokens and the API keys are made up.

import assert from 'node:assert/strict'
import { existsSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { after, afterEach, before, beforeEach, describe, it } from 'node:test'

import { ACCOUNT_FILE, Account, DEFAULT_SERVER, multipart, serverName, serverOrigin } from '../account.mjs'

const EMAIL = 'owner@example.com'
const PASSWORD = 'made-up-password'
const KEY = 'sk-ant-api03-made-up-for-the-tests-0001'
const OTHER_KEY = 'sk-ant-api03-made-up-for-the-tests-0002'
/** Shaped as a Claude Code login is: the server keeps none of those. */
const LOGIN = 'sk-ant-oat01-made-up-login-token-0003'
const NOT_A_KEY = 'A Claude Code login is not an API key. Create an API key in the Claude Console and send that.'

/** A server that answers as the Rails app does for a device, and keeps what it was asked. */
function standIn() {
  const state = {
    tokens: new Set(),
    asked: [],
    arrangements: [{ id: 1, name: 'Dusk', updated_at: '2026-10-02T21:00:00Z', revision: 0 }],
    takes: new Map(),
    files: new Map(),
    up: true,
    // The API key the account keeps, whether the server's model is Anthropic's
    // (it keeps no key otherwise), and where it sends a request for the key on to, if anywhere.
    agentKey: null,
    anthropic: true,
    moved: null,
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
      return answer(201, { account: { email: EMAIL }, token })
    }
    const token = /^Bearer (.+)$/.exec(request.headers.authorization ?? '')?.[1]
    if (!token || !state.tokens.has(token)) return answer(401, { error: 'Sign in to save sessions and open them again.' })
    if (request.url === '/device' && request.method === 'GET') return answer(200, { account: { email: EMAIL } })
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
  rails.state.up = true
  rails.state.agentKey = null
  rails.state.anthropic = true
  rails.state.moved = null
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
    assert.deepEqual(await account.signIn(EMAIL, PASSWORD), { account: { email: EMAIL } })
    assert.deepEqual(account.status(), { server: new URL(url).host, address: url, available: true, account: { email: EMAIL } })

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
    assert.deepEqual(make().status().account, { email: EMAIL })
    assert.equal(new Account({ dir, server: 'https://elsewhere.example' }).status().account, null)
  })

  it('finds out at a look that the sign-in was ended somewhere else', async () => {
    const account = make()
    await account.signIn(EMAIL, PASSWORD)
    assert.deepEqual((await account.look()).account, { email: EMAIL })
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
    assert.deepEqual((await offline.look()).account, { email: EMAIL })
    assert.equal((await offline.request({ method: 'GET', path: '/arrangements' })).status, 0)
    assert.deepEqual(offline.status().account, { email: EMAIL })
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
      form: { fields: { uid: '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11' }, file: { field: 'audio', name: 'take.wav', type: 'audio/wav', bytes: audio } },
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

    assert.equal((await account.request({ method: 'POST', path: '/takes', form: { fields: {} } })).status, 422)
  })

  it('sends an audio file as it is, lists the ones the account has, and brings one back as bytes', async () => {
    const uid = '9f86d081884c7d659a2feaa0c55ad015'
    const mp3 = Uint8Array.from([0x49, 0x44, 0x33, 0, 13, 10, 255, 45, 45])
    const sent = await account.request({
      method: 'POST',
      path: '/sound_files',
      form: { fields: { uid }, file: { field: 'audio', name: uid, type: 'audio/mpeg', bytes: mp3 } },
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

  it('asks the account’s SoundCloud who is connected, for a draft, and to take an upload with its audio', async () => {
    const uid = '3f2b8c1e-7a4d-4e0b-9c6f-1d2e3f4a5b6c'
    const cover = Uint8Array.from([0xff, 0xd8, 0xff, 0, 13, 10, 45, 45])
    const slice = Uint8Array.from([82, 73, 70, 70, 0, 13, 10, 255, 45, 45, 0, 1])
    const asks = [
      { method: 'GET', path: '/soundcloud/connection' },
      { method: 'POST', path: '/soundcloud/draft', json: '{"facts":{},"text":{}}' },
      {
        method: 'POST',
        path: '/soundcloud/uploads',
        form: {
          fields: { uid, title: 'Low tide', 'tags[]': ['ambient', 'low tide'], sharing: 'private', byte_size: '12' },
          file: { field: 'cover', name: 'cover.jpg', type: 'image/jpeg', bytes: cover },
        },
      },
      { method: 'PUT', path: `/soundcloud/uploads/${uid}/audio?offset=0`, bytes: slice },
      { method: 'GET', path: `/soundcloud/uploads/${uid}` },
      { method: 'POST', path: `/soundcloud/uploads/${uid}/retry`, json: '{"title":"Low tide","sharing":"private"}' },
      { method: 'DELETE', path: '/soundcloud/connection' },
    ]
    // The stand-in keeps none of it: that each got there with the sign-in is what is asked here.
    for (const ask of asks) assert.equal((await account.request(ask)).status, 404, `${ask.method} ${ask.path}`)
    assert.deepEqual(
      rails.state.asked.map((asked) => `${asked.method} ${asked.path}`),
      asks.map((ask) => `${ask.method} ${ask.path}`),
    )
    for (const asked of rails.state.asked) assert.match(asked.headers.authorization, /^Bearer made-up-token-\d+$/)

    // The form as a browser's: each tag a part of its own, and the cover byte for byte.
    const created = rails.state.asked[2]
    const form = await new Response(created.body, { headers: { 'Content-Type': created.headers['content-type'] } }).formData()
    assert.deepEqual(form.getAll('tags[]'), ['ambient', 'low tide'])
    assert.equal(form.get('uid'), uid)
    assert.equal(form.get('cover').type, 'image/jpeg')
    assert.deepEqual(new Uint8Array(await form.get('cover').arrayBuffer()), cover)

    // A slice of the audio goes as it is.
    const put = rails.state.asked[3]
    assert.equal(put.headers['content-type'], 'application/octet-stream')
    assert.deepEqual(new Uint8Array(put.body), slice)
  })

  it('sends an upload’s form with no cover, and a slice cut from a longer run of bytes', async () => {
    const uid = '3f2b8c1e-7a4d-4e0b-9c6f-1d2e3f4a5b6c'
    await account.request({ method: 'POST', path: '/soundcloud/uploads', form: { fields: { uid, 'tags[]': [] } } })
    const [created] = rails.state.asked
    const form = await new Response(created.body, { headers: { 'Content-Type': created.headers['content-type'] } }).formData()
    assert.deepEqual([...form.keys()], ['uid'])

    const whole = Uint8Array.from([9, 9, 1, 2, 3, 9])
    await account.request({ method: 'PUT', path: `/soundcloud/uploads/${uid}/audio?offset=8388608`, bytes: whole.subarray(2, 5) })
    assert.deepEqual(new Uint8Array(rails.state.asked[1].body), Uint8Array.from([1, 2, 3]))

    // Nothing that is not bytes goes as bytes.
    const refused = await account.request({ method: 'PUT', path: `/soundcloud/uploads/${uid}/audio?offset=0`, bytes: 'RIFF' })
    assert.equal(refused.status, 422)
    assert.equal(rails.state.asked.length, 2)
  })

  it('asks for nothing but the saved sessions, their takes, their audio files and the account’s SoundCloud', async () => {
    const uid = '3f2b8c1e-7a4d-4e0b-9c6f-1d2e3f4a5b6c'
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
      // Connecting to SoundCloud is a browser's, on the site: the app never starts it and never sees its answer.
      ['POST', '/soundcloud/connection'],
      ['GET', '/soundcloud/callback'],
      ['GET', '/soundcloud/callback?code=abc&state=def'],
      ['GET', '/soundcloud/connection?x=1'],
      ['GET', '/soundcloud/uploads'],
      ['DELETE', `/soundcloud/uploads/${uid}`],
      ['GET', `/soundcloud/uploads/${uid}/../../connection`],
      ['GET', '/soundcloud/uploads/short'],
      ['PUT', `/soundcloud/uploads/${uid}/audio`],
      ['PUT', `/soundcloud/uploads/${uid}/audio?offset=-1`],
      ['PUT', `/soundcloud/uploads/${uid}/audio?offset=0&uid=other`],
      ['PUT', `/soundcloud/uploads/${uid}/audio?offset=0#x`],
      ['POST', `/soundcloud/uploads/${uid}/audio?offset=0`],
      ['POST', `/soundcloud/uploads/${uid}/retry?x=1`],
      // The account's API key is the shell's to ask about, never the page's.
      ['GET', '/agent/key'],
      ['POST', '/agent/key'],
      ['DELETE', '/agent/key'],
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
    assert.deepEqual(account.status().account, { email: EMAIL })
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
    assert.deepEqual(offline.status().account, { email: EMAIL })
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
      assert.deepEqual(account.status().account, { email: EMAIL })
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

describe('what the menu bar is told', () => {
  it('hears of each change in who is signed in and whether there is a server, once, and of nothing else', async () => {
    const heard = []
    const account = make({ onChange: (status) => heard.push(status) })
    const server = new URL(url).host
    const out = { server, address: url, available: true, account: null }
    const signedIn = { server, address: url, available: true, account: { email: EMAIL } }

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
})

describe('a form', () => {
  it('keeps a name with quotes or line ends in it from breaking out of its header', () => {
    const { body } = multipart({ uid: 'x' }, { field: 'audio', name: 'a"\r\nX-Evil: 1.wav', type: 'audio/wav', bytes: Uint8Array.from([1]) })
    assert.equal(body.toString('latin1').includes('X-Evil: 1.wav"\r\nContent-Type'), true)
    assert.equal(/\r\nX-Evil/.test(body.toString('latin1')), false)
  })
})
