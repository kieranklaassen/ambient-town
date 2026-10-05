import { useEffect, useState, type Dispatch, type FormEvent, type ReactNode, type SetStateAction } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import type { SaveState } from './arrangement-storage'
import HeaderPanel, { PanelNote } from './header-panel'
import { keyLine, keysLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform } from './keymap'
import { SESSION_NAME_LENGTH, SessionConflict, ShareEnded, savedWhen, sessionName, type SavedSummary } from './saved-sessions'
import { silentSoundsLabel, type SilentSound } from './session-audio-files'
import { SESSION_FILE_EXTENSION, sessionNameOfFile } from './session-file'
import SharePanel, { peopleCount } from './share-panel'
import SharedRows from './shared-rows'
import { remoteSessionCell, switchedOffInfo, switchedOffLine } from './station-words'
import { SERVER_SHARES_NONE, type SavedSessions } from './use-saved-sessions'
import type { StationNotes } from './use-station-notes'

/** Which of the session panels is open; the page holds it so a shortcut can open one. */
export type SessionPanel = 'file' | 'new' | 'open' | 'save' | 'sign-in' | 'account' | 'newer' | 'silent'

interface PanelState {
  panel: SessionPanel | null
  onPanelChange: (panel: SessionPanel | null) => void
}

export function messageOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error)
}

/** The two-button foot of a panel: what it does, and a way out. */
function PanelActions({
  action,
  info,
  onAction,
  onCancel,
  disabled = false,
  submit = false,
  wide = false,
  testId,
  children,
}: {
  action: string
  /** What the action does, for the info view. */
  info: string
  onAction?: () => void
  onCancel: () => void
  disabled?: boolean
  /** The action submits the form it is in. */
  submit?: boolean
  /** Three answers: they share the row between them, and Cancel has the row beneath. */
  wide?: boolean
  testId: string
  children?: ReactNode
}) {
  const answers = (
    <>
      <button
        type={submit ? 'submit' : 'button'}
        onClick={onAction}
        disabled={disabled}
        className="al-cell al-cell--on flex-1"
        data-testid={testId}
        {...infoProps(action, info)}
      >
        {action}
      </button>
      {children}
    </>
  )
  const cancel = (
    <button
      type="button"
      onClick={onCancel}
      className={`al-cell border-r-0 ${wide ? 'flex-1' : 'w-[60px]'}`}
      {...infoProps('Cancel', infoText('Shuts the panel and changes nothing.', keyLine('overlay.dismiss')))}
    >
      Cancel
    </button>
  )
  if (wide) {
    return (
      <>
        <div className="al-bar flex h-5 border-b border-al-border">{answers}</div>
        <div className="al-bar flex h-5">{cancel}</div>
      </>
    )
  }
  return (
    <div className="al-bar flex h-5">
      {answers}
      {cancel}
    </div>
  )
}

/**
 * Email and password. Signing in keeps the page as it is: what is playing
 * carries on. The Upload panel asks with the same form.
 */
export function SignInForm({
  sessions,
  lead,
  comes = 'Your saved sessions, your library and the agent chat come with it.',
  onDone,
}: {
  sessions: SavedSessions
  lead: string
  /** What signing in brings, for the info view: less in the desktop app than in the Rails app. */
  comes?: string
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
          {...infoProps('Email', 'The email of your account.')}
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
          {...infoProps('Password', infoText('The password of your account.', keysLine('Enter')))}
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
          {...infoProps(
            'Sign in',
            busy
              ? 'Signing you in now.'
              : `Signs you in without leaving the page: what is on the field and what is playing carry on. ${comes}`,
          )}
        >
          {busy ? 'Signing in…' : 'Sign in'}
        </button>
      </div>
    </form>
  )
}

