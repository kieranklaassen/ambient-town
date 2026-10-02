// Runs in the page before its own scripts, in the desktop app only. It tells
// the page where the plug-in host listens: `liveMixHost` is the name live-mix
// looks for (`findNativeHost`), and with it the page shows its Plug-ins tab.
// `ambientLiveBridge` is where the outside-agent bridge listens (`bridge/`).
// It also lets the page finish its last save before the window closes, and
// ask the agent window's model through the shell, which holds the key.
// CommonJS because a sandboxed preload script cannot be a module.

const { contextBridge, ipcRenderer } = require('electron')

const desktop = ipcRenderer.sendSync('ambient-live:desktop')
// How many listeners the page has for the window closing; the shell waits while there is one.
let closeListeners = 0

if (desktop) {
  if (desktop.host) {
    contextBridge.exposeInMainWorld('liveMixHost', {
      url: desktop.host.url,
      token: desktop.host.token,
    })
  }
  if (desktop.bridge) {
    contextBridge.exposeInMainWorld('ambientLiveBridge', { url: desktop.bridge.url })
  }
  contextBridge.exposeInMainWorld('ambientLiveDesktop', {
    platform: process.platform,
    // Why there are no plug-ins, when the host is not running.
    pluginHostError: desktop.pluginHostError,
    // The only folders a scan looks in, when the shell was given some.
    pluginFolders: desktop.pluginFolders ?? null,
    // "plain" when a new piece is to be the plain one and not drawn a start.
    start: desktop.start ?? null,
    // What the app's processes, the plug-in host and the computer take of the
    // processor and of memory, as the system counts them; a page cannot see
    // that. Shares of the processor are since the last call.
    metrics: () => ipcRenderer.invoke('ambient-live:metrics'),
    // The agent window's model, asked from the shell with an API key it found
    // on this machine. The key never comes here: `key` answers with where it
    // came from and how it ends, for `status`, `look` (look again),
    // `automatic` and `manual` (whether the shell looks by itself),
    // `clipboard` (keep the key that was copied) and `forget`. `model` picks
    // the model asked, by its name, and answers as `key` does. `turn` is one
    // request to the model under an id of the page's choosing, and `stop`
    // ends the one with that id.
    agent: {
      key: (action) => ipcRenderer.invoke('ambient-live:agent-key', action),
      model: (id) => ipcRenderer.invoke('ambient-live:agent-model', id),
      turn: (id, request) => ipcRenderer.invoke('ambient-live:agent-turn', id, request),
      stop: (id) => ipcRenderer.send('ambient-live:agent-stop', id),
    },
    // The window is about to close and waits for `listener` (a few seconds at
    // most): the page's last chance to read its plug-ins and save. Returns
    // the function that stops listening.
    onBeforeClose: (listener) => {
      const flush = () => {
        Promise.resolve()
          .then(listener)
          .catch(() => {})
          .finally(() => ipcRenderer.send('ambient-live:flushed'))
      }
      ipcRenderer.on('ambient-live:flush', flush)
      closeListeners += 1
      ipcRenderer.send('ambient-live:flushes', true)
      let listening = true
      return () => {
        if (!listening) return
        listening = false
        ipcRenderer.removeListener('ambient-live:flush', flush)
        closeListeners -= 1
        ipcRenderer.send('ambient-live:flushes', closeListeners > 0)
      }
    },
  })
}
