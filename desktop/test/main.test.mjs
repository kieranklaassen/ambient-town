// The shell itself (main.mjs), with a stand-in for Electron (electron-stand-in.mjs)
// and for Anthropic's API on this machine: what the page's requests to the model
// and a second launch do to it while it is still starting, what it adds to the
// page's socket to the account's cable, what it does about a newer build of
// the app, what it says of what a Mac allows the app, and how it quits. The bridge it starts is the real one, on a port
// of its own. No key, token or pass here is real and nothing leaves the
// machine.
//
// An app ends once, and so does the one this file starts. How it restarts
// into a newer build is therefore tried in launches of their own: this file
// run again (`launch`, at the end), as a copy that can put a newer build in.
// Those launches are a Mac's, so what the shell does about what a Mac allows
// the app, reopening among it, is tried in launches of their own as well.

import assert from 'node:assert/strict'
import { execFile } from 'node:child_process'
import { mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs'
import fsPromises from 'node:fs/promises'
import { createServer } from 'node:http'
import { register, syncBuiltinESMExports } from 'node:module'
import { join } from 'node:path'
import { after, before, describe, it } from 'node:test'
import { setTimeout as wait } from 'node:timers/promises'
import { fileURLToPath } from 'node:url'

// main.mjs imports `electron`, which outside Electron is only the path of its program.
const standIn = new URL('./electron-stand-in.mjs', import.meta.url).href
register(
  `data:text/javascript,${encodeURIComponent(
    `export const resolve = (specifier, context, next) =>
       specifier === 'electron' ? { url: ${JSON.stringify(standIn)}, shortCircuit: true } : next(specifier, context)`,
  )}`,
)

const KEY = 'sk-ant-api03-made-up-for-the-tests-0001'
/** The account's server, which nothing here reaches, and the sign-in an earlier launch left for it. */
const SERVER = 'https://account.example'
const TOKEN = 'made-up-token-of-an-earlier-launch'
/** What this copy says it is: the stamp a packaged app carries. */
const STAMP = {
  version: '0.1.0',
  commit: '975fef54f0165015c1358705dab446e733e3f907',
  arch: 'universal',
  platform: 'darwin',
  signed: 'developer-id',
  compat: 4,
  built_at: '2026-10-12T19:30:00.000Z',
}
/** What the site's feed says of a newer build this copy may fetch. The pass is made up. */
const NEWER = {
  version: '0.2.0',
  commit: 'c0ffee54f0165015c1358705dab446e733e3f907',
  built_at: '2026-10-14T07:45:00.000Z',
  published_at: '2026-10-14T08:00:00Z',
  compat: 4,
  page: `${SERVER}/download`,
  needed: false,
  feed: `${SERVER}/desktop_update?platform=darwin&pass=made-up-pass`,
  url: `${SERVER}/desktop_builds/13?pass=made-up-pass`,
  name: 'Ambient Town 0.2.0 (c0ffee5)',
  pub_date: '2026-10-14T08:00:00Z',
}
/** The part of a restart, or of what a Mac allows, this launch is to try, when it is a launch of its own (`RESTARTS` and `ALLOWED`, below). */
const LAUNCH = process.env.AMBIENT_LIVE_TEST_LAUNCH ?? null

let electron
/** The requests the stand-in model holds, oldest first: each is answered when the test says. */
let held
let server

before(async () => {
  electron = await import('./electron-stand-in.mjs')
  server = createServer((request, response) => {
    request.resume()
    request.on('end', () => {
      held.push((said) => {
        response.writeHead(200, { 'Content-Type': 'application/json' })
        response.end(
          JSON.stringify({
            id: 'msg_1',
            type: 'message',
            role: 'assistant',
            model: 'claude-sonnet-5-5',
            content: [{ type: 'text', text: said }],
            stop_reason: 'end_turn',
            usage: { input_tokens: 1, output_tokens: 1 },
          }),
        )
      })
    })
  })
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve))
  held = []

  // The app's own key, given to it: with one, it looks nowhere else on this machine.
  const home = join(electron.userDir, 'home')
  mkdirSync(home, { recursive: true })
  writeFileSync(join(home, 'agent.json'), JSON.stringify({ version: 1, automatic: false, key: KEY }))
  process.env.AMBIENT_LIVE_HOME = home
  process.env.ANTHROPIC_API_BASE = `http://127.0.0.1:${server.address().port}`
  // An account someone signed in to at an earlier launch: its server is never asked here.
  const kept = electron.app.getPath('userData')
  mkdirSync(kept, { recursive: true })
  writeFileSync(
    join(kept, 'account.json'),
    JSON.stringify({ version: 1, server: SERVER, seen: true, email: 'owner@example.com', token: TOKEN }),
  )
  process.env.AMBIENT_LIVE_SERVER = SERVER
  delete process.env.AMBIENT_LIVE_AGENT_MODEL
  // A page to find, no plug-in host to start, and any free port for the bridge.
  const site = join(electron.userDir, 'site')
  mkdirSync(site)
  writeFileSync(join(site, 'index.html'), '<!doctype html>')
  process.env.AMBIENT_LIVE_SITE = site
  process.env.AMBIENT_LIVE_PLUGIN_HOST = join(electron.userDir, 'no-host')
  process.env.AMBIENT_LIVE_BRIDGE_PORT = '0'
  // What this copy is, as the stamp of a packaged app says it.
  const stamp = join(electron.userDir, 'build.json')
  writeFileSync(stamp, JSON.stringify(STAMP))
  process.env.AMBIENT_LIVE_BUILD = stamp
  if (LAUNCH) {
    // A launch that restarts is a copy that can put a newer build in: packaged and on a Mac, as
    // well as signed with a Developer ID. Its resources are wherever; nothing here looks in them.
    electron.app.isPackaged = true
    process.resourcesPath = electron.userDir
    Object.defineProperty(process, 'platform', { value: 'darwin' })
  }
  if (LAUNCH === 'folder') keepOut()

  await import('../main.mjs')
})

/** What the Mac of the `folder` launch keeps the app out of now: folders of the app's own, and its own record of what is allowed. The test says when. */
const keptOut = { folders: new Set(), record: true }
/** The folder watched for recordings and a folder added under Local, both from an earlier launch, in the `folder` launch. */
const RECORDINGS = () => join(electron.userDir, 'Recordings')
const SOUNDS = () => join(electron.userDir, 'Sounds')
const RECORD = () => join(electron.app.getPath('home'), 'Library', 'Application Support', 'com.apple.TCC', 'TCC.db')

