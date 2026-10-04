// The API key the signed-in account keeps on its server, from the desktop app.
//
// The website's agent has no key of the person's unless their account keeps
// one. The app holds one already (`agent-key.mjs`), so signed in it can hand
// that key to the account (`account.mjs`), which keeps it encrypted and never
// hands it back: the server says whether it keeps a key and how that key
// ends, and that is all anyone learns of it again.
//
// This is the shell's: it takes the key from where the shell holds it and
// gives it to the request to the account. The page asks for that to be done
// and is told what the account keeps, never the key.
//
// What goes to the account is the key the app is using, and that only. A
// Claude Code login is never one: `AgentKey` passes those over, and it is
// checked once more here, where a key leaves the computer.

import { kindOf } from './agent-key.mjs'

const NO_ACCOUNT = 'The app has no account to keep an API key with.'
const NO_KEY = 'The app has no API key to send.'
const NOT_THEIRS = 'Who is signed in changed before the account was asked. Nothing was sent or changed there.'

/** The API key the signed-in account keeps on its server, as far as the shell has asked. */
export class AccountKey {
  #account
  #agentKey
  #known = null
  /** How often what was known stopped being so. An answer asked for before the last time is about someone else. */
  #cleared = 0
  /** The question to the server that is under way, so the next waits for it. */
  #turn = Promise.resolve()

  /**
   * @param {object} options
   * @param {import('./account.mjs').Account | null} [options.account]  The account, or null where there is no server.
   * @param {Pick<import('./agent-key.mjs').AgentKey, 'key'>} options.agentKey  Where the shell holds the key the app is using.
   */
  constructor({ account = null, agentKey }) {
    this.#account = account
    this.#agentKey = agentKey
  }

  /**
   * What is known now, without asking: `{ kept, hint }`, whether the account
   * keeps a key of its own and how it ends, or null when there is no server,
   * nobody is signed in or the server has not been asked yet.
   */
  status() {
    return this.#known
  }

  /**
   * `ask`, then `{ account }`, what is known after it, with why it came to
   * nothing in `accountFailed` when it did. One at a time, in the order
   * asked: what is known is then what the server said last. It is asked for
   * whoever is signed in when it is asked: one that waited its turn while
   * someone signed out or in is not sent at all, so a key never goes to the
   * account of the next person. `ask` is handed `theirs`, which says whether
   * that person is still the one signed in, for an ask that waits on
   * something of its own before it goes to the server.
   */
  #ask(ask) {
    if (!this.#account) return Promise.resolve({ account: null, accountFailed: NO_ACCOUNT })
    const cleared = this.#cleared
    const theirs = () => cleared === this.#cleared
    const asking = this.#turn.then(async () => {
      if (!theirs()) return { account: this.#known, accountFailed: NOT_THEIRS }
      const answer = await ask(this.#account, theirs)
      if (typeof answer.error === 'string') {
        // The server no longer knows the sign-in, so nobody is signed in here either.
        if (answer.status === 401) this.clear()
        return { account: this.#known, accountFailed: answer.error }
      }
      // Someone signed out or in while the server was asked: the answer is about who was signed in then.
      if (theirs()) this.#known = { kept: answer.kept, hint: answer.hint }
      return { account: this.#known }
    })
    this.#turn = asking.catch(() => {})
    return asking
  }

  /** Asks the server what the account keeps. With nobody signed in there is nothing to ask, and nothing wrong. */
  async look() {
    if (!this.#account?.status().account) return { account: null }
    return this.#ask((account) => account.agentKey())
  }

  /** Gives the account the key the app is using, in place of any it kept. Refuses when the app holds none. */
  send() {
    return this.#ask(async (account, theirs) => {
      const key = await this.#agentKey.key()
      // Only ever an API key. A login token cannot come from `AgentKey`, and would stop here if it did.
      if (kindOf(key) !== 'key') return { error: NO_KEY, status: 422 }
      // Finding the key can take seconds. Whoever signed in meanwhile did not ask for it: the request
      // goes with the sign-in of the moment it is made, so it is not made. Nothing waits between
      // this look and that moment.
      if (!theirs()) return { error: NOT_THEIRS, status: 409 }
      return account.keepAgentKey(key)
    })
  }

  /** Has the account forget its key. The key the app holds is not touched. */
  forget() {
    return this.#ask((account) => account.forgetAgentKey())
  }

  /** Nobody is signed in any more, or someone else is: what was known is not. */
  clear() {
    this.#known = null
    this.#cleared += 1
  }
}
