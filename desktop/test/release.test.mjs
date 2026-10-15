// A release, with stand-ins for everything it runs: nothing here builds,
// signs or sends anything, and neither `git` nor `lipo` nor `npm` is started.
// The checkout is a folder of the test's own, with only the files the
// release reads in it, and the certificate and the profile are made up: only
// the team at the end of the certificate's name is the real one, which a
// release holds to.

import assert from 'node:assert/strict'
import { execFile } from 'node:child_process'
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'

import { BUILD_MANIFEST } from '../publish.mjs'
import { TEAM, behindLockfile, chipsOf, notARelease, release } from '../release.mjs'
import { SIGNING_FILE } from '../signing.mjs'

const desktop = join(dirname(fileURLToPath(import.meta.url)), '..')
const PROGRAM = join(desktop, 'release.mjs')

const OURS = `Developer ID Application: A Maker (${TEAM})`
/** A certificate of the same kind that another team was issued. */
const THEIRS = 'Developer ID Application: Another (ZY98XWV765)'
const PROFILE = 'a-profile'
const ENGINE = '@kieranklaassen/live-mix'
const IMAGE = 'Ambient-Town-mac-universal.dmg'
const ZIP = 'Ambient-Town-mac-universal.zip'

const engineAt = (commit) => ({ version: '0.1.0', resolved: `git+ssh://git@github.com/kieranklaassen/live-mix.git#${commit}` })
const lockfile = (packages) => ({ lockfileVersion: 3, packages: { '': { name: 'a-checkout' }, ...packages } })
const write = (path, value) => {
  mkdirSync(dirname(path), { recursive: true })
  writeFileSync(path, typeof value === 'string' ? value : `${JSON.stringify(value, null, 2)}\n`)
}

let repo
beforeEach(() => {
  repo = mkdtempSync(join(tmpdir(), 'ambient-town-release-'))
})
afterEach(() => rmSync(repo, { recursive: true, force: true }))

/**
 * A Mac with a checkout to release from. `signing` is what signing.json
 * names, `changed` what `git status` prints (null: git fails), `chips` what
 * `lipo` says of the host, `hostSetUp` whether the host's build folder was
 * set up before, `built` the build.json the packaging leaves (with the files
 * it names beside it), and `host`, `packs` and `publishes` are what the three
 * steps end with. Everything that was run and handed the terminal is kept in
 * the order it happened (`did`), and by kind, with what was said and the
 * environment each step was handed.
 */
function mac({
  signing = { identity: OURS, keychainProfile: PROFILE },
  changed = '',
  head = '6f99925 A commit',
  ahead = '0',
  chips = 'x86_64 arm64',
  lipo = 0,
  hostSetUp = true,
  built = { file: IMAGE, update_file: ZIP, signed: 'developer-id', notarized: true },
  zipMade = true,
  host = 0,
  packs = 0,
  publishes = 0,
  env = {},
  options = {},
  platform = 'darwin',
} = {}) {
  if (signing !== null) write(join(repo, 'desktop', SIGNING_FILE), signing)
  if (hostSetUp) write(join(repo, 'desktop', 'build', 'host', 'CMakeCache.txt'), 'CMAKE_GENERATOR:INTERNAL=Ninja\n')
  const dist = join(repo, 'desktop', 'build', 'dist')
  const there = { did: [], ran: [], handed: [], envs: [], said: [] }
  const step = (command, args) => [command === 'a-node' ? 'node' : command, ...args.map((arg) => arg.replace(`${repo}/`, ''))].join(' ')
  return {
    there,
    run: () =>
      release({
        repo,
        platform,
        env,
        options,
        node: 'a-node',
        run: (command, args, { cwd }) => {
          assert.equal(cwd, repo)
          there.ran.push(step(command, args))
          there.did.push(step(command, args))
          if (command === 'git' && args[0] === 'status') return changed === null ? { status: 128, stdout: '' } : { status: 0, stdout: changed }
          if (command === 'git' && args[0] === 'log') return head === null ? { status: 128, stdout: '' } : { status: 0, stdout: `${head}\n` }
          if (command === 'git' && args[0] === 'rev-list') return ahead === null ? { status: 128, stdout: '' } : { status: 0, stdout: `${ahead}\n` }
          if (command === 'lipo') return lipo === 0 ? { status: 0, stdout: `${chips}\n` } : { status: lipo, stdout: '' }
          throw new Error(`nothing stands in for ${command}`)
        },
        hand: (command, args, { cwd, env: added }) => {
          assert.equal(cwd, repo)
          const line = step(command, args)
          there.handed.push(line)
          there.did.push(line)
          there.envs.push(added ?? null)
          if (line === 'npm run desktop:host') return host
          if (line.startsWith('npm run desktop:package')) {
            if (packs === 0 && built !== null) {
              write(join(dist, BUILD_MANIFEST), built)
              write(join(dist, IMAGE), 'a disk image')
              if (zipMade) write(join(dist, ZIP), 'a zip')
            }
            return packs
          }
          if (line.startsWith('node desktop/publish.mjs')) return publishes
          throw new Error(`nothing stands in for ${line}`)
        },
        say: (line) => there.said.push(line),
      }),
  }
}