/**
 * A Mac that can keep the app out, for the launch that tries it: a folder
 * was picked to watch at an earlier launch and another was added under
 * Local, and once the test says so the system refuses to list one of them,
 * as it refuses to open its own record of what is allowed. What reads the
 * disk for the shell is stood in for before the shell is read, for those
 * places alone.
 */
function keepOut() {
  const kept = electron.app.getPath('userData')
  for (const folder of [RECORDINGS(), SOUNDS()]) mkdirSync(folder)
  writeFileSync(join(kept, 'watched-folder.json'), JSON.stringify({ folder: RECORDINGS(), names: {} }))
  writeFileSync(join(kept, 'local-folders.json'), JSON.stringify({ folders: [{ id: '0123456789ab', folder: SOUNDS() }] }))
  const refused = (path) => Object.assign(new Error(`EPERM: operation not permitted, '${path}'`), { code: 'EPERM' })
  const { readdir, open } = fsPromises
  fsPromises.readdir = (path, ...rest) => (keptOut.folders.has(String(path)) ? Promise.reject(refused(path)) : readdir(path, ...rest))
  fsPromises.open = (path, ...rest) => (keptOut.record && String(path) === RECORD() ? Promise.reject(refused(path)) : open(path, ...rest))
  syncBuiltinESMExports()
}

after(() => {
  server.closeAllConnections()
  server.close()
  rmSync(electron.userDir, { recursive: true, force: true })
})

/** Resolves once the stand-in model holds `count` requests. */
async function untilHeld(count) {
  for (let tries = 0; held.length < count; tries += 1) {
    assert.ok(tries < 1000, `the model was asked ${held.length} times, not ${count}`)
    await wait(10)
  }
}

/** What `asking` settles to, or `late` when it has not in a few seconds: a request that is stopped answers at once. */
const soon = (asking) => Promise.race([asking, wait(3000, 'late')])

const REQUEST = { context: 'The guide.', tools: [], messages: [{ role: 'user', content: 'Something slow.' }] }

describe('a request to the model', () => {
  it('is stopped by its id', async () => {
    const asked = electron.invoke('ambient-live:agent-turn', 'turn-7', REQUEST)
    await untilHeld(1)
    electron.send('ambient-live:agent-stop', 'turn-7')
    assert.deepEqual(await soon(asked), { stopped: true })
    held.length = 0
  })

  it('is still stopped by its id after one a reloaded page left behind under the same id has ended', async () => {
    // A page counts its requests from one, so the page after a reload asks under the ids the page before it used.
    const before = electron.invoke('ambient-live:agent-turn', 'turn-1', REQUEST)
    await untilHeld(1)
    const after = electron.invoke('ambient-live:agent-turn', 'turn-1', REQUEST)
    await untilHeld(2)

    // The first one is answered: nobody is there to hear it, and it is over.
    held[0]('Done.')
    assert.equal((await before).reply.message.content, 'Done.')

    // Stop, in the page that is there.
    electron.send('ambient-live:agent-stop', 'turn-1')
    const answer = await soon(after)
    if (answer === 'late') held[1]('Never asked for.')
    assert.deepEqual(answer, { stopped: true })
  })
})

describe('a second launch with a session file', () => {
  it('has the app open the file once its window is there, when it was still starting', async () => {
    assert.deepEqual(electron.BrowserWindow.getAllWindows(), [])
    const file = join(electron.userDir, 'Evening.ambient')
    writeFileSync(file, 'a session')
    // The page asks for a file the app was opened with when it is there; none yet.
    assert.equal(await electron.invoke('ambient-live:session-pending'), null)

    electron.app.emit('second-instance', {}, [process.execPath, file])

    assert.equal(await electron.invoke('ambient-live:session-pending'), file)
    // Once: a reload does not open it again.
    assert.equal(await electron.invoke('ambient-live:session-pending'), null)
  })

  it('finds a file named from the folder that launch was made in, which is not this one’s', async () => {
    const folder = join(electron.userDir, 'pieces')
    mkdirSync(folder)
    const file = join(folder, 'Morning.ambient')
    writeFileSync(file, 'a session')

    // From a terminal standing in that folder: `ambient-town Morning.ambient`.
    electron.app.emit('second-instance', {}, [process.execPath, 'Morning.ambient'], folder)

    assert.equal(await electron.invoke('ambient-live:session-pending'), file)
  })
})

describe('a session file handed over once the window is there', () => {
  let window
  /** What the window's page was sent. */
  let sent

  before(async () => {
    electron.app.becomeReady()
    for (let tries = 0; electron.BrowserWindow.getAllWindows().length === 0; tries += 1) {
      assert.ok(tries < 500, 'the app made no window')
      await wait(10)
    }
    ;[window] = electron.BrowserWindow.getAllWindows()
    sent = []
    window.webContents.send = (channel, request) => sent.push([channel, request])
  })

  /** A session file of this name, there to be opened. */
  function sessionFile(name) {
    const file = join(electron.userDir, name)
    writeFileSync(file, 'a session')
    return file
  }

  it('waits for a page that is in the window and does not listen for one yet', async () => {
    const file = sessionFile('Night.ambient')
    // The page has come in and is done loading; what hears of a file is set up a moment later.
    window.webContents.emit('did-navigate')
    window.webContents.isLoading = () => false

    electron.app.emit('second-instance', {}, [process.execPath, file])

    assert.deepEqual(sent, [])
    assert.equal(await electron.invoke('ambient-live:session-pending'), file)
  })

  it('is sent to a page that listens', async () => {
    const file = sessionFile('Noon.ambient')

    electron.app.emit('second-instance', {}, [process.execPath, file])

    assert.deepEqual(sent, [['ambient-live:file-request', { action: 'open-file', path: file }]])
    assert.equal(await electron.invoke('ambient-live:session-pending'), null)
  })

  it('is sent to a page that had asked before the window was done loading, once it is', async () => {
    const file = sessionFile('Dusk.ambient')
    sent.length = 0
    // The page is up and has asked; something of it (a font, a frame) is still on its way in.
    window.webContents.isLoading = () => true

    electron.app.emit('second-instance', {}, [process.execPath, file])
    window.webContents.isLoading = () => false
    window.webContents.emit('did-stop-loading')

    // The page asks once: nothing is left waiting for a question that will not come.
    assert.deepEqual(sent, [['ambient-live:file-request', { action: 'open-file', path: file }]])
    assert.equal(await electron.invoke('ambient-live:session-pending'), null)
    // Sent once, however often the window says it is done.
    window.webContents.emit('did-stop-loading')
    assert.equal(sent.length, 1)
  })

  it('waits again for the page a reload brings in', async () => {
    const file = sessionFile('Dawn.ambient')
    sent.length = 0
    window.webContents.emit('did-navigate')

    electron.app.emit('second-instance', {}, [process.execPath, file])

    assert.deepEqual(sent, [])
    assert.equal(await electron.invoke('ambient-live:session-pending'), file)
  })

  it('waits for that page too when it was picked under Open Recent in the menu bar', async () => {
    const file = sessionFile('Dawn.ambient')
    sent.length = 0
    // The menu bar is there before the page is: a reload, or the first moments of a launch.
    window.webContents.emit('did-navigate')
    const fileMenu = electron.Menu.getApplicationMenu().find((menu) => menu.label === 'File')
    const recent = fileMenu.submenu.find((item) => item.label === 'Open Recent').submenu
    const item = recent.find((entry) => entry.toolTip === file)
    assert.ok(item, 'the file is not under Open Recent')

    item.click(item, window)

    assert.deepEqual(sent, [])
    assert.equal(await electron.invoke('ambient-live:session-pending'), file)
    // And once the page listens, a pick is sent to it at once.
    item.click(item, window)
    assert.deepEqual(sent, [['ambient-live:file-request', { action: 'open-file', path: file }]])
  })
})

