// Setting up signing, with stand-ins for the keychain and for Apple's tools:
// nothing here runs `security` or `xcrun`, which this machine does not have,
// and the certificates, teams and profiles are made up. What `security
// find-identity` prints is written out below from its documented shape, not
// taken from a Mac.

import assert from 'node:assert/strict'
import { execFile } from 'node:child_process'
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'

import {
  DEFAULT_PROFILE,
  SIGNING_FILE,
  checkSigning,
  developerIds,
  readSigningFile,
  setUpSigning,
  signingCertificates,
  signingFor,
  teamOf,
  writeSigningFile,
} from '../signing.mjs'

const desktop = join(dirname(fileURLToPath(import.meta.url)), '..')
const PROGRAM = join(desktop, 'signing.mjs')

const OURS = 'Developer ID Application: A Maker (AB12CDE345)'
const THEIRS = 'Developer ID Application: Another Maker, Inc. (ZY98XWV765)'
const DEVELOPMENT = 'Apple Development: maker@example.com (QRS4TUV567)'
const INSTALLER = 'Developer ID Installer: A Maker (AB12CDE345)'

/** What `security find-identity -v -p codesigning` prints for these certificates. */
const keychain = (...names) =>
  `${names.map((name, index) => `  ${index + 1}) ${'0123456789ABCDEF'[index % 16].repeat(40)} "${name}"`).join('\n')}\n` +
  `     ${names.length} valid identities found\n`

let dir
let file
beforeEach(() => {
  dir = mkdtempSync(join(tmpdir(), 'ambient-town-signing-'))
  file = join(dir, SIGNING_FILE)
})
afterEach(() => rmSync(dir, { recursive: true, force: true }))

/**
 * A Mac for the setup to run on: a keychain with these certificates and these
 * notary profiles, a person who gives these answers, and Apple's tool, which
 * keeps the profile it is asked to (or does not). Everything that was run,
 * handed the terminal, asked and said is kept.
 */
function mac({ certificates = [OURS], profiles = [], answers = [], stores = true, storedWorks = true, security = 0 } = {}) {
  const works = new Set(profiles)
  const there = { ran: [], handed: [], asked: [], said: [], works }
  const profileIn = (args) => args[args.indexOf('--keychain-profile') + 1]
  return {
    there,
    tools: {
      platform: 'darwin',
      env: {},
      file,
      run: (command, args) => {
        there.ran.push([command, ...args].join(' '))
        if (command === 'security') {
          return security === 0
            ? { status: 0, stdout: keychain(...certificates), stderr: '' }
            : { status: security, stdout: '', stderr: 'SecKeychainCopyDefault: no keychain\n' }
        }
        if (command === 'xcrun' && args[0] === 'notarytool' && args[1] === 'history') {
          return works.has(profileIn(args))
            ? { status: 0, stdout: 'Successfully received submission history.\n', stderr: '' }
            : { status: 69, stdout: '', stderr: `Error: No Keychain password item found for profile: ${profileIn(args)}\n` }
        }
        return { status: null, stdout: '', stderr: '' }
      },
      hand: (command, args) => {
        there.handed.push([command, ...args].join(' '))
        if (!stores) return 1
        if (storedWorks) works.add(args[2])
        return 0
      },
      ask: async (question) => {
        there.asked.push(question)
        return answers.length > 0 ? answers.shift() : null
      },
      say: (line) => there.said.push(line),
    },
  }
}

