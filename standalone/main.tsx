// Boots the live page with no Rails server behind it: the library is a
// handful of tones synthesized in the browser, and local files still load
// through the Local tab. Nothing here is imported by the Rails build.
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

import './standalone.css'
import Live from '@/pages/live/index'

import { demoSamples } from './demo-samples'
import { installHostedDownloads } from './hosted-downloads'

installHostedDownloads()

createRoot(document.getElementById('app')!).render(
  <StrictMode>
    <Live samples={demoSamples()} />
  </StrictMode>,
)
