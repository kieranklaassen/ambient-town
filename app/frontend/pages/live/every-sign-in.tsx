import { infoProps } from '@kieranklaassen/live-mix/react'
import { createContext, useContext } from 'react'
import { csrfToken } from './saved-sessions'

/** Where the press goes: the server sends the browser on to Every's own sign-in. */
export const EVERY_SIGN_IN_PATH = '/every/sign-in'

/**
 * Whether the server offers Sign in with Every: only the Rails app's page, where the owner has
 * set up Every's client. The static build and the desktop app have no server of their own to
 * come back to, so it is off there.
 */
export const EverySignIn = createContext(false)

/**
 * Sign in with Every, as a form the browser posts: the page goes to Every and comes back here
 * signed in. It is the person's own sign-in, so nothing but a press starts it.
 */
export function EverySignInCell() {
  if (!useContext(EverySignIn)) return null
  return (
    <form action={EVERY_SIGN_IN_PATH} method="post" data-testid="every-sign-in-form">
      {/* `hidden` as well as its type: they are nothing a person works. */}
      <input type="hidden" hidden name="authenticity_token" value={csrfToken()} />
      <input type="hidden" hidden name="back" value={backHere()} />
      <div className="al-bar flex h-5 border-t border-al-border">
        <button
          type="submit"
          className="al-cell flex-1 border-r-0"
          data-testid="every-sign-in"
          {...infoProps(
            'Sign in with Every',
            'Leaves this page for Every’s sign-in and comes back here signed in, with an account made for you on your first visit. What is playing stops; the field is kept in this browser. With no Every account, you can make a free one there.',
          )}
        >
          Sign in with Every
        </button>
      </div>
    </form>
  )
}

/** The page to come back to: this one, by its path. */
function backHere(): string {
  return typeof window === 'undefined' ? '/' : `${window.location.pathname}${window.location.search}`
}
