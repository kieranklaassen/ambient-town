#!/usr/bin/env node
// Makes a new version of the Mac app and puts it on the site, in one run. By
// a person, in Terminal, on the Mac that signing was set up on:
//
//   npm run desktop:release                      the plug-in host, the page, the app, signed and notarized, both files sent
//   npm run desktop:release -- --this-chip       for this Mac's chip only: copies on the other chip are not offered it
//   npm run desktop:release -- --universal       for both chips without first asking what the host is built for
//   npm run desktop:release -- --skip-host       with the plug-in host as it stands
//   npm run desktop:release -- --as-is           with changes in the checkout, or node_modules behind the lockfile
//   npm run desktop:release -- --account <dir>   publishing with the sign-in kept in that folder
//
// A release is the build that copies of the app update themselves to: signed
// with the Developer ID, notarized, and on the site as a disk image and as
// the zip a running copy fetches (updater.mjs). A copy looks for it by
// itself, so this is all a new version takes. It is `npm run desktop:host`,
// `npm run desktop:package` and `npm run desktop:publish` one after the
// other, and stops before the next whenever one of them did not come out as
// a release has to: nothing is published that a copy could not put in.
//
// A release is for Apple and Intel chips, as the download is: the site offers
// a build only to copies on a chip it runs on, so one for this Mac's chip
// would leave the copies on the other without it, and say nothing. So a
// plug-in host that is built for one chip stops the release, unless
// `--this-chip` says that is meant. A host that is built here for the first
// time is built for both.
//
// What it stops for before it builds: signing that is not set up (the build
// would be ad-hoc, with no zip), a certificate of another team than the one
// that signed the copies already out (none of them would put the build in), a
// checkout with changes that are not committed, or one git cannot read (the
// build would name a commit it is not), and a node_modules that is behind its
// package-lock.json, the page's or the shell's (the build would carry an
// older engine, or an older Electron, than the commit names; `npm ci` and
// `npm run desktop:install` after a `git pull` bring them level).
//
// What it runs is handed in, as in signing.mjs, so the steps run in a test
// with stand-ins for the commands. That is the only way they have run: this
// was written on a machine that is not a Mac. Expect the first run to need a
// correction.

