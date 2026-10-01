// Runs in the page before its own scripts, in the desktop app only. It tells
// the page where the plug-in host listens: `liveMixHost` is the name live-mix
// looks for (`findNativeHost`), and with it the page shows its Plug-ins tab.
// CommonJS because a sandboxed preload script cannot be a module.

const { contextBridge, ipcRenderer } = require('electron')

const desktop = ipcRenderer.sendSync('ambient-live:desktop')

if (desktop) {
  if (desktop.host) {
    contextBridge.exposeInMainWorld('liveMixHost', {
      url: desktop.host.url,
      token: desktop.host.token,
    })
  }
  contextBridge.exposeInMainWorld('ambientLiveDesktop', {
    platform: process.platform,
    // Why there are no plug-ins, when the host is not running.
    pluginHostError: desktop.pluginHostError,
  })
}
