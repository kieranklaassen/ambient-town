// @vitest-environment jsdom
//
// The landing page: what a stranger is shown at the front door.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { hydrateRoot } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

// The page reads what the server said, and sends the form, through Inertia, which is not
// running here: what it would hand the page is set by each test.
const inertia = vi.hoisted(() => ({
  page: { props: { errors: {} }, flash: {} } as { props: { errors: Record<string, string> }; flash: { notice?: string } },
  posted: [] as { url: string; data: Record<string, string> }[],
}))

vi.mock('@inertiajs/react', async () => {
  const { useState } = await import('react')
  return {
    usePage: () => inertia.page,
    useForm: (initial: Record<string, string>) => {
      const [data, setAll] = useState(initial)
      return {
        data,
        processing: false,
        setData: (key: string, value: string) => setAll((before) => ({ ...before, [key]: value })),
        reset: () => setAll(initial),
        post: (url: string) => inertia.posted.push({ url, data }),
      }
    },
  }
})

import { FIGURES, INVITE, MARKS, SECTIONS, THEMES } from '@/pages/welcome/copy'
import { waveform } from '@/pages/welcome/loop'
import Welcome from '@/pages/welcome/show'

beforeEach(() => {
  inertia.page = { props: { errors: {} }, flash: {} }
  inertia.posted = []
})

afterEach(() => {
  cleanup()
  delete document.documentElement.dataset.lmTheme
})

describe('the landing page', () => {
  it('says what the instrument is, with every section and every figure on it', () => {
    render(<Welcome inside={false} />)

    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Paint sound onto a slow loop.')
    for (const section of SECTIONS) {
      expect(document.getElementById(section.id), section.id).not.toBeNull()
      expect(screen.getByRole('heading', { level: 2, name: section.title })).toBeTruthy()
      for (const group of section.groups) {
        for (const feature of group.features) {
          expect(within(document.getElementById(section.id)!).getAllByText(feature.name, { selector: 'dt', exact: false }).length).toBeGreaterThan(0)
        }
      }
    }
    for (const { figure, of } of FIGURES) {
      expect(screen.getByText(of, { selector: 'dt' }).nextElementSibling?.textContent).toBe(figure)
    }
  })

  it('leads to each section from the bar', () => {
    render(<Welcome inside={false} />)

    const links = within(screen.getByRole('navigation', { name: 'On this page' })).getAllByRole('link')
    expect(links.map((link) => link.getAttribute('href'))).toEqual(SECTIONS.map((section) => `#${section.id}`))
  })

  it('offers a stranger the way to give a code, and one already let in the open door', () => {
    render(<Welcome inside={false} />)
    expect(screen.getByRole('link', { name: 'Enter code' }).getAttribute('href')).toBe('/early-access/new')
    expect(screen.queryByRole('link', { name: INVITE.open })).toBeNull()

    cleanup()
    render(<Welcome inside />)
    expect(screen.getAllByRole('link', { name: INVITE.open }).every((link) => link.getAttribute('href') === '/')).toBe(true)
    expect(screen.queryByRole('link', { name: 'Enter code' })).toBeNull()
  })

  it('offers a person with an account the way to sign in, beside the way to give a code', () => {
    render(<Welcome inside={false} />)
    const ways = screen.getAllByRole('link', { name: 'Sign in' })
    expect(ways).toHaveLength(2)
    for (const way of ways) {
      expect(way.getAttribute('href')).toBe('/session/new')
      expect(way.parentElement?.textContent).toContain('Have a code?')
    }

    cleanup()
    render(<Welcome inside />)
    expect(screen.queryByRole('link', { name: 'Sign in' })).toBeNull()
  })

  it('does not say that nobody has an account, now that some people do', () => {
    render(<Welcome inside={false} />)

    const early = document.getElementById('early')!.textContent
    expect(early).not.toContain('Accounts are not open.')
    expect(early).toContain('With an invite you play without one')
  })

  it('explains every mark it puts on a feature, where the mark leads', () => {
    render(<Welcome inside={false} />)

    const explained = within(document.getElementById('early')!)
    for (const { label, means } of Object.values(MARKS)) {
      expect(explained.getByText(means)).toBeTruthy()
      for (const tag of screen.getAllByRole('link', { name: label })) expect(tag.getAttribute('href')).toBe('#early')
    }
  })
})

