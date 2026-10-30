import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { findDesktopWatchedFolder, type DesktopWatchedFolder, type WatchedFolderStatus } from './watched-folder'

/** The folder the desktop app watches, as Settings shows and changes it. */
export interface WatchedFolder {
  /** Null until the shell has answered. */
  status: WatchedFolderStatus | null
  /** The folder panel is up, or the shell is letting the folder go or reading it again. */
  busy: boolean
  /** What came of the last press, when it changed nothing: the shell did not answer. */
  note: string | null
  /** Shows the system's folder panel and watches what is picked. Each of these resolves once the shell has answered. */
  choose: () => Promise<void>
  /** Stops watching. Nothing in the folder is touched. */
  forget: () => Promise<void>
  /** Reads the folder again now. */
  look: () => Promise<void>
}

/**
 * The desktop app's watched folder: what the shell says of it, kept up to
 * date as the shell tells of each change. Null in a browser, which watches
 * nothing.
 */
export function useWatchedFolder(find: () => DesktopWatchedFolder | null = findDesktopWatchedFolder): WatchedFolder | null {
  const [shell] = useState(find)
  const [status, setStatus] = useState<WatchedFolderStatus | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts what the shell has said: an answer to something asked before a later word of its is stale.
  const said = useRef(0)
  // Counts the asks under way: an agent's look can be answered while the person's folder panel is still up.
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
    (request: (shell: DesktopWatchedFolder) => Promise<WatchedFolderStatus | null>): Promise<void> => {
      if (!shell) return Promise.resolve()
      asks.current += 1
      setBusy(true)
      setNote(null)
      const before = said.current
      return request(shell)
        .then(
          (answer) => {
            // Null: the person closed the panel, and what is watched is as it was. And what the
            // shell has said since this was asked is the same or newer than its answer.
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

  return useMemo<WatchedFolder | null>(
    () =>
      shell && {
        status,
        busy,
        note,
        choose: () => ask((folder) => folder.choose()),
        forget: () => ask((folder) => folder.forget()),
        look: () => ask((folder) => folder.look()),
      },
    [ask, busy, note, shell, status],
  )
}
