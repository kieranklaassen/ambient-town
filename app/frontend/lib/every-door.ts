/**
 * The Every door: what the landing page and the page that asks for the code both say where
 * the server offers it (the `door` prop: Every.door? in app/models/every.rb), and where its
 * two forms post. The sentences the server answers with are its own (Every::ArrivalsController
 * and Every::CallbacksController): they come back in the page's errors, under `email_address`
 * for the field and under `every` for the button.
 */
export const DOOR = {
  /** Where an address is posted, and where the press of "Sign in with Every" is. */
  arrivalsPath: '/every/arrivals',
  signInPath: '/every/sign-in',
  label: 'Email address',
  placeholder: 'you@example.com',
  button: 'Come in',
  sending: 'Coming in',
  /** Said before the press: what the press does with the address. */
  note: 'This makes a free Every account for your address. Every will send it its newsletters, and Ambient Town keeps the address on a list of who came in.',
  /** Every's own terms, linked after the note: "Read Every's terms and its privacy notice." */
  read: 'Read',
  terms: { label: 'Every’s terms', href: 'https://every.to/terms' },
  and: 'and its',
  privacy: { label: 'privacy notice', href: 'https://every.to/privacy' },
  /** The other way in, for someone Every already knows. */
  member: 'Have an Every account?',
  signIn: 'Sign in with Every',
  /** Whose account the site's own sign-in is for, now that another account is named beside it. */
  account: 'Have an Ambient Town account?',
} as const

/**
 * What the server said at the door, read from the page's errors: `wrong` goes by the email
 * field and `refused` by the "Sign in with Every" button. Each is empty when nothing was said.
 */
export function doorSaid(errors: Partial<Record<string, string | string[]>> | undefined) {
  const said = (key: string) => [errors?.[key] ?? []].flat().join(' ')
  return { wrong: said('email_address'), refused: said('every') }
}
