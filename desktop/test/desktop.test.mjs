// The desktop app, end to end: the real Electron shell, the real plug-in host
// and the two small VST3 plug-ins live-mix builds for its own tests.
//
//   AMBIENT_LIVE_PLUGIN_HOST   the host's build directory, built with its test
//                              plug-ins (node .../native/host/build.mjs --test-plugins);
//                              default desktop/build/host
//   AMBIENT_LIVE_APP           a packaged app to drive instead of this checkout
//                              (`npm run desktop:package`): its executable, or
//                              the .app on a Mac. The test plug-ins still come
//                              from the host's build directory.
//
// Needs a display (xvfb-run on a machine without one) and the standalone
// build in standalone/dist. Skipped when the host or its test plug-ins have
// not been built, unless AMBIENT_LIVE_REQUIRE_DESKTOP is set. The outside
// agent's test and the agent window's at the end need the standalone build
// only, and so do the tests of a session in a file and in the account, and of
// a piece someone else shares. The test of the line to the account's stations
// needs neither: it gives the shell a page of its own. No key or password in
// this file is real, and the model and the account's server they ask are
// stand-ins on this machine.

import assert from 'node:assert/strict'
import { spawn } from 'node:child_process'
import { createHash } from 'node:crypto'
import {
  chmodSync,
  copyFileSync,
  cpSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  rmSync,
  statSync,
  utimesSync,
  writeFileSync,
} from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { basename, delimiter, dirname, join, resolve } from 'node:path'
import { after, before, describe, it } from 'node:test'
import { fileURLToPath } from 'node:url'

import { build as bundle } from 'esbuild'
import { _electron as electron } from 'playwright-core'

import {
  pluginHostBinaryPath,
  pluginHostTestPluginsDir,
  pluginHostTroublePluginDir,
} from '@kieranklaassen/live-mix/native/shell'

import { standInXattr } from './tags-stand-in.mjs'

const desktop = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const hostBuild = resolve(process.env.AMBIENT_LIVE_PLUGIN_HOST ?? join(desktop, 'build', 'host'))
const testPlugins = pluginHostTestPluginsDir(hostBuild)
// The test plug-in that goes wrong when the host's surroundings tell it to.
const troublePlugin = pluginHostTroublePluginDir(hostBuild)
const site = join(desktop, '..', 'standalone', 'dist', 'index.html')

/** The packaged app's executable, when the test is pointed at one. */
function packagedExecutable() {
  const named = process.env.AMBIENT_LIVE_APP
  if (!named) return null
  const path = resolve(named)
  return path.endsWith('.app') ? join(path, 'Contents', 'MacOS', basename(path, '.app')) : path
}
const packaged = packagedExecutable()

// A packaged app has the page and the host inside it.
const missing = (
  packaged ? [packaged, testPlugins] : [pluginHostBinaryPath(hostBuild), testPlugins, site]
).filter((path) => !existsSync(path))
if (missing.length > 0 && process.env.AMBIENT_LIVE_REQUIRE_DESKTOP) {
  throw new Error(`The desktop test needs: ${missing.join(', ')}`)
}
const skip = missing.length > 0 ? `not built: ${missing.join(', ')}` : false

/** Every .vst3 bundle under `dir`. */
function bundles(dir) {
  const found = []
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue
    const path = join(dir, entry.name)
    if (entry.name.endsWith('.vst3')) found.push(path)
    else found.push(...bundles(path))
  }
  return found
}

/** Where a person's VST3 plug-ins are, in a home folder. */
function pluginFolder(home) {
  return process.platform === 'darwin'
    ? join(home, 'Library', 'Audio', 'Plug-Ins', 'VST3')
    : join(home, '.vst3')
}

/**
 * A home folder of its own for each launch: the app's storage starts empty,
 * and the test plug-ins sit where a person's VST3 plug-ins do, so the host
 * finds them with the scan the app runs by itself.
 */
function makeHome() {
  const home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
  const folder = pluginFolder(home)
  mkdirSync(folder, { recursive: true })
  for (const bundle of bundles(testPlugins)) {
    cpSync(bundle, join(folder, bundle.split(/[\\/]/).pop()), { recursive: true })
  }
  // A bundle by its name with nothing in it: the scan can load no plug-in from it.
  mkdirSync(join(folder, 'Broken.vst3'))
  return home
}

async function launch(home, env = {}, args = []) {
  // Chromium's own sandbox needs privileges a container or a CI runner lacks.
  const flags = process.platform === 'linux' ? ['--no-sandbox'] : []
  const surroundings = {
    ...process.env,
    HOME: home,
    // What a Mac's own frameworks take for the home folder: the app's storage
    // and the plug-in folder the host scans.
    CFFIXED_USER_HOME: home,
    XDG_CONFIG_HOME: join(home, '.config'),
    AMBIENT_LIVE_PLUGIN_HOST: hostBuild,
    // Only the test's own plug-ins: a scan of everything the machine has
    // (its Audio Units, the system's VST3 folder) takes minutes on a Mac in use.
    AMBIENT_LIVE_PLUGIN_FOLDERS: pluginFolder(home),
    // Any free port: a bridge already running on this machine is left alone.
    AMBIENT_LIVE_BRIDGE_PORT: '0',
    // The plain piece every time: a start drawn for it would put other
    // effects on the master, and a different one on each launch.
    AMBIENT_LIVE_START: 'plain',
    // No account to ask: a test that signs in names a server of its own.
    AMBIENT_LIVE_SERVER: '',
    ...env,
  }
  // An Electron-based editor can export this to its terminal. The test needs
  // the application window even when its parent is using Electron as Node.
  delete surroundings.ELECTRON_RUN_AS_NODE
  if (packaged) {
    // The packaged app runs the page and the host it carries, not this checkout's.
    delete surroundings.AMBIENT_LIVE_PLUGIN_HOST
    delete surroundings.AMBIENT_LIVE_SITE
  }
  const app = await electron.launch(
    packaged
      ? { executablePath: packaged, args: [...flags, ...args], env: surroundings }
      : { args: [...flags, '.', ...args], cwd: desktop, env: surroundings },
  )
  const page = await app.firstWindow()
  const problems = []
  page.on('pageerror', (error) => problems.push(error.message))
  await page.waitForLoadState('domcontentloaded')
  return { app, page, problems }
}

/** The row of the Mix that goes into each chain: the bar starts in the Mix. */
const DOORS = { instrument: 'mix-open-chain-keys', master: 'mix-open-chain-master', plugins: 'mix-open-plugins' }

/**
 * Shows a channel's chain, or the list of plug-ins, as a person does: from
 * the Mix by the row that goes there, and from a chain by the list in its
 * lit second row.
 */
async function show(page, id) {
  const picker = page.getByTestId('device-channel')
  if (await picker.isVisible()) await picker.selectOption(id)
  else await page.getByTestId(DOORS[id]).click()
  await page.waitForFunction(
    (shown) => document.querySelector('[data-testid=device-channel]')?.value === shown,
    id,
  )
}

/** The hosted effect can sit beside the built-in master effects in any order. */
const testGainPanel = (page) =>
  page.locator('[data-lm-device]').filter({ has: page.getByRole('heading', { name: 'LiveMix Test Gain', exact: true }) })
/** Where the output meter's scale ends: what it reads when nothing sounds. */
const SILENCE_DB = -59

/** The master's peak level in dB, as the meter in the header reports it. */
const outputDb = async (page) =>
  Number(await page.getByTestId('output-meter').getAttribute('aria-valuenow'))

async function waitForOutput(page, test, what) {
  const deadline = Date.now() + 15000
  let last = Number.NaN
  while (Date.now() < deadline) {
    last = await outputDb(page)
    if (test(last)) return last
    await page.waitForTimeout(100)
  }
  assert.fail(`${what}: the output stayed at ${last} dB`)
}

/**
 * What a slider reads once it no longer reads `before`. A plug-in words its
 * own values, so the new wording comes back from the host a moment later.
 */
async function valueTextAfter(page, slider, before) {
  const deadline = Date.now() + 5000
  while (Date.now() < deadline) {
    const text = await slider.getAttribute('aria-valuetext')
    if (text !== before) return text
    await page.waitForTimeout(50)
  }
  assert.fail(`the slider still reads ${before}`)
}

/**
 * Saves the app's downloads into `dir` without the dialog a person gets, and
 * returns a function that waits for the next one and hands back its path.
 */
async function catchDownloads(app, dir) {
  await app.evaluate(({ session }, folder) => {
    globalThis.savedFiles = []
    session.defaultSession.on('will-download', (_event, item) => {
      const path = `${folder}/${item.getFilename()}`
      item.setSavePath(path)
      item.once('done', (_done, state) => globalThis.savedFiles.push({ path, state }))
    })
  }, dir)
  let taken = 0
  return async () => {
    const deadline = Date.now() + 120000
    while (Date.now() < deadline) {
      const saved = await app.evaluate(() => globalThis.savedFiles)
      if (saved.length > taken) {
        const file = saved[taken]
        taken += 1
        assert.equal(file.state, 'completed')
        return file.path
      }
      await new Promise((resolve) => setTimeout(resolve, 100))
    }
    assert.fail('no file was saved')
  }
}

/**
 * Opens the header's Export panel and exports with what it is set to from the
 * start: a WAV, one pass and what rings after it. The file goes to downloads.
 */
async function runExport(page) {
  const panel = page.getByTestId('export-panel')
  if ((await panel.count()) === 0) await page.getByTestId('export').click()
  await page.getByTestId('export-run').click()
}

/** Closes the Export panel, as a second press on its cell does. */
async function closeExport(page) {
  const panel = page.getByTestId('export-panel')
  if ((await panel.count()) > 0) await page.getByTestId('export').click()
  await panel.waitFor({ state: 'detached' })
}

/** Length in seconds and peak level of a 24-bit WAV, which is what the app exports. */
function readWav(path) {
  const bytes = readFileSync(path)
  assert.equal(bytes.toString('latin1', 0, 4), 'RIFF')
  let at = 12
  let format = null
  while (at + 8 <= bytes.length) {
    const id = bytes.toString('latin1', at, at + 4)
    const size = bytes.readUInt32LE(at + 4)
    if (id === 'fmt ') {
      format = {
        channels: bytes.readUInt16LE(at + 10),
        sampleRate: bytes.readUInt32LE(at + 12),
        bits: bytes.readUInt16LE(at + 22),
      }
    } else if (id === 'data') {
      assert.ok(format, 'the format comes before the audio')
      assert.equal(format.bits, 24)
      let peak = 0
      for (let i = at + 8; i + 3 <= at + 8 + size; i += 3) {
        peak = Math.max(peak, Math.abs(bytes.readIntLE(i, 3)) / 0x800000)
      }
      return { ...format, seconds: size / 3 / format.channels / format.sampleRate, peak }
    }
    at += 8 + size + (size % 2)
  }
  assert.fail(`${path} has no audio`)
}

async function waitForPlugins(page) {
  await show(page, 'plugins')
  await page.waitForFunction(
    () =>
      document.querySelector('[data-testid=plugin-host-status]')?.getAttribute('data-status') ===
        'ready' && document.querySelectorAll('[data-testid=plugin-row]').length > 0,
    null,
    { timeout: 120000 },
  )
}

/** Adds an effect to a chain from its Add effect picker: search for it by name, then its row. */
async function addEffect(page, chain, name) {
  await page.getByTestId(`${chain}-chain-add`).click()
  const panel = page.getByTestId(`${chain}-chain-add-panel`)
  await panel.getByTestId('pick-search').fill(name)
  const row = panel.getByRole('option').filter({ hasText: name }).first()
  await row.waitFor()
  return { panel, row }
}

/** Loads an instrument from the picker the Instrument block's name opens. */
async function pickInstrument(page, name) {
  await page.getByTestId('instrument-name').click()
  const picker = page.getByTestId('sound-picker')
  await picker.getByTestId('sound-search').fill(name)
  const row = picker.getByTestId('instrument-list').getByRole('option').filter({ hasText: name }).first()
  await row.waitFor()
  await row.dblclick()
  await picker.waitFor({ state: 'detached' })
}

// The file launches the app for several independent scenarios. Each suite
// keeps the same three-minute limit as a shell unit-test file.
function desktopSuite(name, options, run) {
  return describe(name, { ...options, timeout: 180_000 }, run)
}

desktopSuite('Ambient Town desktop', { skip }, () => {
  let home
  let app
  let page
  let problems
  let nextDownload

  before(async () => {
    home = makeHome()
    ;({ app, page, problems } = await launch(home))
    nextDownload = await catchDownloads(app, home)
  })

  after(async () => {
    await app?.close()
    if (home) rmSync(home, { recursive: true, force: true })
  })

  it('serves the app from its own address with the isolation the audio bridge needs', async () => {
    assert.equal(page.url(), 'app://ambient-live/')
    const seen = await page.evaluate(() => ({
      isolated: globalThis.crossOriginIsolated,
      host: typeof globalThis.liveMixHost?.url,
      token: typeof globalThis.liveMixHost?.token,
      desktop: globalThis.ambientLiveDesktop,
      // The shell keeps Node out of the page.
      node: typeof globalThis.require + typeof globalThis.process,
    }))
    assert.equal(seen.isolated, true)
    assert.equal(seen.host, 'string')
    assert.equal(seen.token, 'string')
    assert.equal(seen.desktop.pluginHostError, null)
    assert.equal(seen.node, 'undefinedundefined')
  })

  it('runs what it carries when it is a packaged app', { skip: !packaged }, async () => {
    const seen = await app.evaluate(({ app: shell }) => ({
      packaged: shell.isPackaged,
      name: shell.getName(),
      // The folder what it saves is in: the name the app had first, kept.
      data: shell.getPath('userData').split(/[\\/]/).pop(),
      site: process.env.AMBIENT_LIVE_SITE ?? null,
      host: process.env.AMBIENT_LIVE_PLUGIN_HOST ?? null,
    }))
    assert.deepEqual(seen, {
      packaged: true,
      name: 'Ambient Town',
      data: 'Ambient Live',
      site: null,
      host: null,
    })
  })

  it('leaves the app’s keys to the app: the menu holds none of them', async () => {
    // Keys pressed by the test go straight to the page, past the menu, so the
    // test reads the menu instead: no item may answer to a key the page uses.
    const menuKeys = await app.evaluate(({ Menu }) => {
      const keys = []
      const walk = (menu) => {
        for (const item of menu?.items ?? []) {
          if (item.accelerator) keys.push({ label: item.label, key: String(item.accelerator) })
          walk(item.submenu)
        }
      }
      walk(Menu.getApplicationMenu())
      return keys
    })
    assert.ok(menuKeys.length > 0, 'the app has a menu')
    const mac = process.platform === 'darwin'
    const words = mac
      ? { command: 'mod', cmd: 'mod', cmdorctrl: 'mod', commandorcontrol: 'mod', control: 'ctrl' }
      : { control: 'mod', ctrl: 'mod', cmdorctrl: 'mod', commandorcontrol: 'mod', command: 'cmd' }
    const plain = (key) =>
      key
        .toLowerCase()
        .split('+')
        .map((word) => words[word] ?? word)
        .sort()
        .join('+')
    // docs/shortcuts.md: every key the page takes with Mod (Cmd on a Mac).
    const pageKeys = [
      'Mod+L',
      'Mod+D',
      'Mod+Z',
      'Mod+Shift+Z',
      'Mod+Y',
      'Mod+S',
      'Mod+Shift+R',
      'Mod+Shift+F',
      'Alt+Shift+F',
      'Mod+Alt+M',
      'Mod+F',
      'Mod+,',
      'Mod+M',
      // Not the page's, but a reload drops what is playing.
      'Mod+R',
    ].map(plain)
    const taken = menuKeys.filter(({ key }) => pageKeys.includes(plain(key)))
    assert.deepEqual(taken, [])
  })

  it('has the Push block, and USB for a Push display to be looked for', async () => {
    assert.equal(await page.getByTestId('device-push').count(), 1)
    const seen = await page.evaluate(async () => ({
      usb: typeof navigator.usb?.requestDevice,
      // No Push on this machine: nothing is allowed yet, and asking says so at once.
      allowed: (await navigator.usb.getDevices()).length,
    }))
    assert.deepEqual(seen, { usb: 'function', allowed: 0 })
  })

  it('joins an Ableton Link session through the plug-in host, and leaves it', async () => {
    // The host is the Link peer, so the cell is live here; in a browser tab it is not.
    const cell = page.getByTestId('transport-link')
    // At the width the window opens with, the top bar may have put the cell behind More.
    const more = page.getByTestId('top-bar-more')
    await cell.waitFor({ state: 'attached' })
    if (!(await cell.isVisible())) await more.click()
    await page.locator('[data-testid="transport-link"][data-link="off"]').waitFor()
    await cell.click()
    await page.locator('[data-testid="transport-link"][data-link="on"]').waitFor()

    // Alone in the session, the field's tempo is the session's. The tempo has
    // no cell of its own on the page: it is set as Find and the agent set it.
    const setTempo = (bpm) => page.evaluate((to) => globalThis.ambientLive.call('set_tempo', { bpm: to }), bpm)
    assert.equal((await setTempo(96)).ok, true)
    await page.waitForFunction(async () => {
      const answer = await globalThis.ambientLive.call('set_link', {})
      return answer.ok && answer.result.link.sessionBpm === 96
    })
    assert.equal((await setTempo(120)).ok, true)

    await cell.click()
    await page.locator('[data-testid="transport-link"][data-link="off"]').waitFor()
    // Left open, More would take the next test's first press on the page: it shuts, and does nothing else.
    if ((await more.getAttribute('aria-expanded')) === 'true') await page.keyboard.press('Escape')
  })

  it('finds the plug-ins in the person’s plug-in folder', async () => {
    await waitForPlugins(page)
    const rows = await page.getByTestId('plugin-row').allTextContents()
    assert.ok(
      rows.some((row) => row.startsWith('LiveMix Test Gain') && row.endsWith('Effect · VST3')),
      rows.join(' | '),
    )
    assert.ok(
      rows.some((row) => row.startsWith('LiveMix Test Sine') && row.endsWith('Instrument · VST3')),
      rows.join(' | '),
    )
    assert.match(await page.getByTestId('plugin-host-formats').textContent(), /VST3/)
    // The bundle with nothing in it is named, and nothing crashed or hung.
    const failed = page.getByTestId('plugin-host-failed')
    assert.match(await failed.textContent(), /1 could not be loaded/)
    assert.match(await failed.textContent(), /Broken/)
    // with what is wrong with it under its name.
    assert.equal(
      await failed.getByTestId('plugin-host-reason').textContent(),
      'The bundle holds no program for this system.',
    )
    assert.equal(await page.getByTestId('plugin-host-crashed').count(), 0)
  })

  it('loads a plug-in on the master and runs the sound through it', async () => {
    // Audio starts with the app; the header's dot says when it is running.
    await page.getByTestId('audio-started').waitFor()
    await show(page, 'master')
    const { panel: picker, row } = await addEffect(page, 'master', 'LiveMix Test Gain')
    // It is a plug-in of the host's: the picker has a chip for its format, and says so beside the row.
    await picker.getByTestId('master-chain-add-context-format:VST3').waitFor()
    assert.match(await picker.getByTestId('pick-detail').textContent(), /VST3/)
    await row.dblclick()
    await picker.waitFor({ state: 'detached' })

    const chain = page.getByTestId('device-chain')
    await chain.getByRole('heading', { name: 'LiveMix Test Gain' }).waitFor()
    // The plug-in's own parameters, worded by the plug-in.
    const panel = testGainPanel(page)
    const mode = panel.getByRole('slider', { name: 'Mode' })
    assert.equal(await mode.getAttribute('aria-valuetext'), 'Normal')
    assert.equal(
      await panel.getByRole('slider', { name: 'Gain' }).getAttribute('aria-valuetext'),
      '1.00',
    )
    assert.equal(await chain.getByRole('note').count(), 0)

    // A held note reaches the output through the plug-in. Latch is on the
    // Keys channel; the computer keys play whichever channel is shown.
    await show(page, 'instrument')
    await page.getByRole('button', { name: 'Latch' }).click()
    await show(page, 'master')
    await page.keyboard.press('a')
    await waitForOutput(page, (db) => db > -40, 'a held note through the plug-in')

    // ...and when the plug-in mutes, the output goes quiet: the sound really
    // is going out to the host and coming back.
    await mode.focus()
    await page.keyboard.press('End')
    assert.equal(await mode.getAttribute('aria-valuetext'), 'Mute')
    await waitForOutput(page, (db) => db <= SILENCE_DB, 'the plug-in muting')

    await page.keyboard.press('Home')
    assert.equal(await mode.getAttribute('aria-valuetext'), 'Normal')
    await waitForOutput(page, (db) => db > -40, 'the plug-in passing sound again')
  })

  it('measures the engine’s load and shows the system’s figures for the app and the host', async () => {
    // The cell reads once a second: the load is there after the first whole
    // one, and the shell's answer a reading after it was asked.
    await page.waitForFunction(
      () =>
        /^\d+%$/.test(
          document.querySelector('[data-testid=performance-cpu]')?.textContent ?? '',
        ) &&
        /what the system holds for the app/.test(
          document.querySelector('[data-testid=performance-meter]')?.getAttribute('title') ?? '',
        ),
      null,
      { timeout: 20000 },
    )
    const meter = page.getByTestId('performance-meter')

    const megabyte = 1024 * 1024
    const metrics = await page.evaluate(() => globalThis.ambientLiveDesktop.metrics())
    assert.ok(metrics.app.memoryBytes > 50 * megabyte, JSON.stringify(metrics))
    assert.ok(metrics.host.memoryBytes > megabyte, JSON.stringify(metrics))
    assert.ok(metrics.system.cores >= 1)
    assert.ok(metrics.system.memoryBytes > metrics.system.freeMemoryBytes)

    await meter.click()
    const panel = page.getByTestId('performance-panel')
    assert.match(await panel.getByTestId('performance-load').textContent(), /^Load\d/)
    // The status bar's cell is the load alone: what the app holds is in the panel.
    assert.match(
      await panel.getByTestId('performance-app-memory').textContent(),
      /^App, as the system sees it\d+(\.\d)? [MG]B$/,
    )
    // Electron's Chromium counts the moments the output ran dry.
    assert.match(await panel.getByTestId('performance-dropouts').textContent(), /^Dropouts\d/)
    // The plug-in is listed by its name, with the engine's own devices: from
    // the first reading taken after it was loaded, so within a second.
    await panel
      .getByTestId('performance-device')
      .filter({ hasText: 'LiveMix Test Gain' })
      .waitFor({ timeout: 10000 })
    const text = await panel.textContent()
    assert.match(text, /Plug-in host, of one core/)
    // Where the figure comes from is what the info view says of it.
    assert.equal(await panel.locator('[data-lm-info*="Load is measured"]').count(), 1)
    await page.keyboard.press('Escape')
    await panel.waitFor({ state: 'detached' })
  })

  it('exports a WAV with the plug-in in the chain', async () => {
    // The held note from the keys is in an export; the plug-in is on the master.
    await runExport(page)
    const wav = readWav(await nextDownload())
    assert.equal(wav.channels, 2)
    // One pass of the loop and what rings after it.
    assert.ok(wav.seconds > 30, `${wav.seconds} s`)
    assert.ok(wav.peak > 0.05, `peak ${wav.peak}`)
    assert.match(await page.getByTestId('export-file').textContent(), /\.wav/)
    await closeExport(page)

    // With the plug-in muting there is nothing to put in a file: the render
    // went through the host too, not around it.
    const mode = testGainPanel(page).getByRole('slider', { name: 'Mode' })
    await mode.focus()
    await page.keyboard.press('End')
    await runExport(page)
    await page
      .getByTestId('export-error')
      .filter({ hasText: 'every sound is silent or muted' })
      .waitFor({ timeout: 120000 })
    await closeExport(page)
    await mode.focus()
    await page.keyboard.press('Home')
    assert.equal(await mode.getAttribute('aria-valuetext'), 'Normal')
  })

  it('opens the plug-in’s own window from the panel', async () => {
    const edit = page.getByRole('button', { name: 'Open LiveMix Test Gain editor' })
    await edit.click()
    // The window belongs to the host process; what the page can see is that
    // asking for it went through without the panel turning into a notice.
    await page.waitForTimeout(500)
    assert.equal(await page.getByTestId('device-chain').getByRole('note').count(), 0)
  })

  it('plays a plug-in instrument from the keys', async () => {
    await show(page, 'instrument')
    await pickInstrument(page, 'LiveMix Test Sine')
    await page.getByTestId('instrument-panel').getByRole('slider', { name: 'Level' }).waitFor()
    await page.keyboard.press('s')
    await waitForOutput(page, (db) => db > -40, 'a note on the plug-in instrument')

    // And in a file: the plug-in instrument plays the held notes there too.
    await runExport(page)
    const wav = readWav(await nextDownload())
    assert.ok(wav.seconds > 30, `${wav.seconds} s`)
    assert.ok(wav.peak > 0.05, `peak ${wav.peak}`)
    await closeExport(page)
  })

  it('keeps the plug-in and its settings in the arrangement across a restart', async () => {
    await show(page, 'master')
    const mode = testGainPanel(page).getByRole('slider', { name: 'Mode' })
    await mode.focus()
    await page.keyboard.press('ArrowUp')
    assert.equal(await mode.getAttribute('aria-valuetext'), 'Invert')
    // The save is written a moment after the change.
    await page.waitForTimeout(1000)

    // The plug-in instrument's own knob, turned as the last thing before the
    // window closes: the window waits for the page to save.
    await show(page, 'instrument')
    const level = page.getByTestId('instrument-panel').getByRole('slider', { name: 'Level' })
    const levelBefore = await level.getAttribute('aria-valuetext')
    await level.focus()
    await page.keyboard.press('PageDown')
    const levelLeft = await valueTextAfter(page, level, levelBefore)

    await app.close()
    ;({ app, page, problems } = await launch(home))
    await waitForPlugins(page)
    // The host kept what it could not load: it is named again with no scan run,
    const failed = page.getByTestId('plugin-host-failed')
    assert.match(await failed.textContent(), /1 could not be loaded/)
    assert.match(await failed.textContent(), /The bundle holds no program for this system\./)
    // and Try again looks at that one once more. It still holds no plug-in.
    await failed.locator('summary').click()
    await failed.getByRole('button', { name: 'Try Broken again' }).click()
    await page.waitForFunction(
      () =>
        document.querySelector('[data-testid=plugin-host-status]')?.getAttribute('data-status') ===
        'ready',
    )
    assert.match(await failed.textContent(), /1 could not be loaded/)
    assert.match(await failed.textContent(), /The bundle holds no program for this system\./)
    assert.equal(await page.getByTestId('plugin-row').count(), 2)
    // Audio starts with the app; the header's dot says when it is running.
    await page.getByTestId('audio-started').waitFor()
    await show(page, 'master')
    const chain = page.getByTestId('device-chain')
    await chain.getByRole('heading', { name: 'LiveMix Test Gain' }).waitFor()
    assert.equal(
      await testGainPanel(page)
        .getByRole('slider', { name: 'Mode' })
        .getAttribute('aria-valuetext'),
      'Invert',
    )

    // The instrument is the plug-in again, with its knob where it was left.
    await show(page, 'instrument')
    await page.getByTestId('instrument-panel').getByRole('slider', { name: 'Level' }).waitFor()
    assert.equal(
      (await page.getByTestId('instrument-name').textContent()).trim(),
      'LiveMix Test Sine',
    )
    assert.equal(
      await page
        .getByTestId('instrument-panel')
        .getByRole('slider', { name: 'Level' })
        .getAttribute('aria-valuetext'),
      levelLeft,
    )
    // What each plug-in holds besides its knobs is in the saved arrangement too.
    const saved = await page.evaluate(
      () => JSON.parse(globalThis.localStorage.getItem('ambient-live.arrangement')).score,
    )
    const played = saved.tracks.find((track) => track.id === 'synth').device
    assert.match(played.deviceId, /^native:/)
    assert.ok(typeof played.state === 'string' && played.state.length > 0, 'the instrument’s state')
    const gain = saved.master.inserts.find((device) => device.deviceId.startsWith('native:'))
    assert.ok(typeof gain?.state === 'string' && gain.state.length > 0, 'the hosted effect’s state')

    // And it plays.
    await page.keyboard.down('s')
    await waitForOutput(page, (db) => db > -40, 'a note on the plug-in instrument after a restart')
    await page.keyboard.up('s')
  })

  it('raised no errors in the page', () => {
    assert.deepEqual(problems, [])
  })
})

