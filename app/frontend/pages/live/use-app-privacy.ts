import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { findDesktopPrivacy, type AppPermission, type AppPrivacyStatus, type DesktopPrivacy } from './app-privacy'

/** What the Mac allows the desktop app, as Settings shows it and presses it. */
export interface AppPrivacy {
  /** Null until the shell has answered. */
  status: AppPrivacyStatus | null
  /** A press is with the shell and has no answer yet: the Mac's own dialog may be up. */
  busy: boolean
  /** What came of the last press, when it changed nothing: the shell did not answer. */
  note: string | null
  /** Reads how both stand again. Each of these resolves once the shell has answered. */
  look: () => Promise<void>
  /** Has the Mac ask for a microphone it has not asked for yet, or opens System Settings where the thing is switched on. */
  ask: (permission: AppPermission) => Promise<void>
  /** Quits the app and starts it again. The person's press alone: nothing else calls it. */
  reopen: () => Promise<void>
}

/**
 * What the Mac allows the desktop app: what the shell says of it, kept up to
 * date as the shell tells of each change (the person answered the Mac's
 * question, or came back from System Settings). Null in a browser, and in
 * the app anywhere but on a Mac.
 */
export function useAppPrivacy(find: () => DesktopPrivacy | null = findDesktopPrivacy): AppPrivacy | null {
  const [shell] = useState(find)
  const [status, setStatus] = useState<AppPrivacyStatus | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts what the shell has said: an answer to something asked before a later word of its is stale.
  const said = useRef(0)
  // Counts the asks under way: an agent's look can be answered while the Mac's dialog is still up.
  const asks = useRef(0)

  useEffect(() => {
    if (!shell) return
    const stop = shell.onChange((next) => {
      said.current += 1
      setStatus(next)
    })
    const before = said.current
    shell.status().then(
      (answer) => {
        if (answer && said.current === before) setStatus(answer)
      },
      () => {},
    )
    return stop
  }, [shell])

  const ask = useCallback(
    (request: (shell: DesktopPrivacy) => Promise<AppPrivacyStatus>): Promise<void> => {
      if (!shell) return Promise.resolve()
      asks.current += 1
      setBusy(true)
      setNote(null)
      const before = said.current
      return request(shell)
        .then(
          (answer) => {
            // What the shell has said since this was asked is the same or newer than its answer.
            if (!answer || said.current !== before) return
            setStatus(answer)
          },
          () => setNote('The app did not answer. Try again.'),
        )
        .finally(() => {
          asks.current -= 1
          setBusy(asks.current > 0)
        })
    },
    [shell],
  )

  return useMemo<AppPrivacy | null>(
    () =>
      shell && {
        status,
        busy,
        note,
        look: () => ask((privacy) => privacy.look()),
        ask: (permission) => ask((privacy) => privacy.ask(permission)),
        reopen: () => ask((privacy) => privacy.reopen()),
      },
    [ask, busy, note, shell, status],
  )
}
