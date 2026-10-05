import { createInertiaApp } from '@inertiajs/react'
import createServer from '@inertiajs/react/server'
import { renderToString } from 'react-dom/server'
import { pages } from '../pages/welcome/pages'

// The process that renders the landing page on the server. Puma starts it (config/puma.rb)
// and Rails asks it for a page over HTTP on this machine alone: it listens on the loopback
// address, so nothing outside the container reaches it.
createServer(
  (page) =>
    createInertiaApp({
      page,
      render: renderToString,
      resolve: (name) => {
        const component = pages[name]
        if (!component) throw new Error(`${name} is not rendered on the server`)
        return component
      },
      setup: ({ App, props }) => <App {...props} />,
    }),
  { host: '127.0.0.1', port: 13714 },
)
