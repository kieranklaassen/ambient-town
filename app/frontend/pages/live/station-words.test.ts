import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { beforeAll, describe, expect, it } from 'vitest'

import { TOOL_ROUTES, type RefusalReason } from '@/agent/station-routes'
import type { LineStatus } from '@/station/cable'
import type { FollowerState } from '@/station/follower'
import { describeStation } from '@/station/names'
import type { RosterSnapshot, RosterStation, StationRole } from '@/station/roster'
import type { RemoteRefusal } from './remote-sounds'
import {
  CONTROL_MODE,
  PASSING_NOTE,
  PLAY_HERE,
  PLAYING_LINE_DOWN_NOTE,
  NO_MAIN_NOTE,
  SIGNED_OUT_NOTE,
  STATION_COMMANDS,
  STATION_LIST,
  STATION_SWITCH,
  controlModeInfo,
  controlRefusedLine,
  editRefusedLine,
  emptyRemoteLibrary,
  emptyRemoteTab,
  followerNote,
  keyRefusedLine,
  lineDownPressLine,
  lineState,
  mainAudioNote,
  mainGoneNote,
  movedLine,
  offerNote,
  olderBuildNote,
  playHereInfo,
  pressRefusedLine,
  remoteDot,
  remoteLineDownNote,
  remoteSessionCell,
  roleNote,
  soundRefusedLine,
  stationCell,
  stationRow,
  switchedOffInfo,
  switchedOffLine,
  switchedOffNote,
  takeBackRefusedLine,
  type OlderBuild,
  type StationNote,
  type SwitchedOff,
} from './station-words'
import type { AudioStatus } from './use-audio-start'

const HERE = dirname(fileURLToPath(import.meta.url))

/**
 * The words a type is a choice among, read off the file that declares it:
 * `export type Name = 'a' | 'b'`. The tests are not type-checked, so this is
 * what makes a word added to one of these types fail here, by name, until it
 * has its line.
 */
function wordsOf(file: string, type: string): string[] {
  const source = readFileSync(join(HERE, file), 'utf8')
  const head = `export type ${type} =`
  const start = source.indexOf(head)
  if (start < 0) throw new Error(`${type} is no longer declared in ${file}: say in station-words.test.ts where it is now`)
  const declared = source.slice(start + head.length).split(/\n\s*\n/)[0]
  if (declared.replace(/'[^']*'/g, '').replace(/[|\s]/g, '') !== '') {
    throw new Error(`${type} in ${file} is no longer a plain choice among words: read its words another way in station-words.test.ts`)
  }
  return [...declared.matchAll(/'([^']*)'/g)].map((found) => found[1])
}

const ROLES = wordsOf('../../station/roster.ts', 'StationRole') as StationRole[]
const FOLLOWER_STATES = wordsOf('../../station/follower.ts', 'FollowerState') as FollowerState[]
const AUDIO_STATUSES = wordsOf('./use-audio-start.ts', 'AudioStatus') as AudioStatus[]
const REASONS = wordsOf('../../agent/station-routes.ts', 'RefusalReason') as RefusalReason[]
const LINE_STATUSES = wordsOf('../../station/cable.ts', 'LineStatus') as LineStatus[]
const SOUND_REFUSALS = wordsOf('./remote-sounds.ts', 'RemoteRefusal') as RemoteRefusal[]

/** The tabs of the sound browser that list this station's own sounds while it plays, and only the piece's on a remote. */
const OWN_TABS = ['made', 'local', 'takes'] as const

/** What is switched off on a remote and is no reason of the routes table: nothing refuses it, it is only not there. */
const OFF_BESIDES: SwitchedOff[] = ['meters', 'new', 'sketch', 'vary']

// Station names as `names.ts` makes them.
const MAIN = 'Mac app'
const OTHER = 'Chrome on Mac'

/**
 * What the words say for one member of a type, or nothing where they have no
 * line for it: a table with no row for the member throws, or gives nothing.
 */
function lineFor<Line>(say: () => Line): Line | null {
  try {
    return say() ?? null
  } catch {
    return null
  }
}

/** A sentence, a line or a text: something there. */
function said(text: unknown): text is string {
  return typeof text === 'string' && text.trim().length > 0
}

function station(overrides: Partial<RosterStation> = {}): RosterStation {
  return {
    id: 'main',
    self: false,
    name: MAIN,
    kind: 'app',
    build: 'engine-1f3',
    compat: 1,
    plays: true,
    claimedAt: 1,
    here: true,
    remote: false,
    engineReady: true,
    packs: [],
    library: false,
    pairs: true,
    older: null,
    ...overrides,
  }
}

/** The two stations of an older-build line: this one, a page or the app, and the other. */
function between(older: OlderBuild['older'], selfKind: string, otherKind: string, other = MAIN): OlderBuild {
  return { older, self: { kind: selfKind, build: 'engine-1f3' }, other: { name: other, kind: otherKind, build: 'engine-9c0' } }
}