// A packaged app always has its host: there is no build to be missing.
desktopSuite('Ambient Town desktop without its plug-in host', { skip: skip || Boolean(packaged) }, () => {
  it('still opens, and the Plug-ins list says what to do', async () => {
    const home = makeHome()
    const { app, page } = await launch(home, {
      AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
    })
    try {
      assert.equal(await page.evaluate(() => typeof globalThis.liveMixHost), 'undefined')
      // The system's figures are there all the same, with no host among them.
      const metrics = await page.evaluate(() => globalThis.ambientLiveDesktop.metrics())
      assert.equal(metrics.host, null)
      assert.ok(metrics.app.memoryBytes > 0)
      await show(page, 'plugins')
      assert.match(
        await page.getByTestId('plugin-host-error').textContent(),
        /has not been built.*npm run desktop:host/,
      )
      assert.equal(await page.getByTestId('plugin-host-scan').isDisabled(), true)
      // No host, no Link peer: the cell says so and does nothing.
      assert.equal(await page.getByTestId('transport-link').isDisabled(), true)
      // The rest of the app is as in a browser tab.
      // Audio starts with the app; the header's dot says when it is running.
      await page.getByTestId('audio-started').waitFor()
      await show(page, 'master')
      await page.getByTestId('master-chain-add').waitFor()
    } finally {
      await app.close()
      rmSync(home, { recursive: true, force: true })
    }
  })
})

// The trouble plug-in comes with the host's test plug-ins; a packaged app is not built with them.
desktopSuite(
  'Ambient Town desktop with a plug-in that never finishes',
  { skip: skip || Boolean(packaged) || !existsSync(troublePlugin) },
  () => {
    const stoppedLine = 'The scan was stopped. Scan carries on from there.'

    it('stops the scan when asked, keeps what it found, and scans no more by itself', async () => {
      const home = makeHome()
      // A fresh scan walks these roots in order. Both working plug-ins are
      // discovered in the same scan the test stops at the trouble plug-in.
      const surroundings = {
        AMBIENT_LIVE_PLUGIN_FOLDERS: [pluginFolder(home), troublePlugin].join(delimiter),
        LIVE_MIX_TEST_TROUBLE: 'spin',
      }
      let { app, page } = await launch(home, surroundings)
      try {
        await show(page, 'plugins')
        const status = page.getByTestId('plugin-host-status')
        await status.filter({ hasText: 'Scanning LiveMix Test Trouble' }).waitFor({ timeout: 60000 })
        await page.getByTestId('plugin-host-stop').click()
        await page.locator('[data-testid=plugin-host-status][data-status=ready]').waitFor()
        assert.equal(await page.getByTestId('plugin-host-stopped').textContent(), stoppedLine)
        // The two it had found are there, and the one it was on is not held against it.
        const found = await page.getByTestId('plugin-row').allTextContents()
        assert.equal(found.length, 2)
        assert.ok(found.some((row) => row.startsWith('LiveMix Test Gain')))
        assert.ok(found.some((row) => row.startsWith('LiveMix Test Sine')))
        assert.equal(await page.getByTestId('plugin-host-crashed').count(), 0)
        assert.equal(await page.getByTestId('plugin-host-stop').count(), 0)

        // The next launch reads the list and leaves it at that.
        await app.close()
        ;({ app, page } = await launch(home, surroundings))
        await waitForPlugins(page)
        assert.equal(await page.getByTestId('plugin-host-stopped').textContent(), stoppedLine)
        await page.waitForTimeout(1500)
        assert.equal(
          await page.getByTestId('plugin-host-status').getAttribute('data-status'),
          'ready',
        )
        assert.deepEqual(await page.getByTestId('plugin-row').allTextContents(), found)
      } finally {
        await app.close()
        rmSync(home, { recursive: true, force: true })
      }
    })
  },
)

/** What the app's bridge wrote for agents to find it by: its port and token. */
async function bridgeState(home) {
  const file = join(home, '.ambient-live', 'bridge.json')
  const deadline = Date.now() + 15000
  while (Date.now() < deadline) {
    if (existsSync(file)) {
      const state = JSON.parse(readFileSync(file, 'utf8'))
      if (Number.isInteger(state.port) && typeof state.token === 'string') return state
    }
    await new Promise((resolve) => setTimeout(resolve, 100))
  }
  assert.fail(`the bridge did not write ${file}`)
}

/** An agent, as far as the bridge can tell: MCP over HTTP with the token. */
function outsideAgent({ port, token }, name) {
  const url = `http://127.0.0.1:${port}/mcp`
  let session
  let nextId = 1
  async function rpc(method, params) {
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
        Accept: 'application/json, text/event-stream',
        ...(session ? { 'Mcp-Session-Id': session } : {}),
      },
      body: JSON.stringify({ jsonrpc: '2.0', id: nextId++, method, params }),
    })
    assert.equal(response.status, 200, `${method} was answered ${response.status}`)
    session = response.headers.get('mcp-session-id') ?? session
    const answer = await response.json()
    assert.equal(answer.error, undefined, `${method}: ${answer.error?.message}`)
    return answer.result
  }
  return {
    url,
    connect: () =>
      rpc('initialize', {
        protocolVersion: '2025-06-18',
        capabilities: {},
        clientInfo: { name, version: '0' },
      }),
    tools: async () => (await rpc('tools/list', {})).tools,
    async call(tool, args = {}) {
      const result = await rpc('tools/call', { name: tool, arguments: args })
      const [{ text }] = result.content
      assert.equal(result.isError, false, `${tool}: ${text}`)
      return JSON.parse(text)
    },
  }
}

desktopSuite(
  'Ambient Town desktop and an outside agent',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    let home
    let app
    let page
    let problems
    let state
    let agent

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      ;({ app, page, problems } = await launch(home, {
        AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
      }))
      state = await bridgeState(home)
      agent = outsideAgent(state, 'Desktop test agent')
    })

    after(async () => {
      await app?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('runs the bridge itself and tells the page where it is, without the token', async () => {
      const told = await page.evaluate(() => globalThis.ambientLiveBridge)
      assert.deepEqual(told, { url: `http://127.0.0.1:${state.port}` })
      // On without anybody switching it on: the app found its own bridge.
      await page.waitForFunction(
        () => globalThis.ambientLive?.state().outsideAgent.bridge === 'connected',
        null,
        { timeout: 15000 },
      )
      assert.deepEqual(
        await page.evaluate(() => globalThis.ambientLive.state().outsideAgent.agents),
        [],
      )
    })

    it('lets an agent with the token in, and no one without it', async () => {
      const refused = await fetch(agent.url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'tools/list' }),
      })
      assert.equal(refused.status, 401)

      const hello = await agent.connect()
      assert.equal(hello.serverInfo.name, 'ambient-live')
      assert.match(hello.instructions, /propose_strokes/)
      const tools = await agent.tools()
      const inPage = await page.evaluate(() => globalThis.ambientLive.tools().length)
      assert.equal(tools.length, inPage)
      await page.waitForFunction(() =>
        globalThis.ambientLive.state().outsideAgent.agents.includes('Desktop test agent'),
      )
    })

    it('offers a line for a terminal whose command runs and reaches the app', async () => {
      // Packaged, the file sits beside the app's archive, where `node` can read it.
      const resources = packaged
        ? process.platform === 'darwin'
          ? resolve(dirname(packaged), '..', 'Resources')
          : join(dirname(packaged), 'resources')
        : null
      const stdio = resources
        ? join(resources, 'bridge', 'stdio.mjs')
        : join(desktop, '..', 'bridge', 'stdio.mjs')
      await page.waitForFunction(() => globalThis.ambientLive.state().outsideAgent.connect)
      const { claudeCode } = await page.evaluate(
        () => globalThis.ambientLive.state().outsideAgent.connect,
      )
      assert.ok(claudeCode.includes(stdio), `${claudeCode} does not name ${stdio}`)

      // The agent's end: its command, a first message in, the answer's line out.
      const child = spawn(process.execPath, [stdio], {
        env: { ...process.env, HOME: home, USERPROFILE: home },
        stdio: ['pipe', 'pipe', 'inherit'],
      })
      const closed = new Promise((done) => child.on('close', done))
      try {
        const hello = await new Promise((done, failed) => {
          let answer = ''
          child.stdout.on('data', (chunk) => {
            answer += chunk
            if (answer.includes('\n')) done(JSON.parse(answer.split('\n')[0]))
          })
          child.on('error', failed)
          child.on('close', () => failed(new Error(`node ${stdio} ended, having said: ${answer}`)))
          child.stdin.write(
            `${JSON.stringify({
              jsonrpc: '2.0',
              id: 1,
              method: 'initialize',
              params: {
                protocolVersion: '2025-06-18',
                capabilities: {},
                clientInfo: { name: 'Desktop test command', version: '0' },
              },
            })}\n`,
          )
        })
        assert.equal(hello.result?.serverInfo.name, 'ambient-live')
        // Through the running bridge, not the answer the command gives by itself when the app is closed.
        await page.waitForFunction(() =>
          globalThis.ambientLive.state().outsideAgent.agents.includes('Desktop test command'),
        )
      } finally {
        child.stdin.end()
        await closed
      }
    })

    it('shows what the agent proposes as a ghost, and keeps it when it is painted over', async () => {
      const { sounds } = await agent.call('list_sounds', { source: 'factory' })
      const sound = sounds.find((entry) => entry.durationSec >= 8)
      const { proposed } = await agent.call('propose_strokes', {
        strokes: [{ soundId: sound.soundId, startSec: 4, durationSec: 8, row: 3, note: 'A bed' }],
      })
      const [{ proposalId }] = proposed
      assert.equal(proposed[0].proposedBy, 'Desktop test agent')

      const ghost = page.locator(`[data-proposal="${proposalId}"]`)
      await ghost.waitFor()
      assert.equal(await page.getByTestId('proposals-count').textContent(), '1 proposed')
      assert.equal((await agent.call('list_strokes')).total, 0)

      // The agent waits for the answer; the person gives it with the brush.
      const answered = agent.call('list_proposals', { waitSec: 60 })
      await page.getByTestId('tool-paint').click()
      const box = await ghost.boundingBox()
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2)
      const { waiting, answered: answers } = await answered
      assert.deepEqual(waiting, [])
      assert.deepEqual(
        answers.map((entry) => [entry.proposalId, entry.answer, entry.answeredBy]),
        [[proposalId, 'kept', 'person']],
      )
      const { strokes } = await agent.call('list_strokes')
      assert.deepEqual(
        strokes.map((stroke) => stroke.strokeId),
        [proposalId],
      )
      assert.equal(await page.getByTestId('proposed-stroke').count(), 0)
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })

    it('stops the bridge with the app', async () => {
      await app.close()
      app = null
      await assert.rejects(fetch(agent.url, { method: 'POST', body: '{}' }))
    })
  },
)

/**
 * A stand-in for Anthropic's Messages API on this machine: it keeps what it
 * was asked and answers with what the test queued, so no request leaves the
 * machine and no real key is needed.
 */
async function standInModel() {
  const requests = []
  const replies = []
  const server = createServer((request, response) => {
    let body = ''
    request.on('data', (chunk) => (body += chunk))
    request.on('end', () => {
      const asked = JSON.parse(body)
      requests.push({ key: request.headers['x-api-key'], body: asked })
      // A reply written as a function is given what was asked: the model reads its tools' results.
      const next = replies.shift() ?? [{ type: 'text', text: 'The stand-in has nothing left to say.' }]
      const content = typeof next === 'function' ? next(asked) : next
      response.writeHead(200, { 'Content-Type': 'application/json' })
      response.end(
        JSON.stringify({
          id: `msg_${requests.length}`,
          type: 'message',
          role: 'assistant',
          // As the model asked for would answer.
          model: asked.model,
          content,
          stop_reason: content.some((block) => block.type === 'tool_use') ? 'tool_use' : 'end_turn',
          usage: { input_tokens: 120, output_tokens: 30 },
        }),
      )
    })
  })
  await new Promise((done) => server.listen(0, '127.0.0.1', done))
  return {
    url: `http://127.0.0.1:${server.address().port}`,
    requests,
    replies,
    close() {
      server.closeAllConnections()
      server.close()
    },
  }
}

/**
 * The surroundings of a launch in which the only keys are the test's own:
 * whatever this machine exports is left out, the person's shell files are the
 * made-up home's, and what is asked goes to the stand-in.
 */
function keyless(home, model) {
  return {
    AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
    ANTHROPIC_API_BASE: model.url,
    ANTHROPIC_API_KEY: '',
    ANTHROPIC_BASE_URL: '',
    AMBIENT_LIVE_HOME: '',
    AMBIENT_LIVE_AGENT_MODEL: '',
    CLAUDE_CONFIG_DIR: '',
    SHELL: '/bin/bash',
  }
}

