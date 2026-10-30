#!/usr/bin/env node
// Sends the packaged app to the site, where it is the download at `/download`.
//
//   npm run desktop:publish                      the app `npm run desktop:package` made
//   node desktop/publish.mjs path/to/file.dmg    another disk image
//   node desktop/publish.mjs --account <dir>     with the sign-in kept in that folder
//
// The site keeps one Mac build as two files, and only its owner may replace
// them: the disk image a person downloads, and, for a build signed with a
// Developer ID, the zip of the app that the app updates itself from. The
// image goes first, the archive after it. A file goes up in slices, each read
// from the disk as it is sent, so a build of a few hundred megabytes is never
// in memory whole, and a run that was cut off carries on from the bytes the
// server holds. The server works out the SHA-256 of what arrived itself and
// publishes only the file that was announced.
//
// Who is publishing: the desktop app's own sign-in, when the app on this
// machine is signed in to the same server (`account.json`, account.mjs).
// Otherwise it asks for the email address and the password in the terminal,
// signs in as a device for the length of the run and signs that device out
// again. The password is sent once and kept nowhere, and neither it nor a
// token is ever printed.
//
// The build's manifest (`build.json`, beside the app in desktop/build/dist) is
// written and read here too, and so are the stamp the app carries inside it
// and the few other things package.mjs works out about a build. package.mjs
// uses them, but package.mjs runs when it is imported, so what a test has to
// reach is kept in this file.
//
// `publishBuild` knows nothing of the terminal: `fetch` is handed in, so it
// runs in a test against a server of the test's own.

import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { createReadStream, existsSync, mkdirSync, readFileSync, readdirSync, realpathSync, statSync, writeFileSync } from 'node:fs'
import { open, stat } from 'node:fs/promises'
import { homedir } from 'node:os'
import { basename, dirname, join, resolve } from 'node:path'
import { createInterface } from 'node:readline'
import { Writable } from 'node:stream'
import { setTimeout as wait } from 'node:timers/promises'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

import { ACCOUNT_FILE, DEFAULT_SERVER, serverName, serverOrigin } from './account.mjs'

/** What `npm run desktop:package` leaves beside the app it made, saying what it is. */
export const BUILD_MANIFEST = 'build.json'
/** How much of the file one request carries. */
export const SLICE_BYTES = 8 * 1024 * 1024
/** The server takes no slice over 16 MB, however a megabyte is counted. */
const MAX_SLICE_BYTES = 16 * 1000 * 1000
/** How often a request is made again, or the server is out of step, before the run gives up. */
const TRIES = 5
const BACKOFF_MS = 500
/** What this program calls itself to the server: it is kept with a sign-in made here. */
const DEVICE = 'Ambient Town publish'
const CHIPS = ['universal', 'arm64', 'x64']
/** A time as `build.json` writes it, which is the only way the site reads one. */
const ISO_TIME = /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?(Z|[+-]\d\d:\d\d)$/
/**
 * The two files the site keeps of a build: the disk image a person downloads
 * (`.dmg`), and the archive the app updates itself from (`.zip`).
 */
export const KINDS = ['image', 'update']

const here = dirname(fileURLToPath(import.meta.url))

/**
 * What went wrong, as a sentence, with the status the server gave (0 when it
 * was not the server's to say). `stopped` is set when the person stopped it.
 */
export class PublishError extends Error {
  constructor(message, status = 0, { stopped = false } = {}) {
    super(message)
    this.name = 'PublishError'
    this.status = status
    this.stopped = stopped
  }
}

/** The SHA-256 of a file in hex, read through as a stream. */
export async function sha256Of(file) {
  const hash = createHash('sha256')
  for await (const chunk of createReadStream(file, { highWaterMark: 1024 * 1024 })) hash.update(chunk)
  return hash.digest('hex')
}

/** Fills the buffer from one place in the file. A read may hand over less than it was asked for. */
async function readSlice(handle, buffer, length, offset) {
  let filled = 0
  while (filled < length) {
    const { bytesRead } = await handle.read(buffer, filled, length - filled, offset + filled)
    if (bytesRead === 0) break
    filled += bytesRead
  }
  return filled
}