/** The confirm under New: what goes, and whether anything is kept of it. */
function NewPanel({ sessions, onClose }: { sessions: SavedSessions; onClose: () => void }) {
  const { current, unsaved, whose } = sessions
  const kept =
    current && !unsaved
      ? current.file === null && whose
        ? `“${current.name}” stays saved, as ${whose}’s piece.`
        : `“${current.name}” stays saved ${current.file !== null ? 'in its file' : 'in your account'}.`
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
        info={`Clears the field, with its sounds, the instrument and every effect, and starts an empty session. ${kept}`}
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

/**
 * One saved session in the list: open it, share it, or delete it. Opening and
 * deleting ask first when something would be lost.
 */
function SavedRow({
  saved,
  current,
  asking,
  onAsk,
  onOpen,
  onDelete,
  onShare,
  disabled,
}: {
  saved: SavedSummary
  current: boolean
  /** What this row is asking about, if anything. */
  asking: 'open' | 'delete' | null
  onAsk: (what: 'open' | 'delete' | null) => void
  onOpen: () => void
  onDelete: () => void
  /** Shows who it is shared with, to share it or end a share; left out where the server shares no pieces. */
  onShare?: () => void
  disabled: boolean
}) {
  // How many people it is shared with, who lose it when it is deleted.
  const people = saved.sharedWith ?? 0
  if (asking) {
    return (
      <li className="al-bar flex h-5 border-b border-al-border" data-testid="saved-session-ask">
        <span className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-text">
          {asking === 'open'
            ? 'Drop the unsaved changes?'
            : people > 0
              ? `${peopleCount(people)} ${people === 1 ? 'loses' : 'lose'} “${saved.name}” too. Delete it?`
              : `Delete “${saved.name}”?`}
        </span>
        <button
          type="button"
          onClick={asking === 'open' ? onOpen : onDelete}
          className="al-cell al-cell--on w-[60px] border-l"
          data-autofocus
          data-testid="saved-session-yes"
          {...(asking === 'open'
            ? infoProps(
                'Open',
                `Opens “${saved.name}” in place of what is on the field. The changes on the field that were not saved are lost.`,
              )
            : infoProps(
                'Delete',
                people > 0
                  ? `Deletes “${saved.name}” from your account and from the list of the ${peopleCount(people)} it is shared with, who can no longer open it. What their browsers hold stays theirs. This cannot be undone.`
                  : `Deletes “${saved.name}” from your account. This cannot be undone.`,
              ))}
        >
          {asking === 'open' ? 'Open' : 'Delete'}
        </button>
        <button
          type="button"
          onClick={() => onAsk(null)}
          className="al-cell w-[60px] border-r-0"
          {...infoProps(
            'Cancel',
            asking === 'open'
              ? 'Leaves the field as it is and opens nothing.'
              : 'Leaves the saved session in your account.',
          )}
        >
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
        {...infoProps(
          'Saved session',
          infoText(
            current
              ? 'The session on the field, as it is saved in your account. A press goes back to how it was saved.'
              : 'A session saved to your account. A press opens it in place of what is on the field.',
            'It asks first when the field has changes that were not saved. At the right is when it was last saved.',
          ),
        )}
      >
        <span
          className={`size-1.5 shrink-0 ${current ? 'bg-al-accent' : 'bg-transparent'}`}
          aria-hidden="true"
        />
        <span className="min-w-0 flex-1 truncate">{saved.name}</span>
        <span className="shrink-0 font-mono text-[9px] text-al-dim">{savedWhen(saved.updatedAt)}</span>
      </button>
      {onShare && (
        <button
          type="button"
          onClick={onShare}
          disabled={disabled}
          aria-label={`Share ${saved.name}`}
          title={people > 0 ? `Shared with ${peopleCount(people)}` : 'Share this session with another person'}
          className={`al-cell w-10 border-l border-r-0 ${people > 0 ? 'text-al-accent' : ''}`}
          data-testid="saved-session-share"
          {...infoProps(
            'Share',
            people > 0
              ? `“${saved.name}” is shared with ${peopleCount(people)}. A press shows who, to share it with another person or to end a share.`
              : `Shares “${saved.name}” with another person, by the email address of their account: they can open it, save over it and take a copy. A press says what that means first.`,
          )}
        >
          Share
        </button>
      )}
      <button
        type="button"
        onClick={() => onAsk('delete')}
        disabled={disabled}
        aria-label={`Delete ${saved.name}`}
        title="Delete this saved session from your account"
        className="al-cell al-on-hover w-5 border-l border-r-0 hover:text-al-danger"
        data-testid="saved-session-delete"
        {...infoProps(
          'Delete saved session',
          `Deletes this session from your account, after asking. It cannot be undone. What is on the field stays.${
            people > 0 ? ` The ${peopleCount(people)} it is shared with ${people === 1 ? 'loses' : 'lose'} it too.` : ''
          }`,
        )}
      >
        ×
      </button>
    </li>
  )
}

/** The last row of a panel that is about the account: the same thing, with a file instead. */
function FileRow({
  label,
  name,
  info,
  onPress,
  disabled = false,
  testId,
}: {
  label: string
  /** What the info view calls it. */
  name: string
  info: string
  onPress: () => void
  disabled?: boolean
  testId: string
}) {
  return (
    <div className="al-bar flex h-5 border-t border-al-border">
      <button
        type="button"
        onClick={onPress}
        disabled={disabled}
        className="al-cell flex-1 justify-start border-r-0 px-1.5"
        data-testid={testId}
        {...infoProps(name, info)}
      >
        {label}
      </button>
    </div>
  )
}

/** One line of the File menu: what it does at the left, its key at the right. */
function MenuRow({
  label,
  keys,
  name,
  info,
  onPress,
  disabled = false,
  testId,
  title,
}: {
  label: string
  /** The key that does the same, as the sheet writes it. */
  keys?: string
  /** What the info view calls it. */
  name: string
  info: string
  onPress: () => void
  disabled?: boolean
  testId: string
  title?: string
}) {
  return (
    <li className="al-bar flex h-5 border-b border-al-border last:border-b-0">
      <button
        type="button"
        onClick={onPress}
        disabled={disabled}
        title={title}
        className="al-cell min-w-0 flex-1 justify-between gap-2 border-r-0 px-1.5"
        data-testid={testId}
        {...infoProps(name, info)}
      >
        <span className="truncate">{label}</span>
        {keys && <span className="shrink-0 font-mono text-[9px] text-al-dim">{keys}</span>}
      </button>
    </li>
  )
}

/** A session file to open, and the field has changes that were not saved: asked once, here. */
function FileAskPanel({
  path,
  onOpen,
  onClose,
}: {
  /** The file, when it is already known which: one opened lately, or handed to the app. */
  path?: string
  onOpen: (path?: string) => void
  onClose: () => void
}) {
  const name = path === undefined ? null : sessionNameOfFile(path)
  return (
    <div data-testid="open-file-ask">
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text">
        {name === null ? 'Open a session file?' : `Open “${name}”?`}
      </p>
      <PanelNote>
        It takes the place of what is on the field. The changes there that were not saved are lost.
      </PanelNote>
      <PanelActions
        action={name === null ? 'Open a file…' : 'Open'}
        info={
          name === null
            ? 'Shows the files to pick from, and opens the one you pick in place of what is on the field. The changes on the field that were not saved are lost.'
            : `Opens “${name}” in place of what is on the field. The changes on the field that were not saved are lost.`
        }
        onAction={() => onOpen(path)}
        onCancel={onClose}
        testId="open-file-confirm"
      />
    </div>
  )
}

function OpenPanel({
  sessions,
  onClose,
  fileRow,
}: {
  sessions: SavedSessions
  onClose: () => void
  /** The row that opens a file instead, where the panel has one: it stands under the list. */
  fileRow?: ReactNode
}) {
  const [asking, setAsking] = useState<{ id: number; what: 'open' | 'delete' } | null>(null)
  const [error, setError] = useState<string | null>(null)
  // The session whose Share panel stands in the list's place.
  const [sharing, setSharing] = useState<number | null>(null)
  const { refresh } = sessions

  // The list may have changed in another browser since the page opened.
  useEffect(() => {
    void refresh().catch((failure: unknown) => setError(messageOf(failure)))
  }, [refresh])

  /** Does what a row was pressed for, and answers what was done: null when it was refused, which the panel's line says. */
  async function run<T>(action: () => Promise<T>, close: boolean): Promise<T | null> {
    setError(null)
    try {
      const done = await action()
      setAsking(null)
      // A session that opened with sounds silent here has the panel that says so in this one's place.
      const silent = typeof done === 'object' && done !== null && 'note' in done
      if (close && !silent) onClose()
      return done
    } catch (failure) {
      setAsking(null)
      setError(messageOf(failure))
      return null
    }
  }

  function ask(saved: SavedSummary, what: 'open' | 'delete' | null) {
    if (what === null) return setAsking(null)
    // Nothing to lose: it opens at once.
    if (what === 'open' && !sessions.unsaved) return void run(() => sessions.open(saved.id), true)
    setAsking({ id: saved.id, what })
  }

  const shared = sharing === null ? undefined : sessions.sessions.find((saved) => saved.id === sharing)
  if (shared) return <SharePanel sessions={sessions} piece={shared} onDone={() => setSharing(null)} />

  return (
    <>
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
                // A server that lists nothing as shared shares no pieces.
                onShare={sessions.shared === null ? undefined : () => setSharing(saved.id)}
                disabled={sessions.busy !== null}
              />
            ))}
          </ul>
        )}
        <SharedRows sessions={sessions} run={run} />
      </div>
      {fileRow}
    </>
  )
}

/**
 * The account has a newer save of the session on the field than the one it
 * started from: saved from another machine, or from a browser. One of the two
 * stays, and the person says which.
 */