describe('the offer', () => {
  it('names the station that plays and asks which of the two', () => {
    expect(offerNote(MAIN).text).toBe('Mac app is playing. Control it from here, or play here too?')
  })

  it('still asks while the station that plays has no name', () => {
    expect(offerNote(null).text).toBe('Another station is playing. Control it from here, or play here too?')
    expect(offerNote('').text).toBe(offerNote(null).text)
  })

  it('has two answers, in exactly these words', () => {
    expect(CONTROL_MODE).toBe('Control mode')
    expect(PLAY_HERE).toBe('Play here')
  })

  it('says in the info view what each answer does, by the main station\'s name', () => {
    expect(offerNote(MAIN).info).toContain(MAIN)
    expect(controlModeInfo(MAIN)).toContain(MAIN)
    expect(controlModeInfo(MAIN)).toContain('silent')
    expect(playHereInfo('offered', MAIN)).toContain(MAIN)
  })

  it('says why Control mode would do nothing, where it would', () => {
    expect(controlModeInfo(null, 'no-main')).toContain('No other station plays')
    expect(controlModeInfo(MAIN, 'older-build')).toContain(MAIN)
    expect(controlModeInfo(MAIN, 'older-build')).not.toBe(controlModeInfo(MAIN))
  })

  it('gives Find its two commands, each found by its answer', () => {
    expect(STATION_COMMANDS.control.title.startsWith(CONTROL_MODE)).toBe(true)
    expect(STATION_COMMANDS.play.title.startsWith(PLAY_HERE)).toBe(true)
    expect(said(STATION_COMMANDS.group)).toBe(true)
  })
})

describe('the station cell', () => {
  /** Whether a role has a note of its own for as long as it holds, is asked the offer, or needs neither. */
  const NEEDS: Record<string, 'note' | 'offer' | 'nothing'> = {
    looking: 'nothing',
    main: 'nothing',
    alone: 'nothing',
    offered: 'offer',
    remote: 'nothing',
    waiting: 'note',
    'alone-unclaimed': 'note',
    'signed-out': 'note',
  }

  it('has a label and an info text for every role a station can be in', () => {
    expect(ROLES).toContain('remote')
    for (const role of ROLES) {
      const cell = lineFor(() => stationCell(role, MAIN))
      expect(said(cell?.label), `Add a label for the role "${role}" to stationCell in station-words.ts`).toBe(true)
      expect(said(cell?.info), `Add an info text for the role "${role}" to stationCell in station-words.ts`).toBe(true)
      const play = lineFor(() => playHereInfo(role, MAIN))
      expect(said(play), `Say what Play here does in the role "${role}", in playHereInfo in station-words.ts`).toBe(true)
    }
  })

  it('says in a note what every role that needs one is in', () => {
    for (const role of ROLES) {
      const needs = NEEDS[role]
      expect(needs, `Say here whether the role "${role}" needs a note, and add its line to roleNote in station-words.ts`).toBeDefined()
      const note = roleNote(role, MAIN)
      if (needs === 'note') expect(said(note?.text), `Add a note for the role "${role}" to roleNote in station-words.ts`).toBe(true)
      else expect(note, role).toBeNull()
    }
    expect(roleNote('waiting', MAIN)).toEqual(mainGoneNote(MAIN))
    expect(roleNote('alone-unclaimed', MAIN)).toEqual(NO_MAIN_NOTE)
    expect(roleNote('signed-out', MAIN)).toEqual(SIGNED_OUT_NOTE)
  })

  it('says which this station is in a few words', () => {
    expect(stationCell('main', null).label).toBe('Main station')
    expect(stationCell('remote', MAIN).label).toBe(CONTROL_MODE)
    expect(stationCell('alone', MAIN).label).toBe('Plays here')
    expect(stationCell('waiting', MAIN).label).toBe('Waiting')
    expect(stationCell('remote', MAIN).info).toContain(MAIN)
    // A station that plays with no line yet knows of no other: it says nothing of a main station.
    expect(stationCell('alone', null).info).not.toContain('main station')
    expect(playHereInfo('alone', null)).not.toContain('main station')
    expect(said(STATION_LIST)).toBe(true)
    expect(said(STATION_SWITCH.label)).toBe(true)
    expect(said(STATION_SWITCH.info)).toBe(true)
  })

  describe('its list', () => {
    const main = station()
    const self = station({ id: 'me', self: true, name: 'iPhone', kind: 'phone', plays: false, claimedAt: null })
    const onRemote: Pick<RosterSnapshot, 'role' | 'self' | 'main'> = { role: 'remote', self, main }

    it('says of each station what it does, and which one this is', () => {
      expect(stationRow(main, onRemote)).toMatchObject({ name: MAIN, says: 'main station', build: null, older: null })
      expect(stationRow(self, onRemote)).toMatchObject({ name: 'iPhone', says: 'control mode, this one' })
      const tablet = station({ id: 'pad', name: 'iPad', kind: 'tablet', plays: false, claimedAt: null })
      expect(stationRow(tablet, onRemote).says).toBe('control mode')
      const second = station({ id: 'second', name: OTHER, kind: 'computer', claimedAt: 2 })
      expect(stationRow(second, onRemote).says).toBe('plays')
    })

    it('says so on the main station itself, and of one that plays beside it', () => {
      const me = station({ id: 'me', self: true })
      expect(stationRow(me, { role: 'main', self: me, main: me }).says).toBe('main station, this one')
      const beside = station({ id: 'me', self: true, claimedAt: 5 })
      expect(stationRow(beside, { role: 'alone', self: beside, main }).says).toBe('plays, this one')
      expect(stationRow(main, { role: 'alone', self: beside, main }).says).toBe('main station')
    })

    it('says that a station is gone while its place is kept', () => {
      const gone = station({ here: false })
      expect(stationRow(gone, { role: 'waiting', self, main: gone }).says).toBe('main station, gone')
    })

    it('shows another build, and with another compatibility number which of the two is older', () => {
      const newer = station({ build: 'engine-9c0' })
      expect(stationRow(newer, onRemote)).toMatchObject({ build: 'build engine-9c0', older: null })
      const apart = station({ build: 'engine-9c0', pairs: false, older: 'this' })
      const row = stationRow(apart, { role: 'alone-unclaimed', self, main: apart })
      expect(row.build).toBe('build engine-9c0')
      expect(row.older?.text).toBe(olderBuildNote({ older: 'this', self, other: apart }).text)
      // In a copy of the app that updates itself, the row says where.
      const app = { ...self, kind: 'app' }
      expect(stationRow(apart, { role: 'alone-unclaimed', self: app, main: apart }).older?.text).toContain('Update the app.')
      expect(stationRow(apart, { role: 'alone-unclaimed', self: app, main: apart }, true).older?.text).toContain('Update it in Settings, General.')
    })
  })

  it('says how the line stands, for every way it can', () => {
    expect(LINE_STATUSES).toContain('connecting')
    for (const line of LINE_STATUSES) {
      const state = lineFor(() => lineState(line))
      expect(said(state?.label), `Add a label for the line status "${line}" to lineState in station-words.ts`).toBe(true)
      expect(said(state?.info), `Add an info text for the line status "${line}" to lineState in station-words.ts`).toBe(true)
    }
    expect(new Set(LINE_STATUSES.map((line) => lineState(line).label)).size).toBe(LINE_STATUSES.length)
    // Open and not yet confirmed, the first time as well as after a drop.
    expect(lineState('connecting').label).toBe('Opening the line')
    expect(lineState('on').label).toBe('On the line')
  })
})

