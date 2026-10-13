// @vitest-environment jsdom
//
// The two entries a visitor's browser starts a page with, opened by an invite link.
//
// Inertia keeps the address it is started on and writes it into the browser's history, so
// each entry has to have the code out of the address before it starts Inertia. Here Inertia's
// start is a stand-in that notes what the address bar read when it was called; the rest of
// Inertia is its own.

import { beforeEach, expect, it, vi } from 'vitest'

const started = vi.hoisted(() => ({ at: [] as string[] }))

vi.mock('@inertiajs/react', async (importOriginal) => ({
  ...(await importOriginal<typeof import('@inertiajs/react')>()),
  createInertiaApp: () => {
    started.at.push(window.location.href)
    return Promise.resolve()
  },
}))

const SITE = window.location.origin

beforeEach(() => {
  started.at = []
  // Each entry runs once, as it is read: the next test reads its own afresh.
  vi.resetModules()
})

it('the landing page’s entry has the code out of the address before it starts Inertia', async () => {
  window.history.replaceState(null, '', '/#code=a-code')

  await import('@/entrypoints/welcome')

  expect(started.at).toEqual([`${SITE}/`])
})

it('the instrument’s entry has the code out of the address before it starts Inertia', async () => {
  window.history.replaceState(null, '', '/early-access/new#code=a-code')

  await import('@/entrypoints/inertia')

  expect(started.at).toEqual([`${SITE}/early-access/new`])
})