/** The app is ready and has made its window. */
async function untilWindow() {
  electron.app.becomeReady()
  for (let tries = 0; electron.BrowserWindow.getAllWindows().length === 0; tries += 1) {
    assert.ok(tries < 500, 'the app made no window')
    await wait(10)
  }
}

describe('who is signed in', () => {
  it('is told to the page with a name, an id and whether they make invitations: none yet from a sign-in kept before there were any, and never the token', async () => {
    await untilWindow()
    const status = await electron.invoke('ambient-live:account', 'status')
    assert.deepEqual(status.account, { email: 'owner@example.com', name: null, id: null, invites: false })
    assert.equal(JSON.stringify(status).includes(TOKEN), false)
  })
})

describe('a newer build of the app', () => {
  const UPDATE = { version: '0.2.0', commit: 'c0ffee5', publishedAt: '2026-10-14T08:00:00Z', page: `${SERVER}/download`, needed: false }
  const ask = (...args) => electron.invoke('ambient-live:update', ...args)
  let window
  /** What the window's page was sent, and what the site was asked. */
  let sent
  let asked

  before(async () => {
    await untilWindow()
    ;[window] = electron.BrowserWindow.getAllWindows()
    sent = []
    window.webContents.send = (channel, said) => sent.push([channel, said])
    asked = []
  })
  after(() => {
    electron.net.answer = null
  })

  /** The site answers its feed with `said` from here on, and what it is asked is kept. */
  function feedSays(said) {
    electron.net.answer = (input, init) => {
      asked.push({ input, init })
      return new Response(JSON.stringify(said), { status: 200, headers: { 'Content-Type': 'application/json' } })
    }
  }

  it('is looked for by a copy that carries a stamp and has a server to ask: the page is told so, and how things stand', async () => {
    const event = { senderFrame: { url: 'app://ambient-live/' } }
    electron.ipcMain.emit('ambient-live:desktop', event)
    assert.equal(event.returnValue.update, true)
    assert.deepEqual(await ask('status'), {
      current: { version: '0.1.0', commit: '975fef5', builtAt: STAMP.built_at },
      // Signed with a Developer ID, says the stamp, and not a packaged app: nothing is put in from here.
      canInstall: false,
      automatic: true,
      state: 'idle',
      update: null,
      error: null,
      checkedAt: null,
    })
  })

  it('answers only the app’s own page', async () => {
    feedSays(NEWER)
    for (const frame of ['https://elsewhere.example/', 'app://elsewhere/', 'app://ambient-live.example/', 'about:blank', undefined]) {
      for (const [action, value] of [['status'], ['check'], ['restart'], ['page'], ['automatic', false]]) {
        assert.equal(await electron.invokeFrom(frame, 'ambient-live:update', action, value), null, `${action} from ${frame}`)
      }
    }
    // And nothing was done for any of them.
    assert.deepEqual([asked, sent, electron.shell.opened, electron.autoUpdater.asked], [[], [], [], []])
    assert.equal((await ask('status')).automatic, true)
  })

  it('asks the account’s server when the page says to look, with the sign-in, and tells the page of each change', async () => {
    feedSays(NEWER)
    const status = await ask('check')
    assert.deepEqual([status.state, status.update, status.error], ['available', UPDATE, null])

    const [{ input, init }] = asked
    const address = new URL(input)
    assert.equal(`${address.origin}${address.pathname}`, `${SERVER}/desktop_update`)
    assert.deepEqual(Object.fromEntries(address.searchParams), {
      platform: process.platform,
      arch: process.arch,
      built_at: STAMP.built_at,
      compat: '4',
      commit: STAMP.commit,
    })
    assert.equal(init.headers.Authorization, `Bearer ${TOKEN}`)
    // The token is in the request and in nothing the page hears.
    assert.equal(JSON.stringify([status, sent]).includes(TOKEN), false)

    assert.deepEqual(sent.map(([channel, said]) => [channel, said.state]), [
      ['ambient-live:update', 'checking'],
      ['ambient-live:update', 'available'],
    ])
    assert.deepEqual(sent.at(-1)[1], status)
    // The feed offered a build to fetch, and this copy cannot put one in: Electron's updater is asked nothing.
    assert.deepEqual(electron.autoUpdater.asked, [])
  })

  it('says so when the site cannot be reached, since it was the page that asked', async () => {
    electron.net.answer = null
    const status = await ask('check')
    assert.deepEqual([status.state, status.update, status.error], ['available', UPDATE, 'account.example could not be reached.'])
  })

  it('opens the page the newer build is downloaded from, in the browser', async () => {
    assert.equal((await ask('page')).state, 'available')
    assert.deepEqual(electron.shell.opened, [`${SERVER}/download`])
  })

  it('keeps whether the app looks by itself, in the app’s own folder', async () => {
    const kept = () => JSON.parse(readFileSync(join(electron.app.getPath('userData'), 'updates.json'), 'utf8'))
    assert.equal((await ask('automatic', false)).automatic, false)
    assert.deepEqual(kept(), { version: 1, automatic: false })
    assert.deepEqual(sent.at(-1), ['ambient-live:update', await ask('status')])
    // On or off and nothing else: anything else is no choice.
    for (const value of ['on', 1, null, undefined]) assert.equal(await ask('automatic', value), null, String(value))
    assert.equal((await ask('status')).automatic, false)
    assert.equal((await ask('automatic', true)).automatic, true)
    assert.deepEqual(kept(), { version: 1, automatic: true })
  })

  it('restarts into nothing while no newer build has come down, and does nothing it was not made to', async () => {
    assert.equal((await ask('restart')).state, 'available')
    for (const action of ['install', 'quit', 'constructor', '', undefined]) assert.equal(await ask(action), null, String(action))
    assert.deepEqual(electron.autoUpdater.asked, [])
    assert.equal(electron.app.gone, false)
  })

  it('has an item in the menu bar, with no key, that has the page show it and look', () => {
    const menu = electron.Menu.getApplicationMenu().find(({ submenu }) => submenu.some((item) => item.label === 'Check for Updates…'))
    // A Mac has it in the app's own menu, under About; elsewhere it is above Quit, in the Window menu.
    assert.equal(menu?.label, process.platform === 'darwin' ? 'Ambient Town' : 'Window')
    const at = menu.submenu.findIndex((item) => item.label === 'Check for Updates…')
    if (process.platform === 'darwin') assert.equal(menu.submenu[at - 1].role, 'about')
    else assert.deepEqual(menu.submenu.slice(at + 1).map((item) => item.role ?? item.type), ['separator', 'quit'])
    const item = menu.submenu[at]
    assert.deepEqual(Object.keys(item).sort(), ['click', 'label'])

    sent.length = 0
    item.click(item, window)
    assert.deepEqual(sent, [['ambient-live:file-request', { action: 'updates' }]])
    // Asking the page asked nothing of the site: the page does the looking.
    assert.equal(asked.length, 1)
  })
})

