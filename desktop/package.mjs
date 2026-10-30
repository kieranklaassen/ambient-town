#!/usr/bin/env node
// Packages the desktop app: one thing to download and open, with the page and
// the plug-in host inside it.
//
//   npm run desktop:package             for this machine
//   node package.mjs --universal        a Mac app for Apple and Intel chips
//                                       (the host must have been built for both)
//   node package.mjs --adhoc            ad-hoc signed whatever is set up: a
//                                       quick build for the Mac it is made on
//   node package.mjs --dir              just the app in a folder
//
// Needs what `npm run desktop` needs, already built: the page in
// standalone/dist and the plug-in host in desktop/build/host (or the build
// directory `AMBIENT_LIVE_PLUGIN_HOST` names). Writes to desktop/build/dist
// and prints what it made on its last lines, the last of them `build.json`,
// which says what the build is (publish.mjs reads it).
//
// The app carries a stamp of its own, a `build.json` beside `main.mjs` inside
// it: the version, the commit, the chips, how it is signed, the number
// stations pair on, and when it was built, the same instant as in the
// `build.json` beside the build. A running copy tells the site that instant
// when it asks whether there is a newer one (updater.mjs).
//
// With nothing set up, a Mac app gets an ad-hoc signature, which a Mac asks
// its owner to allow once, and comes as a disk image. Signed with a Developer
// ID it comes as a disk image and as a zip of the app, which is what a
// running copy fetches to update itself; only a copy signed with a Developer
// ID can put a newer one in, so an ad-hoc build has no zip. Where signing
// comes from, on a Mac:
//
//   desktop/signing.json         what `npm run desktop:signing` wrote once:
//                                the name of the "Developer ID Application: …"
//                                certificate in the keychain, and the name of
//                                the profile `xcrun notarytool
//                                store-credentials` kept. The app is signed
//                                with the first, under the hardened runtime,
//                                and notarized with the second, and the
//                                notary's ticket is stapled to it
//   AMBIENT_LIVE_SIGN_IDENTITY   another certificate than the file's. Then the
//                                profile is the variable below or none
//   APPLE_KEYCHAIN_PROFILE       another profile than the file's
//
// docs/desktop-download.md has the steps. Signing with a Developer ID,
// notarizing, and the zip that goes with them were written from the
// packager's sources on a machine that is not a Mac, and have run on one
// since 2026-10-13.

