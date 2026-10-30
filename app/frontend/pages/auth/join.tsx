import { Head, router, useForm } from '@inertiajs/react'
import { type FormEvent, useEffect, useId, useRef, useState } from 'react'

const SIGN_IN_PATH = '/session/new'
const LOOKUP_PATH = '/join/invitation'
const ACCEPT_PATH = '/join'

/** Said of an address with nothing after its #, as it is after a reload: the page took the token out. */
const NO_TOKEN =
  'This address carries no invitation. Open it again exactly as it was sent to you. If you have an account already, sign in.'
const UNREACHED = 'The server could not be reached. Open the address again exactly as it was sent to you.'

/** What the page knows of the invitation its address carried. */
type Invitation =
  | { state: 'looking' }
  | { state: 'live'; emailAddress: string; signedInAsOther: boolean }
  /** No invitation to accept here, and the sentence that says so: the server's own for a dead one. */
  | { state: 'none'; said: string }

interface JoinProps {
  /** The server's sentence where no invitation is good at all: the site is its owner's alone. */
  closed: string | null
}

/**
 * The page an invitation's address opens. The address ends in the invitation's token after a #,
 * which the browser sends to no server. The page reads it there, takes it out of the address
 * bar, and posts it: first to ask who the invitation is for, then with a name and a password
 * to make the account.
 */
export default function Join({ closed }: JoinProps) {
  const [token] = useState(() => window.location.hash.slice(1))
  const [invitation, setInvitation] = useState<Invitation>(() =>
    closed ? { state: 'none', said: closed } : token ? { state: 'looking' } : { state: 'none', said: NO_TOKEN },
  )
  const form = useForm({ token, name: '', password: '' })
  const [shown, setShown] = useState(false)
  const begun = useRef(false)
  const field = useId()

  useEffect(() => {
    if (begun.current) return
    begun.current = true
    if (!token) return

    void withoutFragment().then(() => {
      if (!closed) void lookUp(token).then(setInvitation)
    })
  }, [token, closed])

  function submit(event: FormEvent) {
    event.preventDefault()
    form.post(ACCEPT_PATH)
  }

  // An invitation can die between the lookup and the form: the server then says so of the token.
  const none = form.errors.token ?? (invitation.state === 'none' ? invitation.said : null)

  return (
    <div className="flex min-h-screen items-center justify-center bg-zinc-950 text-zinc-100">
      <Head title="Your invitation - Ambient Town" />
      <div className="w-full max-w-sm space-y-6 rounded-xl border border-zinc-800 bg-zinc-900 p-8">
        <div>
          <h1 className="text-xl font-medium tracking-wide">Ambient Town</h1>
          <p className="mt-1 text-sm text-zinc-400">An invitation to an account.</p>
        </div>

        {none !== null ? (
          <>
            <p role="status" className="text-sm text-zinc-300">
              {none}
            </p>
            <p className="text-sm">
              <a href={SIGN_IN_PATH} className="text-teal-400 underline hover:text-teal-300">
                Sign in
              </a>
            </p>
          </>
        ) : invitation.state === 'live' ? (
          <form onSubmit={submit} className="space-y-6">
            {invitation.signedInAsOther && (
              <p role="note" className="rounded-md border border-amber-900 bg-amber-950 px-3 py-2 text-sm text-amber-200">
                This browser is signed in to another account. Making this one signs that account out here.
              </p>
            )}

            <div>
              <label htmlFor={`${field}-email`} className="mb-1 block text-sm text-zinc-400">
                Email
              </label>
              <input
                id={`${field}-email`}
                type="email"
                autoComplete="username"
                readOnly
                value={invitation.emailAddress}
                aria-describedby={`${field}-email-says`}
                className="w-full rounded-md border-zinc-700 bg-zinc-800 text-zinc-400 focus:border-teal-500 focus:ring-teal-500"
              />
              <span id={`${field}-email-says`} className="mt-1 block text-xs text-zinc-500">
                The address you sign in with. Other people are never shown it.
              </span>
            </div>

            <div>
              <label htmlFor={`${field}-name`} className="mb-1 block text-sm text-zinc-400">
                Name
              </label>
              <input
                id={`${field}-name`}
                type="text"
                autoComplete="name"
                autoFocus
                required
                maxLength={40}
                value={form.data.name}
                onChange={(event) => form.setData('name', event.target.value)}
                aria-invalid={form.errors.name ? true : undefined}
                aria-describedby={`${field}-name-says`}
                className="w-full rounded-md border-zinc-700 bg-zinc-800 text-zinc-100 focus:border-teal-500 focus:ring-teal-500"
              />
              <span id={`${field}-name-says`} className={`mt-1 block text-xs ${form.errors.name ? 'text-red-300' : 'text-zinc-500'}`}>
                {form.errors.name ?? 'What other people are shown of you.'}
              </span>
            </div>

            <div>
              <div className="mb-1 flex items-baseline justify-between">
                <label htmlFor={`${field}-password`} className="block text-sm text-zinc-400">
                  Password
                </label>
                <button
                  type="button"
                  aria-pressed={shown}
                  onClick={() => setShown((before) => !before)}
                  className="text-xs text-teal-400 underline hover:text-teal-300 aria-pressed:text-zinc-100"
                >
                  Show
                </button>
              </div>
              <input
                id={`${field}-password`}
                type={shown ? 'text' : 'password'}
                autoComplete="new-password"
                required
                value={form.data.password}
                onChange={(event) => form.setData('password', event.target.value)}
                aria-invalid={form.errors.password ? true : undefined}
                aria-describedby={`${field}-password-says`}
                className="w-full rounded-md border-zinc-700 bg-zinc-800 text-zinc-100 focus:border-teal-500 focus:ring-teal-500"
              />
              <span
                id={`${field}-password-says`}
                className={`mt-1 block text-xs ${form.errors.password ? 'text-red-300' : 'text-zinc-500'}`}
              >
                {form.errors.password ?? '10 characters or more.'}
              </span>
            </div>

            <button
              type="submit"
              disabled={form.processing}
              className="w-full rounded-md bg-teal-600 px-4 py-2 font-medium text-white transition hover:bg-teal-500 disabled:opacity-50"
            >
              Make the account
            </button>
          </form>
        ) : (
          <p role="status" className="text-sm text-zinc-400">
            Looking for your invitation.
          </p>
        )}
      </div>
    </div>
  )
}

