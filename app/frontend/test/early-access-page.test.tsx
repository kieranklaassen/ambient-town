// @vitest-environment jsdom
//
// The page that asks for the early-access password, and with the Every door on, the two
// other ways in under it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

// The page's title, its forms and what the server said go through Inertia, which is not
// running here: what it would hand the page is set by each test, and what a form sends is kept.
const inertia = vi.hoisted(() => ({
  page: { props: { errors: {} } } as { props: { errors: Record<string, string> } },
  processing: false,
  // Told where a form was sent and what it held then.
  post: vi.fn(),
  // What each post still has to hear: its answer, when a test says it has come.
  answers: [] as (() => void)[],
}))

vi.mock('@inertiajs/react', async () => {
  const { useState } = await import('react')
  return {
    Head: () => null,
    usePage: () => inertia.page,
    useForm: (initial: Record<string, string>) => {
      const [data, setAll] = useState(initial)
      return {
        data,
        processing: inertia.processing,
        // A page loaded whole has nothing here: a form's own errors come only with its own post.
        errors: {},
        setData: (key: string, value: string) => setAll((before) => ({ ...before, [key]: value })),
        post: (url: string, options?: { onStart?: () => void; onFinish?: () => void }) => {
          inertia.post(url, data)
          options?.onStart?.()
          inertia.answers.push(() => options?.onFinish?.())
        },
      }
    },
  }
})

import { DOOR } from '@/lib/every-door'
import EarlyAccess from '@/pages/auth/early-access'

/** What a field is described by: the text of each element its `aria-describedby` names. */
function describedBy(field: HTMLElement): string[] {
  return (field.getAttribute('aria-describedby') ?? '')
    .split(' ')
    .filter(Boolean)
    .map((id) => document.getElementById(id)?.textContent ?? '')
}

beforeEach(() => {
  inertia.page = { props: { errors: {} } }
  inertia.processing = false
  inertia.post.mockClear()
  inertia.answers = []
})

afterEach(cleanup)

it('leads a person with an account to the sign-in page, which asks for no password of the site', () => {
  render(<EarlyAccess />)

  expect(screen.getByRole('link', { name: 'Sign in' }).getAttribute('href')).toBe('/session/new')
  expect(screen.getByRole('button', { name: 'Unlock' })).toBeTruthy()
})

describe('with the door off', () => {
  it('is the page it was, said or not: the code, Unlock and the way to sign in, and nothing of the door', () => {
    for (const props of [{}, { door: false }]) {
      render(<EarlyAccess {...props} />)

      expect((screen.getByLabelText('Password') as HTMLInputElement).type).toBe('password')
      expect(screen.getAllByRole('button').map((button) => button.textContent)).toEqual(['Unlock'])
      const signIn = screen.getByRole('link', { name: 'Sign in' })
      expect(signIn.getAttribute('href')).toBe('/session/new')
      expect(signIn.parentElement?.textContent).toBe('Have an account? Sign in.')

      expect(screen.queryByLabelText(DOOR.label)).toBeNull()
      expect(screen.queryByRole('button', { name: DOOR.signIn })).toBeNull()
      expect(screen.queryByText(DOOR.note)).toBeNull()
      expect(screen.getAllByRole('link')).toHaveLength(1)
      expect(document.querySelectorAll('form')).toHaveLength(1)
      cleanup()
    }
  })
})