describe('the page’s socket to the account’s cable', () => {
  const CABLE = 'wss://account.example/cable'
  const PAGE = { url: 'app://ambient-live/' }
  /** The headers a socket's handshake to `url` leaves with, opened from `frame`. */
  const leaving = (url, frame) => electron.leaving({ url, frame, requestHeaders: { Origin: 'app://ambient-live' } })

  it('is told to the page by its address', async () => {
    assert.equal(await electron.invoke('ambient-live:account', 'cable'), CABLE)
  })

  it('leaves with the sign-in added when the app’s own page opened it', async () => {
    await untilWindow()
    assert.deepEqual(await leaving(CABLE, PAGE), { Origin: 'app://ambient-live', Authorization: `Bearer ${TOKEN}` })
    // That address is all the shell asks to see of what leaves.
    assert.deepEqual(electron.session.defaultSession.watched.filter, { urls: [CABLE] })
  })

  it('leaves as it came from any other frame, and for any other address', async () => {
    const asItCame = { Origin: 'app://ambient-live' }
    for (const frame of [{ url: 'https://elsewhere.example/' }, { url: 'app://elsewhere/' }, { url: 'about:blank' }, null, undefined]) {
      assert.deepEqual(await leaving(CABLE, frame), asItCame, JSON.stringify(frame))
    }
    for (const url of [`${CABLE}?x=1`, `${SERVER}/cable`, 'wss://elsewhere.example/cable']) {
      assert.deepEqual(await leaving(url, PAGE), asItCame, url)
    }
  })

  it('leaves as it came once signed out, and the page is told of no line to open', async () => {
    assert.equal((await electron.invoke('ambient-live:account', 'sign-out')).account, null)
    assert.equal(await electron.invoke('ambient-live:account', 'cable'), null)
    assert.deepEqual(await leaving(CABLE, PAGE), { Origin: 'app://ambient-live' })
  })
})

describe('what is asked of the system from inside the window', () => {
  /** What the shell answers an ask for MIDI from a frame at `requestingUrl`, in the app's own window. */
  async function asked(requestingUrl, isMainFrame) {
    await untilWindow()
    const [window] = electron.BrowserWindow.getAllWindows()
    const { permissionRequest } = electron.session.defaultSession
    return new Promise((answer) => permissionRequest(window.webContents, 'midi', answer, { requestingUrl, isMainFrame }))
  }

  it('is given to the app’s own page', async () => {
    assert.equal(await asked('app://ambient-live/', true), true)
    // However Electron writes the app's address: as an origin, or with nothing said and the window's to go by.
    assert.equal(await asked('app://ambient-live', true), true)
    assert.equal(await asked('', true), true)
    assert.equal(await asked(undefined, true), true)
  })

  it('is refused a frame from somewhere else, though the window it is in shows the app', async () => {
    assert.equal(await asked('https://elsewhere.example/frame.html', false), false)
    // A name that only begins as the app's does is somewhere else too.
    assert.equal(await asked('app://ambient-live.example/', false), false)
  })
})

describe('what a Mac allows the app', () => {
  it('is the shell’s to say on a Mac alone: anywhere else the page is told there is nothing to ask', async () => {
    const mac = process.platform === 'darwin'
    const told = {}
    electron.ipcMain.emit('ambient-live:desktop', Object.assign(told, { senderFrame: { url: 'app://ambient-live/' } }))
    assert.equal(told.returnValue.privacy, mac)
    const status = await electron.invoke('ambient-live:privacy', 'status')
    if (mac) assert.deepEqual(Object.keys(status).sort(), ['error', 'files', 'microphone'])
    else {
      assert.equal(status, null)
      assert.equal(await electron.invoke('ambient-live:privacy', 'reopen'), null)
    }
    // The Mac's reopen closes the window and is exercised in its own launch below.
    assert.deepEqual(electron.app.relaunched, [])
  })

})