const HOST = 'npm run desktop:host'
const PACKAGE = 'npm run desktop:package --'
const PUBLISH = 'node desktop/publish.mjs'

describe('a release', () => {
  it('builds the host, the app for both chips and sends it, and says how copies hear of it', async () => {
    const { there, run } = mac()
    assert.equal(await run(), 0)
    assert.deepEqual(there.handed, [HOST, `${PACKAGE} --universal`, PUBLISH])
    assert.match(there.said.join('\n'), /Releasing 6f99925 A commit\./)
    assert.match(there.said.join('\n'), new RegExp(`signed with ${OURS.replace(/[()]/g, '\\$&')} and notarized under the profile ${PROFILE}`))
    assert.match(there.said.at(-2), /^That is the new version\. A copy of the app signed with this Developer ID hears of it by itself/)
    assert.match(there.said.at(-1), /"Update ready"/)
    assert.equal(there.said.some((line) => /origin\/main/.test(line)), false)
  })

  it('asks the host for its chips once it is built, and before the app is', async () => {
    const { there, run } = mac()
    await run()
    const lipo = 'lipo -archs desktop/build/host/LiveMixPluginHost_artefacts/Release/live-mix-plugin-host.app/Contents/MacOS/live-mix-plugin-host'
    assert.deepEqual(there.did.slice(there.did.indexOf(HOST)), [HOST, lipo, `${PACKAGE} --universal`, PUBLISH])
  })

  it('builds the host as its folder is set up, and says no chips to it', async () => {
    const { there, run } = mac()
    await run()
    assert.deepEqual(there.envs, [null, null, null])
  })

  it('builds a host that was never built for both chips', async () => {
    const fresh = mac({ hostSetUp: false })
    assert.equal(await fresh.run(), 0)
    assert.deepEqual(fresh.there.envs[0], { CMAKE_OSX_ARCHITECTURES: 'arm64;x86_64', MACOSX_DEPLOYMENT_TARGET: '11.0' })
    assert.match(fresh.there.said.join('\n'), /The plug-in host, for Apple and Intel chips\. The first build takes about ten minutes:/)
  })

  it('leaves the chips of a first host build to the environment where it names them, and to the Mac with --this-chip', async () => {
    const named = mac({ hostSetUp: false, env: { MACOSX_DEPLOYMENT_TARGET: '12.0' } })
    assert.equal(await named.run(), 0)
    assert.deepEqual(named.there.envs[0], { CMAKE_OSX_ARCHITECTURES: 'arm64;x86_64', MACOSX_DEPLOYMENT_TARGET: '12.0' })

    const one = mac({ hostSetUp: false, options: { thisChip: true } })
    assert.equal(await one.run(), 0)
    assert.equal(one.there.envs[0], null)
  })

  it('stops over a host built for one chip, before the app is built, and says how it is built for both', async () => {
    const { there, run } = mac({ chips: 'arm64' })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [HOST])
    assert.match(there.said.at(-3), /The plug-in host is built for arm64 only, and a release is for Apple and Intel chips/)
    assert.match(there.said.at(-2), /rm -rf desktop\/build\/host && CMAKE_OSX_ARCHITECTURES="arm64;x86_64" MACOSX_DEPLOYMENT_TARGET=11\.0 npm run desktop:host$/)
    assert.match(there.said.at(-1), /--this-chip releases for this Mac's chip alone/)
  })

  it('stops over a host whose chips cannot be read', async () => {
    const { there, run } = mac({ lipo: null })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [HOST])
    assert.match(there.said.at(-3), /lipo could not say which chips the plug-in host is built for/)
  })

  it('releases for this chip with --this-chip, asks no host, and says who is not offered it', async () => {
    const { there, run } = mac({ options: { thisChip: true }, chips: 'arm64' })
    assert.equal(await run(), 0)
    assert.deepEqual(there.handed, [HOST, PACKAGE, PUBLISH])
    assert.equal(there.ran.some((line) => line.startsWith('lipo')), false)
    assert.match(there.said.at(-2), /^That is the new version, for this Mac's chip: a copy on the other chip is not offered it\./)
  })

  it('goes on for both chips with --universal without asking the host', async () => {
    const { there, run } = mac({ options: { universal: true }, chips: 'arm64' })
    assert.equal(await run(), 0)
    assert.deepEqual(there.handed, [HOST, `${PACKAGE} --universal`, PUBLISH])
    assert.equal(there.ran.some((line) => line.startsWith('lipo')), false)
  })

  it('refuses both flags at once', async () => {
    const { there, run } = mac({ options: { universal: true, thisChip: true } })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
  })

  it('leaves the host as it stands with --skip-host', async () => {
    const { there, run } = mac({ options: { skipHost: true } })
    assert.equal(await run(), 0)
    assert.deepEqual(there.handed, [`${PACKAGE} --universal`, PUBLISH])
  })

  it('does not build a host kept in another folder, and reads it where the packaging does', async () => {
    const tail = 'LiveMixPluginHost_artefacts/Release/live-mix-plugin-host.app/Contents/MacOS/live-mix-plugin-host'
    const elsewhere = mac({ env: { AMBIENT_LIVE_PLUGIN_HOST: '/somewhere/host' } })
    assert.equal(await elsewhere.run(), 0)
    assert.deepEqual(elsewhere.there.handed, [`${PACKAGE} --universal`, PUBLISH])
    assert.equal(elsewhere.there.ran.at(-1), `lipo -archs /somewhere/host/${tail}`)

    // The packaging runs in desktop/, so that is where a folder named from somewhere is.
    const beside = mac({ env: { AMBIENT_LIVE_PLUGIN_HOST: '../a-host' } })
    assert.equal(await beside.run(), 0)
    assert.equal(beside.there.ran.at(-1), `lipo -archs a-host/${tail}`)

    // Set to nothing it is desktop/ itself to package.mjs, which then finds no host there.
    const nothing = mac({ env: { AMBIENT_LIVE_PLUGIN_HOST: '' } })
    assert.equal(await nothing.run(), 0)
    assert.deepEqual(nothing.there.handed, [`${PACKAGE} --universal`, PUBLISH])
    assert.equal(nothing.there.ran.at(-1), `lipo -archs desktop/${tail}`)
  })

  it('says what a host kept in another folder is to be built for, when it is built for one chip', async () => {
    const { there, run } = mac({ env: { AMBIENT_LIVE_PLUGIN_HOST: '/somewhere/host' }, chips: 'x86_64' })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.match(there.said.at(-1), /^Build that host for both, or release for this Mac's chip alone with -- --this-chip/)
  })

  it('passes the folder of the sign-in on to the publish step', async () => {
    const { there, run } = mac({ options: { account: '/somewhere/else' } })
    assert.equal(await run(), 0)
    assert.equal(there.handed.at(-1), `${PUBLISH} --account /somewhere/else`)
  })

  it('says when the last fetch brought commits the checkout does not have, and releases', async () => {
    const { there, run } = mac({ ahead: '3' })
    assert.equal(await run(), 0)
    assert.match(there.said.join('\n'), /origin\/main, as it was last fetched, has 3 commits this checkout does not/)
    const one = mac({ ahead: '1' })
    await one.run()
    assert.match(one.there.said.join('\n'), /has 1 commit this checkout does not/)
  })

  it('releases a folder git names no commit for', async () => {
    const { there, run } = mac({ head: null, ahead: null })
    assert.equal(await run(), 0)
    assert.match(there.said.join('\n'), /Releasing what is in this folder, which git names no commit for\./)
  })
})

describe('what stops a release before anything is built', () => {
  it('a machine that is not a Mac', async () => {
    const { there, run } = mac({ platform: 'linux' })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.deepEqual(there.ran, [])
    assert.match(there.said[0], /This machine is not a Mac\./)
  })

  it('signing that is not set up', async () => {
    const { there, run } = mac({ signing: null })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.match(there.said[0], /^Signing is not set up/)
    assert.match(there.said[1], /npm run desktop:signing/)
  })

  it('a certificate with no profile to notarize under', async () => {
    const { there, run } = mac({ signing: { identity: OURS, keychainProfile: null } })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.match(there.said[0], /would not be notarized/)
  })

  it('a certificate named in the environment with no profile, whatever the file names', async () => {
    const { there, run } = mac({ env: { AMBIENT_LIVE_SIGN_IDENTITY: `Developer ID Application: A Second (${TEAM})` } })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.match(there.said[0], new RegExp(`A Second \\(${TEAM}\\), so the build would not be notarized`))
  })

  it('a certificate of another team than the one that signed the copies already out', async () => {
    const { there, run } = mac({ signing: { identity: THEIRS, keychainProfile: PROFILE } })
    assert.equal(await run(), 1)
    assert.deepEqual(there.did, [])
    assert.match(there.said[0], new RegExp(`Another \\(ZY98XWV765\\) is of the team ZY98XWV765, and the copies of the app already out were signed by the team ${TEAM}\\.`))
    assert.match(there.said[0], /every one of them would refuse this release\.$/)
    assert.match(there.said[1], new RegExp(`the Developer ID Application certificate of the team ${TEAM}\\. Set signing up with it: .* npm run desktop:signing writes its name\\.$`))
    assert.equal(there.said.length, 2)
  })

  it('one named in the environment, whatever the file names, and it says where it is named', async () => {
    const { there, run } = mac({ env: { AMBIENT_LIVE_SIGN_IDENTITY: THEIRS, APPLE_KEYCHAIN_PROFILE: PROFILE } })
    assert.equal(await run(), 1)
    assert.deepEqual(there.did, [])
    assert.match(there.said[0], /is of the team ZY98XWV765/)
    assert.match(there.said[1], /AMBIENT_LIVE_SIGN_IDENTITY names this one: name that certificate there, or unset the variable\.$/)
  })

  it('one of another team with no profile either: the team is what it says', async () => {
    const { there, run } = mac({ signing: { identity: THEIRS, keychainProfile: null } })
    assert.equal(await run(), 1)
    assert.deepEqual(there.did, [])
    assert.match(there.said[0], /is of the team ZY98XWV765/)
  })

  it('a certificate whose name says no team', async () => {
    for (const identity of ['A Maker', `Developer ID Application: A Maker (${TEAM.toLowerCase()})`, `A Maker (${TEAM}) and more`]) {
      const { there, run } = mac({ signing: { identity, keychainProfile: PROFILE } })
      assert.equal(await run(), 1, identity)
      assert.deepEqual(there.did, [], identity)
      assert.match(there.said[0], new RegExp(`does not end with a team in brackets, so nothing says it is of the team ${TEAM}`), identity)
    }
  })

  it('and no option lets another team through', async () => {
    const { there, run } = mac({ signing: { identity: THEIRS, keychainProfile: PROFILE }, options: { asIs: true, universal: true, skipHost: true } })
    assert.equal(await run(), 1)
    assert.deepEqual(there.did, [])
  })

  it('changes that are not committed, which it names', async () => {
    const { there, run } = mac({ changed: ' M desktop/main.mjs\nM  app/frontend/pages/live/index.tsx\n' })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.match(there.said[0], /not committed: desktop\/main\.mjs, app\/frontend\/pages\/live\/index\.tsx\.$/)
    assert.match(there.said[1], /--as-is/)
  })

  it('a checkout git cannot read, which --as-is lets through', async () => {
    const { there, run } = mac({ changed: null })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.match(there.said[0], /^git could not say whether the checkout has changes/)

    const anyway = mac({ changed: null, head: null, ahead: null, options: { asIs: true } })
    assert.equal(await anyway.run(), 0)
    assert.match(anyway.there.said.join('\n'), /Releasing what is in this folder, which git names no commit for\./)
  })

  it('names the first changes and counts the rest', async () => {
    const changed = Array.from({ length: 11 }, (_, index) => ` M file-${index}.ts`).join('\n')
    const { there, run } = mac({ changed })
    assert.equal(await run(), 1)
    assert.match(there.said[0], /file-7\.ts and 3 more\.$/)
  })

  it('an engine in node_modules that is not the one the lockfile names', async () => {
    write(join(repo, 'package-lock.json'), lockfile({ [`node_modules/${ENGINE}`]: engineAt('b'.repeat(40)) }))
    write(join(repo, 'node_modules', '.package-lock.json'), lockfile({ [`node_modules/${ENGINE}`]: engineAt('a'.repeat(40)) }))
    const { there, run } = mac()
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.equal(there.said[0], `node_modules is behind package-lock.json: ${ENGINE}.`)
    assert.match(there.said[1], /npm ci brings it level/)
  })

  it("the shell's packages behind their lockfile", async () => {
    write(join(repo, 'desktop', 'package-lock.json'), lockfile({ 'node_modules/electron': { version: '44.5.1', resolved: 'https://registry.npmjs.org/electron/-/electron-44.5.1.tgz' } }))
    write(join(repo, 'desktop', 'node_modules', '.package-lock.json'), lockfile({ 'node_modules/electron': { version: '44.0.0', resolved: 'https://registry.npmjs.org/electron/-/electron-44.0.0.tgz' } }))
    const { there, run } = mac()
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [])
    assert.equal(there.said[0], 'desktop/node_modules is behind desktop/package-lock.json: electron.')
    assert.match(there.said[1], /npm run desktop:install brings it level/)
  })

  it('and --as-is releases over changes and over a node_modules that is behind, the page\'s or the shell\'s', async () => {
    write(join(repo, 'package-lock.json'), lockfile({ [`node_modules/${ENGINE}`]: engineAt('b'.repeat(40)) }))
    write(join(repo, 'node_modules', '.package-lock.json'), lockfile({ [`node_modules/${ENGINE}`]: engineAt('a'.repeat(40)) }))
    write(join(repo, 'desktop', 'package-lock.json'), lockfile({ 'node_modules/electron': { version: '44.5.1' } }))
    write(join(repo, 'desktop', 'node_modules', '.package-lock.json'), lockfile({ 'node_modules/electron': { version: '44.0.0' } }))
    const { there, run } = mac({ changed: ' M desktop/main.mjs\n', options: { asIs: true } })
    assert.equal(await run(), 0)
    assert.deepEqual(there.handed, [HOST, `${PACKAGE} --universal`, PUBLISH])
  })
})