describe('what is in the keychain', () => {
  it('is read from the names in quotes, each once', () => {
    const said = keychain(DEVELOPMENT, OURS, INSTALLER, THEIRS, OURS)
    assert.deepEqual(signingCertificates(said), [DEVELOPMENT, OURS, INSTALLER, THEIRS])
    // A name with a comma, a dot and brackets of its own comes through whole.
    assert.equal(signingCertificates(said)[3], 'Developer ID Application: Another Maker, Inc. (ZY98XWV765)')
  })

  it('leaves out every kind but the one a downloaded app is signed with', () => {
    assert.deepEqual(developerIds(keychain(DEVELOPMENT, OURS, INSTALLER, THEIRS)), [OURS, THEIRS])
    const others = [DEVELOPMENT, INSTALLER, 'Apple Distribution: A Maker (AB12CDE345)', '3rd Party Mac Developer Application: A Maker (AB12CDE345)']
    assert.deepEqual(developerIds(keychain(...others)), [])
  })

  it('finds none in a keychain that has none, or in something that is no list', () => {
    assert.deepEqual(signingCertificates('     0 valid identities found\n'), [])
    assert.deepEqual(developerIds('     0 valid identities found\n'), [])
    assert.deepEqual(developerIds(''), [])
    assert.deepEqual(developerIds(undefined), [])
    assert.deepEqual(developerIds('security: command not found'), [])
  })

  it('leaves out a certificate the system found something wrong with', () => {
    // Listed without `-v`, a certificate that no longer holds carries the reason after its name.
    const said =
      `  1) ${'A'.repeat(40)} "${OURS}" (CSSMERR_TP_CERT_REVOKED)\n` +
      `  2) ${'B'.repeat(40)} "${THEIRS}"\n` +
      '     2 identities found\n'
    assert.deepEqual(developerIds(said), [THEIRS])
  })

  it('tells the team from a certificate’s name', () => {
    assert.equal(teamOf(OURS), 'AB12CDE345')
    assert.equal(teamOf(THEIRS), 'ZY98XWV765')
    assert.equal(teamOf('Developer ID Application: A Maker'), null)
    assert.equal(teamOf(null), null)
  })
})

describe('where signing comes from', () => {
  const kept = { identity: OURS, keychainProfile: 'ambient-town' }

  it('is the file when no variable is set', () => {
    assert.deepEqual(signingFor({ env: {}, file: kept }), { identity: OURS, keychainProfile: 'ambient-town', identityFrom: 'file', profileFrom: 'file' })
    assert.deepEqual(signingFor({ env: { AMBIENT_LIVE_SIGN_IDENTITY: '  ', APPLE_KEYCHAIN_PROFILE: '' }, file: kept }).identityFrom, 'file')
  })

  it('is the variables when they are set, whatever the file says', () => {
    assert.deepEqual(signingFor({ env: { AMBIENT_LIVE_SIGN_IDENTITY: ` ${THEIRS} `, APPLE_KEYCHAIN_PROFILE: 'another' }, file: kept }), {
      identity: THEIRS,
      keychainProfile: 'another',
      identityFrom: 'environment',
      profileFrom: 'environment',
    })
  })

  it('does not notarize a certificate named by hand under the file’s profile', () => {
    // As before there was a file: the identity with no profile is signed and not notarized.
    assert.deepEqual(signingFor({ env: { AMBIENT_LIVE_SIGN_IDENTITY: THEIRS }, file: kept }), {
      identity: THEIRS,
      keychainProfile: null,
      identityFrom: 'environment',
      profileFrom: null,
    })
  })

  it('takes another profile than the file’s from the variable', () => {
    assert.deepEqual(signingFor({ env: { APPLE_KEYCHAIN_PROFILE: 'another' }, file: kept }), {
      identity: OURS,
      keychainProfile: 'another',
      identityFrom: 'file',
      profileFrom: 'environment',
    })
  })

  it('is nothing when neither names a certificate', () => {
    const nothing = { identity: null, keychainProfile: null, identityFrom: null, profileFrom: null }
    assert.deepEqual(signingFor({ env: {}, file: null }), nothing)
    assert.deepEqual(signingFor(), nothing)
    // A profile with no certificate signs nothing, as before.
    assert.deepEqual(signingFor({ env: { APPLE_KEYCHAIN_PROFILE: 'another' }, file: null }), nothing)
    // A file with a certificate and no profile: signed, not notarized.
    assert.deepEqual(signingFor({ env: {}, file: { identity: OURS, keychainProfile: null } }), {
      identity: OURS,
      keychainProfile: null,
      identityFrom: 'file',
      profileFrom: null,
    })
  })

  it('is kept in a file of two labels and read back', () => {
    assert.equal(readSigningFile(file), null)
    assert.equal(writeSigningFile(file, { ...kept, password: 'made-up-and-never-written' }), file)
    assert.equal(readFileSync(file, 'utf8'), `{\n  "identity": "${OURS}",\n  "keychainProfile": "ambient-town"\n}\n`)
    assert.deepEqual(readSigningFile(file), kept)

    // Anything else in a file is not read, and a file that names no certificate is no setup.
    writeFileSync(file, JSON.stringify({ identity: ` ${OURS} `, keychainProfile: 7, appleId: 'maker@example.com' }))
    assert.deepEqual(readSigningFile(file), { identity: OURS, keychainProfile: null })
    writeFileSync(file, JSON.stringify({ keychainProfile: 'ambient-town' }))
    assert.equal(readSigningFile(file), null)
    writeFileSync(file, 'not json')
    assert.equal(readSigningFile(file), null)
    writeFileSync(file, 'null')
    assert.equal(readSigningFile(file), null)
  })
})

