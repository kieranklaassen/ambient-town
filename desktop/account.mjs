// The account, from the desktop app: signing in to the Rails app that keeps
// saved sessions, and asking it for them, so a session saved here opens in a
// browser or on another machine and the other way round.
//
// The app is no page of that site. A page signs in with a cookie; the app
// signs in at `/device` with the same email address and password and is
// handed a token, which goes with every request from then on. The requests
// are made here, in the shell, not in the page: the page says what it wants
// (`request`), and never sees the token or picks the server. What it may ask
// for is the short list below: the saved sessions with the audio of their
// takes and the audio files they use, and the account's SoundCloud (who is
// connected, a draft of the text, an upload and its audio). Nothing else on
// that server. Connecting to SoundCloud is not on the list: that is a
// browser's, on the site, where SoundCloud sends the person back to.
//
// The token is kept in `account.json` in the app's own folder, readable by
// the owner alone, as the agent's key is. It is not put in the system's
// keychain: an app that is rebuilt often would be asked for it at every
// build. The password is sent once and kept nowhere.
//
// One more thing goes to that server, and only when the shell sends it: the
// API key the app's agent runs on, which the account then keeps, so the agent
// on the website can ask its model with it (`agentKey`, `keepAgentKey`,
// `forgetAgentKey`). Those are the shell's to call and not on the page's
// list. The key goes in that one request and is kept nowhere here, and the
// server never hands it back: it says whether it keeps one and how it ends.
//
// Nothing here knows Electron: `fetch` is handed in, so the same class runs
// in a test against a server of the test's own.

