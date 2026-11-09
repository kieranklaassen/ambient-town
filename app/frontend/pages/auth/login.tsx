import { Head, useForm, usePage } from '@inertiajs/react'
import type { FormEvent } from 'react'
import { EVERY_SIGN_IN_PATH } from '../live/every-sign-in'
import { csrfToken } from '../live/saved-sessions'

/** Whether the server offers Sign in with Every, where its owner has set it up. */
export default function Login({ everySignIn = false }: { everySignIn?: boolean }) {
  const { data, setData, post, processing, errors } = useForm({
    email_address: '',
    password: '',
  })

  // A sign-in refused on the way back from Every lands here with its sentence among the page's
  // errors, which the form above knows nothing of: it holds only what its own post was told.
  const pageErrors = usePage<{ errors?: Record<string, string> }>().props.errors ?? {}
  const error = errors.email_address ?? pageErrors.email_address

  function submit(e: FormEvent) {
    e.preventDefault()
    post('/session')
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-zinc-950 text-zinc-100">
      <Head title="Sign in - Ambient Town" />
      <form onSubmit={submit} className="w-full max-w-sm space-y-6 rounded-xl border border-zinc-800 bg-zinc-900 p-8">
        <div>
          <h1 className="text-xl font-medium tracking-wide">Ambient Town</h1>
          <p className="mt-1 text-sm text-zinc-400">Sign in to play.</p>
        </div>

        {error && (
          <p className="rounded-md border border-red-900 bg-red-950 px-3 py-2 text-sm text-red-300" role="alert">
            {error}
          </p>
        )}

        <label className="block">
          <span className="mb-1 block text-sm text-zinc-400">Email</span>
          <input
            type="email"
            autoComplete="username"
            required
            value={data.email_address}
            onChange={(e) => setData('email_address', e.target.value)}
            className="w-full rounded-md border-zinc-700 bg-zinc-800 text-zinc-100 focus:border-teal-500 focus:ring-teal-500"
          />
        </label>

        <label className="block">
          <span className="mb-1 block text-sm text-zinc-400">Password</span>
          <input
            type="password"
            autoComplete="current-password"
            required
            value={data.password}
            onChange={(e) => setData('password', e.target.value)}
            className="w-full rounded-md border-zinc-700 bg-zinc-800 text-zinc-100 focus:border-teal-500 focus:ring-teal-500"
          />
        </label>

        <button
          type="submit"
          disabled={processing}
          className="w-full rounded-md bg-teal-600 px-4 py-2 font-medium text-white transition hover:bg-teal-500 disabled:opacity-50"
        >
          Sign in
        </button>

        {everySignIn && (
          <button
            type="submit"
            form="every-sign-in"
            className="w-full rounded-md border border-zinc-700 px-4 py-2 font-medium text-zinc-100 transition hover:border-zinc-500"
          >
            Sign in with Every
          </button>
        )}
      </form>
      {/* A form of its own, outside the one above: the press goes to Every and comes back signed in. */}
      {everySignIn && (
        <form id="every-sign-in" action={EVERY_SIGN_IN_PATH} method="post" hidden>
          <input type="hidden" name="authenticity_token" value={csrfToken()} />
        </form>
      )}
    </div>
  )
}