/**
 * Publishes one file: announces it, sends what the server does not hold yet,
 * and answers the server's summary of the published build. Throws a
 * `PublishError` with the server's own sentence when it refuses.
 *
 * @param {object} options
 * @param {string} options.file  The disk image, or the update archive.
 * @param {'image' | 'update'} [options.kind]  Which of the two it is: the disk image unless said.
 * @param {{ version: string, commit?: string, arch: string, notarized?: boolean, built_at?: string, compat?: number, signed?: string }} options.manifest
 *   What `build.json` says of the build. When it was built, its `STATION_COMPAT` and how it is signed are
 *   sent only where the manifest says them: a file with no `build.json` beside it is announced without.
 * @param {string} options.server  The site's address.
 * @param {string} options.token  A device token of the owner's account.
 * @param {typeof fetch} [options.fetch]
 * @param {number} [options.sliceBytes]
 * @param {(progress: { sent: number, total: number }) => void} [options.onProgress]  Told where the
 *   server stands before the first slice and after each one. Not called when there was nothing to send.
 * @param {number} [options.backoffMs]  The first wait before a request is made again; each later one is twice as long.
 * @param {AbortSignal} [options.signal]  Stops the run.
 */
export async function publishBuild({
  file,
  kind = 'image',
  manifest,
  server,
  token,
  fetch = globalThis.fetch,
  sliceBytes = SLICE_BYTES,
  onProgress = () => {},
  backoffMs = BACKOFF_MS,
  signal,
}) {
  const origin = serverOrigin(server)
  if (!origin) throw new PublishError(`${server} is not the address of a server.`)
  if (!KINDS.includes(kind)) throw new PublishError(`A file is published as ${KINDS.join(' or ')}, not as ${kind}.`)
  const name = serverName(origin)
  const slice = Math.max(1, Math.min(MAX_SLICE_BYTES, Math.floor(sliceBytes)))

  const { size } = await stat(file)
  if (size === 0) throw new PublishError(`${file} is empty.`)
  const sha256 = await sha256Of(file)

  /**
   * One request. It is made again after a short wait when the network lost
   * it or the server stumbled: announcing a file twice makes one build, and a
   * slice the server already has is answered as if it had just been written.
   */
  const stopped = () => new PublishError('Stopped. Run it again to carry on from what the server holds.', 0, { stopped: true })
  const ask = async (method, path, { type, body }) => {
    for (let tries = 1; ; tries += 1) {
      let response
      try {
        response = await fetch(`${origin}${path}`, {
          method,
          headers: { Accept: 'application/json', Authorization: `Bearer ${token}`, 'Content-Type': type, 'User-Agent': DEVICE },
          body,
          redirect: 'error',
          signal,
        })
      } catch {
        if (signal?.aborted) throw stopped()
        if (tries >= TRIES) throw new PublishError(`${name} could not be reached.`)
        await wait(backoffMs * 2 ** (tries - 1))
        continue
      }
      let answer
      try {
        answer = await response.json()
      } catch {
        // Stopped while the answer was coming in: the server has not answered badly, it was not heard out.
        if (signal?.aborted) throw stopped()
        answer = null
      }
      if (response.status >= 500 && tries < TRIES) {
        await wait(backoffMs * 2 ** (tries - 1))
        continue
      }
      return { status: response.status, answer }
    }
  }
  const refused = (status, answer) =>
    new PublishError(typeof answer?.error === 'string' ? answer.error : `${name} answered ${status}.`, status)
  const summary = (answer) => {
    if (!Number.isInteger(answer?.id) || !['receiving', 'published'].includes(answer.status)) {
      throw new PublishError(`${name} did not answer as a site that keeps the app does.`, 502)
    }
    return answer
  }
  /** Where in the file the server says it is. */
  const place = (bytes) => {
    if (!Number.isInteger(bytes) || bytes < 0 || bytes > size) {
      throw new PublishError(`${name} did not say how much of the file it holds.`, 502)
    }
    return bytes
  }

  const facts = {
    filename: basename(file),
    byte_size: size,
    sha256,
    version: String(manifest.version ?? ''),
    commit: String(manifest.commit ?? ''),
    arch: manifest.arch,
    notarized: manifest.notarized === true,
    kind,
  }
  if (typeof manifest.built_at === 'string' && ISO_TIME.test(manifest.built_at) && !Number.isNaN(Date.parse(manifest.built_at))) {
    facts.built_at = manifest.built_at
  }
  if (Number.isInteger(manifest.compat)) facts.compat = manifest.compat
  // `none` is a build that is no Mac app: the site has no word for it.
  if (['developer-id', 'ad-hoc'].includes(manifest.signed)) facts.signed = manifest.signed

  const announced = await ask('POST', '/desktop_builds', { type: 'application/json', body: JSON.stringify(facts) })
  if (announced.status !== 200 && announced.status !== 201) throw refused(announced.status, announced.answer)
  let build = summary(announced.answer)
  // The site has exactly this file already.
  if (build.status === 'published') return build

  let offset = place(build.bytes_received)
  onProgress({ sent: offset, total: size })
  const handle = await open(file, 'r')
  try {
    // The one slice that is in memory: each is read into it over the last.
    const buffer = Buffer.allocUnsafe(Math.min(slice, size))
    let stalled = 0
    while (build.status !== 'published') {
      // Nothing is left to send that would make the server look at the file again.
      if (offset >= size) throw new PublishError(`${name} holds every byte of the file and has not published it.`, 502)
      const length = Math.min(slice, size - offset)
      if ((await readSlice(handle, buffer, length, offset)) !== length) {
        throw new PublishError(`${file} changed while it was being sent.`)
      }
      const { status, answer } = await ask('PUT', `/desktop_builds/${build.id}/file?offset=${offset}`, {
        type: 'application/octet-stream',
        body: buffer.subarray(0, length),
      })
      let next
      if (status === 409) {
        // Out of step with the server, after a slice whose answer was lost or a run beside this one.
        next = place(answer?.bytes_received)
      } else if (status === 200) {
        build = summary(answer)
        next = place(build.bytes_received)
      } else {
        throw refused(status, answer)
      }
      stalled = next > offset ? 0 : stalled + 1
      if (stalled >= TRIES) throw new PublishError(`${name} is not taking the file: it stays at ${next} bytes.`, 502)
      offset = next
      onProgress({ sent: offset, total: size })
    }
    return build
  } finally {
    await handle.close()
  }
}