desktopSuite(
  'Ambient Town desktop and the key its agent window runs on',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    const GIVEN = 'sk-ant-api03-made-up-for-the-tests-0001'
    const FROM_SHELL = 'sk-ant-api03-made-up-for-the-tests-0002'
    let model
    let home
    let app
    let page
    let problems
    let clipboardBefore

    const keyLine = () => page.getByTestId('agent-key-status')
    const openSettings = async () => {
      if ((await page.getByTestId('settings-panel').count()) === 0) await page.getByTestId('settings-toggle').click()
      // The settings are a window of sections: the key's rows are under Agent.
      await page.getByTestId('settings-section-agent').click()
      await keyLine().waitFor()
    }
    const closeSettings = async () => {
      if ((await page.getByTestId('settings-panel').count()) > 0) await page.keyboard.press('Escape')
      await page.getByTestId('settings-panel').waitFor({ state: 'detached' })
    }
    const openAgent = async () => {
      if ((await page.getByTestId('agent-window').count()) === 0) await page.getByTestId('agent-toggle').click()
      await page.getByTestId('agent-window').waitFor()
    }
    /** Everything the page holds that a key could have got into. */
    const pageHolds = () =>
      page.evaluate(() => document.documentElement.outerHTML + JSON.stringify({ ...localStorage }))

    before(async () => {
      model = await standInModel()
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      ;({ app, page, problems } = await launch(home, keyless(home, model)))
      clipboardBefore = await app.evaluate(({ clipboard }) => clipboard.readText())
    })

    after(async () => {
      await app?.evaluate(({ clipboard }, text) => clipboard.writeText(text), clipboardBefore ?? '')
      await app?.close()
      model?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('finds no key in an empty home, and says the one thing to do', async () => {
      await openAgent()
      const first = page.getByTestId('agent-no-key').first()
      await first.filter({ hasText: 'No API key was found on this computer.' }).waitFor({ timeout: 20000 })
      assert.match(await first.textContent(), /Use key on clipboard under Agent key in Settings/)
      assert.equal(await page.getByTestId('agent-input').isDisabled(), true)

      await openSettings()
      assert.equal(await keyLine().textContent(), 'No API key found on this computer.')
      assert.equal(await page.getByTestId('agent-key-automatic').getAttribute('aria-checked'), 'true')
      assert.equal(await page.getByTestId('agent-key-forget').count(), 0)
      await closeSettings()

      // The browser's Make row asks the same agent, so it waits on the same key.
      await page.getByTestId('browser-tab-made').click()
      assert.equal(await page.getByTestId('make').getAttribute('data-state'), 'unavailable')
      // Held, the row is one dim line: the whole sentence is its tooltip, and there is nothing to press.
      assert.match(await page.getByTestId('make').getAttribute('title'), /Agent key, in Settings, takes one\./)
      assert.equal(await page.getByTestId('make-words').isDisabled(), true)
      assert.equal(await page.getByTestId('make-start').count(), 0)
    })

    it('does not keep what is no API key: a Claude Code login on the clipboard', async () => {
      await app.evaluate(({ clipboard }) => clipboard.writeText('sk-ant-oat01-made-up-for-the-tests-0003'))
      await openSettings()
      await page.getByTestId('agent-key-clipboard').click()
      await keyLine().filter({ hasText: 'That is a Claude Code login, not an API key.' }).waitFor()
      assert.equal(existsSync(join(home, '.ambient-live', 'agent.json')), false)
    })

    it('keeps the key on the clipboard as its own, in a file only the person can read', async () => {
      await app.evaluate(({ clipboard }, key) => clipboard.writeText(key), GIVEN)
      await openSettings()
      await page.getByTestId('agent-key-clipboard').click()
      await keyLine().filter({ hasText: 'Using the key you gave · …0001' }).waitFor()
      assert.equal(await keyLine().getAttribute('data-source'), 'given')

      const file = join(home, '.ambient-live', 'agent.json')
      assert.deepEqual(JSON.parse(readFileSync(file, 'utf8')), { version: 1, automatic: true, key: GIVEN })
      if (process.platform !== 'win32') assert.equal(statSync(file).mode & 0o777, 0o600)
      // The page was told where the key came from and how it ends, and nothing more of it.
      assert.equal((await pageHolds()).includes(GIVEN), false)
      await closeSettings()
    })

    it('asks the model with that key, and shows what it answers', async () => {
      model.replies.push([{ type: 'text', text: 'It is quiet in here: nothing is painted yet.' }])
      await openAgent()
      const input = page.getByTestId('agent-input')
      await input.waitFor()
      assert.equal(await input.isDisabled(), false)
      assert.equal(await page.getByTestId('agent-unavailable').count(), 0)
      await input.fill('What is on the timeline?')
      await page.getByTestId('agent-send').click()

      const said = page.getByTestId('agent-said-agent')
      await said.filter({ hasText: 'It is quiet in here: nothing is painted yet.' }).waitFor({ timeout: 20000 })
      const [asked] = model.requests
      assert.equal(asked.key, GIVEN)
      assert.equal(asked.body.model, 'claude-sonnet-5-5')
      assert.match(asked.body.system[0].text, /^You are the agent inside Ambient Town/)
      // The model is handed a fixed few of the page's tools, and the two that find and run the rest.
      const handed = asked.body.tools.map((tool) => tool.name)
      const inPage = await page.evaluate(() => globalThis.ambientLive.tools().length)
      assert.ok(handed.includes('find_tools') && handed.includes('use_tool') && handed.includes('create_sound'))
      assert.ok(handed.length <= 40 && handed.length < inPage, `${handed.length} of ${inPage} tools were sent`)
      assert.match(asked.body.messages.at(-1).content, /^What is on the timeline\?/)
      // Nothing of the request names the key: it went in the header alone.
      assert.equal(JSON.stringify(asked.body).includes(GIVEN), false)
      // And the Make row can ask now, too.
      assert.equal(await page.getByTestId('make').getAttribute('data-state'), 'idle')
      assert.equal(await page.getByTestId('make-words').isDisabled(), false)
    })

    it('carries out what the model asks for with the page’s own tools', async () => {
      model.replies.push(
        // set_theme is not one of the tools the model is handed: it is run by name.
        [{ type: 'tool_use', id: 'toolu_1', name: 'use_tool', input: { name: 'set_theme', arguments: { theme: 'paper' } } }],
        [{ type: 'text', text: 'The page is paper now.' }],
      )
      const before = model.requests.length
      await page.getByTestId('agent-input').fill('Make it paper.')
      await page.getByTestId('agent-send').click()
      await page.getByTestId('agent-said-agent').filter({ hasText: 'The page is paper now.' }).waitFor({ timeout: 20000 })

      assert.equal(await page.locator('[data-lm-theme]').first().getAttribute('data-lm-theme'), 'paper')
      assert.equal(model.requests.length, before + 2)
      const result = model.requests.at(-1).body.messages.at(-1)
      assert.equal(result.role, 'user')
      assert.equal(result.content[0].type, 'tool_result')
      assert.equal(result.content[0].tool_use_id, 'toolu_1')
      assert.equal((await pageHolds()).includes(GIVEN), false)
    })

    // The message that first met a real model, and was refused before it got there: the page sent
    // every tool it has, one more than the shell would carry. The model here is a script that does
    // what a model would with the tools it is handed, the two that reach the rest included.
    it('makes a pad from a few words and paints it across the first half, with a fixed few tools', async () => {
      /** The result of the model's last tool call, as the page sent it back. */
      const lastResult = (asked) => {
        const results = asked.messages.at(-1).content.filter((block) => block.type === 'tool_result')
        return JSON.parse(results.at(-1).content)
      }
      let half
      let soundId
      model.replies.push(
        (asked) => {
          // The session rides on the person's message: how long the piece is, is in it.
          const session = JSON.parse(/<session>\n([\s\S]*)\n<\/session>/.exec(asked.messages.at(-1).content)[1])
          half = session.transport.loopLengthSec / 2
          return [
            { type: 'text', text: 'A glass pad in D minor.' },
            { type: 'tool_use', id: 'toolu_key', name: 'set_play_tools', input: { root: 2, scale: 'minor' } },
            {
              type: 'tool_use',
              id: 'toolu_make',
              name: 'create_sound',
              input: {
                name: 'Slow glass pad',
                description: 'A slow, glassy D minor pad.',
                instrument: { deviceId: 'sine' },
                notes: [50, 57, 62, 65, 69].map((note, index) => ({ note, atSec: index * 0.5, durSec: 10, gain: 0.5 })),
                durationSec: 12,
                loop: true,
              },
            },
          ]
        },
        (asked) => {
          soundId = lastResult(asked).soundId
          assert.equal(typeof soundId, 'number', JSON.stringify(lastResult(asked)))
          return [
            {
              type: 'tool_use',
              id: 'toolu_paint',
              name: 'add_strokes',
              input: { strokes: [{ soundId, startSec: 0, durationSec: half, row: 2, rows: 2 }] },
            },
          ]
        },
        // A marker where the pad ends: no tool for that was handed over, so it is looked up.
        [{ type: 'tool_use', id: 'toolu_find', name: 'find_tools', input: { query: 'set a marker' } }],
        (asked) => {
          const [found] = lastResult(asked).tools
          assert.equal(found.name, 'set_marker')
          assert.equal(found.arguments.properties.positionSec.type, 'number')
          return [
            {
              type: 'tool_use',
              id: 'toolu_mark',
              name: 'use_tool',
              input: { name: 'set_marker', arguments: { positionSec: half, name: 'Pad ends' } },
            },
          ]
        },
        [{ type: 'text', text: 'A slow glass pad in D minor runs across the first half.' }],
      )
      const before = model.requests.length
      await page.getByTestId('agent-input').fill('Make a slow glassy pad in D minor and paint it across the first half')
      await page.getByTestId('agent-send').click()
      await page
        .getByTestId('agent-said-agent')
        .filter({ hasText: 'A slow glass pad in D minor runs across the first half.' })
        .waitFor({ timeout: 60000 })
      assert.equal(await page.getByText('Tools can be at most').count(), 0)

      // Every request carried the same few tools, however many the page has.
      const sent = model.requests.slice(before).map((asked) => asked.body.tools.map((tool) => tool.name))
      assert.equal(sent.length, 5)
      for (const names of sent) assert.deepEqual(names, sent[0])
      assert.ok(sent[0].length <= 40, `${sent[0].length} tools were sent`)
      assert.equal(sent[0].includes('set_marker'), false)

      // What is on the page now: the key, the pad, its stroke over the first half, the marker.
      const call = (name, args = {}) =>
        page.evaluate(([tool, input]) => globalThis.ambientLive.call(tool, input), [name, args])
      const state = await page.evaluate(() => globalThis.ambientLive.state())
      assert.deepEqual([state.playing.scaleLock.rootName, state.playing.scaleLock.scale], ['D', 'minor'])
      const strokes = (await call('list_strokes')).result.strokes.filter((stroke) => stroke.soundId === soundId)
      assert.equal(strokes.length, 1)
      assert.equal(strokes[0].startSec, 0)
      assert.ok(Math.abs(strokes[0].durationSec - half) < 0.01, `${strokes[0].durationSec} is not ${half}`)
      const sound = (await call('get_sound', { soundId })).result
      assert.equal(sound.name, 'Slow glass pad')
      const marker = state.transport.markers.find((entry) => entry.name === 'Pad ends')
      assert.ok(marker && Math.abs(marker.positionSec - half) < 0.01, JSON.stringify(state.transport.markers))
      // Each step shows in the pane as the tool that ran, the one behind use_tool by its own name.
      for (const tool of ['set_play_tools', 'create_sound', 'add_strokes', 'find_tools', 'set_marker']) {
        assert.ok((await page.locator(`[data-tool="${tool}"]`).count()) > 0, `${tool} is not a row of the pane`)
      }
      assert.equal(await page.locator('[data-tool="use_tool"]').count(), 0)
    })

    it('tells an agent where the key came from, and never the key', async () => {
      const outcome = await page.evaluate(() => globalThis.ambientLive.call('set_agent_key', {}))
      assert.equal(outcome.ok, true)
      assert.deepEqual(
        { ...outcome.result, found: undefined },
        {
          desktop: true,
          available: true,
          automatic: true,
          source: 'given',
          found: undefined,
          hint: '…0001',
          passed: [],
          model: 'claude-sonnet-5-5',
        },
      )
    })

    it('asks the model picked in Settings from the next message on, and keeps the pick beside the key', async () => {
      await openSettings()
      const models = page.getByTestId('agent-model-select')
      assert.equal(await models.inputValue(), 'claude-sonnet-5-5')
      assert.deepEqual(await models.locator('option').allTextContents(), ['Sonnet 5.5', 'Opus 5.5', 'Fable 5.1', 'Haiku 4.5'])
      assert.match(await models.getAttribute('data-lm-info'), /Opus 5\.5: more able/)

      await models.selectOption('claude-opus-5-5')
      await page.waitForFunction(() => {
        const select = document.querySelector('[data-testid="agent-model-select"]')
        return select.value === 'claude-opus-5-5' && !select.disabled
      })
      assert.deepEqual(JSON.parse(readFileSync(join(home, '.ambient-live', 'agent.json'), 'utf8')), {
        version: 1,
        automatic: true,
        model: 'claude-opus-5-5',
        key: GIVEN,
      })
      // The key is the same one, and the line above still says so.
      assert.equal(await keyLine().textContent(), 'Using the key you gave · …0001')
      await closeSettings()

      model.replies.push([{ type: 'text', text: 'Opus here, and I can see what was said before.' }])
      await page.getByTestId('agent-input').fill('Who is answering now?')
      await page.getByTestId('agent-send').click()
      await page.getByTestId('agent-said-agent').filter({ hasText: 'Opus here' }).waitFor({ timeout: 20000 })
      const asked = model.requests.at(-1)
      assert.equal(asked.body.model, 'claude-opus-5-5')
      assert.equal(asked.key, GIVEN)
      // The conversation under way went with it: the earlier messages are all there.
      assert.match(asked.body.messages[0].content, /^What is on the timeline\?/)
      assert.ok(asked.body.messages.length > 3)
    })

    it('lets an agent pick the model too, and asks each model in the way it takes', async () => {
      const picked = await page.evaluate(() => globalThis.ambientLive.call('set_agent_model', { model: 'claude-haiku-4-5' }))
      assert.equal(picked.ok, true)
      assert.deepEqual(
        [picked.result.model, picked.result.modelFrom, picked.result.models.map((offered) => offered.id)],
        ['claude-haiku-4-5', 'chosen', ['claude-sonnet-5-5', 'claude-opus-5-5', 'claude-fable-5-1', 'claude-haiku-4-5']],
      )

      // Opus was asked to think for itself; Haiku is asked plainly.
      assert.equal(model.requests.at(-1).body.thinking?.type, 'adaptive')
      model.replies.push([{ type: 'text', text: 'Haiku, briefly.' }])
      await page.getByTestId('agent-input').fill('And now?')
      await page.getByTestId('agent-send').click()
      await page.getByTestId('agent-said-agent').filter({ hasText: 'Haiku, briefly.' }).waitFor({ timeout: 20000 })
      assert.equal(model.requests.at(-1).body.model, 'claude-haiku-4-5')
      assert.equal(model.requests.at(-1).body.thinking, undefined)

      const refused = await page.evaluate(() => globalThis.ambientLive.call('set_agent_model', { model: 'gpt-9' }))
      assert.equal(refused.ok, false)

      // Back to the one the app asks by itself: nothing of a pick is kept.
      const back = await page.evaluate(() => globalThis.ambientLive.call('set_agent_model', { model: 'claude-sonnet-5-5' }))
      assert.deepEqual([back.result.model, back.result.modelFrom], ['claude-sonnet-5-5', 'default'])
      assert.equal(JSON.parse(readFileSync(join(home, '.ambient-live', 'agent.json'), 'utf8')).model, undefined)
      await openSettings()
      assert.equal(await page.getByTestId('agent-model-select').inputValue(), 'claude-sonnet-5-5')
      await closeSettings()
    })

    it('forgets the given key when asked, and the window says there is none again', async () => {
      await openSettings()
      await page.getByTestId('agent-key-forget').click()
      await keyLine().filter({ hasText: 'No API key found on this computer.' }).waitFor()
      assert.deepEqual(JSON.parse(readFileSync(join(home, '.ambient-live', 'agent.json'), 'utf8')), {
        version: 1,
        automatic: true,
      })
      await closeSettings()
      await page.getByTestId('agent-no-key').first().waitFor()
      assert.equal(await page.getByTestId('agent-input').isDisabled(), true)
    })

    it('finds the key the person’s shell exports, as an app opened from the Finder has to', async () => {
      // What ~/.zshrc is to zsh: the file a login bash reads.
      writeFileSync(join(home, '.bash_profile'), `export ANTHROPIC_API_KEY=${FROM_SHELL}\n`)
      await openSettings()
      await page.getByTestId('agent-key-look').click()
      await keyLine().filter({ hasText: 'Using ANTHROPIC_API_KEY from your shell · …0002' }).waitFor({ timeout: 20000 })
      assert.equal(await keyLine().getAttribute('data-source'), 'shell')
      await closeSettings()

      model.replies.push([{ type: 'text', text: 'Still here.' }])
      await page.getByTestId('agent-input').fill('Are you there?')
      await page.getByTestId('agent-send').click()
      await page.getByTestId('agent-said-agent').filter({ hasText: 'Still here.' }).waitFor({ timeout: 20000 })
      assert.equal(model.requests.at(-1).key, FROM_SHELL)
    })

    it('stops looking when it is switched off, and remembers that', async () => {
      await openSettings()
      await page.getByTestId('agent-key-off').click()
      await keyLine().filter({ hasText: 'Not looking, and no key given.' }).waitFor()
      assert.equal(await page.getByTestId('agent-key-look').count(), 0)
      assert.equal(JSON.parse(readFileSync(join(home, '.ambient-live', 'agent.json'), 'utf8')).automatic, false)
      await closeSettings()
      await page.getByTestId('agent-no-key').filter({ hasText: 'Agent key in Settings is off' }).waitFor()

      // An agent can switch it back on, as the person can.
      const outcome = await page.evaluate(() => globalThis.ambientLive.call('set_agent_key', { automatic: true }))
      assert.equal(outcome.ok, true)
      assert.equal(outcome.result.source, 'shell')
      await page.getByTestId('agent-unavailable').waitFor({ state: 'detached' })
      assert.equal((await pageHolds()).includes(FROM_SHELL), false)
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

/**
 * The system's Save and Open dialogs, answered by the test: the next one
 * answers with the path given to `pick` (none given: the person closes it),
 * and `shown` says which were asked for and what each started on.
 */
async function standInDialogs(app) {
  await app.evaluate(({ dialog }) => {
    const stand = { answer: null, shown: [] }
    globalThis.standInDialogs = stand
    const answer = (kind) => (...given) => {
      stand.shown.push([kind, given.at(-1).defaultPath])
      const picked = stand.answer
      stand.answer = null
      if (!picked) return Promise.resolve({ canceled: true, filePaths: [] })
      return Promise.resolve({ canceled: false, filePath: picked, filePaths: [picked] })
    }
    dialog.showSaveDialog = answer('save')
    dialog.showOpenDialog = answer('open')
  })
  return {
    pick: (path) => app.evaluate((_electron, picked) => void (globalThis.standInDialogs.answer = picked), path),
    shown: () => app.evaluate(() => globalThis.standInDialogs.shown),
  }
}

/** The labels under File in the menu bar, with those under Open Recent. */
const fileMenu = (app) =>
  app.evaluate(({ Menu }) => {
    const file = Menu.getApplicationMenu().items.find((item) => item.label === 'File')
    const labels = (menu) => menu.items.filter((item) => item.type !== 'separator').map((item) => item.label)
    return {
      items: labels(file.submenu),
      recent: labels(file.submenu.items.find((item) => item.label === 'Open Recent').submenu),
      keys: file.submenu.items.map((item) => item.accelerator).filter(Boolean),
    }
  })

/** Picks an item under File, as a click on it does; `recent` picks one under Open Recent. */
const pickFromFileMenu = (app, label, recent = false) =>
  app.evaluate(
    ({ Menu }, [wanted, under]) => {
      let { submenu } = Menu.getApplicationMenu().items.find((item) => item.label === 'File')
      if (under) submenu = submenu.items.find((item) => item.label === 'Open Recent').submenu
      submenu.items.find((item) => item.label === wanted).click()
    },
    [label, recent],
  )

desktopSuite(
  'Ambient Town desktop and a session in a file',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    const MOD = process.platform === 'darwin' ? 'Meta' : 'Control'
    /** A key as the File cell's lines write it. */
    const KEY = process.platform === 'darwin' ? '⌘+' : 'Ctrl+'
    let home
    let music
    let first
    let second
    let app
    let page
    let problems
    let dialogs

    const start = async (args = []) => {
      ;({ app, page, problems } = await launch(home, { AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build') }, args))
      dialogs = await standInDialogs(app)
      await page.getByTestId('save-state').waitFor()
    }
    const call = async (tool, args = {}) => {
      const outcome = await page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
      assert.equal(outcome.ok, true, `${tool}: ${outcome.error}`)
      return outcome.result
    }
    const paint = async (startSec) => {
      const { sounds } = await call('list_sounds', { source: 'factory' })
      await call('add_strokes', { strokes: [{ soundId: sounds[0].soundId, startSec }] })
    }
    const strokes = async () => (await call('get_state')).timeline.strokes
    const named = (name) =>
      page.waitForFunction(
        (wanted) => document.querySelector('[data-testid="save-state"]')?.textContent === wanted,
        name,
      )
    /** Waits until this many dialogs have been asked for. */
    const asked = async (count) => {
      for (let tries = 0; tries < 100 && (await dialogs.shown()).length < count; tries += 1) {
        await new Promise((done) => setTimeout(done, 50))
      }
      assert.equal((await dialogs.shown()).length, count)
    }
    /** What a session file says of itself: a zip whose first entry, stored as it is, is `session.json`. */
    const manifest = (path) => {
      const bytes = readFileSync(path)
      assert.equal(bytes.readUInt32LE(0), 0x04034b50, 'not a zip')
      const name = 30 + bytes.readUInt16LE(26)
      assert.equal(bytes.subarray(30, name).toString(), 'session.json')
      const from = name + bytes.readUInt16LE(28)
      return JSON.parse(bytes.subarray(from, from + bytes.readUInt32LE(18)).toString('utf8'))
    }

    const savedStarts = (path) => manifest(path).score.tracks
      .filter((track) => track.kind === 'audio')
      .flatMap((track) => track.clips.map((clip) => clip.startSec))
      .sort((a, b) => a - b)

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      music = join(home, 'Music')
      mkdirSync(music)
      first = join(music, 'Rain study.ambient')
      second = join(music, 'Rain, longer.ambient')
      await start()
    })

    after(async () => {
      await app?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('has a File menu whose items carry no keys of their own, and a session that is in no file yet', async () => {
      assert.deepEqual(await fileMenu(app), {
        items: ['New Session', 'Open…', 'Open Recent', 'Save', 'Save As…'],
        recent: ['No Recent Sessions'],
        keys: [],
      })
      assert.equal(await page.getByTestId('save-state').textContent(), 'Untitled')
      assert.deepEqual((await call('get_state')).session, { account: null, saved: null, unsavedChanges: false })
    })

    it('asks where at the first save, and writes the session there', async (t) => {
      await paint(0)
      // The dialog closed: nothing is written, and the session is still in no file.
      await page.keyboard.press(`${MOD}+s`)
      await asked(1)
      // "Saving…" stands there until the closed dialog has answered.
      await named('Untitled')
      assert.equal((await call('get_state')).session.unsavedChanges, true)
      assert.deepEqual(readdirSync(music), [])

      await dialogs.pick(first)
      await page.keyboard.press(`${MOD}+s`)
      await named('Rain study')
      const shown = await dialogs.shown()
      assert.equal(shown.length, 2)
      assert.equal(basename(shown[1][1]), 'Untitled.ambient')
      const file = manifest(first)
      assert.equal(file.format, 'ambient-town-session')
      assert.equal(file.name, 'Untitled')
      // The shell sends the recent list separately after the file has been saved.
      await t.waitFor(async () => {
        assert.deepEqual((await call('get_state')).session, {
          account: null,
          saved: { name: 'Rain study', changedSinceSaved: false, file: first },
          unsavedChanges: false,
          recentFiles: [first],
        })
      }, { timeout: 5000 })
      assert.deepEqual((await fileMenu(app)).recent, ['Rain study'])
    })

    it('saves over its file with one press and no dialog', async () => {
      await paint(8)
      await page.getByLabel('edited').waitFor()
      // The top bar has one File cell; Save is a line of it.
      await page.getByTestId('session-menu').click()
      assert.deepEqual(await page.getByTestId('session-menu-lines').locator('button').allTextContents(), [
        `New session${KEY}N`,
        `Open…${KEY}O`,
        'Rain study',
        `Save${KEY}S`,
        `Save As…${KEY}Shift+S`,
      ])
      await page.getByTestId('session-save').click()
      await page.getByLabel('edited').waitFor({ state: 'detached' })
      await page.getByTestId('session-menu-lines').waitFor({ state: 'detached' })
      assert.equal((await dialogs.shown()).length, 2)
      assert.deepEqual(savedStarts(first), [0, 8])
      // Nothing was left beside it.
      assert.deepEqual(readdirSync(music), ['Rain study.ambient'])
    })

    it('saves as another file from the menu, beside the first, and is on that one', async () => {
      await paint(16)
      await dialogs.pick(second)
      await pickFromFileMenu(app, 'Save As…')
      await named('Rain, longer')
      const shown = await dialogs.shown()
      // The dialog started beside the session's own file, on its own name.
      assert.deepEqual(shown[2], ['save', first])
      assert.equal((await call('get_state')).session.saved.file, second)
      assert.deepEqual((await fileMenu(app)).recent, ['Rain, longer', 'Rain study'])
      assert.equal(await strokes(), 3)
    })

    it('opens a recent file from the menu at once when nothing would be lost', async () => {
      await pickFromFileMenu(app, 'Rain study', true)
      await named('Rain study')
      assert.equal(await strokes(), 2)
      assert.equal((await dialogs.shown()).length, 3)
    })

    it('asks before a file takes the place of changes saved nowhere, and opens the one picked', async () => {
      await paint(24)
      await page.getByLabel('edited').waitFor()
      await page.keyboard.press(`${MOD}+o`)
      await page.getByTestId('open-file-ask').waitFor()
      // Not yet: the dialog waits for the answer.
      assert.equal((await dialogs.shown()).length, 3)
      await dialogs.pick(second)
      await page.getByTestId('open-file-confirm').click()
      await named('Rain, longer')
      assert.equal(await strokes(), 3)
      assert.deepEqual((await dialogs.shown())[3], ['open', music])
    })

    it('says so when the file picked is not a session, and stays where it was', async () => {
      const notes = join(music, 'notes.ambient')
      writeFileSync(notes, 'not a session at all')
      await dialogs.pick(notes)
      await page.keyboard.press(`${MOD}+o`)
      await page.getByTestId('session-error').waitFor()
      assert.match(await page.getByTestId('session-error').textContent(), /^This file is not an Ambient Town session/)
      assert.equal(await page.getByTestId('save-state').textContent(), 'Rain, longer')
      assert.equal(await strokes(), 3)
    })

    it('is on its file again when the app is started again, and saves over it without asking', async () => {
      await app.close()
      await start()
      await named('Rain, longer')
      assert.equal(await strokes(), 3)
      assert.equal((await call('get_state')).session.saved.file, second)
      await paint(32)
      // The arrangement keeps the stroke inside the loop; save what the page actually played.
      const { strokes: painted } = await call('list_strokes')
      assert.equal(painted.length, 4)
      await page.keyboard.press(`${MOD}+s`)
      await page.waitForFunction(() => !globalThis.ambientLive.state().session.unsavedChanges)
      assert.deepEqual(await dialogs.shown(), [])
      assert.deepEqual(savedStarts(second), painted.map((stroke) => stroke.startSec).sort((a, b) => a - b))
    })

    it('opens the file it is started with', async () => {
      await app.close()
      await start([first])
      await named('Rain study')
      assert.equal(await strokes(), 2)
      assert.deepEqual(await dialogs.shown(), [])
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

/** A whole number in `width` bytes, the big end first. */
const bigEndian = (value, width) => {
  const bytes = Buffer.alloc(width)
  bytes.writeUIntBE(value >>> 0, 0, width)
  return bytes
}

/** A sine as an AIFF file: 16-bit, one channel, 44.1 kHz, which a Mac writes and Chromium has no reader for. */
function aiffTone(seconds = 0.4) {
  const frames = Math.round(seconds * 44100)
  const samples = Buffer.alloc(frames * 2)
  for (let i = 0; i < frames; i += 1) samples.writeInt16BE(Math.round(Math.sin((i / 44100) * 2 * Math.PI * 330) * 16384), i * 2)
  // 44100 as the 80-bit float an AIFF says its rate in.
  const rate = Buffer.from([0x40, 0x0e, 0xac, 0x44, 0, 0, 0, 0, 0, 0])
  const comm = Buffer.concat([bigEndian(1, 2), bigEndian(frames, 4), bigEndian(16, 2), rate])
  const ssnd = Buffer.concat([bigEndian(0, 4), bigEndian(0, 4), samples])
  const body = Buffer.concat([
    Buffer.from('AIFF'),
    Buffer.from('COMM'),
    bigEndian(comm.length, 4),
    comm,
    Buffer.from('SSND'),
    bigEndian(ssnd.length, 4),
    ssnd,
  ])
  return Buffer.concat([Buffer.from('FORM'), bigEndian(body.length, 4), body])
}

desktopSuite(
  'Ambient Town desktop and a folder of sounds',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    let home
    let folder
    let app
    let page
    let problems
    let dialogs

    const call = (tool, args = {}) =>
      page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
    const open = async () => {
      ;({ app, page, problems } = await launch(home, { AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build') }))
      dialogs = await standInDialogs(app)
      await page.getByTestId('audio-started').waitFor()
    }
    /** The folders under Local as their heads show them: what each is called and how many files it counts. */
    const heads = () =>
      page.getByTestId('local-folder').evaluateAll((sections) =>
        sections.map((section) => [section.getAttribute('aria-label'), section.querySelector('[data-testid=group-count]').textContent]),
      )

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      folder = join(home, 'Music', 'Sounds')
      mkdirSync(folder, { recursive: true })
      // One of each kind the encoders here make, as they are in the checkout.
      cpSync(join(desktop, 'test', 'sounds'), folder, { recursive: true })
      writeFileSync(join(folder, 'tone.aif'), aiffTone())
      writeFileSync(join(folder, 'notes.wav'), 'this is not audio at all')
      // What a Mac leaves beside a file on a drive that is not its own.
      writeFileSync(join(folder, '._tone.mp3'), 'Mac OS X        ')
      writeFileSync(join(folder, 'cover.jpg'), 'not listed')
      await open()
    })

    after(async () => {
      await app?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('adds a folder under Local and lists its audio files, in the order of their names', async () => {
      await page.getByTestId('browser-tab-local').click()
      // The folder that is always there, for voice memos, with none picked yet; nothing is added.
      assert.deepEqual(await heads(), [['Voice memos', '0']])
      assert.equal(await page.getByTestId('add-local-folder').getAttribute('aria-label'), 'Add folder')
      // The shell shows the system's folder panel, which the test answers; a person picks the folder there.
      await dialogs.pick(folder)
      await page.getByTestId('add-local-folder').click()
      // Newly written audio appears once the folder watcher sees that writing has stopped.
      await page.getByTestId('local-folder').filter({ hasText: 'Sounds' }).getByTestId('group-count').filter({ hasText: /^8$/ }).waitFor()
      assert.deepEqual((await dialogs.shown()).at(-1), ['open', home])
      assert.deepEqual(await heads(), [['Voice memos', '0'], ['Sounds', '8']])
      const head = page.locator('[data-testid=local-folder][data-folder=added]').getByTestId('local-folder-fold')
      assert.equal(await head.getAttribute('title'), folder)
      const listed = await call('list_sounds', { source: 'local' })
      assert.deepEqual(
        listed.result.sounds.map((sound) => sound.name),
        ['lossless.m4a', 'notes.wav', 'tone.aif', 'tone.flac', 'tone.m4a', 'tone.mp3', 'tone.ogg', 'tone.opus'],
      )
    })

    it('decodes MP3, AAC in M4A, FLAC, Ogg, Opus and AIFF', async () => {
      const { sounds } = (await call('list_sounds', { source: 'local' })).result
      for (const name of ['tone.mp3', 'tone.m4a', 'tone.flac', 'tone.ogg', 'tone.opus', 'tone.aif']) {
        const heard = await call('get_sound', { soundId: sounds.find((sound) => sound.name === name).soundId, analyze: true })
        assert.equal(heard.ok, true, `${name}: ${heard.error}`)
        // Four tenths of a second of a sine at half scale, whatever it was packed as.
        assert.ok(Math.abs(heard.result.durationSec - 0.4) < 0.1, `${name} is ${heard.result.durationSec} s long`)
        assert.ok(heard.result.level.peakDb > -9 && heard.result.level.peakDb < -3, `${name} peaks at ${heard.result.level.peakDb} dB`)
      }
    })

    it('says on its row why a file cannot be read, and lists it all the same', async () => {
      const { sounds } = (await call('list_sounds', { source: 'local' })).result
      const reasons = {
        'lossless.m4a': 'Apple Lossless (ALAC) cannot be decoded here. AAC in an M4A file can, and so can FLAC.',
        'notes.wav': 'This is not an audio file the app knows, whatever its name says.',
      }
      for (const [name, reason] of Object.entries(reasons)) {
        const heard = await call('get_sound', { soundId: sounds.find((sound) => sound.name === name).soundId, analyze: true })
        assert.equal(heard.ok, false, name)
        assert.ok(heard.error.endsWith(reason), heard.error)
      }
      const rows = page.locator('[data-testid="sample-row"][data-unreadable]')
      await assert.doesNotReject(rows.nth(1).waitFor())
      assert.equal(await rows.count(), 2)
      assert.deepEqual(await rows.getByTestId('sample-unreadable').allTextContents(), ['unreadable', 'unreadable'])
      assert.equal(await rows.first().getAttribute('title'), reasons['lossless.m4a'])
      // The agent reads the same sentence, and the rest of the list is as it was.
      const after = (await call('list_sounds', { source: 'local' })).result.sounds
      assert.deepEqual(
        after.filter((sound) => sound.unreadable).map((sound) => [sound.name, sound.unreadable]),
        Object.entries(reasons),
      )
      assert.equal(after.length, 8)
    })

    it('shows the folders inside a folder as rows that open, and what is in them a step in', async () => {
      mkdirSync(join(folder, 'Drums', 'Deep'), { recursive: true })
      copyFileSync(join(folder, 'tone.flac'), join(folder, 'Drums', 'kick.flac'))
      copyFileSync(join(folder, 'tone.flac'), join(folder, 'Drums', 'Deep', 'sub.flac'))
      // The shell watches the folder: what turns up in it is listed by itself.
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-subfolder]').length === 1)
      assert.deepEqual(await heads(), [['Voice memos', '0'], ['Sounds', '10']])
      assert.equal(await page.getByTestId('local-subfolder').textContent(), 'Drums2')
      // Shut until it is pressed: its files are not rows yet, and the agent names each by its place under the folder.
      assert.equal(await page.getByTestId('sample-row').count(), 8)
      const { sounds } = (await call('list_sounds', { source: 'local' })).result
      assert.deepEqual(sounds.slice(0, 3).map((sound) => sound.name), ['Drums/Deep/sub.flac', 'Drums/kick.flac', 'lossless.m4a'])

      await page.getByTestId('local-subfolder-fold').click()
      assert.deepEqual(await page.getByTestId('local-subfolder').allTextContents(), ['Drums2', 'Deep1'])
      assert.equal(await page.getByTestId('sample-row').count(), 9)
      const kick = page.getByTestId('sample-row').filter({ hasText: 'kick.flac' })
      assert.equal(await kick.locator('[data-depth]').getAttribute('data-depth'), '1')
      assert.equal(await kick.locator('[data-depth]').textContent(), 'kick.flac')
      const heard = await call('get_sound', { soundId: sounds[1].soundId, analyze: true })
      assert.equal(heard.ok, true, heard.error)
    })

    it('tells the agent which folders are listed, and where each is', async () => {
      const { folders, kept } = (await call('list_local_folders')).result
      assert.equal(kept, true)
      assert.equal(folders.length, 2)
      assert.deepEqual({ ...folders[0] }, { folderId: 'memos', kind: 'voice memos', name: null, files: 0, note: folders[0].note })
      assert.match(folders[1].folderId, /^[0-9a-f]{12}$/)
      assert.deepEqual({ ...folders[1], folderId: '' }, { folderId: '', kind: 'added', name: 'Sounds', path: folder, files: 10 })
    })

    it('has the folder again on the next launch, with nothing picked again, and a stroke painted with one of its files', async () => {
      const { sounds } = (await call('list_sounds', { source: 'local' })).result
      const tone = sounds.find((sound) => sound.name === 'tone.flac')
      assert.equal((await call('add_strokes', { strokes: [{ soundId: tone.soundId, startSec: 0 }] })).ok, true)
      // The save is written a moment after the change.
      await page.waitForTimeout(1000)
      const keptIn = join(await app.evaluate(({ app: shell }) => shell.getPath('userData')), 'local-folders.json')
      await app.close()

      await open()
      await page.getByTestId('browser-tab-local').click()
      await page.getByTestId('local-folder-remove').waitFor()
      assert.deepEqual(await heads(), [['Voice memos', '0'], ['Sounds', '10']])
      // The folder a person opened inside it is open as they left it.
      assert.deepEqual(await page.getByTestId('local-subfolder').allTextContents(), ['Drums2', 'Deep1'])
      // No panel was shown for it this time.
      assert.deepEqual(await dialogs.shown(), [])
      // What is kept of it is where it is, for the person alone to read.
      const kept = JSON.parse(readFileSync(keptIn, 'utf8'))
      assert.deepEqual(kept.folders.map((entry) => entry.folder), [folder])
      if (process.platform !== 'win32') assert.equal(statSync(keptIn).mode & 0o777, 0o600)
      // The stroke painted before is still the file's: its sound is listed under the name the piece knows.
      const { strokes } = (await call('list_strokes')).result
      assert.equal(strokes.length, 1)
      const again = (await call('list_sounds', { source: 'local' })).result.sounds.find((sound) => sound.name === 'tone.flac')
      assert.equal(strokes[0].soundId, again.soundId)
      assert.equal(again.strokes, 1)
    })

    it('takes the folder off the list on its ×, touches nothing in it, and stays without it', async () => {
      const before = readdirSync(folder, { recursive: true }).sort()
      await page.locator('[data-testid=local-folder][data-folder=added]').getByTestId('local-folder-head').hover()
      await page.getByTestId('local-folder-remove').click()
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-folder]').length === 1)
      assert.deepEqual(await heads(), [['Voice memos', '0']])
      assert.deepEqual(readdirSync(folder, { recursive: true }).sort(), before)
      const keptIn = join(await app.evaluate(({ app: shell }) => shell.getPath('userData')), 'local-folders.json')
      assert.deepEqual(JSON.parse(readFileSync(keptIn, 'utf8')), { folders: [] })
      // The stroke stays, silent until the folder is added again.
      assert.equal((await call('list_strokes')).result.strokes.length, 1)
      await app.close()
      await open()
      await page.getByTestId('browser-tab-local').click()
      await page.getByTestId('local-folder-head').waitFor()
      assert.deepEqual(await heads(), [['Voice memos', '0']])
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite(
  'Ambient Town desktop and the colours a Mac tags files with',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    let home
    let folder
    let stand
    let app
    let page
    let problems
    let dialogs

    const call = (tool, args = {}) =>
      page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
    /** Each file's row as it shows its tags: its name, the colours of its dots, and what the dots say. */
    const rows = () =>
      page.getByTestId('sample-row').evaluateAll((listed) =>
        listed.map((row) => {
          const tags = row.querySelector('[data-testid=sample-tags]')
          return [
            // In the tree a name is its last part, marked with how deep it stands; in one list it is the whole name.
            row.querySelector('.al-row__name').textContent,
            tags ? [...tags.querySelectorAll('.al-filetag')].map((dot) => dot.getAttribute('data-colour')) : [],
            tags ? tags.getAttribute('aria-label') : null,
          ]
        }),
      )
    /** The colour chips over the list: each colour and how many files have it. */
    const chips = () =>
      page.locator('[data-testid=local-tags] [data-testid^=local-tag-]').evaluateAll((listed) =>
        listed.map((chip) => [chip.getAttribute('data-testid').slice('local-tag-'.length), chip.getAttribute('aria-pressed')]),
      )

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      folder = join(home, 'Music', 'Sounds')
      mkdirSync(join(folder, 'Takes'), { recursive: true })
      const tone = join(desktop, 'test', 'sounds', 'tone.flac')
      for (const name of ['Bell.flac', 'Kick.flac', 'Pad.flac', 'Takes/Creek.flac']) copyFileSync(tone, join(folder, name))
      // No Mac here: what stands in for its `xattr` answers from files of its own, outside the folder of sounds.
      mkdirSync(join(home, 'tags'))
      stand = standInXattr(join(home, 'tags'))
      stand.tag('Kick.flac', ['Red\n6'])
      stand.tag('Pad.flac', ['Keepers\n4', 'Green\n2', 'Work'])
      stand.tag('Creek.flac', ['Red\n6', 'Orange\n7', 'Yellow\n5', 'Purple\n3'])
      ;({ app, page, problems } = await launch(home, {
        AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
        AMBIENT_LIVE_FILE_TAGS: stand.xattr,
      }))
      dialogs = await standInDialogs(app)
      await page.getByTestId('audio-started').waitFor()
    })

    after(async () => {
      await app?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('shows a dot on a file\'s row for each colour it is tagged with, and says the tags by name', async () => {
      await page.getByTestId('browser-tab-local').click()
      await dialogs.pick(folder)
      await page.getByTestId('add-local-folder').click()
      await page.getByTestId('local-subfolder-fold').click()
      // The files are listed first and their tags read behind the list.
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=sample-tags]').length === 3)
      assert.deepEqual(await rows(), [
        // A file with more colours than a row has room for shows the ones given last; its title names them all.
        ['Creek.flac', ['orange', 'yellow', 'purple'], 'Tagged Red, Orange, Yellow, Purple'],
        ['Bell.flac', [], null],
        ['Kick.flac', ['red'], 'Tagged Red'],
        // A tag a person named is said by that name, and one with no colour has no dot.
        ['Pad.flac', ['blue', 'green'], 'Tagged Keepers, Green, Work'],
      ])
      assert.equal(await page.getByTestId('sample-tags').nth(2).getAttribute('title'), 'Tagged on this Mac: Keepers, Green, Work')
    })

    it('narrows the list to one colour on its chip, across the folders, and back on a second press', async () => {
      // The colours the listed files have, in the order the Mac lists them; none pressed.
      assert.deepEqual(await chips(), [
        ['red', 'false'],
        ['orange', 'false'],
        ['yellow', 'false'],
        ['green', 'false'],
        ['blue', 'false'],
        ['purple', 'false'],
      ])
      await page.getByTestId('local-tag-red').click()
      assert.equal(await page.getByTestId('local-tag-red').getAttribute('aria-pressed'), 'true')
      // One list of the files with that colour, each under the name the piece knows it by: the folders are not drawn.
      assert.equal(await page.getByTestId('local-subfolder').count(), 0)
      assert.deepEqual((await rows()).map(([name]) => name), ['Takes/Creek.flac', 'Kick.flac'])
      await page.getByTestId('local-tag-red').click()
      assert.equal(await page.getByTestId('local-subfolder').count(), 1)
      assert.equal(await page.getByTestId('sample-row').count(), 4)
    })

    it('gives the agent each file\'s tags, and the files of one tag by its colour or its name', async () => {
      const { sounds } = (await call('list_sounds', { source: 'local' })).result
      assert.deepEqual(
        sounds.map((sound) => [sound.name, sound.tags ?? null]),
        [
          ['Takes/Creek.flac', [{ name: 'Red', colour: 'red' }, { name: 'Orange', colour: 'orange' }, { name: 'Yellow', colour: 'yellow' }, { name: 'Purple', colour: 'purple' }]],
          ['Bell.flac', null],
          ['Kick.flac', [{ name: 'Red', colour: 'red' }]],
          ['Pad.flac', [{ name: 'Keepers', colour: 'blue' }, { name: 'Green', colour: 'green' }, { name: 'Work', colour: null }]],
        ],
      )
      const named = async (tag) => (await call('list_sounds', { source: 'local', tag })).result.sounds.map((sound) => sound.name)
      assert.deepEqual(await named('red'), ['Takes/Creek.flac', 'Kick.flac'])
      assert.deepEqual(await named('blue'), ['Pad.flac'])
      assert.deepEqual(await named('keepers'), ['Pad.flac'])
      assert.deepEqual(await named('work'), ['Pad.flac'])
      assert.deepEqual(await named('gray'), [])
    })

    it('shows a tag given while the app is open, and one taken off, when the folder is read again', async () => {
      stand.tag('Bell.flac', ['Gray\n1'])
      stand.tag('Kick.flac')
      // A Mac marks a file as changed when its tags are: the stand-in does that here.
      for (const name of ['Bell.flac', 'Kick.flac']) chmodSync(join(folder, name), 0o644)
      assert.equal((await call('list_local_folders', { lookAgain: true })).ok, true)
      await page.waitForFunction(() => {
        const tagged = [...document.querySelectorAll('[data-testid=sample-row]')].filter((row) => row.querySelector('[data-testid=sample-tags]'))
        return tagged.length === 3 && tagged.some((row) => row.textContent.includes('Bell.flac'))
      })
      assert.deepEqual((await rows()).map(([name, dots]) => [name, dots]), [
        ['Creek.flac', ['orange', 'yellow', 'purple']],
        ['Bell.flac', ['gray']],
        ['Kick.flac', []],
        ['Pad.flac', ['blue', 'green']],
      ])
      assert.deepEqual((await chips()).map(([colour]) => colour), ['red', 'orange', 'yellow', 'green', 'blue', 'purple', 'gray'])
    })

    it('only ever read a tag, and left every file as it was', () => {
      // Every asking of the stand-in was to print the one attribute tags are kept in.
      const asked = readFileSync(stand.asked, 'utf8').trim().split('\n')
      assert.ok(asked.length >= 4, asked.join('\n'))
      for (const line of asked) assert.match(line, /^-px com\.apple\.metadata:_kMDItemUserTags \//, line)
      const tone = readFileSync(join(desktop, 'test', 'sounds', 'tone.flac'))
      for (const name of ['Bell.flac', 'Kick.flac', 'Pad.flac', 'Takes/Creek.flac']) assert.ok(readFileSync(join(folder, name)).equals(tone), name)
      assert.deepEqual(readdirSync(folder, { recursive: true }).sort(), ['Bell.flac', 'Kick.flac', 'Pad.flac', 'Takes', 'Takes/Creek.flac'])
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite(
  'Ambient Town desktop and two files of one name',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    let home
    let app
    let page
    let problems
    let dialogs
    /** The two folders, each with a `Kick.aif`: the first's is 0.4 s long and the second's 0.8 s. A third, added late, has one of 1.2 s. */
    let one
    let two
    let three

    const call = (tool, args = {}) =>
      page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
    const open = async () => {
      ;({ app, page, problems } = await launch(home, { AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build') }))
      dialogs = await standInDialogs(app)
      await page.getByTestId('audio-started').waitFor()
      await page.getByTestId('browser-tab-local').click()
    }
    const add = async (folder, count) => {
      await dialogs.pick(folder)
      await page.getByTestId('add-local-folder').click()
      await page.waitForFunction((wanted) => {
        const folders = [...document.querySelectorAll('[data-testid=local-folder][data-folder=added]')]
        return folders.length === wanted && folders.every((section) => section.querySelector('[data-testid=group-count]').textContent === '1')
      }, count)
    }
    /** How long the audio a sound plays is, as the agent hears it; null for a sound with no file listed. */
    const lengthOf = async (soundId) => {
      const heard = await call('get_sound', { soundId, analyze: true })
      return heard.ok && heard.result.durationSec ? Math.round(heard.result.durationSec * 10) / 10 : null
    }
    /** The length of the sound each stroke plays, by where the stroke starts, once it is what is wanted. */
    const strokesPlay = async (wanted) => {
      let found
      for (let tries = 0; tries < 60; tries += 1) {
        const { strokes } = (await call('list_strokes')).result
        found = {}
        for (const stroke of strokes) found[stroke.startSec] = await lengthOf(stroke.soundId)
        if (JSON.stringify(found) === JSON.stringify(wanted)) break
        await page.waitForTimeout(250)
      }
      assert.deepEqual(found, wanted)
    }
    const localKicks = async () => {
      const { sounds } = (await call('list_sounds', { source: 'local' })).result
      const kicks = []
      for (const sound of sounds) kicks.push({ soundId: sound.soundId, name: sound.name, strokes: sound.strokes, length: await lengthOf(sound.soundId) })
      return kicks
    }
    /** The local sounds the piece is painted with: each one's name, its strokes, and the folder the piece says it is from. */
    const piecesKicks = async () => {
      const { sounds } = (await call('list_sounds', { source: 'local' })).result
      return sounds
        .filter((sound) => sound.strokes > 0)
        .map((sound) => [sound.name, sound.strokes, sound.folder ?? null])
        .sort((a, b) => String(a[2]).localeCompare(String(b[2])))
    }

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      one = join(home, 'Music', 'Pack one')
      two = join(home, 'Music', 'Pack two')
      mkdirSync(one, { recursive: true })
      mkdirSync(two, { recursive: true })
      three = join(home, 'Music', 'Pack three')
      mkdirSync(three, { recursive: true })
      writeFileSync(join(one, 'Kick.aif'), aiffTone(0.4))
      writeFileSync(join(two, 'Kick.aif'), aiffTone(0.8))
      writeFileSync(join(three, 'Kick.aif'), aiffTone(1.2))
      await open()
    })

    after(async () => {
      await app?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('lists the two as two sounds of one name', async () => {
      await add(one, 1)
      await add(two, 2)
      const kicks = await localKicks()
      assert.deepEqual(
        kicks.map(({ name, length }) => [name, length]),
        [
          ['Kick.aif', 0.4],
          ['Kick.aif', 0.8],
        ],
      )
      assert.notEqual(kicks[0].soundId, kicks[1].soundId)
    })

    it('has a piece painted with the second folder\'s file play that file on the next launch, not the first folder\'s of the same name', async () => {
      const long = (await localKicks()).find((kick) => kick.length === 0.8)
      assert.equal((await call('add_strokes', { strokes: [{ soundId: long.soundId, startSec: 0 }] })).ok, true)
      await strokesPlay({ 0: 0.8 })
      // The save is written a moment after the change.
      await page.waitForTimeout(1000)
      await app.close()

      // The piece knows the sound as Kick.aif of Pack two: by the name alone it would be the first folder's file, which is listed first.
      await open()
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-folder][data-folder=added]').length === 2)
      await strokesPlay({ 0: 0.8 })
      const kicks = await localKicks()
      assert.deepEqual(
        kicks.map(({ strokes, length }) => [strokes, length]),
        [
          [0, 0.4],
          [1, 0.8],
        ],
      )
      assert.deepEqual(await piecesKicks(), [['Kick.aif', 1, 'Pack two']])
    })

    it('has each of two sounds of one name play its own file again, and the piece say which folder each is from', async () => {
      const short = (await localKicks()).find((kick) => kick.length === 0.4)
      assert.equal((await call('add_strokes', { strokes: [{ soundId: short.soundId, startSec: 2 }] })).ok, true)
      await strokesPlay({ 0: 0.8, 2: 0.4 })
      await page.waitForTimeout(1000)
      await app.close()

      await open()
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-folder][data-folder=added]').length === 2)
      await strokesPlay({ 0: 0.8, 2: 0.4 })
      assert.deepEqual(await piecesKicks(), [
        ['Kick.aif', 1, 'Pack one'],
        ['Kick.aif', 1, 'Pack two'],
      ])
    })

    it('has each play its own file still when the folders stand in another order than they were painted in', async () => {
      // The first folder is taken off the list. The one file of the name left is the second folder's, which is its own sound:
      // the first folder's sound has no file to stand in for it.
      assert.equal((await call('remove_local_folder', { folder: 'Pack one' })).ok, true)
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-folder][data-folder=added]').length === 1)
      const { strokes } = (await call('list_strokes')).result
      assert.equal(await lengthOf(strokes.find((stroke) => stroke.startSec === 0).soundId), 0.8)
      // The second folder's file is its own sound still; the first folder's sound has no file, and is not that one.
      assert.deepEqual(
        (await localKicks()).map(({ strokes: painted, length }) => [painted, length]),
        [
          [1, 0.8],
          [1, null],
        ],
      )
      // Added again, it stands under the second: by the name alone, and by the order the sounds were given their ids in,
      // each sound would now be the other folder's file.
      await add(one, 2)
      assert.deepEqual(
        (await call('list_local_folders')).result.folders.filter((folder) => folder.kind === 'added').map((folder) => folder.name),
        ['Pack two', 'Pack one'],
      )
      await strokesPlay({ 0: 0.8, 2: 0.4 })
      await page.waitForTimeout(1000)
      await app.close()

      await open()
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-folder][data-folder=added]').length === 2)
      await strokesPlay({ 0: 0.8, 2: 0.4 })
      assert.deepEqual(await piecesKicks(), [
        ['Kick.aif', 1, 'Pack one'],
        ['Kick.aif', 1, 'Pack two'],
      ])
    })

    it('lets a file of its name stand in while a sound’s folder is off the list, and gives the sound back to its own when that is added again', async () => {
      assert.equal((await call('remove_local_folder', { folder: 'Pack two' })).ok, true)
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-folder][data-folder=added]').length === 1)
      // A third folder has a file of the name, which is no sound of the piece: it is the second folder's sound for now.
      await add(three, 2)
      await strokesPlay({ 0: 1.2, 2: 0.4 })
      // The piece goes on saying where the sound was painted from: what stands in is not taken for its own.
      assert.deepEqual(await piecesKicks(), [
        ['Kick.aif', 1, 'Pack one'],
        ['Kick.aif', 1, 'Pack two'],
      ])
      await add(two, 3)
      await strokesPlay({ 0: 0.8, 2: 0.4 })
      // The file that stood in is a sound of its own again, with no strokes.
      assert.deepEqual(
        (await localKicks()).map(({ strokes, length }) => [strokes, length]).sort((a, b) => a[1] - b[1]),
        [
          [1, 0.4],
          [1, 0.8],
          [0, 1.2],
        ],
      )
      // And so on the next launch, with three folders that each hold a file of the name.
      await page.waitForTimeout(1000)
      await app.close()
      await open()
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=local-folder][data-folder=added]').length === 3)
      await strokesPlay({ 0: 0.8, 2: 0.4 })
    })

    it('lets a file of its name stand in while a sound’s folder cannot be read, and gives the sound back when the folder is there again', async () => {
      const aside = join(home, 'Elsewhere')
      cpSync(two, aside, { recursive: true, preserveTimestamps: true })
      rmSync(two, { recursive: true })
      const folders = async () => {
        const answer = await call('list_local_folders', { lookAgain: true })
        assert.equal(answer.ok, true, answer.error)
        return answer.result.folders.filter((folder) => folder.kind === 'added')
      }
      // The second folder stays on the list, with nothing under it and why.
      const gone = (await folders()).find((folder) => folder.name === 'Pack two')
      assert.equal(gone.files, 0)
      assert.match(gone.error, /^The folder is not there now\./)
      // The third folder's file, no sound of the piece, is the second folder's sound for now: it does not fall silent.
      await strokesPlay({ 0: 1.2, 2: 0.4 })
      assert.deepEqual(await piecesKicks(), [
        ['Kick.aif', 1, 'Pack one'],
        ['Kick.aif', 1, 'Pack two'],
      ])

      cpSync(aside, two, { recursive: true, preserveTimestamps: true })
      assert.equal((await folders()).find((folder) => folder.name === 'Pack two').error ?? null, null)
      await strokesPlay({ 0: 0.8, 2: 0.4 })
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite(
  'Ambient Town desktop and a folder it watches',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    // Recordings as a voice recorder leaves them: a name of a date and a code,
    // and in two of the three a title the person gave (test/watched-folder.test.mjs).
    const HUM = '20261001 081500-5E2A91C4.m4a'
    const RAIN = '20261002 193012-0B7D44F1.m4a'
    const BARE = '20261003 070455-9C31A6E0.m4a'
    const NEW = '20261004 221000-77A0C3D2.m4a'
    const made = { [HUM]: '2026-10-01T08:15:00Z', [RAIN]: '2026-10-02T19:30:12Z', [BARE]: '2026-10-03T07:04:55Z' }
    let home
    let folder
    let app
    let page
    let problems
    let dialogs
    let painted

    const call = (tool, args = {}) =>
      page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
    const local = async () => (await call('list_sounds', { source: 'local' })).result.sounds
    const names = async () => (await local()).map((sound) => sound.name)
    /** Waits until the Local list is `wanted`, which the shell brings about in its own time. */
    const listed = async (wanted) => {
      const deadline = Date.now() + 20000
      let got
      for (;;) {
        got = await names()
        if (JSON.stringify(got) === JSON.stringify(wanted) || Date.now() > deadline) break
        await page.waitForTimeout(200)
      }
      assert.deepEqual(got, wanted)
    }
    /** Waits until the Local tab has no row: a painted sound whose file is gone is still the piece's, and the agent's list names it. */
    const noRows = async () => {
      await page.keyboard.press('Escape')
      await page.getByTestId('browser-tab-local').click()
      await page.waitForFunction(() => document.querySelectorAll('[data-testid=sample-row]').length === 0)
    }
    /** The folder that is always there under Local, for voice memos. */
    const memos = () => page.locator('[data-testid=local-folder][data-folder=memos]')
    const settings = async () => {
      if ((await page.getByTestId('settings-panel').count()) === 0) await page.getByTestId('settings-toggle').click()
      // The settings are a window of sections: the voice memos folder is under Files.
      await page.getByTestId('settings-section-files').click()
      await page.getByTestId('watched-folder-status').waitFor()
    }
    const open = async () => {
      // No plug-in host here: the folder is the shell's own work.
      ;({ app, page, problems } = await launch(home, { AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build') }))
      dialogs = await standInDialogs(app)
      await page.getByTestId('audio-started').waitFor()
    }

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      folder = join(home, 'Recordings')
      mkdirSync(folder)
      for (const [name, when] of Object.entries(made)) {
        copyFileSync(join(desktop, 'test', 'recordings', name), join(folder, name))
        utimesSync(join(folder, name), new Date(when), new Date(when))
      }
      // What a recorder keeps beside its recordings, none of it a sound.
      writeFileSync(join(folder, 'CloudRecordings.db'), 'not listed')
      writeFileSync(join(folder, `._${HUM}`), 'Mac OS X        ')
      await open()
    })

    after(async () => {
      await app?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('watches nothing until a folder is picked, and looks into none', async () => {
      await settings()
      const line = page.getByTestId('watched-folder-status')
      await page.waitForFunction(() => document.querySelector('[data-testid=watched-folder-status]')?.textContent !== 'Asking the app…')
      assert.equal(await line.textContent(), 'No folder is watched.')
      assert.equal(await page.getByTestId('watched-folder-stop').count(), 0)
      assert.deepEqual(await names(), [])
      assert.deepEqual((await call('set_watched_folder')).result, {
        desktop: true,
        watching: false,
        note: 'No folder is watched. The person picks one with Choose on Voice memos under Local, or in Settings, Voice memos folder, Choose folder: the system shows its folder panel only to them.',
      })
      assert.equal(existsSync(join(home, '.config', 'ambient-live-desktop', 'watched-folder.json')), false)
    })

    it('leaves things as they were when the folder panel is closed', async () => {
      await page.getByTestId('watched-folder-choose').click()
      await page.waitForFunction(() => !document.querySelector('[data-testid=watched-folder-choose]')?.disabled)
      // The panel started in the home folder: nothing here says where recordings are.
      assert.deepEqual(await dialogs.shown(), [['open', home]])
      assert.equal(await page.getByTestId('watched-folder-status').textContent(), 'No folder is watched.')
      // The settings panel is still up, to press again in.
      assert.equal(await page.getByTestId('settings-panel').count(), 1)
    })

    it('lists the picked folder’s recordings under Local, the newest first, under their titles', async () => {
      await dialogs.pick(folder)
      await page.getByTestId('watched-folder-choose').click()
      await page.getByTestId('watched-folder-stop').waitFor()
      const line = page.getByTestId('watched-folder-status')
      assert.equal(await line.textContent(), 'Watching Recordings · 3 audio files')
      assert.equal(await line.getAttribute('title'), folder)
      await listed([BARE, 'Rain on the roof.m4a', 'Kitchen hum.m4a'])

      // The Local tab has them as rows under Voice memos, the folder that is always there, which says beside its name which folder it is.
      await page.keyboard.press('Escape')
      await page.getByTestId('browser-tab-local').click()
      assert.equal(await memos().getByTestId('local-folder-fold').textContent(), 'Voice memosRecordings')
      assert.equal(await memos().getByTestId('local-folder-fold').getAttribute('title'), folder)
      assert.equal(await memos().getByTestId('group-count').textContent(), '3')
      assert.equal(await page.getByTestId('sample-row').count(), 3)
      assert.match(await page.getByTestId('sample-row').first().textContent(), /20261003 070455-9C31A6E0\.m4a/)
      // No folder was added, and the one that is always there is not one to take off the list.
      assert.equal(await page.getByTestId('local-folder').count(), 1)
      assert.equal(await page.getByTestId('local-folder-remove').count(), 0)
    })

    it('reads a recording where it is, and decodes it', async () => {
      for (const sound of await local()) {
        const heard = await call('get_sound', { soundId: sound.soundId, analyze: true })
        assert.equal(heard.ok, true, `${sound.name}: ${heard.error}`)
        assert.ok(Math.abs(heard.result.durationSec - 0.4) < 0.1, `${sound.name} is ${heard.result.durationSec} s long`)
        assert.ok(heard.result.level.peakDb > -12 && heard.result.level.peakDb < 0, `${sound.name} peaks at ${heard.result.level.peakDb} dB`)
      }
      assert.equal(await page.locator('[data-testid="sample-row"][data-unreadable]').count(), 0)
    })

    it('gives the page a recording by a key, and nothing else of the disk', async () => {
      const answers = await page.evaluate(async () => {
        const status = await globalThis.ambientLiveDesktop.watchedFolder.status()
        const [first] = status.files
        const fetched = async (path) => {
          const response = await fetch(path).catch(() => null)
          return response ? [response.status, response.headers.get('content-type')] : null
        }
        return {
          keys: status.files.map((file) => file.key),
          there: await fetched(`/watched-folder/${first.key}?v=${first.modified}-${first.size}`),
          unknown: await fetched(`/watched-folder/${'0'.repeat(32)}`),
          climbing: await fetched('/watched-folder/..%2F..%2F..%2Fetc%2Fpasswd'),
          named: await fetched('/watched-folder/CloudRecordings.db'),
        }
      })
      for (const key of answers.keys) assert.match(key, /^[0-9a-f]{32}$/)
      assert.deepEqual(answers.there, [200, 'audio/mp4'])
      for (const refused of ['unknown', 'climbing', 'named']) assert.equal(answers[refused]?.[0], 404, refused)
    })

    it('lists a recording made while the app is open, by itself, as the first row', async () => {
      copyFileSync(join(desktop, 'test', 'recordings', RAIN), join(folder, NEW))
      // Its title is the one it was copied with: the later of two with one title says which file it is, and the earlier keeps its name.
      await listed([`Rain on the roof (${NEW.slice(0, -4)}).m4a`, BARE, 'Rain on the roof.m4a', 'Kitchen hum.m4a'])
      assert.equal(await memos().getByTestId('group-count').textContent(), '4')
      assert.equal(await page.getByTestId('sample-row').count(), 4)
    })

    it('paints with a recording, and takes one that was deleted off the list', async () => {
      const hum = (await local()).find((sound) => sound.name === 'Kitchen hum.m4a')
      const stroke = await call('add_strokes', { strokes: [{ soundId: hum.soundId, startSec: 0 }] })
      assert.equal(stroke.ok, true, stroke.error)
      painted = hum.soundId

      rmSync(join(folder, NEW))
      await listed([BARE, 'Rain on the roof.m4a', 'Kitchen hum.m4a'])
      // The recordings still there are the sounds they were.
      assert.equal((await local()).find((sound) => sound.name === 'Kitchen hum.m4a').soundId, painted)
      // The save is written a moment after the change.
      await page.waitForTimeout(1000)
    })

    it('never changes the folder it watches', () => {
      assert.deepEqual(readdirSync(folder).sort(), [`._${HUM}`, HUM, RAIN, BARE, 'CloudRecordings.db'].sort())
      for (const [name, when] of Object.entries(made)) {
        assert.equal(statSync(join(folder, name)).mtimeMs, new Date(when).getTime(), name)
        assert.deepEqual(readFileSync(join(folder, name)), readFileSync(join(desktop, 'test', 'recordings', name)), name)
      }
    })

    it('watches the same folder on the next launch with nothing picked, and the stroke has its sound', async () => {
      await app.close()
      await open()
      await listed([BARE, 'Rain on the roof.m4a', 'Kitchen hum.m4a'])
      assert.deepEqual(await dialogs.shown(), [])
      const hum = (await local()).find((sound) => sound.name === 'Kitchen hum.m4a')
      // The piece knew the recording by its name; it is that sound again, and it reads.
      assert.equal(hum.soundId, painted)
      const strokes = (await call('list_strokes')).result.strokes
      assert.deepEqual(strokes.map((stroke) => stroke.soundId), [painted])
      const heard = await call('get_sound', { soundId: painted, analyze: true })
      assert.equal(heard.ok, true, heard.error)
      // The piece keeps the recording by name, with no place on this disk in it.
      const saved = await page.evaluate(() => globalThis.localStorage.getItem('ambient-live.arrangement'))
      assert.ok(saved.includes('Kitchen hum.m4a'))
      assert.ok(!saved.includes('watched-folder'), 'the saved piece holds no address of the shell’s')
      assert.ok(!saved.includes(folder), 'the saved piece holds no place on the disk')
    })

    it('says so when the folder is gone, and lists it again when it is back', async () => {
      const aside = join(home, 'Elsewhere')
      cpSync(folder, aside, { recursive: true, preserveTimestamps: true })
      rmSync(folder, { recursive: true })
      await noRows()
      assert.equal(await memos().getByTestId('local-folder-line').textContent(), 'The folder is not there now. Its recordings are listed again when it is back.')
      await settings()
      const line = page.getByTestId('watched-folder-status')
      await page.waitForFunction(() => document.querySelector('[data-testid=watched-folder-status]')?.textContent?.startsWith('The folder is not there now.'))
      assert.equal(await line.textContent(), 'The folder is not there now. Its recordings are listed again when it is back.')
      // The stroke stays on the field, silent for now.
      assert.equal((await call('list_strokes')).result.strokes.length, 1)

      cpSync(aside, folder, { recursive: true, preserveTimestamps: true })
      const again = await call('set_watched_folder', { lookAgain: true })
      assert.equal(again.ok, true, again.error)
      assert.deepEqual(again.result, { desktop: true, watching: true, folder: { name: 'Recordings', path: folder }, files: 3 })
      await listed([BARE, 'Rain on the roof.m4a', 'Kitchen hum.m4a'])
      assert.equal((await local()).find((sound) => sound.name === 'Kitchen hum.m4a').soundId, painted)
    })

    it('carries a painted recording in a saved session file, byte for byte, as any local sound', async () => {
      const file = join(home, 'Hum study.ambient')
      await dialogs.pick(file)
      await page.keyboard.press('Escape')
      await page.keyboard.press(`${process.platform === 'darwin' ? 'Meta' : 'Control'}+s`)
      await page.waitForFunction(() => document.querySelector('[data-testid="save-state"]')?.textContent === 'Hum study')
      // A session file is a zip whose first entry, stored as it is, is `session.json`.
      const bytes = readFileSync(file)
      const name = 30 + bytes.readUInt16LE(26)
      assert.equal(bytes.subarray(30, name).toString(), 'session.json')
      const from = name + bytes.readUInt16LE(28)
      const session = JSON.parse(bytes.subarray(from, from + bytes.readUInt32LE(18)).toString('utf8'))
      const recording = readFileSync(join(desktop, 'test', 'recordings', HUM))
      const uid = createHash('sha256').update(recording).digest('hex').slice(0, 32)
      assert.deepEqual(session.files, [
        { sampleId: painted, uid, name: 'Kitchen hum.m4a', file: `audio/files/${uid}.m4a`, type: 'audio/mp4' },
      ])
      assert.ok(bytes.includes(recording), 'the recording is in the file as it was')
      // The score names it as a local sound of that name, and holds no place on this disk.
      const source = session.score.sources.find((entry) => entry.id === String(painted))
      assert.equal(source.meta.local, true)
      assert.equal(source.meta.name, 'Kitchen hum.m4a')
      assert.equal('url' in source, false)
      assert.equal(session.format, 'ambient-town-session')
      assert.ok(!JSON.stringify(session).includes('watched-folder'))
      assert.ok(!JSON.stringify(session).includes(folder))
    })

    it('stops watching on Stop watching, touches nothing in the folder, and stays stopped', async () => {
      await settings()
      await page.getByTestId('watched-folder-stop').click()
      await page.waitForFunction(() => document.querySelector('[data-testid=watched-folder-status]')?.textContent === 'No folder is watched.')
      await noRows()
      // Voice memos is still there under Local, with a folder to be chosen for it.
      assert.equal(await memos().getByTestId('local-folder-choose').count(), 1)
      assert.equal(await memos().getByTestId('local-folder-name').count(), 0)
      assert.equal(await page.getByTestId('watched-folder-stop').count(), 0)
      assert.deepEqual(readdirSync(folder).sort(), [`._${HUM}`, HUM, RAIN, BARE, 'CloudRecordings.db'].sort())
      assert.equal((await call('list_strokes')).result.strokes.length, 1)

      await page.waitForTimeout(1000)
      await app.close()
      await open()
      await settings()
      await page.waitForFunction(() => document.querySelector('[data-testid=watched-folder-status]')?.textContent === 'No folder is watched.')
      await page.keyboard.press('Escape')
      await page.getByTestId('browser-tab-local').click()
      assert.equal(await page.getByTestId('sample-row').count(), 0)
      assert.deepEqual((await call('set_watched_folder')).result.watching, false)
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

/** One frame of text as a server writes it on a socket. None here is too long for a length of two bytes. */
function socketFrame(text) {
  const body = Buffer.from(text)
  const head =
    body.length < 126 ? Buffer.from([0x81, body.length]) : Buffer.from([0x81, 126, body.length >> 8, body.length & 0xff])
  return Buffer.concat([head, body])
}

/** The frames of text in what a page wrote on a socket, masked as a browser sends them, and the bytes of one not whole yet. */
function socketTexts(bytes) {
  const texts = []
  let at = 0
  while (bytes.length - at >= 2) {
    let length = bytes[at + 1] & 0x7f
    let head = 2
    if (length === 126) {
      if (bytes.length - at < 4) break
      length = bytes.readUInt16BE(at + 2)
      head = 4
    }
    if (bytes.length - at < head + 4 + length) break
    const mask = bytes.subarray(at + head, at + head + 4)
    const body = Buffer.from(bytes.subarray(at + head + 4, at + head + 4 + length))
    for (let each = 0; each < body.length; each += 1) body[each] ^= mask[each % 4]
    if ((bytes[at] & 0x0f) === 1) texts.push(body.toString())
    at += head + 4 + length
  }
  return { texts, rest: bytes.subarray(at) }
}

/**
 * The account's server, as much of it as the app asks: one owner who signs in
 * at `/device` for a token, and saved sessions that count their saves and
 * refuse one that started from an older count. `saveElsewhere` is another
 * machine saving a session of the account. And the pieces another person
 * shares with the account, which it lists apart from its own: `share` is that
 * person sharing one of theirs, with the takes their account keeps for it,
 * which are asked for by way of the piece; a save of it keeps the name they
 * gave it; and `endShare` is them ending the share, after which whatever is
 * asked of the piece is refused as a share that ended. And the one API key the
 * account keeps for the agent, of which it says how it ends and never the key.
 * And its cable, as much as a station's socket asks of it: a socket at `/cable`
 * is let in by the token its handshake carries, welcomed, and its subscription
 * confirmed; any other is told it is not signed in. `handshakes` is every one
 * as it arrived: its address, its Origin and its Authorization. And what the
 * account publishes (`published`): a piece announced with a form, its audio
 * counted slice by slice and published at the last byte (of the piece's own
 * file and of the audio beside it, where it was announced with both), and a
 * piece taken down; and its SoundCloud, to which no account is connected.
 */
async function standInAccount({ email, password, name = null }) {
  // What the server says of who is signed in: the address, the name other people see, an id that is not the address, and whether it invites.
  const account = { email, name, id: '4d0f6a2c91e7b358', invites: false }
  const tokens = new Set()
  const sessions = new Map()
  const shared = new Map()
  const asked = []
  const handshakes = []
  const sockets = new Set()
  /** The pieces the account has published, newest first, as the server lists them. */
  const published = []
  /** Every API key the app sent, oldest first, and the one the account keeps now. */
  const keys = []
  let agentKey = null
  let made = 0
  /** The account's library of sounds by id, the exports it keeps by the id the page gave them, and each asking for their audio. */
  const library = new Map()
  const exportsKept = new Map()
  const audioAsked = []
  const sampleRow = ([id, sound]) => ({ id, name: sound.name, url: `/library/${id}/audio` })
  const keptRow = ({ bytes, ...row }) => ({ ...row, bytes_received: bytes.length, url: `/exports/${row.uid}/audio` })
  const keptList = () => ({
    // Newest first, as the server lists them.
    exports: [...exportsKept.values()].reverse().map(keptRow),
    limits: { files: 100, bytes: 5 * 1024 ** 3, file_bytes: 1200 * 1024 ** 2 },
    used: { files: exportsKept.size, bytes: [...exportsKept.values()].reduce((sum, each) => sum + each.bytes.length, 0) },
  })
  /** The fields of a form as it was sent: each one's bytes by its name. */
  const formFields = (raw, type) => {
    const boundary = Buffer.from(`--${/boundary=("?)([^";]+)\1/.exec(type)[2]}`)
    const fields = {}
    for (let at = raw.indexOf(boundary), next; (next = raw.indexOf(boundary, at + boundary.length)) !== -1; at = next) {
      const part = raw.subarray(at + boundary.length + 2, next - 2)
      const head = part.indexOf('\r\n\r\n')
      fields[/name="([^"]+)"/.exec(part.subarray(0, head).toString())[1]] = part.subarray(head + 4)
    }
    return fields
  }
  const summary = (kept) => ({ id: kept.id, name: kept.name, updated_at: kept.updatedAt, revision: kept.revision })
  // Who saved last: the account, from here or another machine of its own, unless the piece is another person's and theirs was the last save.
  const savedBy = (kept) => (kept.by && !kept.mine ? { name: kept.by, you: false } : { name, you: true })
  // A row of the account's own list, and a row of what other people share with it.
  const ownRow = (kept) => ({ ...summary(kept), latest: kept.revision, shared_with: 0, saved_by: savedBy(kept) })
  const sharedRow = (kept) => ({ ...summary(kept), by: kept.by, saved_by: savedBy(kept), opened: kept.opened })
  const keep = (id, sent, revision, among = sessions) => {
    const kept = {
      // What a shared piece has besides: whose it is, its audio, and how its share stands.
      ...among.get(id),
      id,
      name: sent.name,
      score: sent.score,
      made: sent.made ?? [],
      takes: sent.takes ?? [],
      files: sent.files ?? [],
      revision,
      updatedAt: new Date(Date.UTC(2026, 9, 2, 12, 0, revision)).toISOString(),
    }
    among.set(id, kept)
    return kept
  }
  // What the account may hold and what it holds, with the place its pieces are listed at.
  const publishedList = (at) => ({
    pieces: published,
    limits: { pieces: 20, bytes: 250 * 1_048_576, piece_bytes: 60 * 1_048_576 },
    used: { pieces: published.length, bytes: published.reduce((sum, piece) => sum + piece.bytes_received + piece.audio_bytes_received, 0) },
    place: `${at}/square`,
    name: account.name,
  })
  const server = createServer((request, response) => {
    const chunks = []
    request.on('data', (chunk) => chunks.push(chunk))
    request.on('end', () => {
      const raw = Buffer.concat(chunks)
      const body = raw.toString()
      const answer = (status, value) => {
        response.writeHead(status, value === undefined ? {} : { 'Content-Type': 'application/json; charset=utf-8' })
        response.end(value === undefined ? undefined : JSON.stringify(value))
      }
      const { method, url } = request
      asked.push(`${method} ${url}`)
      if (url === '/up') return answer(200, {})
      const sent = body && request.headers['content-type']?.startsWith('application/json') ? JSON.parse(body) : {}
      if (method === 'POST' && url === '/device') {
        if (sent.email_address !== email || sent.password !== password) {
          return answer(401, { error: 'Try another email address or password.' })
        }
        const token = `stand-in-token-${tokens.size + 1}-of-the-test`
        tokens.add(token)
        return answer(201, { account, token })
      }
      const token = /^Bearer (.+)$/.exec(request.headers.authorization ?? '')?.[1]
      if (!tokens.has(token)) return answer(401, { error: 'Sign in to save sessions and open them again.' })
      if (url === '/device') {
        if (method === 'DELETE') return tokens.delete(token), answer(204)
        return answer(200, { account })
      }
      if (method === 'PATCH' && url === '/account') return (account.name = sent.name), answer(200, { account })
      if (url === '/takes') return answer(200, { takes: [] })
      if (url === '/sound_files') return answer(200, { sound_files: [] })
      // A kept file, whole or the part a player asks for.
      const sendAudio = (bytes, type) => {
        audioAsked.push({ url, range: request.headers.range ?? null })
        const range = /^bytes=(\d+)-(\d*)$/.exec(request.headers.range ?? '')
        const head = { 'Content-Type': type, 'Accept-Ranges': 'bytes' }
        if (!range) return response.writeHead(200, { ...head, 'Content-Length': bytes.length }).end(bytes)
        const from = Number(range[1])
        const to = Math.min(range[2] === '' ? Infinity : Number(range[2]), bytes.length - 1)
        return response
          .writeHead(206, { ...head, 'Content-Length': to - from + 1, 'Content-Range': `bytes ${from}-${to}/${bytes.length}` })
          .end(bytes.subarray(from, to + 1))
      }
      // The account's library of sounds: the list, a file added to it as a form, one taken out, and a sound's audio.
      if (url === '/library') {
        if (method !== 'POST') return answer(200, { samples: [...library].map(sampleRow) })
        const form = formFields(raw, request.headers['content-type'])
        const id = library.size + 1
        library.set(id, { name: form.name?.toString() || 'Untitled', type: 'audio/wav', bytes: Buffer.from(form.audio) })
        return answer(201, { sample: sampleRow([id, library.get(id)]), samples: [...library].map(sampleRow) })
      }
      const [, sound, soundAudio] = /^\/library\/(\d+)(\/audio)?$/.exec(url) ?? []
      if (sound && !library.has(Number(sound))) return answer(404, { error: 'That sample is no longer in your library.' })
      if (sound && soundAudio && method === 'GET') return sendAudio(library.get(Number(sound)).bytes, library.get(Number(sound)).type)
      if (sound && !soundAudio && method === 'DELETE') {
        library.delete(Number(sound))
        return answer(200, { samples: [...library].map(sampleRow) })
      }
      // The exports it keeps: the list, one announced, its file a slice at a time, the file back, and one deleted.
      if (url === '/exports') {
        if (method !== 'POST') return answer(200, keptList())
        if (!exportsKept.has(sent.uid)) {
          const { content_type: type, ...row } = sent
          exportsKept.set(sent.uid, { ...row, format: type === 'audio/mpeg' ? 'mp3' : 'wav', status: 'receiving', kept_at: null, bytes: Buffer.alloc(0) })
        }
        return answer(201, keptRow(exportsKept.get(sent.uid)))
      }
      const [, keptUid, part = ''] = /^\/exports\/([A-Za-z0-9_-]+)(\/audio(?:\?offset=\d+)?)?$/.exec(url) ?? []
      const file = exportsKept.get(keptUid)
      if (keptUid && !file) return answer(404, { error: 'That export is no longer kept.' })
      if (file && part === '/audio' && method === 'GET') return sendAudio(file.bytes, file.format === 'mp3' ? 'audio/mpeg' : 'audio/wav')
      if (file && part.startsWith('/audio?offset=') && method === 'PUT') {
        if (Number(part.slice('/audio?offset='.length)) !== file.bytes.length) {
          return answer(409, { error: 'The file is not that far yet.', bytes_received: file.bytes.length })
        }
        file.bytes = Buffer.concat([file.bytes, raw])
        if (file.bytes.length === file.byte_size) Object.assign(file, { status: 'kept', kept_at: new Date(Date.UTC(2026, 9, 8, 21, 30)).toISOString() })
        return answer(200, keptRow(file))
      }
      if (file && part === '' && method === 'DELETE') {
        exportsKept.delete(keptUid)
        return answer(200, keptList())
      }
      const at = `http://${request.headers.host}`
      if (url === '/published') {
        if (method === 'GET') return answer(200, publishedList(at))
        // A piece is announced as a browser's form is: read with the web's own parser.
        return void new Response(raw, { headers: { 'Content-Type': request.headers['content-type'] } }).formData().then((form) => {
          const piece = {
            uid: form.get('uid'),
            kind: form.get('kind'),
            status: 'receiving',
            title: form.get('title'),
            duration: Number(form.get('duration')),
            byte_size: Number(form.get('byte_size')),
            bytes_received: 0,
            // The audio beside a playable piece, where it was announced with one.
            audio_byte_size: form.has('audio_byte_size') ? Number(form.get('audio_byte_size')) : null,
            audio_bytes_received: 0,
            published_at: null,
            published_on: null,
            address: `${at}/square/piece-${published.length + 1}`,
            tags: form.getAll('tags[]'),
            cover: form.get('cover')?.size ?? 0,
          }
          published.unshift(piece)
          answer(201, piece)
        })
      }
      const [, uid, slice, of, offset] = /^\/published\/([^/?]+)(\/(audio|piece)\?offset=(\d+))?$/.exec(url) ?? []
      const piece = published.find((each) => each.uid === uid)
      if (piece && method === 'PUT' && slice) {
        // A piece with audio beside it takes its own file at `/piece` and the audio at `/audio`; any other has the one file, at `/audio`.
        const both = piece.audio_byte_size !== null
        if (of === 'piece' && !both) return answer(404, { error: 'That piece has one file.' })
        const counted = both && of === 'audio' ? 'audio_bytes_received' : 'bytes_received'
        if (Number(offset) !== piece[counted]) return answer(409, { error: 'Not there.', bytes_received: piece[counted] })
        piece[counted] += raw.length
        // Published by the server itself when it has counted the last byte of all there is.
        if (piece.bytes_received === piece.byte_size && (!both || piece.audio_bytes_received === piece.audio_byte_size)) {
          Object.assign(piece, { status: 'published', published_at: '2026-10-08T12:00:00Z', published_on: '8 October 2026' })
        }
        return answer(200, piece)
      }
      if (piece && method === 'DELETE' && !slice) return published.splice(published.indexOf(piece), 1), answer(200, publishedList(at))
      if (method === 'GET' && url === '/soundcloud/connection') {
        return answer(200, { configured: true, setup: null, redirect_uri: `${at}/soundcloud/callback`, draft: false, connection: null, upload: null })
      }
      if (url === '/agent/key') {
        if (method === 'POST') keys.push((agentKey = sent.api_key))
        if (method === 'DELETE') agentKey = null
        const kept = agentKey ? { source: 'account', hint: `…${agentKey.slice(-4)}` } : { source: null, hint: null }
        return answer(method === 'POST' ? 201 : 200, { available: agentKey !== null, model: 'claude-test', key: kept })
      }
      if (url === '/arrangements') {
        if (method === 'POST') return answer(201, summary(keep((made += 1), sent, 0)))
        return answer(200, {
          arrangements: [...sessions.values()].map(ownRow),
          shared: [...shared.values()].filter((kept) => !kept.ended).map(sharedRow),
          account: account.id,
        })
      }
      // A saved session, and what comes after it in the address: nothing, or its audio.
      const [, number, rest = ''] = /^\/arrangements\/(\d+)(\/.*)?$/.exec(url) ?? []
      const theirs = shared.get(Number(number))
      // Whatever is asked of a piece that is shared no longer is answered the same.
      if (theirs?.ended) return answer(403, { error: 'This piece is no longer shared with you.', share: 'ended' })
      const kept = theirs ?? sessions.get(Number(number))
      if (!kept) return answer(404, { error: 'That saved session is no longer there.', account: account.id })
      // Its audio is asked for by way of it: the takes its owner's account keeps for it, and no audio files.
      const audio = kept.audio ?? {}
      if (method === 'GET' && rest === '/takes') return answer(200, { takes: Object.keys(audio) })
      if (method === 'GET' && rest === '/sound_files') return answer(200, { sound_files: [] })
      const take = method === 'GET' ? audio[/^\/takes\/([^/]+)$/.exec(rest)?.[1]] : undefined
      if (take) return response.writeHead(200, { 'Content-Type': 'audio/wav' }).end(take)
      if (rest) return answer(404, { error: 'Not here.' })
      if (method === 'GET') {
        // Opened by the person it is shared with, from here on.
        if (theirs) theirs.opened = true
        return answer(200, { ...summary(kept), score: kept.score, made: kept.made, takes: kept.takes, files: kept.files })
      }
      if (method === 'PATCH') {
        // A save of someone else's piece has to say which save it started from.
        if (theirs && !Number.isInteger(sent.revision)) {
          return answer(422, { error: 'A save of a piece that is shared with you says which save it started from.' })
        }
        // Whoever saves it has it open, whatever becomes of the save.
        if (theirs) theirs.opened = true
        if (typeof sent.revision === 'number' && sent.revision !== kept.revision) {
          return answer(409, {
            error: 'This session was saved from somewhere else since it was opened here.',
            current: { ...summary(kept), saved_by: savedBy(kept) },
          })
        }
        if (!theirs) return answer(200, summary(keep(kept.id, { ...kept, ...sent }, kept.revision + 1)))
        // It stays its owner's, under the name they gave it, and the last save is the account's.
        const saved = keep(kept.id, { ...kept, ...sent, name: kept.name }, kept.revision + 1, shared)
        saved.mine = true
        return answer(200, summary(saved))
      }
      return answer(404, { error: 'Not here.' })
    })
  })
  server.on('upgrade', (request, socket) => {
    const { origin, authorization } = request.headers
    handshakes.push({ url: request.url, origin, authorization })
    sockets.add(socket)
    socket.on('close', () => sockets.delete(socket))
    socket.on('error', () => {})
    const accept = createHash('sha1')
      .update(`${request.headers['sec-websocket-key']}258EAFA5-E914-47DA-95CA-C5AB0DC85B11`)
      .digest('base64')
    const [protocol] = (request.headers['sec-websocket-protocol'] ?? '').split(',')
    socket.write(
      [
        'HTTP/1.1 101 Switching Protocols',
        'Upgrade: websocket',
        'Connection: Upgrade',
        `Sec-WebSocket-Accept: ${accept}`,
        ...(protocol ? [`Sec-WebSocket-Protocol: ${protocol.trim()}`] : []),
        '',
        '',
      ].join('\r\n'),
    )
    const say = (frame) => socket.write(socketFrame(JSON.stringify(frame)))
    if (request.url !== '/cable' || !tokens.has(/^Bearer (.+)$/.exec(authorization ?? '')?.[1])) {
      say({ type: 'disconnect', reason: 'unauthorized', reconnect: false })
      socket.end(Buffer.from([0x88, 0]))
      return
    }
    say({ type: 'welcome' })
    let unread = Buffer.alloc(0)
    socket.on('data', (chunk) => {
      const { texts, rest } = socketTexts(Buffer.concat([unread, chunk]))
      unread = rest
      for (const text of texts) {
        const { command, identifier } = JSON.parse(text)
        if (command === 'subscribe') say({ identifier, type: 'confirm_subscription' })
      }
    })
  })
  await new Promise((done) => server.listen(0, '127.0.0.1', done))
  return {
    url: `http://127.0.0.1:${server.address().port}`,
    host: `127.0.0.1:${server.address().port}`,
    asked,
    tokens,
    sessions,
    shared,
    published,
    keys,
    handshakes,
    id: account.id,
    library,
    kept: exportsKept,
    audioAsked,
    /** A sound that got into the library from another machine, and an export another machine kept. */
    addSound: (soundName, bytes) => void library.set(library.size + 1, { name: soundName, type: 'audio/wav', bytes }),
    keepExport: (row, bytes) =>
      void exportsKept.set(row.uid, { format: 'wav', status: 'kept', byte_size: bytes.length, lufs: null, peak: null, piece: null, ...row, bytes }),
    agentKey: () => agentKey,
    saveElsewhere: (id, score) => keep(id, { ...sessions.get(id), score }, sessions.get(id).revision + 1),
    share({ name, by, score, takes = [], audio = {} }) {
      const id = (made += 1)
      // Its owner has saved it a few times by now: the count it is opened at is not a first save's.
      Object.assign(keep(id, { name, score, takes }, 3, shared), { by, audio, opened: false, ended: false })
      return id
    },
    endShare: (id) => void (shared.get(id).ended = true),
    close() {
      for (const socket of sockets) socket.destroy()
      server.closeAllConnections()
      server.close()
    },
  }
}

desktopSuite(
  'Ambient Town desktop and a session in the account',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    const MOD = process.platform === 'darwin' ? 'Meta' : 'Control'
    const OWNER = { email: 'owner@example.com', password: 'the test’s own password' }
    let home
    let place
    let account
    let app
    let page
    let problems
    let dialogs
    let token

    const call = async (tool, args = {}) => {
      const outcome = await page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
      assert.equal(outcome.ok, true, `${tool}: ${outcome.error}`)
      return outcome.result
    }
    const paint = async (startSec) => {
      const { sounds } = await call('list_sounds', { source: 'factory' })
      await call('add_strokes', { strokes: [{ soundId: sounds[0].soundId, startSec }] })
    }
    const session = () => page.evaluate(() => globalThis.ambientLive.state().session)
    /** Waits until the session is as `check` wants it, and answers it. */
    const sessionIs = async (check, what) => {
      for (let tries = 0; tries < 200; tries += 1) {
        const now = await session()
        if (check(now)) return now
        await new Promise((done) => setTimeout(done, 50))
      }
      assert.fail(`${what}: ${JSON.stringify(await session())}`)
    }
    /** The File cell's lines, as they read, with the cell left open. */
    const lines = async () => {
      if (!(await page.getByTestId('session-menu-lines').isVisible())) await page.getByTestId('session-menu').click()
      return page.getByTestId('session-menu-lines').locator('button').allTextContents()
    }
    /** How many strokes a session file, and a score, hold. */
    const clips = (score) => score.tracks.reduce((count, track) => count + (track.clips?.length ?? 0), 0)
    const inFile = () => {
      const bytes = readFileSync(place)
      const name = 30 + bytes.readUInt16LE(26)
      const from = name + bytes.readUInt16LE(28)
      return clips(JSON.parse(bytes.subarray(from, from + bytes.readUInt32LE(18)).toString('utf8')).score)
    }
    const accountFile = async () =>
      join(await app.evaluate(({ app: shell }) => shell.getPath('userData')), 'account.json')

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      mkdirSync(join(home, 'Music'))
      place = join(home, 'Music', 'Rain study.ambient')
      account = await standInAccount(OWNER)
      ;({ app, page, problems } = await launch(home, {
        AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
        AMBIENT_LIVE_SERVER: account.url,
      }))
      dialogs = await standInDialogs(app)
      await page.getByTestId('save-state').waitFor()
    })

    after(async () => {
      await app?.close()
      account?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('offers the account under File once its server has answered, and in no cell of the bar', async () => {
      await sessionIs((now) => now.canSignIn === true, 'the account was never offered')
      assert.equal(await page.getByTestId('sign-in').count(), 0)
      assert.equal((await lines()).at(-1), `Sign in to ${account.host}…`)
      // Signed out, all it asks is whether the server is there.
      assert.deepEqual([...new Set(account.asked)], ['GET /up'])
    })

    it('has the sign-in in the menu bar’s File menu too, which opens the same form', async () => {
      await page.keyboard.press('Escape')
      const menu = await fileMenu(app)
      assert.deepEqual(menu.items, ['New Session', 'Open…', 'Open Recent', 'Save', 'Save As…', `Sign In to ${account.host}…`])
      assert.deepEqual(menu.keys, [])
      await pickFromFileMenu(app, `Sign In to ${account.host}…`)
      await page.getByTestId('sign-in-email').waitFor()
      await page.keyboard.press('Escape')
      await page.getByTestId('sign-in-email').waitFor({ state: 'detached' })
      // The cell's lines again, as the next test finds them.
      await lines()
    })

    it('says what the server said to a wrong password, and signs in with the right one', async () => {
      await page.getByTestId('session-sign-in').click()
      await page.getByTestId('sign-in-email').fill(OWNER.email)
      await page.getByTestId('sign-in-password').fill('not it')
      await page.getByTestId('sign-in-submit').click()
      assert.equal(await page.getByTestId('sign-in-error').textContent(), 'Try another email address or password.')
      assert.equal(existsSync(await accountFile()) && 'token' in JSON.parse(readFileSync(await accountFile(), 'utf8')), false)

      await page.getByTestId('sign-in-password').fill(OWNER.password)
      await page.getByTestId('sign-in-submit').click()
      await sessionIs((now) => now.account === OWNER.email, 'never signed in')
      assert.deepEqual((await lines()).slice(-3), ['Open from account…', 'Save to account', `Sign out${OWNER.email}`])
      await page.keyboard.press('Escape')
      // The menu bar has what the cell has, from the moment of the sign-in.
      assert.deepEqual((await fileMenu(app)).items.slice(5), ['Open from Account…', 'Save to Account', 'Sign Out'])
    })

    it('keeps the sign-in in a file of the shell’s that only the person can read, and nowhere in the page', async () => {
      const file = await accountFile()
      const kept = JSON.parse(readFileSync(file, 'utf8'))
      ;({ token } = kept)
      assert.deepEqual(kept, { version: 1, server: account.url, seen: true, email: OWNER.email, name: null, id: account.id, invites: false, token })
      assert.ok(account.tokens.has(token))
      if (process.platform !== 'win32') assert.equal(statSync(file).mode & 0o777, 0o600)
      const [inPage, password] = await page.evaluate(
        ([secret, word]) => {
          const all = JSON.stringify({ ...localStorage }) + document.documentElement.outerHTML
          return [all.includes(secret), all.includes(word)]
        },
        [token, OWNER.password],
      )
      assert.deepEqual([inPage, password], [false, false])
      assert.equal(readFileSync(file, 'utf8').includes(OWNER.password), false)
    })

    it('asks the server for sessions and takes on the page’s behalf, and for nothing else', async () => {
      const answers = await page.evaluate(async () => {
        const ask = async (request) => (await globalThis.ambientLiveDesktop.account.request(request)).status
        return [
          await ask({ method: 'GET', path: '/arrangements' }),
          await ask({ method: 'GET', path: '/device' }),
          await ask({ method: 'GET', path: '/session/new' }),
          await ask({ method: 'GET', path: '//elsewhere.example/arrangements' }),
        ]
      })
      assert.deepEqual(answers, [200, 403, 403, 403])
    })

    it('saves a session that is on a file to the account as well, and then both with one Save', async () => {
      await paint(0)
      await dialogs.pick(place)
      await page.keyboard.press(`${MOD}+s`)
      await sessionIs((now) => now.saved?.file === place && !now.unsavedChanges, 'never saved to its file')
      assert.equal(account.sessions.size, 0)

      await lines()
      await page.getByTestId('session-account-save').click()
      await sessionIs((now) => now.saved?.sessionId === 1, 'never saved to the account')
      assert.equal(account.sessions.get(1).name, 'Rain study')
      assert.deepEqual((await lines()).slice(-3), ['Open from account…', 'In your accountin step', `Sign out${OWNER.email}`])
      await page.keyboard.press('Escape')

      await paint(8)
      await page.getByLabel('edited').waitFor()
      await page.keyboard.press(`${MOD}+s`)
      await sessionIs((now) => !now.unsavedChanges && !now.saved.accountBehind, 'never saved')
      assert.equal(inFile(), 2)
      assert.deepEqual([clips(account.sessions.get(1).score), account.sessions.get(1).revision], [2, 1])
    })

    it('says so when the account has a newer save, and opens it into the field and the file', async () => {
      // Another machine painted a third stroke and saved.
      const theirs = structuredClone(account.sessions.get(1).score)
      const track = theirs.tracks.find((each) => each.clips?.length > 0)
      track.clips.push({ ...track.clips.at(-1), id: 'from-elsewhere', start: track.clips.at(-1).start + 4 })
      account.saveElsewhere(1, theirs)

      // The app comes back to the front.
      await page.evaluate(() => void window.dispatchEvent(new Event('focus')))
      await page.getByTestId('session-newer').waitFor()
      assert.deepEqual(await session().then((now) => now.newerInAccount.changesHereWouldBeLost), false)
      assert.equal(await page.getByTestId('session-newer-keep').count(), 0)
      await page.getByTestId('session-newer-open').click()
      await page.getByTestId('session-newer').waitFor({ state: 'detached' })
      await sessionIs((now) => !now.newerInAccount && !now.unsavedChanges, 'never opened')
      assert.equal((await call('list_strokes')).strokes.length, 3)
      assert.equal(inFile(), 3)
      assert.equal((await session()).saved.file, place)
    })

    it('asks which stays when both changed, and saves this one over the other when told to', async () => {
      await paint(16)
      await page.getByLabel('edited').waitFor()
      account.saveElsewhere(1, structuredClone(account.sessions.get(1).score))
      const theirs = account.sessions.get(1).revision

      await page.keyboard.press(`${MOD}+s`)
      await page.getByTestId('session-newer').waitFor()
      // Its file has it; the account was not given it.
      assert.equal(inFile(), 4)
      assert.equal(account.sessions.get(1).revision, theirs)
      assert.equal((await session()).saved.accountBehind, true)
      await page.getByTestId('session-newer-keep').click()
      await page.getByTestId('session-newer').waitFor({ state: 'detached' })
      await sessionIs((now) => !now.newerInAccount && !now.saved.accountBehind, 'never settled')
      assert.deepEqual([clips(account.sessions.get(1).score), account.sessions.get(1).revision], [4, theirs + 1])
    })

    it('saves to the account and lists what it holds from the menu bar, as the cell’s lines do', async () => {
      const before = account.sessions.get(1).revision
      await paint(20)
      await page.getByLabel('edited').waitFor()
      await pickFromFileMenu(app, 'Save to Account')
      await sessionIs((now) => !now.unsavedChanges && !now.saved.accountBehind, 'never saved from the menu bar')
      assert.equal(inFile(), 5)
      assert.deepEqual([clips(account.sessions.get(1).score), account.sessions.get(1).revision], [5, before + 1])

      await pickFromFileMenu(app, 'Open from Account…')
      await page.getByTestId('saved-session-open').waitFor()
      assert.match(await page.getByTestId('saved-session-open').textContent(), /Rain study/)
      await page.keyboard.press('Escape')
      await page.getByTestId('saved-session-open').waitFor({ state: 'detached' })
    })

    it('publishes the exported piece through the account, deletes it again, and says where SoundCloud is connected', async () => {
      // Signing in here reaches what the account publishes too. Both ways out are the Publish page of the
      // top bar's Export panel, which opens on its Export page: the piece is exported first.
      await call('set_account_name', { name: 'Rain Owner' })
      const nextDownload = await catchDownloads(app, home)
      await runExport(page)
      await page.getByTestId('export-file').first().waitFor({ timeout: 120000 })
      readWav(await nextDownload())

      // With no SoundCloud account connected the Publish page is turned to the site's public place.
      await page.getByTestId('export-publish').click()
      assert.equal(await page.getByTestId('publish-unavailable').count(), 0)
      assert.equal(await page.getByTestId('publish-place').getAttribute('href'), `${account.url}/square`)
      assert.match(await page.getByTestId('publish-as').textContent(), /Rain\s+Owner/)
      await page.getByTestId('publish-piece').click()
      const address = page.getByTestId('publish-address')
      for (let tries = 0; tries < 1200 && (await address.count()) === 0; tries += 1) {
        // A file that would clip is asked about first.
        if ((await page.getByTestId('publish-anyway').count()) > 0) await page.getByTestId('publish-anyway').click()
        if ((await page.getByTestId('publish-error').count()) > 0) assert.fail(await page.getByTestId('publish-error').textContent())
        await new Promise((done) => setTimeout(done, 100))
      }
      assert.equal(await address.textContent(), `${account.url}/square/piece-1`)
      // The server has the piece whole: the MP3 written from the export, under the piece's name, with the cover.
      const [piece] = account.published
      assert.deepEqual(
        [account.published.length, piece.kind, piece.status, piece.title, piece.bytes_received],
        [1, 'audio', 'published', 'Rain study', piece.byte_size],
      )
      assert.ok(piece.byte_size > 10000 && piece.cover > 1000, JSON.stringify(piece))
      assert.ok(account.asked.includes('POST /published') && account.asked.includes(`PUT /published/${piece.uid}/audio?offset=0`))
      assert.equal((await call('get_published')).pieces[0].address, `${account.url}/square/piece-1`)

      await page.getByTestId('published-take-down').click()
      await page.getByTestId('published-yes').click()
      await page.getByTestId('published-piece').waitFor({ state: 'detached' })
      assert.deepEqual(account.published, [])

      // As both: one playable piece with the export's MP3 beside it. The piece's own file has an address
      // of its own on the server, which the shell lets through as it does the audio's.
      await page.getByTestId('publish-kind-both').click()
      assert.equal(await page.getByTestId('publish-kind-both').getAttribute('aria-checked'), 'true')
      await page.getByTestId('publish-piece').click()
      for (let tries = 0; tries < 1200 && account.published[0]?.status !== 'published'; tries += 1) {
        if ((await page.getByTestId('publish-anyway').count()) > 0) await page.getByTestId('publish-anyway').click()
        if ((await page.getByTestId('publish-error').count()) > 0) assert.fail(await page.getByTestId('publish-error').textContent())
        await new Promise((done) => setTimeout(done, 100))
      }
      const [both] = account.published
      assert.deepEqual(
        [account.published.length, both.kind, both.status, both.bytes_received, both.audio_bytes_received],
        [1, 'playable', 'published', both.byte_size, both.audio_byte_size],
      )
      assert.ok(both.byte_size > 100 && both.audio_byte_size > 10000, JSON.stringify(both))
      assert.ok(account.asked.includes(`PUT /published/${both.uid}/piece?offset=0`) && account.asked.includes(`PUT /published/${both.uid}/audio?offset=0`))
      await page.getByTestId('published-piece').waitFor()
      const listed = (await call('get_published')).pieces[0]
      assert.deepEqual([listed.kind, listed.audio, listed.bytes], ['playable', true, both.byte_size + both.audio_byte_size])

      await page.getByTestId('published-take-down').click()
      await page.getByTestId('published-yes').click()
      await page.getByTestId('published-piece').waitFor({ state: 'detached' })
      assert.deepEqual(account.published, [])

      // Connecting a SoundCloud account is the site's, in a browser: the app says so and links there.
      await page.getByTestId('destination-soundcloud').click()
      assert.equal(
        await page.getByTestId('soundcloud-connect-elsewhere').textContent(),
        `No SoundCloud account is connected. Connect one on ${account.host} in a browser: sign in there, open Export, turn it to Publish and to SoundCloud, and press Connect. It shows here when you come back.`,
      )
      assert.equal(await page.getByTestId('soundcloud-connect').count(), 0)
      const link = page.getByTestId('soundcloud-site')
      assert.equal(await link.textContent(), `Open ${account.host}`)
      assert.equal(await link.getAttribute('href'), account.url)

      await app.evaluate(({ shell }) => {
        globalThis.openedOutside = []
        shell.openExternal = async (url) => void globalThis.openedOutside.push(url)
      })
      const windows = app.windows().length
      await link.click()
      const opened = () => app.evaluate(() => globalThis.openedOutside)
      for (let tries = 0; tries < 100 && (await opened()).length === 0; tries += 1) {
        await new Promise((done) => setTimeout(done, 50))
      }
      // The shell hands the address to the system as the link has it, whatever a browser would make of it.
      assert.deepEqual((await opened()).map((url) => new URL(url).origin), [account.url])
      // No window of the app's own, and the page is where it was.
      assert.equal(app.windows().length, windows)
      await page.getByTestId('soundcloud-connect-elsewhere').waitFor()
      // Escape shuts the Export panel, and the Publish page goes with it.
      await page.keyboard.press('Escape')
      await page.getByTestId('soundcloud-connect-elsewhere').waitFor({ state: 'detached' })
      await page.getByTestId('export-panel').waitFor({ state: 'detached' })
    })

    it('is still signed in when the app is started again', async () => {
      await app.close()
      ;({ app, page, problems } = await launch(home, {
        AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
        AMBIENT_LIVE_SERVER: account.url,
      }))
      dialogs = await standInDialogs(app)
      await page.getByTestId('save-state').waitFor()
      const now = await sessionIs((each) => each.account === OWNER.email, 'not signed in after a restart')
      assert.deepEqual(now.saved, { sessionId: 1, file: place, name: 'Rain study', changedSinceSaved: false })
    })

    it('signs out under File: the token is gone from the file and no good on the server', async () => {
      await lines()
      await page.getByTestId('session-sign-out').click()
      await sessionIs((now) => now.account === null && now.canSignIn === true, 'never signed out')
      assert.equal('token' in JSON.parse(readFileSync(await accountFile(), 'utf8')), false)
      assert.equal(account.tokens.has(token), false)
      assert.equal((await lines()).at(-1), `Sign in to ${account.host}…`)
      // The session is still on its file.
      assert.equal((await session()).saved.file, place)
      await page.keyboard.press('Escape')
      assert.deepEqual((await fileMenu(app)).items.slice(5), [`Sign In to ${account.host}…`])
    })

    it('signs in again and out again from the menu bar', async () => {
      await pickFromFileMenu(app, `Sign In to ${account.host}…`)
      await page.getByTestId('sign-in-email').fill(OWNER.email)
      await page.getByTestId('sign-in-password').fill(OWNER.password)
      await page.getByTestId('sign-in-submit').click()
      await sessionIs((now) => now.account === OWNER.email, 'never signed in again')
      await page.keyboard.press('Escape')
      const kept = JSON.parse(readFileSync(await accountFile(), 'utf8')).token
      assert.ok(account.tokens.has(kept))

      await pickFromFileMenu(app, 'Sign Out')
      await sessionIs((now) => now.account === null && now.canSignIn === true, 'never signed out from the menu bar')
      assert.equal(account.tokens.has(kept), false)
      assert.deepEqual((await fileMenu(app)).items.slice(5), [`Sign In to ${account.host}…`])
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

/** A sine as a WAV file: 16-bit, one channel, 44.1 kHz, as an account keeps the audio of a recorded take. */
function wavTone(seconds = 0.4) {
  const frames = Math.round(seconds * 44100)
  const head = Buffer.alloc(44)
  head.write('RIFF', 0, 'latin1')
  head.writeUInt32LE(36 + frames * 2, 4)
  head.write('WAVEfmt ', 8, 'latin1')
  // Sixteen bytes say the format: whole numbers, one channel, the rate, and two bytes to a sample.
  head.writeUInt32LE(16, 16)
  head.writeUInt16LE(1, 20)
  head.writeUInt16LE(1, 22)
  head.writeUInt32LE(44100, 24)
  head.writeUInt32LE(44100 * 2, 28)
  head.writeUInt16LE(2, 32)
  head.writeUInt16LE(16, 34)
  head.write('data', 36, 'latin1')
  head.writeUInt32LE(frames * 2, 40)
  const samples = Buffer.alloc(frames * 2)
  for (let i = 0; i < frames; i += 1) samples.writeInt16LE(Math.round(Math.sin((i / 44100) * 2 * Math.PI * 330) * 16384), i * 2)
  return Buffer.concat([head, samples])
}

desktopSuite(
  'Ambient Town desktop and a piece someone else shares',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    const MOD = process.platform === 'darwin' ? 'Meta' : 'Control'
    const MEMBER = { email: 'sam@example.com', password: 'the test’s own password', name: 'Sam' }
    // The recording in the other person's piece, as their save names it. Its audio is in their account.
    const TAKE = {
      sampleId: 3_000_000_001,
      uid: '7c1e5a90-3f2b-4d68-9a17-b0c4d2e6f813',
      name: 'Room',
      durationSec: 0.4,
      channelCount: 1,
      sampleRate: 44100,
      createdAt: Date.UTC(2026, 9, 1, 18, 30),
    }
    let home
    let own
    let place
    let account
    let app
    let page
    let problems
    let dialogs
    let piece

    const start = async () => {
      ;({ app, page, problems } = await launch(home, {
        AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
        AMBIENT_LIVE_SERVER: account.url,
      }))
      dialogs = await standInDialogs(app)
      await page.getByTestId('save-state').waitFor()
    }
    const call = async (tool, args = {}) => {
      const outcome = await page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
      assert.equal(outcome.ok, true, `${tool}: ${outcome.error}`)
      return outcome.result
    }
    /** Paints a stroke of the sound given, or of the first factory sound. */
    const paint = async (startSec, soundId) => {
      const sound = soundId ?? (await call('list_sounds', { source: 'factory' })).sounds[0].soundId
      await call('add_strokes', { strokes: [{ soundId: sound, startSec }] })
    }
    /** Paints a stroke on a session that is saved somewhere, and waits until its name says it has changed. */
    const change = async (startSec, soundId) => {
      await paint(startSec, soundId)
      await page.getByLabel('edited').waitFor()
    }
    /** The takes the app has, as its list of sounds names them. */
    const takes = async () => (await call('list_sounds', { source: 'take' })).sounds
    const session = () => page.evaluate(() => globalThis.ambientLive.state().session)
    /** Waits until the session is as `check` wants it, and answers it. */
    const sessionIs = async (check, what) => {
      for (let tries = 0; tries < 200; tries += 1) {
        const now = await session()
        if (check(now)) return now
        await new Promise((done) => setTimeout(done, 50))
      }
      assert.fail(`${what}: ${JSON.stringify(await session())}`)
    }
    /** The File cell's lines, as they read, with the cell left open. */
    const lines = async () => {
      if (!(await page.getByTestId('session-menu-lines').isVisible())) await page.getByTestId('session-menu').click()
      return page.getByTestId('session-menu-lines').locator('button').allTextContents()
    }
    /** How many strokes a score holds, and the score in a session file. */
    const clips = (score) => score.tracks.reduce((count, track) => count + (track.clips?.length ?? 0), 0)
    const scoreIn = (path) => {
      const bytes = readFileSync(path)
      const name = 30 + bytes.readUInt16LE(26)
      const from = name + bytes.readUInt16LE(28)
      return JSON.parse(bytes.subarray(from, from + bytes.readUInt32LE(18)).toString('utf8')).score
    }
    /** What the app has asked the account since `from` that names a saved session or is for audio. */
    const askedOf = (from) => account.asked.slice(from).filter((line) => /\/arrangements\/\d|takes|sound_files/.test(line))

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      mkdirSync(join(home, 'Music'))
      own = join(home, 'Music', 'Morning.ambient')
      place = join(home, 'Music', 'Evening.ambient')
      account = await standInAccount(MEMBER)
      await start()
    })

    after(async () => {
      await app?.close()
      account?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('lists a piece another person shares under Open from account, and opens it with its recording', async () => {
      // A session of the person's own, on a file. The other person's piece is its score with a stroke more.
      await paint(0)
      await dialogs.pick(own)
      await page.keyboard.press(`${MOD}+s`)
      await sessionIs((now) => now.saved?.file === own && !now.unsavedChanges, 'never saved to a file')
      const score = scoreIn(own)
      const track = score.tracks.find((each) => each.clips?.length > 0)
      track.clips.push({ ...track.clips.at(-1), id: 'from-robin', start: track.clips.at(-1).start + 4 })
      piece = account.share({ name: 'Evening', by: 'Robin', score, takes: [TAKE], audio: { [TAKE.uid]: wavTone() } })

      await sessionIs((now) => now.canSignIn === true, 'the account was never offered')
      await lines()
      await page.getByTestId('session-sign-in').click()
      await page.getByTestId('sign-in-email').fill(MEMBER.email)
      await page.getByTestId('sign-in-password').fill(MEMBER.password)
      await page.getByTestId('sign-in-submit').click()
      await sessionIs((now) => now.account === MEMBER.email, 'never signed in')

      await lines()
      await page.getByTestId('session-account-open').click()
      const row = page.getByTestId('shared-sessions').getByTestId('shared-session')
      await row.waitFor()
      assert.equal(await row.getByTestId('shared-session-open').textContent(), 'Evening')
      assert.match(await row.textContent(), /From Robin · saved .* by Robin · not opened yet$/)
      // It is someone else's: the account's own list has nothing.
      assert.equal(await page.getByTestId('saved-session-open').count(), 0)

      const before = account.asked.length
      await row.getByTestId('shared-session-open').click()
      await page.waitForFunction(() => document.querySelector('[data-testid="save-state"]')?.textContent === 'Evening')
      await sessionIs((now) => !now.unsavedChanges, 'never opened')
      assert.equal((await call('list_strokes')).strokes.length, 2)
      // Its recording is with the piece's owner, so it came by way of the piece: the account's own takes were not asked for it.
      assert.deepEqual(askedOf(before), [`GET /arrangements/${piece}`, `GET /arrangements/${piece}/takes/${TAKE.uid}`])
      assert.deepEqual((await takes()).map((take) => take.name), ['Room'])
      // File says whose it is, where a session of one's own says the account.
      assert.deepEqual((await lines()).slice(-3), ['Open from account…', 'Shared by Robinin step', `Sign out${MEMBER.email}`])
      await page.keyboard.press('Escape')
    })

    it('saves over the other person’s piece with one press, from the save it was opened at, and leaves its name', async () => {
      const opened = account.shared.get(piece).revision
      const [room] = await takes()
      await change(8, room.soundId)
      const before = account.asked.length
      await page.keyboard.press(`${MOD}+s`)
      await sessionIs((now) => !now.unsavedChanges, 'never saved over the piece')
      // Whether its owner's account has the recording is asked of the piece too, and it has.
      assert.deepEqual(askedOf(before), [`GET /arrangements/${piece}/takes`, `PATCH /arrangements/${piece}`])
      const theirs = account.shared.get(piece)
      assert.deepEqual([theirs.name, theirs.revision, clips(theirs.score)], ['Evening', opened + 1, 3])
      assert.deepEqual(theirs.takes.map((take) => take.uid), [TAKE.uid])
      // Nothing went into the person's own account, and no dialog asked where: only the first save of their own session did.
      assert.equal(account.sessions.size, 0)
      assert.equal((await dialogs.shown()).length, 1)
    })

    it('saves it to a file as well, and from then on the file and the piece with one Save', async () => {
      const before = account.shared.get(piece).revision
      await dialogs.pick(place)
      await pickFromFileMenu(app, 'Save As…')
      await sessionIs(
        (now) => now.saved?.file === place && !now.saved.accountBehind && !now.unsavedChanges,
        'never saved to a file',
      )
      // The dialog started on the name its owner gave the piece.
      assert.equal(basename((await dialogs.shown()).at(-1)[1]), 'Evening.ambient')
      assert.equal(account.shared.get(piece).revision, before + 1)

      await change(16)
      await page.keyboard.press(`${MOD}+s`)
      await sessionIs((now) => !now.unsavedChanges && !now.saved.accountBehind, 'never saved')
      const theirs = account.shared.get(piece)
      assert.equal(clips(scoreIn(place)), 4)
      assert.deepEqual([theirs.name, theirs.revision, clips(theirs.score)], ['Evening', before + 2, 4])
      assert.deepEqual((await lines()).slice(-3), ['Open from account…', 'Shared by Robinin step', `Sign out${MEMBER.email}`])
      await page.keyboard.press('Escape')
    })

    it('keeps the piece on its file when the share ends, says whose it was, and asks the account for it no more', async () => {
      const last = account.shared.get(piece).revision
      account.endShare(piece)

      await change(24)
      const before = account.asked.length
      await page.keyboard.press(`${MOD}+s`)
      // The file has the save. The account refused it, in the server's words, and Save opened by itself to say whose the piece was.
      await page.getByTestId('session-error').waitFor()
      assert.equal(await page.getByTestId('session-error').textContent(), 'This piece is no longer shared with you.')
      assert.equal(
        await page.getByTestId('save-session-ended').textContent(),
        'Robin no longer shares “Evening” with you. What is on the field stays as it is. Save keeps it in your own account.',
      )
      assert.equal(clips(scoreIn(place)), 5)
      assert.deepEqual([clips(account.shared.get(piece).score), account.shared.get(piece).revision], [4, last])
      // The one thing asked of the piece was refused.
      assert.deepEqual(askedOf(before), [`GET /arrangements/${piece}/takes`])
      await page.keyboard.press('Escape')
      await page.getByTestId('save-session-ended').waitFor({ state: 'detached' })

      // Still on its file, and in no account: the line under File offers the person's own.
      const now = await session()
      assert.deepEqual([now.saved.file, 'sessionId' in now.saved], [place, false])
      assert.deepEqual((await lines()).slice(-3), ['Open from account…', 'Save to account', `Sign out${MEMBER.email}`])
      await page.keyboard.press('Escape')

      // The next Save writes the file and asks the account nothing of the piece, and puts nothing in the person's own.
      const refused = account.asked.length
      await paint(32)
      await page.keyboard.press(`${MOD}+s`)
      await sessionIs((each) => !each.unsavedChanges, 'never saved to its file')
      assert.equal(clips(scoreIn(place)), 6)
      assert.deepEqual(askedOf(refused), [])
      assert.equal(account.sessions.size, 0)
    })

    it('is on its file alone when the app is started again, and asks nothing of the piece', async () => {
      assert.deepEqual(problems, [])
      const before = account.asked.length
      await app.close()
      await start()
      const now = await sessionIs((each) => each.account === MEMBER.email, 'not signed in after a restart')
      assert.deepEqual([now.saved.file, 'sessionId' in now.saved, now.unsavedChanges], [place, false, false])
      assert.equal((await call('list_strokes')).strokes.length, 6)
      // The app looks at what the account holds when it starts. A moment after that it has asked what it will.
      for (let tries = 0; tries < 200 && !account.asked.slice(before).includes('GET /arrangements'); tries += 1) {
        await new Promise((done) => setTimeout(done, 50))
      }
      assert.ok(account.asked.slice(before).includes('GET /arrangements'), 'the account was never looked at')
      await page.waitForTimeout(500)
      assert.deepEqual(askedOf(before), [])
      // That the share ended was said when it did, and is not said again.
      assert.equal(await page.getByTestId('share-ended-note').count(), 0)
      assert.equal(await page.getByTestId('save-session-form').count(), 0)
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite(
  'Ambient Town desktop and the key its account keeps',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    const GIVEN = 'sk-ant-api03-made-up-for-the-tests-0004'
    const OWNER = { email: 'owner@example.com', password: 'the test’s own password' }
    let model
    let account
    let home
    let app
    let page
    let problems
    let clipboardBefore

    const keyLine = () => page.getByTestId('agent-key-status')
    const accountLine = () => page.getByTestId('agent-key-account')
    const openSettings = async () => {
      if ((await page.getByTestId('settings-panel').count()) === 0) await page.getByTestId('settings-toggle').click()
      // The settings are a window of sections: the key's rows are under Agent.
      await page.getByTestId('settings-section-agent').click()
      await keyLine().waitFor()
    }
    const closeSettings = async () => {
      if ((await page.getByTestId('settings-panel').count()) > 0) await page.keyboard.press('Escape')
      await page.getByTestId('settings-panel').waitFor({ state: 'detached' })
    }
    /** Everything the page holds that a key could have got into. */
    const pageHolds = () =>
      page.evaluate(() => document.documentElement.outerHTML + JSON.stringify({ ...localStorage }))
    const askedForKey = () => account.asked.filter((line) => line.endsWith(' /agent/key'))

    before(async () => {
      model = await standInModel()
      account = await standInAccount(OWNER)
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      ;({ app, page, problems } = await launch(home, { ...keyless(home, model), AMBIENT_LIVE_SERVER: account.url }))
      clipboardBefore = await app.evaluate(({ clipboard }) => clipboard.readText())
      await page.getByTestId('save-state').waitFor()
    })

    after(async () => {
      await app?.evaluate(({ clipboard }, text) => clipboard.writeText(text), clipboardBefore ?? '')
      await app?.close()
      model?.close()
      account?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('says nothing of an account, and asks its server nothing about a key, while nobody is signed in', async () => {
      await openSettings()
      await keyLine().filter({ hasText: 'No API key found on this computer.' }).waitFor({ timeout: 20000 })
      assert.equal(await accountLine().count(), 0)
      assert.equal(await page.getByTestId('agent-key-send').count(), 0)
      assert.deepEqual(askedForKey(), [])
      await closeSettings()
    })

    it('asks what the account keeps once signed in, and has nothing to send while the app has no key', async () => {
      await page.getByTestId('session-menu').click()
      await page.getByTestId('session-sign-in').click()
      await page.getByTestId('sign-in-email').fill(OWNER.email)
      await page.getByTestId('sign-in-password').fill(OWNER.password)
      await page.getByTestId('sign-in-submit').click()
      await page.getByTestId('sign-in-email').waitFor({ state: 'detached' })

      await openSettings()
      await accountLine().filter({ hasText: 'Your account keeps no key.' }).waitFor()
      assert.equal(await page.getByTestId('agent-key-send').isDisabled(), true)
      assert.equal(await page.getByTestId('agent-key-forget-account').count(), 0)
      assert.deepEqual(askedForKey(), ['GET /agent/key'])
    })

    it('gives the account the key that was copied, when the app keeps it', async () => {
      await app.evaluate(({ clipboard }, key) => clipboard.writeText(key), GIVEN)
      await openSettings()
      await page.getByTestId('agent-key-clipboard').click()
      await keyLine().filter({ hasText: 'Using the key you gave · …0004' }).waitFor()
      await accountLine().filter({ hasText: 'Your account keeps a key · …0004' }).waitFor()
      assert.deepEqual(account.keys, [GIVEN])
      assert.deepEqual(askedForKey().slice(1), ['POST /agent/key'])
      // The shell sent it: the page was told how it ends, and nothing more of it.
      assert.equal((await pageHolds()).includes(GIVEN), false)
      const report = await page.evaluate(() => globalThis.ambientLive.call('set_agent_key'))
      assert.deepEqual(report.result.account, { kept: true, hint: '…0004' })
      assert.equal(JSON.stringify(report).includes(GIVEN), false)
    })

    it('has the account forget its key and leaves the app’s own, then sends it again', async () => {
      await openSettings()
      await page.getByTestId('agent-key-forget-account').click()
      await accountLine().filter({ hasText: 'Your account keeps no key.' }).waitFor()
      assert.equal(account.agentKey(), null)
      assert.equal(await keyLine().textContent(), 'Using the key you gave · …0004')
      assert.equal(JSON.parse(readFileSync(join(home, '.ambient-live', 'agent.json'), 'utf8')).key, GIVEN)
      assert.equal(await page.getByTestId('agent-key-forget-account').count(), 0)

      await page.getByTestId('agent-key-send').click()
      await accountLine().filter({ hasText: 'Your account keeps a key · …0004' }).waitFor()
      assert.deepEqual(account.keys, [GIVEN, GIVEN])
      assert.equal(account.agentKey(), GIVEN)
    })

    it('forgets the app’s own key without touching the account’s', async () => {
      await openSettings()
      await page.getByTestId('agent-key-forget').click()
      await keyLine().filter({ hasText: 'No API key found on this computer.' }).waitFor()
      assert.equal(account.agentKey(), GIVEN)
      assert.equal(await accountLine().textContent(), 'Your account keeps a key · …0004')
      assert.equal(await page.getByTestId('agent-key-send').isDisabled(), true)
    })

    it('shows nothing of the account’s key once signed out', async () => {
      await closeSettings()
      await page.getByTestId('session-menu').click()
      await page.getByTestId('session-sign-out').click()
      await page.waitForFunction(() => globalThis.ambientLive.state().session.account === null)
      await openSettings()
      assert.equal(await accountLine().count(), 0)
      assert.equal(await page.getByTestId('agent-key-forget-account').count(), 0)
      // The account still keeps it: signing out is not forgetting.
      assert.equal(account.agentKey(), GIVEN)
      await closeSettings()
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite(
  'Ambient Town desktop and the line to its account’s stations',
  // The shell is given a page of the test's own, and a packaged app loads only the one it carries.
  { skip: packaged ? 'a packaged app loads the page it carries' : false },
  () => {
    const OWNER = { email: 'owner@example.com', password: 'the test’s own password' }
    let home
    let account
    let surroundings
    let app
    let page
    let problems
    let token
    let address

    /** Where the shell says the account's cable is. */
    const cable = () => page.evaluate(() => globalThis.ambientLiveDesktop.account.cable())
    /** Opens a line in the page at `url` as a station does (`station/cable.ts`), kept under `name`. */
    const openLine = (name, url) =>
      page.evaluate(
        ([kept, to]) => {
          globalThis[kept] = new globalThis.stationLine.StationCable({ url: to, station: 'st-desktop' })
          globalThis[kept].open()
        },
        [name, url],
      )
    const lineIs = (name, status) =>
      page.waitForFunction(([kept, wanted]) => globalThis[kept].status === wanted, [name, status], { timeout: 15000 })

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      // The page: nothing of the app but its real line to the stations, as `stationLine`.
      const folder = join(home, 'site')
      mkdirSync(folder)
      await bundle({
        entryPoints: [join(desktop, '..', 'app', 'frontend', 'station', 'cable.ts')],
        bundle: true,
        format: 'iife',
        globalName: 'stationLine',
        outfile: join(folder, 'line.js'),
        logLevel: 'silent',
      })
      writeFileSync(
        join(folder, 'index.html'),
        '<!doctype html><meta charset="utf-8"><title>Ambient Town</title><script src="./line.js"></script>',
      )
      account = await standInAccount(OWNER)
      surroundings = { AMBIENT_LIVE_SITE: folder, AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build') }
      ;({ app, page, problems } = await launch(home, { ...surroundings, AMBIENT_LIVE_SERVER: account.url }))
    })

    after(async () => {
      await app?.close()
      account?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('tells the page of no line to open while nobody is signed in', async () => {
      assert.equal(await cable(), null)
    })

    it('says where the cable is once someone is signed in: at the account’s server, as a socket’s address', async () => {
      const answer = await page.evaluate(
        ([email, password]) => globalThis.ambientLiveDesktop.account.signIn(email, password),
        [OWNER.email, OWNER.password],
      )
      assert.deepEqual(answer, { account: { email: OWNER.email, name: null, id: account.id, invites: false } })
      ;[token] = account.tokens
      address = await cable()
      assert.equal(address, `ws://${account.host}/cable`)
    })

    it('holds the line the page opens itself: the handshake names the app’s origin and carries the sign-in', async () => {
      await openLine('line', address)
      await lineIs('line', 'on')
      assert.deepEqual(account.handshakes, [
        { url: '/cable', origin: 'app://ambient-live', authorization: `Bearer ${token}` },
      ])
    })

    it('hands the page nothing of the token: not in what the shell answers, what the page keeps or a socket it opened', async () => {
      const held = await page.evaluate(async () => {
        const shell = globalThis.ambientLiveDesktop
        // A socket of the page's own to the cable, and the first thing the server says on it.
        const socket = new WebSocket(await shell.account.cable(), ['actioncable-v1-json'])
        const said = await new Promise((done) => socket.addEventListener('message', (event) => done(event.data)))
        socket.close()
        return JSON.stringify([
          shell,
          await shell.account.status(),
          await shell.account.look(),
          await shell.account.cable(),
          { ...localStorage },
          { ...sessionStorage },
          document.cookie,
          document.documentElement.outerHTML,
          performance.getEntries().map((entry) => entry.name),
          [socket.url, socket.protocol, socket.extensions, said],
        ])
      })
      // Let in by the sign-in, and told where: that much the page does hold.
      assert.match(held, /welcome/)
      assert.match(held, /"server":"127\.0\.0\.1:\d+"/)
      assert.equal(held.includes(token), false)
    })

    it('adds the sign-in for no other address, and for no page but the app’s own', async () => {
      account.handshakes.length = 0
      // A socket to `to`, until the server has said its first word on it or closed it: for a page to run.
      const ask = (to) =>
        `new Promise((done) => {
          const socket = new WebSocket(${JSON.stringify(to)})
          for (const said of ['message', 'close']) socket.addEventListener(said, () => done(socket.close()))
        })`
      // The app's own page, asking the same server at other addresses.
      for (const other of [`${address}?x=1`, `${address}/`, `ws://${account.host}/elsewhere`]) {
        await page.evaluate(ask(other))
      }
      // Another window, on a page of the account's own site, asking the cable's very address.
      await app.evaluate(
        async ({ BrowserWindow }, [at, asking]) => {
          const other = new BrowserWindow({ show: false })
          await other.loadURL(at)
          await other.webContents.executeJavaScript(asking)
          other.destroy()
        },
        [`${account.url}/up`, ask(address)],
      )
      assert.deepEqual(account.handshakes, [
        { url: '/cable?x=1', origin: 'app://ambient-live', authorization: undefined },
        { url: '/cable/', origin: 'app://ambient-live', authorization: undefined },
        { url: '/elsewhere', origin: 'app://ambient-live', authorization: undefined },
        { url: '/cable', origin: account.url, authorization: undefined },
      ])
    })

    it('adds nothing once signed out: the page is told of no line, and a socket it opens all the same is turned away', async () => {
      await page.evaluate(() => globalThis.ambientLiveDesktop.account.signOut())
      assert.equal(await cable(), null)
      account.handshakes.length = 0
      await openLine('later', address)
      await lineIs('later', 'refused')
      assert.deepEqual(account.handshakes, [{ url: '/cable', origin: 'app://ambient-live', authorization: undefined }])
    })

    it('has no account, and so no line, where there is no server to ask', async () => {
      assert.deepEqual(problems, [])
      await app.close()
      ;({ app, page, problems } = await launch(home, { ...surroundings, AMBIENT_LIVE_SERVER: '' }))
      assert.equal(await page.evaluate(() => 'account' in globalThis.ambientLiveDesktop), false)
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite(
  'Ambient Town desktop and the audio its account keeps',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    const OWNER = { email: 'owner@example.com', password: 'the test’s own password' }
    // What the account has from another machine: a sound of its library, and an export the website kept.
    const RAIN = wavTone(0.6)
    const DUSK = wavTone(1.2)
    const DUSK_UID = 'dusk-from-the-website-01'
    let home
    let downloads
    let account
    let app
    let page
    let problems
    let nextDownload

    const call = async (tool, args = {}) => {
      const outcome = await page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
      assert.equal(outcome.ok, true, `${tool}: ${outcome.error}`)
      return outcome.result
    }
    /** What the page gets at an address of its own, whole or the part it asks for. */
    const fetched = (path, range) =>
      page.evaluate(
        async ([at, part]) => {
          const response = await fetch(at, part ? { headers: { Range: part } } : {})
          return {
            status: response.status,
            type: response.headers.get('content-type'),
            range: response.headers.get('content-range'),
            bytes: [...new Uint8Array(await response.arrayBuffer())],
          }
        },
        [path, range ?? null],
      )
    const asked = (line) => account.asked.filter((each) => each === line).length
    const libraryRows = () => page.getByTestId('sample-row')

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      downloads = join(home, 'Downloads')
      mkdirSync(downloads)
      account = await standInAccount(OWNER)
      account.addSound('Rain on the roof', RAIN)
      account.keepExport(
        { uid: DUSK_UID, name: 'Dusk.wav', duration: 1.2, piece: 'Dusk', made_on: 'Website', kept_at: '2026-10-07T19:00:00.000Z' },
        DUSK,
      )
      ;({ app, page, problems } = await launch(home, {
        AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
        AMBIENT_LIVE_SERVER: account.url,
      }))
      nextDownload = await catchDownloads(app, downloads)
      await page.getByTestId('save-state').waitFor()
    })

    after(async () => {
      await app?.close()
      account?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('says to sign in on the Library tab while nobody is signed in, and asks the server for no audio', async () => {
      await page.getByTestId('browser-tab-library').click()
      assert.equal(await page.getByTestId('library-signed-out').textContent(), 'Sign in to use your library.')
      assert.equal(await page.getByTestId('sample-upload-form').count(), 0)
      assert.equal(await libraryRows().count(), 0)
      // A sound's address is answered by nobody: the shell has no sign-in to fetch it with.
      assert.equal((await fetched('/library/1/audio')).status, 401)
      assert.deepEqual([...new Set(account.asked)], ['GET /up'])
    })

    it('lists the account’s library once signed in, with the sound another machine added', async () => {
      await page.getByTestId('session-menu').click()
      await page.getByTestId('session-sign-in').click()
      await page.getByTestId('sign-in-email').fill(OWNER.email)
      await page.getByTestId('sign-in-password').fill(OWNER.password)
      await page.getByTestId('sign-in-submit').click()
      await page.getByTestId('sign-in-email').waitFor({ state: 'detached' })
      // The File cell's lines stay open over the browser after a sign-in.
      await page.keyboard.press('Escape')
      await page.getByTestId('session-menu-lines').waitFor({ state: 'detached' })

      await libraryRows().filter({ hasText: 'Rain on the roof' }).waitFor()
      assert.equal(await libraryRows().count(), 1)
      // A library with a sound in it keeps the row that uploads folded, and the plus over the list shows it.
      await page.getByTestId('library-unfold').click()
      await page.getByTestId('sample-upload-form').waitFor()
      const { sounds } = await call('list_sounds', { source: 'library' })
      assert.deepEqual(sounds.map((sound) => sound.name), ['Rain on the roof'])
    })

    it('fetches a library sound at the address the website has it at, whole and in part, by way of the shell', async () => {
      const whole = await fetched('/library/1/audio')
      assert.equal(whole.status, 200)
      assert.equal(whole.type, 'audio/wav')
      assert.ok(Buffer.from(whole.bytes).equals(RAIN))
      const part = await fetched('/library/1/audio', 'bytes=44-99')
      assert.equal(part.status, 206)
      assert.equal(part.range, `bytes 44-99/${RAIN.length}`)
      assert.ok(Buffer.from(part.bytes).equals(RAIN.subarray(44, 100)))
      assert.deepEqual(account.audioAsked.slice(-2), [
        { url: '/library/1/audio', range: null },
        { url: '/library/1/audio', range: 'bytes=44-99' },
      ])
      // Nothing but a sound's or a kept export's audio goes that way: the list is the shell's to ask, on the page's request.
      const before = account.asked.length
      assert.equal((await fetched('/library')).status, 404)
      assert.equal((await fetched('/library/1/audio?token=1')).status, 404)
      assert.equal((await fetched('/arrangements')).status, 404)
      assert.equal(account.asked.length, before)
    })

    it('paints with a sound of the library, which is decoded from what the shell fetched', async () => {
      const { sounds } = await call('list_sounds', { source: 'library' })
      const { painted } = await call('add_strokes', { strokes: [{ soundId: sounds[0].soundId, startSec: 0 }] })
      assert.equal(painted.length, 1)
    })

    it('adds a file to the library from the app, and the account’s server has its bytes', async () => {
      const form = page.getByTestId('sample-upload-form')
      const file = wavTone(0.3)
      await form.getByRole('textbox', { name: 'Sample name' }).fill('Kettle')
      await form.locator('input[type=file]').setInputFiles({ name: 'kettle.wav', mimeType: 'audio/wav', buffer: file })
      await form.getByRole('button', { name: 'Upload' }).click()
      await libraryRows().filter({ hasText: 'Kettle' }).waitFor()
      assert.equal(await page.getByTestId('library-error').count(), 0)
      assert.equal(account.library.get(2).name, 'Kettle')
      assert.ok(account.library.get(2).bytes.equals(file))
      assert.ok(Buffer.from((await fetched('/library/2/audio')).bytes).equals(file))
    })

    it('lists a sound added on another machine when the list is read again', async () => {
      account.addSound('Tram bell', wavTone(0.2))
      const before = asked('GET /library')
      // What the window does when it comes back to the front.
      await page.evaluate(() => window.dispatchEvent(new Event('focus')))
      await libraryRows().filter({ hasText: 'Tram bell' }).waitFor()
      assert.ok(asked('GET /library') > before)
    })

    it('takes a sound out of the library, and so out of the account', async () => {
      const row = libraryRows().filter({ hasText: 'Tram bell' })
      await row.hover()
      // With a pointer its × asks once, as it does on the website; a finger is asked twice.
      await row.getByTestId('library-delete').click()
      await row.waitFor({ state: 'detached' })
      assert.equal(account.library.has(3), false)
      assert.deepEqual([...account.library.keys()], [1, 2])
    })

    it('saves an export to the downloads and keeps it in the account as well', async () => {
      await runExport(page)
      const saved = await nextDownload()
      const wav = readWav(saved)
      assert.ok(wav.seconds > 1, `${wav.seconds} s`)
      await page.getByTestId('export-keeping-wav').filter({ hasText: 'In your account' }).waitFor({ timeout: 120000 })
      assert.equal(await page.getByTestId('export-keeping-line').textContent(), 'Exports are kept in your account')

      const [ours] = [...account.kept.values()].filter((each) => each.uid !== DUSK_UID)
      assert.equal(ours.status, 'kept')
      assert.equal(ours.made_on, 'Mac app')
      assert.equal(ours.name, basename(saved))
      // The file the account has is the file in the downloads, byte for byte.
      assert.ok(ours.bytes.equals(readFileSync(saved)))
      const { lastExport } = await call('get_kept_exports')
      assert.deepEqual(lastExport.map((file) => [file.file, file.format, file.state]), [[basename(saved), 'wav', 'kept']])
    })

    it('lists what the account keeps under Kept, the website’s export beside the app’s own', async () => {
      await page.getByTestId('export-page-kept').click()
      const rows = page.getByTestId('kept-export')
      await rows.nth(1).waitFor()
      assert.deepEqual(
        await rows.evaluateAll((all) => all.map((row) => row.getAttribute('data-uid'))),
        [...account.kept.keys()].reverse(),
      )
      assert.match(await rows.filter({ hasText: 'Dusk.wav' }).textContent(), /WAVDusk\.wav0:01/)
      assert.match(await page.getByTestId('kept-room').textContent(), /^2 of 100 files, /)
    })

    it('saves the website’s export to this computer, fetched whole by way of the shell', async () => {
      await page.getByTestId('kept-export').filter({ hasText: 'Dusk.wav' }).getByTestId('kept-save').click()
      const saved = await nextDownload()
      assert.equal(basename(saved), 'Dusk.wav')
      assert.ok(readFileSync(saved).equals(DUSK))
      assert.deepEqual(account.audioAsked.at(-1), { url: `/exports/${DUSK_UID}/audio`, range: null })
    })

    it('plays a kept export as it arrives, and stops it', async () => {
      const play = page.getByTestId('kept-export').filter({ hasText: 'Dusk.wav' }).getByTestId('kept-play')
      const before = account.audioAsked.length
      await play.click()
      assert.equal(await play.getAttribute('aria-pressed'), 'true')
      // The player asks for the file at its own address, and the shell fetches it.
      for (let tries = 0; tries < 100 && account.audioAsked.length === before; tries += 1) {
        await new Promise((done) => setTimeout(done, 50))
      }
      assert.equal(account.audioAsked.at(-1).url, `/exports/${DUSK_UID}/audio`)
      // A file of a second and a bit may have run out by now, which stops it just the same.
      if ((await play.getAttribute('aria-pressed')) === 'true') await play.click()
      assert.equal(await play.getAttribute('aria-pressed'), 'false')
    })

    it('deletes a kept export from the account on two presses, and not on one', async () => {
      const row = page.getByTestId('kept-export').filter({ hasText: 'Dusk.wav' })
      await row.getByTestId('kept-delete').click()
      assert.equal(account.kept.has(DUSK_UID), true)
      await row.getByTestId('kept-delete').click()
      await row.waitFor({ state: 'detached' })
      assert.equal(account.kept.has(DUSK_UID), false)
      assert.match(await page.getByTestId('kept-room').textContent(), /^1 of 100 files, /)
    })

    it('keeps the sign-in out of the page through all of it', async () => {
      const [token] = account.tokens
      const inPage = await page.evaluate(
        (secret) => (JSON.stringify({ ...localStorage }) + document.documentElement.outerHTML).includes(secret),
        token,
      )
      assert.equal(inPage, false)
    })

    it('shows nothing of the library or of what is kept once signed out', async () => {
      await page.keyboard.press('Escape')
      await page.getByTestId('export-panel').waitFor({ state: 'detached' })
      // Signed out as a person does it, from the File cell: the page is told at once.
      await page.getByTestId('session-menu').click()
      await page.getByTestId('session-sign-out').click()
      await page.getByTestId('library-signed-out').waitFor()
      assert.equal(await libraryRows().count(), 0)
      assert.equal((await fetched('/library/1/audio')).status, 401)
      await page.getByTestId('export').click()
      await page.getByTestId('export-page-kept').click()
      assert.equal(await page.getByTestId('kept-signed-out').textContent(), 'Sign in to keep exports in your account.')
      assert.equal(await page.getByTestId('kept-export').count(), 0)
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

/**
 * A stand-in for the site as a copy of the app that looks for a newer build
 * meets it: it is there (`/up`), nobody is signed in, and the feed answers
 * what the test says (`answer`: nothing for 204). `asked` holds each look's
 * query.
 */
async function standInUpdates() {
  const site = { answer: null, asked: [] }
  const server = createServer((request, response) => {
    const url = new URL(request.url, 'http://stand-in')
    if (url.pathname === '/up') return response.writeHead(200).end()
    if (request.method === 'GET' && url.pathname === '/desktop_update') {
      site.asked.push({ ...Object.fromEntries(url.searchParams), signedIn: request.headers.authorization !== undefined })
      if (site.answer === null) return response.writeHead(204).end()
      return response.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' }).end(JSON.stringify(site.answer))
    }
    response.writeHead(401, { 'Content-Type': 'application/json; charset=utf-8' }).end(JSON.stringify({ error: 'Sign in.' }))
  })
  await new Promise((listening) => server.listen(0, '127.0.0.1', listening))
  site.host = `127.0.0.1:${server.address().port}`
  site.url = `http://${site.host}`
  site.close = () => server.close()
  return site
}

desktopSuite(
  'Ambient Town desktop and a newer build of itself',
  { skip: packaged ? 'the packaged app reads its own stamp' : existsSync(site) ? false : `not built: ${site}` },
  () => {
    // What package.mjs stamps a build with (publish.mjs, writeBuildStamp). Ad-hoc, and this is
    // no Mac's packaged app: the copy can say where a newer build is and cannot put one in.
    const STAMP = {
      version: '0.1.0',
      commit: '975fef54f0165015c1358705dab446e733e3f907',
      arch: 'universal',
      platform: 'darwin',
      signed: 'ad-hoc',
      compat: 4,
      built_at: '2026-10-12T19:30:00.000Z',
    }
    let home
    let updates
    let app
    let page
    let problems

    const call = async (tool, args = {}) => {
      const outcome = await page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
      assert.equal(outcome.ok, true, `${tool}: ${outcome.error}`)
      return outcome.result
    }
    /** The update's rows: Settings, under General. */
    const rows = async () => {
      if ((await page.getByTestId('settings-panel').count()) === 0) await page.getByTestId('settings-toggle').click()
      await page.getByTestId('settings-section-general').click()
      await page.getByTestId('app-update-deed').waitFor()
    }
    const stands = (state) => page.locator(`[data-testid=app-update-status][data-state=${state}]`).waitFor()
    /** The item about a newer build, wherever the menu bar has it on this system, pressed as a person does. */
    const updateItem = (press = false) =>
      app.evaluate(({ Menu, BrowserWindow }, pressed) => {
        const items = Menu.getApplicationMenu().items.flatMap((menu) => menu.submenu?.items ?? [])
        const item = items.find((entry) => /Update/.test(entry.label))
        if (item && pressed) item.click(undefined, BrowserWindow.getAllWindows()[0])
        return item?.label ?? null
      }, press)

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      writeFileSync(join(home, 'build.json'), JSON.stringify(STAMP))
      updates = await standInUpdates()
      ;({ app, page, problems } = await launch(home, {
        AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build'),
        AMBIENT_LIVE_SERVER: updates.url,
        AMBIENT_LIVE_BUILD: join(home, 'build.json'),
      }))
      // What Get it opens is the system's browser: the test hears of it instead.
      await app.evaluate(({ shell }) => {
        globalThis.openedOutside = []
        shell.openExternal = (address) => {
          globalThis.openedOutside.push(address)
          return Promise.resolve()
        }
      })
      await page.getByTestId('save-state').waitFor()
    })

    after(async () => {
      await app?.close()
      updates?.close()
      if (home) rmSync(home, { recursive: true, force: true })
    })

    it('says which copy it is under Updates in the settings, and has the look in the menu bar', async () => {
      await rows()
      assert.equal(await page.getByTestId('app-update-copy').textContent(), 'Ambient Town 0.1.0 (975fef5)')
      assert.equal(await page.getByTestId('app-update-deed').textContent(), 'Check for updates')
      assert.equal(await page.getByTestId('app-update-automatic').getAttribute('aria-pressed'), 'true')
      assert.equal(await updateItem(), 'Check for Updates…')
      // The app is its own way to itself: the browser's link to the Mac app is not here.
      assert.equal(await page.getByTestId('settings-mac-app').count(), 0)
      assert.equal(await page.getByTestId('mac-app-cell').count(), 0)
    })

    it('asks the site what its stamp says when Check for updates is pressed, and says it is the newest', async () => {
      await page.getByTestId('app-update-deed').click()
      await stands('current')
      assert.equal(await page.getByTestId('app-update-status').textContent(), 'This is the newest version.')
      const [look] = updates.asked
      assert.deepEqual(look, {
        platform: process.platform,
        arch: process.arch,
        built_at: STAMP.built_at,
        compat: '4',
        commit: STAMP.commit,
        signedIn: false,
      })
      assert.equal(await page.getByTestId('app-update-note').count(), 0)
    })

    it('opens the settings and looks again from the menu bar, and says where a newer build is', async () => {
      await page.keyboard.press('Escape')
      await page.getByTestId('settings-panel').waitFor({ state: 'detached' })
      updates.answer = {
        version: '0.1.0',
        commit: 'c9efffd4f0165015c1358705dab446e733e3f907',
        built_at: '2026-10-13T08:00:00.000Z',
        published_at: '2026-10-13T08:05:00Z',
        notarized: false,
        compat: 4,
        page: `${updates.url}/download`,
        needed: false,
        // A file this copy could fetch: it is not one that puts a build in, so it is told of the page alone.
        feed: `${updates.url}/desktop_update?pass=a-pass`,
        url: `${updates.url}/desktop_builds/2?pass=a-pass`,
      }
      const before = updates.asked.length
      assert.equal(await updateItem(true), 'Check for Updates…')
      await page.getByTestId('settings-panel').waitFor()
      await stands('available')
      assert.equal(await page.getByTestId('settings-section-general').getAttribute('aria-selected'), 'true')
      assert.equal(await page.getByTestId('app-update-status').textContent(), `A newer version is on ${updates.host}.`)
      assert.equal(await page.getByTestId('app-update-deed').textContent(), 'Get it')
      assert.ok(updates.asked.length > before)
      // Nothing was fetched but the answer: the file is the installer's to fetch, and this copy has none.
      assert.equal(await updateItem(), 'Check for Updates…')
    })

    it('says the newer build once in the top bar, and opens its page in the browser with Get it', async () => {
      await page.getByTestId('app-update-note').waitFor()
      assert.equal(await page.getByTestId('app-update-note-show').textContent(), 'Update')
      await page.getByTestId('app-update-note-dismiss').click()
      await page.getByTestId('app-update-note').waitFor({ state: 'detached' })

      // A press in the bar shut the settings, as a press outside them does.
      await rows()
      await page.getByTestId('app-update-deed').click()
      const opened = async () => app.evaluate(() => globalThis.openedOutside)
      for (let tries = 0; tries < 100 && (await opened()).length === 0; tries += 1) await page.waitForTimeout(50)
      assert.deepEqual(await opened(), [`${updates.url}/download`])
      // The app is where it was: nothing quit, and the page went nowhere.
      assert.equal(await page.getByTestId('app-update-deed').textContent(), 'Get it')
    })

    it('tells the agent how the update stands, and keeps the switch it sets', async () => {
      const state = await call('get_state')
      assert.equal(state.appUpdate.state, 'available')
      assert.equal(state.appUpdate.canInstall, false)
      assert.equal(state.appUpdate.thisCopy.name, 'Ambient Town 0.1.0 (975fef5)')
      assert.equal(state.appUpdate.newer.page, `${updates.url}/download`)

      const set = await call('set_app_update', { automatic: false })
      assert.equal(set.automatic, false)
      await page.locator('[data-testid=app-update-automatic][aria-pressed=false]').waitFor()
      const kept = join(await app.evaluate(({ app: shell }) => shell.getPath('userData')), 'updates.json')
      assert.equal(JSON.parse(readFileSync(kept, 'utf8')).automatic, false)
    })

    it('has no updater, no rows and no menu item in a copy with no stamp', async () => {
      const other = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      const plain = await launch(other, { AMBIENT_LIVE_PLUGIN_HOST: join(other, 'no-such-build'), AMBIENT_LIVE_SERVER: updates.url })
      try {
        await plain.page.getByTestId('save-state').waitFor()
        assert.equal(await plain.page.evaluate(() => globalThis.ambientLiveDesktop.update === undefined), true)
        await plain.page.getByTestId('settings-toggle').click()
        await plain.page.getByTestId('settings-section-general').click()
        assert.equal(await plain.page.getByTestId('app-update-deed').count(), 0)
        const labels = await plain.app.evaluate(({ Menu }) =>
          Menu.getApplicationMenu().items.flatMap((menu) => (menu.submenu?.items ?? []).map((item) => item.label)),
        )
        assert.equal(labels.some((label) => /Update/.test(label)), false)
        assert.deepEqual(plain.problems, [])
      } finally {
        await plain.app.close()
        rmSync(other, { recursive: true, force: true })
      }
    })

    it('raised no errors in the page', () => {
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite(
  'Ambient Town desktop and the picture in a window of its own',
  { skip: packaged || existsSync(site) ? false : `not built: ${site}` },
  () => {
    let home
    let app
    let page
    let problems

    const call = async (tool, args = {}) => {
      const answer = await page.evaluate(([name, given]) => globalThis.ambientLive.call(name, given), [tool, args])
      assert.ok(answer.ok, `${tool}: ${JSON.stringify(answer.error)}`)
      return answer.result
    }
    /** The window that `opening` brings: the picture's. */
    const screenFrom = async (opening) => {
      const [screen] = await Promise.all([app.waitForEvent('window'), opening()])
      screen.on('pageerror', (error) => problems.push(`screen: ${error.message}`))
      await screen.waitForLoadState('domcontentloaded')
      return screen
    }
    /** How the screen stands, once it hears the piece: the picture comes, or this machine cannot draw one. */
    const standing = async (screen) => {
      await screen.waitForFunction(() => ['live', 'undrawn'].includes(globalThis.ambientTownScreen?.standing()))
      return screen.evaluate(() => globalThis.ambientTownScreen.standing())
    }
    const cell = () => page.getByTestId('visual-screen')
    const pressed = (wanted) =>
      page.waitForFunction(
        (on) => document.querySelector('[data-testid=visual-screen]')?.getAttribute('aria-pressed') === on,
        String(wanted),
      )

    before(async () => {
      home = mkdtempSync(join(tmpdir(), 'ambient-live-desktop-'))
      ;({ app, page, problems } = await launch(home, { AMBIENT_LIVE_PLUGIN_HOST: join(home, 'no-such-build') }))
      await page.getByTestId('audio-started').waitFor()
      await call('show_visuals', { tab: true })
      await call('add_visual', { kind: 'meadow' })
    })

    after(async () => {
      await app?.close().catch(() => {})
      rmSync(home, { recursive: true, force: true })
    })

    it('opens beside the instrument on a press of Screen, and hears the piece', async () => {
      assert.equal(await cell().getAttribute('aria-pressed'), 'false')
      const screen = await screenFrom(() => cell().click())
      assert.match(screen.url(), /^app:\/\/ambient-live\/screen\.html#[a-z0-9]{12}$/)
      assert.equal(await screen.title(), 'Ambient Town visuals')
      await standing(screen)
      await pressed(true)
      assert.equal((await call('get_state')).visuals.screen, true)
      // A second press brings it forward, and opens no other.
      await cell().click()
      await page.waitForTimeout(500)
      assert.equal(app.windows().length, 2)

      // The person closes it as any window is closed, and the cell says so.
      await screen.close()
      await pressed(false)
      assert.equal(app.windows().length, 1)
    })

    it('opens for the agent with nothing in its way, and closes for it', async () => {
      let shown
      const screen = await screenFrom(async () => {
        shown = await call('show_visuals', { screen: true })
      })
      assert.equal(shown.shown.screen, true)
      // Nothing is said of a press being needed: here a window opens whoever asks.
      assert.doesNotMatch(shown.note ?? '', /press Screen/)
      await standing(screen)
      const gone = screen.waitForEvent('close')
      assert.equal((await call('show_visuals', { screen: false })).shown.screen, false)
      await gone
      await pressed(false)
    })

    it('leaves the File menu to the window with the piece while it is in front', async () => {
      const dialogs = await standInDialogs(app)
      const screen = await screenFrom(() => cell().click())
      await standing(screen)
      await screen.bringToFront()
      // Save As…, picked with the picture's window in front, as Electron hands a click its window.
      await app.evaluate(({ BrowserWindow, Menu }) => {
        const front = BrowserWindow.getAllWindows().find((window) => window.webContents.getURL().includes('/screen.html'))
        const file = Menu.getApplicationMenu().items.find((item) => item.label === 'File')
        file.submenu.items.find((item) => item.label === 'Save As…').click(undefined, front, undefined)
      })
      // The page with the piece heard it: it asks where to save, and the person closes that dialog.
      let shown = []
      for (let tries = 0; tries < 40 && shown.length === 0; tries += 1) {
        await page.waitForTimeout(250)
        shown = await dialogs.shown()
      }
      assert.deepEqual(
        shown.map(([kind]) => kind),
        ['save'],
      )
      await screen.close()
      await pressed(false)
    })

    it('draws the pedals that lie on the picture into that window: the effects\' own plates', async () => {
      await call('add_effect', { channel: 'master', deviceId: 'tape-echo' })
      const { effects } = await call('get_channel', { channel: 'master' })
      const index = effects.findIndex((effect) => effect.deviceId === 'tape-echo')
      const laid = await call('lay_pedal', { channel: 'master', index, size: 0.5 })
      assert.equal(laid.pedals.length, 1)
      const screen = await screenFrom(() => cell().click())
      const stands = await standing(screen)
      // The window with the piece draws into this one: the layer is there whatever this machine can paint.
      await screen.waitForSelector('#pedals [data-testid=visual-screen-pedals]', { state: 'attached' })
      if (stands === 'live') {
        await screen.waitForSelector('#pedals [data-testid=visual-pedal]')
        const seen = await screen.evaluate(() => {
          const plate = document.querySelector('#pedals [data-testid=visual-pedal]')
          return { tall: plate.getBoundingClientRect().height / innerHeight, knobs: plate.querySelectorAll('[role=slider]').length, text: plate.textContent }
        })
        // Half the picture's height, as the piece says; turned a little, so a little more than that on the screen.
        assert.ok(seen.tall > 0.49 && seen.tall < 0.56, `the plate is ${seen.tall} of the window`)
        assert.ok(seen.knobs > 0)
        assert.match(seen.text, /Tape Echo/i)
        // A knob turned on the instrument moves on the screen: it is the same effect.
        const before = await screen.evaluate(() => document.querySelector('#pedals [data-pedal]').innerHTML)
        await call('update_effect', { channel: 'master', index, params: { feedback: 0.9 } })
        await screen.waitForFunction((was) => document.querySelector('#pedals [data-pedal]')?.innerHTML !== was, before)
      } else {
        // No picture can be painted here, and the pedals lie on the picture: none is shown.
        assert.equal(await screen.locator('#pedals [data-testid=visual-pedal]').count(), 0)
      }
      await call('lift_pedal', { all: true })
      await screen.waitForFunction(() => !document.querySelector('#pedals [data-pedal]'))
      await screen.close()
      await pressed(false)
      // The window is gone: the page draws into it no more, and nothing failed on the way.
      assert.deepEqual(problems, [])
    })

    it('ends with the window that has the piece: the app does not stay open for a picture alone', async () => {
      const screen = await screenFrom(() => cell().click())
      await standing(screen)
      assert.equal(app.windows().length, 2)
      const ended = app.waitForEvent('close')
      await app.evaluate(({ BrowserWindow }) => {
        const own = BrowserWindow.getAllWindows().find((window) => !window.webContents.getURL().includes('/screen.html'))
        own.close()
      })
      await ended
      assert.deepEqual(problems, [])
    })
  },
)

desktopSuite('Ambient Town desktop when its page’s process dies', { skip }, () => {
  let home
  let app

  before(async () => {
    home = makeHome()
    ;({ app } = await launch(home))
  })

  after(async () => {
    await app?.close()
    if (home) rmSync(home, { recursive: true, force: true })
  })

  it('loads the page again in the same window, with the piece as it had kept it', async (t) => {
    // A driver evaluation has no timeout of its own, including an evaluation sent
    // while the old renderer is dying. Report the operation that stopped answering.
    const timeout = 30000
    async function within(operation, pending) {
      let timer
      const deadline = new Promise((_, reject) => {
        timer = setTimeout(() => reject(new Error(`Timed out waiting for ${operation}`)), timeout)
      })
      try {
        return await Promise.race([pending, deadline])
      } finally {
        clearTimeout(timer)
      }
    }

    // Keep the driver on Electron's main process. A late reply to a driver
    // request on the dying page can otherwise reject outside the test.
    const window = await within('the original desktop window',
      app.evaluateHandle(({ BrowserWindow }) => BrowserWindow.getAllWindows()[0]))
    const read = (script) => window.evaluate((owner, code) => owner.webContents.executeJavaScript(code), script)
    await t.waitFor(async () => assert.equal(await read('typeof globalThis.ambientLive?.call'), 'function'), { timeout })
    const changed = await within('set_tempo', read("globalThis.ambientLive.call('set_tempo', { bpm: 97 })"))
    assert.equal(changed.ok, true)
    await t.waitFor(async () => {
      const bpm = await read("JSON.parse(localStorage.getItem('ambient-live.arrangement') ?? 'null')?.score?.tempo?.[0]?.bpm")
      assert.equal(bpm, 97, 'the tempo written to storage before the crash')
    }, { timeout })

    const crashed = await within('the original renderer to exit', window.evaluate(async (owner) => {
      const contents = owner.webContents
      const renderer = contents.getOSProcessId()
      const gone = new Promise((resolve) => contents.once('render-process-gone', (_event, details) => resolve(details.reason)))
      contents.forcefullyCrashRenderer()
      return { windowId: owner.id, renderer, reason: await gone }
    }))
    assert.ok(crashed.renderer > 0)
    assert.ok(['killed', 'crashed'].includes(crashed.reason), crashed.reason)

    await t.waitFor(async () => {
      const seen = await app.evaluate(async ({ BrowserWindow }, { windowId, renderer }) => {
        if (BrowserWindow.getAllWindows().length !== 1) return null
        const contents = BrowserWindow.fromId(windowId)?.webContents
        if (!contents || contents.isCrashed() || contents.isLoading() || contents.getOSProcessId() === renderer) return null
        return contents.executeJavaScript(
          `({ url: location.href, bpm: globalThis.ambientLive?.state?.()?.transport.bpm, desktop: typeof globalThis.ambientLiveDesktop })`,
        )
      }, crashed)
      assert.deepEqual(seen, { url: 'app://ambient-live/', bpm: 97, desktop: 'object' })
    }, { interval: 200, timeout }).catch((cause) => {
      throw new Error('The replacement renderer did not restore the saved tempo', { cause })
    })
  })
})