describe('asking for an invite', () => {
  it('is a plain form the browser can send without the page’s script', () => {
    render(<Welcome inside={false} />)

    for (const field of screen.getAllByLabelText(INVITE.label) as HTMLInputElement[]) {
      expect(field.type).toBe('email')
      expect(field.name).toBe('email_address')
      expect(field.required).toBe(true)
      expect(field.form?.method).toBe('post')
      expect(field.form?.getAttribute('action')).toBe('/invites')
    }
    expect(screen.getAllByLabelText(INVITE.label)).toHaveLength(2)
  })

  it('sends the address without leaving the page', () => {
    render(<Welcome inside={false} />)

    const field = screen.getAllByLabelText(INVITE.label)[0] as HTMLInputElement
    fireEvent.change(field, { target: { value: 'someone@example.com' } })
    fireEvent.submit(field.form!)

    expect(inertia.posted).toEqual([{ url: '/invites', data: { email_address: 'someone@example.com' } }])
  })

  it('says thanks in place of the form once the server has the address', () => {
    inertia.page = { props: { errors: {} }, flash: { notice: 'You are on the list.' } }
    render(<Welcome inside={false} />)

    expect(screen.getAllByRole('status').map((said) => said.textContent)).toEqual(['You are on the list.', 'You are on the list.'])
    expect(screen.queryByLabelText(INVITE.label)).toBeNull()
  })

  it('says what was wrong with an address, on the field it was typed in', () => {
    inertia.page = { props: { errors: { email_address: 'That does not look like an email address.' } }, flash: {} }
    render(<Welcome inside={false} />)

    const field = screen.getAllByLabelText(INVITE.label)[0]
    expect(field.getAttribute('aria-invalid')).toBe('true')
    expect(document.getElementById(field.getAttribute('aria-describedby')!)?.textContent).toBe('That does not look like an email address.')
  })
})

describe('the themes', () => {
  it('shows the instrument in the theme that is picked, and puts the page in it', () => {
    render(<Welcome inside={false} />)

    const picker = within(screen.getByRole('group', { name: 'Theme' }))
    expect(picker.getAllByRole('button').map((button) => button.textContent)).toEqual(THEMES.map((theme) => theme.label))
    expect(picker.getByRole('button', { name: 'Graphite' }).getAttribute('aria-pressed')).toBe('true')
    expect(document.documentElement.dataset.lmTheme).toBe('graphite')
    const before = (document.querySelector('figure img') as HTMLImageElement).getAttribute('src')

    fireEvent.click(picker.getByRole('button', { name: 'Paper' }))

    expect(picker.getByRole('button', { name: 'Paper' }).getAttribute('aria-pressed')).toBe('true')
    expect(picker.getByRole('button', { name: 'Graphite' }).getAttribute('aria-pressed')).toBe('false')
    expect(document.documentElement.dataset.lmTheme).toBe('paper')
    const picture = document.querySelector('figure img') as HTMLImageElement
    expect(picture.getAttribute('src')).not.toBe(before)
    expect(picture.alt).toContain('Paper theme')
  })
})

describe('rendered on the server', () => {
  it('is the same markup each time, so a kept rendering fits every visit', () => {
    expect(renderToString(<Welcome inside={false} />)).toBe(renderToString(<Welcome inside={false} />))
    expect(waveform(11, 0.05)).toBe(waveform(11, 0.05))
    expect(waveform(11, 0.05)).not.toBe(waveform(23, 0.05))
  })

  it('is taken over in the browser without a word of complaint', async () => {
    const complaints = vi.spyOn(console, 'error').mockImplementation(() => {})
    const container = document.createElement('div')
    container.innerHTML = renderToString(<Welcome inside={false} />)
    document.body.append(container)

    let root: ReturnType<typeof hydrateRoot> | undefined
    await act(async () => {
      root = hydrateRoot(container, <Welcome inside={false} />, { onRecoverableError: (error) => console.error(error) })
    })

    expect(complaints.mock.calls).toEqual([])
    await act(async () => root?.unmount())
    container.remove()
    complaints.mockRestore()
  })

  it('asks for the first picture at once and the rest only as they come near', () => {
    render(<Welcome inside={false} />)

    const [first, ...rest] = [...document.querySelectorAll('img')]
    expect(first.getAttribute('loading')).toBe('eager')
    expect(first.getAttribute('fetchpriority')).toBe('high')
    expect(rest.length).toBeGreaterThan(5)
    for (const picture of rest) expect(picture.getAttribute('loading')).toBe('lazy')
    for (const picture of [first, ...rest]) {
      expect(Number(picture.getAttribute('width'))).toBeGreaterThan(0)
      expect(Number(picture.getAttribute('height'))).toBeGreaterThan(0)
    }
  })
})