describe('what stops a release on its way', () => {
  it('a host that did not build: no app is made', async () => {
    const { there, run } = mac({ host: 2 })
    assert.equal(await run(), 2)
    assert.deepEqual(there.handed, [HOST])
    assert.match(there.said.at(-1), /nothing was published/)
  })

  it('a build that did not come out, or was stopped: nothing is sent', async () => {
    const failed = mac({ packs: 1 })
    assert.equal(await failed.run(), 1)
    assert.deepEqual(failed.there.handed, [HOST, `${PACKAGE} --universal`])
    assert.match(failed.there.said.at(-1), /nothing was published/)

    const stopped = mac({ packs: null })
    assert.equal(await stopped.run(), 1)
    assert.deepEqual(stopped.there.handed, [HOST, `${PACKAGE} --universal`])
  })

  for (const [what, built, zipMade, said] of [
    ['ad-hoc signed', { file: IMAGE, update_file: null, signed: 'ad-hoc', notarized: false }, false, /is ad-hoc signed, not signed with a Developer ID, so it is no release and was not published/],
    ['signed and not notarized', { file: IMAGE, update_file: ZIP, signed: 'developer-id', notarized: false }, true, /is not notarized, so it is no release/],
    ['without a zip named', { file: IMAGE, update_file: null, signed: 'developer-id', notarized: true }, false, /has no zip for copies to update from/],
    ['whose zip is not there', { file: IMAGE, update_file: ZIP, signed: 'developer-id', notarized: true }, false, /names the zip Ambient-Town-mac-universal\.zip, which is not beside the disk image/],
    ['that left no build.json', null, false, /left no build\.json to say what it is/],
  ]) {
    it(`a build ${what}: it is not sent`, async () => {
      const { there, run } = mac({ built, zipMade })
      assert.equal(await run(), 1)
      assert.deepEqual(there.handed, [HOST, `${PACKAGE} --universal`])
      assert.match(there.said.at(-1), said)
    })
  }

  it('a publish step that did not get it there: it says how to send it again', async () => {
    const { there, run } = mac({ publishes: 1 })
    assert.equal(await run(), 1)
    assert.deepEqual(there.handed, [HOST, `${PACKAGE} --universal`, PUBLISH])
    assert.match(there.said.at(-1), /npm run desktop:publish sends it without building again/)
    assert.equal(there.said.some((line) => /^That is the new version/.test(line)), false)
  })

  it('a publish step that was stopped ends as it did', async () => {
    const { run } = mac({ publishes: 130 })
    assert.equal(await run(), 130)
  })
})