describe('the setup', () => {
  it('takes the one certificate and a profile that works, asks nothing, and writes the file', async () => {
    const { there, tools } = mac({ certificates: [DEVELOPMENT, OURS, INSTALLER], profiles: [DEFAULT_PROFILE] })
    assert.equal(await setUpSigning(tools), 0)

    assert.deepEqual(there.ran, ['security find-identity -v -p codesigning', 'xcrun notarytool history --keychain-profile ambient-town'])
    assert.deepEqual(there.handed, [])
    assert.deepEqual(there.asked, [])
    assert.deepEqual(JSON.parse(readFileSync(file, 'utf8')), { identity: OURS, keychainProfile: 'ambient-town' })
    assert.deepEqual(there.said, [
      `The certificate: ${OURS}`,
      'Asking the keychain and Apple whether the notary\'s profile "ambient-town" works. This needs the network.',
      'The notary\'s profile "ambient-town" is in the keychain and works.',
      `Wrote ${file} with the two names, which are labels and no secrets:`,
      `  identity         ${OURS}`,
      '  keychainProfile  ambient-town',
      'From now on npm run desktop:package signs with this certificate and notarizes. npm run desktop:package -- --adhoc builds without either.',
    ])
  })

  it('says what is needed first when there is no certificate, and stops', async () => {
    const { there, tools } = mac({ certificates: [] })
    assert.equal(await setUpSigning(tools), 1)
    assert.deepEqual(there.ran, ['security find-identity -v -p codesigning'])
    assert.deepEqual(there.said, [
      'There is no "Developer ID Application" certificate in the keychain of this Mac. Two things are needed first:',
      '  1. A paid Apple Developer membership (developer.apple.com/programs). A free Apple ID cannot make this certificate.',
      '  2. The certificate. In Xcode: Settings, Accounts, pick your Apple ID, Manage Certificates, the plus button, Developer ID Application.',
      'Then run npm run desktop:signing again.',
    ])
    assert.equal(existsSync(file), false)

    // Certificates of another kind are named, since one of them is what is usually there.
    const other = mac({ certificates: [DEVELOPMENT, INSTALLER] })
    assert.equal(await setUpSigning(other.tools), 1)
    assert.equal(
      other.there.said[3],
      `What is there is of another kind (${DEVELOPMENT}, ${INSTALLER}): a Mac refuses a downloaded app that is signed with one of those.`,
    )
    assert.equal(existsSync(file), false)
  })

  it('asks which of several, by number, until it is given one', async () => {
    const { there, tools } = mac({ certificates: [OURS, DEVELOPMENT, THEIRS], profiles: [DEFAULT_PROFILE], answers: ['', 'the second', '3', ' 2 '] })
    assert.equal(await setUpSigning(tools), 0)

    assert.deepEqual(there.said.slice(0, 3), [
      'There are 2 "Developer ID Application" certificates in the keychain:',
      `  1) ${OURS}`,
      `  2) ${THEIRS}`,
    ])
    assert.deepEqual(there.asked, Array(4).fill('Which one signs the app? (1 to 2) '))
    assert.deepEqual(there.said.slice(3, 7), [...Array(3).fill('Give a number from 1 to 2.'), `The certificate: ${THEIRS}`])
    assert.deepEqual(readSigningFile(file), { identity: THEIRS, keychainProfile: 'ambient-town' })
  })

  it('writes nothing when the question is left, or when there is no terminal to ask in', async () => {
    const left = mac({ certificates: [OURS, THEIRS], profiles: [DEFAULT_PROFILE] })
    assert.equal(await setUpSigning(left.tools), 130)
    assert.equal(left.there.said.at(-1), 'Stopped. Nothing was written.')
    assert.equal(existsSync(file), false)

    const piped = mac({ certificates: [OURS, THEIRS], profiles: [DEFAULT_PROFILE] })
    assert.equal(await setUpSigning({ ...piped.tools, terminal: false }), 1)
    assert.deepEqual(piped.there.asked, [])
    assert.deepEqual(piped.there.said, [
      'There are 2 "Developer ID Application" certificates in the keychain, and which one signs the app has to be asked. This needs a terminal to ask in. Run npm run desktop:signing in Terminal.',
    ])
    assert.equal(existsSync(file), false)
  })

  it('hands the terminal to Apple’s own tool for a profile that is not there, and never asks for a password itself', async () => {
    const { there, tools } = mac()
    assert.equal(await setUpSigning(tools), 0)

    assert.deepEqual(there.ran, [
      'security find-identity -v -p codesigning',
      'xcrun notarytool history --keychain-profile ambient-town',
      'xcrun notarytool history --keychain-profile ambient-town',
    ])
    // The tool is started with the profile's name and nothing else: what it asks and is told is between it and the person.
    assert.deepEqual(there.handed, ['xcrun notarytool store-credentials ambient-town'])
    assert.deepEqual(there.asked, [])
    assert.deepEqual(there.said.slice(2, 14), [
      'The notary\'s profile "ambient-town" does not answer, so Apple\'s own tool makes it now: xcrun notarytool store-credentials "ambient-town"',
      "From here until it ends, the questions on the screen are Apple's tool asking, and what you type goes to it and into the keychain.",
      'This program never reads, asks for, prints or stores a password.',
      'It asks for three things:',
      '  - the Apple ID of the developer account, which is an email address',
      '  - the team id, which for this certificate is AB12CDE345',
      '  - an app-specific password, which is not the password of the Apple ID. One is made at account.apple.com,',
      '    under Sign-In and Security, App-Specific Passwords. Paste it at the prompt: it is not shown.',
      'If it first asks for the path of an App Store Connect API key, press Return with nothing typed: that is another way in, not used here.',
      '',
      '',
      'The notary\'s profile "ambient-town" is in the keychain and works.',
    ])
    assert.deepEqual(readSigningFile(file), { identity: OURS, keychainProfile: 'ambient-town' })
    assert.deepEqual(Object.keys(JSON.parse(readFileSync(file, 'utf8'))), ['identity', 'keychainProfile'])
  })

  it('says that it reads no password before Apple’s tool is started', async () => {
    const { there, tools } = mac()
    let saidBefore = null
    const hand = tools.hand
    tools.hand = (...args) => {
      saidBefore = [...there.said]
      return hand(...args)
    }
    await setUpSigning(tools)
    assert.equal(saidBefore.includes('This program never reads, asks for, prints or stores a password.'), true)
    assert.equal(saidBefore.some((line) => line.includes('account.apple.com')), true)
  })

  it('takes a profile of another name, and one kept in another keychain', async () => {
    const { there, tools } = mac()
    assert.equal(await setUpSigning({ ...tools, profile: 'elsewhere', env: { APPLE_KEYCHAIN: '/somewhere/build.keychain-db' } }), 0)
    assert.deepEqual(there.ran.slice(1), Array(2).fill('xcrun notarytool history --keychain-profile elsewhere --keychain /somewhere/build.keychain-db'))
    assert.deepEqual(there.handed, ['xcrun notarytool store-credentials elsewhere --keychain /somewhere/build.keychain-db'])
    assert.deepEqual(readSigningFile(file), { identity: OURS, keychainProfile: 'elsewhere' })
  })

  it('writes nothing when Apple’s tool did not keep the profile, or kept one that does not answer', async () => {
    const failed = mac({ stores: false })
    assert.equal(await setUpSigning(failed.tools), 1)
    assert.equal(failed.there.said.at(-1), "Apple's tool did not keep the profile, so nothing was written. Run npm run desktop:signing again when it is to be tried once more.")
    assert.equal(existsSync(file), false)

    const silent = mac({ storedWorks: false })
    assert.equal(await setUpSigning(silent.tools), 1)
    assert.equal(
      silent.there.said.at(-1),
      'Apple\'s tool ended well and the profile "ambient-town" still does not answer, so nothing was written. npm run desktop:signing -- --check asks it again.',
    )
    assert.equal(existsSync(file), false)

    // No terminal to hand over: the tool is not started.
    const piped = mac()
    assert.equal(await setUpSigning({ ...piped.tools, terminal: false }), 1)
    assert.deepEqual(piped.there.handed, [])
    assert.equal(piped.there.said.at(-1), 'The notary\'s profile "ambient-town" does not answer, and making it asks questions. This needs a terminal to ask in. Run npm run desktop:signing in Terminal.')
    assert.equal(existsSync(file), false)
  })

  it('says so when the keychain cannot be listed', async () => {
    const { there, tools } = mac({ security: 1 })
    assert.equal(await setUpSigning(tools), 1)
    assert.deepEqual(there.said, ['security find-identity did not answer, so the certificates in the keychain cannot be listed: SecKeychainCopyDefault: no keychain'])
    assert.equal(existsSync(file), false)
  })

  it('is for the Mac that builds, and stops anywhere else', async () => {
    const { there, tools } = mac()
    for (const platform of ['linux', 'win32']) {
      there.said.length = 0
      assert.equal(await setUpSigning({ ...tools, platform }), 1)
      assert.deepEqual(there.said, ['This sets up signing on the Mac that builds the app: run it there, in Terminal. This machine is not a Mac.'])
    }
    assert.equal(await checkSigning({ ...tools, platform: 'linux' }), 1)
    assert.deepEqual(there.ran, [])
    assert.equal(existsSync(file), false)
  })
})

