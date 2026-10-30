import { createInertiaApp } from '@inertiajs/react'
import { takeCodeFromAddress } from '../lib/invite-link'
import { pages } from '../pages/welcome/pages'

// The landing page's own entry. It carries that page and nothing of the instrument, and
// takes over the markup the server rendered. An answer that names any other page (the
// instrument) is one for the instrument's entry and its stylesheet, so the browser loads
// that address whole.
//
// An invite link that names this page opens it, for a browser that was let in before, with
// the code still after its #. It is taken out of the address before Inertia starts
// (lib/invite-link.ts).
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
  defaults: { form: { withAllErrors: true } },
})
