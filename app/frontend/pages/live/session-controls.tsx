import { useEffect, useState, type FormEvent, type ReactNode } from 'react'

import type { SaveState } from './arrangement-storage'
import HeaderPanel, { PanelNote } from './header-panel'
import { formatShortcutKeys, isMacPlatform } from './keymap'
import { SESSION_NAME_LENGTH, savedWhen, sessionName, type SavedSummary } from './saved-sessions'
import type { SavedSessions } from './use-saved-sessions'

/** Which of the session panels is open; the page holds it so a shortcut can open one. */
export type SessionPanel = 'new' | 'open' | 'save' | 'sign-in'

interface PanelState {
  panel: SessionPanel | null
  onPanelChange: (panel: SessionPanel | null) => void
}

function messageOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error)
}

/** The two-button foot of a panel: what it does, and a way out. */
function PanelActions({
  action,
  onAction,
  onCancel,
  disabled = false,
  submit = false,
  testId,
  children,
}: {
  action: string
  onAction?: () => void
  onCancel: () => void
  disabled?: boolean
  /** The action submits the form it is in. */
  submit?: boolean
  testId: string
  children?: ReactNode
}) {
  return (
    <div className="al-bar flex h-5">
      <button
        type={submit ? 'submit' : 'button'}
        onClick={onAction}
        disabled={disabled}
        className="al-cell al-cell--on flex-1"
        data-testid={testId}
      >
        {action}
      </button>
      {children}
      <button type="button" onClick={onCancel} className="al-cell w-[60px] border-r-0">
        Cancel
      </button>
    </div>
  )
}

/** Email and password. Signing in keeps the page as it is: what is playing carries on. */
function SignInForm({
  sessions,
  lead,
  onDone,
}: {
  sessions: SavedSessions
  lead: string
  onDone?: () => void
}) {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState<string | null>(null)
  const busy = sessions.busy === 'signing-in'

  async function submit(event: FormEvent) {
    event.preventDefault()
    setError(null)
    try {
      await sessions.signIn(email, password)
      onDone?.()
    } catch (failure) {
      setError(messageOf(failure))
    }
  }

  return (
    <form onSubmit={(event) => void submit(event)} data-testid="sign-in-form">
      <PanelNote>{lead}</PanelNote>
      <div className="h-5 border-b border-al-border">
        <input
          type="email"
          autoComplete="username"
          required
          placeholder="Email"
          aria-label="Email"
          value={email}
          onChange={(event) => setEmail(event.target.value)}
          className="al-field"
          data-autofocus
          data-testid="sign-in-email"
        />
      </div>
      <div className="h-5 border-b border-al-border">
        <input
          type="password"
          autoComplete="current-password"
          required
          placeholder="Password"
          aria-label="Password"
          value={password}
          onChange={(event) => setPassword(event.target.value)}
          className="al-field"
          data-testid="sign-in-password"
        />
      </div>
      {error && (
        <PanelNote tone="error" testId="sign-in-error">
          {error}
        </PanelNote>
      )}
      <div className="al-bar flex h-5">
        <button
          type="submit"
          disabled={busy}
          className="al-cell al-cell--on flex-1 border-r-0"
          data-testid="sign-in-submit"
        >
          {busy ? 'Signing in…' : 'Sign in'}
        </button>
      </div>
    </form>
  )
}

/** The confirm under New: what goes, and whether anything is kept of it. */
function NewPanel({ sessions, onClose }: { sessions: SavedSessions; onClose: () => void }) {
  const { current, unsaved } = sessions
  const kept =
    current && !unsaved
      ? `“${current.name}” stays saved in your account.`
      : current
        ? `“${current.name}” stays as it was last saved; the changes since are lost.`
        : 'This cannot be undone.'
  const [error, setError] = useState<string | null>(null)
  return (
    <div data-testid="new-session-confirm">
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text">
        Start a new session?
      </p>
      <PanelNote>
        The field is cleared, with its sounds, the instrument and every effect. {kept}
      </PanelNote>
      {error && (
        <PanelNote tone="error" testId="new-session-error">
          {error}
        </PanelNote>
      )}
      <PanelActions
        action="New session"
        onAction={() => {
          try {
            sessions.startNew()
            onClose()
          } catch (failure) {
            setError(messageOf(failure))
          }
        }}
        onCancel={onClose}
        testId="new-session-confirm-button"
      />
    </div>
  )
}

