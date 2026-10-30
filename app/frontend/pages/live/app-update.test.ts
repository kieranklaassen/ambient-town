import { afterEach, describe, expect, it } from 'vitest'

import {
  APP_UPDATE_AUTOMATIC,
  APP_UPDATE_DEED_LABEL,
  APP_UPDATE_DEED_TITLE,
  APP_UPDATE_NOTE_DISMISS_INFO,
  APP_UPDATE_NOTE_SHOW_INFO,
  APP_UPDATE_SAID_KEY,
  GENERAL_SECTION_INFO_WITH_UPDATES,
  appCopyInfo,
  appCopyName,
  appUpdateAutomaticInfo,
  appUpdateDeed,
  appUpdateDeedInfo,
  appUpdateErrorInfo,
  appUpdateGroupInfo,
  appUpdateInfo,
  appUpdateLine,
  appUpdateNews,
  appUpdateNoteInfo,
  appUpdateUnderWay,
  findDesktopUpdate,
  readSaidAppUpdate,
  storeSaidAppUpdate,
  updateSite,
  type AppUpdateStatus,
} from './app-update'

/** A copy that has not looked yet, on a Mac that can put a newer build in. */
const IDLE: AppUpdateStatus = {
  current: { version: '0.1.0', commit: '975fef5', builtAt: '2026-10-12T12:00:00.000Z' },
  canInstall: true,
  automatic: true,
  state: 'idle',
  update: null,
  error: null,
  checkedAt: null,
}
const NEWER: NonNullable<AppUpdateStatus['update']> = {
  version: '0.1.0',
  commit: 'a1b2c3d',
  publishedAt: '2026-10-14T12:00:00.000Z',
  page: 'https://ambient.town/download',
  needed: false,
}
const at = (state: AppUpdateStatus['state'], extra: Partial<AppUpdateStatus> = {}): AppUpdateStatus => ({
  ...IDLE,
  state,
  update: state === 'available' || state === 'downloading' || state === 'ready' ? NEWER : null,
  checkedAt: state === 'idle' ? null : '2026-10-14T12:30:00.000Z',
  ...extra,
})
const STATES = ['idle', 'checking', 'current', 'available', 'downloading', 'ready'] as const

/** Every state the update can stand in, as a copy that can install and as one that cannot, with and without a reason. */
const EVERY: (AppUpdateStatus | null)[] = [
  null,
  ...STATES.flatMap((state) => [
    at(state),
    at(state, { canInstall: false }),
    at(state, { automatic: false }),
    at(state, { error: 'The site could not be reached.' }),
  ]),
  at('available', { update: { ...NEWER, needed: true } }),
  at('available', { canInstall: false, update: { ...NEWER, needed: true } }),
]

describe('what a copy of the app is called', () => {
  it('names the app, its version and the commit it was built from', () => {
    expect(appCopyName(IDLE.current)).toBe('Ambient Town 0.1.0 (975fef5)')
  })

  it('leaves the brackets out where the stamp names no commit', () => {
    expect(appCopyName({ version: '0.1.0', commit: null })).toBe('Ambient Town 0.1.0')
    expect(appCopyName({ version: '0.1.0', commit: '' })).toBe('Ambient Town 0.1.0')
  })

  it('says a commit by its first seven characters, however much of it is handed over', () => {
    expect(appCopyName({ version: '0.2.0', commit: '975fef54f0165015c1358705dab446e733e3f907' })).toBe('Ambient Town 0.2.0 (975fef5)')
  })

  it('says in the info view what the brackets hold and when the copy was built', () => {
    expect(appCopyInfo(IDLE.current)).toBe(
      'The copy of the app that is running: its version and, in brackets, the commit it was built from. It was built on 12 Oct 2026.',
    )
    expect(appCopyInfo({ version: '0.1.0', commit: null, builtAt: null })).toBe('The copy of the app that is running: its version.')
    // A stamp whose time is no time says no day.
    expect(appCopyInfo({ version: '0.1.0', commit: null, builtAt: 'soon' })).not.toContain('built on')
  })
})