describe('a note that stays while its condition holds', () => {
  it('says the main station is gone, by its name, and what to do', () => {
    const note = mainGoneNote(MAIN)
    expect(note.text).toBe('Mac app, the main station, is gone. Wait, or press Play here.')
    expect(note.info).toContain(MAIN)
    expect(mainGoneNote(null).text).toBe('No main station is open. Wait for one, or press Play here.')
  })

  it('says the line is down, on a remote and on a station that plays', () => {
    expect(remoteLineDownNote(MAIN).text).toBe('Line down. Presses do not reach Mac app until it is back.')
    expect(PLAYING_LINE_DOWN_NOTE.text).toBe('Line down. Other stations cannot reach this one until it is back.')
    expect(remoteLineDownNote(MAIN).info).not.toBe(PLAYING_LINE_DOWN_NOTE.info)
  })

  it('says that no main station is open, on a browser remembered as a remote', () => {
    expect(NO_MAIN_NOTE.text).toBe('No main station is open. This one plays on its own until one is.')
    expect(NO_MAIN_NOTE.info).toContain('remembered as a remote')
    // Play here there does not always make it the main station: another build may play, which it cannot control.
    expect(NO_MAIN_NOTE.info).not.toContain('makes this the main station')
    expect(playHereInfo('alone-unclaimed', null)).not.toContain('main station')
  })

  it('says that a remote was signed out', () => {
    expect(SIGNED_OUT_NOTE.text).toContain('Signed out')
    expect(SIGNED_OUT_NOTE.text).toContain('Sign in')
  })

  describe('for what the follower says of itself', () => {
    /** Whether a state of the follower is said in a note. Following is how it should be, and says nothing. */
    const NEEDS: Record<string, boolean> = { waiting: true, following: false, differs: true, stopped: true }

    it('has a note for every state that needs one', () => {
      expect(FOLLOWER_STATES).toContain('stopped')
      for (const state of FOLLOWER_STATES) {
        const needs = NEEDS[state]
        expect(needs, `Say here whether the follower state "${state}" needs a note, and add its line to followerNote in station-words.ts`).toBeDefined()
        const note = lineFor(() => followerNote(state, MAIN))
        if (needs) expect(said(note?.text), `Add a note for the follower state "${state}" to followerNote in station-words.ts`).toBe(true)
        else expect(note, state).toBeNull()
      }
    })

    it('says the piece is being taken, and from which station', () => {
      expect(followerNote('waiting', MAIN)?.text).toBe('Taking the piece from Mac app. It shows in a moment.')
    })

    it('says the piece that is here stays on the field until the main station\'s arrives, and is put aside then', () => {
      const info = followerNote('waiting', MAIN)?.info ?? ''
      expect(info).toContain('stays on the field until')
      expect(info).toContain('comes back with Play here')
      // The note shows while this station's own piece is still the one on the field.
      expect(info).not.toContain('The piece that was on this station is put aside')
    })

    it('says to reload when the piece differs or following has stopped', () => {
      expect(followerNote('differs', MAIN)?.text).toBe('The piece here may differ from the one on Mac app. Reload this page.')
      expect(followerNote('stopped', MAIN)?.text).toBe('This station stopped following Mac app. Reload this page.')
    })

    it('says how the app is reloaded, where the station is the app', () => {
      for (const state of ['differs', 'stopped'] as const) {
        const text = followerNote(state, OTHER, 'app')?.text ?? ''
        expect(text, state).toContain('Reload in the View menu')
        expect(text, state).not.toContain('page')
      }
    })
  })

  describe('for two stations that do not pair', () => {
    it('says this page is the older one and is to be reloaded', () => {
      expect(olderBuildNote(between('this', 'phone', 'app')).text).toBe('This page is older than Mac app. Reload this page.')
    })

    it('says the other station is the older one, and to reload the page there', () => {
      expect(olderBuildNote(between('that', 'computer', 'phone', 'iPhone')).text).toBe(
        'iPhone is older than this station. Reload the page there.',
      )
    })

    it('says to update the app, which a reload does not make newer', () => {
      const mine = olderBuildNote(between('this', 'app', 'computer', OTHER))
      expect(mine.text).toBe('This app is older than Chrome on Mac. Update the app.')
      const theirs = olderBuildNote(between('that', 'computer', 'app'))
      expect(theirs.text).toBe('Mac app is older than this station. Update the app there.')
      for (const note of [mine, theirs]) {
        expect(note.text).not.toMatch(/reload/i)
        expect(note.info).not.toMatch(/reload/i)
      }
    })

    it('says where the app is updated, in a copy that updates itself', () => {
      const mine = olderBuildNote({ ...between('this', 'app', 'computer', OTHER), updater: true })
      expect(mine.text).toBe('This app is older than Chrome on Mac. Update it in Settings, General.')
      expect(mine.info).toContain('Updates, under General in the settings, looks for the newest one and gets it.')
      expect(mine.info).not.toMatch(/reload/i)
      // Only this station's own settings are in reach: another app is still to be updated there, and a page reloaded.
      expect(olderBuildNote({ ...between('that', 'app', 'app'), updater: true })).toEqual(olderBuildNote(between('that', 'app', 'app')))
      expect(olderBuildNote({ ...between('this', 'phone', 'app'), updater: true })).toEqual(olderBuildNote(between('this', 'phone', 'app')))
    })

    it('shows both builds in the info view', () => {
      const note = olderBuildNote(between('this', 'phone', 'app'))
      expect(note.info).toContain('engine-1f3')
      expect(note.info).toContain('engine-9c0')
    })
  })
})

