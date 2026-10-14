import { afterEach, describe, expect, it } from 'vitest'

import {
  APP_PERMISSIONS,
  APP_PERMISSION_NAME,
  APP_PRIVACY_ERROR_INFO,
  APP_PRIVACY_GROUP_INFO,
  APP_PRIVACY_REOPEN_INFO,
  GENERAL_SECTION_INFO_PERMISSIONS,
  KEPT_OUT_ALLOW_INFO,
  KEPT_OUT_LINE,
  KEPT_OUT_REOPEN_INFO,
  appPermissionDeed,
  appPermissionDeedInfo,
  appPermissionDeedLabel,
  appPermissionInfo,
  appPermissionKept,
  appPermissionLine,
  appPrivacyOffersReopen,
  findDesktopPrivacy,
  keptOutOfFolder,
  type AppPrivacyStatus,
} from './app-privacy'

const stands = (microphone: AppPrivacyStatus['microphone'], files: AppPrivacyStatus['files'] = 'unknown'): AppPrivacyStatus => ({
  microphone,
  files,
  error: null,
})

const MICROPHONES: AppPrivacyStatus['microphone'][] = ['allowed', 'refused', 'unasked', 'managed', 'unknown']
const FILES: AppPrivacyStatus['files'][] = ['allowed', 'refused', 'unknown']
/** Every way the two can stand together, and before the app has answered. */
const EVERY: (AppPrivacyStatus | null)[] = [null, ...MICROPHONES.flatMap((microphone) => FILES.map((files) => stands(microphone, files)))]

describe('findDesktopPrivacy', () => {
  const page = globalThis as { ambientLiveDesktop?: unknown }
  afterEach(() => {
    delete page.ambientLiveDesktop
  })

  it('is null in a browser, and in an app that says nothing of what a Mac allows', () => {
    expect(findDesktopPrivacy()).toBeNull()
    page.ambientLiveDesktop = { platform: 'linux' }
    expect(findDesktopPrivacy()).toBeNull()
  })

  it('is null when a part of it is missing', () => {
    const whole = { status: () => {}, look: () => {}, ask: () => {}, reopen: () => {}, onChange: () => {} }
    for (const missing of Object.keys(whole)) {
      page.ambientLiveDesktop = { privacy: { ...whole, [missing]: undefined } }
      expect(findDesktopPrivacy(), missing).toBeNull()
    }
    page.ambientLiveDesktop = { privacy: whole }
    expect(findDesktopPrivacy()).toBe(whole)
  })
})

describe('how each stands, as its row says it', () => {
  it('names it as System Settings does, and says nothing while nothing is known', () => {
    expect(appPermissionLine('microphone', stands('allowed'))).toBe('Microphone: allowed.')
    expect(appPermissionLine('microphone', stands('refused'))).toBe('Microphone: not allowed.')
    expect(appPermissionLine('microphone', stands('unasked'))).toBe('Microphone: the Mac has not asked yet.')
    expect(appPermissionLine('microphone', stands('managed'))).toBe('Microphone: kept off by whoever manages this Mac.')
    expect(appPermissionLine('microphone', stands('unknown'))).toBeNull()
    expect(appPermissionLine('files', stands('allowed', 'allowed'))).toBe('Full Disk Access: allowed.')
    expect(appPermissionLine('files', stands('allowed', 'refused'))).toBe('Full Disk Access: not allowed.')
    // The app has had no cause to look: there is no row for it.
    expect(appPermissionLine('files', stands('allowed', 'unknown'))).toBeNull()
    for (const permission of APP_PERMISSIONS) expect(appPermissionLine(permission, null)).toBeNull()
    expect(APP_PERMISSION_NAME).toEqual({ microphone: 'Microphone', files: 'Full Disk Access' })
  })
})

describe('the press that fits', () => {
  it('has the Mac ask only while it has not, and opens System Settings for what is not allowed', () => {
    expect(appPermissionDeed('microphone', stands('unasked'))).toBe('ask')
    expect(appPermissionDeed('microphone', stands('refused'))).toBe('settings')
    expect(appPermissionDeed('files', stands('allowed', 'refused'))).toBe('settings')
  })

  it('is none where it is allowed, where nothing is known, and where whoever manages the Mac keeps it off', () => {
    expect(appPermissionDeed('microphone', stands('allowed'))).toBeNull()
    expect(appPermissionDeed('microphone', stands('unknown'))).toBeNull()
    // Only they can switch it on: a press that opened System Settings would promise a switch that is not the person's.
    expect(appPermissionDeed('microphone', stands('managed'))).toBeNull()
    expect(appPermissionDeed('files', stands('refused', 'allowed'))).toBeNull()
    expect(appPermissionDeed('files', stands('refused', 'unknown'))).toBeNull()
    for (const permission of APP_PERMISSIONS) expect(appPermissionDeed(permission, null)).toBeNull()
  })

  it('is kept from the app, as its line says in red, when it is refused or kept off by whoever manages the Mac', () => {
    expect(MICROPHONES.filter((microphone) => appPermissionKept('microphone', stands(microphone)))).toEqual(['refused', 'managed'])
    expect(FILES.filter((files) => appPermissionKept('files', stands('allowed', files)))).toEqual(['refused'])
    for (const permission of APP_PERMISSIONS) expect(appPermissionKept(permission, null)).toBe(false)
  })

  it('reads what it does, with dots where the rest is done in System Settings', () => {
    expect(appPermissionDeedLabel('microphone', 'ask')).toBe('Ask for the microphone')
    expect(appPermissionDeedLabel('microphone', 'settings')).toBe('Allow the microphone…')
    expect(appPermissionDeedLabel('files', 'settings')).toBe('Allow Full Disk Access…')
  })
})

