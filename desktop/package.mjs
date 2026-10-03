#!/usr/bin/env node
// Packages the desktop app: one thing to download and open, with the page and
// the plug-in host inside it.
//
//   npm run desktop:package             for this machine
//   node package.mjs --universal        a Mac app for Apple and Intel chips
//                                       (the host must have been built for both)
//
// Needs what `npm run desktop` needs, already built: the page in
// standalone/dist and the plug-in host in desktop/build/host (or the build
// directory `AMBIENT_LIVE_PLUGIN_HOST` names). Writes to desktop/build/dist
// and prints what it made on its last lines, the last of them `build.json`,
// which says what the build is (publish.mjs reads it).
//
// With nothing else set, a Mac app gets an ad-hoc signature, which a Mac asks
// its owner to allow once. Two variables change that, on a Mac:
//
//   AMBIENT_LIVE_SIGN_IDENTITY   the name of a "Developer ID Application: …"
//                                certificate in the keychain: the app is
//                                signed with it, under the hardened runtime
//   APPLE_KEYCHAIN_PROFILE       with the identity: a profile that `xcrun
//                                notarytool store-credentials` kept, and the
//                                app is notarized and its ticket stapled to it
//
// docs/desktop-download.md has the steps. The ad-hoc build is the one that has
// been run; signing with a Developer ID and notarizing never have been.

import { execFileSync, spawnSync } from 'node:child_process'
import { cpSync, existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

import { build as bundle } from 'esbuild'
import { Arch, Platform, build } from 'electron-builder'

import { pluginHostBinaryPath } from '@kieranklaassen/live-mix/native/shell'

import { gitCommit, writeBuildManifest } from './publish.mjs'
import { SESSION_EXTENSION, SESSION_KIND } from './session-files.mjs'

const desktop = dirname(fileURLToPath(import.meta.url))
const repo = resolve(desktop, '..')

const { values } = parseArgs({
  options: {
    universal: { type: 'boolean', default: false },
    // Just the app in a folder, without the disk image around it.
    dir: { type: 'boolean', default: false },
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
const { version } = read(join(desktop, 'package.json'))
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

const targets = {
  darwin: () => Platform.MAC.createTarget(values.dir ? 'dir' : 'dmg', arch),
  win32: () => Platform.WINDOWS.createTarget(values.dir ? 'dir' : 'zip', arch),
}[process.platform] ?? (() => Platform.LINUX.createTarget(values.dir ? 'dir' : 'tar.gz', arch))

// electron-builder leaves an app unsigned when it is built for a pull request,
// to keep a certificate away from code nobody has reviewed. The ad-hoc
// signature below involves no certificate, and without one the app does not
// start on an Apple chip at all.
process.env.CSC_FOR_PULL_REQUEST ??= 'true'

// How a Mac app is signed: ad-hoc unless a Developer ID certificate is named,
// and notarized only when it is signed with one and a keychain profile is
// named too. The profile is made once with `xcrun notarytool
// store-credentials`, so no password is in the environment or in a file here.
const signIdentity = (process.env.AMBIENT_LIVE_SIGN_IDENTITY ?? '').trim()
const developerId = process.platform === 'darwin' && signIdentity !== ''
const notarizing = developerId && (process.env.APPLE_KEYCHAIN_PROFILE ?? '').trim() !== ''

// electron-builder (26.15) notarizes right after it signs, with
// @electron/notarize: it sends the app to Apple with `notarytool`, waits, and
// staples the ticket to the app, all before the disk image is made. It does so
// when `notarize` is not false and the environment holds credentials, which it
// looks for in this order: APPLE_ID with APPLE_APP_SPECIFIC_PASSWORD and
// APPLE_TEAM_ID, then APPLE_API_KEY with APPLE_API_KEY_ID and
// APPLE_API_ISSUER, then APPLE_KEYCHAIN_PROFILE (with APPLE_KEYCHAIN when the
// profile is in another keychain than the login one). It takes the first it
// finds any part of, and half of one stops the build. The profile is the one
// way this script notarizes, so the others are kept out of its sight.
if (notarizing) {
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
    extraResources: [
      { from: site, to: 'site' },
      { from: agentStage, to: 'bridge' },
      {
        from: hostArtefacts,
        to: join('host', 'LiveMixPluginHost_artefacts', 'Release'),
        filter: hostFiles,
      },
    ],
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

let signature = { signed: 'none', notarized: false }
if (process.platform === 'darwin' && existsSync(app)) {
  try {
    signature = checkMacApp()
  } catch (error) {
    // An archive of an app that failed its check is not one to hand on, and
    // publish.mjs would take a disk image left here for a build to publish.
    for (const file of made) rmSync(file, { force: true })
    throw error
  }
}

// What the build is, for publish.mjs and for anyone who finds the file later.
const manifest = writeBuildManifest(out, {
  file: made.find((file) => /\.(dmg|zip|tar\.gz)$/.test(file)) ?? null,
  version,
  commit: gitCommit(repo),
  arch: values.universal ? 'universal' : process.arch,
  ...signature,
})

for (const file of made) console.log(file)
if (existsSync(app)) console.log(app)
console.log(manifest)
