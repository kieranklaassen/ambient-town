// Electron, as far as main.mjs needs it to be there: the shell's handlers are
// registered as the file is read, so what the page asks of them, what a second
// launch tells the first, how the app quits and how it restarts into a newer
// build can be tried in plain Node (test/main.test.mjs). The app is not ready
// until the test says so (`ready`), and its window loads nothing: there is no
// page, only what a page would send.

import { EventEmitter } from 'node:events'
import { mkdtempSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

/** Where this app keeps what it saves; the test removes it. */
export const userDir = mkdtempSync(join(tmpdir(), 'ambient-live-main-'))

/** The page's address, as the shell knows its own page by. */
const PAGE = 'app://ambient-live/'

/** What a listener is handed when it may call the thing off. */
class Event {
  defaultPrevented = false
  preventDefault = () => {
    this.defaultPrevented = true
  }
}

class App extends EventEmitter {
  name = 'Ambient Town'
  isPackaged = false
  /** The app has ended. */
  gone = false
  #ready = false
  #quitting = false
  #whenReady = new Promise((resolve) => {
    this.becomeReady = () => {
      this.#ready = true
      resolve()
    }
  })

  getPath = (name) => join(userDir, name)
  setPath = () => {}
  getVersion = () => '0.0.0'
  requestSingleInstanceLock = () => true
  whenReady = () => this.#whenReady
  isReady = () => this.#ready
  addRecentDocument = () => {}
  getAppMetrics = () => []
  exit = () => {
    this.gone = true
  }
  /** How many windows were open each time the app was told to start again as it ends. */
  relaunched = []
  relaunch = () => {
    this.relaunched.push(BrowserWindow.getAllWindows().length)
  }

  /** As Electron quits: its windows are closed, then `will-quit`, which a listener may call off. */
  quit = () => {
    // Electron takes no second quit while one is under way.
    if (this.#quitting || this.gone) return
    const before = new Event()
    this.emit('before-quit', before)
    if (before.defaultPrevented) return
    this.#quitting = true
    const open = BrowserWindow.getAllWindows()
    if (open.length === 0) this.#willQuit()
    else for (const window of open) window.close()
  }

  /** A window would not close: the quit is off. */
  closeCancelled() {
    this.#quitting = false
  }

  /** The last window has closed. */
  allClosed() {
    if (this.#quitting) this.#willQuit()
    else this.emit('window-all-closed')
  }

  #willQuit() {
    const event = new Event()
    this.emit('will-quit', event)
    if (!event.defaultPrevented) {
      this.gone = true
      this.emit('quit')
      return
    }
    // Electron (seen in 44.5.1), when the windows of a quit closed by themselves, holds the quit
    // to be under way until the listeners have returned and what they left to run at once
    // (promises already settled, `process.nextTick`) has run as well, so an `app.quit()` from
    // there is not taken; a timer or `setImmediate` comes after. Where `app.quit()` finds no
    // window open, Electron lets go before those run. This stand-in is always the stricter one.
    setImmediate(() => {
      this.#quitting = false
    })
  }
}

class IpcMain extends EventEmitter {
  handlers = new Map()
  handle = (channel, handler) => this.handlers.set(channel, handler)
}

export const app = new App()
export const ipcMain = new IpcMain()

class WebContents extends EventEmitter {
  send = () => {}
  isDestroyed = () => false
  isCrashed = () => false
  // No page ever loads here.
  isLoading = () => true
  /** The page in the window: the app's own, unless the window was opened for another of its pages. */
  url = PAGE
  getURL = () => this.url
  /** What the shell says of a window the page asks for: a test asks as the page would (`BrowserWindow#opens`). */
  windowOpenHandler = null
  setWindowOpenHandler = (handler) => {
    this.windowOpenHandler = handler
  }
  reload = () => {}
  /** The page's `beforeunload` says no to a close: it is still sending something. A test says so. */
  preventsUnload = false
}

const windows = new Set()

export class BrowserWindow extends EventEmitter {
  static getAllWindows = () => [...windows]
  /** The window in front, when a test says one is. */
  static focused = null
  static getFocusedWindow = () => BrowserWindow.focused

  webContents = new WebContents()
  #destroyed = false

  constructor(options = {}) {
    super()
    /** What the window was made with. */
    this.options = options
    windows.add(this)
  }

  /**
   * The page asks for a window at `url`, as `window.open` does. The shell is asked, and where it allows
   * one the window is made as it said and the page's own window hears of it. Answers that window, or null.
   */
  opens(url) {
    const answer = this.webContents.windowOpenHandler?.({ url }) ?? { action: 'deny' }
    if (answer.action !== 'allow') return null
    const made = new BrowserWindow(answer.overrideBrowserWindowOptions)
    made.webContents.url = url
    this.webContents.emit('did-create-window', made, { url })
    return made
  }

  loadURL = async () => {}
  isMinimized = () => false
  isDestroyed = () => this.#destroyed
  restore = () => {}
  focus = () => {}
  minimize = () => {}

