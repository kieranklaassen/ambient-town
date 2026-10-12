// Newer builds of the app. A packaged app carries a stamp that says what it
// is (`build.json`, written by `package.mjs`), and the site keeps a feed,
// `/desktop_update`, that tells a copy whether there is something newer than
// it. The shell asks that feed by itself, a little after the app has started
// and then every few hours, and whenever the person asks.
//
// A copy signed with a Developer ID, packaged, on a Mac can fetch the newer
// build and put it in: that is Electron's own updater (`installer` here),
// which is handed the address the feed gave and does the rest. A Mac refuses
// that of an app that is not signed with a Developer ID, so for every other
// copy the installer is never touched at all, and the person is told where
// the newer build is to download.
//
// Nothing here restarts the app, quits it or shows a dialog: the person is
// playing. A build that has come down goes in when the app next quits, and
// `restart` is for the person to ask for.
//
// What the feed answers is not taken on its word. The addresses in it are
// used only when they are the server's own, and what is told to the page is
// taken from it by name and by type. The build that comes down is checked
// again by the Mac's updater, which takes one signed as this copy is.
//
// Nothing here knows Electron: the request to the feed, the installer and the
// browser are handed in, so the same class runs in a test with answers of the
// test's own.

import { randomBytes } from 'node:crypto'
import { mkdirSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

import { DEFAULT_SERVER, serverName, serverOrigin } from './account.mjs'

/** Where it is kept whether the app looks by itself, in the app's own folder. */
export const UPDATES_FILE = 'updates.json'
/** The first look, this long after the app has started: the window and the audio come first. */
const FIRST_LOOK_MS = 20_000
/** And then this often, for an app that is left open for days. */
const LOOK_EVERY_MS = 6 * 60 * 60 * 1000

/** How a build may say it is signed. */
const SIGNED = ['developer-id', 'ad-hoc', 'none']
const COMMIT = /^[0-9a-f]{40}$/

const NOT_PUT_IN = 'The newer build could not be put in by itself. It is on the download page.'
const RESTART_HELD = 'The app did not restart: something is still being sent. The newer build goes in when you quit.'

/** One build told from another, by what the feed said of it. */
const buildKey = (update) => JSON.stringify([update.version, update.commit, update.publishedAt])

/**
 * A stamp, from what a file says: its fields taken by their names and types,
 * so nothing else that is said there comes with them. Null for what names no
 * version or no time it was built at: that is no stamp.
 */
function buildFrom(said) {
  if (typeof said?.version !== 'string' || said.version === '') return null
  if (typeof said.built_at !== 'string' || Number.isNaN(Date.parse(said.built_at))) return null
  return {
    version: said.version,
    commit: typeof said.commit === 'string' && COMMIT.test(said.commit) ? said.commit : '',
    arch: typeof said.arch === 'string' ? said.arch : '',
    platform: typeof said.platform === 'string' ? said.platform : '',
    signed: SIGNED.includes(said.signed) ? said.signed : 'none',
    compat: Number.isInteger(said.compat) ? said.compat : null,
    built_at: said.built_at,
  }
}

/**
 * The stamp in `file`, which a packaged app carries beside its own code; null
 * for a file that is not there or is not one. An app run from a checkout has
 * none, and so nothing to compare a newer build with.
 */
export function readBuild(file) {
  try {
    return buildFrom(JSON.parse(readFileSync(file, 'utf8')))
  } catch {
    return null
  }
}

/** The first seven characters of a commit, as a person tells one build from another; null where none is said. */
const shortCommit = (commit) => (typeof commit === 'string' && /^[0-9a-f]{7,40}$/.test(commit) ? commit.slice(0, 7) : null)

export class Updater {
  #build
  #platform
  #arch
  #canInstall
  #ask
  #installer
  #open
  #dir
  #origin
  #name
  #onChange
  #now
  #timers
  #firstMs
  #everyMs

  #automatic
  #state = 'idle'
  #update = null
  #error = null
  #checkedAt = null
  /** The look under way, which another joins, and whether the person asked for it. */
  #looking = null
  #asked = false
  /** The build the installer gave up on (`buildKey`): it is handed that one again when the person asks, not by itself. Another build is another try. */
  #gaveUpOn = null
  /** The app is up: the looks it makes by itself are timed from then. */
  #started = false
  #first = null
  #every = null
  /** What `onChange` was last told, as one string: it is told again only of something else. */
  #told

  /**
   * @param {object} options
   * @param {NonNullable<ReturnType<typeof readBuild>>} options.build  This copy's stamp.
   * @param {string} [options.platform]  The machine's, as `process.platform` says it.
   * @param {string} [options.arch]  The machine's chips, as `process.arch` says them.
   * @param {boolean} options.packaged  The app is a packaged one, not run from a checkout.
   * @param {(query: Record<string, string>) => Promise<{ status: number, answer: unknown }>} options.ask
   *   One request to the feed with these fields: the status it answered and what it said, `status` 0 when the site could not be reached.
   * @param {object} options.installer  Electron's `autoUpdater`: `setFeedURL`, `checkForUpdates`, `quitAndInstall`, and the events `update-downloaded`, `update-not-available` and `error`.
   * @param {(url: string) => unknown} options.open  Opens an address in the browser.
   * @param {string} options.dir  The app's own folder: `updates.json` is kept there.
   * @param {string} [options.server]  The site's address: the only one an address in the feed's answer may be at.
   * @param {(status: ReturnType<Updater['status']>) => void} [options.onChange]  Hears of every change in what `status` answers.
   * @param {() => Date} [options.now]
   * @param {object} [options.timers]  `setTimeout`, `setInterval`, `clearTimeout` and `clearInterval`, for a test to stand in for.
   */
  constructor({
    build,
    platform = process.platform,
    arch = process.arch,
    packaged,
    ask,
    installer,
    open,
    dir,
    server,
    onChange = () => {},
    now = () => new Date(),
    timers = { setTimeout, setInterval, clearTimeout, clearInterval },
    firstMs = FIRST_LOOK_MS,
    everyMs = LOOK_EVERY_MS,
  }) {
    this.#build = build
    this.#platform = platform
    this.#arch = arch
    // A Mac's updater takes a newer build only into an app signed with a Developer ID, and only a packaged app is one to swap.
    this.#canInstall = build.signed === 'developer-id' && platform === 'darwin' && packaged === true
    this.#ask = ask
    this.#installer = installer
    this.#open = open
    this.#dir = dir
    // Told something that is no address, it keeps to the app's own server, as the account does.
    this.#origin = serverOrigin(server) ?? DEFAULT_SERVER
    this.#name = serverName(this.#origin)
    this.#onChange = onChange
    this.#now = now
    this.#timers = timers
    this.#firstMs = firstMs
    this.#everyMs = everyMs
    this.#automatic = this.#read()
    this.#told = JSON.stringify(this.status())
    // The installer is listened to only by a copy that will ask something of it.
    if (this.#canInstall) {
      installer.on('update-downloaded', this.#onDownloaded)
      installer.on('update-not-available', this.#onNotPutIn)
      installer.on('error', this.#onNotPutIn)
    }
  }

  get #file() {
    return join(this.#dir, UPDATES_FILE)
  }

  /** Whether the app looks by itself: it does until the person says otherwise. */
  #read() {
    try {
      return JSON.parse(readFileSync(this.#file, 'utf8'))?.automatic !== false
    } catch {
      // Nothing kept yet, or a file that cannot be read.
      return true
    }
  }

  #keep() {
    // Written beside the file and moved over it, so it is never half written.
    const temp = `${this.#file}.${process.pid}.${randomBytes(4).toString('hex')}.tmp`
    try {
      mkdirSync(this.#dir, { recursive: true })
      writeFileSync(temp, `${JSON.stringify({ version: 1, automatic: this.#automatic }, null, 1)}\n`)
      renameSync(temp, this.#file)
    } catch {
      // Not written down: the choice holds until the app closes.
      try {
        rmSync(temp, { force: true })
      } catch {
        // Nowhere to have left half a file either.
      }
    }
  }

  /** A newer build can be downloaded and put in from here: this copy is signed with a Developer ID, packaged, on a Mac. */
  get canInstall() {
    return this.#canInstall
  }

  /** Where a person downloads the app, when the feed names no page of the site's own. */
  get #download() {
    return `${this.#origin}/download`
  }

  /** What the page may know: this copy, whether there is a newer one and how far along it is. */
  status() {
    const { version, commit, built_at: builtAt } = this.#build
    return {
      current: { version, commit: shortCommit(commit), builtAt },
      canInstall: this.#canInstall,
      automatic: this.#automatic,
      state: this.#state,
      update: this.#update === null ? null : { ...this.#update },
      error: this.#error,
      checkedAt: this.#checkedAt,
    }
  }

  #set(change) {
    if ('state' in change) this.#state = change.state
    if ('update' in change) this.#update = change.update
    if ('error' in change) this.#error = change.error
    if ('checkedAt' in change) this.#checkedAt = change.checkedAt
    this.#tell()
  }

  #tell() {
    const status = this.status()
    const told = JSON.stringify(status)
    if (told === this.#told) return
    this.#told = told
    this.#onChange(status)
  }

  /** An address the feed gave, when it is one of the server's own; null for any other, and for what is no address. */
  #ours(address) {
    if (typeof address !== 'string') return null
    try {
      const url = new URL(address)
      return url.origin === this.#origin ? url.href : null
    } catch {
      return null
    }
  }

  /**
   * The newer build, from what the feed said of it: each thing taken by its
   * name and its type, and the page a person downloads it from only when it
   * is a page of the site's. Null for an answer that names no version.
   */
  #updateFrom(said) {
    if (typeof said?.version !== 'string' || said.version === '') return null
    return {
      version: said.version,
      commit: shortCommit(said.commit),
      publishedAt: typeof said.published_at === 'string' ? said.published_at : null,
      page: this.#ours(said.page) ?? this.#download,
      needed: said.needed === true,
    }
  }

  /** What the feed is asked with: the machine, and what this copy's stamp says of it. */
  #query() {
    const { built_at, compat, commit } = this.#build
    return {
      platform: this.#platform,
      arch: this.#arch,
      built_at,
      // A stamp that could not read the number, or was made outside a checkout, says nothing of it here either.
      ...(compat === null ? {} : { compat: String(compat) }),
      ...(commit === '' ? {} : { commit }),
    }
  }

  /** Why a look did not go through, in words for the person. */
  #why(status) {
    if (status === 0) return `${this.#name} could not be reached.`
    if (status === 200) return `${this.#name} did not say whether there is a newer build.`
    return `${this.#name} answered ${status}.`
  }

  /**
   * Asks the site whether there is a newer build, and has it fetched when
   * this copy can put one in. `asked` says the person asked: only then is a
   * look that fails said in `error`, since the app may be off the network for
   * a while, and only then is a download tried again that the installer gave
   * up on. A look while one is under way joins it, and once a newer build is
   * on its way down or has come, another look changes nothing. Answers as
   * `status`, once the site has answered.
   */
  check({ asked = false } = {}) {
    if (this.#state === 'downloading' || this.#state === 'ready') return Promise.resolve(this.status())
    if (asked) this.#asked = true
    this.#looking ??= this.#look().finally(() => {
      this.#looking = null
      this.#asked = false
    })
    return this.#looking
  }

  async #look() {
    const before = { state: this.#state, error: this.#error }
    this.#set({ state: 'checking', error: null })
    let status = 0
    let answer = null
    try {
      const said = await this.#ask(this.#query())
      if (Number.isInteger(said?.status)) ({ status, answer = null } = said)
    } catch {
      // As a site that could not be reached.
    }
    // A build the installer was fetching came down meanwhile: that stands.
    if (this.#state !== 'checking') return this.status()

    const checkedAt = this.#now().toISOString()
    if (status === 204) {
      this.#set({ state: 'current', update: null, error: null, checkedAt })
      return this.status()
    }
    const update = status === 200 ? this.#updateFrom(answer) : null
    if (update === null) {
      // Things are as they were; a look nobody asked for says nothing of having failed.
      this.#set({ state: before.state, error: this.#asked ? this.#why(status) : before.error })
      return this.status()
    }

    // The installer asks the feed again at the address it is handed, and fetches the archive that
    // answer names: both are the server's own, or the person downloads the build themselves.
    const feed = this.#canInstall && this.#ours(answer.url) !== null ? this.#ours(answer.feed) : null
    if (feed === null) {
      this.#set({ state: 'available', update, error: null, checkedAt })
      return this.status()
    }
    // A download that failed is not started again every few hours by itself: the build is large,
    // and what stopped it may stop it every time. The person asking has it tried again.
    if (this.#gaveUpOn === buildKey(update) && !this.#asked) {
      this.#set({ state: 'available', update, error: NOT_PUT_IN, checkedAt })
      return this.status()
    }
    // Said first: the installer may answer before it returns.
    this.#set({ state: 'downloading', update, error: null, checkedAt })
    try {
      this.#installer.setFeedURL({ url: feed })
      this.#installer.checkForUpdates()
    } catch {
      this.#onNotPutIn()
    }
    return this.status()
  }

  /** The newer build is here: it goes in when the app next quits. */
  #onDownloaded = () => {
    if (this.#update === null || this.#state === 'ready') return
    this.#set({ state: 'ready', error: null })
  }

  /**
   * The installer gave up, or found nothing where the feed had just said
   * there was something: the person can still get the build themselves.
   */
  #onNotPutIn = () => {
    if (this.#state !== 'downloading' && this.#state !== 'ready') return
    this.#gaveUpOn = this.#update === null ? null : buildKey(this.#update)
    this.#set({ state: 'available', error: NOT_PUT_IN })
  }

  /** The app is up. When it looks by itself, the first look is a little later and the next ones hours apart. */
  start() {
    this.#started = true
    if (this.#automatic) this.#schedule()
  }

  #schedule() {
    this.#unschedule()
    const look = () => void this.check().catch(() => {})
    this.#first = this.#timers.setTimeout(look, this.#firstMs)
    this.#every = this.#timers.setInterval(look, this.#everyMs)
    // A look that is due keeps no app open that is otherwise done.
    this.#first?.unref?.()
    this.#every?.unref?.()
  }

  #unschedule() {
    if (this.#first !== null) this.#timers.clearTimeout(this.#first)
    if (this.#every !== null) this.#timers.clearInterval(this.#every)
    this.#first = null
    this.#every = null
  }

  /** Whether the app looks by itself: kept for the next launch, and the looks start or stop now. */
  setAutomatic(on) {
    const automatic = on === true
    if (automatic === this.#automatic) return this.status()
    this.#automatic = automatic
    this.#keep()
    if (this.#started) {
      if (automatic) this.#schedule()
      else this.#unschedule()
    }
    this.#tell()
    return this.status()
  }

  /**
   * Quits the app, puts the newer build in and starts it: only once it has
   * come down, and only because the person asked. In any other state nothing
   * happens.
   */
  restart() {
    if (this.#state !== 'ready') return this.status()
    // What an earlier press came to is no longer what stands.
    this.#set({ error: null })
    try {
      this.#installer.quitAndInstall()
    } catch {
      this.#onNotPutIn()
    }
    return this.status()
  }

  /**
   * A restart was called off because the page would not let its window go: it
   * is still sending something, and closing would cut that off. The build is
   * still here and goes in when the app is quit, and the person is told why
   * nothing happened.
   */
  restartHeld() {
    if (this.#state !== 'ready') return
    this.#set({ error: RESTART_HELD })
  }

  /** Opens the page the newer build is downloaded from in the browser, or the download page when no newer build is known. */
  page() {
    try {
      // The browser may be a while, or not there: the page is not kept waiting for it.
      Promise.resolve(this.#open(this.#update?.page ?? this.#download)).catch(() => {})
    } catch {
      // Nothing to open it with.
    }
    return this.status()
  }

  /**
   * The app is closing: no more looks. The installer is still listened to,
   * since an `error` of its that nobody hears would be thrown.
   */
  close() {
    this.#started = false
    this.#unschedule()
  }
}