import { spawnSync } from 'node:child_process'
import { existsSync, readFileSync, realpathSync } from 'node:fs'
import { basename, dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

import { pluginHostBinaryPath } from '@kieranklaassen/live-mix/native/shell'

import { readBuildManifest } from './publish.mjs'
import { SIGNING_FILE, readSigningFile, signingFor, teamOf } from './signing.mjs'

const here = dirname(fileURLToPath(import.meta.url))

/**
 * The team whose Developer ID signs every release: the ten characters in
 * brackets at the end of the certificate's name. It is the team that signed
 * the copies of the app already out, and it is not to be changed: a copy puts
 * in a newer build only when the same team signed it, so a release signed by
 * another would be refused by every one of them, and each would have to be
 * replaced by hand.
 */
export const TEAM = 'M4Z6U3B759'

/** The engine, named first among the packages that are behind: it is the one a build is wrong without. */
const ENGINE = '@kieranklaassen/live-mix'
/** How many files, or packages, a refusal names before it says how many more there are. */
const NAMED = 8

/** What the plug-in host is built with for both chips, back to macOS 11: read by CMake only when it first sets a build folder up. */
const BOTH_CHIPS = { CMAKE_OSX_ARCHITECTURES: 'arm64;x86_64', MACOSX_DEPLOYMENT_TARGET: '11.0' }
const HOST_FOR_BOTH = `rm -rf desktop/build/host && CMAKE_OSX_ARCHITECTURES="${BOTH_CHIPS.CMAKE_OSX_ARCHITECTURES}" MACOSX_DEPLOYMENT_TARGET=${BOTH_CHIPS.MACOSX_DEPLOYMENT_TARGET} npm run desktop:host`

const NOT_A_MAC = 'A release is made on the Mac that signing was set up on: run it there, in Terminal. This machine is not a Mac.'

const read = (path) => {
  try {
    return JSON.parse(readFileSync(path, 'utf8'))
  } catch {
    // No file, or one that is not JSON.
    return null
  }
}

/** Of an environment, the variables with these names that are set. */
const pick = (env, names) => Object.fromEntries(names.filter((name) => env[name] !== undefined).map((name) => [name, env[name]]))

/** A list as a refusal says it: the first few, and how many more. */
const some = (names) => names.slice(0, NAMED).join(', ') + (names.length > NAMED ? ` and ${names.length - NAMED} more` : '')

/**
 * The packages in a node_modules that are not the ones the package-lock.json
 * beside it names, by name, the engine first. `lock` is package-lock.json and
 * `installed` is node_modules/.package-lock.json, which npm writes when it
 * installs and which says what is there. A package that is not installed at
 * all is not counted: the lockfile names every system's own packages and npm
 * leaves out the ones for another. Only the version and where it came from
 * are compared, which for the engine is its commit. Null when either cannot
 * be read, which is a node_modules that npm did not install, and nothing can
 * be told of it.
 */
export function behindLockfile(lock, installed) {
  if (!lock?.packages || !installed?.packages) return null
  const differs = (named, there) => named !== undefined && there !== undefined && named !== there
  const behind = []
  for (const [path, there] of Object.entries(installed.packages)) {
    const named = lock.packages[path]
    if (named && (differs(named.version, there.version) || differs(named.resolved, there.resolved))) {
      behind.push(path.replace(/^(.*\/)?node_modules\//, ''))
    }
  }
  return behind.sort((a, b) => (b === ENGINE) - (a === ENGINE) || a.localeCompare(b))
}

/** The chips a binary runs on, from what `lipo -archs` printed: `x86_64 arm64` for one built for both. */
export function chipsOf(said) {
  return String(said ?? '')
    .trim()
    .split(/\s+/)
    .filter((chip) => chip !== '')
}

/**
 * Why a build is not one to release, as the end of a sentence that starts
 * "The build was made and", or null when it is: signed with a Developer ID,
 * notarized, and with its zip beside the disk image in `dist`.
 */
export function notARelease(built, dist) {
  if (built === null) return 'left no build.json to say what it is'
  if (built.signed !== 'developer-id') return `is ${built.signed === 'ad-hoc' ? 'ad-hoc signed, ' : ''}not signed with a Developer ID`
  if (built.notarized !== true) return 'is not notarized'
  if (typeof built.update_file !== 'string' || built.update_file === '') return 'has no zip for copies to update from'
  if (!existsSync(join(dist, basename(built.update_file)))) return `names the zip ${basename(built.update_file)}, which is not beside the disk image`
  return null
}

/**
 * The release, a step at a time. Answers the status to end with: 0 when the
 * new version is on the site, and what the step that stopped it ended with
 * (or 1) otherwise.
 *
 * `run(command, args, { cwd })` runs a command and answers `{ status,
 * stdout }`. `hand(command, args, { cwd, env })` runs one with this terminal
 * as its own, with `env` added to the environment when it is given, and
 * answers its status. That is how the three steps are run: they say what
 * they do, the keychain and the publish step ask in it, and nothing they
 * print passes through here.
 */
export async function release({ repo, platform = process.platform, env = process.env, options = {}, node = process.execPath, run, hand, say }) {
  if (platform !== 'darwin') {
    say(NOT_A_MAC)
    return 1
  }
  if (options.universal && options.thisChip) {
    say('--universal and --this-chip are two answers to the same question: give one.')
    return 1
  }
  const desktop = join(repo, 'desktop')
  const asIs = options.asIs === true

  // A release is signed and notarized. Without both names the build would be ad-hoc, or one a Mac stops.
  const chosen = signingFor({ env, file: readSigningFile(join(desktop, SIGNING_FILE)) })
  if (chosen.identity === null) {
    say('Signing is not set up, so the build would be ad-hoc signed, and a copy cannot update itself to one.')
    say('npm run desktop:signing sets it up, once. npm run desktop:package -- --adhoc builds without it.')
    return 1
  }
  // A copy puts in a newer build only when the team that signed the copy signed that one too. The name is
  // what there is to go by before a build: the packager signs with the certificate of that name.
  const team = teamOf(chosen.identity)
  if (team !== TEAM) {
    say(
      team === null
        ? `The certificate ${chosen.identity} does not end with a team in brackets, so nothing says it is of the team ${TEAM}, which signed the copies of the app already out.`
        : `The certificate ${chosen.identity} is of the team ${team}, and the copies of the app already out were signed by the team ${TEAM}. A copy puts in a newer build only when the same team signed it, so every one of them would refuse this release.`,
    )
    say(
      chosen.identityFrom === 'environment'
        ? `A release is signed with the Developer ID Application certificate of the team ${TEAM}. AMBIENT_LIVE_SIGN_IDENTITY names this one: name that certificate there, or unset the variable.`
        : `A release is signed with the Developer ID Application certificate of the team ${TEAM}. Set signing up with it: with that certificate in the keychain of this Mac, npm run desktop:signing writes its name.`,
    )
    return 1
  }
  if (chosen.keychainProfile === null) {
    say(`No notary's profile is named with the certificate ${chosen.identity}, so the build would not be notarized, and a Mac stops such a download.`)
    say('npm run desktop:signing sets it up, once.')
    return 1
  }

  // The build names the commit it is of, whatever else is in the checkout: a release is of that commit and nothing more.
  const changed = run('git', ['status', '--porcelain', '--untracked-files=no'], { cwd: repo })
  if (changed.status !== 0 && !asIs) {
    say('git could not say whether the checkout has changes that are not committed, so the build could not be said to be of a commit.')
    say('Run git status here to see why. -- --as-is releases what is in this folder as it stands.')
    return 1
  }
  const files = changed.status === 0 ? changed.stdout.split('\n').filter((line) => line.trim() !== '') : []
  if (files.length > 0 && !asIs) {
    say(`The checkout has changes that are not committed: ${some(files.map((line) => line.slice(3)))}.`)
    say('The build would say which commit it is of and be something else. Commit them or put them away, or release it as it stands with -- --as-is.')
    return 1
  }
  // The page's packages, the engine among them, and the shell's, Electron and the packager among those.
  for (const [folder, shown] of [[repo, ''], [desktop, 'desktop/']]) {
    const behind = behindLockfile(read(join(folder, 'package-lock.json')), read(join(folder, 'node_modules', '.package-lock.json')))
    if (behind === null || behind.length === 0 || asIs) continue
    say(`${shown}node_modules is behind ${shown}package-lock.json: ${some(behind)}.`)
    say(
      `The build would carry what is installed, not what the commit names. ${shown === '' ? 'npm ci' : 'npm run desktop:install'} brings it level; -- --as-is releases it as it stands.`,
    )
    return 1
  }

  const head = run('git', ['log', '-1', '--format=%h %s'], { cwd: repo })
  say(`Releasing ${head.status === 0 && head.stdout.trim() !== '' ? head.stdout.trim() : 'what is in this folder, which git names no commit for'}.`)
  // Only what the last fetch brought is known here, and that is enough to say that a pull was forgotten.
  const ahead = run('git', ['rev-list', '--count', 'HEAD..origin/main'], { cwd: repo })
  const newer = ahead.status === 0 ? Number(ahead.stdout.trim()) : 0
  if (newer > 0) say(`origin/main, as it was last fetched, has ${newer} ${newer === 1 ? 'commit' : 'commits'} this checkout does not: this release is not of the newest main.`)
  say(`It is signed with ${chosen.identity} and notarized under the profile ${chosen.keychainProfile}.`)

  // The host is built again each time: a build with nothing to do is over in seconds, and one after the
  // engine moved is the only way the app does not carry the host of an older engine. A host kept in a
  // folder of its own (`AMBIENT_LIVE_PLUGIN_HOST`, read as package.mjs reads it: whenever it is set, and
  // from desktop/, where the packaging runs) is built by whoever keeps it.
  const universal = options.thisChip !== true
  const elsewhere = env.AMBIENT_LIVE_PLUGIN_HOST !== undefined
  const hostBuild = resolve(desktop, env.AMBIENT_LIVE_PLUGIN_HOST ?? join('build', 'host'))
  if (!options.skipHost && !elsewhere) {
    // CMake reads the chips only when it first sets the folder up, so that is when they are said.
    const first = universal && !existsSync(join(hostBuild, 'CMakeCache.txt'))
    say(first ? 'The plug-in host, for Apple and Intel chips. The first build takes about ten minutes:' : 'The plug-in host:')
    const status = hand('npm', ['run', 'desktop:host'], { cwd: repo, ...(first ? { env: { ...BOTH_CHIPS, ...pick(env, Object.keys(BOTH_CHIPS)) } } : {}) })
    if (status !== 0) {
      say('The plug-in host did not build, so no app was made and nothing was published.')
      return status ?? 1
    }
  }

  // The packager stops over a host built for one chip, but only after the page is built, and what it
  // says does not name the cause. So the host is asked first, unless --universal says not to.
  if (universal && !options.universal) {
    const said = run('lipo', ['-archs', pluginHostBinaryPath(hostBuild, { platform })], { cwd: repo })
    const chips = said.status === 0 ? chipsOf(said.stdout) : []
    if (!chips.includes('arm64') || !chips.includes('x86_64')) {
      say(
        chips.length > 0
          ? `The plug-in host is built for ${chips.join(' and ')} only, and a release is for Apple and Intel chips: the site offers a build only to copies on a chip it runs on.`
          : 'lipo could not say which chips the plug-in host is built for, and a release is for Apple and Intel chips.',
      )
      say(
        elsewhere
          ? 'Build that host for both, or release for this Mac\'s chip alone with -- --this-chip: copies on the other chip are then not offered it.'
          : `This builds it for both, from nothing, in about ten minutes: ${HOST_FOR_BOTH}`,
      )
      if (!elsewhere) say('-- --this-chip releases for this Mac\'s chip alone: copies on the other chip are then not offered it. -- --universal goes on without asking the host.')
      return 1
    }
  }

  say('The app:')
  const packed = hand('npm', ['run', 'desktop:package', '--', ...(universal ? ['--universal'] : [])], { cwd: repo })
  if (packed !== 0) {
    say('No build came out, so nothing was published. What stopped it is above.')
    return packed ?? 1
  }
  const dist = join(desktop, 'build', 'dist')
  const wrong = notARelease(readBuildManifest(dist), dist)
  if (wrong !== null) {
    say(`The build was made and ${wrong}, so it is no release and was not published.`)
    return 1
  }

  say('To the site:')
  const account = typeof options.account === 'string' && options.account !== '' ? ['--account', options.account] : []
  const published = hand(node, [join(desktop, 'publish.mjs'), ...account], { cwd: repo })
  if (published !== 0) {
    say('The build is made and is not on the site as a release. npm run desktop:publish sends it without building again.')
    return published ?? 1
  }

  say(
    `That is the new version${universal ? '' : ", for this Mac's chip: a copy on the other chip is not offered it"}. A copy of the app signed with this Developer ID hears of it by itself: a little after it next starts, or within six hours while it runs. Check for Updates… in its menu looks now.`,
  )
  say('It fetches the version in the background, says "Update ready" in the top bar, and puts it in when the app is next quit. Where the site is in early access, a copy has to be signed in to be handed it.')
  return 0
}

const HELP = `Usage: npm run desktop:release -- [options]

Makes a new version of the Mac app and puts it on the site: builds the plug-in
host, the page and the app, signed with the Developer ID and notarized, and
sends the disk image and the zip copies update themselves from. Copies of the
app look for it by themselves.

  --this-chip       for this Mac's chip only. Copies of the app on the
                    other chip are not offered such a release
  --universal       for Apple and Intel chips, without first asking what
                    the plug-in host is built for
                    (default: both chips, and it stops when the host is
                    built for one)
  --skip-host       do not build the plug-in host again
  --as-is           release with changes that are not committed, or with
                    node_modules behind package-lock.json
  --account <dir>   publish with the sign-in kept in that folder
  --help            this
`

/** Runs a command and answers how it ended and what it printed. One that could not be started ended with no status. */
function run(command, args, { cwd } = {}) {
  const { status, stdout } = spawnSync(command, args, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], timeout: 120_000 })
  return { status, stdout: stdout ?? '' }
}

/**
 * Runs a command with this terminal as its own, and answers its status: 130
 * for one that Ctrl+C ended, none for one that could not be started. Ctrl+C
 * reaches the command, which is in the foreground with this program; it is
 * not to end this program under it, which would leave the command going on
 * by itself (the publish step signs out before it ends) with the prompt back.
 */
function hand(command, args, { cwd, env } = {}) {
  const wait = () => {}
  process.on('SIGINT', wait)
  try {
    const { status, signal } = spawnSync(command, args, { cwd, stdio: 'inherit', ...(env ? { env: { ...process.env, ...env } } : {}) })
    return signal === 'SIGINT' ? 130 : status
  } finally {
    process.off('SIGINT', wait)
  }
}

async function main(argv) {
  let args
  try {
    args = parseArgs({
      args: argv,
      options: {
        universal: { type: 'boolean', default: false },
        'this-chip': { type: 'boolean', default: false },
        'skip-host': { type: 'boolean', default: false },
        'as-is': { type: 'boolean', default: false },
        account: { type: 'string' },
        help: { type: 'boolean', short: 'h' },
      },
    })
  } catch (error) {
    console.error(`${error.message}\n\n${HELP}`)
    return 1
  }
  if (args.values.help) {
    process.stdout.write(HELP)
    return 0
  }
  return release({
    repo: resolve(here, '..'),
    options: {
      universal: args.values.universal,
      thisChip: args.values['this-chip'],
      skipHost: args.values['skip-host'],
      asIs: args.values['as-is'],
      account: args.values.account,
    },
    run,
    hand,
    say: (line) => console.log(line),
  })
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
