import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { appUpdateUnderWay, findDesktopUpdate, type AppUpdateStatus, type DesktopUpdate } from './app-update'

/** The desktop app's update, as Settings shows it and presses it. */
export interface AppUpdate {
  /** Null until the shell has answered. */
  status: AppUpdateStatus | null
  /** A press is with the shell and has no answer yet. */
  busy: boolean
  /** What came of the last press, when it changed nothing: the shell did not answer. */
  note: string | null
  /**
   * Asks the site now, and resolves once it has answered. While the site is
   * being asked already, or a newer build is on its way, nothing more is
   * asked: the answer is the one being waited for.
   */
  check: () => Promise<void>
  /** Quits, puts the newer build in and starts it, when one is ready. The person's press alone: nothing else calls it. */
  restart: () => Promise<void>
  /** Opens the page the newer build is downloaded from, in the browser. */
  page: () => Promise<void>
  /** Whether the app looks by itself. */
  setAutomatic: (on: boolean) => Promise<void>
}

/**
 * The desktop app's update: what the shell says of it, kept up to date as
 * the shell tells of each change (a look that began, a download that ended).
 * Null in a browser, and in an app that has no updater.
 */
export function useAppUpdate(find: () => DesktopUpdate | null = findDesktopUpdate): AppUpdate | null {
  const [shell] = useState(find)
  const [status, setStatus] = useState<AppUpdateStatus | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts what the shell has said: an answer to something asked before a later word of its is stale.
  const said = useRef(0)
  // Counts the asks under way: the menu's look can be answered while a press of the switch is still out.
  const asks = useRef(0)
  // The status as last heard, for a look asked for between two draws.
  const heard = useRef<AppUpdateStatus | null>(null)
  heard.current = status

  useEffect(() => {
    if (!shell) return
    const stop = shell.onChange((next) => {
      said.current += 1
      heard.current = next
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
    (request: (shell: DesktopUpdate) => Promise<AppUpdateStatus>): Promise<void> => {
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

  return useMemo<AppUpdate | null>(
    () =>
      shell && {
        status,
        busy,
        note,
        check: () => (appUpdateUnderWay(heard.current) ? Promise.resolve() : ask((update) => update.check())),
        restart: () => ask((update) => update.restart()),
        page: () => ask((update) => update.page()),
        setAutomatic: (on) => ask((update) => update.automatic(on)),
      },
    [ask, busy, note, shell, status],
  )
}
