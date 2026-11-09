import { createInertiaApp } from '@inertiajs/react'
import { dropCodeFromAddress } from '../lib/invite-link'
import { pages } from '../pages/welcome/pages'

// The landing page's own entry. It carries that page and nothing of the instrument, and
// takes over the markup the server rendered. An answer that names any other page (the
// instrument) is one for the instrument's entry and its stylesheet, so the browser loads
// that address whole.
//
// An old invite link carries the early access code after its #, which is taken out of the
// address before Inertia starts (lib/invite-link.ts).
dropCodeFromAddress()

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