function NewerPanel({ sessions, onClose }: { sessions: SavedSessions; onClose: () => void }) {
  const { newer, current, whose } = sessions
  const [error, setError] = useState<string | null>(null)
  if (!newer) return null
  const name = current?.name ?? newer.theirs.name
  const when = savedWhen(newer.theirs.updatedAt)
  const working = sessions.busy !== null
  // Another person saved it, and not this account from somewhere else: who, where the server can say.
  const who = newer.savedBy ? (newer.savedBy.name ?? 'someone else') : null
  // Someone else's piece is in its owner's account, and the save there is called by no account's name.
  const theirs = whose ? 'the newer save' : "the account's save"

  async function answer(doing: () => Promise<unknown>) {
    setError(null)
    try {
      await doing()
      onClose()
    } catch (failure) {
      setError(messageOf(failure))
    }
  }
  const settle = (keep: 'theirs' | 'mine') => void answer(() => sessions.settle(keep))

  if (who !== null) {
    return (
      <div data-testid="session-newer">
        <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text">
          <span className="truncate">{who === 'someone else' ? 'Someone else' : who} saved this session</span>
        </p>
        <PanelNote>
          “{name}” was saved by {who}
          {when ? ` (${when})` : ''} since it was opened here. There is one copy for everyone, and theirs went over
          the one this started from. Opening it loses what is here and not in it; keeping this one saves it over
          theirs; a copy keeps both, this one as a session of your own.
        </PanelNote>
        {error && (
          <PanelNote tone="error" testId="session-newer-error">
            {error}
          </PanelNote>
        )}
        <PanelActions
          action={sessions.busy === 'opening' ? 'Opening…' : 'Open it'}
          info={`Opens ${who}’s save of “${name}” in place of what is on the field${current?.file ? ', and writes it to its file' : ''}. What is here and not in it is lost.`}
          onAction={() => settle('theirs')}
          onCancel={onClose}
          disabled={working}
          wide
          testId="session-newer-open"
        >
          <button
            type="button"
            onClick={() => settle('mine')}
            disabled={working}
            className="al-cell flex-1"
            data-testid="session-newer-keep"
            {...infoProps(
              'Keep mine',
              `Saves what is on the field over ${who}’s save of “${name}”, which is lost: there is one copy for everyone, and no earlier version is kept. They are asked the same the next time their page looks.`,
            )}
          >
            Keep mine
          </button>
          <button
            type="button"
            onClick={() => void answer(() => sessions.save(undefined, { copy: true }))}
            disabled={working}
            className="al-cell flex-1 border-r-0"
            data-testid="session-newer-copy"
            {...infoProps(
              'Save a copy',
              `Leaves ${who}’s save as the one copy, and saves what is on the field as a session of your own, under this name or the next one that is free. The field is on the copy from then on.`,
            )}
          >
            Save a copy
          </button>
        </PanelActions>
      </div>
    )
  }

  return (
    <div data-testid="session-newer">
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text">
        {newer.named
          ? 'Your account has one of this name'
          : whose
            ? `A newer save is in ${whose}’s piece`
            : 'A newer save is in your account'}
      </p>
      <PanelNote>
        {newer.named
          ? `“${name}” is in your account already${when ? `, saved ${when}` : ''}, and this one was never saved there. One of the two stays: opening that one puts it in place of this, and keeping this one saves it over the other. For both, Cancel and use Save As for another name.`
          : `“${name}” was saved from somewhere else${when ? ` (${when})` : ''}. ${
              newer.mine
                ? 'The one here has changes that save does not have. Opening it loses them; keeping this one saves it over the other.'
                : 'Nothing here has changed since, so opening it loses nothing.'
            }`}
      </PanelNote>
      {error && (
        <PanelNote tone="error" testId="session-newer-error">
          {error}
        </PanelNote>
      )}
      <PanelActions
        action={sessions.busy === 'opening' ? 'Opening…' : 'Open it'}
        info={
          newer.mine
            ? `Opens ${theirs} of “${name}” in place of what is on the field${current?.file ? ', and writes it to its file' : ''}. The changes here that it does not have are lost.`
            : `Opens ${theirs} of “${name}” in place of what is on the field${current?.file ? ', and writes it to its file' : ''}. Nothing here has changed since, so nothing is lost.`
        }
        onAction={() => settle('theirs')}
        onCancel={onClose}
        disabled={working}
        testId="session-newer-open"
      >
        {newer.mine && (
          <button
            type="button"
            onClick={() => settle('mine')}
            disabled={working}
            className="al-cell w-20"
            data-testid="session-newer-keep"
            {...infoProps(
              'Keep mine',
              `Saves what is on the field over ${theirs} of “${name}”, which is lost. The other machine is asked the same the next time it looks.`,
            )}
          >
            Keep mine
          </button>
        )}
      </PanelActions>
    </div>
  )
}

/**
 * The sounds the opened session carries that could not be read here, a sound
 * to a line with why, in whole sentences: the top bar has room for a few
 * words. Nothing is asked; it is there to be read.
 */
function SilentPanel({ sessions, onClose }: { sessions: SavedSessions; onClose: () => void }) {
  const { silent } = sessions
  if (silent.length === 0) return null
  return (
    <div data-testid="session-silent">
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text">
        {silent.length === 1 ? 'One sound is silent here' : `${silent.length} sounds are silent here`}
      </p>
      <ul className="max-h-[160px] overflow-y-auto" data-testid="session-silent-sounds">
        {silent.map((sound, index) => (
          <li
            key={index}
            className="px-1.5 text-[10px] leading-5 text-al-muted shadow-[inset_0_-1px_0_var(--color-al-border)] [overflow-wrap:anywhere]"
          >
            <span className="text-al-danger">“{sound.name}”</span> {sound.why.replace(/\.$/, '')}.
          </li>
        ))}
      </ul>
      <PanelNote>
        {silent.length === 1 ? 'Its strokes stay' : 'Their strokes stay'} on the field and make no sound. The session still
        names {silent.length === 1 ? 'it' : 'them'}, and a save keeps the audio it came with.
      </PanelNote>
      <div className="al-bar flex h-5">
        <button
          type="button"
          onClick={onClose}
          className="al-cell al-cell--on flex-1 border-r-0"
          data-testid="session-silent-close"
          {...infoProps(
            'OK',
            infoText(
              'Shuts the panel. The line in the top bar stays until the session is saved or another is opened, and Why beside it shows this again.',
              keyLine('overlay.dismiss'),
            ),
          )}
        >
          OK
        </button>
      </div>
    </div>
  )
}

/**
 * A session just opened carries sounds that could not be read here: the panel
 * that says which and why opens by itself, once for each open, and shuts when
 * there are none any more. The question of a newer save stays in front of it;
 * the line in the top bar leads back to it afterwards.
 */