/** One saved session in the list: open it, or delete it, each asking first when something would be lost. */
function SavedRow({
  saved,
  current,
  asking,
  onAsk,
  onOpen,
  onDelete,
  disabled,
}: {
  saved: SavedSummary
  current: boolean
  /** What this row is asking about, if anything. */
  asking: 'open' | 'delete' | null
  onAsk: (what: 'open' | 'delete' | null) => void
  onOpen: () => void
  onDelete: () => void
  disabled: boolean
}) {
  if (asking) {
    return (
      <li className="al-bar flex h-5 border-b border-al-border" data-testid="saved-session-ask">
        <span className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-text">
          {asking === 'open' ? 'Drop the unsaved changes?' : `Delete “${saved.name}”?`}
        </span>
        <button
          type="button"
          onClick={asking === 'open' ? onOpen : onDelete}
          className="al-cell al-cell--on w-[60px] border-l"
          data-autofocus
          data-testid="saved-session-yes"
        >
          {asking === 'open' ? 'Open' : 'Delete'}
        </button>
        <button type="button" onClick={() => onAsk(null)} className="al-cell w-[60px] border-r-0">
          Cancel
        </button>
      </li>
    )
  }
  return (
    <li className="group al-bar flex h-5 border-b border-al-border" data-testid="saved-session">
      <button
        type="button"
        onClick={() => onAsk('open')}
        disabled={disabled}
        title={current ? 'This is the session on the field. Open it again to go back to how it was saved.' : `Open “${saved.name}”`}
        className={`al-tab min-w-0 flex-1 gap-1.5 border-b-0 ${current ? 'text-al-text' : ''}`}
        data-testid="saved-session-open"
      >
        <span
          className={`size-1.5 shrink-0 ${current ? 'bg-al-accent' : 'bg-transparent'}`}
          aria-hidden="true"
        />
        <span className="min-w-0 flex-1 truncate">{saved.name}</span>
        <span className="shrink-0 font-mono text-[9px] text-al-dim">{savedWhen(saved.updatedAt)}</span>
      </button>
      <button
        type="button"
        onClick={() => onAsk('delete')}
        disabled={disabled}
        aria-label={`Delete ${saved.name}`}
        title="Delete this saved session from your account"
        className="al-cell w-5 border-l border-r-0 opacity-0 group-hover:opacity-100 hover:text-al-danger focus-visible:opacity-100"
        data-testid="saved-session-delete"
      >
        ×
      </button>
    </li>
  )
}

