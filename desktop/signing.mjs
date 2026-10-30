#!/usr/bin/env node
// Sets up signing on the Mac that builds the app. Run once, by a person, in
// Terminal:
//
//   npm run desktop:signing                        find the certificate, make sure of the notary's profile
//   npm run desktop:signing -- --profile <name>    with a profile of another name than ambient-town
//   npm run desktop:signing -- --check             change nothing: say what is set up and whether it answers
//
// A build that a Mac opens without objecting is signed with a "Developer ID
// Application" certificate and notarized by Apple. Both need something in the
// keychain of the Mac that builds: the certificate with its private key, and
// a profile under which `xcrun notarytool` keeps the Apple ID, the team and
// an app-specific password. This finds the first, makes the second with
// Apple's own tool when it is not there, and writes their two names to
// desktop/signing.json, which package.mjs reads. From then on `npm run
// desktop:package` signs and notarizes with no variable set.
//
// No secret passes through here. The file holds two labels: the certificate's
// name and the profile's name. The password is asked for by Apple's tool, in
// the terminal handed straight to it, and goes from there to the keychain:
// this program never reads, asks for, prints or stores one.
//
// What it runs and what it asks are handed in, as `fetch` is to
// `publishBuild`, so the steps run in a test with stand-ins for the commands.
// This was written on a machine that is not a Mac, from what `security` and
// `notarytool` are documented to print. It has met one real keychain since
// (2026-10-13: one certificate, a profile Apple's tool refused and then
// kept); the other ways through have run only in the test.

import { spawnSync } from 'node:child_process'
import { mkdirSync, readFileSync, realpathSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { createInterface } from 'node:readline'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

/** Where the two names are kept, beside this file. It is not in the repository (.gitignore). */
export const SIGNING_FILE = 'signing.json'
/** The notary's profile, unless another is named. */
export const DEFAULT_PROFILE = 'ambient-town'
/** The kind of certificate Apple issues for apps handed out outside its store. */
const KIND = 'Developer ID Application:'
/** How the file is called in what is said: it is always this one. */
const FILE_SHOWN = `desktop/${SIGNING_FILE}`

const here = dirname(fileURLToPath(import.meta.url))

/**
 * The names of the signing certificates in what `security find-identity -v
 * -p codesigning` printed, each once: a certificate that is in two keychains
 * is listed twice. A line reads `1) 0123ABCD… "Developer ID Application: A
 * Name (AB12CDE345)"`, and the name is what is between the quotes. A line
 * that goes on after the name is a certificate the system found something
 * wrong with (revoked, expired), and is left out.
 */
export function signingCertificates(said) {
  const names = []
  for (const line of String(said ?? '').split('\n')) {
    const name = /^\s*\d+\)\s+[0-9A-Fa-f]{40}\s+"(.+)"\s*$/.exec(line)?.[1]
    if (name !== undefined && !names.includes(name)) names.push(name)
  }
  return names
}

/** Of those, the ones a downloaded app can be signed with. */
export function developerIds(said) {
  return signingCertificates(said).filter((name) => name.startsWith(KIND))
}

/** The team a certificate is of: the ten characters in brackets at the end of its name, or null. */
export function teamOf(identity) {
  return /\(([A-Z0-9]{10})\)\s*$/.exec(identity ?? '')?.[1] ?? null
}

const label = (value) => (typeof value === 'string' && value.trim() !== '' ? value.trim() : null)

/** What the file at a path names: `{ identity, keychainProfile }`, or null when there is none to read or it names no certificate. */
export function readSigningFile(path) {
  try {
    const kept = JSON.parse(readFileSync(path, 'utf8'))
    const identity = label(kept?.identity)
    return identity === null ? null : { identity, keychainProfile: label(kept.keychainProfile) }
  } catch {
    // No file, or one that is not JSON: signing is not set up.
    return null
  }
}

/** Writes the two names, and nothing else, and answers the path. */
export function writeSigningFile(path, { identity, keychainProfile }) {
  mkdirSync(dirname(path), { recursive: true })
  writeFileSync(path, `${JSON.stringify({ identity, keychainProfile }, null, 2)}\n`)
  return path
}