describe('the line that says where the update stands', () => {
  it('says the app is being asked, before it has answered', () => {
    expect(appUpdateLine(null)).toBe('Asking the app…')
    expect(appUpdateInfo(null)).toContain('being asked')
  })

  it('says nothing more than the copy before the app has looked', () => {
    expect(appUpdateLine(at('idle'))).toBeNull()
  })

  it('says each state in a plain sentence', () => {
    expect(appUpdateLine(at('checking'))).toBe('Looking for a newer version.')
    expect(appUpdateLine(at('current'))).toBe('This is the newest version.')
    expect(appUpdateLine(at('available'))).toBe('A newer version is on ambient.town.')
    expect(appUpdateLine(at('downloading'))).toBe('A newer version is being downloaded.')
    expect(appUpdateLine(at('ready'))).toBe('A newer version is ready. It goes in when you quit.')
  })

  it('says of a copy the site has left behind that it no longer works with the stations there', () => {
    expect(appUpdateLine(at('available', { update: { ...NEWER, needed: true } }))).toBe(
      'A newer version is on ambient.town. This copy is too old to work with stations on the site.',
    )
    expect(appUpdateInfo(at('available', { update: { ...NEWER, needed: true } }))).toContain('this copy plays on its own')
    expect(appUpdateInfo(at('available'))).not.toContain('plays on its own')
  })

  it('names the site by the address of the page the newer build is on, and not by a name of its own', () => {
    const elsewhere = { ...NEWER, page: 'https://studio.example:3000/download' }
    expect(updateSite(elsewhere)).toBe('studio.example:3000')
    expect(appUpdateLine(at('available', { update: elsewhere }))).toBe('A newer version is on studio.example:3000.')
    expect(appUpdateDeedInfo(at('available', { update: elsewhere }))).toContain('Opens studio.example:3000/download in your browser')
    // An address that is none still makes a sentence.
    expect(appUpdateLine(at('available', { update: { ...NEWER, page: 'download' } }))).toBe('A newer version is on the site.')
    expect(appUpdateLine(at('available', { update: null }))).toBe('A newer version is on the site.')
  })

  it('names the newer build at more length, and says how it comes in', () => {
    expect(appUpdateInfo(at('available', { canInstall: false }))).toBe(
      'The site has a newer version, Ambient Town 0.1.0 (a1b2c3d). This copy cannot put a newer one in by itself, so Get it opens the page it is downloaded from, in your browser.',
    )
    expect(appUpdateInfo(at('available'))).toContain('It could not be put in from here')
    expect(appUpdateInfo(at('downloading'))).toContain('Ambient Town 0.1.0 (a1b2c3d), is being downloaded in the background')
    expect(appUpdateInfo(at('ready'))).toContain('The app never restarts by itself.')
    expect(appUpdateInfo(at('current'))).toContain('asks again every few hours')
    expect(appUpdateInfo(at('current', { automatic: false }))).toContain('when you press Check for updates')
  })

  it('says of a reason what it is the reason of, and what asks again', () => {
    expect(appUpdateErrorInfo(at('idle', { error: 'The site could not be reached.' }))).toContain('Check for updates asks again.')
    // With a newer build known, the press is Get it.
    expect(appUpdateErrorInfo(at('available', { error: 'The download broke off.' }))).toContain('Get it opens the page')
    expect(appUpdateErrorInfo(at('ready', { error: 'The app did not restart.' }))).toContain('Restart now can be pressed again')
  })

  it('says on the heading how a newer version comes in for this copy', () => {
    expect(appUpdateGroupInfo(null)).toBe('Which copy of the app this is, and whether the site has a newer one.')
    expect(appUpdateGroupInfo(at('idle'))).toContain('goes in when you quit')
    expect(appUpdateGroupInfo(at('idle', { canInstall: false }))).toContain('installed by hand')
  })
})