describe('the team a release is signed by', () => {
  it('is the one that signed the copies already out', () => {
    // Written out here so that changing it takes two edits: every copy in use refuses a build of another team.
    assert.equal(TEAM, 'M4Z6U3B759')
  })

  it('goes on with any certificate of that team, from the file or from the environment', async () => {
    const renamed = mac({ signing: { identity: `Developer ID Application: A Maker Renamed (${TEAM})`, keychainProfile: PROFILE } })
    assert.equal(await renamed.run(), 0)
    assert.deepEqual(renamed.there.handed, [HOST, `${PACKAGE} --universal`, PUBLISH])

    // The packager takes the name without its kind in front too (package.mjs).
    const short = mac({ signing: { identity: THEIRS, keychainProfile: PROFILE }, env: { AMBIENT_LIVE_SIGN_IDENTITY: `A Maker (${TEAM})`, APPLE_KEYCHAIN_PROFILE: PROFILE } })
    assert.equal(await short.run(), 0)
    assert.deepEqual(short.there.handed, [HOST, `${PACKAGE} --universal`, PUBLISH])
    assert.equal(short.there.said.some((line) => /ZY98XWV765/.test(line)), false)
  })
})

describe('behindLockfile', () => {
  const engine = `node_modules/${ENGINE}`
  it('is empty when what is installed is what the lockfile names', () => {
    const lock = lockfile({ [engine]: engineAt('a'.repeat(40)), 'node_modules/react': { version: '19.0.0', resolved: 'https://registry.npmjs.org/react/-/react-19.0.0.tgz' } })
    assert.deepEqual(behindLockfile(lock, lock), [])
  })

  it('names what differs by version or by where it came from, the engine first', () => {
    const lock = lockfile({
      [engine]: engineAt('b'.repeat(40)),
      'node_modules/react': { version: '19.1.0', resolved: 'https://registry.npmjs.org/react/-/react-19.1.0.tgz' },
      'node_modules/a/node_modules/nested': { version: '2.0.0' },
      'node_modules/same': { version: '1.0.0' },
    })
    const installed = lockfile({
      [engine]: engineAt('a'.repeat(40)),
      'node_modules/react': { version: '19.0.0', resolved: 'https://registry.npmjs.org/react/-/react-19.0.0.tgz' },
      'node_modules/a/node_modules/nested': { version: '1.0.0' },
      'node_modules/same': { version: '1.0.0' },
    })
    assert.deepEqual(behindLockfile(lock, installed), [ENGINE, 'nested', 'react'])
  })

  it("does not count a package that is for another system, or one the lockfile does not name, or a checksum's difference", () => {
    const lock = lockfile({
      'node_modules/@esbuild/darwin-arm64': { version: '0.28.2', optional: true },
      'node_modules/react': { version: '19.0.0', integrity: 'sha512-one' },
    })
    const installed = lockfile({ 'node_modules/react': { version: '19.0.0', integrity: 'sha512-another' }, 'node_modules/extra': { version: '1.0.0' } })
    assert.deepEqual(behindLockfile(lock, installed), [])
  })

  it('is null when either cannot be read', () => {
    assert.equal(behindLockfile(null, lockfile({})), null)
    assert.equal(behindLockfile(lockfile({}), null), null)
    assert.equal(behindLockfile({}, {}), null)
  })
})