/**
 * What a build signs and notarizes with: `{ identity, keychainProfile }`,
 * each null where nothing names it, and where each came from (`environment`,
 * `file` or null). `file` is what `readSigningFile` answered.
 *
 * The variables win. `AMBIENT_LIVE_SIGN_IDENTITY` names the certificate, and
 * then the profile is `APPLE_KEYCHAIN_PROFILE` or none: a certificate named
 * by hand with no profile is signed and not notarized, as it was before there
 * was a file, and is not notarized under the file's profile, which belongs
 * with the file's certificate. Without that variable the certificate is the
 * file's, and the profile is the variable's when it is set, else the file's.
 */
export function signingFor({ env = {}, file = null } = {}) {
  const named = label(env.AMBIENT_LIVE_SIGN_IDENTITY)
  const profile = label(env.APPLE_KEYCHAIN_PROFILE)
  if (named !== null) {
    return { identity: named, keychainProfile: profile, identityFrom: 'environment', profileFrom: profile === null ? null : 'environment' }
  }
  const identity = label(file?.identity)
  if (identity === null) return { identity: null, keychainProfile: null, identityFrom: null, profileFrom: null }
  const kept = label(file.keychainProfile)
  return {
    identity,
    keychainProfile: profile ?? kept,
    identityFrom: 'file',
    profileFrom: profile !== null ? 'environment' : kept === null ? null : 'file',
  }
}

const NOT_A_MAC = 'This sets up signing on the Mac that builds the app: run it there, in Terminal. This machine is not a Mac.'
const NO_TERMINAL = 'This needs a terminal to ask in. Run npm run desktop:signing in Terminal.'

/** `--keychain <path>` when the profile is kept in another keychain than the login one, as the packager is told with `APPLE_KEYCHAIN`. */
const keychainOf = (env) => (label(env.APPLE_KEYCHAIN) === null ? [] : ['--keychain', label(env.APPLE_KEYCHAIN)])

/** Lists the certificates. Answers what `security` printed, or null after saying why it did not. */
async function listed({ run, say }) {
  const { status, stdout, stderr } = await run('security', ['find-identity', '-v', '-p', 'codesigning'])
  if (status === 0) return stdout ?? ''
  say(`security find-identity did not answer, so the certificates in the keychain cannot be listed${label(stderr) ? `: ${label(stderr)}` : '.'}`)
  return null
}

/**
 * Whether the notary's profile is in the keychain and Apple takes what it
 * holds: `notarytool history` ends well only then. It asks Apple, so a Mac
 * that is off the network is answered as one without the profile.
 */
async function profileAnswers(profile, { run, env }) {
  const { status } = await run('xcrun', ['notarytool', 'history', '--keychain-profile', profile, ...keychainOf(env)])
  return status === 0
}

/**
 * The setup: finds the certificate, makes sure of the profile, writes the
 * file. Answers the status to end with: 0 when the file was written.
 *
 * @param {object} options
 * @param {string} options.file  Where `signing.json` is written.
 * @param {string} [options.profile]  The notary's profile.
 * @param {string} [options.platform]
 * @param {Record<string, string | undefined>} [options.env]
 * @param {boolean} [options.terminal]  Whether there is a terminal to ask in and to hand to Apple's tool.
 * @param {(command: string, args: string[]) => { status: number | null, stdout?: string, stderr?: string } | Promise<…>} options.run
 *   Runs a command and answers how it ended and what it printed.
 * @param {(command: string, args: string[]) => number | null | Promise<number | null>} options.hand
 *   Runs a command with the terminal handed straight through, and answers how it ended. Nothing it asks or is told passes through here.
 * @param {(question: string) => Promise<string | null>} options.ask  One question; null when it was left unanswered.
 * @param {(line: string) => void} options.say
 */