describe('--check', () => {
  it('says what is set up, that each part answers, and ends well', async () => {
    const { there, tools } = mac({ certificates: [DEVELOPMENT, OURS], profiles: [DEFAULT_PROFILE] })
    writeSigningFile(file, { identity: OURS, keychainProfile: DEFAULT_PROFILE })
    const before = readFileSync(file, 'utf8')
    assert.equal(await checkSigning(tools), 0)

    assert.deepEqual(there.said, [
      `Certificate: ${OURS} (from desktop/signing.json)`,
      '  It is in the keychain.',
      "Notary's profile: ambient-town (from desktop/signing.json)",
      '  It is in the keychain and works.',
      'A build signs with this certificate and notarizes.',
    ])
    assert.deepEqual(there.ran, ['security find-identity -v -p codesigning', 'xcrun notarytool history --keychain-profile ambient-town'])
    // It changes nothing and hands the terminal to nobody.
    assert.deepEqual(there.handed, [])
    assert.deepEqual(there.asked, [])
    assert.equal(readFileSync(file, 'utf8'), before)
  })

  it('ends badly when nothing is set up', async () => {
    const { there, tools } = mac({ profiles: [DEFAULT_PROFILE] })
    assert.equal(await checkSigning(tools), 1)
    assert.deepEqual(there.said, [
      'Signing is not set up: there is no desktop/signing.json that names a certificate, and AMBIENT_LIVE_SIGN_IDENTITY is not set.',
      'A build is ad-hoc signed until it is. npm run desktop:signing sets it up.',
    ])
    assert.deepEqual(there.ran, [])
    assert.equal(existsSync(file), false)
  })

  it('ends badly when the certificate has gone from the keychain', async () => {
    const { there, tools } = mac({ certificates: [DEVELOPMENT, THEIRS], profiles: [DEFAULT_PROFILE] })
    writeSigningFile(file, { identity: OURS, keychainProfile: DEFAULT_PROFILE })
    assert.equal(await checkSigning(tools), 1)
    assert.deepEqual(there.said, [
      `Certificate: ${OURS} (from desktop/signing.json)`,
      '  It is not in the keychain of this Mac.',
      "Notary's profile: ambient-town (from desktop/signing.json)",
      '  It is in the keychain and works.',
      'As things are, a build would not sign and notarize. npm run desktop:signing sets it up.',
    ])
  })

  it('ends badly when the profile no longer answers, or none is named', async () => {
    const gone = mac()
    writeSigningFile(file, { identity: OURS, keychainProfile: DEFAULT_PROFILE })
    assert.equal(await checkSigning(gone.tools), 1)
    assert.deepEqual(gone.there.said.slice(1), [
      '  It is in the keychain.',
      "Notary's profile: ambient-town (from desktop/signing.json)",
      '  It does not answer: it is not in the keychain, or what it holds is no longer taken, or Apple could not be reached.',
      'As things are, a build would not sign and notarize. npm run desktop:signing sets it up.',
    ])

    const none = mac({ profiles: [DEFAULT_PROFILE] })
    writeSigningFile(file, { identity: OURS, keychainProfile: null })
    assert.equal(await checkSigning(none.tools), 1)
    assert.deepEqual(none.there.said.slice(2), [
      "Notary's profile: none is named, so a build would be signed and not notarized.",
      'As things are, a build would not sign and notarize. npm run desktop:signing sets it up.',
    ])
    assert.deepEqual(none.there.ran, ['security find-identity -v -p codesigning'])
  })

  it('checks what a build would use: the variables before the file, and a name the way the packager finds it', async () => {
    const { there, tools } = mac({ certificates: [OURS, THEIRS], profiles: ['another'] })
    writeSigningFile(file, { identity: OURS, keychainProfile: DEFAULT_PROFILE })
    // The packager is given the name without its kind, and finds the certificate whose name has it.
    const env = { AMBIENT_LIVE_SIGN_IDENTITY: 'Another Maker, Inc. (ZY98XWV765)', APPLE_KEYCHAIN_PROFILE: 'another' }
    assert.equal(await checkSigning({ ...tools, env }), 0)
    assert.deepEqual(there.said, [
      'Certificate: Another Maker, Inc. (ZY98XWV765) (from AMBIENT_LIVE_SIGN_IDENTITY)',
      '  It is in the keychain.',
      "Notary's profile: another (from APPLE_KEYCHAIN_PROFILE)",
      '  It is in the keychain and works.',
      'A build signs with this certificate and notarizes.',
    ])

    // A name that only a certificate of another kind has is no Developer ID in the keychain.
    there.said.length = 0
    assert.equal(await checkSigning({ ...tools, env: { ...env, AMBIENT_LIVE_SIGN_IDENTITY: 'maker@example.com' } }), 1)
    assert.equal(there.said[1], '  It is not in the keychain of this Mac.')
  })

  it('ends badly when the keychain cannot be listed', async () => {
    const { there, tools } = mac({ security: 1, profiles: [DEFAULT_PROFILE] })
    writeSigningFile(file, { identity: OURS, keychainProfile: DEFAULT_PROFILE })
    assert.equal(await checkSigning(tools), 1)
    assert.equal(there.said[1], 'security find-identity did not answer, so the certificates in the keychain cannot be listed: SecKeychainCopyDefault: no keychain')
    assert.equal(there.said.at(-1), 'As things are, a build would not sign and notarize. npm run desktop:signing sets it up.')
  })
})