describe('the picture in a window of its own', () => {
  const SCREEN = 'app://ambient-live/screen.html#abcdefgh1234'
  let window

  before(async () => {
    await untilWindow()
    ;[window] = electron.BrowserWindow.getAllWindows()
  })

  /** What a listener is handed when it may call the thing off. */
  const calledOff = (contents, url) => {
    const event = { defaultPrevented: false, preventDefault: () => (event.defaultPrevented = true) }
    contents.emit('will-navigate', event, url)
    return event.defaultPrevented
  }

  it('is the one window the page may open, and is made for a picture', () => {
    const screen = window.opens(SCREEN)
    try {
      assert.ok(screen, 'the shell let no window open for the picture')
      assert.equal(screen.options.title, 'Ambient Town visuals')
      assert.equal(screen.options.backgroundColor, '#000000')
      // As closed in as the app's own window, and it keeps painting while another is in front.
      assert.deepEqual(screen.options.webPreferences, {
        contextIsolation: true,
        sandbox: true,
        nodeIntegration: false,
        backgroundThrottling: false,
      })
      assert.equal(electron.BrowserWindow.getAllWindows().length, 2)
    } finally {
      screen?.close()
    }
  })

  it('lets the page open nothing else: a link goes to the browser, and another page of the app nowhere', () => {
    const opened = electron.shell.opened.length
    assert.equal(window.opens('https://elsewhere.example/'), null)
    assert.deepEqual(electron.shell.opened.slice(opened), ['https://elsewhere.example/'])
    for (const url of [
      'app://ambient-live/',
      'app://ambient-live/index.html',
      'app://ambient-live/screen.html/more',
      'app://ambient-live/folder/screen.html',
      // A name that only begins as the app's does is somewhere else.
      'app://ambient-live.example/screen.html',
      'file:///screen.html',
      'about:blank',
    ]) {
      assert.equal(window.opens(url), null, url)
    }
    assert.deepEqual(electron.shell.opened.slice(opened), ['https://elsewhere.example/'])
    assert.equal(electron.BrowserWindow.getAllWindows().length, 1)
  })

  it('shows the picture and nothing else: it goes nowhere, and opens no window itself', () => {
    const screen = window.opens(SCREEN)
    try {
      assert.equal(calledOff(screen.webContents, 'app://ambient-live/screen.html#zyxwvuts9876'), false)
      assert.equal(calledOff(screen.webContents, 'app://ambient-live/'), true)
      assert.equal(calledOff(screen.webContents, 'https://elsewhere.example/'), true)
      const opened = electron.shell.opened.length
      assert.equal(screen.opens(SCREEN), null)
      assert.equal(screen.opens('https://elsewhere.example/'), null)
      assert.equal(electron.shell.opened.length, opened)
    } finally {
      screen.close()
    }
  })

  it('leaves what a menu item asks to the window with the piece, when it is the one in front', () => {
    const screen = window.opens(SCREEN)
    const sent = []
    const told = []
    const { send } = window.webContents
    window.webContents.send = (channel, request) => sent.push([channel, request])
    screen.webContents.send = (channel, request) => told.push([channel, request])
    electron.BrowserWindow.focused = screen
    try {
      const fileMenu = electron.Menu.getApplicationMenu().find((menu) => menu.label === 'File')
      const save = fileMenu.submenu.find((item) => item.label === 'Save')
      // As Electron hands a click its window: the one in front.
      save.click(save, screen)
      assert.deepEqual(sent, [['ambient-live:file-request', { action: 'save' }]])
      // And as it does with no window to hand over.
      save.click(save, undefined)
      assert.equal(sent.length, 2)
      assert.deepEqual(told, [])
    } finally {
      window.webContents.send = send
      screen.close()
    }
  })

  it('closes and leaves the app running, with the window that has the piece', () => {
    const said = []
    const heard = () => said.push('window-all-closed')
    electron.app.on('window-all-closed', heard)
    try {
      const screen = window.opens(SCREEN)
      screen.close()
      assert.equal(screen.isDestroyed(), true)
      assert.deepEqual(electron.BrowserWindow.getAllWindows(), [window])
      assert.deepEqual(said, [])
      assert.equal(electron.app.gone, false)
      // And another may be opened after it.
      const again = window.opens(SCREEN)
      assert.ok(again)
      again.close()
    } finally {
      electron.app.removeListener('window-all-closed', heard)
    }
  })
})

describe('a page whose process died', () => {
  let window
  let reloads

  before(async () => {
    await untilWindow()
    ;[window] = electron.BrowserWindow.getAllWindows()
    reloads = 0
    window.webContents.reload = () => {
      reloads += 1
    }
  })

  it('goes nowhere but the app, whatever the page asks', () => {
    const calledOff = (url) => {
      const event = { defaultPrevented: false, preventDefault: () => (event.defaultPrevented = true) }
      window.webContents.emit('will-navigate', event, url)
      return event.defaultPrevented
    }
    assert.equal(calledOff('app://ambient-live/'), false)
    assert.equal(calledOff('https://elsewhere.example/'), true)
    assert.equal(calledOff('app://ambient-live.example/'), true)
    assert.equal(calledOff('file:///index.html'), true)
  })

  it('is not loaded again when it ended as it should', () => {
    window.webContents.emit('render-process-gone', {}, { reason: 'clean-exit' })
    assert.equal(reloads, 0)
  })

  it('is loaded again, and the window it opened for the picture goes: the page that comes back knows nothing of it', () => {
    const screen = window.opens('app://ambient-live/screen.html#abcdefgh1234')
    assert.ok(screen)
    window.webContents.emit('render-process-gone', {}, { reason: 'crashed' })
    assert.equal(reloads, 1)
    assert.deepEqual(electron.BrowserWindow.getAllWindows(), [window])
    // A window opened after that is left alone by a page that ends as it should.
    const again = window.opens('app://ambient-live/screen.html#abcdefgh1234')
    window.webContents.emit('render-process-gone', {}, { reason: 'clean-exit' })
    assert.equal(electron.BrowserWindow.getAllWindows().length, 2)
    again.close()
    assert.equal(reloads, 1)
  })

  it('is left after it has died more often than that within a minute', () => {
    for (const reason of ['oom', 'killed']) window.webContents.emit('render-process-gone', {}, { reason })
    assert.equal(reloads, 3)
    window.webContents.emit('render-process-gone', {}, { reason: 'crashed' })
    window.webContents.emit('render-process-gone', {}, { reason: 'crashed' })
    assert.equal(reloads, 3)
  })
})

describe('quitting', () => {
  it('ends the app when what it stops first takes no time (no plug-in host, and nobody on the bridge), and not before a session being saved is in its file', async () => {
    await untilWindow()

    // A session is being saved as the person quits: large enough to still be on its way.
    const folder = join(electron.userDir, 'sessions')
    mkdirSync(folder)
    const place = join(folder, 'Rain.ambient')
    const bytes = new Uint8Array(32_000_000).fill(7)
    electron.dialog.saveAs = place
    const saving = electron.invoke('ambient-live:session-save', { path: null, name: 'Rain', bytes })
    for (let tries = 0; readdirSync(folder).length === 0; tries += 1) {
      assert.ok(tries < 3000, 'the save never began')
      await wait(1)
    }

    electron.app.quit()

    for (let tries = 0; !electron.app.gone; tries += 1) {
      assert.ok(tries < 300, 'the window is closed and the app is still running')
      await wait(10)
    }
    assert.deepEqual(electron.BrowserWindow.getAllWindows(), [])
    // The app did not go before the session had reached its file, whole, with nothing left beside it.
    assert.deepEqual(readdirSync(folder), ['Rain.ambient'])
    assert.equal(statSync(place).size, bytes.length)
    assert.deepEqual(await saving, { path: place, name: 'Rain' })
  })
})