export async function setUpSigning({ file, profile = DEFAULT_PROFILE, platform = process.platform, env = process.env, terminal = true, run, hand, ask, say }) {
  if (platform !== 'darwin') {
    say(NOT_A_MAC)
    return 1
  }

  const said = await listed({ run, say })
  if (said === null) return 1
  const found = developerIds(said)
  if (found.length === 0) {
    say('There is no "Developer ID Application" certificate in the keychain of this Mac. Two things are needed first:')
    say('  1. A paid Apple Developer membership (developer.apple.com/programs). A free Apple ID cannot make this certificate.')
    say('  2. The certificate. In Xcode: Settings, Accounts, pick your Apple ID, Manage Certificates, the plus button, Developer ID Application.')
    const others = signingCertificates(said)
    if (others.length > 0) {
      say(`What is there is of another kind (${others.join(', ')}): a Mac refuses a downloaded app that is signed with one of those.`)
    }
    say('Then run npm run desktop:signing again.')
    return 1
  }

  let identity = found[0]
  if (found.length === 1) {
    say(`The certificate: ${identity}`)
  } else {
    if (!terminal) {
      say(`There are ${found.length} "Developer ID Application" certificates in the keychain, and which one signs the app has to be asked. ${NO_TERMINAL}`)
      return 1
    }
    say(`There are ${found.length} "Developer ID Application" certificates in the keychain:`)
    found.forEach((name, index) => say(`  ${index + 1}) ${name}`))
    for (;;) {
      const answer = await ask(`Which one signs the app? (1 to ${found.length}) `)
      if (answer === null) {
        say('Stopped. Nothing was written.')
        return 130
      }
      const picked = /^\s*(\d+)\s*$/.exec(answer)?.[1]
      if (picked !== undefined && Number(picked) >= 1 && Number(picked) <= found.length) {
        identity = found[Number(picked) - 1]
        break
      }
      say(`Give a number from 1 to ${found.length}.`)
    }
    say(`The certificate: ${identity}`)
  }

  say(`Asking the keychain and Apple whether the notary's profile "${profile}" works. This needs the network.`)
  if (await profileAnswers(profile, { run, env })) {
    say(`The notary's profile "${profile}" is in the keychain and works.`)
  } else {
    if (!terminal) {
      say(`The notary's profile "${profile}" does not answer, and making it asks questions. ${NO_TERMINAL}`)
      return 1
    }
    const team = teamOf(identity)
    say(`The notary's profile "${profile}" does not answer, so Apple's own tool makes it now: xcrun notarytool store-credentials "${profile}"`)
    say('From here until it ends, the questions on the screen are Apple\'s tool asking, and what you type goes to it and into the keychain.')
    say('This program never reads, asks for, prints or stores a password.')
    say('It asks for three things:')
    say('  - the Apple ID of the developer account, which is an email address')
    say(`  - the team id${team ? `, which for this certificate is ${team}` : ', the ten characters in brackets at the end of the certificate\'s name'}`)
    say('  - an app-specific password, which is not the password of the Apple ID. One is made at account.apple.com,')
    say('    under Sign-In and Security, App-Specific Passwords. Paste it at the prompt: it is not shown.')
    say('If it first asks for the path of an App Store Connect API key, press Return with nothing typed: that is another way in, not used here.')
    say('')
    const status = await hand('xcrun', ['notarytool', 'store-credentials', profile, ...keychainOf(env)])
    say('')
    if (status !== 0) {
      say(`Apple's tool did not keep the profile, so nothing was written. Run npm run desktop:signing again when it is to be tried once more.`)
      return 1
    }
    if (!(await profileAnswers(profile, { run, env }))) {
      say(`Apple's tool ended well and the profile "${profile}" still does not answer, so nothing was written. npm run desktop:signing -- --check asks it again.`)
      return 1
    }
    say(`The notary's profile "${profile}" is in the keychain and works.`)
  }

  writeSigningFile(file, { identity, keychainProfile: profile })
  say(`Wrote ${file} with the two names, which are labels and no secrets:`)
  say(`  identity         ${identity}`)
  say(`  keychainProfile  ${profile}`)
  say('From now on npm run desktop:package signs with this certificate and notarizes. npm run desktop:package -- --adhoc builds without either.')
  return 0
}

/**
 * `--check`: changes nothing. Says what a build would sign and notarize with
 * and whether each part answers, and ends with 0 only when both do.
 */
