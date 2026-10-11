import { Head, useForm, usePage } from '@inertiajs/react'
import { type FormEvent, useId, useState } from 'react'

import { DOOR, doorSaid } from '@/lib/every-door'

/** Said with each of the door's posts, so what the server says of it comes back here and not to the landing page. */
const DOOR_FROM = 'code'

interface EarlyAccessProps {
  /** The server offers the Every door (Every.door?): two more ways in, under the code's form. */
  door?: boolean
}

export default function EarlyAccess({ door = false }: EarlyAccessProps) {
  const { data, setData, post, errors } = useForm({ password: '' })
  // Whether one of the page's forms is on its way to the server. A second form sent
  // meanwhile makes the browser drop the first one's answer, while the server still acts on
  // it: an address would get its Every account and the visitor no way in. So the button of
  // each waits on all of them.
  const [sending, setSending] = useState(false)
  const whileSent = { onStart: () => setSending(true), onFinish: () => setSending(false) }

  function submit(e: FormEvent) {
    e.preventDefault()
    post('/early-access', whileSent)
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-zinc-950 text-zinc-100">
      <Head title="Early access - Ambient Town" />
      <div className="w-full max-w-sm space-y-6 rounded-xl border border-zinc-800 bg-zinc-900 p-8">
        <form onSubmit={submit} className="space-y-6">
          <div>
            <h1 className="text-xl font-medium tracking-wide">Ambient Town</h1>
            <p className="mt-1 text-sm text-zinc-400">Early access. Enter the password to come in.</p>
          </div>

          {errors.password && (
            <p className="rounded-md border border-red-900 bg-red-950 px-3 py-2 text-sm text-red-300">
              {errors.password}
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
            disabled={sending}
            className="w-full rounded-md bg-teal-600 px-4 py-2 font-medium text-white transition hover:bg-teal-500 disabled:opacity-50"
          >
            Unlock
          </button>
        </form>

        {door && <DoorForm sending={sending} whileSent={whileSent} />}

        <p className="text-center text-sm text-zinc-400">
          {door ? DOOR.account : 'Have an account?'}{' '}
          <a href="/session/new" className="text-teal-400 underline hover:text-teal-300">
            Sign in
          </a>
          .
        </p>
      </div>
    </div>
  )
}

/**
 * The Every door, under the code's form: an address makes a free Every account and lets the
 * browser in, and "Sign in with Every" lets in someone Every already knows. What the server
 * says of either is read from the page and not from the form: the return from Every arrives
 * on a full page load, where a form has nothing of its own to say.
 */
function DoorForm({ sending, whileSent }: { sending: boolean; whileSent: { onStart: () => void; onFinish: () => void } }) {
  const page = usePage()
  const field = useId()
  const form = useForm({ email_address: '', from: DOOR_FROM })
  const { wrong, refused } = doorSaid(page.props.errors)

  function submit(event: FormEvent) {
    event.preventDefault()
    form.post(DOOR.arrivalsPath, whileSent)
  }

  return (
    <div className="space-y-6 border-t border-zinc-800 pt-6">
      <form method="post" action={DOOR.arrivalsPath} onSubmit={submit} className="space-y-3">
        <input type="hidden" name="from" value={DOOR_FROM} />
        <div>
          <label htmlFor={field} className="mb-1 block text-sm text-zinc-400">
            {DOOR.label}
          </label>
          <input
            id={field}
            type="email"
            name="email_address"
            required
            maxLength={254}
            autoComplete="email"
            placeholder={DOOR.placeholder}
            value={form.data.email_address}
            onChange={(event) => form.setData('email_address', event.target.value)}
            aria-invalid={wrong ? true : undefined}
            aria-describedby={wrong ? `${field}-note ${field}-wrong` : `${field}-note`}
            className="w-full rounded-md border-zinc-700 bg-zinc-800 text-zinc-100 focus:border-teal-500 focus:ring-teal-500"
          />
        </div>

        {wrong && (
          <p id={`${field}-wrong`} role="alert" className="rounded-md border border-red-900 bg-red-950 px-3 py-2 text-sm text-red-300">
            {wrong}
          </p>
        )}

        <p className="text-xs text-zinc-500">
          <span id={`${field}-note`}>{DOOR.note}</span> {DOOR.read}{' '}
          <a href={DOOR.terms.href} target="_blank" rel="noopener" className="text-teal-400 underline hover:text-teal-300">
            {DOOR.terms.label}
          </a>{' '}
          {DOOR.and}{' '}
          <a href={DOOR.privacy.href} target="_blank" rel="noopener" className="text-teal-400 underline hover:text-teal-300">
            {DOOR.privacy.label}
          </a>
          .
        </p>

        <button
          type="submit"
          disabled={sending}
          className="w-full rounded-md border border-zinc-700 px-4 py-2 font-medium text-zinc-100 transition hover:border-teal-500 disabled:opacity-50"
        >
          {form.processing ? DOOR.sending : DOOR.button}
        </button>
      </form>

      {/* A plain form: the press leaves the page for Every, so nothing here sends it in the browser's place. */}
      <form method="post" action={DOOR.signInPath} className="space-y-3">
        <input type="hidden" name="from" value={DOOR_FROM} />
        <p className="text-sm text-zinc-400">{DOOR.member}</p>

        {refused && (
          <p role="alert" className="rounded-md border border-red-900 bg-red-950 px-3 py-2 text-sm text-red-300">
            {refused}
          </p>
        )}

        <button
          type="submit"
          disabled={sending}
          className="w-full rounded-md border border-zinc-700 px-4 py-2 font-medium text-zinc-100 transition hover:border-teal-500 disabled:opacity-50"
        >
          {DOOR.signIn}
        </button>
      </form>
    </div>
  )
}