describe('a line that passes', () => {
  it('says a press, a key or a taking back was refused, and by which station', () => {
    expect(pressRefusedLine(MAIN)).toBe('Mac app did not take that press. Press again.')
    expect(keyRefusedLine(MAIN)).toBe('Mac app did not take that key. Press it again.')
    expect(takeBackRefusedLine(MAIN)).toBe('Not taken back: Mac app has done something since. Press Undo.')
  })

  it('says a press made with the line down was not sent', () => {
    expect(lineDownPressLine(MAIN)).toBe('Not sent: the line to Mac app is down. Press again when it is back.')
  })

  it('says an edit the main station did not take is gone', () => {
    expect(editRefusedLine(MAIN)).toBe('Mac app did not take an edit made here, so it is gone. Make it again.')
    expect(editRefusedLine(MAIN, 3)).toBe('Mac app did not take 3 edits made here, so they are gone. Make them again.')
  })

  it('says a remote now follows another station, naming both where it can', () => {
    expect(movedLine(MAIN, OTHER)).toBe('Mac app no longer plays. This remote now follows Chrome on Mac.')
    expect(movedLine(null, OTHER)).toBe('The main station is gone. This remote now follows Chrome on Mac.')
  })

  it('says why Control mode was refused', () => {
    expect(controlRefusedLine('no-main')).toBe('No other station plays, so there is nothing to control. Open one first.')
    const older = between('this', 'phone', 'app')
    expect(controlRefusedLine('older-build', older)).toContain(olderBuildNote(older).text)
    // Which of the two it is, a page or the app, is not known here: it says both ways.
    expect(controlRefusedLine('older-build')).toBe('No control mode yet: the two are different builds. Reload or update the older one.')
  })

  it('has one entry in the info view for them all', () => {
    expect(said(PASSING_NOTE.heading)).toBe(true)
    expect(said(PASSING_NOTE.info)).toBe(true)
  })
})

