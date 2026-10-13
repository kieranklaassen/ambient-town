// @vitest-environment jsdom
//
// An invite link: an address that ends in the early access code after a #.
//
// The pages are opened here under Inertia itself, not a stand-in, as the join page is in its
// test: Inertia reads the address as it starts, keeps it, and writes it into the browser's
// history, what follows the # included, so that the code is out of the address and stays
// out can only be seen with Inertia there. Inertia keeps the page it was started with for
// as long as its module lives, which here is the whole file: the first page test starts it
// as a browser does, on a page that asks for no code, and the ones after it take the same
// app to the page that asks for one, mounted afresh. What stands in is the XMLHttpRequest
// Inertia sends with.
//
// The landing page's field is in welcome-page.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as a page.

import { createInertiaApp, router } from '@inertiajs/react'
import { act, fireEvent, screen, waitFor } from '@testing-library/react'
import { StrictMode } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterAll, beforeEach, describe, expect, it, vi } from 'vitest'

import { codeIn, takeCodeFromAddress } from '@/lib/invite-link'
import EarlyAccess from '@/pages/auth/early-access'

const SITE = window.location.origin
const PAGE = '/early-access/new'
const WRONG = 'That is not the password.'

/** The page that asks for the code, as the server sends it: at first, and again after a code it refused. */
function page(errors: Record<string, string> = {}) {
  return {
    component: 'auth/early-access',
    props: { errors },
    url: PAGE,
    version: 'tested',
    flash: {},
    // Left readable, so a test can see that the code is not in what Inertia keeps there.
    encryptHistory: false,
    clearHistory: false,
  }
}

/** A page that asks for no code, as the instrument is for a browser already let in. */
function Inside() {
  return <p>Inside</p>
}

/** A request Inertia sent, held until the test answers it, and what the address bar read as it went. */
class Sent {
  static all: Sent[] = []

  method = ''
  url = ''
  body: unknown = null
  addressBar = ''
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
    this.addressBar = window.location.href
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
    this.answer(page(errors))
  }

  /** The server's answer: a page. */
  answer(with_: ReturnType<typeof page>) {
    this.status = 200
    this.#headers = 'x-inertia: true\r\ncontent-type: application/json'
    this.responseText = JSON.stringify(with_)
    this.onload?.()
  }
}

let root: Root | null = null

/**
 * Starts the app as an entry does, on a page that asks for no code: the code is read off the
 * address first, then Inertia is started.
 */
