import { useState, type FormEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import { PanelAction, PanelEntry } from './panel-parts'
import type { AccountName } from './use-account-name'

interface AccountNameFieldProps {
  accountName: AccountName
  /** The field's test id; Save's is the same with `-save` after it. */
  testId: string
}

/**
 * One row: the account's name in a field, and Save. The field holds the name
 * the account has until it is typed in, and holds it again, as the server
 * kept it, once a new one is saved.
 */
export default function AccountNameField({ accountName, testId }: AccountNameFieldProps) {
  const kept = accountName.name ?? ''
  // What was typed over the name; null while the field shows the name the account has.
  const [draft, setDraft] = useState<string | null>(null)
  const given = (draft ?? kept).trim()
  const changed = given !== '' && given !== kept

  async function submit(event: FormEvent) {
    event.preventDefault()
    if (!changed || accountName.busy) return
    if ((await accountName.save(given)) === null) setDraft(null)
  }

  return (
    <PanelEntry onSubmit={(event) => void submit(event)}>
      <input
        type="text"
        autoComplete="off"
        spellCheck={false}
        placeholder="Your name"
        aria-label="Your name"
        value={draft ?? kept}
        onChange={(event) => setDraft(event.target.value)}
        className="al-field"
        data-testid={testId}
        {...infoProps(
          'Your name',
          infoText(
            'The name other people see on a piece you share with them, and on one you were the last to save, in place of your address. One line of 1 to 40 characters with no @ in it. It need not be yours alone.',
            keysLine('Enter'),
          ),
        )}
      />
      <PanelAction
        type="submit"
        disabled={!changed || accountName.busy}
        data-testid={`${testId}-save`}
        {...infoProps(
          'Save name',
          accountName.busy
            ? 'The server is being asked.'
            : changed
              ? `Gives your account the name in the field${kept ? ', in place of the one it has' : ''}. Other people see it from then on.`
              : given
                ? 'The field holds the name your account has, so there is nothing to save.'
                : 'Nothing is typed yet, so there is nothing to save.',
        )}
      >
        {accountName.busy ? '…' : 'Save'}
      </PanelAction>
    </PanelEntry>
  )
}
