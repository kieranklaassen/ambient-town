// How the desktop app's update stands, as the page has it.
//
// The app's shell looks for a newer build by itself, a little after it starts
// and then every few hours, and where it can it downloads one in the
// background (`desktop/updater.mjs`). It never restarts by itself: the person
// is playing. Here that becomes rows of Settings, General, where the browser
// has its way to the Mac app: which copy this is, what the site has, and the
// one press that fits (look now, get it from the site's page, restart). A
// note in the top bar says a newer build once (`app-update-note.tsx`).
//
// The page learns only what the shell says. It fetches nothing and installs
// nothing: the shell asks the site, and the newer build is put in by the
// shell, or by the person from the site's page.

import type { StorageLike } from '@kieranklaassen/live-mix'

/** A copy of the app as it is named: its version, and the commit it was built from. */
export interface AppCopy {
  version: string
  /** The first seven characters; null when the build's stamp has none. */
  commit: string | null
}

/** What the shell says of the app's update. */
export interface AppUpdateStatus {
  /** This copy. */
  current: AppCopy & { builtAt: string | null }
  /** A newer build can be downloaded and put in from here: this copy is signed with a Developer ID, packaged, on a Mac. */
  canInstall: boolean
  /** The app looks by itself: a little after it starts, then every few hours. */
  automatic: boolean
  /**
   * `idle` before the first look, `checking` while the site is asked,
   * `current` when it has nothing newer. `available`: there is a newer build
   * and it is not being put in from here; the person gets it from its page.
   * `downloading`, then `ready`: it is downloaded, and goes in when the app
   * next quits.
   */
  state: 'idle' | 'checking' | 'current' | 'available' | 'downloading' | 'ready'
  /** The newer build, from `available` on. `page` is where a person downloads it. `needed`: this copy no longer pairs with the site. */
  update: null | (AppCopy & { publishedAt: string | null; page: string; needed: boolean })
  /** Why the last look or the download did not go through, in words for the person; null otherwise. */
  error: string | null
  /** When the site last answered, as an ISO time. */
  checkedAt: string | null
}

/** `ambientLiveDesktop.update`, as the preload script exposes it. */
export interface DesktopUpdate {
  status: () => Promise<AppUpdateStatus>
  /** Asks the site now. Answers once the site has answered; `onChange` tells when a download ends. */
  check: () => Promise<AppUpdateStatus>
  /** `ready`: quits, puts the newer build in and starts it. Any other state: nothing. */
  restart: () => Promise<AppUpdateStatus>
  /** Opens the page the newer build is downloaded from, in the browser. */
  page: () => Promise<AppUpdateStatus>
  automatic: (on: boolean) => Promise<AppUpdateStatus>
  /** Hears of every change; returns the function that stops listening. */
  onChange: (listener: (status: AppUpdateStatus) => void) => () => void
}

/** The shell's updater, in a desktop app that has one; null in a browser, and in an app with no stamp or no server to ask. */
export function findDesktopUpdate(): DesktopUpdate | null {
  const candidate = (globalThis as { ambientLiveDesktop?: { update?: Partial<DesktopUpdate> } }).ambientLiveDesktop?.update
  return candidate &&
    typeof candidate.status === 'function' &&
    typeof candidate.check === 'function' &&
    typeof candidate.restart === 'function' &&
    typeof candidate.page === 'function' &&
    typeof candidate.automatic === 'function' &&
    typeof candidate.onChange === 'function'
    ? (candidate as DesktopUpdate)
    : null
}

/** What the app is called, ahead of a copy's version. */
export const APP_NAME = 'Ambient Town'

/** A copy by its name: "Ambient Town 0.1.0 (975fef5)", and without the brackets where its stamp names no commit. */
export function appCopyName(copy: AppCopy): string {
  const commit = copy.commit?.trim().slice(0, 7)
  return `${APP_NAME} ${copy.version}${commit ? ` (${commit})` : ''}`
}

/** A day as a sentence says it: "12 Oct 2026". Null for what is no time. */
function dayOf(iso: string | null): string | null {
  const at = iso === null ? null : new Date(iso)
  if (!at || Number.isNaN(at.getTime())) return null
  return at.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' })
}

/** The address of the newer build's page, taken apart; null when it is no address. */
function pageOf(update: AppUpdateStatus['update']): URL | null {
  try {
    return update ? new URL(update.page) : null
  } catch {
    return null
  }
}

/** The site the newer build is on, by its name: "ambient.town". Read off the page's address, so another server says its own. */
export function updateSite(update: AppUpdateStatus['update']): string {
  return pageOf(update)?.host || 'the site'
}