describe('reopening', () => {
  it('is offered while something is not allowed, and not before the app has answered', () => {
    expect(appPrivacyOffersReopen(null)).toBe(false)
    expect(appPrivacyOffersReopen(stands('allowed', 'allowed'))).toBe(false)
    expect(appPrivacyOffersReopen(stands('unasked'))).toBe(false)
    expect(appPrivacyOffersReopen(stands('managed'))).toBe(false)
    expect(appPrivacyOffersReopen(stands('refused'))).toBe(true)
    expect(appPrivacyOffersReopen(stands('allowed', 'refused'))).toBe(true)
  })
})

describe('a watched folder the Mac keeps the app out of', () => {
  const keptOut = `${KEPT_OUT_LINE} Allow the app under System Settings, Privacy & Security, Full Disk Access, then open the app again.`

  it('is told by the folder’s own line, as the app’s shell begins it', () => {
    expect(KEPT_OUT_LINE).toBe('The Mac does not let the app read this folder.')
    expect(keptOutOfFolder(stands('allowed', 'refused'), keptOut)).toBe(true)
    // Before the app has looked into what the Mac allows, too: the folder's line is cause enough.
    expect(keptOutOfFolder(stands('allowed', 'unknown'), keptOut)).toBe(true)
  })

  it('is not a folder that reads, nor one that cannot be read for another reason, whatever the Mac allows', () => {
    for (const files of FILES) {
      expect(keptOutOfFolder(stands('allowed', files), null), files).toBe(false)
      // Kept out once, and the folder is on a drive that was unplugged since: the Mac's switch would not bring it back.
      expect(keptOutOfFolder(stands('allowed', files), 'The folder is not there now.'), files).toBe(false)
    }
  })

  it('is not one the Mac is known to let the app into, nor anything outside the Mac app', () => {
    // What keeps the app out then is something Full Disk Access does not change.
    expect(keptOutOfFolder(stands('allowed', 'allowed'), keptOut)).toBe(false)
    expect(keptOutOfFolder(null, keptOut)).toBe(false)
  })
})

describe('what the info view says', () => {
  const texts = [
    APP_PRIVACY_GROUP_INFO,
    APP_PRIVACY_REOPEN_INFO,
    APP_PRIVACY_ERROR_INFO,
    KEPT_OUT_ALLOW_INFO,
    KEPT_OUT_REOPEN_INFO,
    GENERAL_SECTION_INFO_PERMISSIONS,
    appPermissionDeedInfo('microphone', 'ask'),
    appPermissionDeedInfo('microphone', 'settings'),
    appPermissionDeedInfo('files', 'settings'),
    ...EVERY.flatMap((status) => APP_PERMISSIONS.map((permission) => appPermissionInfo(permission, status))),
  ]

  it('fits the info view’s box, and ends as a sentence does', () => {
    for (const text of texts) {
      expect(text.length, text).toBeLessThanOrEqual(300)
      expect(text, text).toMatch(/[.]$/)
    }
  })

  it('says what each is for, however it stands', () => {
    for (const status of EVERY) {
      expect(appPermissionInfo('microphone', status)).toMatch(/^The live input, Record and Sing need the microphone\./)
      expect(appPermissionInfo('files', status)).toMatch(/^A folder in a place the Mac keeps apps out of/)
    }
  })

  it('says where each is switched on once the Mac no longer asks', () => {
    expect(appPermissionInfo('microphone', stands('refused'))).toContain('Privacy & Security, Microphone')
    expect(appPermissionDeedInfo('microphone', 'settings')).toContain('Privacy & Security, Microphone')
    expect(appPermissionDeedInfo('files', 'settings')).toContain('Privacy & Security, Full Disk Access')
    expect(appPermissionDeedInfo('files', 'settings')).toContain('reopen the app')
    expect(KEPT_OUT_ALLOW_INFO).toContain('Privacy & Security, Full Disk Access')
  })
})