describe('the sounds of a remote', () => {
  it('has a line for every reason a sound is not offered', () => {
    expect(SOUND_REFUSALS).toContain('made')
    for (const why of SOUND_REFUSALS) {
      const line = lineFor(() => soundRefusedLine(why, MAIN))
      expect(said(line), `Add a line for the reason "${why}" to soundRefusedLine in station-words.ts`).toBe(true)
    }
    expect(new Set(SOUND_REFUSALS.map((why) => soundRefusedLine(why, MAIN))).size).toBe(SOUND_REFUSALS.length)
  })

  it('says a made sound, a take and a local file are this station\'s own, which the main station does not have', () => {
    expect(soundRefusedLine('made', MAIN)).toBe("That made sound is this station's own: Mac app does not have it. Pick another.")
    expect(soundRefusedLine('take', MAIN)).toBe("That take is this station's own: Mac app does not have it. Pick another.")
    expect(soundRefusedLine('local', MAIN)).toBe("That file is this station's own: Mac app does not have it. Pick another.")
  })

  it('says what the main station cannot play, and what the piece and this station do not have', () => {
    expect(soundRefusedLine('pack', MAIN)).toBe('Mac app does not have that pack yet. Pick a sound from another.')
    expect(soundRefusedLine('library', MAIN)).toBe('Mac app cannot play Library sounds. Pick a factory sound.')
    expect(soundRefusedLine('variant', MAIN)).toBe('No stroke of the piece plays that variant. Pick the sound as it is listed.')
    expect(soundRefusedLine('pass', MAIN)).toBe("That is one pass of a stroke's way, not a sound. Pick the sound as it is listed.")
    expect(soundRefusedLine('unknown', MAIN)).toBe('This station does not know that sound. Pick one from the lists.')
  })

  it('says of an empty Made, Local or Takes tab that it lists the piece\'s, and where this station\'s own are', () => {
    expect(emptyRemoteTab('made', MAIN).text).toBe("No made sound is in this piece. This station's own are back with Play here.")
    expect(emptyRemoteTab('local', MAIN).text).toBe("No local file is in this piece. This station's own are back with Play here.")
    expect(emptyRemoteLibrary(MAIN).text).toBe(`No samples in the library yet. One is uploaded on ${MAIN}.`)
    expect(emptyRemoteLibrary(null).text).toBe('No samples in the library yet. One is uploaded on the main station.')
    expect(emptyRemoteTab('takes', MAIN).text).toBe("No take is in this piece. This station's own are back with Play here.")
    for (const tab of OWN_TABS) {
      const empty = emptyRemoteTab(tab, MAIN)
      expect(empty.info, tab).toContain(MAIN)
      expect(empty.info, tab).toContain(PLAY_HERE)
      expect(said(empty.heading), tab).toBe(true)
    }
    expect(new Set(OWN_TABS.map((tab) => emptyRemoteTab(tab, MAIN).info)).size).toBe(OWN_TABS.length)
  })
})

describe('the audio of the main station, as a remote shows it', () => {
  it('has a line for every audio status', () => {
    expect(AUDIO_STATUSES).toContain('held')
    for (const status of AUDIO_STATUSES) {
      const note = lineFor(() => mainAudioNote(status, MAIN))
      expect(said(note?.text), `Add a line for the audio status "${status}" to mainAudioNote in station-words.ts`).toBe(true)
      expect(said(note?.info), `Add an info text for the audio status "${status}" to mainAudioNote in station-words.ts`).toBe(true)
      expect(note?.text, status).toContain(MAIN)
    }
    expect(new Set(AUDIO_STATUSES.map((status) => mainAudioNote(status, MAIN).text)).size).toBe(AUDIO_STATUSES.length)
  })

  it('says the main station is waiting for a click, and where to click', () => {
    expect(mainAudioNote('held', MAIN).text).toBe('Mac app is waiting for a click. Click anywhere there to hear it.')
  })

  it('carries the reason audio did not start into the info view', () => {
    expect(mainAudioNote('failed', MAIN, 'No output was found').info).toContain('No output was found.')
    expect(mainAudioNote('failed', MAIN).text).toContain('Retry')
  })

  it('reads the status dot as silent here and heard on the main station', () => {
    expect(remoteDot(MAIN).label).toBe('Silent here, heard on Mac app')
    expect(remoteDot(null).label).toBe('Silent here, heard on the main station')
    expect(remoteDot(MAIN, 'held').info).toContain(mainAudioNote('held', MAIN).text)
    expect(remoteDot(MAIN).info).toContain(MAIN)
  })

  it('reads the status dot of a browser remembered as a remote as still looking, before it is in control mode', () => {
    const dot = remoteDot(null, null, true)
    expect(dot.label).toBe('Silent while it looks for a main station')
    expect(dot.info).toContain('remembered as a remote')
    expect(dot.info).not.toContain('is in control mode')
    expect(dot.heading).toBe(remoteDot(MAIN).heading)
  })
})