/** The page the newer build is downloaded from, as a sentence names it: "ambient.town/download". */
function updatePlace(update: AppUpdateStatus['update']): string {
  const page = pageOf(update)
  return page?.host ? `${page.host}${page.pathname === '/' ? '' : page.pathname}` : 'the site’s page'
}

/**
 * The newer build by its name, set off by commas after "a newer version",
 * where the shell has said which it is. `goesOn`: the sentence carries on
 * after the name, so a comma closes it too.
 */
function newerName(status: AppUpdateStatus, goesOn = false): string {
  return status.update ? `, ${appCopyName(status.update)}${goesOn ? ',' : ''}` : ''
}

/** What the info view says of the line that names this copy. */
export function appCopyInfo(current: AppUpdateStatus['current']): string {
  const built = dayOf(current.builtAt)
  return `The copy of the app that is running: its version${current.commit ? ' and, in brackets, the commit it was built from' : ''}.${built ? ` It was built on ${built}.` : ''}`
}

/** What the info view says of the rows together, on their heading. */
export function appUpdateGroupInfo(status: AppUpdateStatus | null): string {
  const what = 'Which copy of the app this is, and whether the site has a newer one.'
  if (!status) return what
  return status.canInstall
    ? `${what} A newer version is downloaded in the background and goes in when you quit. The app never restarts by itself.`
    : `${what} This copy cannot put a newer version in by itself: it is downloaded from the site’s page and installed by hand.`
}

/**
 * Where the update stands, in a line under the copy's name; null while there
 * is nothing to say, which is before the app has looked.
 */
export function appUpdateLine(status: AppUpdateStatus | null): string | null {
  if (!status) return 'Asking the app…'
  switch (status.state) {
    case 'idle':
      return null
    case 'checking':
      return 'Looking for a newer version.'
    case 'current':
      return 'This is the newest version.'
    case 'available':
      return `A newer version is on ${updateSite(status.update)}.${status.update?.needed ? ' This copy is too old to work with stations on the site.' : ''}`
    case 'downloading':
      return 'A newer version is being downloaded.'
    case 'ready':
      return 'A newer version is ready. It goes in when you quit.'
  }
}

/** The same at more length, for the info view. */
export function appUpdateInfo(status: AppUpdateStatus | null): string {
  if (!status) return 'The app is being asked how its update stands.'
  switch (status.state) {
    case 'idle':
      return `The app has not asked the site for a newer version yet.${status.automatic ? ' It asks by itself a little after it starts.' : ' Check for updates asks now.'}`
    case 'checking':
      return 'The app is asking the site whether it has a newer version than this copy. It takes a moment, and what is playing carries on.'
    case 'current':
      return `The site has no newer version than this copy.${status.automatic ? ' The app asks again every few hours.' : ' The app asks again when you press Check for updates.'}`
    case 'available':
      return `The site has a newer version${newerName(status)}.${
        status.canInstall
          ? ' It could not be put in from here, so Get it opens the page it is downloaded from, in your browser.'
          : ' This copy cannot put a newer one in by itself, so Get it opens the page it is downloaded from, in your browser.'
      }${status.update?.needed ? ' Until then this copy plays on its own: stations work together only on versions that speak alike.' : ''}`
    case 'downloading':
      return `The newer version${newerName(status, true)} is being downloaded in the background. What is playing carries on. It goes in when you quit the app, or with Restart now once it is here.`
    case 'ready':
      return `The newer version${newerName(status, true)} is downloaded. It goes in the next time you quit the app, and Restart now does that at once. The app never restarts by itself.`
  }
}

/** What the info view says of the line that gives the reason a look, a download or a restart did not go through. */
export function appUpdateErrorInfo(status: AppUpdateStatus | null): string {
  // With a newer version downloaded, the only press there was is Restart now: that is what did not happen.
  if (status?.state === 'ready') {
    return 'Why the app did not restart when Restart now was pressed. The newer version is still downloaded: it goes in the next time you quit the app, and Restart now can be pressed again.'
  }
  return `Why the last look for a newer version, or its download, did not go through. This copy runs on as it is.${
    status?.state === 'available' ? ' Get it opens the page the newer version is downloaded from.' : ' Check for updates asks again.'
  }`
}

/** What the one press does: look now, open the newer build's page, or quit and put it in. */
export type AppUpdateDeed = 'check' | 'page' | 'restart'

/** The site is being asked, or a newer build is on its way: there is nothing to look for until that is over. */
export function appUpdateUnderWay(status: AppUpdateStatus | null): boolean {
  return status?.state === 'checking' || status?.state === 'downloading'
}

/** The press that fits how the update stands. */
export function appUpdateDeed(status: AppUpdateStatus | null): AppUpdateDeed {
  if (status?.state === 'available') return 'page'
  if (status?.state === 'ready') return 'restart'
  return 'check'
}