import { execFileSync, spawnSync } from 'node:child_process'
import { cpSync, existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

import { build as bundle } from 'esbuild'
import { Arch, Platform, build } from 'electron-builder'

import { pluginHostBinaryPath } from '@kieranklaassen/live-mix/native/shell'

import { ELECTRON_FUSES, buildVersion, gitCommit, gitCommitCount, packagedFiles, stationCompat, writeBuildManifest, writeBuildStamp } from './publish.mjs'
import { SESSION_EXTENSION, SESSION_KIND } from './session-files.mjs'
import { SIGNING_FILE, readSigningFile, signingFor } from './signing.mjs'

const desktop = dirname(fileURLToPath(import.meta.url))
const repo = resolve(desktop, '..')

// One instant for the whole run: the stamp inside the app and `build.json`
// beside it say the same, and it is what a copy is newer or older by.
const builtAt = new Date()

const { values } = parseArgs({
  options: {
    universal: { type: 'boolean', default: false },
    // Just the app in a folder, without the disk image around it.
    dir: { type: 'boolean', default: false },
    // Ad-hoc signed, whatever signing.json and the environment say: notarizing takes minutes.
    adhoc: { type: 'boolean', default: false },
  },
})

const site = join(repo, 'standalone', 'dist')
const hostBuild = resolve(process.env.AMBIENT_LIVE_PLUGIN_HOST ?? join(desktop, 'build', 'host'))
const hostArtefacts = join(hostBuild, 'LiveMixPluginHost_artefacts', 'Release')

const missing = [
  [join(site, 'index.html'), 'npm run standalone'],
  [pluginHostBinaryPath(hostBuild), 'npm run desktop:host'],
].filter(([path]) => !existsSync(path))
if (missing.length > 0) {
  for (const [path, command] of missing) console.error(`Missing ${path}: run "${command}" first.`)
  process.exit(1)
}

/**
 * What a person sees: the app, its disk image, its menu. The identifiers below
 * (`ambient-live`, `com.kkfonie.ambientlive`) are from before the app had this
 * name and stay as they are, so a Mac still takes it for the same app.
 */
const PRODUCT = 'Ambient Town'

const read = (path) => JSON.parse(readFileSync(path, 'utf8'))
// The version the app carries counts up with every build: see buildVersion.
const version = buildVersion(read(join(desktop, 'package.json')).version, gitCommitCount(repo))
const electronVersion = read(join(desktop, 'node_modules', 'electron', 'package.json')).version

// What goes into the app: the shell as one file (it imports live-mix's shell
// helper from the repository's node_modules, which the app does not carry),
// the preload script, and a package.json that names the app.
const stage = join(desktop, 'build', 'app')
const out = join(desktop, 'build', 'dist')
rmSync(stage, { recursive: true, force: true })
rmSync(out, { recursive: true, force: true })
mkdirSync(stage, { recursive: true })
await bundle({
  entryPoints: [join(desktop, 'main.mjs')],
  outfile: join(stage, 'main.mjs'),
  bundle: true,
  platform: 'node',
  format: 'esm',
  target: 'node22',
  external: ['electron'],
  logLevel: 'warning',
})
cpSync(join(desktop, 'preload.cjs'), join(stage, 'preload.cjs'))

// What an outside agent runs to reach the app (`node …/stdio.mjs`), as one
// file beside the app's archive.
const agentStage = join(desktop, 'build', 'bridge')
rmSync(agentStage, { recursive: true, force: true })
await bundle({
  entryPoints: [join(repo, 'bridge', 'stdio.mjs')],
  outfile: join(agentStage, 'stdio.mjs'),
  bundle: true,
  platform: 'node',
  format: 'esm',
  target: 'node22',
  logLevel: 'warning',
})
writeFileSync(
  join(stage, 'package.json'),
  `${JSON.stringify(
    {
      name: 'ambient-live',
      productName: PRODUCT,
      version,
      description: 'An ambient instrument and workstation, with VST3 and Audio Unit plug-ins.',
      author: 'KKFonie',
      private: true,
      type: 'module',
      main: 'main.mjs',
    },
    null,
    2,
  )}\n`,
)

const HOST_PRODUCT = 'live-mix-plugin-host'
/** The host as its build leaves it, so the shell finds it the way it does in a checkout. */
const hostFiles = {
  darwin: [`${HOST_PRODUCT}.app/**`],
  win32: [`${HOST_PRODUCT}.exe`],
}[process.platform] ?? [HOST_PRODUCT]

const arch = values.universal ? Arch.universal : Arch[process.arch]
if (arch === undefined) throw new Error(`No Electron for ${process.arch}`)
if (values.universal && process.platform !== 'darwin') {
  throw new Error('--universal is for a Mac')
}

// electron-builder leaves an app unsigned when it is built for a pull request,
// to keep a certificate away from code nobody has reviewed. The ad-hoc
// signature below involves no certificate, and without one the app does not
// start on an Apple chip at all.
process.env.CSC_FOR_PULL_REQUEST ??= 'true'

// How a Mac app is signed: ad-hoc unless a Developer ID certificate is named,
// and notarized only when it is signed with one and a keychain profile is
// named too. Both are names: `npm run desktop:signing` writes them to
// signing.json once, and the two variables say otherwise for one run
// (signingFor has the order). The profile is made with `xcrun notarytool
// store-credentials`, so no password is in the environment or in a file here.
const chosen = values.adhoc
  ? { identity: null, keychainProfile: null }
  : signingFor({ env: process.env, file: readSigningFile(join(desktop, SIGNING_FILE)) })
const signIdentity = chosen.identity ?? ''
const developerId = process.platform === 'darwin' && signIdentity !== ''
const notarizing = developerId && chosen.keychainProfile !== null
// Signing with a certificate and waiting for the notary take minutes and the
// network: said before it starts, since no variable has to be set for it now.
if (developerId) {
  const notary = notarizing ? ` and notarizing with the keychain profile ${chosen.keychainProfile}` : ', not notarizing: no keychain profile is named'
  console.log(`Signing with ${signIdentity}${notary}. --adhoc builds without either.`)
}

// A build signed with a Developer ID is made twice over: the disk image a
// person downloads, and a zip of the app, which is what a running copy
// fetches to put a newer one in (Electron's updater on a Mac takes a zip, not
// a disk image). Both are made from the app as it stands once it is signed,
// notarized and stapled: electron-builder (26.15) does all of that inside its
// packing step and only then starts on the two. The zip is the app folder
// itself (`Ambient Town.app` at its top), put in with the system's
// `zip -r -y`, so its links stay links. An ad-hoc build cannot update itself
// and gets no zip, which would only cost time.
const targets = {
  darwin: () => Platform.MAC.createTarget(values.dir ? 'dir' : developerId ? ['dmg', 'zip'] : 'dmg', arch),
  win32: () => Platform.WINDOWS.createTarget(values.dir ? 'dir' : 'zip', arch),
}[process.platform] ?? (() => Platform.LINUX.createTarget(values.dir ? 'dir' : 'tar.gz', arch))

// electron-builder (26.15) notarizes right after it signs, with
// @electron/notarize: it sends the app to Apple with `notarytool`, waits, and
// staples the ticket to the app, all before the disk image is made. It does so
// when `notarize` is not false and the environment holds credentials, which it
// looks for in this order: APPLE_ID with APPLE_APP_SPECIFIC_PASSWORD and
// APPLE_TEAM_ID, then APPLE_API_KEY with APPLE_API_KEY_ID and
// APPLE_API_ISSUER, then APPLE_KEYCHAIN_PROFILE (with APPLE_KEYCHAIN when the
// profile is in another keychain than the login one). It takes the first it
// finds any part of, and half of one stops the build. The profile is the one
// way this script notarizes, so the others are kept out of its sight, and the
// profile is put where it looks, for when signing.json is what names it.
if (notarizing) {
  process.env.APPLE_KEYCHAIN_PROFILE = chosen.keychainProfile
  for (const other of ['APPLE_ID', 'APPLE_APP_SPECIFIC_PASSWORD', 'APPLE_API_KEY', 'APPLE_API_KEY_ID', 'APPLE_API_ISSUER']) {
    delete process.env[other]
  }
}

/**
 * What the hardened runtime is asked to allow. The file itself carries no
 * comments: the system reads a signature's entitlements with a parser that
 * takes less than XML allows.
 *
 * - `cs.allow-jit`: Electron's JavaScript engine writes code as it runs.
 * - `cs.disable-library-validation`: the host loads plug-ins signed by other
 *   makers. Under the hardened runtime it could otherwise load only code
 *   signed by Apple or by this certificate's team.
 * - `cs.allow-unsigned-executable-memory`: a plug-in that brings an engine of
 *   its own (a scripting language, an older copy protection) makes memory
 *   executable in a way the first entitlement does not cover.
 * - `device.audio-input`: the microphone, for the live input. Without it the
 *   system refuses a hardened app the microphone without asking anyone.
 */
const entitlements = join(desktop, 'entitlements.mac.plist')

// The host is an app inside the app, under Contents/Resources. What signs is
// @electron/osx-sign (1.3.3): it walks everything under Contents, Resources
// included, and signs each binary file and each `.app` and `.framework` it
// finds, deepest first, with the one identity, and the app itself last. So the
// host's program and then `live-mix-plugin-host.app` are signed in that pass,
// with the hardened runtime, and no step of ours is needed. electron-builder
// gives `entitlements` to the outer app alone and `entitlementsInherit` to
// everything else; both are the one file here, because the host needs the
// entitlements in its own signature: it runs as a process of its own, and a
// process has the entitlements of the program it is, not of the app it lies
// in. The check after the build looks that the host has them.
//
// electron-builder finds the certificate by the name that follows its kind
// and stops when the kind ("Developer ID Application:") is given too, so the
// kind is taken off the name `security find-identity` prints. A name no
// certificate matches would leave the app unsigned with a warning;
// `forceCodeSigning` makes it stop the build.
const signing = developerId
  ? {
      identity: signIdentity.replace(/^Developer ID Application:\s*/, ''),
      hardenedRuntime: true,
      entitlements,
      entitlementsInherit: entitlements,
      forceCodeSigning: true,
      notarize: notarizing,
    }
  : {
      // Ad-hoc: no Apple Developer ID is involved. Without the hardened
      // runtime, because under it the host could only load plug-ins signed by
      // the same team, which an ad-hoc signature has none of.
      identity: '-',
      hardenedRuntime: false,
      // Whatever the environment holds: Apple's notary takes no ad-hoc signature.
      notarize: false,
    }

// The stamp the app carries, written into the folder that is packed. It says
// how the build is being signed before it is: the check after the build
// throws the build away when the signature did not come out that way.
const facts = {
  version,
  commit: gitCommit(repo),
  arch: values.universal ? 'universal' : process.arch,
  platform: process.platform,
  compat: stationCompat(),
  builtAt,
}
writeBuildStamp(stage, { ...facts, signed: developerId ? 'developer-id' : process.platform === 'darwin' ? 'ad-hoc' : 'none' })

const made = await build({
  targets: targets(),
  projectDir: desktop,
  publish: 'never',
  config: {
    appId: 'com.kkfonie.ambientlive',
    productName: PRODUCT,
    electronVersion,
    buildVersion: process.env.GITHUB_RUN_NUMBER,
    directories: { app: stage, output: out },
    files: ['**/*'],
    // Nothing native to build: the shell is plain JavaScript.
    npmRebuild: false,
    publish: null,
    // Two switches in Electron's binary are turned off (ELECTRON_FUSES in
    // publish.mjs says which and why). electron-builder (26.15) sets them
    // right before it signs, and for both chips once the two apps are put
    // together into one, so the signature is of the binary as it then is.
    // This was written from the packager's sources and tried on Linux, in
    // a folder build of this app: no Mac build has been made with it yet.
    electronFuses: ELECTRON_FUSES,
    extraResources: [
      { from: site, to: 'site' },
      { from: agentStage, to: 'bridge' },
      {
        from: hostArtefacts,
        to: join('host', 'LiveMixPluginHost_artefacts', 'Release'),
        filter: hostFiles,
      },
    ],
    // The disk image and the zip are named alike and told apart by their
    // endings: `Ambient-Town-mac-universal.dmg` and `….zip`.
    artifactName: `${PRODUCT.replaceAll(' ', '-')}-\${os}-\${arch}.\${ext}`,
    // A session file (`.ambient`, session-files.mjs) opens with the app: a
    // double click on one, or a drop on the app's icon.
    fileAssociations: [{ ext: SESSION_EXTENSION, name: SESSION_KIND, role: 'Editor' }],
    mac: {
      category: 'public.app-category.music',
      // Drawn on Apple's grid, a tile with room around it: the page's own icon
      // fills its square and would stand larger than its neighbours in the Dock.
      icon: join(desktop, 'icon.png'),
      minimumSystemVersion: '11.0',
      ...signing,
      gatekeeperAssess: false,
      extendInfo: {
        NSMicrophoneUsageDescription:
          `${PRODUCT} records what you play or sing into the live input.`,
      },
    },
    // The disk image itself is not signed, notarized or stapled:
    // electron-builder does none of that for one unless told to sign it, and
    // has no notarizing for it at all. The app inside carries the signature
    // and the ticket, and the app is what a Mac checks when it is first opened
    // after being dragged out.
    dmg: { title: PRODUCT, writeUpdateInfo: false },
    linux: {
      executableName: 'ambient-live',
      category: 'AudioVideo',
      icon: join(repo, 'public', 'icon.png'),
    },
    win: { icon: join(repo, 'public', 'icon.png') },
  },
})

const folder = {
  darwin: `mac${values.universal ? '-universal' : process.arch === 'x64' ? '' : `-${process.arch}`}`,
  win32: `win${process.arch === 'x64' ? '' : `-${process.arch}`}-unpacked`,
}[process.platform] ?? `linux${process.arch === 'x64' ? '' : `-${process.arch}`}-unpacked`
const app = {
  darwin: join(out, folder, `${PRODUCT}.app`),
  win32: join(out, folder, `${PRODUCT}.exe`),
}[process.platform] ?? join(out, folder, 'ambient-live')

/**
 * Looks at the Mac app that came out and throws when it is not what was asked
 * for. Answers how it is signed and whether it carries the notary's ticket.
 */
function checkMacApp() {
  // A Mac app that came out unsigned is no app to hand on: say so here, not on the machine it is opened on.
  execFileSync('codesign', ['--verify', '--deep', '--strict', app], { stdio: 'inherit' })

  // codesign says what it finds on its error stream.
  const said = (...args) => {
    const { stdout, stderr } = spawnSync('codesign', args, { encoding: 'utf8' })
    return `${stdout ?? ''}${stderr ?? ''}`
  }
  // What it was signed with, as the signature says it: a name can match a
  // certificate of another kind, which signs as well and which the notary
  // and a Mac that downloads the app both refuse.
  const signed = /^Authority=Developer ID Application:/m.test(said('--display', '--verbose=2', app)) ? 'developer-id' : 'ad-hoc'
  if (!developerId) return { signed, notarized: false }
  if (signed !== 'developer-id') {
    throw new Error(`The app is not signed with a Developer ID certificate. "${signIdentity}" matched another kind: see security find-identity -v -p codesigning.`)
  }

  const host = join(app, 'Contents', 'Resources', 'host', 'LiveMixPluginHost_artefacts', 'Release', `${HOST_PRODUCT}.app`)
  if (!said('--display', '--entitlements', '-', host).includes('com.apple.security.cs.disable-library-validation')) {
    throw new Error(`The plug-in host inside the app was signed without its entitlements, so it could load no plug-in from another maker: ${host}`)
  }

  if (!notarizing) return { signed, notarized: false }
  // The ticket is on the app, so a Mac that is off the network can check it too.
  execFileSync('xcrun', ['stapler', 'validate', app], { stdio: 'inherit' })
  return { signed, notarized: true }
}

// What came out, each named by its own ending: the packager lists the zip,
// the disk image and whatever it wrote beside them in no order to rely on.
// With `publish: null` it has nowhere to publish to and writes no
// `latest-mac.yml`, but beside a zip on a Mac it always writes a
// `.zip.blockmap`, for an updater of its own that this app does not use. That
// is no part of the build and goes.
const { file, updateFile, unwanted } = packagedFiles(made, { developerId })
for (const stray of unwanted) rmSync(stray, { force: true })
const handedOn = made.filter((path) => !unwanted.includes(path))

let signature = { signed: 'none', notarized: false }
if (process.platform === 'darwin' && existsSync(app)) {
  try {
    signature = checkMacApp()
    // A build signed with a Developer ID without its zip would be published
    // as one the copies in use can never fetch.
    if (developerId && !values.dir && (updateFile === null || !existsSync(updateFile))) {
      throw new Error('The app is signed with a Developer ID and the zip it updates itself from did not come out of the build.')
    }
  } catch (error) {
    // An archive of an app that failed its check is not one to hand on, and
    // publish.mjs would take a disk image left here for a build to publish.
    for (const path of handedOn) rmSync(path, { force: true })
    throw error
  }
}

// What the build is, for publish.mjs and for anyone who finds the file later.
const manifest = writeBuildManifest(out, { ...facts, file, updateFile, ...signature })

for (const path of handedOn) console.log(path)
if (existsSync(app)) console.log(app)
console.log(manifest)