/**
 * Signs in as a device with the account's email address and password, the
 * way the desktop app does (account.mjs), and answers `{ email, token }`.
 */
export async function signIn({ server, email, password, fetch = globalThis.fetch }) {
  const name = serverName(server)
  let response
  try {
    response = await fetch(`${server}/device`, {
      method: 'POST',
      headers: { Accept: 'application/json', 'Content-Type': 'application/json', 'User-Agent': DEVICE },
      body: JSON.stringify({ email_address: email, password }),
      redirect: 'error',
    })
  } catch {
    throw new PublishError(`${name} could not be reached.`)
  }
  const answer = await response.json().catch(() => null)
  if (!response.ok) {
    throw new PublishError(typeof answer?.error === 'string' ? answer.error : `${name} answered ${response.status}.`, response.status)
  }
  if (typeof answer?.token !== 'string' || answer.token === '') throw new PublishError(`${name} did not say who signed in.`, 502)
  return { email: typeof answer.account?.email === 'string' ? answer.account.email : email, token: answer.token }
}

/** Ends a token's session on the server. Answers whether the server said it had. */
export async function signOut({ server, token, fetch = globalThis.fetch }) {
  try {
    const response = await fetch(`${server}/device`, {
      method: 'DELETE',
      headers: { Accept: 'application/json', Authorization: `Bearer ${token}`, 'User-Agent': DEVICE },
      redirect: 'error',
      signal: AbortSignal.timeout(8000),
    })
    // A token that has ended already is as signed out as one that just was.
    return response.ok || response.status === 401
  } catch {
    return false
  }
}

/** Whether the server still takes a token. One that cannot be asked is taken to: the publish will say so itself. */
async function stillSignedIn({ server, token, fetch = globalThis.fetch }) {
  try {
    const response = await fetch(`${server}/device`, {
      headers: { Accept: 'application/json', Authorization: `Bearer ${token}`, 'User-Agent': DEVICE },
      redirect: 'error',
      signal: AbortSignal.timeout(8000),
    })
    return response.status !== 401
  } catch {
    return true
  }
}

/**
 * The folders the desktop app keeps `account.json` in (main.mjs): the
 * packaged app's, which kept its first name, and the one Electron gives a run
 * from a checkout, named after `desktop/package.json`. Both are under what
 * Electron calls `appData`, worked out here as Electron does so that Electron
 * need not be started to ask.
 */