describe('chipsOf', () => {
  it('reads what lipo prints', () => {
    assert.deepEqual(chipsOf('x86_64 arm64\n'), ['x86_64', 'arm64'])
    assert.deepEqual(chipsOf('arm64\n'), ['arm64'])
    assert.deepEqual(chipsOf(''), [])
    assert.deepEqual(chipsOf(undefined), [])
  })
})

describe('notARelease', () => {
  it('is null for a build signed with a Developer ID, notarized, with its zip there', () => {
    write(join(repo, ZIP), 'a zip')
    assert.equal(notARelease({ signed: 'developer-id', notarized: true, update_file: ZIP }, repo), null)
  })

  it('looks for the zip beside the build, whatever folder its name is given with', () => {
    write(join(repo, ZIP), 'a zip')
    assert.equal(notARelease({ signed: 'developer-id', notarized: true, update_file: `../elsewhere/${ZIP}` }, repo), null)
  })

  it('says a build with no signature is not signed', () => {
    assert.match(notARelease({ signed: 'none', notarized: false, update_file: null }, repo), /^is not signed with a Developer ID$/)
  })
})

describe('the program', () => {
  const start = (...args) =>
    new Promise((ended) => {
      execFile(process.execPath, [PROGRAM, ...args], (error, stdout, stderr) => ended({ status: error?.code ?? 0, stdout, stderr }))
    })

  it('says how it is used', async () => {
    const { status, stdout } = await start('--help')
    assert.equal(status, 0)
    assert.match(stdout, /^Usage: npm run desktop:release -- \[options\]/)
    for (const option of ['--universal', '--this-chip', '--skip-host', '--as-is', '--account <dir>']) assert.ok(stdout.includes(option), option)
  })

  it('refuses an option it does not have', async () => {
    const { status, stderr } = await start('--publish-anyway')
    assert.equal(status, 1)
    assert.match(stderr, /Usage: npm run desktop:release/)
  })

  it('does nothing on a machine that is not a Mac', { skip: process.platform === 'darwin' }, async () => {
    const { status, stdout } = await start()
    assert.equal(status, 1)
    assert.match(stdout, /This machine is not a Mac\./)
  })
})
