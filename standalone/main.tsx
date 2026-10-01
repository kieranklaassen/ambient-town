// Boots the live page with no Rails server behind it: the library is empty,
// so the browser opens on the factory sounds, which are rendered in the page,
// and local files still load through the Local tab. Nothing here is imported
// by the Rails build.
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

import './standalone.css'
import Live from '@/pages/live/index'

import { installHostedDownloads } from './hosted-downloads'

installHostedDownloads()

createRoot(document.getElementById('app')!).render(
  <StrictMode>
    <Live samples={[]} />
  </StrictMode>,
)