export function useSilentSoundsPanel(
  silent: readonly SilentSound[],
  setPanel: Dispatch<SetStateAction<SessionPanel | null>>,
) {
  useEffect(() => {
    if (silent.length > 0) setPanel((panel) => (panel === 'newer' ? panel : 'silent'))
    else setPanel((panel) => (panel === 'silent' ? null : panel))
  }, [silent, setPanel])
}

/**
 * One of the top bar's notes: sounds of the opened session are silent here.
 * The bar has room to say how many, or which one; Why opens the panel that
 * says the rest.
 */
export function SilentSoundsNote({ sessions, onShow }: { sessions: SavedSessions; onShow: () => void }) {
  const label = silentSoundsLabel(sessions.silent)
  if (label === null) return null
  const one = sessions.silent.length === 1
  return (
    <div
      className="al-note-cells gap-1 pl-1.5 text-[10px] text-al-danger"
      role="alert"
      data-testid="session-note"
      {...infoProps(
        'Silent sounds',
        `${one ? 'A sound' : 'Sounds'} the opened session carries could not be read here: ${one ? 'its' : 'their'} strokes are silent. The session still names ${one ? 'it' : 'them'}, and a save keeps the audio it came with. Why says which and why. The line goes once the session is saved, or another is opened.`,
      )}
    >
      <span className="truncate" title={sessions.note ?? undefined}>
        {label}
      </span>
      <button
        type="button"
        onClick={onShow}
        className="al-cell border-l border-r-0 text-al-accent"
        data-testid="session-silent-show"
        {...infoProps(
          'Why',
          `Shows which ${one ? 'sound is' : 'sounds are'} silent and why, a sound to a line. It opened by itself when the session did.`,
        )}
      >
        Why
      </button>
    </div>
  )
}

/**
 * The share of the piece on the field has ended: who no longer shares it,
 * and what keeps the piece now. `more` is what a panel has room to add.
 */
function shareEndedLine({ by, name }: NonNullable<SavedSessions['ended']>, more = ''): string {
  return `${by} no longer shares “${name}” with you. ${more}Save keeps it in your own account.`
}

/**
 * What a save or an open that was refused says in the line under the top
 * bar: the refusal's sentence. Null where the refusal is the share of the
 * piece on the field having ended, which the saved sessions have seen to by
 * then: `ShareEndedNote` says in that line who no longer shares it. Null too
 * where the piece on the field was saved from somewhere else meanwhile: the
 * panel that opens asks which of the two stays, and a line beside it would
 * still say so once that is answered.
 * `current` is the link as it stood when the press was made.
 */
export function sessionFailure(error: unknown, current: SavedSessions['current']): string | null {
  if (error instanceof ShareEnded && current?.shared && error.id === current.id) return null
  if (error instanceof SessionConflict && current !== null && error.theirs.id === current.id) return null
  return messageOf(error)
}

/**
 * The piece on the field was someone else's and is no longer shared with the
 * account: Save opens by itself, once for each share that ends, with the
 * piece's name in it. A press of Save is what keeps the piece from here.
 */
export function useShareEndedPanel(
  ended: SavedSessions['ended'],
  setPanel: Dispatch<SetStateAction<SessionPanel | null>>,
) {
  useEffect(() => {
    if (ended) setPanel('save')
  }, [ended, setPanel])
}

/**
 * One of the top bar's notes: who no longer shares the piece on the field,
 * and that Save keeps it. It stands until the piece is saved, or another has
 * the field.
 */
export function ShareEndedNote({ ended }: { ended: SavedSessions['ended'] }) {
  if (!ended) return null
  const line = shareEndedLine(ended)
  return (
    <p
      className="truncate px-1.5 text-[10px] text-al-text"
      title={line}
      role="status"
      data-testid="share-ended-note"
      {...infoProps(
        'Share ended',
        `“${ended.name}” was ${ended.by}’s piece and is no longer shared with you, so it cannot be saved there. What is on the field stays, saved nowhere in your account. Save keeps it there under a name, as a session of your own. The line goes once it is saved, or another session is opened.`,
      )}
    >
      {line}
    </p>
  )
}

function SavePanel({ sessions, onClose }: { sessions: SavedSessions; onClose: () => void }) {
  const { whose, cannotSave, ended } = sessions
  // The saved session a save goes over. A piece that is on a file alone has none: it is saved to the account as a new one.
  const current = sessions.current !== null && sessions.current.id !== null ? sessions.current : null
  // A piece whose share ended is kept under the name it had, unless another is typed.
  const [name, setName] = useState(ended?.name ?? sessions.current?.name ?? '')
  const [error, setError] = useState<string | null>(null)
  const typed = sessionName(name)
  const busy = sessions.busy === 'saving'
  // A copy needs a name of its own.
  const canCopy = current !== null && typed !== null && typed !== current.name

  async function save(copy: boolean) {
    setError(null)
    try {
      // Someone else's piece keeps the name it has, and a copy of it takes that name or the next one that is free.
      await sessions.save(whose ? undefined : name, { copy })
      onClose()
    } catch (failure) {
      // A share that ended at this save is said below, with whose piece it was.
      setError(sessionFailure(failure, sessions.current))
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
      {ended && (
        <PanelNote testId="save-session-ended">{shareEndedLine(ended, 'What is on the field stays as it is. ')}</PanelNote>
      )}
      {current && whose ? (
        <>
          {/* The name is its owner's to give: it is read here, and not changed. */}
          <p
            className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text"
            data-testid="save-session-name-text"
          >
            <span className="truncate">{current.name}</span>
          </p>
          <PanelNote>
            {whose}’s piece, shared with you, under the name {whose} gave it.
            {cannotSave ? '' : ' Save replaces the one copy for everyone; Save a copy makes a session of your own.'}
          </PanelNote>
          {cannotSave && (
            <PanelNote tone="error" testId="save-session-cannot">
              {SERVER_SHARES_NONE}
            </PanelNote>
          )}
        </>
      ) : (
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
            {...infoProps(
              'Session name',
              infoText(
                current
                  ? 'The name the session is saved under in your account. Change it to rename the session, or to save a copy under the new name.'
                  : 'The name the session is saved under in your account.',
                keysLine('Enter'),
              ),
            )}
          />
        </div>
      )}
      {error && (
        <PanelNote tone="error" testId="save-session-error">
          {error}
        </PanelNote>
      )}
      {current && whose ? (
        <PanelActions
          action={busy ? 'Saving…' : 'Save'}
          info={
            cannotSave
              ? SERVER_SHARES_NONE
              : busy
                ? `Saving the session over ${whose}’s piece now.`
                : `Saves what is on the field over “${current.name}”, ${whose}’s piece. The save replaces the one copy for everyone, and no earlier version is kept.`
          }
          submit
          disabled={busy || cannotSave}
          onCancel={onClose}
          testId="save-session-submit"
        >
          <button
            type="button"
            onClick={() => void save(true)}
            disabled={busy}
            title="Keep the shared piece as it is and save this as a session of your own"
            className="al-cell w-20"
            data-testid="save-session-copy"
            {...infoProps(
              'Save a copy',
              `Leaves ${whose}’s piece as it was last saved, and saves what is on the field as a session of your own, under this name or the next one that is free. The field is on the copy from then on.`,
            )}
          >
            Save a copy
          </button>
        </PanelActions>
      ) : (
        <PanelActions
          action={busy ? 'Saving…' : current && typed !== current.name ? 'Rename and save' : 'Save'}
          info={
            busy
              ? 'Saving the session to your account now.'
              : typed === null
                ? 'Type a name first: a session is saved under one.'
                : current && typed !== current.name
                  ? `Renames “${current.name}” to this name and saves what is on the field over it.`
                  : current
                    ? `Saves what is on the field over “${current.name}” in your account.`
                    : 'Saves what is on the field to your account under this name: the strokes, their sounds, the instrument and the effects.'
          }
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
              {...infoProps(
                'Save a copy',
                canCopy
                  ? `Leaves “${current.name}” as it was last saved and saves what is on the field as a new session under this name. The field is on the copy from then on.`
                  : 'A copy needs a name of its own: type a different name first.',
              )}
            >
              Save a copy
            </button>
          )}
        </PanelActions>
      )}
    </form>
  )
}