function OpenPanel({ sessions, onClose }: { sessions: SavedSessions; onClose: () => void }) {
  const [asking, setAsking] = useState<{ id: number; what: 'open' | 'delete' } | null>(null)
  const [error, setError] = useState<string | null>(null)
  const { refresh } = sessions

  // The list may have changed in another browser since the page opened.
  useEffect(() => {
    void refresh().catch((failure: unknown) => setError(messageOf(failure)))
  }, [refresh])

  async function run(action: () => Promise<unknown>, close: boolean) {
    setError(null)
    try {
      await action()
      setAsking(null)
      if (close) onClose()
    } catch (failure) {
      setAsking(null)
      setError(messageOf(failure))
    }
  }

  function ask(saved: SavedSummary, what: 'open' | 'delete' | null) {
    if (what === null) return setAsking(null)
    // Nothing to lose: it opens at once.
    if (what === 'open' && !sessions.unsaved) return void run(() => sessions.open(saved.id), true)
    setAsking({ id: saved.id, what })
  }

  return (
    <div data-testid="saved-sessions">
      <p className="flex h-5 items-center justify-between border-b border-al-border px-1.5 text-al-dim">
        Saved sessions
        {sessions.busy === 'opening' && <span className="text-[10px]">Opening…</span>}
      </p>
      {error && (
        <PanelNote tone="error" testId="saved-sessions-error">
          {error}
        </PanelNote>
      )}
      {sessions.sessions.length === 0 ? (
        <PanelNote testId="saved-sessions-empty">Nothing saved yet. Save keeps this one under a name.</PanelNote>
      ) : (
        <ul className="max-h-[200px] overflow-y-auto bg-al-sunken">
          {sessions.sessions.map((saved) => (
            <SavedRow
              key={saved.id}
              saved={saved}
              current={sessions.current?.id === saved.id}
              asking={asking?.id === saved.id ? asking.what : null}
              onAsk={(what) => ask(saved, what)}
              onOpen={() => void run(() => sessions.open(saved.id), true)}
              onDelete={() => void run(() => sessions.remove(saved.id), false)}
              disabled={sessions.busy !== null}
            />
          ))}
        </ul>
      )}
    </div>
  )
}

function SavePanel({ sessions, onClose }: { sessions: SavedSessions; onClose: () => void }) {
  const { current } = sessions
  const [name, setName] = useState(current?.name ?? '')
  const [error, setError] = useState<string | null>(null)
  const typed = sessionName(name)
  const busy = sessions.busy === 'saving'
  // A copy needs a name of its own.
  const canCopy = current !== null && typed !== null && typed !== current.name

  async function save(copy: boolean) {
    setError(null)
    try {
      await sessions.save(name, { copy })
      onClose()
    } catch (failure) {
      setError(messageOf(failure))
    }
  }

  return (
    <form
      onSubmit={(event) => {
        event.preventDefault()
        void save(false)
      }}
      data-testid="save-session-form"
    >
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim">
        {current ? 'Save session' : 'Save session as'}
      </p>
      <div className="h-5 border-b border-al-border">
        <input
          type="text"
          required
          maxLength={SESSION_NAME_LENGTH}
          placeholder="Name"
          aria-label="Session name"
          value={name}
          onChange={(event) => setName(event.target.value)}
          onFocus={(event) => event.target.select()}
          className="al-field"
          data-autofocus
          data-testid="save-session-name"
        />
      </div>
      {error && (
        <PanelNote tone="error" testId="save-session-error">
          {error}
        </PanelNote>
      )}
      <PanelActions
        action={busy ? 'Saving…' : current && typed !== current.name ? 'Rename and save' : 'Save'}
        submit
        disabled={busy || typed === null}
        onCancel={onClose}
        testId="save-session-submit"
      >
        {current && (
          <button
            type="button"
            onClick={() => void save(true)}
            disabled={busy || !canCopy}
            title="Keep the saved session as it is and save this under the new name"
            className="al-cell w-20"
            data-testid="save-session-copy"
          >
            Save a copy
          </button>
        )}
      </PanelActions>
    </form>
  )
}

interface SessionControlsProps extends PanelState {
  sessions: SavedSessions
  /** Whether this browser has the arrangement stored. */
  saveState: SaveState
  /** The Save cell with a named session on the field, and Mod+S: saved over with one press. */
  onSave: () => void
}

const SIGN_IN_LEAD = 'Sign in to save sessions and open them again.'

/**
 * New, Open and Save for the session, and what it is called. New works
 * everywhere; Open and Save need the Rails app, and ask for a sign-in first.
 */
