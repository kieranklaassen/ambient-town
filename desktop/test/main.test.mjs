// The shell itself (main.mjs), with a stand-in for Electron (electron-stand-in.mjs)
// and for Anthropic's API on this machine: what the page's requests to the model
// and a second launch do to it while it is still starting, what it adds to the
// page's socket to the account's cable, and how it quits. The bridge it starts
// is the real one, on a port of its own. No key or token here is real and
// nothing leaves the machine.

import assert from 'node:assert/strict'
import { mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { register } from 'node:module'
import { join } from 'node:path'
import { after, before, describe, it } from 'node:test'
import { setTimeout as wait } from 'node:timers/promises'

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

  await import('../main.mjs')
})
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

describe('quitting', () => {
  it('ends the app when what it stops first takes no time: no plug-in host, and nobody on the bridge', async () => {
    await untilWindow()

    electron.app.quit()

    for (let tries = 0; !electron.app.gone; tries += 1) {
      assert.ok(tries < 300, 'the window is closed and the app is still running')
      await wait(10)
    }
    assert.deepEqual(electron.BrowserWindow.getAllWindows(), [])
  })
})