// Restarting into a newer build -------------------------------------------------------

/** Resolves once the app has ended, which it is given `ms` to do. */
async function untilGone(ms = 3000) {
  for (let waited = 0; !electron.app.gone; waited += 10) {
    assert.ok(waited < ms, 'the windows are closed and the app is still running')
    await wait(10)
  }
  assert.deepEqual(electron.BrowserWindow.getAllWindows(), [])
}

/**
 * This copy has fetched a newer build: the page had it look, the feed offered
 * one, Electron's updater was handed the feed's address, and has now said the
 * build is here. Answers the app's window.
 */
async function untilReady() {
  await untilWindow()
  electron.net.answer = () => new Response(JSON.stringify(NEWER), { status: 200, headers: { 'Content-Type': 'application/json' } })
  const status = await electron.invoke('ambient-live:update', 'check')
  assert.deepEqual([status.canInstall, status.state], [true, 'downloading'])
  assert.deepEqual(electron.autoUpdater.asked, [['setFeedURL', { url: NEWER.feed }], ['checkForUpdates']])
  assert.equal(electron.Menu.getApplicationMenu()[0].submenu[1].label, 'Check for Updates…')

  electron.autoUpdater.emit('update-downloaded')
  assert.equal((await electron.invoke('ambient-live:update', 'status')).state, 'ready')
  // Here, and nothing has been asked to quit: that is the person's to say.
  assert.equal(electron.autoUpdater.asked.length, 2)
  return electron.BrowserWindow.getAllWindows()[0]
}

/** What the app says of its own ending from here on, in order. */
function ending() {
  const said = []
  for (const event of ['window-all-closed', 'before-quit', 'will-quit', 'quit']) electron.app.on(event, () => said.push(event))
  return said
}

/**
 * The last window closes and nothing has begun to quit; then one quit, whose
 * `will-quit` is called off while the bridge is told, and the quit that ends
 * the app. A shell that quit by itself as its last window closed would have
 * said `before-quit` before anyone else heard of that window.
 */
const ENDING = ['window-all-closed', 'before-quit', 'will-quit', 'before-quit', 'will-quit', 'quit']

/** The parts of a restart, each tried in a launch of its own. */
const RESTARTS = {
  asked: {
    name: 'waits for the page’s last save, leaves the quit to the installer, and ends',
    run: async () => {
      const window = await untilReady()
      // A Mac's own menu for the app, made by hand, with the item under About now reading otherwise.
      const [menu] = electron.Menu.getApplicationMenu()
      assert.equal(menu.label, 'Ambient Town')
      assert.deepEqual(
        menu.submenu.map((item) => item.role ?? item.label ?? item.type),
        ['about', 'Restart to Update', 'separator', 'services', 'separator', 'hide', 'hideOthers', 'unhide', 'separator', 'quit'],
      )
      const item = menu.submenu[1]
      assert.deepEqual(Object.keys(item).sort(), ['click', 'label'])

      // The page has plug-ins to read and a save to make on its way out.
      electron.ipcMain.emit('ambient-live:flushes', { sender: window.webContents }, true)
      const said = ending()
      window.webContents.send = (channel) => {
        if (channel === 'ambient-live:flush') said.push('the page is told')
      }

      item.click(item, window)
      assert.deepEqual(electron.autoUpdater.asked.at(-1), ['quitAndInstall'])
      // The window waits for the page, and nothing quits meanwhile.
      await wait(100)
      assert.deepEqual(said, ['the page is told'])
      assert.equal(electron.BrowserWindow.getAllWindows().length, 1)

      electron.ipcMain.emit('ambient-live:flushed', { sender: window.webContents })
      await untilGone()
      assert.deepEqual(said, ['the page is told', ...ENDING])
    },
  },
  failed: {
    name: 'ends the app when the installer fails once the windows are closed',
    run: async () => {
      await untilReady()
      electron.autoUpdater.onceClosed = 'fail'
      const said = ending()
      // From the page this time, as its button does.
      assert.equal((await electron.invoke('ambient-live:update', 'restart')).state, 'ready')
      assert.deepEqual(electron.autoUpdater.asked.at(-1), ['quitAndInstall'])
      await untilGone()
      assert.deepEqual(said, ENDING)
    },
  },
  held: {
    name: 'stays as it was when the page will not let its window go, says why, and ends at once when it is quit',
    run: async () => {
      const window = await untilReady()
      // The page is sending something: its `beforeunload` keeps the window.
      window.webContents.preventsUnload = true
      // An installer that is never heard of again: an app still taken to be restarting would wait for it.
      electron.autoUpdater.onceClosed = 'nothing'
      const said = ending()
      const status = await electron.invoke('ambient-live:update', 'restart')
      assert.deepEqual(electron.autoUpdater.asked.at(-1), ['quitAndInstall'])
      assert.equal(electron.BrowserWindow.getAllWindows().length, 1)
      assert.deepEqual(said, [])
      assert.deepEqual(
        [status.state, status.error],
        ['ready', 'The app did not restart: something is still being sent. The newer build goes in when you quit.'],
      )

      // What was being sent is through, and the person quits: the app ends as it does on any quit.
      window.webContents.preventsUnload = false
      window.close()
      await untilGone(2000)
      // The shell quit by itself as its last window closed, which it does not do while it is restarting.
      assert.deepEqual(said, ['before-quit', 'will-quit', 'window-all-closed', 'before-quit', 'will-quit', 'quit'])
    },
  },
  silent: {
    name: 'ends the app by itself when the installer is not heard of again',
    run: async () => {
      await untilReady()
      electron.autoUpdater.onceClosed = 'nothing'
      const said = ending()
      await electron.invoke('ambient-live:update', 'restart')
      // The installer may be a moment: the app does not end under it.
      await wait(1500)
      assert.deepEqual([said, electron.app.gone], [['window-all-closed'], false])
      await untilGone(15_000)
      assert.deepEqual(said, ENDING)
    },
  },
}

// What a Mac allows the app ------------------------------------------------------------

const PRIVACY_PANES = {
  microphone: 'x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone',
  files: 'x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles',
}