  close() {
    if (this.#destroyed) return
    const event = new Event()
    this.emit('close', event)
    if (event.defaultPrevented) {
      app.closeCancelled()
      return
    }
    // The page is asked last, and may keep its window: Electron says so, and the close is off.
    if (this.webContents.preventsUnload) {
      const unload = new Event()
      this.webContents.emit('will-prevent-unload', unload)
      if (!unload.defaultPrevented) {
        app.closeCancelled()
        return
      }
    }
    this.#destroyed = true
    windows.delete(this)
    if (BrowserWindow.focused === this) BrowserWindow.focused = null
    // Whether this was the last one is settled before anyone hears of it: a listener may close another
    // window, and that one is then the last.
    const last = windows.size === 0
    this.emit('closed')
    if (!last) return
    app.allClosed()
    // The updater hears of the last window too, after the app has.
    autoUpdater.allClosed()
  }
}

/**
 * Electron's updater, as far as the shell asks anything of it. It fetches
 * nothing: a test says what it has to say (`emit`). `quitAndInstall` goes as
 * Electron says its own does: `before-quit-for-update`, then every window is
 * closed, and once the last one is gone the app is ended as `app.quit()` ends
 * it, a moment later, since writing down that the app is to start again takes
 * one. No `before-quit` comes before the windows close.
 */
class AutoUpdater extends EventEmitter {
  /** What was asked of it, in order. */
  asked = []
  /**
   * What it does once the windows of a restart are closed: `quit` as it should, `fail` (it says
   * `error` and leaves the app be) or `nothing` (it is never heard of again).
   */
  onceClosed = 'quit'
  #installing = false

  setFeedURL = (options) => {
    this.asked.push(['setFeedURL', options])
  }
  checkForUpdates = () => {
    this.asked.push(['checkForUpdates'])
  }
  quitAndInstall = () => {
    this.asked.push(['quitAndInstall'])
    this.emit('before-quit-for-update')
    this.#installing = true
    const open = BrowserWindow.getAllWindows()
    if (open.length === 0) this.allClosed()
    else for (const window of open) window.close()
  }

  /** The last window has closed: during a restart, that is the updater's word to go on. */
  allClosed() {
    if (!this.#installing) return
    this.#installing = false
    setTimeout(() => {
      if (this.onceClosed === 'quit') app.quit()
      else if (this.onceClosed === 'fail') this.emit('error', new Error('The update could not be installed'))
    }, 20)
  }
}
export const autoUpdater = new AutoUpdater()

class Session extends EventEmitter {
  /** What the shell answers a page's ask with, once it has said: a test asks as Electron would. */
  permissionRequest = null
  setPermissionCheckHandler = () => {}
  setPermissionRequestHandler = (handler) => {
    this.permissionRequest = handler
  }
  setDevicePermissionHandler = () => {}
  /** The requests the shell asked to see before they leave, and what it does with one: Electron keeps one such listener. */
  watched = null
  webRequest = {
    onBeforeSendHeaders: (filter, listener) => {
      this.watched = { filter, listener }
    },
  }
}

/** The menu bar as the shell last set it: its template, whose items a test clicks. */
let applicationMenu = null
export const Menu = {
  setApplicationMenu: (menu) => {
    applicationMenu = menu
  },
  getApplicationMenu: () => applicationMenu,
  buildFromTemplate: (template) => template,
}
export const clipboard = { readText: () => '' }
/** The system's dialogs: Save answers the place a test says (`saveAs`), or as closed when it says none. */
export const dialog = {
  showErrorBox: () => {},
  saveAs: null,
  showSaveDialog: async () => ({ canceled: dialog.saveAs === null, filePath: dialog.saveAs ?? undefined }),
}
// No network here: a request the shell makes fails as one does when a server cannot be reached,
// unless a test answers in the server's place (`answer`: the request's address and what it was
// sent with, to a `Response`).
export const net = {
  answer: null,
  fetch: async (input, init) => {
    if (net.answer) return net.answer(String(input), init)
    throw new TypeError('fetch failed')
  },
}
export const protocol = { registerSchemesAsPrivileged: () => {}, handle: () => {} }
export const session = { defaultSession: new Session() }
/** The browser: the addresses the shell had it open, which it never does here. */
export const shell = {
  opened: [],
  openExternal: async (url) => {
    shell.opened.push(url)
  },
}
/**
 * What a Mac says of the microphone, and its question to the person, who
 * here answers at once: a test says how it stands (`microphone`, in the
 * system's words) and what the person answers (`answers`). The Mac asks only
 * while nobody has answered.
 */
export const systemPreferences = {
  microphone: 'not-determined',
  answers: 'granted',
  /** How often the Mac's own question came up. */
  asked: 0,
  getMediaAccessStatus: (kind) => (kind === 'microphone' ? systemPreferences.microphone : 'unknown'),
  askForMediaAccess: async (kind) => {
    if (kind !== 'microphone') return false
    if (systemPreferences.microphone === 'not-determined') {
      systemPreferences.asked += 1
      systemPreferences.microphone = systemPreferences.answers
    }
    return systemPreferences.microphone === 'granted'
  },
}

/** `ipcRenderer.invoke` from a frame at `url`: what the handler answers. */
export function invokeFrom(url, channel, ...args) {
  const handler = ipcMain.handlers.get(channel)
  if (!handler) throw new Error(`The shell has no handler for ${channel}`)
  return Promise.resolve(handler({ senderFrame: { url } }, ...args))
}

/** `ipcRenderer.invoke` from the app's page: what the handler answers. */
export const invoke = (channel, ...args) => invokeFrom(PAGE, channel, ...args)

/** `ipcRenderer.send` from the app's page. */
export function send(channel, ...args) {
  ipcMain.emit(channel, { senderFrame: { url: PAGE } }, ...args)
}

/**
 * A request about to leave (`url`, the `frame` that made it, its
 * `requestHeaders`): the headers it leaves with, after the shell has seen it
 * when it is one the shell asked to see (`webRequest.onBeforeSendHeaders`).
 */
export function leaving(details) {
  const { watched } = session.defaultSession
  if (!watched?.filter.urls.includes(details.url)) return Promise.resolve(details.requestHeaders)
  return new Promise((resolve, reject) => {
    watched.listener(details, (answer = {}) => {
      if (answer.cancel) reject(new Error('The shell called the request off'))
      else resolve(answer.requestHeaders ?? details.requestHeaders)
    })
  })
}
