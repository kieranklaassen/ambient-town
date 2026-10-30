// @vitest-environment jsdom
//
// The page an invitation's address opens.
//
// It runs under Inertia itself, not a stand-in. Inertia reads the address as it starts, keeps
// it, and writes it into the browser's history, the token after the # included, so what the
// page does about that can only be seen with Inertia there. Inertia keeps the page it was
// started with for as long as its module lives, which here is the whole file: the first test
// is the one that opens the address as a browser does, and the ones after it take the same
// app to the page afresh. What stands in is the network: `fetch` for the lookup, and the
// XMLHttpRequest Inertia sends the form with.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { createInertiaApp, router } from '@inertiajs/react'
import { act, fireEvent, screen, waitFor } from '@testing-library/react'
import { StrictMode } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterAll, beforeEach, describe, expect, it, vi } from 'vitest'

import Join from '@/pages/auth/join'

const SITE = window.location.origin
const DEAD = 'This invitation is no longer good. Ask whoever sent it for another. If you have an account already, sign in.'

/** The page as the server sends it, at first and again after a form it refused. */
function page(props: { closed?: string; errors?: Record<string, string> } = {}) {
  return {
    component: 'auth/join',
    props: { errors: {}, closed: null, ...props },
    url: '/join',
    version: 'tested',
    flash: {},
    encryptHistory: true,
    clearHistory: false,
  }
}

/** A lookup the page sent, and what the address bar read at that moment. */
interface Asked {
  url: string
  method: string
  forgeryToken: string | null
  body: unknown
  addressBar: string
}

/** A form Inertia sent, held until the test answers it. */
class Sent {
  static all: Sent[] = []

  method = ''
  url = ''
  body: unknown = null
  status = 0
  responseText = ''
  upload = {}
  onload: (() => void) | null = null
  onerror: (() => void) | null = null
  onabort: (() => void) | null = null
  #headers = ''

  open(method: string, url: string) {
    this.method = method
    this.url = url
  }

  setRequestHeader() {}

  send(body: string) {
    this.body = JSON.parse(body)
    Sent.all.push(this)
  }

  abort() {
    this.onabort?.()
  }

  getAllResponseHeaders() {
    return this.#headers
  }

  /** What Inertia receives once the browser has followed the server's redirect back to the page: the page, with what was refused. */
  refuse(errors: Record<string, string>) {
    this.status = 200
    this.#headers = 'x-inertia: true\r\ncontent-type: application/json'
    this.responseText = JSON.stringify(page({ errors }))
    this.onload?.()
  }
}

let root: Root | null = null
let asked: Asked[] = []
/** What the server says to a lookup. */
let answer: () => Promise<Response> = () => found()

function found(signedInAsOther = false): Promise<Response> {
  return Promise.resolve(Response.json({ email_address: 'friend@example.com', signed_in_as_other: signedInAsOther }))
}

function dead(): Promise<Response> {
  return Promise.resolve(Response.json({ error: DEAD }, { status: 404 }))
}

/**
 * Opens the page at an address. The first time that starts Inertia on it, with the app's own
 * settings (`entrypoints/inertia.tsx`). After that the same app is taken to the address and
 * the page mounted anew, which leaves Inertia holding the address as it does after a start.
 */
async function open(address: string, props: { closed?: string } = {}) {
  if (root) {
    await act(async () => {
      await new Promise<void>((resolve) => {
        router.replace({ url: address, props: page(props).props, preserveState: false, onFinish: () => resolve() })
      })
    })
    return
  }

  window.history.replaceState(null, '', address)
  const el = document.createElement('div')
  el.id = 'app'
  document.body.append(el)
  await act(async () => {
    await createInertiaApp({
      page: page(props),
      resolve: () => Join,
      progress: false,
      defaults: { form: { forceIndicesArrayFormatInFormData: false, withAllErrors: true } },
      setup: ({ el, App, props }) => {
        root = createRoot(el!)
        root.render(
          <StrictMode>
            <App {...props} />
          </StrictMode>,
        )
      },
    })
  })
}

/** Long enough for Inertia to have written what it meant to into the browser's history. */
async function settled() {
  await act(async () => {
    await new Promise((resolve) => setTimeout(resolve, 50))
  })
}