/** A launch of its own ends with its app: one left running would keep the launch from ending. Nothing asked it to start again. */
async function quit() {
  electron.app.quit()
  await untilGone()
  assert.deepEqual(electron.app.relaunched, [])
}

/** The parts of what the shell does about what a Mac allows the app, each tried in a launch of its own, as a Mac. */
const ALLOWED = {
  microphone: {
    name: 'says how the microphone stands, has the Mac ask while it has not, and opens System Settings once it was refused',
    run: async () => {
      await untilWindow()
      const [window] = electron.BrowserWindow.getAllWindows()
      const sent = []
      window.webContents.send = (channel, said) => sent.push([channel, said])
      const ask = (...args) => electron.invoke('ambient-live:privacy', ...args)
      // The shell looked as the window came up: the Mac has not asked the person yet.
      assert.deepEqual(await ask('look'), { microphone: 'unasked', files: 'unknown', error: null })

      // The person refuses the Mac's question.
      electron.systemPreferences.answers = 'denied'
      assert.deepEqual(await ask('ask', 'microphone'), { microphone: 'refused', files: 'unknown', error: null })
      assert.equal(electron.systemPreferences.asked, 1)
      assert.deepEqual(electron.shell.opened, [])
      assert.deepEqual(sent.at(-1), ['ambient-live:privacy', { microphone: 'refused', files: 'unknown', error: null }])

      // Refused, the Mac does not ask again: the press opens System Settings where it is switched on.
      assert.equal((await ask('ask', 'microphone')).microphone, 'refused')
      assert.equal(electron.systemPreferences.asked, 1)
      assert.deepEqual(electron.shell.opened, [PRIVACY_PANES.microphone])

      // Switched on there, and the person is back in the window: the page is told without a press.
      electron.systemPreferences.microphone = 'granted'
      electron.app.emit('browser-window-focus')
      await wait(20)
      assert.deepEqual(sent.at(-1), ['ambient-live:privacy', { microphone: 'allowed', files: 'unknown', error: null }])

      // Nothing here is asked of anything but the two, and nothing by any other page.
      assert.equal(await ask('ask', 'camera').then((status) => status.microphone), 'allowed')
      assert.equal(await ask('ask'), null)
      assert.equal(await ask('forget'), null)
      assert.deepEqual(electron.shell.opened, [PRIVACY_PANES.microphone])
      await quit()
    },
  },
  page: {
    name: 'tells the page what the person answered when it was the page’s own ask for the microphone that brought the question up',
    run: async () => {
      await untilWindow()
      const [window] = electron.BrowserWindow.getAllWindows()
      const sent = []
      window.webContents.send = (channel, said) => sent.push([channel, said])
      await electron.invoke('ambient-live:privacy', 'look')
      const { permissionRequest } = electron.session.defaultSession
      const given = await new Promise((answer) =>
        permissionRequest(window.webContents, 'media', answer, { requestingUrl: 'app://ambient-live/', mediaTypes: ['audio'] }),
      )
      assert.equal(given, true)
      await wait(20)
      assert.deepEqual(sent.at(-1), ['ambient-live:privacy', { microphone: 'allowed', files: 'unknown', error: null }])
      await quit()
    },
  },
  files: {
    name: 'looks into the folders a Mac keeps apps out of only once it is pressed for them, and opens System Settings at Full Disk Access',
    run: async () => {
      await untilWindow()
      const ask = (...args) => electron.invoke('ambient-live:privacy', ...args)
      // The Mac's own record of what is allowed, in this launch's home folder: there, and the app may open it.
      const kept = join(electron.app.getPath('home'), 'Library', 'Application Support', 'com.apple.TCC')
      mkdirSync(kept, { recursive: true })
      writeFileSync(join(kept, 'TCC.db'), '')
      // No folder of the app's is kept from it, so nothing has been looked into.
      assert.equal((await ask('look')).files, 'unknown')
      assert.equal((await ask('ask', 'files')).files, 'allowed')
      assert.deepEqual(electron.shell.opened, [])

      // A Mac without that record says nothing either way: the press still opens the place.
      rmSync(kept, { recursive: true })
      assert.equal((await ask('ask', 'files')).files, 'unknown')
      assert.deepEqual(electron.shell.opened, [PRIVACY_PANES.files])
      await quit()
    },
  },
  elsewhere: {
    name: 'answers only the app’s own page: another has nothing said, asked, opened or reopened',
    run: async () => {
      await untilWindow()
      const said = ending()
      // Refused, so that a press opens System Settings.
      electron.systemPreferences.microphone = 'denied'
      const from = (...args) => electron.invokeFrom('https://elsewhere.example/', 'ambient-live:privacy', ...args)
      for (const args of [['status'], ['look'], ['ask', 'microphone'], ['ask', 'files'], ['reopen']]) {
        assert.equal(await from(...args), null, args.join(' '))
      }
      await wait(50)
      assert.deepEqual(electron.shell.opened, [])
      assert.deepEqual(said, [])
      assert.equal(electron.BrowserWindow.getAllWindows().length, 1)
      // The same press from the app's own page does open the place: whose page it was made the difference.
      await electron.invoke('ambient-live:privacy', 'ask', 'microphone')
      assert.deepEqual(electron.shell.opened, [PRIVACY_PANES.microphone])
      await quit()
    },
  },
  folder: {
    name: 'looks into the folders a Mac keeps apps out of by itself once a folder of the app’s own is kept from it',
    run: async () => {
      await untilWindow()
      const status = () => electron.invoke('ambient-live:privacy', 'status')
      /** How Full Disk Access stands once it is no longer `from`, which the app is given a second to find out by itself. */
      const files = async (from) => {
        for (let tries = 0; (await status()).files === from && tries < 100; tries += 1) await wait(10)
        return (await status()).files
      }
      const watched = () => electron.invoke('ambient-live:watched-folder', 'look')
      const added = async () => (await electron.invoke('ambient-live:local-folders', 'look')).folders[0]
      const keptLine = 'The Mac does not let the app read this folder.'
      // Both folders of an earlier launch read: nothing gives cause to look into what the Mac allows.
      assert.equal((await watched()).error, null)
      assert.equal((await added()).error, null)
      await wait(50)
      assert.deepEqual(await status(), { microphone: 'unasked', files: 'unknown', error: null })

      // From here on the Mac keeps the app out of the folder added under Local, as it does of one picked while the app runs.
      keptOut.folders.add(SOUNDS())
      assert.equal((await added()).error.startsWith(keptLine), true)
      // Nobody pressed anything and nobody had the app look: the folder's own line was cause enough.
      assert.equal(await files('unknown'), 'refused')
      assert.deepEqual(electron.shell.opened, [])

      // The Mac lets the app into that folder, and into its own record: with no folder kept from
      // the app there is no cause to look, and what it found before stands.
      keptOut.folders.clear()
      keptOut.record = false
      mkdirSync(join(RECORD(), '..'), { recursive: true })
      writeFileSync(RECORD(), '')
      assert.equal((await added()).error, null)
      await wait(50)
      assert.equal((await status()).files, 'refused')

      // Now the folder watched for recordings is the one kept from it: cause to look again, by itself.
      keptOut.folders.add(RECORDINGS())
      assert.equal((await watched()).error.startsWith(keptLine), true)
      assert.equal(await files('refused'), 'allowed')
      assert.deepEqual(electron.shell.opened, [])

      keptOut.folders.clear()
      assert.equal((await watched()).error, null)
      await quit()
    },
  },
  updated: {
    name: 'leaves reopening to the update once a newer build has come down: what puts the build in starts the app',
    run: async () => {
      await untilReady()
      const said = ending()
      assert.equal((await electron.invoke('ambient-live:privacy', 'reopen')).error, null)
      assert.deepEqual(electron.autoUpdater.asked.at(-1), ['quitAndInstall'])
      await untilGone()
      assert.deepEqual(said, ENDING)
      // Started from here as well, the app would come up twice, or from a build that is being swapped.
      assert.deepEqual(electron.app.relaunched, [])
    },
  },
  both: {
    name: 'is started once, by what puts a newer build in, when a restart into one is asked for while the app reopens',
    run: async () => {
      await untilWindow()
      const [window] = electron.BrowserWindow.getAllWindows()
      // The page has a save to make on its way out, which the window waits for.
      electron.ipcMain.emit('ambient-live:flushes', { sender: window.webContents }, true)
      await electron.invoke('ambient-live:privacy', 'reopen')
      // Meanwhile a newer build comes down, and the person restarts into it.
      await untilReady()
      await electron.invoke('ambient-live:update', 'restart')
      assert.deepEqual(electron.autoUpdater.asked.at(-1), ['quitAndInstall'])
      assert.equal(electron.BrowserWindow.getAllWindows().length, 1)

      electron.ipcMain.emit('ambient-live:flushed', { sender: window.webContents })
      await untilGone()
      assert.deepEqual(electron.app.relaunched, [])
    },
  },
  reopened: {
    name: 'reopens: waits for the page’s last save, quits as on any quit, and is told to start again only as it ends',
    run: async () => {
      await untilWindow()
      const [window] = electron.BrowserWindow.getAllWindows()
      // The page has plug-ins to read and a save to make on its way out.
      electron.ipcMain.emit('ambient-live:flushes', { sender: window.webContents }, true)
      const said = ending()
      window.webContents.send = (channel) => {
        if (channel === 'ambient-live:flush') said.push('the page is told')
      }

      assert.equal((await electron.invoke('ambient-live:privacy', 'reopen')).error, null)
      // The window waits for the page: nothing has quit, and nothing is told to start again yet.
      await wait(100)
      assert.deepEqual(said, ['before-quit', 'the page is told'])
      assert.deepEqual(electron.app.relaunched, [])

      electron.ipcMain.emit('ambient-live:flushed', { sender: window.webContents })
      await untilGone()
      // Told once, with every window gone, though `will-quit` came twice.
      assert.deepEqual(electron.app.relaunched, [0])
      // The shell quit by itself as its last window closed, as on any quit: it is heard of before
      // that window is, since the shell hears of the window first.
      assert.deepEqual(said, ['before-quit', 'the page is told', 'before-quit', 'will-quit', 'window-all-closed', 'before-quit', 'will-quit', 'quit'])
    },
  },
  kept: {
    name: 'stays open when the page will not let its window go, says why, and does not start again when it is quit later',
    run: async () => {
      await untilWindow()
      const [window] = electron.BrowserWindow.getAllWindows()
      const sent = []
      window.webContents.send = (channel, status) => sent.push([channel, status])
      // The page is sending something: its `beforeunload` keeps the window.
      window.webContents.preventsUnload = true
      const held = 'The app did not reopen: it is still sending something. Reopen it once that is done, or quit it and open it again.'

      await electron.invoke('ambient-live:privacy', 'reopen')
      // Electron asks the page as the window closes, which may be after the press was answered:
      // what the page is told since is what says it.
      await wait(20)
      assert.equal(electron.BrowserWindow.getAllWindows().length, 1)
      assert.equal(sent.at(-1)[1].error, held)

      // What was being sent is through, and the person quits: the app ends, and stays ended.
      window.webContents.preventsUnload = false
      electron.app.quit()
      await untilGone(2000)
      assert.deepEqual(electron.app.relaunched, [])
    },
  },
}

