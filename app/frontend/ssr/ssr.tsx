import createServer from '@inertiajs/react/server'

import { render } from './render'

// The process that renders pages on the server: the landing page, and the public place for
// published pieces (render.tsx). Puma starts it (config/puma.rb) and Rails asks it for a page
// over HTTP on this machine alone: it listens on the loopback address, so nothing outside the
// container reaches it.
createServer(render, { host: '127.0.0.1', port: 13714 })