export async function checkSigning({ file, platform = process.platform, env = process.env, run, say }) {
  if (platform !== 'darwin') {
    say(NOT_A_MAC)
    return 1
  }
  const from = { environment: { identity: 'AMBIENT_LIVE_SIGN_IDENTITY', profile: 'APPLE_KEYCHAIN_PROFILE' }, file: { identity: FILE_SHOWN, profile: FILE_SHOWN } }
  const chosen = signingFor({ env, file: readSigningFile(file) })
  if (chosen.identity === null) {
    say(`Signing is not set up: there is no ${FILE_SHOWN} that names a certificate, and AMBIENT_LIVE_SIGN_IDENTITY is not set.`)
    say('A build is ad-hoc signed until it is. npm run desktop:signing sets it up.')
    return 1
  }

  let ready = true
  say(`Certificate: ${chosen.identity} (from ${from[chosen.identityFrom].identity})`)
  const said = await listed({ run, say })
  // The packager finds a certificate by a part of its name, without the kind in front (package.mjs).
  const part = chosen.identity.replace(/^Developer ID Application:\s*/, '')
  if (said === null) ready = false
  else if (developerIds(said).some((name) => name.includes(part))) say('  It is in the keychain.')
  else {
    say('  It is not in the keychain of this Mac.')
    ready = false
  }

  if (chosen.keychainProfile === null) {
    say("Notary's profile: none is named, so a build would be signed and not notarized.")
    ready = false
  } else {
    say(`Notary's profile: ${chosen.keychainProfile} (from ${from[chosen.profileFrom].profile})`)
    if (await profileAnswers(chosen.keychainProfile, { run, env })) say('  It is in the keychain and works.')
    else {
      say('  It does not answer: it is not in the keychain, or what it holds is no longer taken, or Apple could not be reached.')
      ready = false
    }
  }

  say(ready ? 'A build signs with this certificate and notarizes.' : 'As things are, a build would not sign and notarize. npm run desktop:signing sets it up.')
  return ready ? 0 : 1
}

const HELP = `Usage: npm run desktop:signing -- [options]

Sets up signing on the Mac that builds the app, once: finds the "Developer ID
Application" certificate in the keychain, makes sure the notary's profile is
there (Apple's own tool asks for the Apple ID, the team and an app-specific
password, and keeps them in the keychain), and writes the two names to
${FILE_SHOWN}. No password passes through this program.

  --profile <name>  the name of the notary's keychain profile to set up
                    (default: ${DEFAULT_PROFILE})
  --check           change nothing: say what is set up and whether each part
                    answers. Ends with a status other than 0 when a build
                    would not sign and notarize
  --help            this
`

/** Runs a command and answers how it ended and what it printed. One that could not be started ended with no status. */
function run(command, args) {
  const { status, stdout, stderr } = spawnSync(command, args, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], timeout: 120_000 })
  return { status, stdout: stdout ?? '', stderr: stderr ?? '' }
}

/** Runs a command with this terminal as its own: what it asks and what is typed to it never pass through here. */
function hand(command, args) {
  return spawnSync(command, args, { stdio: 'inherit' }).status
}

/** Asks one question in the terminal. Null when it was left with Ctrl+C or Ctrl+D. */
function ask(question) {
  return new Promise((answered) => {
    const lines = createInterface({ input: process.stdin, output: process.stdout, terminal: true })
    let answer = null
    lines.on('SIGINT', () => lines.close())
    lines.on('close', () => {
      // The line end was never typed when the question was left.
      if (answer === null) process.stdout.write('\n')
      answered(answer)
    })
    lines.question(question, (typed) => {
      answer = typed
      lines.close()
    })
  })
}

async function main(argv) {
  let args
  try {
    args = parseArgs({
      args: argv,
      options: { profile: { type: 'string' }, check: { type: 'boolean', default: false }, help: { type: 'boolean', short: 'h' } },
    })
  } catch (error) {
    console.error(`${error.message}\n\n${HELP}`)
    return 1
  }
  if (args.values.help) {
    process.stdout.write(HELP)
    return 0
  }
  const profile = (args.values.profile ?? DEFAULT_PROFILE).trim()
  // A name is handed to Apple's tool as it is, so it must not read as one of the tool's options.
  if (!/^[A-Za-z0-9][A-Za-z0-9 ._-]*$/.test(profile)) {
    console.error(`"${profile}" is no name for a profile: letters, digits, spaces, dots, - and _, starting with a letter or a digit.`)
    return 1
  }

  const file = join(here, SIGNING_FILE)
  const say = (line) => console.log(line)
  if (args.values.check) return checkSigning({ file, run, say })
  return setUpSigning({ file, profile, terminal: process.stdin.isTTY === true && process.stdout.isTTY === true, run, hand, ask, say })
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
