// The API key the signed-in account keeps, as the shell asks about it and
// sends it: the app's own `Account` and `AgentKey`, with a stand-in where the
// Rails app would answer and a made-up home folder. Nothing here reaches a
// real server or reads a real key; the password, the tokens and the keys are
// made up.

import assert from 'node:assert/strict'
import { mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'

import { AccountKey } from '../account-key.mjs'
import { ACCOUNT_FILE, Account } from '../account.mjs'
import { AgentKey } from '../agent-key.mjs'

const SERVER = 'https://account.example'
const EMAIL = 'owner@example.com'
const OTHER_EMAIL = 'other@example.com'
const PASSWORD = 'made-up-password'
const KEY = 'sk-ant-api03-made-up-for-the-tests-0001'
const OTHER_KEY = 'sk-ant-api03-made-up-for-the-tests-0002'
const LOGIN = 'sk-ant-oat01-made-up-login-token-0003'
const NOT_A_KEY = 'A Claude Code login is not an API key. Create an API key in the Claude Console and send that.'
const SIGN_IN = 'Sign in to save sessions and open them again.'

/**
 * What the Rails app answers a device and a question about an account's key,
 * as a `fetch` to hand the `Account`: each account keeps a key of its own,
 * and `asked` is every request, with what it carried.
 */
function standIn() {
  const state = { tokens: new Map(), keys: new Map(), asked: [], reachable: true, hold: null }
  let issued = 0
  const answer = (status, value) =>
    new Response(value === null ? null : JSON.stringify(value), { status, headers: { 'Content-Type': 'application/json' } })
  const fetch = async (input, { method, headers, body } = {}) => {
    const { origin, pathname: path } = new URL(input)
    state.asked.push({ method, origin, path, headers, body })
    if (!state.reachable) throw new TypeError('fetch failed')
    if (path === '/device' && method === 'POST') {
      const { email_address: email, password } = JSON.parse(body)
      if (password !== PASSWORD) return answer(401, { error: 'Try another email address or password.' })
      issued += 1
      state.tokens.set(`made-up-token-${issued}`, email)
      return answer(201, { account: { email }, token: `made-up-token-${issued}` })
    }
    const token = /^Bearer (.+)$/.exec(headers.Authorization ?? '')?.[1]
    const email = state.tokens.get(token)
    if (!email) return answer(401, { error: SIGN_IN })
    if (path === '/device' && method === 'DELETE') {
      state.tokens.delete(token)
      return answer(204, null)
    }
    if (path !== '/agent/key') return answer(404, { error: 'That is not here.' })
    if (method === 'POST') {
      const sent = JSON.parse(body).api_key
      if (typeof sent !== 'string' || sent.startsWith('sk-ant-oat')) return answer(422, { error: NOT_A_KEY })
      state.keys.set(email, sent)
    }
    if (method === 'DELETE') state.keys.delete(email)
    const kept = state.keys.get(email)
    const said = { available: true, model: 'claude-haiku-4-5', key: { source: kept ? 'account' : 'server', hint: kept ? `…${kept.slice(-4)}` : null } }
    // An answer on its way while something else happens in the app.
    if (state.hold) await state.hold
    return answer(method === 'POST' ? 201 : 200, said)
  }
  return { state, fetch }
}

let home
let dir
let rails
/** Every request about the key, as "GET /agent/key". */
const askedAboutKey = () =>
  rails.state.asked.filter(({ path }) => path === '/agent/key').map(({ method, path }) => `${method} ${path}`)

beforeEach(() => {
  home = mkdtempSync(join(tmpdir(), 'ambient-town-account-key-'))
  dir = join(home, 'app')
  rails = standIn()
})
afterEach(() => rmSync(home, { recursive: true, force: true }))

/** The key as the shell holds it, found in `env` or given; no shell is asked and no real folder read. */
const holding = (env = { ANTHROPIC_API_KEY: KEY }) =>
  new AgentKey({ env, home, stateDir: join(home, '.ambient-live'), shellEnvironment: async () => ({}) })

/** The shell's three, wired as `main.mjs` wires them: a change in who is signed in clears what was known. */
function shell({ agentKey = holding() } = {}) {
  let accountKey = null
  const account = new Account({ dir, server: SERVER, fetch: rails.fetch, onChange: () => accountKey.clear() })
  accountKey = new AccountKey({ account, agentKey })
  return { account, agentKey, accountKey }
}

describe('with no account', () => {
  it('knows nothing and sends nothing where the app has no server', async () => {
    const accountKey = new AccountKey({ account: null, agentKey: holding() })
    const none = { account: null, accountFailed: 'The app has no account to keep an API key with.' }
    assert.equal(accountKey.status(), null)
    assert.deepEqual(await accountKey.look(), { account: null })
    assert.deepEqual(await accountKey.send(), none)
    assert.deepEqual(await accountKey.forget(), none)
  })

  it('asks the server nothing while nobody is signed in', async () => {
    const { accountKey } = shell()
    // Nothing to look at is not something that went wrong.
    assert.deepEqual(await accountKey.look(), { account: null })
    const signIn = { account: null, accountFailed: 'Sign in to keep an API key with the account.' }
    assert.deepEqual(await accountKey.send(), signIn)
    assert.deepEqual(await accountKey.forget(), signIn)
    assert.equal(accountKey.status(), null)
    assert.deepEqual(rails.state.asked, [])
  })
})

describe('signed in', () => {
  let account
  let agentKey
  let accountKey
  beforeEach(async () => {
    ;({ account, agentKey, accountKey } = shell())
    await account.signIn(EMAIL, PASSWORD)
    rails.state.asked.length = 0
  })

  it('knows nothing until it has asked, and asks only when told to', async () => {
    assert.equal(accountKey.status(), null)
    assert.deepEqual(rails.state.asked, [])
    assert.deepEqual(await accountKey.look(), { account: { kept: false, hint: null } })
    assert.deepEqual(accountKey.status(), { kept: false, hint: null })
    assert.deepEqual(askedAboutKey(), ['GET /agent/key'])
  })

  it('gives the account the key the app is using, and says how the kept one ends', async () => {
    assert.deepEqual(await accountKey.send(), { account: { kept: true, hint: '…0001' } })
    assert.deepEqual(accountKey.status(), { kept: true, hint: '…0001' })
    assert.equal(rails.state.keys.get(EMAIL), KEY)
    assert.deepEqual(askedAboutKey(), ['POST /agent/key'])
  })

  it('sends a key the person just gave the app, in place of the one the account kept', async () => {
    await accountKey.send()
    assert.equal((await agentKey.give(OTHER_KEY)).refused, null)
    assert.deepEqual(await accountKey.send(), { account: { kept: true, hint: '…0002' } })
    assert.equal(rails.state.keys.get(EMAIL), OTHER_KEY)
  })

  it('has the account forget its key, and leaves the app its own', async () => {
    await accountKey.send()
    assert.deepEqual(await accountKey.forget(), { account: { kept: false, hint: null } })
    assert.equal(rails.state.keys.has(EMAIL), false)
    assert.equal(await agentKey.key(), KEY)
    // And the other way round: the app forgetting a key it was given asks the account nothing.
    await agentKey.give(OTHER_KEY)
    await accountKey.send()
    rails.state.asked.length = 0
    await agentKey.forget()
    assert.deepEqual(rails.state.asked, [])
    assert.equal(rails.state.keys.get(EMAIL), OTHER_KEY)
  })

  it('refuses to send when the app holds no key, without asking the server', async () => {
    const empty = shell({ agentKey: holding({}) })
    await empty.account.signIn(EMAIL, PASSWORD)
    assert.deepEqual(await empty.accountKey.send(), { account: null, accountFailed: 'The app has no API key to send.' })
    assert.deepEqual(askedAboutKey(), [])
  })

  it('never sends a Claude Code login: not one found where a key should be, nor one it is handed', async () => {
    const none = { account: null, accountFailed: 'The app has no API key to send.' }
    // Found in the environment, it is passed over, so the app holds no key.
    const found = shell({ agentKey: holding({ ANTHROPIC_API_KEY: LOGIN, CLAUDE_CODE_OAUTH_TOKEN: LOGIN }) })
    await found.account.signIn(EMAIL, PASSWORD)
    assert.deepEqual(await found.accountKey.send(), none)
    // And a holder that answered with one all the same is stopped here.
    const careless = shell({ agentKey: { key: async () => LOGIN } })
    await careless.account.signIn(EMAIL, PASSWORD)
    assert.deepEqual(await careless.accountKey.send(), none)
    assert.deepEqual(askedAboutKey(), [])
    // Copied and given, it is refused, and what goes is the key the app had before.
    assert.equal((await agentKey.give(LOGIN)).refused, 'login')
    await accountKey.send()
    assert.equal(rails.state.keys.get(EMAIL), KEY)
    assert.deepEqual(askedAboutKey(), ['POST /agent/key'])
    // Through all of it, nothing that went to the server had the login in it.
    assert.ok(rails.state.asked.length >= 3)
    assert.equal(JSON.stringify(rails.state.asked).includes(LOGIN), false)
  })

  it('says what the server said when it will not keep the key, and keeps what it knew', async () => {
    await accountKey.look()
    rails.state.keys.set(EMAIL, OTHER_KEY)
    // What the server sends back for a key it refuses, whatever its reason.
    const { fetch } = rails
    const refusing = new Account({
      dir,
      server: SERVER,
      fetch: (input, init) =>
        init.method === 'POST' && new URL(input).pathname === '/agent/key'
          ? new Response(JSON.stringify({ error: NOT_A_KEY }), { status: 422 })
          : fetch(input, init),
    })
    const refused = new AccountKey({ account: refusing, agentKey })
    assert.deepEqual(await refused.look(), { account: { kept: true, hint: '…0002' } })
    assert.deepEqual(await refused.send(), { account: { kept: true, hint: '…0002' }, accountFailed: NOT_A_KEY })
    assert.deepEqual(refused.status(), { kept: true, hint: '…0002' })
  })

  it('says so when the server cannot be reached, and keeps what it knew', async () => {
    await accountKey.send()
    rails.state.reachable = false
    const unreached = { account: { kept: true, hint: '…0001' }, accountFailed: 'account.example could not be reached.' }
    assert.deepEqual(await accountKey.look(), unreached)
    assert.deepEqual(await accountKey.send(), unreached)
    assert.deepEqual(await accountKey.forget(), unreached)
    assert.deepEqual(account.status().account, { email: EMAIL })
  })

  it('knows what the server said last when two things are asked at once', async () => {
    const [looked, sent, forgot, sentAgain] = await Promise.all([
      accountKey.look(),
      accountKey.send(),
      accountKey.forget(),
      accountKey.send(),
    ])
    assert.deepEqual(askedAboutKey(), ['GET /agent/key', 'POST /agent/key', 'DELETE /agent/key', 'POST /agent/key'])
    assert.deepEqual(looked, { account: { kept: false, hint: null } })
    assert.deepEqual(sent, { account: { kept: true, hint: '…0001' } })
    assert.deepEqual(forgot, { account: { kept: false, hint: null } })
    assert.deepEqual(sentAgain, { account: { kept: true, hint: '…0001' } })
    assert.deepEqual(accountKey.status(), { kept: true, hint: '…0001' })
  })

  it('never has the key in what it answers, and leaves it in no file but the app’s own', async () => {
    await agentKey.give(OTHER_KEY)
    const answers = [await accountKey.look(), await accountKey.send(), accountKey.status(), await accountKey.forget()]
    assert.equal(JSON.stringify(answers).includes(OTHER_KEY), false)
    // To the account's server, in the body of the one request that gives it.
    for (const { origin, method, path, headers, body } of rails.state.asked) {
      assert.equal(origin, SERVER)
      assert.equal(JSON.stringify(headers).includes(OTHER_KEY), false)
      assert.equal(String(body ?? '').includes(OTHER_KEY), method === 'POST' && path === '/agent/key')
    }
    assert.deepEqual(readdirSync(dir), [ACCOUNT_FILE])
    assert.equal(readFileSync(join(dir, ACCOUNT_FILE), 'utf8').includes(OTHER_KEY), false)
    assert.deepEqual(readdirSync(join(home, '.ambient-live')), ['agent.json'])
  })
})

describe('when who is signed in changes', () => {
  let account
  let accountKey
  beforeEach(async () => {
    ;({ account, accountKey } = shell())
    await account.signIn(EMAIL, PASSWORD)
    await accountKey.send()
  })

  it('no longer knows what the account kept once it is signed out', async () => {
    assert.deepEqual(accountKey.status(), { kept: true, hint: '…0001' })
    await account.signOut()
    assert.equal(accountKey.status(), null)
    assert.deepEqual(await accountKey.look(), { account: null })
    // Signing out is not forgetting: the account keeps its key for the website.
    assert.equal(rails.state.keys.get(EMAIL), KEY)
  })

  it('does not take one account’s key for another’s', async () => {
    await account.signIn(OTHER_EMAIL, PASSWORD)
    assert.equal(accountKey.status(), null)
    assert.deepEqual(await accountKey.look(), { account: { kept: false, hint: null } })
    assert.equal(rails.state.keys.has(OTHER_EMAIL), false)
  })

  it('drops an answer that comes back after the person signed out', async () => {
    let release
    rails.state.hold = new Promise((done) => {
      release = done
    })
    const looking = accountKey.look()
    // Let the question reach the server before anything changes.
    while (!rails.state.asked.some(({ method, path }) => method === 'GET' && path === '/agent/key')) {
      await new Promise((done) => setImmediate(done))
    }
    rails.state.hold = null
    await account.signOut()
    release()
    assert.deepEqual(await looking, { account: null })
    assert.equal(accountKey.status(), null)
  })

  it('does not give the next person’s account a key that was sent while the last one was signed in', async () => {
    let release
    rails.state.hold = new Promise((done) => {
      release = done
    })
    const looking = accountKey.look()
    while (!rails.state.asked.some(({ method, path }) => method === 'GET' && path === '/agent/key')) {
      await new Promise((done) => setImmediate(done))
    }
    rails.state.hold = null
    // Pressed while the first question is still out, so it waits its turn.
    const sending = accountKey.send()
    const forgetting = accountKey.forget()
    await account.signOut()
    await account.signIn(OTHER_EMAIL, PASSWORD)
    release()
    await looking
    const changed = { account: null, accountFailed: 'Who is signed in changed before the account was asked. Nothing was sent or changed there.' }
    assert.deepEqual(await sending, changed)
    assert.deepEqual(await forgetting, changed)
    // The other account was sent nothing, and nothing of it was asked.
    assert.equal(rails.state.keys.has(OTHER_EMAIL), false)
    assert.deepEqual(askedAboutKey(), ['POST /agent/key', 'GET /agent/key'])
    assert.equal(accountKey.status(), null)
    // Asked now, it is about who is signed in now.
    assert.deepEqual(await accountKey.look(), { account: { kept: false, hint: null } })
  })

  it('does not give the next person’s account a key the app was still finding when they signed in', async () => {
    // Finding the key can take seconds (a login shell is asked): long enough for someone else to take over.
    let found = null
    const slow = {
      key: () =>
        new Promise((done) => {
          found = () => done(OTHER_KEY)
        }),
    }
    const own = new AccountKey({ account, agentKey: slow })
    rails.state.asked.length = 0
    const sending = own.send()
    while (found === null) await new Promise((done) => setImmediate(done))
    await account.signOut()
    own.clear()
    await account.signIn(OTHER_EMAIL, PASSWORD)
    own.clear()
    found()
    assert.deepEqual(await sending, {
      account: null,
      accountFailed: 'Who is signed in changed before the account was asked. Nothing was sent or changed there.',
    })
    // Neither account was sent it: the first keeps the key it had, the other none.
    assert.equal(rails.state.keys.get(EMAIL), KEY)
    assert.equal(rails.state.keys.has(OTHER_EMAIL), false)
    assert.deepEqual(askedAboutKey(), [])
  })

  it('is signed out here, and knows nothing, when the server says the sign-in has ended', async () => {
    rails.state.tokens.clear()
    assert.deepEqual(await accountKey.look(), { account: null, accountFailed: SIGN_IN })
    assert.equal(accountKey.status(), null)
    assert.equal(account.status().account, null)
    // By itself too, where nobody told it of the change.
    const alone = new Account({ dir, server: SERVER, fetch: rails.fetch })
    await alone.signIn(EMAIL, PASSWORD)
    const unwired = new AccountKey({ account: alone, agentKey: holding() })
    await unwired.look()
    rails.state.tokens.clear()
    assert.deepEqual(await unwired.send(), { account: null, accountFailed: SIGN_IN })
    assert.equal(unwired.status(), null)
  })
})
