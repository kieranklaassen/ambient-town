// What a Mac allows the desktop app, as the page has it.
//
// A Mac keeps an app from the microphone, and from some folders, until its
// owner allows it, and remembers that by the app's signature: a copy signed
// otherwise than the one before is asked again. The app's shell says how
// each stands (`desktop/mac-privacy.mjs`), asks where a Mac lets an app ask,
// and opens System Settings where it does not. Here that becomes rows of
// Settings, General, under Permissions, and two presses under the voice
// memos folder when the Mac keeps the app out of it.
//
// The page learns only what the shell says. It asks the Mac nothing itself
// here: the live input asks for the microphone as it always did.

import { APP_NAME } from './app-update'

/** What can be allowed: the microphone, and the folders a Mac keeps apps out of, which is Full Disk Access. */
export type AppPermission = 'microphone' | 'files'

export const APP_PERMISSIONS: readonly AppPermission[] = ['microphone', 'files']

/** What the shell says of what the Mac allows the app. */
export interface AppPrivacyStatus {
  /**
   * `unasked`: the Mac has not asked the person yet, so it can still be
   * asked. `managed`: whoever manages the Mac keeps it off. `unknown` before
   * the app has looked.
   */
  microphone: 'allowed' | 'refused' | 'unasked' | 'managed' | 'unknown'
  /** Full Disk Access. `unknown` while the app has had no cause to look: neither the voice memos folder nor a folder added under Local is kept from it. */
  files: 'allowed' | 'refused' | 'unknown'
  /** Why the last thing asked here did not happen, in words for the person; null otherwise. */
  error: string | null
}

/** `ambientLiveDesktop.privacy`, as the preload script exposes it. */
export interface DesktopPrivacy {
  status: () => Promise<AppPrivacyStatus>
  /** Reads both again. */
  look: () => Promise<AppPrivacyStatus>
  /** The Mac asks for a microphone it has not asked for yet; System Settings opens where anything else is switched on. */
  ask: (permission: AppPermission) => Promise<AppPrivacyStatus>
  /** Quits the app and starts it again. */
  reopen: () => Promise<AppPrivacyStatus>
  /** Hears of every change; returns the function that stops listening. */
  onChange: (listener: (status: AppPrivacyStatus) => void) => () => void
}

/** The shell's word on what the Mac allows, in the Mac app; null in a browser and in the app anywhere else. */
export function findDesktopPrivacy(): DesktopPrivacy | null {
  const candidate = (globalThis as { ambientLiveDesktop?: { privacy?: Partial<DesktopPrivacy> } }).ambientLiveDesktop?.privacy
  return candidate &&
    typeof candidate.status === 'function' &&
    typeof candidate.look === 'function' &&
    typeof candidate.ask === 'function' &&
    typeof candidate.reopen === 'function' &&
    typeof candidate.onChange === 'function'
    ? (candidate as DesktopPrivacy)
    : null
}

/** The group's name in Settings, General. */
export const APP_PRIVACY_HEADING = 'Permissions'

/** What each is called, as System Settings calls it. */
export const APP_PERMISSION_NAME: Record<AppPermission, string> = {
  microphone: 'Microphone',
  files: 'Full Disk Access',
}

const STANDING: Record<AppPrivacyStatus['microphone'], string | null> = {
  allowed: 'allowed',
  refused: 'not allowed',
  unasked: 'the Mac has not asked yet',
  managed: 'kept off by whoever manages this Mac',
  unknown: null,
}

/**
 * How one of the two stands, as a row says it: "Microphone: not allowed.".
 * Null while there is nothing to say, which is before the app has looked,
 * and for Full Disk Access while the app has had no cause to look.
 */
export function appPermissionLine(permission: AppPermission, status: AppPrivacyStatus | null): string | null {
  const standing = status ? STANDING[status[permission]] : null
  return standing === null ? null : `${APP_PERMISSION_NAME[permission]}: ${standing}.`
}

/**
 * The press that fits one of the two: `ask` has the Mac ask the person, in
 * its own dialog; `settings` opens System Settings where it is switched on.
 * Null where it is allowed, where nothing is known, and where whoever
 * manages the Mac keeps it off: no switch of the person's changes that.
 */
export function appPermissionDeed(permission: AppPermission, status: AppPrivacyStatus | null): 'ask' | 'settings' | null {
  const standing = status?.[permission] ?? 'unknown'
  if (standing === 'allowed' || standing === 'unknown' || standing === 'managed') return null
  return standing === 'unasked' ? 'ask' : 'settings'
}

/** Whether one of the two is kept from the app, which its line says in red: refused, or kept off by whoever manages the Mac. */
export function appPermissionKept(permission: AppPermission, status: AppPrivacyStatus | null): boolean {
  const standing = status?.[permission] ?? 'unknown'
  return standing === 'refused' || standing === 'managed'
}