import { randomBytes } from 'node:crypto'
import { mkdirSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

/** Where the account is, unless the shell is told otherwise (`AMBIENT_LIVE_SERVER`). */
export const DEFAULT_SERVER = 'https://ambient.town'
export const ACCOUNT_FILE = 'account.json'
/** How long the server gets to answer a question about who is signed in, or about the key the account keeps. */
const LOOK_TIMEOUT_MS = 8000

const NOT_SIGNED_IN = 'Sign in to save sessions and open them again.'
const NOT_SIGNED_IN_FOR_KEY = 'Sign in to keep an API key with the account.'
/** Where the account keeps an API key of its own. The shell asks there; the page cannot. */
const AGENT_KEY_PATH = '/agent/key'

/** An upload's id, as the page makes it and the server takes it. */
const UPLOAD = '[A-Za-z0-9_-]{8,64}'

/** What the page may ask the server for: the saved sessions, their takes and their audio files, and the account's SoundCloud. */
const ALLOWED = [
  ['GET', /^\/arrangements$/],
  ['POST', /^\/arrangements$/],
  ['GET', /^\/arrangements\/\d+$/],
  ['PATCH', /^\/arrangements\/\d+$/],
  ['DELETE', /^\/arrangements\/\d+$/],
  ['GET', /^\/takes$/],
  ['POST', /^\/takes$/],
  ['GET', /^\/takes\/[0-9a-z-]{1,64}$/],
  ['GET', /^\/sound_files$/],
  ['POST', /^\/sound_files$/],
  ['GET', /^\/sound_files\/[0-9a-z-]{1,64}$/],
  ['GET', /^\/soundcloud\/connection$/],
  ['DELETE', /^\/soundcloud\/connection$/],
  ['POST', /^\/soundcloud\/draft$/],
  ['POST', /^\/soundcloud\/uploads$/],
  ['GET', new RegExp(`^/soundcloud/uploads/${UPLOAD}$`)],
  ['PUT', new RegExp(`^/soundcloud/uploads/${UPLOAD}/audio\\?offset=\\d{1,12}$`)],
  ['POST', new RegExp(`^/soundcloud/uploads/${UPLOAD}/retry$`)],
]

const allowed = (method, path) =>
  typeof method === 'string' && typeof path === 'string' && ALLOWED.some(([verb, shape]) => verb === method && shape.test(path))

/** `ambient.town`: the server as a person would name it. */
export function serverName(server) {
  try {
    return new URL(server).host
  } catch {
    return String(server)
  }
}

/** A server's address with nothing after the host, or null for what is not an http address. */
export function serverOrigin(server) {
  try {
    const url = new URL(String(server ?? '').trim())
    return url.protocol === 'https:' || url.protocol === 'http:' ? url.origin : null
  } catch {
    return null
  }
}

/** A form with one file in it, as a browser would send it: built here so that any `fetch` can carry it. */
export function multipart(fields, file) {
  const boundary = `----ambient-town-${randomBytes(12).toString('hex')}`
  const safe = (text) => String(text).replace(/["\r\n]/g, '_')
  const parts = []
  for (const [name, given] of Object.entries(fields)) {
    // A field given more than once, as a list's entries are, is a part for each.
    for (const value of Array.isArray(given) ? given : [given]) {
      parts.push(Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="${safe(name)}"\r\n\r\n${value}\r\n`))
    }
  }
  if (file) {
    parts.push(
      Buffer.from(
        `--${boundary}\r\nContent-Disposition: form-data; name="${safe(file.field)}"; filename="${safe(file.name)}"\r\nContent-Type: ${safe(file.type)}\r\n\r\n`,
      ),
      Buffer.from(file.bytes.buffer, file.bytes.byteOffset, file.bytes.byteLength),
      Buffer.from('\r\n'),
    )
  }
  parts.push(Buffer.from(`--${boundary}--\r\n`))
  return { type: `multipart/form-data; boundary=${boundary}`, body: Buffer.concat(parts) }
}

export class Account {
  #dir
  #server
  #fetch
  #device
  #onChange
  #kept

  /**
   * @param {object} options
   * @param {string} options.dir  The app's own folder: `account.json` is kept there.
   * @param {string} [options.server]  The Rails app's address.
   * @param {typeof fetch} [options.fetch]
   * @param {string} [options.device]  What the app calls itself to the server: it is kept with the sign-in.
   * @param {(status: ReturnType<Account['status']>) => void} [options.onChange]  Hears of it when what `status` answers changes: the server answered for the first time, someone signed in or out, a sign-in ended.
   */
  constructor({ dir, server = DEFAULT_SERVER, fetch = globalThis.fetch, device = 'Ambient Town desktop', onChange }) {
    this.#dir = dir
    this.#server = serverOrigin(server) ?? DEFAULT_SERVER
    this.#fetch = fetch
    this.#device = device
    this.#onChange = onChange
    this.#kept = this.#read()
  }

  get #file() {
    return join(this.#dir, ACCOUNT_FILE)
  }

  #read() {
    const none = { email: null, token: null, seen: false }
    let kept
    try {
      kept = JSON.parse(readFileSync(this.#file, 'utf8'))
    } catch {
      // No file yet, or one that cannot be read: nobody is signed in.
      return none
    }
    // A sign-in is to one server: pointed at another, the app starts signed out.
    if (kept?.server !== this.#server) return none
    const signedIn = typeof kept.email === 'string' && typeof kept.token === 'string' && kept.token !== ''
    return { email: signedIn ? kept.email : null, token: signedIn ? kept.token : null, seen: kept.seen === true || signedIn }
  }

  #write(next) {
    const before = JSON.stringify(this.status())
    this.#kept = next
    if (JSON.stringify(this.status()) !== before) this.#onChange?.(this.status())
    // The token is a password: the file is the owner's alone, and never half written.
    const temp = `${this.#file}.${process.pid}.${randomBytes(4).toString('hex')}.tmp`
    try {
      mkdirSync(this.#dir, { recursive: true })
      const { email, token, seen } = next
      const kept = { version: 1, server: this.#server, seen, ...(token ? { email, token } : {}) }
      writeFileSync(temp, `${JSON.stringify(kept, null, 1)}\n`, { mode: 0o600 })
      renameSync(temp, this.#file)
    } catch {
      // Not written down: the sign-in holds until the app closes.
      rmSync(temp, { force: true })
    }
  }

  /**
   * What the page shows: the server's name and its address, for a link to
   * what is only done there, whether there is one to sign in to (it has
   * answered at some time, here or at an earlier launch), and who is signed
   * in. Never the token.
   */
  status() {
    const { email, token, seen } = this.#kept
    return { server: serverName(this.#server), address: this.#server, available: seen, account: token ? { email } : null }
  }

  async #send(method, path, { headers = {}, body, timeoutMs } = {}) {
    return this.#fetch(`${this.#server}${path}`, {
      method,
      headers: { Accept: 'application/json', 'User-Agent': this.#device, ...headers },
      ...(body === undefined ? {} : { body }),
      redirect: 'error',
      ...(timeoutMs ? { signal: AbortSignal.timeout(timeoutMs) } : {}),
    })
  }

  #bearer() {
    return { Authorization: `Bearer ${this.#kept.token}` }
  }

  /**
   * Asks the server how things stand: signed in, whether the token is still
   * good (signing out elsewhere, or a deleted session, ends it); signed out,
   * whether the server is there at all. A server that cannot be reached
   * changes nothing: the app may be off the network for a while.
   */
  async look() {
    try {
      if (this.#kept.token) {
        const response = await this.#send('GET', '/device', { headers: this.#bearer(), timeoutMs: LOOK_TIMEOUT_MS })
        if (response.status === 401) this.#write({ email: null, token: null, seen: true })
        else if (response.ok) {
          const answer = await response.json().catch(() => null)
          const email = typeof answer?.account?.email === 'string' ? answer.account.email : this.#kept.email
          if (email !== this.#kept.email || !this.#kept.seen) this.#write({ ...this.#kept, email, seen: true })
        }
      } else if (!this.#kept.seen) {
        const response = await this.#send('GET', '/up', { headers: { Accept: '*/*' }, timeoutMs: LOOK_TIMEOUT_MS })
        if (response.ok) this.#write({ ...this.#kept, seen: true })
      }
    } catch {
      // Not reachable right now.
    }
    return this.status()
  }

  /**
   * Signs in. Answers `{ account }`, or `{ error, status }` with what the
   * server said (`status` 0 when it could not be reached).
   */
  async signIn(email, password) {
    if (typeof email !== 'string' || typeof password !== 'string') {
      return { error: 'Give an email address and a password.', status: 422 }
    }
    let response
    try {
      response = await this.#send('POST', '/device', {
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email_address: email, password }),
      })
    } catch {
      return { error: `${serverName(this.#server)} could not be reached.`, status: 0 }
    }
    const answer = await response.json().catch(() => null)
    if (!response.ok) {
      const said = typeof answer?.error === 'string' ? answer.error : `${serverName(this.#server)} answered ${response.status}.`
      return { error: said, status: response.status }
    }
    const signedIn = typeof answer?.account?.email === 'string' ? answer.account.email : null
    if (!signedIn || typeof answer.token !== 'string' || answer.token === '') {
      return { error: `${serverName(this.#server)} did not say who signed in.`, status: 502 }
    }
    this.#write({ email: signedIn, token: answer.token, seen: true })
    return { account: { email: signedIn } }
  }

  /** Signs out here, and tells the server so the token is no good anywhere. Signed out here even when it cannot be told. */
  async signOut() {
    const { token } = this.#kept
    if (!token) return this.status()
    const headers = this.#bearer()
    this.#write({ email: null, token: null, seen: true })
    try {
      await this.#send('DELETE', '/device', { headers, timeoutMs: LOOK_TIMEOUT_MS })
    } catch {
      // The server keeps a session nobody holds the token of.
    }
    return this.status()
  }

  /**
   * One request of the page's to the account, with the token added here.
   * `json` is sent as JSON; `form` is fields, any of them a list, with at
   * most one file (`file`: field, name, type, bytes); `bytes` is sent as it
   * is, as a slice of an upload's audio is. Answers `{ status, type, body }`
   * with the answer's bytes, `status` 0 when the server could not be reached,
   * a 401 of its own making when nobody is signed in and a 403 when the path
   * is not the page's to ask.
   */
  async request({ method, path, json, form, bytes: raw } = {}) {
    const refuse = (status, error) => ({
      status,
      type: 'application/json',
      body: new Uint8Array(Buffer.from(JSON.stringify({ error }))),
    })
    if (!allowed(method, path)) return refuse(403, 'The app does not ask the account for that.')
    if (!this.#kept.token) return refuse(401, NOT_SIGNED_IN)

    let headers = this.#bearer()
    let body
    if (form !== undefined) {
      const fields = form?.fields ?? {}
      const file = form?.file
      const whole = file === undefined ? Object.keys(fields).length > 0 : file?.bytes instanceof Uint8Array
      if (!whole) return refuse(422, 'There was nothing to send.')
      const sent = multipart(fields, file)
      headers = { ...headers, 'Content-Type': sent.type }
      body = sent.body
    } else if (raw !== undefined) {
      if (!(raw instanceof Uint8Array)) return refuse(422, 'There was nothing to send.')
      headers = { ...headers, 'Content-Type': 'application/octet-stream' }
      body = Buffer.from(raw.buffer, raw.byteOffset, raw.byteLength)
    } else if (json !== undefined) {
      headers = { ...headers, 'Content-Type': 'application/json' }
      body = typeof json === 'string' ? json : JSON.stringify(json)
    }

    let response
    let bytes
    try {
      response = await this.#send(method, path, { headers, body })
      bytes = new Uint8Array(await response.arrayBuffer())
    } catch {
      return { status: 0, type: '', body: new Uint8Array() }
    }
    // The sign-in was ended somewhere else: signed out here too, so the page says so.
    if (response.status === 401) this.#write({ email: null, token: null, seen: true })
    return { status: response.status, type: response.headers.get('content-type') ?? '', body: bytes }
  }

  /**
   * One question of the shell's about the API key the account keeps. Answers
   * `{ kept, hint }`: whether the account keeps a key of its own, and how
   * that key ends. Or `{ error, status }` with what the server said, `status`
   * 0 when it could not be reached, and a 401 of its own making when nobody
   * is signed in. The key is in the request's body and nowhere else: not in
   * an answer, and not in what is said when something goes wrong.
   */
  async #askAboutAgentKey(method, json) {
    if (!this.#kept.token) return { error: NOT_SIGNED_IN_FOR_KEY, status: 401 }
    const name = serverName(this.#server)
    let response
    try {
      response = await this.#send(method, AGENT_KEY_PATH, {
        headers: { ...this.#bearer(), ...(json === undefined ? {} : { 'Content-Type': 'application/json' }) },
        ...(json === undefined ? {} : { body: JSON.stringify(json) }),
        timeoutMs: LOOK_TIMEOUT_MS,
      })
    } catch {
      return { error: `${name} could not be reached.`, status: 0 }
    }
    const answer = await response.json().catch(() => null)
    // The sign-in was ended somewhere else: signed out here too, as for a request of the page's.
    if (response.status === 401) this.#write({ email: null, token: null, seen: true })
    if (!response.ok) {
      const said = typeof answer?.error === 'string' ? answer.error : `${name} answered ${response.status}.`
      return { error: said, status: response.status }
    }
    // An answer that says nothing is not taken for "keeps none": after a key was sent, that would be a guess.
    if (answer === null || typeof answer !== 'object') {
      return { error: `${name} did not say whether the account keeps a key.`, status: 502 }
    }
    // No `key` at all is a server whose model is not Anthropic's: the account keeps none there.
    const hint = typeof answer.key?.hint === 'string' ? answer.key.hint : null
    return { kept: hint !== null, hint }
  }

  /** Whether the account keeps an API key of its own, and how it ends. For the shell, not the page. */
  agentKey() {
    return this.#askAboutAgentKey('GET')
  }

  /**
   * Gives the account `apiKey` to keep, in place of any it kept. The server
   * may refuse it (a 422), and its sentence says why. For the shell, which
   * sends the key the app is using and nothing else.
   */
  keepAgentKey(apiKey) {
    if (typeof apiKey !== 'string' || apiKey === '') {
      return Promise.resolve({ error: 'There was no API key to send.', status: 422 })
    }
    return this.#askAboutAgentKey('POST', { api_key: apiKey })
  }

  /** Has the account forget the API key it keeps. For the shell, not the page. */
  forgetAgentKey() {
    return this.#askAboutAgentKey('DELETE')
  }
}
