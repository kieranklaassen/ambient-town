import { createInertiaApp } from '@inertiajs/react'
import { takeCodeFromAddress } from '../lib/invite-link'
import { pages } from '../pages/welcome/pages'

// The landing page's own entry. It carries that page and nothing of the instrument, and
// takes over the markup the server rendered. An answer that names any other page (the
// instrument, once this browser has been let in) is one for the instrument's entry and its
// stylesheet, so the browser loads that address whole.
//
// An invite link opens this page with the code after its #. It is read and taken out of the
// address before Inertia starts, and the page's code field sends it (lib/invite-link.ts).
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