/** What the press reads. The dots say that System Settings opens, and the rest is done there. */
export function appPermissionDeedLabel(permission: AppPermission, deed: 'ask' | 'settings'): string {
  if (deed === 'ask') return 'Ask for the microphone'
  return permission === 'microphone' ? 'Allow the microphone…' : 'Allow Full Disk Access…'
}

/** The press that quits the app and starts it again. */
export const APP_PRIVACY_REOPEN = 'Reopen the app'

/** Whether reopening is offered: something is not allowed, and what is switched on for it may be the app's only from its next start. */
export function appPrivacyOffersReopen(status: AppPrivacyStatus | null): boolean {
  return status !== null && (status.microphone === 'refused' || status.files === 'refused')
}

/**
 * How the line of a watched folder begins when the Mac keeps the app out of
 * it, as the app's shell says it (`KEPT_OUT` in `desktop/watched-folder.mjs`,
 * which a test there holds to these words).
 */
export const KEPT_OUT_LINE = 'The Mac does not let the app read this folder.'

/**
 * Whether the Mac keeps the app out of the watched folder, by the folder's
 * own line: a folder that cannot be read for another reason (a drive
 * unplugged) is not one. Not once the Mac is known to let the app into the
 * folders it keeps apps out of: then what keeps it out is something else,
 * which Full Disk Access does not change.
 */
export function keptOutOfFolder(status: AppPrivacyStatus | null, folderError: string | null): boolean {
  return status !== null && status.files !== 'allowed' && folderError !== null && folderError.startsWith(KEPT_OUT_LINE)
}

// The info view ------------------------------------------------------------------

/** What the info view says of the group, on its heading. */
export const APP_PRIVACY_GROUP_INFO =
  'What this Mac lets the app use: the microphone, for the live input, and Full Disk Access, for a folder in a place the Mac keeps apps out of. The Mac remembers both for one copy of the app, so a copy it has not seen before has to be allowed again.'

const WHAT_FOR: Record<AppPermission, string> = {
  microphone: 'The live input, Record and Sing need the microphone.',
  files: 'A folder in a place the Mac keeps apps out of, such as the one voice memos are recorded into, needs Full Disk Access.',
}

/** What the info view says of the line for one of the two. */
export function appPermissionInfo(permission: AppPermission, status: AppPrivacyStatus | null): string {
  const what = WHAT_FOR[permission]
  const standing = status?.[permission] ?? 'unknown'
  if (standing === 'allowed') return `${what} This Mac allows it.`
  if (standing === 'unasked') return `${what} The Mac has not asked you yet: it asks the first time the input is opened, or now, with the press below.`
  if (standing === 'managed') return `${what} Whoever manages this Mac keeps it off, and only they can switch it on.`
  if (standing === 'refused') {
    return permission === 'microphone'
      ? `${what} It is switched off for this app in System Settings, under Privacy & Security, Microphone. The press below opens it there.`
      : `${what} It is not switched on for this app in System Settings, under Privacy & Security. The press below opens it there.`
  }
  return `${what} The app has not looked yet.`
}

/** What the info view says of the press for one of the two. */
export function appPermissionDeedInfo(permission: AppPermission, deed: 'ask' | 'settings'): string {
  if (deed === 'ask') return 'Has the Mac ask now, in its own dialog, whether this app may use the microphone. The Mac asks once: what you answer there stands until it is changed in System Settings.'
  return permission === 'microphone'
    ? `Opens System Settings at Privacy & Security, Microphone. Switch ${APP_NAME} on there. The line here follows when you come back to the app.`
    : `Opens System Settings at Privacy & Security, Full Disk Access. Switch ${APP_NAME} on there, or add it with the plus when it is not listed. Then reopen the app: the Mac lets it in from its next start.`
}

/** What the info view says of the press that reopens the app. */
export const APP_PRIVACY_REOPEN_INFO =
  'Quits the app and starts it again, which is when the Mac lets it have what was switched on in System Settings. It quits as on any quit: what is playing stops. While the app is sending something it stays open and says so.'

/** What the info view says of the line that says what went wrong. */
export const APP_PRIVACY_ERROR_INFO = 'Why the last press here did not do what it says. Nothing was changed.'

/** What is added to what the info view says General holds, in the Mac app. */
export const GENERAL_SECTION_INFO_PERMISSIONS = 'On a Mac, also what the Mac allows the app.'

/** What the info view says of the two presses under a watched folder the Mac keeps the app out of. */
export const KEPT_OUT_ALLOW_INFO = `The Mac keeps the app out of this folder. Opens System Settings at Privacy & Security, Full Disk Access: switch ${APP_NAME} on there, or add it with the plus. Then reopen the app.`
export const KEPT_OUT_REOPEN_INFO =
  'Quits the app and starts it again, which is when the Mac lets it into the folder. The folder is read again as the app opens. It quits as on any quit: what is playing stops.'