/** Every part that is tried in a launch of its own. */
const LAUNCHES = { ...RESTARTS, ...ALLOWED }

// In a launch of its own, which is one that restarts or reopens. The shell is the one a packaged,
// signed copy on a Mac runs; what stands in for Electron's updater closes the windows and quits as
// Electron says its own does, which has not been seen on a Mac.
if (LAUNCH) {
  describe('launched again to restart', () => {
    it(LAUNCHES[LAUNCH].name, LAUNCHES[LAUNCH].run)
  })
}

/** This file run again for one part of `LAUNCHES`. Answers null when that part passed, and what the launch said when it did not. */
function launch(part) {
  const env = { ...process.env, AMBIENT_LIVE_TEST_LAUNCH: part }
  // The runner's word to a file it started itself, which this launch is not.
  delete env.NODE_TEST_CONTEXT
  const args = ['--test-reporter=tap', '--test-name-pattern=^launched again to restart$', fileURLToPath(import.meta.url)]
  return new Promise((resolve) => {
    execFile(process.execPath, args, { env, timeout: 60_000 }, (error, stdout, stderr) => {
      resolve(!error && /^# pass 1$/m.test(stdout) && /^# fail 0$/m.test(stdout) ? null : `${stdout}\n${stderr}`)
    })
  })
}

describe('restarting into a newer build', { concurrency: true }, () => {
  for (const [part, { name }] of Object.entries(RESTARTS)) {
    it(name, async () => assert.equal(await launch(part), null))
  }
})

describe('what a Mac allows the app, on a Mac', { concurrency: true }, () => {
  for (const [part, { name }] of Object.entries(ALLOWED)) {
    it(name, async () => assert.equal(await launch(part), null))
  }
})