describe('the one press of the update', () => {
  it('looks now until there is a newer build, gets that from its page, and restarts with one that is ready', () => {
    expect(appUpdateDeed(null)).toBe('check')
    expect(STATES.map((state) => appUpdateDeed(at(state)))).toEqual(['check', 'check', 'check', 'page', 'check', 'restart'])
    expect(APP_UPDATE_DEED_LABEL).toEqual({ check: 'Check for updates', page: 'Get it', restart: 'Restart now' })
  })

  it('has nothing to look for while the site is being asked or a newer build is on its way', () => {
    expect(STATES.filter((state) => appUpdateUnderWay(at(state)))).toEqual(['checking', 'downloading'])
    expect(appUpdateUnderWay(null)).toBe(false)
    expect(appUpdateDeedInfo(at('checking'))).toContain('nothing to press')
    expect(appUpdateDeedInfo(at('downloading'))).toContain('this row is Restart now')
  })

  it('says of Restart now that what is playing stops and that the session is to be saved first', () => {
    const info = appUpdateDeedInfo(at('ready'))
    expect(info).toContain('What is playing stops, so save the session first.')
    expect(info).toContain('goes in the next time you quit')
  })

  it('says of Get it where it goes, and that what is playing carries on', () => {
    const info = appUpdateDeedInfo(at('available'))
    expect(info).toContain('Opens ambient.town/download in your browser')
    expect(info).toContain('What is playing here carries on.')
  })

  it('says of Check for updates how a newer version would come in for this copy', () => {
    expect(appUpdateDeedInfo(at('current'))).toContain('downloaded in the background and goes in when you quit')
    expect(appUpdateDeedInfo(at('current', { canInstall: false }))).toContain('downloaded from the site’s page')
    expect(appUpdateDeedInfo(null)).toBe('Asks the site now whether it has a newer version than this copy. What is playing carries on.')
  })

  it('says of the switch what each side does, and that the app never restarts by itself', () => {
    expect(APP_UPDATE_AUTOMATIC).toBe('Look for updates by itself')
    expect(appUpdateAutomaticInfo(true)).toContain('A press switches this off')
    expect(appUpdateAutomaticInfo(false)).toContain('A press switches this on')
    for (const on of [true, false]) expect(appUpdateAutomaticInfo(on)).toContain('It never restarts by itself.')
  })
})

describe('every sentence of the update', () => {
  const sentences = (status: AppUpdateStatus | null): string[] => [
    appUpdateInfo(status),
    appUpdateErrorInfo(status),
    appUpdateGroupInfo(status),
    appUpdateDeedInfo(status),
    ...(status ? [appCopyInfo(status.current)] : []),
    ...(status && appUpdateNews(status) !== null ? [appUpdateNoteInfo(status)] : []),
  ]
  const fixed = [
    appUpdateAutomaticInfo(true),
    appUpdateAutomaticInfo(false),
    APP_UPDATE_NOTE_SHOW_INFO,
    APP_UPDATE_NOTE_DISMISS_INFO,
    GENERAL_SECTION_INFO_WITH_UPDATES,
  ]

  it('fits the info view’s box, and ends as a sentence does', () => {
    for (const status of EVERY) {
      for (const text of sentences(status)) {
        expect(text.length, text).toBeLessThanOrEqual(300)
        expect(text, text).toMatch(/[.]$/)
      }
      const line = appUpdateLine(status)
      if (line !== null && status !== null) expect(line, line).toMatch(/[.]$/)
    }
    for (const text of fixed) {
      expect(text.length, text).toBeLessThanOrEqual(300)
      expect(text, text).toMatch(/[.]$/)
    }
  })

  it('is one to three sentences, with no dash and no exclamation in it', () => {
    for (const text of [...EVERY.flatMap(sentences), ...fixed]) {
      // A stop inside a version or an address ends no sentence: only one a space or the end follows.
      const stops = text.match(/[.?](\s|$)/g)?.length ?? 0
      expect(stops, text).toBeGreaterThanOrEqual(1)
      expect(stops, text).toBeLessThanOrEqual(3)
      expect(text, text).not.toMatch(/[—–!]/)
    }
  })

  it('has a title for each press, in a few words', () => {
    for (const title of Object.values(APP_UPDATE_DEED_TITLE)) expect(title.length).toBeLessThanOrEqual(70)
  })
})