describe('what is switched off on a remote', () => {
  const EVERY: SwitchedOff[] = [...REASONS, ...OFF_BESIDES]

  it('has a line for every reason the routes table refuses for', () => {
    expect(REASONS).toContain('session')
    // The reasons the table gives a tool today, each of which the type names.
    const given = new Set(Object.values(TOOL_ROUTES).flatMap((row) => (row.route === 'refuse' ? [row.reason] : [])))
    expect([...given].filter((reason) => !REASONS.includes(reason))).toEqual([])
    for (const reason of REASONS) {
      const line = lineFor(() => switchedOffLine(reason, MAIN))
      expect(said(line), `Add a line for the reason "${reason}" to switchedOffLine in station-words.ts`).toBe(true)
      const info = lineFor(() => switchedOffInfo(reason, MAIN))
      expect(said(info), `Add an info text for the reason "${reason}" to switchedOffInfo in station-words.ts`).toBe(true)
    }
  })

  it('has a line for the meters, New, a worded Sketch and Vary', () => {
    for (const what of OFF_BESIDES) {
      expect(said(switchedOffLine(what, MAIN)), what).toBe(true)
      expect(said(switchedOffInfo(what, MAIN)), what).toBe(true)
    }
    expect(switchedOffLine('new', MAIN)).toBe('Sounds are made on Mac app. Press New there.')
    expect(switchedOffLine('sketch', MAIN)).toBe('Sketch without words here: words make a new sound, on Mac app only.')
    expect(switchedOffLine('vary', MAIN)).toBe('Vary is off on a remote: a stroke laid here takes the plain sound.')
  })

  it('says where the thing is worked, by the main station\'s name, and the way back', () => {
    expect(switchedOffLine('mixer', MAIN)).toBe('The mixer is worked on the main station, Mac app. Or press Play here.')
    expect(switchedOffLine('session', MAIN)).toBe('Sessions are opened and saved on the main station, Mac app. Or press Play here.')
    expect(switchedOffLine('keep', MAIN)).toBe('Keep is pressed on the main station, Mac app. Or press Play here.')
    for (const what of EVERY) {
      if (what !== 'vary') expect(switchedOffLine(what, MAIN), what).toContain(MAIN)
      expect(switchedOffInfo(what, MAIN), what).toContain(PLAY_HERE)
    }
  })

  it('says the main station without a name while there is none to name', () => {
    expect(switchedOffLine('mixer', null)).toBe('The mixer is worked on the main station. Or press Play here.')
    expect(switchedOffLine('new', null)).toBe('Sounds are made on the main station. Press New there.')
  })

  it('sets the main station\'s name off with commas where the sentence goes on after it', () => {
    for (const what of EVERY) {
      for (const text of [switchedOffLine(what, MAIN), switchedOffInfo(what, MAIN)]) expect(text, what).not.toMatch(/the main station, Mac app [a-z]/)
    }
  })

  it('has a line of its own for each', () => {
    expect(new Set(EVERY.map((what) => switchedOffLine(what, MAIN))).size).toBe(EVERY.length)
    expect(new Set(EVERY.map((what) => switchedOffInfo(what, MAIN))).size).toBe(EVERY.length)
  })

  it('hands a pane its line and its info text as one note', () => {
    for (const what of EVERY) {
      expect(switchedOffNote(what, MAIN), what).toEqual({
        text: switchedOffLine(what, MAIN),
        heading: 'Switched off',
        info: switchedOffInfo(what, MAIN),
      })
    }
  })

  it('shows the main station\'s session in the name cell, switched off with the sessions\' line', () => {
    const cell = remoteSessionCell(MAIN, { name: 'Rain', unsaved: true })
    expect(cell.label).toBe('Rain')
    expect(cell.info).toContain('“Rain”')
    expect(cell.info).toContain('not saved')
    expect(cell.info).toContain(switchedOffInfo('session', MAIN))
    expect(remoteSessionCell(MAIN, { name: null, unsaved: false }).label).toBe('Untitled')
    expect(said(remoteSessionCell(MAIN, null).label)).toBe(true)
  })
})

