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
// and prints what it made on its last lines.
//
// The app is not signed with an Apple Developer ID: on a Mac it gets an ad-hoc
// signature, which a Mac asks its owner to allow once. desktop/README.md says
// how.

import { execFileSync } from 'node:child_process'
import { cpSync, existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'

import { build as bundle } from 'esbuild'
import { Arch, Platform, build } from 'electron-builder'

import { pluginHostBinaryPath } from '@kieranklaassen/live-mix/native/shell'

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
      // Ad-hoc: no Apple Developer ID is involved. Without the hardened
      // runtime, because under it the host could only load plug-ins signed by
      // the same team, which an ad-hoc signature has none of.
      identity: '-',
      hardenedRuntime: false,
      gatekeeperAssess: false,
      extendInfo: {
        NSMicrophoneUsageDescription:
          `${PRODUCT} records what you play or sing into the live input.`,
      },
    },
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

// A Mac app that came out unsigned is no app to hand on: say so here, not on the machine it is opened on.
if (process.platform === 'darwin' && existsSync(app)) {
  execFileSync('codesign', ['--verify', '--deep', '--strict', app], { stdio: 'inherit' })
}

for (const file of made) console.log(file)
if (existsSync(app)) console.log(app)