describe('the newer build a person is told of once', () => {
  it('is one while there is a newer build to get or one that is ready, and at no other time', () => {
    expect(STATES.filter((state) => appUpdateNews(at(state)) !== null)).toEqual(['available', 'ready'])
    expect(appUpdateNews(null)).toBeNull()
    // Said to be there with no build named: there is nothing to remember it by.
    expect(appUpdateNews(at('available', { update: null }))).toBeNull()
  })

  it('is the same build whether it is to be got or is ready, and another once the site has a newer one', () => {
    expect(appUpdateNews(at('ready'))).toBe(appUpdateNews(at('available')))
    expect(appUpdateNews(at('available', { update: { ...NEWER, commit: 'e4f5a6b' } }))).not.toBe(appUpdateNews(at('available')))
    // Two builds made by hand on one day share a version, and a stamp may name no commit.
    expect(appUpdateNews(at('available', { update: { ...NEWER, commit: null, publishedAt: '2026-10-15T08:00:00.000Z' } }))).not.toBe(
      appUpdateNews(at('available', { update: { ...NEWER, commit: null } })),
    )
  })

  it('is remembered on this computer, and read back', () => {
    const kept = new Map<string, string>()
    const storage = { getItem: (key: string) => kept.get(key) ?? null, setItem: (key: string, value: string) => void kept.set(key, value), removeItem: (key: string) => void kept.delete(key) }
    expect(readSaidAppUpdate(storage)).toBeNull()
    storeSaidAppUpdate(storage, appUpdateNews(at('ready'))!)
    expect(kept.get(APP_UPDATE_SAID_KEY)).toBe('0.1.0 a1b2c3d 2026-10-14T12:00:00.000Z')
    expect(readSaidAppUpdate(storage)).toBe(appUpdateNews(at('available')))
  })

  it('lives through a browser that keeps nothing, or refuses', () => {
    expect(readSaidAppUpdate(null)).toBeNull()
    expect(() => storeSaidAppUpdate(null, 'x')).not.toThrow()
    const shut = {
      getItem: () => {
        throw new Error('blocked')
      },
      setItem: () => {
        throw new Error('full')
      },
      removeItem: () => {},
    }
    expect(readSaidAppUpdate(shut)).toBeNull()
    expect(() => storeSaidAppUpdate(shut, 'x')).not.toThrow()
  })

  it('says in the note’s info which build it is and where its press is', () => {
    expect(appUpdateNoteInfo(at('available'))).toContain('Get it opens the page it is downloaded from')
    expect(appUpdateNoteInfo(at('ready'))).toContain('Restart now does that at once')
    for (const state of ['available', 'ready'] as const) {
      expect(appUpdateNoteInfo(at(state))).toContain('Ambient Town 0.1.0 (a1b2c3d)')
      expect(appUpdateNoteInfo(at(state))).toContain('It is said once for each newer version.')
    }
  })
})

describe('finding the shell’s updater', () => {
  const scope = globalThis as { ambientLiveDesktop?: unknown }
  afterEach(() => {
    delete scope.ambientLiveDesktop
  })

  const whole = {
    status: async () => IDLE,
    check: async () => IDLE,
    restart: async () => IDLE,
    page: async () => IDLE,
    automatic: async () => IDLE,
    onChange: () => () => {},
  }

  it('finds none in a browser', () => {
    expect(findDesktopUpdate()).toBeNull()
  })

  it('finds none in a desktop app that has no updater: one with no stamp, or from before there was one', () => {
    scope.ambientLiveDesktop = { platform: 'darwin', watchedFolder: {} }
    expect(findDesktopUpdate()).toBeNull()
  })

  it('finds the one the preload script exposes', () => {
    scope.ambientLiveDesktop = { update: whole }
    expect(findDesktopUpdate()).toBe(whole)
  })

  it('takes no half of one', () => {
    for (const missing of Object.keys(whole)) {
      scope.ambientLiveDesktop = { update: { ...whole, [missing]: undefined } }
      expect(findDesktopUpdate(), missing).toBeNull()
    }
  })
})
