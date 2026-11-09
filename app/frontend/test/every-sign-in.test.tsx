// @vitest-environment jsdom
//
// Sign in with Every: the cell under the sign-in panels of the instrument, and the button on
// the login page. Both are forms the browser posts to the server, which sends it on to Every;
// both are there only where the server says it has Every's client.

import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import Login from '@/pages/auth/login'
import { EVERY_SIGN_IN_PATH, EverySignIn, EverySignInCell } from '@/pages/live/every-sign-in'
import { undescribedControls } from './info-coverage'

const page = vi.hoisted(() => ({ errors: {} as Record<string, string> }))

vi.mock('@inertiajs/react', () => ({
  Head: () => null,
  usePage: () => ({ props: { errors: page.errors } }),
  useForm: () => ({ data: { email_address: '', password: '' }, setData: () => {}, post: () => {}, processing: false, errors: {} }),
}))

function withToken(token: string) {
  const meta = document.createElement('meta')
  meta.name = 'csrf-token'
  meta.content = token
  document.head.append(meta)
}

afterEach(() => {
  page.errors = {}
  cleanup()
  document.head.innerHTML = ''
})

describe('the instrument’s Sign in with Every cell', () => {
  it('is not there where the server offers no Sign in with Every, the static build and the desktop app among them', () => {
    const { container } = render(<EverySignInCell />)
    expect(container.innerHTML).toBe('')
  })

  it('posts to the server with the page’s token and the page to come back to, and says what the press does', () => {
    withToken('a-token')
    window.history.replaceState(null, '', '/?piece=3')
    const { container } = render(
      <EverySignIn value>
        <EverySignInCell />
      </EverySignIn>,
    )

    const form = screen.getByTestId('every-sign-in-form') as HTMLFormElement
    expect(form.getAttribute('action')).toBe(EVERY_SIGN_IN_PATH)
    expect(form.method).toBe('post')
    expect(new FormData(form).get('authenticity_token')).toBe('a-token')
    expect(new FormData(form).get('back')).toBe('/?piece=3')
    expect(screen.getByTestId('every-sign-in').textContent).toBe('Sign in with Every')
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('the login page', () => {
  it('has no Sign in with Every unless the server offers it', () => {
    render(<Login />)
    expect(screen.queryByText('Sign in with Every')).toBeNull()
  })

  it('offers it as a form of its own, posted to the server with the page’s token', () => {
    withToken('a-token')
    const { container } = render(<Login everySignIn />)

    const button = screen.getByText('Sign in with Every') as HTMLButtonElement
    const form = container.querySelector<HTMLFormElement>('#every-sign-in')!
    expect(button.form).toBe(form)
    expect(form.getAttribute('action')).toBe(EVERY_SIGN_IN_PATH)
    expect(new FormData(form).get('authenticity_token')).toBe('a-token')
  })

  it('shows the sentence a sign-in refused on its way back from Every was sent here with', () => {
    page.errors = { email_address: 'The sign-in with Every was called off, so you are not signed in.' }
    render(<Login everySignIn />)
    expect(screen.getByRole('alert').textContent).toBe('The sign-in with Every was called off, so you are not signed in.')
  })
})