describe('every sentence', () => {
  interface Sentence {
    /** Where it is from, for a failure to name it. */
    from: string
    text: string
    /** What a bar shows in one row: held to a length. */
    bar?: boolean
    /** It is about sessions, which it may say. */
    sessions?: boolean
  }

  /** Every sentence there is, for the main station `main` and a second station `other`. */
  function everySentence(main: string | null, other: string): Sentence[] {
    const all: Sentence[] = []
    const add = (from: string, text: string | null | undefined, how: Omit<Sentence, 'from' | 'text'> = {}) => {
      if (text !== null && text !== undefined) all.push({ from, text, ...how })
    }
    const note = (from: string, given: StationNote | null) => {
      add(`${from} text`, given?.text, { bar: true })
      add(`${from} heading`, given?.heading)
      add(`${from} info`, given?.info)
    }
    note('offerNote', offerNote(main))
    for (const why of [null, 'no-main', 'older-build'] as const) add(`controlModeInfo ${why}`, controlModeInfo(main, why))
    for (const each of [STATION_COMMANDS.control, STATION_COMMANDS.play]) add('STATION_COMMANDS', each.title)
    for (const role of ROLES) {
      const cell = stationCell(role, main)
      add(`stationCell ${role} info`, cell.info)
      add(`stationCell ${role} heading`, cell.heading)
      add(`playHereInfo ${role}`, playHereInfo(role, main))
      note(`roleNote ${role}`, roleNote(role, main))
    }
    add('STATION_SWITCH', STATION_SWITCH.info)
    for (const line of LINE_STATUSES) add(`lineState ${line}`, lineState(line).info)
    note('mainGoneNote', mainGoneNote(main))
    note('remoteLineDownNote', remoteLineDownNote(main))
    note('PLAYING_LINE_DOWN_NOTE', PLAYING_LINE_DOWN_NOTE)
    for (const kind of ['phone', 'app']) {
      for (const state of FOLLOWER_STATES) note(`followerNote ${state} ${kind}`, followerNote(state, main, kind))
      for (const older of ['this', 'that'] as const) {
        for (const otherKind of ['computer', 'app']) note(`olderBuildNote ${older} ${kind} ${otherKind}`, olderBuildNote(between(older, kind, otherKind, other)))
      }
      note(`olderBuildNote this ${kind} updater`, olderBuildNote({ ...between('this', kind, 'computer', other), updater: true }))
    }
    add('pressRefusedLine', pressRefusedLine(main), { bar: true })
    add('keyRefusedLine', keyRefusedLine(main), { bar: true })
    add('takeBackRefusedLine', takeBackRefusedLine(main), { bar: true })
    add('lineDownPressLine', lineDownPressLine(main), { bar: true })
    add('editRefusedLine', editRefusedLine(main), { bar: true })
    add('editRefusedLine 3', editRefusedLine(main, 3), { bar: true })
    add('movedLine', movedLine(main, other), { bar: true })
    add('controlRefusedLine no-main', controlRefusedLine('no-main'), { bar: true })
    add('controlRefusedLine older-build', controlRefusedLine('older-build'), { bar: true })
    add('controlRefusedLine older-build between', controlRefusedLine('older-build', between('this', 'phone', 'app', other)), { bar: true })
    add('PASSING_NOTE', PASSING_NOTE.info)
    for (const why of SOUND_REFUSALS) add(`soundRefusedLine ${why}`, soundRefusedLine(why, main), { bar: true })
    for (const tab of OWN_TABS) note(`emptyRemoteTab ${tab}`, emptyRemoteTab(tab, main))
    for (const status of AUDIO_STATUSES) {
      note(`mainAudioNote ${status}`, mainAudioNote(status, main, 'No output was found'))
      add(`remoteDot ${status} info`, remoteDot(main, status).info)
    }
    add('remoteDot', remoteDot(main).info)
    add('remoteDot looking', remoteDot(main, null, true).info)
    for (const what of [...REASONS, ...OFF_BESIDES] as SwitchedOff[]) {
      add(`switchedOffLine ${what}`, switchedOffLine(what, main), { bar: true, sessions: what === 'session' })
      add(`switchedOffInfo ${what}`, switchedOffInfo(what, main), { sessions: what === 'session' })
      add(`switchedOffNote ${what} heading`, switchedOffNote(what, main).heading)
    }
    add('remoteSessionCell', remoteSessionCell(main, { name: 'Rain', unsaved: true }).info, { sessions: true })
    add('remoteSessionCell none', remoteSessionCell(main, null).info, { sessions: true })
    return all
  }

  // Station names that are no maker's and no product's, so that one found in a sentence was written into it.
  let PLAIN: Sentence[] = []
  let NAMED: Sentence[] = []
  let ALL: Sentence[] = []
  beforeAll(() => {
    PLAIN = everySentence('Upstairs', 'Kitchen')
    NAMED = everySentence(MAIN, OTHER)
    ALL = [...PLAIN, ...NAMED, ...everySentence(null, OTHER)]
  })

  function failing(sentences: Sentence[], fails: (sentence: Sentence) => boolean): string[] {
    return sentences.filter(fails).map(({ from, text }) => `${from}: ${text}`)
  }

  it('is there, and ends as a sentence does', () => {
    expect(PLAIN.length).toBeGreaterThan(120)
    expect(failing(ALL, ({ text }) => !said(text))).toEqual([])
    // A heading and a command's title are a few words; everything else is whole sentences.
    const sentences = ALL.filter(({ from }) => !from.endsWith('heading') && from !== 'STATION_COMMANDS')
    expect(failing(sentences, ({ text }) => !/[.?]$/.test(text))).toEqual([])
  })

  it('that is given the main station\'s name says it', () => {
    // The lines that are handed a name and are about the station of that name.
    const handed = [
      offerNote(MAIN).text,
      offerNote(MAIN).info,
      controlModeInfo(MAIN),
      controlModeInfo(MAIN, 'older-build'),
      ...(['offered', 'alone', 'remote', 'waiting'] as const).flatMap((role) => [stationCell(role, MAIN).info, playHereInfo(role, MAIN)]),
      mainGoneNote(MAIN).text,
      mainGoneNote(MAIN).info,
      remoteLineDownNote(MAIN).text,
      remoteLineDownNote(MAIN).info,
      ...(['waiting', 'differs', 'stopped'] as const).flatMap((state) => [followerNote(state, MAIN)?.text, followerNote(state, MAIN)?.info]),
      ...(['this', 'that'] as const).flatMap((older) => [olderBuildNote(between(older, 'phone', 'app')).text, olderBuildNote(between(older, 'phone', 'app')).info]),
      pressRefusedLine(MAIN),
      keyRefusedLine(MAIN),
      takeBackRefusedLine(MAIN),
      lineDownPressLine(MAIN),
      editRefusedLine(MAIN),
      movedLine(MAIN, OTHER),
      ...(['made', 'take', 'local', 'pack', 'library'] as const).map((why) => soundRefusedLine(why, MAIN)),
      ...OWN_TABS.map((tab) => emptyRemoteTab(tab, MAIN).info),
      controlRefusedLine('older-build', between('this', 'phone', 'app')),
      ...AUDIO_STATUSES.flatMap((status) => [mainAudioNote(status, MAIN).text, mainAudioNote(status, MAIN).info, remoteDot(MAIN, status).info]),
      remoteDot(MAIN).label,
      ...([...REASONS, ...OFF_BESIDES] as SwitchedOff[]).map((what) => switchedOffInfo(what, MAIN)),
      remoteSessionCell(MAIN, { name: 'Rain', unsaved: false }).info,
    ]
    expect(handed.filter((text) => !text?.includes(MAIN))).toEqual([])
    expect(movedLine(MAIN, OTHER)).toContain(OTHER)
    expect(movedLine(null, OTHER)).toContain(OTHER)
  })

  it('takes a name as the stations make theirs', () => {
    const surroundings = { touchPoints: 0, shell: true, userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)' }
    const { name } = describeStation(surroundings)
    expect(offerNote(name).text.startsWith(`${name} is playing.`)).toBe(true)
  })

  // Each of these already means something else in the app, so none is a name for a station or for what stations do.
  const OTHER_MEANINGS = /\b(controllers?|devices?|link(s|ed|ing)?|sync(s|ed|ing)?|bridges?|hosts?|hosted|peers?|mirror(s|ed|ing)?)\b/i

  it('uses no word that means something else in the app', () => {
    expect(failing(ALL, ({ text }) => OTHER_MEANINGS.test(text))).toEqual([])
    // A session is a saved piece, and only what is about saved pieces says the word.
    expect(failing(ALL, ({ text, sessions }) => !sessions && /\bsessions?\b/i.test(text))).toEqual([])
  })

  it('finds those words where they are', () => {
    expect(OTHER_MEANINGS.test('The mixer is worked on the main device.')).toBe(true)
    expect(OTHER_MEANINGS.test('The piece is kept in sync with the host.')).toBe(true)
    expect(OTHER_MEANINGS.test(switchedOffLine('mixer', MAIN))).toBe(false)
  })

  it('has no dash between two thoughts', () => {
    expect(failing(ALL, ({ text }) => /[–—]/.test(text))).toEqual([])
  })

  it('names no maker and no product but the stations it is handed', () => {
    const MAKERS = /\b(Mac|iPhone|iPad|Android|Windows|Linux|Chrome|Chromebook|Safari|Firefox|Opera|Ableton|SoundCloud|Electron|Rails|Ambient Town|Claude|Codex|Apple|Google)\b/
    expect(failing(PLAIN, ({ text }) => MAKERS.test(text))).toEqual([])
  })

  it('counts in seconds and never in bars', () => {
    expect(failing(ALL, ({ text }) => /\bbars?\b/i.test(text))).toEqual([])
  })

  it('is short where a bar shows it in one row', () => {
    const long = failing(NAMED, ({ text, bar }) => bar === true && text.length > 90)
    expect(long).toEqual([])
  })
})