interface SessionControlsProps extends PanelState {
  sessions: SavedSessions
  /** Whether this browser has the arrangement stored. */
  saveState: SaveState
  /** The Save cell, and Mod+S: over the session's file or its saved session with one press, else asking where or under what name. */
  onSave: () => void
  /** To a file the person picks: Save As where the session has a file, a copy to keep where it cannot. */
  onSaveFile: () => void
  /** The Open cell, and Mod+O: the account's sessions where there is an account, else a file to pick. */
  onOpen: () => void
  /** Opens a session file, asking first when the field has changes that were not saved. */
  onPickFile: (path?: string) => void
  /** Opens a session file at once: the answer to that question. */
  onOpenFile: (path?: string) => void
  /** The file that question is about, while it is being asked; `path` is absent for one still to be picked. */
  fileAsk: { path?: string } | null
  /**
   * New, Open and Save are lines of one File cell: the desktop app and the
   * static site, whose top bar has no room for a cell each. Left out, that is
   * so wherever there is no account.
   */
  menu?: boolean
  /** The account's server as a person would name it ("ambient.town"), where the app signs in to one that is not its own page. */
  serverName?: string | null
  /** Save to account, under File: the session goes to the account too, from this save on. */
  onSaveToAccount?: () => void
  /**
   * On a remote: the main station's name and its session as it says it. The
   * cells are then switched off, and the name is that session's.
   */
  remote?: StationNotes['session']
}

/**
 * The session's cells on a remote, each where it stands on a station that
 * plays: switched off, since sessions are opened and saved where the piece
 * is, and with the name of the main station's session and its unsaved dot in
 * the name's cell.
 */
function RemoteSessionCells({ remote, compact }: { remote: NonNullable<StationNotes['session']>; compact: boolean }) {
  const { main, session } = remote
  const line = switchedOffLine('session', main)
  const name = remoteSessionCell(main, session)
  const cell = (label: string, className: string, testId: string) => (
    <button
      type="button"
      disabled
      title={line}
      className={`al-cell ${className}`}
      data-testid={testId}
      {...infoProps(label, switchedOffInfo('session', main))}
    >
      {label}
    </button>
  )
  return (
    <div className="flex items-stretch" role="group" aria-label="Session">
      {compact ? (
        cell('File', 'al-gap w-10', 'session-menu')
      ) : (
        <>
          {cell('New', 'al-gap w-10', 'session-new')}
          {cell('Open', 'w-10', 'session-open')}
          {cell('Save', 'w-10', 'session-save')}
        </>
      )}
      <button
        type="button"
        disabled
        title={`${name.label}. ${line}`}
        // The name is read, not pressed: it keeps its ink.
        className={`al-cell gap-1 px-1.5 text-[10px] disabled:opacity-100 ${compact ? 'w-[60px]' : 'max-w-[140px] min-w-[60px]'}`}
        data-testid="save-state"
        data-session-name={session?.name ?? undefined}
        data-session-edited={session?.unsaved}
        {...infoProps(name.heading, name.info)}
      >
        <span className="truncate">{name.label}</span>
        {session?.unsaved && <span className="size-1 shrink-0 rounded-full bg-al-accent" aria-label="edited" />}
      </button>
    </div>
  )
}

const SIGN_IN_LEAD = 'Sign in to save sessions and open them again.'

/** What a session file holds, for the info view. */
const FILE_HOLDS =
  'the strokes, their sounds, the instrument and the effects, with the audio of anything recorded and of the Local and Library sounds in use. Factory and generated sounds are made again where the file is opened, so only that audio makes the file large'

/** How many of the files opened lately the File menu lists; the desktop app's own menu has them all. */
const RECENT_ROWS = 5

/**
 * New, Open and Save for the session, and what it is called. New works
 * everywhere. Open and Save go to the account in the Rails app, which asks
 * for a sign-in first, and to a file on disk everywhere: in the desktop app a
 * session stays on its file, as a document does.
 *
 * Where there is an account the three are cells of their own. Where there is
 * none (the desktop app, the static site) they are lines of one File cell,
 * beside the session's name: the top bar is full, and those two cells are
 * exactly as wide as what stood there before sessions had files.
 */