/** What is printed on the press. */
export const APP_UPDATE_DEED_LABEL: Record<AppUpdateDeed, string> = {
  check: 'Check for updates',
  page: 'Get it',
  restart: 'Restart now',
}

/** What the press says while the pointer rests on it. */
export const APP_UPDATE_DEED_TITLE: Record<AppUpdateDeed, string> = {
  check: 'Ask the site now whether it has a newer version',
  page: 'Open the page the newer version is downloaded from, in the browser',
  restart: 'Quit the app, put the newer version in and start it again',
}

/** What the info view says of the press, as the update stands. */
export function appUpdateDeedInfo(status: AppUpdateStatus | null): string {
  if (status?.state === 'checking') return 'The site is being asked now. There is nothing to press until it has answered.'
  if (status?.state === 'downloading') return 'The newer version is being downloaded. Once it is here, this row is Restart now.'
  if (status?.state === 'available') {
    return `Opens ${updatePlace(status.update)} in your browser: the page the newer version is downloaded from. Downloading and installing it are done there, by hand. What is playing here carries on.`
  }
  if (status?.state === 'ready') {
    return 'Quits the app, puts the newer version in and starts it again. What is playing stops, so save the session first. Left alone, the newer version goes in the next time you quit.'
  }
  return `Asks the site now whether it has a newer version than this copy. What is playing carries on.${
    !status ? '' : status.canInstall ? ' A newer one is downloaded in the background and goes in when you quit.' : ' A newer one is downloaded from the site’s page.'
  }`
}

/** What the switch is called. */
export const APP_UPDATE_AUTOMATIC = 'Look for updates by itself'

/** What the info view says of the switch, on and off. */
export function appUpdateAutomaticInfo(automatic: boolean): string {
  return automatic
    ? 'The app asks the site for a newer version by itself: a little after it starts, then every few hours. It never restarts by itself. A press switches this off, and the app then asks only when you press Check for updates.'
    : 'The app asks the site for a newer version only when you press Check for updates. A press switches this on: the app then asks by itself, a little after it starts and every few hours. It never restarts by itself.'
}

// The note that says a newer build once ------------------------------------------------

/** Where the newer build that was last said is kept: it is said once, and not again at every start. */
export const APP_UPDATE_SAID_KEY = 'ambient-live.app-update-said'

/**
 * What a newer build is remembered by, while the update stands where a
 * person is to learn of it: a newer build to get, or one that is ready. Null
 * in every other state. The time it was published is part of it, since two
 * builds made by hand on one day can share a version.
 */
export function appUpdateNews(status: AppUpdateStatus | null): string | null {
  if (!status?.update || (status.state !== 'available' && status.state !== 'ready')) return null
  const { version, commit, publishedAt } = status.update
  return [version, commit ?? '', publishedAt ?? ''].join(' ')
}

/** The newer build that was said last, on this computer; null when none was. */
export function readSaidAppUpdate(storage: StorageLike | null): string | null {
  try {
    return storage?.getItem(APP_UPDATE_SAID_KEY) ?? null
  } catch {
    return null
  }
}

export function storeSaidAppUpdate(storage: StorageLike | null, news: string): void {
  try {
    storage?.setItem(APP_UPDATE_SAID_KEY, news)
  } catch {
    // Storage full or blocked: the build is said again at the next start.
  }
}

/** What the info view says of the note, as the update stands. */
export function appUpdateNoteInfo(status: AppUpdateStatus): string {
  const once = 'It is said once for each newer version.'
  return status.state === 'ready'
    ? `The newer version${newerName(status, true)} is downloaded and goes in when you quit the app. A press opens the settings on General, where Restart now does that at once. ${once}`
    : `The site has a newer version of the app${newerName(status)}. A press opens the settings on General, where Get it opens the page it is downloaded from. ${once}`
}

/**
 * What the note reads in the top bar, where there is room for a word or two:
 * the sentence the settings say is its title, and the info view has the rest.
 */
export function appUpdateNoteWords(status: AppUpdateStatus): string {
  return status.state === 'ready' ? 'Update ready' : 'Update'
}

/** What the info view says of the note's two presses. */
export const APP_UPDATE_NOTE_SHOW_INFO =
  'Opens the settings on General, where the update’s rows are: which copy this is, what the site has, and the press that gets the newer version. This note goes.'
export const APP_UPDATE_NOTE_DISMISS_INFO =
  'Puts this note away. The newer version is not said here again. Settings, General goes on saying how the update stands.'

/**
 * What the General section of the settings holds in an app with an updater,
 * for the info view: the way to the Mac app is not there, and these rows are.
 */
export const GENERAL_SECTION_INFO_WITH_UPDATES =
  'The list of keyboard shortcuts, clearing the field, and which copy of the app this is, with looking for a newer one.'
