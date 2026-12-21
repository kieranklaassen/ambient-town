import { infoProps } from '@kieranklaassen/live-mix/react'

import { PanelAction, PanelActions, PanelStatus, PanelTitle } from './panel-parts'
import type { SavedSessions } from './saved-sessions-contract'

interface SavedByOtherPanelProps {
  sessions: Pick<SavedSessions, 'busy' | 'current' | 'save' | 'settle'>
  /** Who saved it: their name, or "someone else" where the server cannot say who. */
  who: string
  /** What the piece is called. */
  name: string
  /** When they saved it, as a list says it; empty where that cannot be said. */
  when: string
  /** Why the last answer was refused, while that stands. */
  error: string | null
  /** Does what an answer was pressed for and shuts the panel once it is done; a refusal comes back as `error`. */
  answer: (doing: () => Promise<unknown>) => Promise<void>
  onClose: () => void
}

/**
 * A newer save of the piece on the field that another person made: the piece
 * is shared, there is one copy of it for everyone, and theirs went over the
 * one this started from. It stands in the place of the panel about a newer
 * save of the account's own, names who saved, and has a third answer beside
 * that panel's two: a copy, which keeps both.
 */
export default function SavedByOtherPanel({ sessions, who, name, when, error, answer, onClose }: SavedByOtherPanelProps) {
  const { current } = sessions
  const working = sessions.busy !== null
  const settle = (keep: 'theirs' | 'mine') => void answer(() => sessions.settle(keep))

  return (
    <div data-testid="session-newer">
      <PanelTitle>{who === 'someone else' ? 'Someone else' : who} saved this session</PanelTitle>
      <PanelStatus>
        “{name}” was saved by {who}
        {when ? ` (${when})` : ''} since it was opened here. There is one copy for everyone, and theirs went over
        the one this started from. Opening it loses what is here and not in it; keeping this one saves it over
        theirs; a copy keeps both, this one as a session of your own.
      </PanelStatus>
      {error && (
        <PanelStatus tone="error" data-testid="session-newer-error">
          {error}
        </PanelStatus>
      )}
      <PanelActions
        action={sessions.busy === 'opening' ? 'Opening…' : 'Open it'}
        info={`Opens ${who}’s save of “${name}” in place of what is on the field${current?.file ? ', and writes it to its file' : ''}. What is here and not in it is lost.`}
        onAction={() => settle('theirs')}
        onCancel={onClose}
        disabled={working}
        testId="session-newer-open"
      >
        <PanelAction
          onClick={() => settle('mine')}
          disabled={working}
          data-testid="session-newer-keep"
          {...infoProps(
            'Keep mine',
            `Saves what is on the field over ${who}’s save of “${name}”, which is lost: there is one copy for everyone, and no earlier version is kept. They are asked the same the next time their page looks.`,
          )}
        >
          Keep mine
        </PanelAction>
        <PanelAction
          onClick={() => void answer(() => sessions.save(undefined, { copy: true }))}
          disabled={working}
          data-testid="session-newer-copy"
          {...infoProps(
            'Save a copy',
            `Leaves ${who}’s save as the one copy, and saves what is on the field as a session of your own, under this name or the next one that is free. The field is on the copy from then on.`,
          )}
        >
          Save a copy
        </PanelAction>
      </PanelActions>
    </div>
  )
}
