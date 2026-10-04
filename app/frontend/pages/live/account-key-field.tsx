import { useState, type FormEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import type { AccountKey } from './use-account-key'

/** Where the account's key stands, in a line: whose key the agent asks with, or why the last press kept nothing. */
export function accountKeyLine(key: Pick<AccountKey, 'status' | 'note'>): string {
  if (key.note) return key.note
  const { status } = key
  if (status.unreadable) return 'Your key can no longer be read. Paste it again.'
  if (status.source === 'account') return `Using your key · ${status.hint ?? ''}`
  if (status.source === 'server') return 'Using the server’s key.'
  return 'No key yet. Paste one of your own.'
}

/** The same at more length, for the info view. */
export function accountKeyLineInfo({ status }: Pick<AccountKey, 'status'>): string {
  if (status.unreadable) {
    return 'Your account keeps an API key, but the server can no longer read it: the secret it was encrypted under has changed. Paste the key again and press Keep.'
  }
  if (status.source === 'account') {
    return 'The agent, Make and Draft ask the model with the API key your account keeps. It is encrypted on the server and is never sent back: what shows here is its last four characters.'
  }
  if (status.source === 'server') {
    return 'The agent asks the model with the key set on the server. Paste an API key of your own and it is used for your account in its place.'
  }
  return 'Neither your account nor the server has an API key, so the agent cannot talk. Paste an Anthropic API key of your own and press Keep.'
}

interface AccountKeyFieldProps {
  accountKey: AccountKey
  /** The field's test id; Keep's is the same with `-keep` after it. */
  testId: string
}

/**
 * One row: where an API key is pasted, and Keep. What is typed is drawn as
 * dots, goes to the server once, and is gone from the page as soon as the
 * server has kept it.
 */
export default function AccountKeyField({ accountKey, testId }: AccountKeyFieldProps) {
  const [draft, setDraft] = useState('')
  const given = draft.trim()

  async function submit(event: FormEvent) {
    event.preventDefault()
    if (!given || accountKey.busy) return
    if (await accountKey.keep(given)) setDraft('')
  }

  return (
    <form className="al-bar flex h-5 border-b border-al-border" onSubmit={(event) => void submit(event)}>
      <input
        // Text drawn as dots, and not a password field: a browser would offer to save a password
        // field's key as this site's password, over the one the person signs in with.
        type="text"
        autoComplete="off"
        autoCapitalize="off"
        autoCorrect="off"
        spellCheck={false}
        placeholder="Paste an API key"
        aria-label="Your API key"
        value={draft}
        onChange={(event) => setDraft(event.target.value)}
        className="al-field min-w-0 flex-1 [-webkit-text-security:disc]"
        data-testid={testId}
        {...infoProps(
          'Your API key',
          infoText(
            'Paste an Anthropic API key of your own: one made in the Claude Console, platform.claude.com, starting with sk-ant-. It goes to the server once, is kept there encrypted with your account, and is not shown again. A Claude Code login is not a key and is not taken.',
            keysLine('Enter'),
          ),
        )}
      />
      <button
        type="submit"
        disabled={!given || accountKey.busy}
        className={`al-cell w-[60px] border-l border-r-0 ${given && !accountKey.busy ? 'al-cell--on' : ''}`}
        data-testid={`${testId}-keep`}
        {...infoProps(
          'Keep key',
          accountKey.busy
            ? 'The server is being asked.'
            : given
              ? 'Keeps the key that was pasted with your account, in place of any it had. The agent asks the model with it from the next message on.'
              : 'Nothing is pasted yet, so there is nothing to keep.',
        )}
      >
        {accountKey.busy ? '…' : 'Keep'}
      </button>
    </form>
  )
}
