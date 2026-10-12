import { useCallback, useEffect, useRef, useState } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'
import { infoProps } from '@kieranklaassen/live-mix/react'

import {
  APP_UPDATE_NOTE_DISMISS_INFO,
  APP_UPDATE_NOTE_SHOW_INFO,
  appUpdateLine,
  appUpdateNews,
  appUpdateNoteInfo,
  appUpdateNoteWords,
  readSaidAppUpdate,
  storeSaidAppUpdate,
  type AppUpdateStatus,
} from './app-update'

/**
 * The newer build the top bar's note is up for. The app looks by itself, so
 * a newer build arrives with nobody having asked: it is said once, when the
 * update first stands where the person has something to get or to restart
 * for, and remembered on this computer (`APP_UPDATE_SAID_KEY`), so the next
 * start does not say it again. A build newer still is said by itself. The
 * note put away, or shown, does not come back.
 *
 * `waits`: another note with presses in it is up, and the bar has room for
 * one. The build is said, and remembered as said, once that one has gone.
 */
export function useAppUpdateNote(status: AppUpdateStatus | null, storage: StorageLike | null, waits = false) {
  // The build the note is up for, as it is remembered; null while there is none to say, and once it is put away.
  const [showing, setShowing] = useState<string | null>(null)
  // The build said last in this page: where nothing can be kept, it is still said once a start.
  const said = useRef<string | null>(null)
  const news = appUpdateNews(status)
  useEffect(() => {
    if (news === null || waits || said.current === news || readSaidAppUpdate(storage) === news) return
    said.current = news
    storeSaidAppUpdate(storage, news)
    setShowing(news)
  }, [news, waits, storage])
  const dismiss = useCallback(() => setShowing(null), [])
  // While the app looks again the update stands elsewhere for a moment: the note is back with the same build after it.
  return { showing: showing !== null && showing === news && !waits ? status : null, dismiss }
}

interface AppUpdateNoteProps {
  /** The update as it stands, while its newer build is being said; nothing is drawn for null. */
  showing: AppUpdateStatus | null
  /** Opens the settings on General, where the update's rows are. */
  onShow: () => void
  onDismiss: () => void
}

/**
 * One of the top bar's notes: the site has a newer build of the app than
 * this copy, or one is downloaded and waits for the app to quit. The bar has
 * room for a word or two, so the note is one short press that shows the
 * settings, where the whole of it is said, and one that puts it away. The
 * line the settings say is its title. It takes no focus and no key, covers
 * nothing, and stays until it is shown or put away.
 */
export function AppUpdateNote({ showing, onShow, onDismiss }: AppUpdateNoteProps) {
  const text = showing && appUpdateLine(showing)
  if (!showing || !text) return null
  return (
    <div
      className="al-note-cells text-[10px] text-al-text"
      role="status"
      data-testid="app-update-note"
      data-state={showing.state}
      {...infoProps('A newer version', appUpdateNoteInfo(showing))}
    >
      <button
        type="button"
        onClick={() => {
          onDismiss()
          onShow()
        }}
        title={text}
        className="al-cell min-w-0 truncate border-r-0 text-al-accent"
        data-testid="app-update-note-show"
        {...infoProps(appUpdateNoteWords(showing), APP_UPDATE_NOTE_SHOW_INFO)}
      >
        {appUpdateNoteWords(showing)}
      </button>
      <button
        type="button"
        onClick={onDismiss}
        aria-label="Not now"
        className="al-cell w-5 border-l border-r-0 text-al-muted"
        data-testid="app-update-note-dismiss"
        {...infoProps('Not now', APP_UPDATE_NOTE_DISMISS_INFO)}
      >
        ×
      </button>
    </div>
  )
}