function fill(label: string, value: string) {
  fireEvent.change(screen.getByLabelText(label), { target: { value } })
}

beforeEach(() => {
  asked = []
  Sent.all = []
  answer = () => found()
  document.head.innerHTML = '<meta name="csrf-token" content="the-forgery-token-of-this-page">'
  vi.stubGlobal('XMLHttpRequest', Sent)
  vi.stubGlobal('fetch', (url: string, init: RequestInit) => {
    asked.push({
      url,
      method: init.method ?? 'GET',
      forgeryToken: new Headers(init.headers).get('X-CSRF-Token'),
      body: JSON.parse(String(init.body)),
      addressBar: window.location.href,
    })
    return answer()
  })
})

afterAll(async () => {
  await act(async () => root?.unmount())
  vi.unstubAllGlobals()
})

describe('the address', () => {
  it('has the token taken out of the address bar before the server is asked anything, and it stays out', async () => {
    await open('/join#the-first-token')

    await waitFor(() => expect(asked).toHaveLength(1))
    expect(asked[0]).toEqual({
      url: '/join/invitation',
      method: 'POST',
      forgeryToken: 'the-forgery-token-of-this-page',
      body: { token: 'the-first-token' },
      addressBar: `${SITE}/join`,
    })

    await screen.findByLabelText('Name')
    await settled()
    expect(window.location.href).toBe(`${SITE}/join`)
    expect(asked).toHaveLength(1)
  })

  it('with nothing after the #, asks the server nothing and says to open the address again as it was sent', async () => {
    for (const address of ['/join', '/join#']) {
      await open(address)
      await settled()

      expect(screen.getByRole('status').textContent).toContain('Open it again exactly as it was sent')
      expect(screen.getByRole('link', { name: 'Sign in' }).getAttribute('href')).toBe('/session/new')
      expect(screen.queryByLabelText('Name')).toBeNull()
    }
    expect(asked).toEqual([])
    expect(Sent.all).toEqual([])
  })
})

describe('an invitation that is dead', () => {
  it('shows the one sentence, for one that was used as for one never made, and where to sign in', async () => {
    answer = dead
    const shown: (string | null)[] = []

    for (const address of ['/join#one-that-was-used', '/join#one-never-made']) {
      await open(address)

      await waitFor(() => expect(screen.getByRole('status').textContent).toBe(DEAD))
      shown.push(document.getElementById('app')!.textContent)
      expect(screen.getByRole('link', { name: 'Sign in' }).getAttribute('href')).toBe('/session/new')
      expect(screen.queryByLabelText('Name')).toBeNull()
      expect(screen.queryByLabelText('Password')).toBeNull()
    }

    expect(shown[0]).toBe(shown[1])
    expect(asked.map((lookup) => lookup.body)).toEqual([{ token: 'one-that-was-used' }, { token: 'one-never-made' }])
  })

  it('shows the sentence without asking, where the site says no invitation is good there', async () => {
    await open('/join#a-token', { closed: DEAD })
    await settled()

    expect(screen.getByRole('status').textContent).toBe(DEAD)
    expect(screen.queryByLabelText('Name')).toBeNull()
    expect(asked).toEqual([])
    expect(window.location.href).toBe(`${SITE}/join`)
  })

  it('says so when the server gives no sentence, or cannot be reached, and waits on nothing', async () => {
    answer = () => Promise.resolve(new Response('<html>Not acceptable</html>', { status: 406 }))
    await open('/join#a-token')
    await waitFor(() => expect(screen.getByRole('status').textContent).toContain('The server answered 406.'))

    answer = () => Promise.reject(new TypeError('Failed to fetch'))
    await open('/join#a-token')
    await waitFor(() => expect(screen.getByRole('status').textContent).toContain('The server could not be reached.'))
    expect(screen.queryByLabelText('Name')).toBeNull()
  })
})