describe('run as a program', () => {
  /** Runs `node signing.mjs …` with no terminal, and answers how it ended and what it printed. */
  const run = (args) =>
    new Promise((done) => {
      execFile(process.execPath, [PROGRAM, ...args], (error, stdout, stderr) => done({ code: error ? error.code : 0, stdout, stderr }))
    })
  // This machine is not a Mac, which is all that can be seen of the program here. On a Mac these would start the real thing.
  const offAMac = process.platform !== 'darwin'

  it('says it is for the Mac that builds, and writes nothing', { skip: !offAMac }, async () => {
    for (const args of [[], ['--check'], ['--profile', 'another']]) {
      const { code, stdout, stderr } = await run(args)
      assert.equal(code, 1)
      assert.equal(stdout, 'This sets up signing on the Mac that builds the app: run it there, in Terminal. This machine is not a Mac.\n')
      assert.equal(stderr, '')
    }
    assert.equal(existsSync(join(desktop, SIGNING_FILE)), false)
  })

  it('says how it is used, and refuses a profile name that would read as an option', async () => {
    const help = await run(['--help'])
    assert.equal(help.code, 0)
    assert.match(help.stdout, /^Usage: npm run desktop:signing -- \[options\]/)
    assert.match(help.stdout, /No password passes through this program\./)

    const named = await run(['--profile=--apple-id'])
    assert.equal(named.code, 1)
    assert.match(named.stderr, /^"--apple-id" is no name for a profile: /)
    const unknown = await run(['--password', 'made-up'])
    assert.equal(unknown.code, 1)
    assert.match(unknown.stderr, /Unknown option '--password'/)
  })
})