export function accountFolders({ platform = process.platform, env = process.env, home = homedir() } = {}) {
  const appData =
    platform === 'darwin'
      ? join(home, 'Library', 'Application Support')
      : platform === 'win32'
        ? env.APPDATA || join(home, 'AppData', 'Roaming')
        : env.XDG_CONFIG_HOME || join(home, '.config')
  return [join(appData, 'Ambient Live'), join(appData, 'ambient-live-desktop')]
}

/**
 * The app's sign-in to this server, from the first of the folders that has
 * one: `{ email, token, dir }`, or null. The file is only read. A sign-in is
 * to one server, so one to another server is nobody's here.
 */
export function keptSignIn(dirs, server) {
  for (const dir of dirs) {
    let kept
    try {
      kept = JSON.parse(readFileSync(join(dir, ACCOUNT_FILE), 'utf8'))
    } catch {
      // No file there, or one that cannot be read.
      continue
    }
    if (kept?.server !== server || typeof kept.token !== 'string' || kept.token === '') continue
    return { email: typeof kept.email === 'string' ? kept.email : null, token: kept.token, dir }
  }
  return null
}

/** The commit a checkout is at, as git names it in full, or nothing where that cannot be told. */
export function gitCommit(dir) {
  try {
    const said = execFileSync('git', ['rev-parse', 'HEAD'], { cwd: dir, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim()
    return /^[0-9a-f]{40}$/.test(said) ? said : ''
  } catch {
    // Not a checkout, or no git on this machine.
    return ''
  }
}

/**
 * How many commits lead to the one a checkout is at, or null where that cannot
 * be told: not a checkout, no git here, or a shallow checkout (the one CI makes
 * by default), which holds only the last commit or few and would count too few.
 */
export function gitCommitCount(dir) {
  const git = (...args) => execFileSync('git', args, { cwd: dir, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim()
  try {
    if (git('rev-parse', '--is-shallow-repository') !== 'false') return null
    const said = git('rev-list', '--count', 'HEAD')
    return /^[1-9][0-9]*$/.test(said) ? Number(said) : null
  } catch {
    return null
  }
}

/**
 * The version a build carries. `desktop/package.json` gives the major and the
 * minor (`0.1`); the patch is the number of commits that lead to the commit the
 * build is made from, so a build of a later commit has a higher number than the
 * one before it, with nothing to bump and nothing to forget. Where the count
 * cannot be told, or the file's version is not of the form `1.2.3`, the file's
 * version stands as it is.
 */
export function buildVersion(fileVersion, count) {
  const given = String(fileVersion ?? '')
  const parts = /^(\d+)\.(\d+)\.\d+$/.exec(given)
  return parts && Number.isInteger(count) && count > 0 ? `${parts[1]}.${parts[2]}.${count}` : given
}

/** Which chips a file is for, read from its name (`Ambient-Town-mac-universal.dmg`), or null. */
export function archOf(name) {
  const words = basename(name).toLowerCase().split(/[^a-z0-9]+/)
  return CHIPS.find((chip) => words.includes(chip)) ?? null
}

/**
 * `STATION_COMPAT`, the number two stations pair on, read out of the page's
 * source as text: the file is TypeScript, which Node does not import, and a
 * build has to say the number of the page it carries. Null when it cannot be
 * read, and then nobody is told a number.
 */
export function stationCompat(file = join(here, '..', 'app', 'frontend', 'station', 'compat.ts')) {
  try {
    const found = /^export const STATION_COMPAT\s*(?::\s*number\s*)?=\s*(\d+)\s*;?\s*$/m.exec(readFileSync(file, 'utf8'))
    return found ? Number(found[1]) : null
  } catch {
    // No such file: this is not a checkout of the whole repository.
    return null
  }
}

/**
 * Writes the stamp the app carries inside it, `build.json` beside `main.mjs`
 * in the folder that is packed, and answers its path. It is how a running
 * copy knows what it is when it asks the site for a newer one (updater.mjs).
 * `signed` is how the build is being signed, said before it is: package.mjs
 * throws the build away when the signature does not come out that way.
 */
export function writeBuildStamp(dir, { version, commit = '', arch, platform = process.platform, signed = 'none', compat = null, builtAt = new Date() }) {
  const path = join(dir, BUILD_MANIFEST)
  const stamp = {
    version,
    commit,
    arch,
    platform,
    signed,
    compat: Number.isInteger(compat) ? compat : null,
    built_at: builtAt.toISOString(),
  }
  mkdirSync(dir, { recursive: true })
  writeFileSync(path, `${JSON.stringify(stamp, null, 2)}\n`)
  return path
}

/**
 * The fuses the packaged app is built with: switches in Electron's own
 * binary, which the packager sets to these before it signs the app, so the
 * signature is of the binary as they left it. The two that are off are two
 * of the ways any program on the machine could have the signed app run a
 * script of its choosing, under the app's name and with what the system
 * granted the app, the microphone among it: started with `ELECTRON_RUN_AS_NODE` set, the
 * app's binary runs the file it is handed and opens no app, and a file named
 * in `NODE_OPTIONS` is loaded into the app as it starts. Nothing here starts
 * the app's binary that way: the plug-in host is a program of its own, and an
 * agent runs the bridge with its own `node`. The second fuse switches
 * `NODE_EXTRA_CA_CERTS` off with it.
 *
 * The others stay as Electron ships them, and are not named, so that the
 * packager leaves them alone. `--inspect` stays answered: it is how the
 * launch test drives a packaged app (test/desktop.test.mjs). That way stays
 * open with it, and so does the program `AMBIENT_LIVE_FILE_TAGS` names, which
 * the app runs for a file's tags (main.mjs). Checking the
 * app's archive against a sum, and loading the app from the archive alone,
 * change how the app finds its own code, and wait for a Mac build to try
 * them on.
 */
export const ELECTRON_FUSES = { runAsNode: false, enableNodeOptionsEnvironmentVariable: false }

/**
 * What the packager says it made, told apart by ending. On a Mac `file` is
 * the disk image and `updateFile` the zip of the app, which only a build
 * signed with a Developer ID has; elsewhere `file` is the one archive.
 * `unwanted` is what came with them and is no part of a build: beside a zip
 * on a Mac electron-builder (26.15) always writes `<name>.zip.blockmap`, for
 * an updater of its own that fetches parts of a file and that this app does
 * not use, and with a place to publish to it would write `latest-mac.yml`
 * (package.mjs gives it none, so it should not).
 */
export function packagedFiles(made, { platform = process.platform, developerId = false } = {}) {
  const unwanted = made.filter((path) => /\.(blockmap|ya?ml)$/.test(path))
  const kept = made.filter((path) => !unwanted.includes(path))
  const ending = (...ends) => kept.find((path) => ends.some((end) => path.endsWith(end))) ?? null
  return {
    file: platform === 'darwin' ? ending('.dmg') : ending('.zip', '.tar.gz'),
    updateFile: platform === 'darwin' && developerId ? ending('.zip') : null,
    unwanted,
  }
}

/**
 * Writes `build.json` into the folder the build is in and answers its path.
 * `file` is the archive to hand on (null when only the app in a folder was
 * made) and `updateFile` the zip the app updates itself from (null when the
 * build has none), `signed` is `developer-id`, `ad-hoc` or `none`,
 * `notarized` is true only when the notary's ticket was found on the app, and
 * `builtAt` is the instant the stamp inside the app says too.
 */
export function writeBuildManifest(
  dir,
  { file = null, updateFile = null, version, commit = '', arch, notarized = false, signed = 'none', compat = null, platform = process.platform, builtAt = new Date() },
) {
  const path = join(dir, BUILD_MANIFEST)
  const manifest = {
    file: file ? basename(file) : null,
    update_file: updateFile ? basename(updateFile) : null,
    version,
    commit,
    arch,
    platform,
    notarized: notarized === true,
    signed,
    compat: Number.isInteger(compat) ? compat : null,
    built_at: builtAt.toISOString(),
  }
  mkdirSync(dir, { recursive: true })
  writeFileSync(path, `${JSON.stringify(manifest, null, 2)}\n`)
  return path
}

/** What `build.json` in a folder says, or null when there is none to read. */
export function readBuildManifest(dir) {
  try {
    const manifest = JSON.parse(readFileSync(join(dir, BUILD_MANIFEST), 'utf8'))
    return manifest !== null && typeof manifest === 'object' ? manifest : null
  } catch {
    return null
  }
}

/**
 * The file to publish from a build folder: the one its `build.json` names,
 * else the one disk image in it. Answers `{ file }`, or `{ error }` with a
 * sentence.
 */
export function builtFile(dist) {
  const named = readBuildManifest(dist)?.file
  if (typeof named === 'string' && existsSync(join(dist, basename(named)))) return { file: join(dist, basename(named)) }
  let images = []
  try {
    images = readdirSync(dist).filter((entry) => entry.toLowerCase().endsWith('.dmg'))
  } catch {
    // No build folder yet.
  }
  if (images.length === 1) return { file: join(dist, images[0]) }
  return images.length === 0
    ? { error: `There is no disk image in ${dist}. Run npm run desktop:package first.` }
    : { error: `There are ${images.length} disk images in ${dist}. Name the one to publish.` }
}

/**
 * The update archive that goes with a disk image: the one the `build.json`
 * beside the image names, when that is about this image and says the build is
 * signed with a Developer ID. Only such a build can put a newer one in, so no
 * other has an archive worth sending. Answers `{ file }`, `{ missing }` with
 * the name of an archive that is named and not there, or null.
 */
export function updateArchiveFor(image) {
  const built = readBuildManifest(dirname(image))
  if (built?.file !== basename(image) || built.signed !== 'developer-id') return null
  if (typeof built.update_file !== 'string' || built.update_file === '') return null
  const file = join(dirname(image), basename(built.update_file))
  return existsSync(file) ? { file } : { missing: basename(built.update_file) }
}

/**
 * What is said of a file when it is announced: from the `build.json` beside
 * it when that names this file, as the disk image or as the update archive,
 * and otherwise from what can be told without one, which never includes that
 * it was notarized, when it was built or how it is signed.
 */
export function manifestFor(file, { repo = resolve(here, '..'), packageFile = join(here, 'package.json') } = {}) {
  const built = readBuildManifest(dirname(file))
  if (built !== null && [built.file, built.update_file].includes(basename(file))) {
    const manifest = { version: built.version, commit: built.commit ?? '', arch: built.arch, notarized: built.notarized === true }
    // A `build.json` from before these were written says none of them, and then nothing is said.
    for (const fact of ['built_at', 'compat', 'signed']) {
      if (built[fact] !== undefined && built[fact] !== null) manifest[fact] = built[fact]
    }
    return manifest
  }
  return {
    version: JSON.parse(readFileSync(packageFile, 'utf8')).version,
    commit: gitCommit(repo),
    arch: archOf(file),
    notarized: false,
  }
}

/** `251.3`: a number of bytes in megabytes, as the Finder counts them. */
export const megabytes = (bytes) => (bytes / 1e6).toFixed(1)

/** How much has gone, as a line. */
export function progressLine({ sent, total }) {
  return `Sent ${megabytes(sent)} of ${megabytes(total)} MB (${Math.floor((sent / total) * 100)}%)`
}

/**
 * Says how much has gone. A terminal has one line that is written over; a
 * file or a pipe gets a line for every tenth of the file, so a log is not a
 * line for every slice.
 */
function progressPrinter(out) {
  let tenth = -1
  let open = false
  return {
    show(progress) {
      if (out.isTTY) {
        out.write(`\r${progressLine(progress)}\x1b[K`)
        open = true
      } else if (Math.floor((progress.sent / progress.total) * 10) > tenth) {
        tenth = Math.floor((progress.sent / progress.total) * 10)
        out.write(`${progressLine(progress)}\n`)
      }
    },
    /** Ends the line being written over, before anything else is said. */
    end() {
      if (open) out.write('\n')
      open = false
    },
  }
}

/** Asks one question in the terminal. A hidden answer is not shown as it is typed. */
function askInTerminal(question, { hidden = false } = {}) {
  return new Promise((answered, stopped) => {
    let quiet = false
    const output = new Writable({
      write(chunk, encoding, done) {
        if (!quiet) process.stdout.write(chunk, encoding)
        done()
      },
    })
    const lines = createInterface({ input: process.stdin, output, terminal: true })
    let answer = null
    // Ctrl+C at a question is the line's to hear, not the process's. Ctrl+D closes the line too.
    lines.on('SIGINT', () => lines.close())
    lines.on('close', () => {
      // The line end went unseen with a hidden answer, and was never typed when the question was left.
      if (hidden || answer === null) process.stdout.write('\n')
      if (answer === null) stopped(new PublishError('Stopped.', 0, { stopped: true }))
      else answered(answer)
    })
    lines.question(question, (typed) => {
      answer = typed
      lines.close()
    })
    // The question is on the screen by now: from here on nothing typed is.
    quiet = hidden
  })
}

const HELP = `Usage: npm run desktop:publish -- [file.dmg] [options]

Sends the packaged Mac app to the site: the disk image, which becomes the
download, and after it the update archive (the zip of the app), which the app
updates itself from. Only a build signed with a Developer ID has an archive.

  file.dmg         the disk image to publish (default: the one npm run
                   desktop:package made, in desktop/build/dist). The update
                   archive is the one the build.json beside it names
  --account <dir>  the folder with the desktop app's account.json, when it is
                   not where the app keeps it
  --help           this

AMBIENT_LIVE_SERVER names another site than ${DEFAULT_SERVER}.
`

async function main(argv) {
  let args
  try {
    args = parseArgs({
      args: argv,
      allowPositionals: true,
      options: { account: { type: 'string' }, help: { type: 'boolean', short: 'h' } },
    })
  } catch (error) {
    console.error(`${error.message}\n\n${HELP}`)
    return 1
  }
  if (args.values.help) {
    process.stdout.write(HELP)
    return 0
  }
  if (args.positionals.length > 1) {
    console.error(`One disk image at a time: the site keeps one build, and its update archive goes with it.\n\n${HELP}`)
    return 1
  }

  let file
  if (args.positionals.length === 1) {
    file = resolve(args.positionals[0])
    if (!existsSync(file)) {
      console.error(`There is no file at ${file}.`)
      return 1
    }
    // The packager leaves the app in a folder beside the disk image, and that folder's name says the chips too.
    if (statSync(file, { throwIfNoEntry: false })?.isDirectory()) {
      console.error(`${file} is a folder, not a disk image.`)
      return 1
    }
    // The archive is never sent by itself: it goes after the image it was built with.
    if (file.toLowerCase().endsWith('.zip')) {
      console.error(`${file} is an update archive, not a disk image. Name the disk image: the archive its build.json names goes with it.`)
      return 1
    }
  } else {
    const built = builtFile(join(here, 'build', 'dist'))
    if (built.error) {
      console.error(built.error)
      return 1
    }
    file = built.file
  }

  const manifest = manifestFor(file)
  if (!CHIPS.includes(manifest.arch)) {
    console.error(`The name of ${basename(file)} does not say which chips it is for (universal, arm64 or x64), and no build.json beside it does.`)
    return 1
  }

  // Unlike the app, this never falls back to the real site: a mistyped address must not publish there.
  const server = serverOrigin(process.env.AMBIENT_LIVE_SERVER ?? DEFAULT_SERVER)
  if (!server) {
    console.error(`AMBIENT_LIVE_SERVER is "${process.env.AMBIENT_LIVE_SERVER}", which is not the address of a site.`)
    return 1
  }
  const name = serverName(server)
  const howToSignIn = `Sign in in the app (File, Sign in to ${name}…), or run this in a terminal, where it asks for the email address and the password.`

  // Who publishes: the app's sign-in when it still holds, else one made here for this run alone.
  const folders = args.values.account === undefined ? accountFolders() : [resolve(args.values.account)]
  let signedIn = keptSignIn(folders, server)
  if (signedIn && !(await stillSignedIn({ server, token: signedIn.token }))) signedIn = null
  const ownSignIn = signedIn === null
  if (ownSignIn) {
    if (!process.stdin.isTTY) {
      console.error(`The desktop app on this machine is not signed in to ${name}. ${howToSignIn}`)
      return 1
    }
    console.log(`The desktop app on this machine is not signed in to ${name}. Sign in for this one run:`)
    try {
      const email = (await askInTerminal('Email address: ')).trim()
      const password = await askInTerminal('Password: ', { hidden: true })
      signedIn = await signIn({ server, email, password })
    } catch (error) {
      console.error(error.message)
      return error.stopped ? 130 : 1
    }
  }

  // The archive the app updates itself from goes after the image, when the build has one.
  const archive = updateArchiveFor(file)

  let progress = progressPrinter(process.stdout)
  // Ctrl+C lets go of the request on its way and stops the run here, not the
  // process, so a sign-in made for the run is still ended below.
  const stop = new AbortController()
  const interrupt = () => stop.abort()
  process.once('SIGINT', interrupt)
  // Whether the server took the announcement of the file now being sent: what it refuses before that, it refuses unseen.
  let underWay = false
  /** Sends one of the two files, saying how much has gone, and answers whether any of it had to be sent. */
  const send = async (kind, path) => {
    progress = progressPrinter(process.stdout)
    underWay = false
    let first = true
    const build = await publishBuild({
      file: path,
      kind,
      manifest,
      server,
      token: signedIn.token,
      signal: stop.signal,
      onProgress: (now) => {
        if (first && now.sent > 0) console.log(`An earlier run got ${megabytes(now.sent)} MB there. Carrying on from that.`)
        first = false
        underWay = true
        progress.show(now)
      },
    })
    progress.end()
    console.log(first ? `${name} has exactly this file already: nothing was sent.` : `Published ${build.filename ?? basename(path)}.`)
    return !first
  }

  // From here on the download is there, whatever becomes of the archive.
  let imagePublished = false
  try {
    console.log(
      `Publishing ${basename(file)} (${manifest.version}, ${manifest.arch}, ${megabytes((await stat(file)).size)} MB) to ${name}` +
        `${signedIn.email ? ` as ${signedIn.email}` : ''}.`,
    )
    const imageSent = await send('image', file)
    imagePublished = true

    let refused = false
    if (archive?.file) {
      console.log(`Publishing ${basename(archive.file)} (${megabytes((await stat(archive.file)).size)} MB), the archive the app updates itself from.`)
      try {
        const archiveSent = await send('update', archive.file)
        console.log(
          imageSent || archiveSent
            ? 'Both files are published: the disk image for the download, and the archive the app updates itself from.'
            : 'Both files were there already: there was nothing to send.',
        )
      } catch (error) {
        // 422 to the announcement is the server looking at what the archive is and saying no, which is what
        // a site from before it kept one does. Anything else is said below.
        if (!(error instanceof PublishError) || error.status !== 422 || underWay) throw error
        refused = true
        console.error(`The disk image is published. ${name} refused the update archive: ${error.message}`)
        console.error(
          'If the site does not take update archives yet, that is why. Until one is published the app says where this build is and cannot fetch it by itself. ' +
            'Run this again once the site takes them: only the archive is sent then.',
        )
      }
    } else if (archive?.missing) {
      console.log(`build.json names the update archive ${archive.missing}, and it is not beside the disk image: only the disk image was sent. Build again to have both.`)
    } else {
      console.log('No update archive was sent: only a build signed with a Developer ID has one.')
    }

    console.log(`It can be downloaded at ${server}/download`)
    if (!manifest.notarized) {
      console.log('This build is not notarized: a Mac asks its owner to allow it once. docs/desktop-download.md says how.')
    }
    return refused ? 1 : 0
  } catch (error) {
    progress.end()
    if (!(error instanceof PublishError)) throw error
    if (imagePublished) console.error('The disk image is published. The update archive is not:')
    if (error.stopped) {
      console.error(error.message)
      return 130
    }
    if (error.status === 401) console.error(`The sign-in to ${name} has ended. ${howToSignIn}`)
    else if (error.status === 403) {
      console.error(`Only the owner's account can publish the app${signedIn.email ? `, and ${signedIn.email} is not it` : ''}.`)
    } else console.error(error.message)
    return 1
  } finally {
    process.off('SIGINT', interrupt)
    // A sign-in made for this run ends with it, whether or not the file got there.
    if (ownSignIn && !(await signOut({ server, token: signedIn.token }))) {
      console.error(`${name} could not be told to end the sign-in made for this run. A new password for the account ends it.`)
    }
  }
}

/** Whether this file is the program that was started, not a module something else imported. */
function startedAsProgram() {
  try {
    return process.argv[1] !== undefined && realpathSync(process.argv[1]) === realpathSync(fileURLToPath(import.meta.url))
  } catch {
    return false
  }
}

if (startedAsProgram()) process.exit(await main(process.argv.slice(2)))
