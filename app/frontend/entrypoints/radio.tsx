import { createInertiaApp } from '@inertiajs/react'
import { pages } from '../pages/radio/pages'

// The radio's own entry. It carries that page and nothing of the instrument, the landing
// page or the Square. The page is not rendered on the server: it is a canvas and a sound,
// and there is nothing of it to read before this script has it. An answer that names any
// other page is one for another entry and its stylesheet, so the browser loads that address
// whole.
void createInertiaApp({
  strictMode: true,
  resolve: (name, page) => {
    const component = pages[name]
    if (!component) {
      window.location.assign(page?.url ?? '/')
      return () => null
    }
    return component
  },
})