export default function SessionControls({
  sessions,
  saveState,
  panel: openPanel,
  onPanelChange,
  onSave,
  onSaveFile,
  onOpen,
  onPickFile,
  onOpenFile,
  fileAsk,
  menu,
  serverName = null,
  onSaveToAccount,
  remote = null,
}: SessionControlsProps) {
  if (remote) return <RemoteSessionCells remote={remote} compact={menu ?? !sessions.available} />
  const mac = isMacPlatform()
  const { account, current, available, files, whose } = sessions
  // A save, or another session, leaves no sound silent a paint before the
  // panel that said so is shut. It counts as shut from here, so the Open list
  // or the File lines do not show in its place for that frame.
  const panel = openPanel === 'silent' && sessions.silent.length === 0 ? null : openPanel
  const compact = menu ?? !available
  const close = () => onPanelChange(null)
  const toggle = (which: SessionPanel) => (open: boolean) => onPanelChange(open ? which : null)

  /** Save: a session that has a file or a name is saved over with one press; one that has none is asked for it. */
  function pressSave() {
    if (panel === 'save') close()
    // A server that takes no save of someone else's piece is asked for none: the panel says so, and has the copy.
    else if (copyOnly) onPanelChange('save')
    else onSave()
  }

  function pressOpen() {
    if (panel === 'open' || panel === 'silent') close()
    else onOpen()
  }

  const failed = saveState === 'failed'
  const saving = sessions.busy === 'saving'
  const signedIn = available && account !== null
  const onFile = current !== null && current.file !== null
  // Saved somewhere this build can reach, so it has a name.
  const named = current !== null && (onFile || signedIn)
  // It could be: there is somewhere here that keeps a session under a name.
  const nameable = signedIn || files?.keepsPaths === true
  const inAccount = signedIn && current !== null && current.id !== null
  // Where the account's side of it is saved: someone else's piece is in its owner's account, and is called by their name.
  const there = whose ? `${whose}’s piece` : 'your account'
  const There = whose ? there : 'Your account'
  const place = onFile ? (inAccount ? `its file and ${there}` : 'its file') : there
  // How many people a session of the account's own on the field is shared with.
  const sharedWith =
    inAccount && !whose ? (sessions.sessions.find((saved) => saved.id === current.id)?.sharedWith ?? 0) : 0
  // Someone else's, or the account's own and shared: there is one copy of it for everyone, which a save replaces.
  const oneCopy = whose !== null || sharedWith > 0
  const sharedTitle = sharedWith > 0 ? `Shared with ${peopleCount(sharedWith)}. ` : ''
  const sharedInfo = whose
    ? `${whose} shares it with you.`
    : sharedWith > 0
      ? `It is shared with ${peopleCount(sharedWith)}.`
      : null
  const ONE_COPY = ' The save replaces the one copy for everyone, and no earlier version is kept.'
  // Someone else's piece on a server that takes no save of it, and on no file a save would be written to.
  const copyOnly = sessions.cannotSave && !onFile
  // How the account's copy stands, for a session that is on a file and in the account.
  const accountState = !inAccount
    ? null
    : sessions.newer
      ? 'newer there'
      : current.behind
        ? 'waiting'
        : current.edited
          ? 'changed here'
          : 'in step'
  const label = failed ? 'Not saved' : saving ? 'Saving…' : named ? current.name : nameable ? 'Untitled' : 'Saved'
  const stateTitle = failed
    ? 'The browser would not store the session; it will be lost on reload'
    : named
      ? current.edited
        ? `Changed since it was saved to ${place}. The app has the changes; Save puts them there.`
        : onFile
          ? `Saved to ${current.file}${inAccount ? (current.behind ? `. ${There} does not have the last save yet` : ` and to ${there}`) : ''}`
          : whose
            ? `Saved as ${there}, shared with you`
            : 'Saved to your account'
      : signedIn
        ? 'Kept in this browser. Save puts it in your account under a name.'
        : nameable
          ? 'Kept by the app. Save writes it to a file you pick.'
          : 'The session is kept in this browser and comes back on reload'

  // The same, at the length the info view has room for.
  const stateInfo = failed
    ? 'The browser would not store the session, so it will be lost when the page is reloaded. Its storage may be full or blocked.'
    : saving
      ? 'Saving the session now.'
      : named
        ? current.edited
          ? `“${current.name}” has changed since it was saved to ${place}: the dot says so. The app has the changes and brings them back when it is opened again; Save puts them in ${place}.`
          : onFile
            ? `“${current.name}” is saved to its file, with nothing changed since: ${current.file}.${
                inAccount
                  ? current.behind
                    ? ` ${There} could not be given the last save; it gets it the next time the app can reach it.`
                    : ` ${There} has the same save.`
                  : ''
              }`
            : `“${current.name}” is saved to ${there}, with nothing changed since.`
        : signedIn
          ? 'The session is kept in this browser, a moment after every change, and is not in your account yet. Save puts it there under a name.'
          : nameable
            ? 'The session is kept by the app, a moment after every change, and comes back when the app is opened again. It is in no file yet: Save writes it to one you pick.'
            : 'The session is kept in this browser and comes back when the page is opened again. It saves by itself a moment after every change.'

  const saveInfo = saving
    ? 'Saving the session now.'
    : copyOnly
      ? SERVER_SHARES_NONE
      : onFile
        ? `Writes what is on the field over “${current.name}” on disk, at one press${
            inAccount && !sessions.cannotSave
              ? `, and saves it ${whose ? `over ${there}` : 'to your account'} with the same press`
              : ''
          }. Its file is ${current.file}.${sessions.cannotSave ? ` ${SERVER_SHARES_NONE}` : inAccount && oneCopy ? ONE_COPY : ''}`
        : signedIn && current
          ? `Saves what is on the field over “${current.name}”${whose ? `, ${there},` : ' in your account,'} at one press.${oneCopy ? ONE_COPY : ''}`
          : files?.keepsPaths
            ? `Asks where, and writes the session to a file there: ${FILE_HOLDS}. From then on a press saves over that file.`
            : available && !account
              ? 'Sessions are saved to your account, so this asks you to sign in first, or writes the session to a file instead. This browser keeps the session by itself all the same.'
              : available
                ? 'Asks for a name and saves the session to your account: the strokes, their sounds, the instrument and the effects. It can go to a file from the same panel.'
                : `Writes the session to a file for you to keep: ${FILE_HOLDS}. Open brings it back, here or in the desktop app. This browser keeps the session by itself all the same.`
  const openInfo = available
    ? account
      ? sessions.shared !== null
        ? 'Lists the sessions saved to your account, to open one in place of what is on the field, to share one or to delete one, and under them the pieces other people share with you. A session file opens from the same panel.'
        : 'Lists the sessions saved to your account, to open one in place of what is on the field, or to delete one. A session file opens from the same panel.'
      : 'Sessions are saved to your account, so this asks you to sign in first, or opens a session from a file instead. Signing in leaves the field as it is.'
    : 'Opens a session from a file, in place of what is on the field. It asks first when the field has changes that were not saved.'

  const openFileRow = files && (
    <FileRow
      label="Open a file…"
      name="Open a file"
      info={`Opens a session from a .${SESSION_FILE_EXTENSION} file on this computer, in place of what is on the field. It asks first when the field has changes that were not saved.`}
      onPress={() => onPickFile()}
      disabled={sessions.busy !== null}
      testId="open-session-file"
    />
  )
  const saveFileRow = files && (
    <FileRow
      label={files.keepsPaths && onFile ? 'Save as another file…' : 'Save to a file…'}
      name="Save to a file"
      info={
        files.keepsPaths
          ? `Asks where, and writes the session to a .${SESSION_FILE_EXTENSION} file there: ${FILE_HOLDS}. The session is on that file from then on.`
          : `Writes the session to a .${SESSION_FILE_EXTENSION} file for you to keep: ${FILE_HOLDS}. It is a copy: the session stays where it is.`
      }
      onPress={() => {
        close()
        onSaveFile()
      }}
      disabled={saving}
      testId="save-session-file"
    />
  )

  const newInfo = infoText(
    'Starts a new session: clears the field, its sounds, the instrument and the effects. It asks first, and says what is kept of the session on the field.',
    keyLine('session.new'),
    'A browser keeps that key for a new window, so it works in the desktop app only.',
  )
  const keys = (shortcut: string) => formatShortcutKeys(shortcut, mac)

  /** The session's name, or how it is kept: in the File cell's row, it is as wide as the state it took the place of. */
  // A session of the account that is on no file has a name to change; one on a file is saved as another.
  const renames = signedIn && current !== null && current.id !== null && !onFile
  // Where Save is a line under File and no cell of its own, the name is the cell to save with while there is something to save.
  const saves = compact && current !== null && current.edited
  const nameCell = named ? (
    <button
      type="button"
      onClick={() => {
        // Changed since it was saved: the press saves it where it is.
        if (saves) onSave()
        else if (renames) onPanelChange(panel === 'save' ? null : 'save')
        else onSaveFile()
      }}
      className={`al-cell gap-1 px-1.5 text-[10px] ${compact ? 'w-[60px]' : 'max-w-[140px] min-w-[60px]'}`}
      title={
        saves
          ? `${current.name}. ${stateTitle} ${sharedTitle}Click to save.`
          : renames
            ? `${compact ? `${current.name}. ` : ''}${stateTitle}. ${sharedTitle}${
                whose ? 'Click to save it, or to save a copy of your own.' : 'Click to rename it or save a copy.'
              }`
            : `${current.name}. ${stateTitle}. ${sharedTitle}Click to save it as another file.`
      }
      data-testid="save-state"
      data-save-state={saveState}
      data-session-name={current.name}
      data-session-edited={current.edited}
      data-session-file={current.file ?? undefined}
      {...infoProps(
        failed ? 'Not saved' : 'Session',
        saves
          ? infoText(stateInfo, sharedInfo, `A press saves it to ${place}.`, keyLine('session.save'))
          : renames
          ? infoText(
              stateInfo,
              sharedInfo,
              whose
                ? 'A press opens Save: over the one copy for everyone, or as a copy of your own.'
                : 'A press opens its name, to rename it or to save a copy.',
            )
          : infoText(
              stateInfo,
              sharedInfo,
              'A press asks where, and saves it as another file: the session is on that one from then on.',
              keyLine('session.saveAs'),
            ),
      )}
    >
      <span className="truncate">{label}</span>
      {oneCopy && (
        // Someone else's piece, or one's own that is shared: the mark keeps its width where the name is cut short.
        <span
          className="size-1.5 shrink-0 rounded-full border border-al-muted"
          aria-label={whose ? `shared by ${whose}` : `shared with ${peopleCount(sharedWith)}`}
          data-testid="session-shared-mark"
        />
      )}
      {current.edited && !saving && !failed && (
        <span className="size-1 shrink-0 rounded-full bg-al-accent" aria-label="edited" />
      )}
    </button>
  ) : (
    // Kept by the app and in no file or account yet: a press is Save.
    <button
      type="button"
      onClick={pressSave}
      disabled={saving}
      className={`al-cell w-[60px] text-[10px] disabled:opacity-100 ${failed ? 'text-al-danger' : 'text-al-dim'}`}
      title={`${stateTitle}. Click to save it${nameable ? ' under a name' : ' to a file'}.`}
      data-testid="save-state"
      data-save-state={saveState}
      {...infoProps(failed ? 'Not saved' : label, infoText(stateInfo, `A press is Save. ${saveInfo}`, keyLine('session.save')))}
    >
      {label}
    </button>
  )

  if (compact) {
    const recent = files?.keepsPaths ? sessions.recentFiles.slice(0, RECENT_ROWS) : []
    const where = serverName ?? 'your account'
    /** A line that hands the work on: the menu shuts first, so what is asked for can open a panel of its own. */
    const hand = (act: () => void) => () => {
      close()
      act()
    }
    /** Back to the lines: a panel reached from one of them goes back to them. */
    const back = () => onPanelChange('file')
    return (
      <div className="flex items-stretch" role="group" aria-label="Session">
        <HeaderPanel
          open={panel !== null}
          onOpenChange={(open) => onPanelChange(open ? 'file' : null)}
          label="File"
          title="New, Open and Save for the session"
          cellClassName="al-gap w-10"
          name="File"
          width={260}
          testId="session-menu"
          showing={panel ?? undefined}
          info={infoProps(
            'File',
            files
              ? `New, Open and Save for the session. Save writes it to a .${SESSION_FILE_EXTENSION} file on disk and Open reads one back${files.keepsPaths ? '; the files opened lately are listed here too' : ''}. Each line names its key.${available ? ' Your account is here as well: a session kept there opens on another machine.' : ''}`
              : 'Starts a new session, after asking.',
          )}
        >
          {panel === 'new' ? (
            <NewPanel sessions={sessions} onClose={close} />
          ) : panel === 'open' && fileAsk ? (
            <FileAskPanel path={fileAsk.path} onOpen={onOpenFile} onClose={close} />
          ) : panel === 'newer' && sessions.newer ? (
            <NewerPanel sessions={sessions} onClose={close} />
          ) : panel === 'silent' ? (
            <SilentPanel sessions={sessions} onClose={close} />
          ) : panel === 'sign-in' && available && !account ? (
            <SignInForm
              sessions={sessions}
              lead={`Sign in to ${where} to keep sessions there and open them on another machine.`}
              comes="The sessions saved to your account come with it."
              onDone={back}
            />
          ) : panel === 'account' && signedIn ? (
            <OpenPanel sessions={sessions} onClose={close} />
          ) : panel === 'save' && signedIn ? (
            <SavePanel sessions={sessions} onClose={close} />
          ) : (
            <ul data-testid="session-menu-lines">
              <MenuRow
                label="New session"
                keys={keys('Mod+N')}
                name="New"
                info={newInfo}
                onPress={() => onPanelChange('new')}
                testId="session-new"
              />
              {files && (
                <MenuRow
                  label="Open…"
                  keys={keys('Mod+O')}
                  name="Open"
                  info={infoText(
                    'Opens a session from a file, in place of what is on the field. It asks first when the field has changes that were not saved.',
                    keyLine('session.open'),
                  )}
                  onPress={hand(onOpen)}
                  disabled={sessions.busy !== null}
                  testId="session-open"
                />
              )}
              {recent.map((file) => (
                <MenuRow
                  key={file.path}
                  label={file.name}
                  name="Opened lately"
                  info={`Opens “${file.name}” again, in place of what is on the field: ${file.path}. It asks first when the field has changes that were not saved.`}
                  title={file.path}
                  onPress={hand(() => onPickFile(file.path))}
                  disabled={sessions.busy !== null}
                  testId="session-recent"
                />
              ))}
              {files && (
                <MenuRow
                  label="Save"
                  keys={keys('Mod+S')}
                  name="Save"
                  info={infoText(saveInfo, keyLine('session.save'))}
                  onPress={copyOnly ? () => onPanelChange('save') : hand(onSave)}
                  disabled={saving}
                  testId="session-save"
                />
              )}
              {files?.keepsPaths && (
                <MenuRow
                  label="Save As…"
                  keys={keys('Mod+Shift+S')}
                  name="Save As"
                  info={infoText(
                    `Asks where, and writes the session to a .${SESSION_FILE_EXTENSION} file there: ${FILE_HOLDS}. The session is on that file from then on${
                      inAccount && onFile
                        ? whose
                          ? `, and ${there} stays as it was last saved`
                          : ', and the account keeps the one saved under the first'
                        : ''
                    }.`,
                    keyLine('session.saveAs'),
                  )}
                  onPress={hand(onSaveFile)}
                  disabled={saving}
                  testId="session-save-as"
                />
              )}
              {available && !account && (
                <MenuRow
                  label={`Sign in to ${where}…`}
                  name="Sign in"
                  info={`Asks for the email and password of your account at ${where}. Signed in, a session can be kept in the account as well as in its file, and opened on another machine or in a browser. The field stays as it is.`}
                  onPress={() => onPanelChange('sign-in')}
                  testId="session-sign-in"
                />
              )}
              {signedIn && (
                <MenuRow
                  label="Open from account…"
                  name="Open from account"
                  info={
                    sessions.shared !== null
                      ? 'Lists the sessions saved to your account, to open one in place of what is on the field, to share one or to delete one, and under them the pieces other people share with you.'
                      : 'Lists the sessions saved to your account, to open one in place of what is on the field, or to delete one. One saved on another machine or in a browser is here too.'
                  }
                  onPress={() => onPanelChange('account')}
                  disabled={sessions.busy !== null}
                  testId="session-account-open"
                />
              )}
              {signedIn && (
                <MenuRow
                  label={inAccount ? (whose ? `Shared by ${whose}` : 'In your account') : 'Save to account'}
                  keys={accountState ?? undefined}
                  name={inAccount ? (whose ? 'Shared with you' : 'In your account') : 'Save to account'}
                  info={
                    sessions.newer
                      ? sessions.newer.named
                        ? 'Your account already has a session of this name. A press asks which of the two stays.'
                        : sessions.newer.savedBy
                          ? `${sessions.newer.savedBy.name ?? 'Someone else'} saved this session since it was opened here, and there is one copy for everyone. A press asks which of the two stays.`
                          : `${There} has a newer save of this session, from somewhere else. A press asks which of the two stays.`
                      : inAccount
                        ? `${
                            whose
                              ? `“${current.name}” is ${there}, shared with you: Save ${
                                  onFile ? 'writes its file and replaces' : 'replaces'
                                } the one copy for everyone, and a save by someone else is asked about when the app starts or comes back to the front.`
                              : `“${current.name}” is kept in your account too: Save writes its file and the account together, and a save from another machine is picked up when the app starts or comes back to the front.`
                          } ${
                            current.behind
                              ? `${whose ? There : 'The account'} could not be given the last save; a press tries again.`
                              : current.edited
                                ? 'It has changed here since; a press saves it.'
                                : 'The two are in step.'
                          }`
                        : onFile
                          ? `Saves “${current.name}” to your account as well as to its file, from now on with every Save, so it opens on another machine or in a browser. Factory and generated sounds are made again there; recorded takes go with it.`
                          : 'Asks for a name and saves the session to your account, so it opens on another machine or in a browser. Factory and generated sounds are made again there; recorded takes go with it.'
                  }
                  onPress={sessions.newer ? () => onPanelChange('newer') : inAccount ? hand(onSave) : hand(() => onSaveToAccount?.())}
                  disabled={saving}
                  testId="session-account-save"
                />
              )}
              {signedIn && (
                <MenuRow
                  label="Sign out"
                  keys={account.email}
                  name="Sign out"
                  info={`Signs ${account.email} out of ${where} in this app. Sessions stay in their files and in the account; the app no longer saves to it or looks there.`}
                  onPress={hand(() => void sessions.signOut().catch(() => {}))}
                  testId="session-sign-out"
                />
              )}
            </ul>
          )}
        </HeaderPanel>
        {nameCell}
      </div>
    )
  }

  return (
    <div className="flex items-stretch" role="group" aria-label="Session">
      <HeaderPanel
        open={panel === 'new'}
        onOpenChange={toggle('new')}
        label="New"
        title="Start a new session: clears the field, the instrument and the effects, after asking"
        cellClassName="al-gap w-10"
        name="New session"
        width={260}
        testId="session-new"
        info={infoProps('New', newInfo)}
      >
        <NewPanel sessions={sessions} onClose={close} />
      </HeaderPanel>
      <HeaderPanel
        open={panel === 'open' || panel === 'silent'}
        onOpenChange={toggle('open')}
        onCellPress={pressOpen}
        showing={panel ?? undefined}
        disabled={sessions.busy === 'opening'}
        label="Open"
        title={`Open a session (${formatShortcutKeys('Mod+O', mac)})`}
        cellClassName="w-10"
        name="Open a session"
        width={300}
        testId="session-open"
        info={infoProps('Open', infoText(openInfo, keyLine('session.open')))}
      >
        {panel === 'silent' ? (
          <SilentPanel sessions={sessions} onClose={close} />
        ) : fileAsk ? (
          <FileAskPanel path={fileAsk.path} onOpen={onOpenFile} onClose={close} />
        ) : (
          <>
            {account ? (
              <OpenPanel sessions={sessions} onClose={close} fileRow={openFileRow} />
            ) : (
              <>
                <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />
                {openFileRow}
              </>
            )}
          </>
        )}
      </HeaderPanel>
      <HeaderPanel
        open={panel === 'save' || panel === 'newer'}
        onOpenChange={toggle('save')}
        onCellPress={pressSave}
        showing={panel ?? undefined}
        disabled={saving}
        label="Save"
        title={`Save the session (${formatShortcutKeys('Mod+S', mac)})`}
        cellClassName="w-10"
        name="Save the session"
        width={300}
        testId="session-save"
        info={infoProps('Save', infoText(saveInfo, keyLine('session.save')))}
      >
        {panel === 'newer' && sessions.newer ? (
          <NewerPanel sessions={sessions} onClose={close} />
        ) : (
          <>
            {account ? (
              <SavePanel sessions={sessions} onClose={close} />
            ) : (
              <SignInForm sessions={sessions} lead={SIGN_IN_LEAD} />
            )}
            {saveFileRow}
          </>
        )}
      </HeaderPanel>
      {nameCell}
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
      info={infoProps(
        'Sign in',
        'Asks for the email and password of your account. Signed in, you can save sessions to it and open them again, and your library and the agent chat are there. The field stays as it is.',
      )}
    >
      <SignInForm
        sessions={sessions}
        lead="Your saved sessions, library and agent."
        onDone={() => onPanelChange(null)}
      />
    </HeaderPanel>
  )
}