export default function SessionControls({
  sessions,
  saveState,
  panel,
  onPanelChange,
  onSave,
}: SessionControlsProps) {
  const mac = isMacPlatform()
  const { account, current, available } = sessions
  const close = () => onPanelChange(null)
  const toggle = (which: SessionPanel) => (open: boolean) => onPanelChange(open ? which : null)

  /** Save: a session that has a name is saved over with one press; one that has none is asked for it. */
  function pressSave() {
    if (panel === 'save') close()
    else onSave()
  }

  const failed = saveState === 'failed'
  const saving = sessions.busy === 'saving'
  const named = available && account !== null && current !== null
  const label = failed
    ? 'Not saved'
    : saving
      ? 'Saving…'
      : named
        ? current.name
        : available && account
          ? 'Untitled'
          : 'Saved'
  const stateTitle = failed
    ? 'The browser would not store the session; it will be lost on reload'
    : named
      ? current.edited
        ? 'Changed since it was saved to your account. This browser has the changes; Save puts them in your account.'
        : 'Saved to your account'
      : available && account
        ? 'Kept in this browser. Save puts it in your account under a name.'
        : 'The session is kept in this browser and comes back on reload'

  return (
    <div className="flex items-stretch" role="group" aria-label="Session">
      <HeaderPanel
        open={panel === 'new'}
        onOpenChange={toggle('new')}
        label="New"
        title="Start a new session: clears the field, the instrument and the effects, after asking"
        cellClassName="w-10"
        name="New session"
        width={260}
        testId="session-new"
      >
        <NewPanel sessions={sessions} onClose={close} />
      </HeaderPanel>
      {available && (
        <>
          <HeaderPanel
            open={panel === 'open'}
            onOpenChange={toggle('open')}
            label="Open"
            title={`Open a saved session (${formatShortcutKeys('Mod+O', mac)})`}
            cellClassName="w-10"
            name="Open a saved session"
            width={300}
            testId="session-open"
          >
            {account ? (
              <OpenPanel sessions={sessions} onClose={close} />
            ) : (
              <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />
            )}
          </HeaderPanel>
          <HeaderPanel
            open={panel === 'save'}
            onOpenChange={toggle('save')}
            onCellPress={pressSave}
            disabled={saving}
            label="Save"
            title={`Save the session to your account (${formatShortcutKeys('Mod+S', mac)})`}
            cellClassName="w-10"
            name="Save the session"
            width={300}
            testId="session-save"
          >
            {account ? (
              <SavePanel sessions={sessions} onClose={close} />
            ) : (
              <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />
            )}
          </HeaderPanel>
        </>
      )}
      {named ? (
        <button
          type="button"
          onClick={() => onPanelChange(panel === 'save' ? null : 'save')}
          className="al-cell max-w-[140px] min-w-[60px] gap-1 px-1.5 text-[10px]"
          title={`${stateTitle}. Click to rename it or save a copy.`}
          data-testid="save-state"
          data-save-state={saveState}
          data-session-edited={current.edited}
        >
          <span className="truncate">{label}</span>
          {current.edited && !saving && !failed && (
            <span className="size-1 shrink-0 rounded-full bg-al-accent" aria-label="edited" />
          )}
        </button>
      ) : (
        <span
          className={`flex w-[60px] items-center justify-center border-r border-al-border text-[10px] ${
            failed ? 'text-al-danger' : 'text-al-dim'
          }`}
          title={stateTitle}
          data-testid="save-state"
          data-save-state={saveState}
        >
          {label}
        </span>
      )}
    </div>
  )
}

/** The header's Sign in cell, shown while signed out where there is a server to sign in to. */
export function SignInCell({ sessions, panel, onPanelChange }: PanelState & { sessions: SavedSessions }) {
  if (!sessions.available || sessions.account) return null
  return (
    <HeaderPanel
      open={panel === 'sign-in'}
      onOpenChange={(open) => onPanelChange(open ? 'sign-in' : null)}
      label="Sign in"
      title="Sign in to save sessions, and for your library and the agent"
      cellClassName="w-[60px] border-l border-r-0"
      name="Sign in"
      width={240}
      align="right"
      testId="sign-in"
    >
      <SignInForm
        sessions={sessions}
        lead="Your saved sessions, library and agent."
        onDone={() => onPanelChange(null)}
      />
    </HeaderPanel>
  )
}