/**
 * Takes what follows the # out of the address bar, and is done once it is out. Inertia read the
 * address when it started and writes it into the browser's history, so it is Inertia that is
 * told the address has changed: a bare `history.replaceState` would be written over.
 */
function withoutFragment(): Promise<void> {
  return new Promise((resolve) => {
    router.replace({
      url: window.location.pathname + window.location.search,
      preserveState: true,
      preserveScroll: true,
      onFinish: () => resolve(),
    })
  })
}

/** Asks the server who the invitation is for. It is sent as the page's fetches are, with the forgery token from the page's head. */
async function lookUp(token: string): Promise<Invitation> {
  let response: Response
  try {
    response = await fetch(LOOKUP_PATH, {
      method: 'POST',
      credentials: 'same-origin',
      headers: {
        Accept: 'application/json',
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? '',
      },
      body: JSON.stringify({ token }),
    })
  } catch {
    return { state: 'none', said: UNREACHED }
  }

  const answer: unknown = await response.json().catch(() => null)
  const given = typeof answer === 'object' && answer !== null ? (answer as Record<string, unknown>) : {}
  if (response.ok && typeof given.email_address === 'string') {
    return { state: 'live', emailAddress: given.email_address, signedInAsOther: given.signed_in_as_other === true }
  }
  return { state: 'none', said: typeof given.error === 'string' ? given.error : `The server answered ${response.status}.` }
}
