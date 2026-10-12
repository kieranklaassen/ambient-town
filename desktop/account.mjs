// The account, from the desktop app: signing in to the Rails app that keeps
// saved sessions, and asking it for them, so a session saved here opens in a
// browser or on another machine and the other way round.
//
// The app is no page of that site. A page signs in with a cookie; the app
// signs in at `/device` with the same email address and password and is
// handed a token, which goes with every request from then on. The requests
// are made here, in the shell, not in the page: the page says what it wants
// (`request`), and never sees the token or picks the server. What it may ask
// for is the short list below, the saved sessions with the audio of their
// takes and the audio files they use, who a session is shared with and a copy
// of it, the account's name and the invitations to the site, the pieces the
// account has published on the site's public place (the list, a piece
// announced, its file in slices, and its audio beside it when a playable
// piece has one, a piece deleted) and the account's
// SoundCloud (who is connected, a draft of the text, an upload and its
// audio), and nothing else on that server. Connecting to SoundCloud is not on
// the list: that is a browser's, on the site, where SoundCloud sends the
// person back to.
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
// The shell asks that server one more thing by itself, and this one whether
// anyone is signed in or not: whether there is a newer build of the app than
// this copy (`desktopUpdate`, the feed at `/desktop_update`). It says what
// this copy is (the machine, when the copy was built and from which commit)
// and nothing of the person. Signed in, the token goes with it as with any
// request, since a site in early access offers a build to those it knows.
// Not on the page's list either: `updater.mjs` asks, and tells the page.
//
// And one request to that server is the page's own: the socket of the line
// between the account's stations (`app/frontend/station/cable.ts`), which the
// page opens as a browser's page does. The page is told where the cable is
// (`cable`), and the shell adds the token to that socket's handshake as it
// leaves, for that address and no other (`cableSignIn`). So the token is in
// the request and still never in the page.
//
// Nothing here knows Electron: `fetch` is handed in, so the same class runs
// in a test against a server of the test's own.