describe('an invitation that is live', () => {
  it('shows the address to sign in with, and asks for a name and a password', async () => {
    await open('/join#a-token')

    const address = (await screen.findByLabelText('Email')) as HTMLInputElement
    expect(address.value).toBe('friend@example.com')
    expect(address.readOnly).toBe(true)
    expect((screen.getByLabelText('Name') as HTMLInputElement).required).toBe(true)
    expect((screen.getByLabelText('Password') as HTMLInputElement).type).toBe('password')
    expect(screen.getByRole('button', { name: 'Make the account' })).toBeTruthy()
    expect(document.getElementById('app')!.textContent).not.toContain('signed in')
  })

  it('shows the password that is typed when asked to, and hides it again', async () => {
    await open('/join#a-token')
    await screen.findByLabelText('Password')
    fill('Password', 'a long password')

    const show = screen.getByRole('button', { name: 'Show' })
    expect(show.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(show)

    const typed = screen.getByLabelText('Password') as HTMLInputElement
    expect(typed.type).toBe('text')
    expect(typed.value).toBe('a long password')
    expect(show.getAttribute('aria-pressed')).toBe('true')

    fireEvent.click(show)
    expect((screen.getByLabelText('Password') as HTMLInputElement).type).toBe('password')
  })

  it('says before anything is sent that accepting signs out whoever is signed in here', async () => {
    answer = () => found(true)
    await open('/join#a-token')

    await screen.findByLabelText('Name')
    expect(screen.getByRole('note').textContent).toBe('This browser is signed in to another account. Making this one signs that account out here.')
    expect(Sent.all).toEqual([])
  })

  it('sends the token it read from the address with the name and the password', async () => {
    await open('/join#the-token-to-accept')
    await screen.findByLabelText('Name')

    fill('Name', 'Friend')
    fill('Password', 'a long password')
    fireEvent.submit(screen.getByLabelText('Name').closest('form')!)

    await waitFor(() => expect(Sent.all).toHaveLength(1))
    expect(Sent.all[0].method).toBe('POST')
    expect(new URL(Sent.all[0].url, SITE).pathname).toBe('/join')
    expect(Sent.all[0].body).toEqual({ token: 'the-token-to-accept', name: 'Friend', password: 'a long password' })
  })

  it('says what the server refused beside what was typed, and sends the same token again', async () => {
    await open('/join#the-token-to-accept')
    await screen.findByLabelText('Name')
    fill('Name', 'a@b')
    fill('Password', 'short')
    fireEvent.submit(screen.getByLabelText('Name').closest('form')!)
    await waitFor(() => expect(Sent.all).toHaveLength(1))

    await act(async () => {
      Sent.all[0].refuse({ name: 'A name has no @ in it.', password: 'A password is 10 characters or more, and 72 bytes at most.' })
    })

    const name = (await screen.findByLabelText('Name')) as HTMLInputElement
    await waitFor(() => expect(name.getAttribute('aria-invalid')).toBe('true'))
    expect(document.getElementById(name.getAttribute('aria-describedby')!)?.textContent).toBe('A name has no @ in it.')
    const password = screen.getByLabelText('Password') as HTMLInputElement
    expect(document.getElementById(password.getAttribute('aria-describedby')!)?.textContent).toBe(
      'A password is 10 characters or more, and 72 bytes at most.',
    )
    expect(name.value).toBe('a@b')
    expect(asked).toHaveLength(1)

    fill('Name', 'Friend')
    fill('Password', 'a long password')
    fireEvent.submit(name.closest('form')!)

    await waitFor(() => expect(Sent.all).toHaveLength(2))
    expect(Sent.all[1].body).toEqual({ token: 'the-token-to-accept', name: 'Friend', password: 'a long password' })
  })

  it('shows the one sentence in place of the form when the invitation died before it was accepted', async () => {
    await open('/join#a-token')
    await screen.findByLabelText('Name')
    fill('Name', 'Friend')
    fill('Password', 'a long password')
    fireEvent.submit(screen.getByLabelText('Name').closest('form')!)
    await waitFor(() => expect(Sent.all).toHaveLength(1))

    await act(async () => {
      Sent.all[0].refuse({ token: DEAD })
    })

    await waitFor(() => expect(screen.getByRole('status').textContent).toBe(DEAD))
    expect(screen.queryByLabelText('Name')).toBeNull()
    expect(screen.getByRole('link', { name: 'Sign in' }).getAttribute('href')).toBe('/session/new')
  })
})
