import { Head, useForm, usePage } from '@inertiajs/react'
import type { FormEvent } from 'react'

import { useCarriedCode } from '@/lib/invite-link'

/**
 * The page that asks for the early access password, and all that a browser which has not
 * been let in is shown of the site: it is sent here from every page, the front door among
 * them. So the page says nothing of what the instrument is. An invite link arrives here
 * with its code still after the #, whichever page it names, and the code is given for the
 * visitor.
 */
export default function EarlyAccess() {
  const page = usePage()
  const { data, setData, post, processing, errors } = useForm({ password: '' })
  const opening = useCarriedCode({ fill: (code) => setData('password', code) })
  // What the server said of the form's own try, or of the one made with a link's code.
  const wrong = [errors.password ?? page.props.errors?.password ?? []].flat().join(' ')

  function submit(e: FormEvent) {
    e.preventDefault()
    post('/early-access')
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-zinc-950 text-zinc-100">
      <Head title="Early access - Ambient Town" />
      <form onSubmit={submit} className="w-full max-w-sm space-y-6 rounded-xl border border-zinc-800 bg-zinc-900 p-8">
        <div>
          <h1 className="text-xl font-medium tracking-wide">Ambient Town</h1>
          <p className="mt-1 text-sm text-zinc-400">Early access. Enter the password to come in.</p>
        </div>

        {wrong && (
          <p className="rounded-md border border-red-900 bg-red-950 px-3 py-2 text-sm text-red-300">
            {wrong}
          </p>
        )}

        <label className="block">
          <span className="mb-1 block text-sm text-zinc-400">Password</span>
          <input
            type="password"
            autoComplete="off"
            autoFocus
            required
            value={data.password}
            onChange={(e) => setData('password', e.target.value)}
            className="w-full rounded-md border-zinc-700 bg-zinc-800 text-zinc-100 focus:border-teal-500 focus:ring-teal-500"
          />
        </label>

        <button
          type="submit"
          disabled={processing || opening}
          className="w-full rounded-md bg-teal-600 px-4 py-2 font-medium text-white transition hover:bg-teal-500 disabled:opacity-50"
        >
          Unlock
        </button>

        <p className="text-center text-sm text-zinc-400">
          Have an account?{' '}
          <a href="/session/new" className="text-teal-400 underline hover:text-teal-300">
            Sign in
          </a>
          .
        </p>
      </form>
    </div>
  )
}