describe('with the door on', () => {
  it('also asks for an address, in a field described by what coming in does with it', () => {
    render(<EarlyAccess door />)

    const field = screen.getByLabelText(DOOR.label) as HTMLInputElement
    expect(field.type).toBe('email')
    expect(field.name).toBe('email_address')
    expect(field.required).toBe(true)
    expect(field.maxLength).toBe(254)
    expect(field.getAttribute('autocomplete')).toBe('email')
    expect(field.placeholder).toBe(DOOR.placeholder)
    expect(describedBy(field)).toEqual([DOOR.note])
    expect(within(field.form!).getByRole('button', { name: DOOR.button })).toBeTruthy()
    // The code is still what the page asks for first.
    expect(document.activeElement).toBe(screen.getByLabelText('Password'))
    expect(screen.getByRole('button', { name: 'Unlock' })).toBeTruthy()
    expect(screen.queryByRole('alert')).toBeNull()
  })

  it('links Every’s terms and its privacy notice after that sentence, each in a tab of its own', () => {
    render(<EarlyAccess door />)

    for (const { label, href } of [DOOR.terms, DOOR.privacy]) {
      const link = screen.getByRole('link', { name: label }) as HTMLAnchorElement
      expect(link.getAttribute('href')).toBe(href)
      expect(link.target).toBe('_blank')
      expect(link.rel).toBe('noopener')
    }
    expect(screen.getByRole('link', { name: DOOR.terms.label }).parentElement?.textContent).toBe(
      `${DOOR.note} ${DOOR.read} ${DOOR.terms.label} ${DOOR.and} ${DOOR.privacy.label}.`,
    )
  })

  it('offers Sign in with Every as a plain form of its own, which leaves the page', () => {
    render(<EarlyAccess door />)

    const button = screen.getByRole('button', { name: DOOR.signIn }) as HTMLButtonElement
    const form = button.form!
    expect(button.type).toBe('submit')
    expect(form.method).toBe('post')
    expect(form.getAttribute('action')).toBe('/every/sign-in')
    // What tells the server to send a refusal back here, and not to the landing page.
    expect(new FormData(form).get('from')).toBe('code')
    expect(form.textContent).toBe(`${DOOR.member}${DOOR.signIn}`)

    // Nothing stops the browser sending it, and nothing of it goes through Inertia.
    expect(fireEvent.submit(form)).toBe(true)
    expect(inertia.post).not.toHaveBeenCalled()
  })

  it('keeps its three forms apart: none is inside another', () => {
    render(<EarlyAccess door />)

    const forms = [
      (screen.getByLabelText('Password') as HTMLInputElement).form,
      (screen.getByLabelText(DOOR.label) as HTMLInputElement).form,
      (screen.getByRole('button', { name: DOOR.signIn }) as HTMLButtonElement).form,
    ]
    expect(new Set(forms).size).toBe(3)
    expect(document.querySelectorAll('form')).toHaveLength(3)
    for (const form of forms) expect(form?.parentElement?.closest('form')).toBeNull()
  })

  it('sends the address without leaving the page, and says which page it was typed on', () => {
    render(<EarlyAccess door />)

    const field = screen.getByLabelText(DOOR.label) as HTMLInputElement
    // Without the page's script the same form posts the same two things.
    expect(field.form?.method).toBe('post')
    expect(field.form?.getAttribute('action')).toBe('/every/arrivals')
    expect(new FormData(field.form!).get('from')).toBe('code')

    fireEvent.change(field, { target: { value: 'someone@example.com' } })
    expect(fireEvent.submit(field.form!)).toBe(false)

    expect(inertia.post.mock.calls).toEqual([['/every/arrivals', { email_address: 'someone@example.com', from: 'code' }]])
  })

  it('says it is coming in while the address is on its way', () => {
    inertia.processing = true
    render(<EarlyAccess door />)

    const button = within((screen.getByLabelText(DOOR.label) as HTMLInputElement).form!).getByRole('button') as HTMLButtonElement
    expect(button.textContent).toBe(DOOR.sending)
  })

  it('holds every way in while one is on its way, so a second press cannot drop the first one’s answer', () => {
    render(<EarlyAccess door />)
    const waysIn = () => screen.getAllByRole('button') as HTMLButtonElement[]
    expect(waysIn().map((button) => button.textContent)).toEqual(['Unlock', DOOR.button, DOOR.signIn])
    expect(waysIn().every((button) => !button.disabled)).toBe(true)

    const field = screen.getByLabelText(DOOR.label) as HTMLInputElement
    fireEvent.change(field, { target: { value: 'someone@example.com' } })
    fireEvent.submit(field.form!)
    expect(waysIn().map((button) => button.disabled)).toEqual([true, true, true])

    act(() => inertia.answers.forEach((answer) => answer()))
    expect(waysIn().every((button) => !button.disabled)).toBe(true)

    // The code's form holds the others the same way.
    const code = screen.getByLabelText('Password') as HTMLInputElement
    fireEvent.change(code, { target: { value: 'a code of the test’s own' } })
    fireEvent.submit(code.form!)
    expect(waysIn().map((button) => button.disabled)).toEqual([true, true, true])
  })

  it('still sends the code alone, where it was sent', () => {
    render(<EarlyAccess door />)

    const field = screen.getByLabelText('Password') as HTMLInputElement
    fireEvent.change(field, { target: { value: 'a code of the test’s own' } })
    fireEvent.submit(field.form!)

    expect(inertia.post.mock.calls).toEqual([['/early-access', { password: 'a code of the test’s own' }]])
  })

  it('says on a first load what was wrong with an address, by its field, which still says what coming in does', () => {
    inertia.page = { props: { errors: { email_address: 'That does not look like an email address.' } } }
    render(<EarlyAccess door />)

    const field = screen.getByLabelText(DOOR.label) as HTMLInputElement
    const said = screen.getByRole('alert')
    expect(said.textContent).toBe('That does not look like an email address.')
    expect(field.form?.contains(said)).toBe(true)
    expect(field.getAttribute('aria-invalid')).toBe('true')
    expect(describedBy(field)).toEqual([DOOR.note, 'That does not look like an email address.'])
  })

  it('says on a first load why Every let nobody in, by Sign in with Every', () => {
    inertia.page = { props: { errors: { every: 'You declined at Every, so you were not let in.' } } }
    render(<EarlyAccess door />)

    const said = screen.getByRole('alert')
    expect(said.textContent).toBe('You declined at Every, so you were not let in.')
    expect((screen.getByRole('button', { name: DOOR.signIn }) as HTMLButtonElement).form?.contains(said)).toBe(true)
    // The address is not what was wrong.
    const field = screen.getByLabelText(DOOR.label)
    expect(field.getAttribute('aria-invalid')).toBeNull()
    expect(describedBy(field)).toEqual([DOOR.note])
  })

  it('says whose account the sign-in is for, now that another account is named beside it', () => {
    render(<EarlyAccess door />)

    const signIn = screen.getByRole('link', { name: 'Sign in' })
    expect(signIn.getAttribute('href')).toBe('/session/new')
    expect(signIn.parentElement?.textContent).toBe(`${DOOR.account} Sign in.`)
  })
})