async function start(address: string) {
  window.history.replaceState(null, '', address)
  takeCodeFromAddress()

  const el = document.createElement('div')
  el.id = 'app'
  document.body.append(el)
  await act(async () => {
    await createInertiaApp({
      page: { ...page(), component: 'inside', url: window.location.pathname },
      resolve: (name) => (name === 'auth/early-access' ? EarlyAccess : Inside),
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

/**
 * Opens the page that asks for the code at an address, as a browser opening that address
 * would show it: the code is read off the address, then the app is taken to the page and
 * the page mounted anew.
 */
async function open(address: string) {
  window.history.replaceState(window.history.state, '', address)
  takeCodeFromAddress()

  await act(async () => {
    await new Promise<void>((resolve) => {
      router.replace({ ...page(), url: window.location.pathname + window.location.hash, preserveState: false, onFinish: () => resolve() })
    })
  })
}

/** A link pasted into the address bar of the page that is open: only what follows the # changes, and the browser loads nothing. */
async function pasted(fragment: string) {
  await act(async () => {
    window.location.hash = fragment
  })
}

/** Long enough for Inertia to have written what it meant to into the browser's history. */
async function settled() {
  await act(async () => {
    await new Promise((resolve) => setTimeout(resolve, 50))
  })
}

function field() {
  return screen.getByLabelText('Password') as HTMLInputElement
}

beforeEach(() => {
  Sent.all = []
  vi.stubGlobal('XMLHttpRequest', Sent)
})

afterAll(async () => {
  await act(async () => root?.unmount())
  vi.unstubAllGlobals()
})

describe('the code in an address', () => {
  it('is what follows #code=, read as it was written for a link', () => {
    expect(codeIn('#code=a-code-of-the-tests-own')).toBe('a-code-of-the-tests-own')
    expect(codeIn('#code=two%20words%20%26%20a%20sign')).toBe('two words & a sign')
    expect(codeIn('#code=caf%C3%A9')).toBe('café')
    // All of what follows is the code: it is not a list of things.
    expect(codeIn('#code=a=b&c=d#e')).toBe('a=b&c=d#e')
    // A plus is a plus. A space is written %20.
    expect(codeIn('#code=one+one')).toBe('one+one')
  })

  it('keeps a % that begins no escape, and still reads the escapes around it', () => {
    expect(codeIn('#code=100%')).toBe('100%')
    expect(codeIn('#code=%zz')).toBe('%zz')
    // A link written by hand, `#code=100% sure`, as a browser hands it over: it escapes the space and leaves the %.
    expect(codeIn('#code=100%%20sure')).toBe('100% sure')
    expect(codeIn('#code=caf%C3%A9%20100%')).toBe('café 100%')
    // Bytes that are no character are left as they were written.
    expect(codeIn('#code=a%FFb%20c')).toBe('a%FFb c')
  })

  it('is not there in any other address: the landing page’s own #code, an empty one, another part of a page', () => {
    for (const fragment of ['', '#', '#code', '#code=', '#early', '#Code=x', '#xcode=x', '#a&code=x', 'code=x']) {
      expect(codeIn(fragment), fragment).toBeNull()
    }
  })
})

describe('an address read before the page starts', () => {
  it('has the code taken out of it, and keeps its path, its query and what the browser’s history held', () => {
    window.history.replaceState({ held: 'by the page before' }, '', '/a/page?with=a-query#code=the-code')
    takeCodeFromAddress()

    expect(window.location.href).toBe(`${SITE}/a/page?with=a-query`)
    expect(window.history.state).toEqual({ held: 'by the page before' })
  })

  it('has the code taken out where its path begins with two slashes, which read alone would be another site’s', () => {
    window.history.replaceState(null, '', `${SITE}//a/page?with=a-query#code=the-code`)
    takeCodeFromAddress()

    expect(window.location.href).toBe(`${SITE}//a/page?with=a-query`)
  })

  it('is left as it was written where it carries no code', () => {
    for (const address of ['/', '/#code', '/#code=', '/welcome#early', '/join#a-token-of-an-invitation']) {
      window.history.replaceState(null, '', address)
      takeCodeFromAddress()

      expect(window.location.href).toBe(`${SITE}${address}`)
    }
  })
})

describe('a page that asks for no code, opened by an invite link', () => {
  it('has the code out of its address when Inertia starts, sends it nowhere, and drops it before another page is shown', async () => {
    await start('/#code=the%20code%20of%20a%20browser%20already%20in')
    await settled()

    expect(screen.getByText('Inside')).toBeTruthy()
    expect(window.location.href).toBe(`${SITE}/`)
    expect(JSON.stringify(window.history.state)).not.toContain('already')
    expect(Sent.all).toEqual([])

    // A link pasted over the page while it is open: the browser loads nothing, and the code leaves the address all the same.
    await pasted('#code=pasted%20over%20the%20instrument')
    await waitFor(() => expect(window.location.href).toBe(`${SITE}/`))
    await settled()
    expect(window.location.href).toBe(`${SITE}/`)
    expect(JSON.stringify(window.history.state)).not.toContain('pasted')
    expect(screen.getByText('Inside')).toBeTruthy()
    expect(Sent.all).toEqual([])

    // The browser goes on to the page that asks for the code, as it would after the code was changed.
    act(() => router.visit(PAGE))
    await waitFor(() => expect(Sent.all).toHaveLength(1))
    expect(Sent.all[0].method).toBe('GET')
    await act(async () => {
      Sent.all[0].answer(page())
    })

    await waitFor(() => expect(field().value).toBe(''))
    await settled()
    expect(Sent.all).toHaveLength(1)
    expect((screen.getByRole('button', { name: 'Unlock' }) as HTMLButtonElement).disabled).toBe(false)
  })
})

describe('the page that asks for the code alone, opened by an invite link', () => {
  it('sends the code once, with the address already clear of it, and the code stays out of the address', async () => {
    await open(`${PAGE}#code=the%20code%20in%20the%20link`)

    await waitFor(() => expect(Sent.all).toHaveLength(1))
    expect(Sent.all[0].method).toBe('POST')
    expect(new URL(Sent.all[0].url, SITE).pathname).toBe('/early-access')
    // `link` is what has the server count this try apart from the ones a visitor types.
    expect(Sent.all[0].body).toEqual({ password: 'the code in the link', link: true })
    expect(Sent.all[0].addressBar).toBe(`${SITE}${PAGE}`)

    expect(field().value).toBe('the code in the link')
    expect((screen.getByRole('button', { name: 'Unlock' }) as HTMLButtonElement).disabled).toBe(true)

    await settled()
    expect(window.location.href).toBe(`${SITE}${PAGE}`)
    expect(JSON.stringify(window.history.state)).not.toContain('the code in the link')
    expect(JSON.stringify(window.history.state)).not.toContain('the%20code')
    expect(Sent.all).toHaveLength(1)
  })

  it('says what the server said of a code that is wrong, leaves it in the field, and does not send it again', async () => {
    await open(`${PAGE}#code=a-code-that-was-changed`)
    await waitFor(() => expect(Sent.all).toHaveLength(1))

    await act(async () => {
      Sent.all[0].refuse({ password: WRONG })
    })

    await waitFor(() => expect(screen.getByText(WRONG)).toBeTruthy())
    expect(field().value).toBe('a-code-that-was-changed')
    const unlock = screen.getByRole('button', { name: 'Unlock' }) as HTMLButtonElement
    await waitFor(() => expect(unlock.disabled).toBe(false))

    await settled()
    expect(Sent.all).toHaveLength(1)
    expect(window.location.href).toBe(`${SITE}${PAGE}`)
  })

  it('sends what is typed after that as the form does: a try of the visitor’s own, which says nothing of a link', async () => {
    await open(`${PAGE}#code=a-code-that-was-changed`)
    await waitFor(() => expect(Sent.all).toHaveLength(1))
    await act(async () => {
      Sent.all[0].refuse({ password: WRONG })
    })
    await waitFor(() => expect((screen.getByRole('button', { name: 'Unlock' }) as HTMLButtonElement).disabled).toBe(false))

    fireEvent.change(field(), { target: { value: 'the code as it is now' } })
    fireEvent.submit(field().form!)

    await waitFor(() => expect(Sent.all).toHaveLength(2))
    expect(Sent.all[1].body).toEqual({ password: 'the code as it is now' })
  })

  it('takes a link pasted over it while it is open: the code is sent, and leaves the address', async () => {
    await open(PAGE)
    await settled()
    expect(Sent.all).toEqual([])

    await pasted('#code=pasted%20later')

    await waitFor(() => expect(Sent.all).toHaveLength(1))
    expect(Sent.all[0].method).toBe('POST')
    expect(Sent.all[0].body).toEqual({ password: 'pasted later', link: true })
    expect(field().value).toBe('pasted later')

    await act(async () => {
      Sent.all[0].refuse({ password: WRONG })
    })
    await waitFor(() => expect(screen.getByText(WRONG)).toBeTruthy())
    await settled()
    expect(window.location.href).toBe(`${SITE}${PAGE}`)
    expect(JSON.stringify(window.history.state)).not.toContain('pasted')
    expect(field().value).toBe('pasted later')
    expect(Sent.all).toHaveLength(1)
  })

  it('is still given the code after Inertia has fetched beside the page that was drawn, which is no going on to another', async () => {
    window.history.replaceState(window.history.state, '', `${PAGE}#code=kept%20through%20a%20fetch`)
    takeCodeFromAddress()

    // The page that is drawn is fetched again, as it is for a prop the server promised for later.
    act(() => {
      router.reload()
    })
    await waitFor(() => expect(Sent.all).toHaveLength(1))
    expect(Sent.all[0].method).toBe('GET')
    await act(async () => {
      Sent.all[0].answer(page())
    })
    await settled()

    // Then the page that asks for the code is drawn, as it is when the address is opened.
    await act(async () => {
      await new Promise<void>((resolve) => {
        router.replace({ ...page(), preserveState: false, onFinish: () => resolve() })
      })
    })

    await waitFor(() => expect(Sent.all).toHaveLength(2))
    expect(Sent.all[1].body).toEqual({ password: 'kept through a fetch', link: true })
    expect(field().value).toBe('kept through a fetch')
  })

  it('sends nothing where the address carries no code, and leaves the field empty', async () => {
    for (const address of [PAGE, `${PAGE}#code`, `${PAGE}#code=`, `${PAGE}#early`]) {
      await open(address)
      await settled()

      expect(field().value, address).toBe('')
      expect((screen.getByRole('button', { name: 'Unlock' }) as HTMLButtonElement).disabled).toBe(false)
    }
    expect(Sent.all).toEqual([])
  })
})
