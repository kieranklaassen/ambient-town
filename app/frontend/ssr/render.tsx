import type { Page } from '@inertiajs/core'
import { createInertiaApp } from '@inertiajs/react'
import { renderToString } from 'react-dom/server'

import { pages as publicPieces } from '../pages/public-pieces/pages'
import { pages as welcome } from '../pages/welcome/pages'

/** Every page that is rendered on the server: the landing page, and the public place for published pieces. */
const pages = { ...welcome, ...publicPieces }

/**
 * Renders one page to what Rails puts in the body: the page's data in a script element, then
 * the page's markup in its root. It is apart from the process that listens (ssr.tsx) so a
 * test can ask it for a page without starting that.
 */
export async function render(page: Page) {
  const rendered = await createInertiaApp({
    page,
    render: renderToString,
    resolve: (name) => {
      const component = pages[name]
      if (!component) throw new Error(`${name} is not rendered on the server`)
      return component
    },
    setup: ({ App, props }) => <App {...props} />,
  })
  return { ...rendered, body: withDataClosed(rendered.body) }
}

/**
 * Inertia writes the page's data into its script element with only the slash escaped. That
 * keeps `</script>` out of it, and nothing else: a published piece titled `<!--<script>`
 * would open a comment and a script inside the element, the browser would read on past the
 * element's own end, and the whole rendered page would be swallowed into the data, for every
 * visitor. So every `<` in the data is written as JSON's own escape for it, which reads back
 * as the same character. The data is all of the body up to the first `</script>`, since it
 * holds none itself; a page with no `<` in its data, as the landing page's has none, goes
 * out exactly as it did.
 */
function withDataClosed(body: string): string {
  const end = body.indexOf('</script>')
  const start = body.indexOf('>') + 1
  return body.slice(0, start) + body.slice(start, end).replace(/</g, '\\u003c') + body.slice(end)
}
