// @vitest-environment jsdom
//
// The page that asks for the early-access password.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, expect, it, vi } from 'vitest'

// The page's title and its form go through Inertia, which is not running here.
vi.mock('@inertiajs/react', () => ({
  Head: () => null,
  usePage: () => ({ props: { errors: {} } }),
  useForm: (data: Record<string, string>) => ({ data, setData: () => {}, post: () => {}, processing: false, errors: {} }),
}))

import EarlyAccess from '@/pages/auth/early-access'

afterEach(cleanup)

it('leads a person with an account to the sign-in page, which asks for no password of the site', () => {
  render(<EarlyAccess />)

  expect(screen.getByRole('link', { name: 'Sign in' }).getAttribute('href')).toBe('/session/new')
  expect(screen.getByRole('button', { name: 'Unlock' })).toBeTruthy()
})