import { randomBytes } from 'node:crypto'
import { mkdirSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

/** Where the account is, unless the shell is told otherwise (`AMBIENT_LIVE_SERVER`). */
export const DEFAULT_SERVER = 'https://ambient.town'
export const ACCOUNT_FILE = 'account.json'
/** How long the server gets to answer a question about who is signed in, about the key the account keeps, or about a newer build. */
const LOOK_TIMEOUT_MS = 8000

const NOT_SIGNED_IN = 'Sign in to save sessions and open them again.'
const NOT_SIGNED_IN_FOR_KEY = 'Sign in to keep an API key with the account.'
/** Where the account keeps an API key of its own. The shell asks there; the page cannot. */
const AGENT_KEY_PATH = '/agent/key'
/** The feed of newer builds of the app. The shell asks there; the page cannot. */
const UPDATE_PATH = '/desktop_update'

/** The id of a published piece or of an upload, as the page makes one and the server takes it. */
const UID = '[A-Za-z0-9_-]{8,64}'
/** Where a slice of a file lands: its byte offset, the one thing a path here says after a question mark. */
const AT_OFFSET = '/audio\\?offset=\\d{1,12}'
/** The same for the file of a playable piece that is published with audio beside it: the audio then goes to `/audio`. */
const PIECE_AT_OFFSET = '/piece\\?offset=\\d{1,12}'

/**
 * What the page may ask the server for: the saved sessions, their takes and
 * their audio files; of one saved session, who it is shared with, a copy of
 * it, and its audio by way of it, which is how the audio of a session someone
 * else shared is reached; the account's name; the invitations the site's
 * owner makes; the account's published pieces; the account's SoundCloud,
 * short of connecting it; the account's library of sounds; and the exports
 * it keeps. One line for each method and path, with nothing
 * before or after what the line says.
 */
const ALLOWED = [
  ['GET', /^\/arrangements$/],
  ['POST', /^\/arrangements$/],
  ['GET', /^\/arrangements\/\d+$/],
  ['PATCH', /^\/arrangements\/\d+$/],
  ['DELETE', /^\/arrangements\/\d+$/],
  ['GET', /^\/arrangements\/\d+\/shares$/],
  ['POST', /^\/arrangements\/\d+\/shares$/],
  ['DELETE', /^\/arrangements\/\d+\/shares\/\d+$/],
  ['DELETE', /^\/arrangements\/\d+\/shares\/mine$/],
  ['POST', /^\/arrangements\/\d+\/copy$/],
  ['GET', /^\/arrangements\/\d+\/takes$/],
  ['POST', /^\/arrangements\/\d+\/takes$/],
  ['GET', /^\/arrangements\/\d+\/takes\/[0-9a-z-]{1,64}$/],
  ['GET', /^\/arrangements\/\d+\/sound_files$/],
  ['POST', /^\/arrangements\/\d+\/sound_files$/],
  ['GET', /^\/arrangements\/\d+\/sound_files\/[0-9a-z-]{1,64}$/],
  ['GET', /^\/takes$/],
  ['POST', /^\/takes$/],
  ['GET', /^\/takes\/[0-9a-z-]{1,64}$/],
  ['GET', /^\/sound_files$/],
  ['POST', /^\/sound_files$/],
  ['GET', /^\/sound_files\/[0-9a-z-]{1,64}$/],
  ['PATCH', /^\/account$/],
  ['GET', /^\/invitations$/],
  ['POST', /^\/invitations$/],
  ['DELETE', /^\/invitations\/\d+$/],
  ['GET', /^\/published$/],
  ['POST', /^\/published$/],
  ['PUT', new RegExp(`^/published/${UID}${AT_OFFSET}$`)],
  ['PUT', new RegExp(`^/published/${UID}${PIECE_AT_OFFSET}$`)],
  ['DELETE', new RegExp(`^/published/${UID}$`)],
  ['GET', /^\/soundcloud\/connection$/],
  ['DELETE', /^\/soundcloud\/connection$/],
  ['POST', /^\/soundcloud\/draft$/],
  ['POST', /^\/soundcloud\/uploads$/],
  ['GET', new RegExp(`^/soundcloud/uploads/${UID}$`)],
  ['PUT', new RegExp(`^/soundcloud/uploads/${UID}${AT_OFFSET}$`)],
  ['POST', new RegExp(`^/soundcloud/uploads/${UID}/retry$`)],
  ['GET', /^\/library$/],
  ['POST', /^\/library$/],
  ['DELETE', /^\/library\/\d+$/],
  ['GET', /^\/exports$/],
  ['POST', /^\/exports$/],
  ['PUT', new RegExp(`^/exports/${UID}${AT_OFFSET}$`)],
  ['DELETE', new RegExp(`^/exports/${UID}$`)],
]

/**
 * The audio the page asks for by an address of its own, as it asks a page of
 * the site's (`main.mjs` hands such a request here): a sound of the library,
 * and an export the account keeps. It is passed on as it arrives, so a long
 * file is never held whole.
 */
const AUDIO = [/^\/library\/\d+\/audio$/, new RegExp(`^/exports/${UID}/audio$`)]

/** True for a path whose audio the shell fetches from the account for the page. */
export const isAccountAudio = (path) => typeof path === 'string' && AUDIO.some((shape) => shape.test(path))

/** What of the server's answer about a file is passed on to the page with it. */
const AUDIO_HEADERS = ['content-type', 'content-length', 'content-range', 'accept-ranges', 'content-disposition']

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

/** Where a server takes a station's socket: `wss://ambient.town/cable` for `https://ambient.town`. */
function cableAddress(server) {
  const url = new URL('/cable', server)
  url.protocol = url.protocol === 'https:' ? 'wss:' : 'ws:'
  return url.href
}

/**
 * What is kept and told of who is signed in, from what the server says of an
 * account or the app's own file kept of one: its address, the name other
 * people see, an id that is not the address, and whether it makes
 * invitations. Each is taken by its name, so nothing else that is said there
 * comes with it. Null where no address is said.
 */
function accountFrom(said) {
  if (typeof said?.email !== 'string') return null
  return {
    email: said.email,
    name: typeof said.name === 'string' ? said.name : null,
    id: typeof said.id === 'string' ? said.id : null,
    invites: said.invites === true,
  }
}

/**
 * A form as a browser would send it, built here so that any `fetch` can
 * carry it: its fields, one given as a list being a part for each entry (the
 * tags of a piece), and its files, each under its own field.
 */
export function multipart(fields, files = []) {
  const boundary = `----ambient-town-${randomBytes(12).toString('hex')}`
  const safe = (text) => String(text).replace(/["\r\n]/g, '_')
  const parts = []
  for (const [name, given] of Object.entries(fields)) {
    for (const value of Array.isArray(given) ? given : [given]) {
      parts.push(Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="${safe(name)}"\r\n\r\n${value}\r\n`))
    }
  }
  for (const file of files) {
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

/** A field's value as a form takes one: a line of text, or a list of them. */
const isValue = (value) => typeof value === 'string' || (Array.isArray(value) && value.every((entry) => typeof entry === 'string'))

/** A file as a form takes one: its field, what it is called and is, and its bytes. */
const isFile = (file) =>
  typeof file?.field === 'string' && typeof file.name === 'string' && typeof file.type === 'string' && file.bytes instanceof Uint8Array

export class Account {
  #dir
  #server
  #cable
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
   * @param {(status: ReturnType<Account['status']>) => void} [options.onChange]  Hears of it when whether there is a server or who is signed in changes: the server answered for the first time, someone signed in or out, a sign-in ended.
   */
  constructor({ dir, server = DEFAULT_SERVER, fetch = globalThis.fetch, device = 'Ambient Town desktop', onChange }) {
    this.#dir = dir
    this.#server = serverOrigin(server) ?? DEFAULT_SERVER
    this.#cable = cableAddress(this.#server)
    this.#fetch = fetch
    this.#device = device
    this.#onChange = onChange
    this.#kept = this.#read()
  }

  get #file() {
    return join(this.#dir, ACCOUNT_FILE)
  }

  #read() {
    const none = { account: null, token: null, seen: false }
    let kept
    try {
      kept = JSON.parse(readFileSync(this.#file, 'utf8'))
    } catch {
      // No file yet, or one that cannot be read: nobody is signed in.
      return none
    }
    // A sign-in is to one server: pointed at another, the app starts signed out.
    if (kept?.server !== this.#server) return none
    // A file from before an account had a name says its address alone: the rest is not known until the server is asked.
    const account = typeof kept.token === 'string' && kept.token !== '' ? accountFrom(kept) : null
    return { account, token: account ? kept.token : null, seen: kept.seen === true || account !== null }
  }

  /**
   * Whether there is a server, and who is signed in, by their address: what
   * `onChange` hears a change of. What else the server comes to say of the
   * same account, a name it was given, is no change in who that is.
   */
  #standing() {
    const { account, token, seen } = this.#kept
    return JSON.stringify([seen, token ? account.email : null])
  }

  #write(next) {
    const before = this.#standing()
    this.#kept = next
    if (this.#standing() !== before) this.#onChange?.(this.status())
    // The token is a password: the file is the owner's alone, and never half written.
    const temp = `${this.#file}.${process.pid}.${randomBytes(4).toString('hex')}.tmp`
    try {
      mkdirSync(this.#dir, { recursive: true })
      const { account, token, seen } = next
      const who = token ? { email: account.email, name: account.name, id: account.id, invites: account.invites, token } : {}
      const kept = { version: 1, server: this.#server, seen, ...who }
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
   * in: their `email`, their `name` and `id` (null where the server has said
   * none) and whether the account `invites`. Never the token.
   */
  status() {
    const { account, token, seen } = this.#kept
    return { server: serverName(this.#server), address: this.#server, available: seen, account: token ? accountFrom(account) : null }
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
   * Where the server's cable is, as a socket's address (`wss://…/cable`): the
   * one address the shell adds the sign-in for. The same whoever is signed in.
   */
  get cableAddress() {
    return this.#cable
  }

  /**
   * What the page is told of the line to the account's other stations: the
   * address to open its socket at, or null while nobody is signed in and
   * there is no line to hold. Never the token.
   */
  cable() {
    return this.#kept.token ? this.#cable : null
  }

  /**
   * The sign-in for the handshake of a socket to `url`, as the headers to add
   * to it: for the cable's own address, to the letter, while someone is signed
   * in. Null for every other address, so the token leaves in no request the
   * page thinks up.
   */
  cableSignIn(url) {
    return this.#kept.token && url === this.#cable ? this.#bearer() : null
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
        if (response.status === 401) this.#write({ account: null, token: null, seen: true })
        else if (response.ok) {
          const answer = await response.json().catch(() => null)
          const account = accountFrom(answer?.account) ?? this.#kept.account
          const same = JSON.stringify(account) === JSON.stringify(this.#kept.account)
          if (!same || !this.#kept.seen) this.#write({ ...this.#kept, account, seen: true })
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
    const signedIn = accountFrom(answer?.account)
    if (!signedIn || typeof answer.token !== 'string' || answer.token === '') {
      return { error: `${serverName(this.#server)} did not say who signed in.`, status: 502 }
    }
    this.#write({ account: signedIn, token: answer.token, seen: true })
    return { account: this.status().account }
  }

  /** Signs out here, and tells the server so the token is no good anywhere. Signed out here even when it cannot be told. */
  async signOut() {
    const { token } = this.#kept
    if (!token) return this.status()
    const headers = this.#bearer()
    this.#write({ account: null, token: null, seen: true })
    try {
      await this.#send('DELETE', '/device', { headers, timeoutMs: LOOK_TIMEOUT_MS })
    } catch {
      // The server keeps a session nobody holds the token of.
    }
    return this.status()
  }

  /**
   * One request of the page's to the account, with the token added here.
   * `json` is sent as JSON; `form` is fields, any of them a list, with the
   * files that go with them (`files`: each a field, name, type and bytes);
   * `bytes` is sent as it is, as a slice of a piece's audio or of an export
   * is. Answers `{ status, type, body }` with the answer's bytes, `status` 0
   * when the server could not be reached, a 401 of its own making when
   * nobody is signed in and a 403 when the path is not the page's to ask.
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
      const files = form?.files ?? []
      const whole =
        typeof fields === 'object' &&
        Array.isArray(files) &&
        Object.values(fields).every(isValue) &&
        files.every(isFile) &&
        Object.keys(fields).length + files.length > 0
      if (!whole) return refuse(422, 'There was nothing to send.')
      const sent = multipart(fields, files)
      headers = { ...headers, 'Content-Type': sent.type }
      body = sent.body
    } else if (raw !== undefined) {
      if (!(raw instanceof Uint8Array) || raw.byteLength === 0) return refuse(422, 'There was nothing to send.')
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
    if (response.status === 401) this.#write({ account: null, token: null, seen: true })
    return { status: response.status, type: response.headers.get('content-type') ?? '', body: bytes }
  }

  /**
   * A sound of the library or a kept export, for the page's own request for
   * it (`isAccountAudio`): the server's answer with its body still arriving,
   * so the page is handed the file as it comes. `range` is the part the page
   * asked for, if it asked for one. Signed out, or asked for anything else,
   * the answer is the shell's own refusal; a server that cannot be reached
   * is answered 502.
   */
  async audio(path, range) {
    const refuse = (status, error) =>
      new Response(JSON.stringify({ error }), { status, headers: { 'content-type': 'application/json' } })
    if (!isAccountAudio(path)) return refuse(403, 'The app does not ask the account for that.')
    if (!this.#kept.token) return refuse(401, NOT_SIGNED_IN)

    let response
    try {
      response = await this.#send('GET', path, {
        headers: { ...this.#bearer(), Accept: '*/*', ...(typeof range === 'string' && range !== '' ? { Range: range } : {}) },
      })
    } catch {
      return refuse(502, `${serverName(this.#server)} could not be reached.`)
    }
    // The sign-in was ended somewhere else: signed out here too, as for any request of the page's.
    if (response.status === 401) this.#write({ account: null, token: null, seen: true })
    const headers = {}
    for (const name of AUDIO_HEADERS) {
      const said = response.headers.get(name)
      if (said !== null) headers[name] = said
    }
    return new Response(response.body, { status: response.status, headers })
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
    if (response.status === 401) this.#write({ account: null, token: null, seen: true })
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

  /**
   * Asks the feed whether there is a newer build of the app than the copy
   * `query` describes (its fields, as `updater.mjs` gives them). Sent with
   * the token while someone is signed in and without one while nobody is: the
   * feed answers either. Answers `{ status, answer }`: the status the server
   * answered and what it said as JSON, null where it said none (a 204 says
   * nothing: there is nothing newer), and `status` 0 when the server could
   * not be reached. Nothing is made of the answer here, and nothing of it is
   * about the sign-in: whether a token still holds is `look`'s to find out.
   * For the shell, not the page.
   */
  async desktopUpdate(query) {
    const asked = new URLSearchParams(query ?? {}).toString()
    try {
      const response = await this.#send('GET', `${UPDATE_PATH}${asked === '' ? '' : `?${asked}`}`, {
        headers: this.#kept.token ? this.#bearer() : {},
        timeoutMs: LOOK_TIMEOUT_MS,
      })
      return { status: response.status, answer: await response.json().catch(() => null) }
    } catch {
      return { status: 0, answer: null }
    }
  }
}
