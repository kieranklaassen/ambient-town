// Boots the live page with no Rails server behind it: the library is empty,
// so the browser opens on the factory sounds, which are rendered in the page,
// and local files still load through the Local tab. Nothing here is imported
// by the Rails build.
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

import './standalone.css'
import Live from '@/pages/live/index'

import { adoptHostCapabilities, startApp } from './display-host'
import { installHostedDownloads } from './hosted-downloads'

function pageStorage(): Storage | null {
  try {
    return window.localStorage
  } catch {
    // A sandboxed frame may have none: a chosen size then holds for the visit only.
    return null
  }
}

adoptHostCapabilities()
installHostedDownloads()

// Inside another page on a touch screen, the app may start in a frame this page scales (display-host.ts).
startApp({
  storage: pageStorage(),
  entry: import.meta.url,
  mount: () => {
    const root = createRoot(document.getElementById('app')!)
    root.render(
      <StrictMode>
        <Live samples={[]} />
      </StrictMode>,
    )
    return () => root.unmount()
  },
})
