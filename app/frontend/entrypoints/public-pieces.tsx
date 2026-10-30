import { createInertiaApp } from '@inertiajs/react'
import { takeCodeFromAddress } from '../lib/invite-link'
import { pages } from '../pages/public-pieces/pages'

// The entry of the public place for published pieces. It carries those pages and nothing of
// the instrument or the landing page, and takes over the markup the server rendered. An
// answer that names any other page is one for another entry and its stylesheet, so the
// browser loads that address whole.
//
// An invite link that names one of these pages opens it, for a browser that was let in
// before, with the code still after its #. It is taken out of the address before Inertia
// starts (lib/invite-link.ts).
takeCodeFromAddress()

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
