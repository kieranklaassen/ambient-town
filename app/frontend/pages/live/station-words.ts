// Every sentence a person reads about stations and control mode: the offer,
// the station cell and its list, the notes that say what holds and what just
// happened, the sounds a remote does not offer, the audio of the main station
// as a remote shows it, and the line of each pane and control that is
// switched off on a remote.
//
// The words are kept apart from what draws them (`station-offer.tsx`,
// `station-cell.tsx`, the notes of `index.tsx`), so that they are read in one
// go and held to one voice by one test.
//
// - A station is one open, signed-in copy of the app. The main station is the
//   one that plays. A station in control mode is a remote: silent, with the
//   main station's piece on its screen. The two answers are "Control mode"
//   and "Play here", in exactly those words wherever they are said.
// - A line in a bar is one row, cut off at the bar's width: on a phone after
//   some sixty letters. So it says what is so first and what to do after, in
//   a few words each. What needs more room is the info view's text beside it
//   (`infoProps(heading, info)`).
// - The main station is said by its own name ("Mac app"), which is what tells
//   two computers apart, and as "the main station" while there is no name.
// - The routes table (`agent/station-routes.ts`) has a sentence for each of
//   its refusals, written for an agent. What a person reads of the same
//   refusal is here.
//
// Nothing here is React, and nothing is imported but types.

import type { RefusalReason } from '@/agent/station-routes'
import type { LineStatus } from '@/station/cable'
import type { FollowerState } from '@/station/follower'
import type { ChooseResult, RosterSnapshot, RosterStation, StationRole } from '@/station/roster'
import type { SessionPart } from '@/station/status'
import type { RemoteRefusal } from './remote-sounds'
import type { BrowserTab } from './sample-browser'
import type { AudioStatus } from './use-audio-start'

/** What the info view says of something: `infoProps(heading, info)`. */
export interface Described {
  heading: string
  info: string
}

/** A note in a bar: its one line, and what the info view says of it. */
export interface StationNote extends Described {
  text: string
}

/** The two answers to the offer, and the two sides of the switch in the station cell. */
export const CONTROL_MODE = 'Control mode'
export const PLAY_HERE = 'Play here'

/** A station's name as a sentence says it. One that is missing or empty is no name. */
function nameOf(name: string | null | undefined): string | null {
  return name?.trim() || null
}

/** The main station inside a sentence: by its name, or as what it is while there is no name. */
function mainIn(main: string | null): string {
  return nameOf(main) ?? 'the main station'
}

/** The same at the head of a sentence. */
function mainFirst(main: string | null): string {
  return nameOf(main) ?? 'The main station'
}

/** The main station with what it is said beside its name, where a line has the room. */
function mainInFull(main: string | null): string {
  const name = nameOf(main)
  return name ? `the main station, ${name}` : 'the main station'
}

/** Whether a station is the app in a window of its own, which is updated where a page is reloaded. */
function isApp(kind: string): boolean {
  return kind === 'app'
}

/** Where Play here is, for an info text that sends the person to it. */
const WAY_BACK = 'Play here, in the station list,'

// The offer -------------------------------------------------------------------------

/**
 * The offer: a station that opens and finds a main station is asked, once,
 * whether to control it or to play as well. `main` is the name of the station
 * that plays.
 */
export function offerNote(main: string | null): StationNote {
  const name = nameOf(main)
  return {
    text: `${name ?? 'Another station'} is playing. Control it from here, or play here too?`,
    heading: 'Another station is playing',
    info: `${name ?? 'Another station'} is open on this account and plays: it is the main station. Control mode makes this station a silent remote for it. Play here keeps the two apart, each with its own piece and its own sound. The answer is remembered for this browser, unless the main station is another tab of the same browser.`,
  }
}

/** Why Control mode would do nothing just now (`ChooseResult`). */
export type ControlRefusal = Extract<ChooseResult, { ok: false }>['why']

/**
 * What the info view says of Control mode, in the offer and in the switch.
 * `main` is the station it would control. `why` is given where a press would
 * be refused: no other station plays, or the one that does is of another
 * build.
 */
export function controlModeInfo(main: string | null, why: ControlRefusal | null = null): string {
  if (why === 'no-main') {
    return 'Control mode makes this station a silent remote for the station that plays. No other station plays now, so there is nothing to control. Open the app where it is to sound first.'
  }
  if (why === 'older-build') {
    return `Control mode makes this station a silent remote for ${mainIn(main)}. One of the two is an older build than the other, so they do not work together yet. The station list says which one to reload or update.`
  }
  return `Makes this station a remote for ${mainIn(main)}. It goes silent and shows the piece that plays there, and what is pressed here is heard there. The piece that is here now is put aside, and comes back with Play here.`
}

const PLAY_HERE_INFO: Readonly<Record<StationRole, (main: string | null) => string>> = {
  looking: () => 'This station plays here: its own piece, with its own sound.',
  main: () => 'This station plays here already. It is the main station: what is pressed on its remotes is heard here.',
  alone: (main) => {
    const name = nameOf(main)
    return `This station plays here already: its own piece, with its own sound${name ? `, apart from ${name}` : ''}.`
  },
  offered: (main) =>
    `Keeps this station as it is: its own piece, with its own sound, apart from ${mainIn(main)}. The answer is remembered for this browser, and Control mode stays in the station list.`,
  'alone-unclaimed': () =>
    'This station plays on as it does now, and no longer waits to become a remote. The choice is remembered for this browser.',
  remote: (main) =>
    `Leaves control mode. This station gets back the piece it had when it went in, with its unsaved mark, and its sound. ${mainFirst(main)} plays on with its own piece. The choice is remembered for this browser.`,
  waiting: (main) =>
    `Leaves control mode without waiting for ${mainIn(main)}. This station gets back the piece it had when it went in, and its sound. It holds for this page only: the browser stays remembered as a remote.`,
  'signed-out': () => 'This station plays here: it left control mode when it was signed out.',
}

/** What the info view says of Play here, in the offer and in the switch, by what this station is. */
export function playHereInfo(role: StationRole, main: string | null): string {
  return PLAY_HERE_INFO[role](main)
}

/** Find's two commands: the heading they are listed under, and for each its row and the words it is found by. */
export const STATION_COMMANDS = {
  group: 'Stations',
  control: { title: 'Control mode: this station is a remote', words: 'station silent main follow phone tablet' },
  play: { title: 'Play here: this station sounds', words: 'station remote leave own piece sound main' },
} as const

// The station cell -----------------------------------------------------------------

/** The name of the station list: the panel under the cell, and the mark on the field's corner in focus mode. */
export const STATION_LIST = 'Stations'

const CELL_LABELS: Readonly<Record<StationRole, string>> = {
  looking: STATION_LIST,
  main: 'Main station',
  alone: 'Plays here',
  offered: 'Plays here',
  'alone-unclaimed': 'Plays here',
  remote: CONTROL_MODE,
  waiting: 'Waiting',
  'signed-out': 'Signed out',
}

const CELL_INFO: Readonly<Record<StationRole, (main: string | null) => string>> = {
  looking: () => 'A station is one open, signed-in copy of the app. This one is looking for the others of the account.',
  main: () =>
    'This is the main station: it plays, and what is pressed on a station in control mode is heard here.',
  alone: (main) => {
    const name = nameOf(main)
    const beside = name ? ` ${name} plays too and was open first, so it is the main station: the one a station that opens now is asked to control.` : ''
    return `This station plays its own piece, with its own sound.${beside}`
  },
  offered: (main) => `This station plays its own piece. ${mainFirst(main)} plays too, and the note asks whether to control it from here.`,
  'alone-unclaimed': () =>
    'This station plays its own piece. This browser is remembered as a remote, and no main station is open to control.',
  remote: (main) =>
    `This station is in control mode: a remote for ${mainIn(main)}. It is silent, shows the piece that plays there, and what is pressed here is heard there.`,
  waiting: (main) =>
    `This station is in control mode, and ${mainIn(main)} is gone. It stays silent, keeps the piece on the screen, and is a remote again by itself when the main station is back.`,
  'signed-out': () => 'This station was signed out and has left control mode. It has its own piece back.',
}

/** The station cell: what it says of this station in a few words, and what the info view says of it. */
export function stationCell(role: StationRole, main: string | null): Described & { label: string } {
  return {
    label: CELL_LABELS[role],
    heading: STATION_LIST,
    info: `${CELL_INFO[role](main)} A press opens the list of the stations that are open, with the switch between Control mode and Play here.`,
  }
}

/** What a row of the list is made from: a station as the roster lists it. */
export type ListedStation = Pick<RosterStation, 'id' | 'self' | 'name' | 'kind' | 'build' | 'plays' | 'here' | 'pairs' | 'older'>

/** One row of the station list. */
export interface StationRowWords {
  name: string
  /** What the station does, and whether it is this one or gone: "main station", "control mode, this one", "plays, gone". */
  says: string
  /** Its build, where that is another than this station's: "build 1a2b3c4". */
  build: string | null
  /** Where the two do not pair: which of them is older, and what to do about it, with the info view's text for it. */
  older: StationNote | null
}

const SELF_DOES: Readonly<Record<StationRole, string>> = {
  looking: 'looking',
  main: 'main station',
  alone: 'plays',
  offered: 'plays',
  'alone-unclaimed': 'plays',
  remote: 'control mode',
  waiting: 'control mode',
  'signed-out': 'signed out',
}

/** What a station does, in the words of its row: this station by its role, another by whether it plays and is the main station. */
function doesOf(station: ListedStation, roster: Pick<RosterSnapshot, 'role' | 'main'>): string {
  if (station.self) return SELF_DOES[roster.role]
  if (!station.plays) return 'control mode'
  if (station.id === roster.main?.id) return 'main station'
  return 'plays'
}

/**
 * The words of one station's row. `roster` is the snapshot the row is drawn
 * from: this station's role and facts, and the main station as it has it.
 * `updater`: this station is a copy of the app that updates itself.
 */
export function stationRow(
  station: ListedStation,
  roster: Pick<RosterSnapshot, 'role' | 'self' | 'main'>,
  updater = false,
): StationRowWords {
  const does = doesOf(station, roster)
  const mark = station.self ? 'this one' : station.here ? null : 'gone'
  const other = !station.self
  return {
    name: nameOf(station.name) ?? 'A station',
    says: mark ? `${does}, ${mark}` : does,
    build: other && station.build && station.build !== roster.self.build ? `build ${station.build}` : null,
    older:
      other && !station.pairs && station.older
        ? olderBuildNote({ older: station.older, self: roster.self, other: station, updater })
        : null,
  }
}

/** The switch in the station list, between its two sides `CONTROL_MODE` and `PLAY_HERE`: what it is called, and what the info view says of it whole. */
export const STATION_SWITCH: Described & { label: string } = {
  label: 'This station',
  heading: 'This station',
  info: 'Whether this station plays, or is a silent remote for the main station. The choice is remembered for this browser, so a phone made a remote once is one the next time it opens.',
}

const LINE_STATES: Readonly<Record<LineStatus, { label: string; info: string }>> = {
  on: {
    label: 'On the line',
    info: 'This station is on the line to the other stations of the account: they know it is open, and it knows of them.',
  },
  connecting: {
    label: 'Opening the line',
    info: 'This station is opening its line to the other stations: for the first time, or again after it dropped. It tries by itself every few seconds until the line is there.',
  },
  off: {
    label: 'Line off',
    info: 'This station has not opened its line to the other stations of the account.',
  },
  none: {
    label: 'No stations on this server',
    info: 'The server this page came from keeps no line between stations, so each open copy of the app plays on its own.',
  },
  refused: {
    label: 'Signed out',
    info: 'The server turned this station away as not signed in, so it has no line to the other stations. Sign in again to open it.',
  },
}

/** How this station's own line stands, for the station list: said on every station, a remote or not. */
export function lineState(line: LineStatus): Described & { label: string } {
  return { ...LINE_STATES[line], heading: 'The line' }
}

// Notes that stay while their condition holds -----------------------------------------

/**
 * A remote whose main station is gone, and waits for it. `main` is the name
 * of the station it was with; null for a remote that waits for any.
 */
export function mainGoneNote(main: string | null): StationNote {
  const name = nameOf(main)
  return {
    text: name ? `${name}, the main station, is gone. Wait, or press Play here.` : 'No main station is open. Wait for one, or press Play here.',
    heading: 'The main station is gone',
    info: `This station is in control mode, and ${name ?? 'its main station'} is no longer on the line: closed, asleep or cut off. Nothing takes the sound over by itself, so this station stays silent and keeps the piece on the screen. It is a remote again by itself when ${name ?? 'a main station'} is back, and after 30 seconds it follows another station that plays, if there is one. ${WAY_BACK} plays on this station meanwhile.`,
  }
}

/** Why a line drops, said the same on every station. */
const LINE_DROPS =
  'This station has lost its line to the other stations. That happens when the network drops, and for a moment each time the server of the app is updated.'

/** A remote whose own line is down. */
export function remoteLineDownNote(main: string | null): StationNote {
  return {
    text: `Line down. Presses do not reach ${mainIn(main)} until it is back.`,
    heading: 'The line is down',
    info: `${LINE_DROPS} A press made now does not reach ${mainIn(main)}, and is not sent later. An edit to the piece and a letting go (a key released, an audition stopped) are kept, and go out when the line is back. It opens again by itself; if it stays down, look at the network here.`,
  }
}

/** A station that plays, the main station or one on its own, whose line is down. */
export const PLAYING_LINE_DOWN_NOTE: StationNote = {
  text: 'Line down. Other stations cannot reach this one until it is back.',
  heading: 'The line is down',
  info: `${LINE_DROPS} This station plays on as it is. Its remotes say that it is gone and keep its piece on the screen, and they are its remotes again by themselves when the line is back. It opens again by itself; if it stays down, look at the network here.`,
}

/** A browser remembered as a remote that found no main station, and plays on its own meanwhile. */
export const NO_MAIN_NOTE: StationNote = {
  text: 'No main station is open. This one plays on its own until one is.',
  heading: 'No main station',
  info: `This browser is remembered as a remote, and no other station of the account plays, so there is nothing to control. This station works on its own piece meanwhile, with its own sound. When a main station opens, this one goes into control mode by itself if nothing was done here since it opened, and asks first if something was: a press, or a change an agent made. ${WAY_BACK} keeps this station playing on its own, and it waits no more.`,
}

/** A remote the server has turned away: it left control mode with its line. */
export const SIGNED_OUT_NOTE: StationNote = {
  text: 'Signed out, so this station left control mode. Sign in to go back.',
  heading: 'Signed out',
  info: 'The account was signed out on this station: here, in another tab, or by a new password. Its line to the other stations is closed, so it left control mode and has its own piece back as it was. Sign in again, and it finds the main station as before.',
}

/**
 * The note of a role that has one for as long as the station is in it: a
 * remote that waits, a browser remembered as a remote with no main station,
 * a remote that was signed out. Null for every other role.
 */
export function roleNote(role: StationRole, main: string | null): StationNote | null {
  if (role === 'waiting') return mainGoneNote(main)
  if (role === 'alone-unclaimed') return NO_MAIN_NOTE
  if (role === 'signed-out') return SIGNED_OUT_NOTE
  return null
}

/** How this station takes the piece anew: a page is reloaded, and the app has Reload in a menu. */
function reloadHere(kind: string): string {
  return isApp(kind) ? 'Choose Reload in the View menu.' : 'Reload this page.'
}

const FOLLOWER_NOTES: Readonly<Record<FollowerState, ((main: string | null, kind: string) => StationNote) | null>> = {
  waiting: (main) => ({
    text: `Taking the piece from ${mainIn(main)}. It shows in a moment.`,
    heading: 'Taking the piece',
    info: `This station has asked ${mainIn(main)} for its piece and waits for it. The piece that is here stays on the field until that one arrives. It is put aside then, and comes back with Play here.`,
  }),
  following: null,
  differs: (main, kind) => ({
    text: `The piece here may differ from the one on ${mainIn(main)}. ${reloadHere(kind)}`,
    heading: 'The piece differs',
    info: `This station found its piece to differ from the one on ${mainIn(main)}, took that one again whole, and the two still differed. It goes on following, and what shows here may not be what sounds there. ${reloadHere(kind)} That takes the piece anew.`,
  }),
  stopped: (main, kind) => ({
    text: `This station stopped following ${mainIn(main)}. ${reloadHere(kind)}`,
    heading: 'Following has stopped',
    info: `A change came from ${mainIn(main)} that this build could not take, so this station follows no more: the field no longer changes with the piece. ${reloadHere(kind)} That takes the piece anew.`,
  }),
}

/**
 * What a remote says of how it follows the piece (`FollowerStatus.state`):
 * the piece being taken, a piece that still differs, following stopped. Null
 * while it follows as it should. `kind` is what this station runs on
 * (`RosterStation.kind`): the app is told how it is reloaded.
 */
export function followerNote(state: FollowerState, main: string | null, kind = ''): StationNote | null {
  return FOLLOWER_NOTES[state]?.(main, kind) ?? null
}

/** Two stations that do not pair: which of them is the older, this one or that, and what each runs on and as. */
export interface OlderBuild {
  older: NonNullable<RosterStation['older']>
  self: Pick<RosterStation, 'kind' | 'build'>
  other: Pick<RosterStation, 'name' | 'kind' | 'build'>
  /** This station is a copy of the app that updates itself: Updates, under General in the settings, is where its newer build is looked for and got. */
  updater?: boolean
}

/**
 * The line that names the older of two stations that do not pair, and says
 * what to do with it: a page is reloaded, and the app is updated, since a
 * reload of the app brings the same build back. An app that updates itself
 * is told where: the rows of its settings (`app-update.ts`).
 */
export function olderBuildNote({ older, self, other, updater = false }: OlderBuild): StationNote {
  const name = nameOf(other.name)
  const builds =
    self.build && other.build ? ` This station is build ${self.build}, and ${name ?? 'the other'} is build ${other.build}.` : ''
  const why = 'Two stations work together only when both say the same things on the line and read the piece the same way.'
  const until = 'Until then each plays on its own, and neither is offered the other to control.'
  if (older === 'this') {
    const app = isApp(self.kind)
    const how = !app ? 'Reload this page.' : updater ? 'Update it in Settings, General.' : 'Update the app.'
    const howAtLength = !app
      ? 'Reload this page to get the newer one.'
      : updater
        ? 'Updates, under General in the settings, looks for the newest one and gets it.'
        : 'Update the app on this station to the newest one.'
    return {
      text: `This ${app ? 'app' : 'page'} is older than ${name ?? 'the other station'}. ${how}`,
      heading: 'An older build',
      info: `${why} This station is the older of the two.${builds} ${howAtLength} ${until}`,
    }
  }
  const app = isApp(other.kind)
  return {
    text: `${name ?? 'The other station'} is older than this station. ${app ? 'Update the app there.' : 'Reload the page there.'}`,
    heading: 'An older build',
    info: `${why} ${name ?? 'The other station'} is the older of the two.${builds} ${app ? 'Update the app there to the newest one.' : 'Reload the page there to get the newer one.'} ${until}`,
  }
}

// Lines that pass --------------------------------------------------------------------

/** What the info view says of any line that passes: they share the one note. */
export const PASSING_NOTE: Described = {
  heading: 'Stations',
  info: 'What just happened between this station and the main station: a press that was not taken, a press made while the line was down, a sound this remote does not offer, a remote that follows another station. The line goes after a moment.',
}

/** The main station refused something pressed on this remote, or it reached there too late to be a press. */
export function pressRefusedLine(main: string | null): string {
  return `${mainFirst(main)} did not take that press. Press again.`
}

/** The same for a key. */
export function keyRefusedLine(main: string | null): string {
  return `${mainFirst(main)} did not take that key. Press it again.`
}

/** A stroke or a throw just made could not be taken back as one step: the main station's history has moved on. */
export function takeBackRefusedLine(main: string | null): string {
  return `Not taken back: ${mainIn(main)} has done something since. Press Undo.`
}

/** Something was pressed on a remote whose line is down. It is not sent later. */
export function lineDownPressLine(main: string | null): string {
  return `Not sent: the line to ${mainIn(main)} is down. Press again when it is back.`
}

/** Edits made on this remote that the main station did not take (`FollowerStatus.refused`): how many since the line was last said. */
export function editRefusedLine(main: string | null, count = 1): string {
  return count === 1
    ? `${mainFirst(main)} did not take an edit made here, so it is gone. Make it again.`
    : `${mainFirst(main)} did not take ${count} edits made here, so they are gone. Make them again.`
}

/**
 * This remote now follows another main station (`RosterMove`): the one it
 * was with went into control mode itself, or was gone too long. `from` is
 * null when that one is no longer listed.
 */
export function movedLine(from: string | null, to: string | null): string {
  const was = nameOf(from)
  return `${was ? `${was} no longer plays` : 'The main station is gone'}. This remote now follows ${nameOf(to) ?? 'another station'}.`
}

/**
 * Control mode was pressed and refused (`ChooseResult`): no other station
 * plays, or the one that does is of another build. `between` names the two
 * for the second, where the roster lists them.
 */
export function controlRefusedLine(why: ControlRefusal, between?: OlderBuild): string {
  if (why === 'no-main') return 'No other station plays, so there is nothing to control. Open one first.'
  return between
    ? `No control mode yet. ${olderBuildNote(between).text}`
    : 'No control mode yet: the two are different builds. Reload or update the older one.'
}

// The sounds of a remote ---------------------------------------------------------------

const SOUND_REFUSED: Readonly<Record<RemoteRefusal, (main: string | null) => string>> = {
  made: (main) => `That made sound is this station's own: ${mainIn(main)} does not have it. Pick another.`,
  take: (main) => `That take is this station's own: ${mainIn(main)} does not have it. Pick another.`,
  local: (main) => `That file is this station's own: ${mainIn(main)} does not have it. Pick another.`,
  variant: () => 'No stroke of the piece plays that variant. Pick the sound as it is listed.',
  pass: () => "That is one pass of a stroke's way, not a sound. Pick the sound as it is listed.",
  pack: (main) => `${mainFirst(main)} does not have that pack yet. Pick a sound from another.`,
  library: (main) => `${mainFirst(main)} cannot play Library sounds. Pick a factory sound.`,
  unknown: () => 'This station does not know that sound. Pick one from the lists.',
}

/**
 * A line that passes when a sound is picked that a remote does not offer
 * (`RemotePaint.why` in `remote-sounds.ts`): the main station plays every
 * stroke, so a remote paints only with what that station has.
 */
export function soundRefusedLine(why: RemoteRefusal, main: string | null): string {
  return SOUND_REFUSED[why](main)
}

/** The tabs of the sound browser that list this station's own sounds while it plays, and on a remote the piece's of that kind alone. */
export type OwnSoundsTab = Extract<BrowserTab, 'made' | 'local' | 'takes'>

const OWN_SOUNDS: Readonly<Record<OwnSoundsTab, { none: string; these: string }>> = {
  made: { none: 'No made sound', these: 'the made sounds' },
  local: { none: 'No local file', these: 'the local files' },
  takes: { none: 'No take', these: 'the takes' },
}

/**
 * What an empty Made, Local or Takes tab says on a remote, and the info
 * view's text for it. The tab lists what the piece has of that kind, never
 * this station's own, which the main station does not have.
 */
export function emptyRemoteTab(tab: OwnSoundsTab, main: string | null): StationNote {
  const { none, these } = OWN_SOUNDS[tab]
  return {
    text: `${none} is in this piece. This station's own are back with Play here.`,
    heading: 'Empty list',
    info: `On a remote this tab lists ${these} of the piece, which are kept on ${mainInFull(main)}, and the piece has none. This station's own are not offered while it is a remote: the main station does not have them, so it could not play a stroke of one. ${WAY_BACK} brings them back.`,
  }
}

/**
 * What an empty Library tab says on a remote whose main station can play the
 * Library: the account has no samples yet, and the row that uploads one is
 * not on a remote.
 */
export function emptyRemoteLibrary(main: string | null): StationNote {
  return {
    text: `No samples in the library yet. One is uploaded on ${mainIn(main)}.`,
    heading: 'Empty list',
    info: `The library is the account's, and it has no samples. None is uploaded from a remote: that is done on ${mainInFull(main)}. ${WAY_BACK} brings this station's own upload row back.`,
  }
}

/**
 * What an empty tab of the sound browser says on a remote, where it says
 * anything of its own: the piece's tabs, and the Library, which says the
 * main station cannot play it where that is so.
 */
export function emptyRemoteList(tab: BrowserTab, remote: { main: string | null; library: boolean }): StationNote | null {
  if (tab === 'made' || tab === 'local' || tab === 'takes') return emptyRemoteTab(tab, remote.main)
  if (tab !== 'library') return null
  if (remote.library) return emptyRemoteLibrary(remote.main)
  return { text: soundRefusedLine('library', remote.main), heading: 'Empty list', info: switchedOffInfo('sounds', remote.main) }
}

// The audio of the main station -------------------------------------------------------

const MAIN_AUDIO: Readonly<Record<AudioStatus, (main: string | null, error: string | null) => StationNote>> = {
  starting: (main) => ({
    text: `${mainFirst(main)} is starting its audio. It sounds in a moment.`,
    heading: 'Audio is starting',
    info: `The audio engine of ${mainIn(main)} is being built. What is pressed here sounds there as soon as it runs.`,
  }),
  held: (main) => ({
    text: `${mainFirst(main)} is waiting for a click. Click anywhere there to hear it.`,
    heading: 'Sound is waiting',
    info: `A browser lets no page sound before it is used, and ${mainIn(main)} has not been used since it opened. A click or a key on ${mainIn(main)} itself turns its sound on: nothing pressed on a remote can. The playhead here stands still until then, so that it does not run ahead of a sound that is not there.`,
  }),
  live: (main) => ({
    text: `Audio is live on ${mainIn(main)}. What is pressed here is heard there.`,
    heading: 'Audio is live',
    info: `The audio engine of ${mainIn(main)} runs. This station is silent, and what is pressed here is heard there.`,
  }),
  failed: (main, error) => ({
    text: `Audio did not start on ${mainIn(main)}. Press Retry there.`,
    heading: 'Audio did not start',
    info: `The audio engine of ${mainIn(main)} did not start, so nothing pressed here can sound.${error ? ` It says: ${error.replace(/[.\s]+$/, '')}.` : ''} Retry, on ${mainIn(main)} itself, starts it again.`,
  }),
  remote: (main) => ({
    text: `${mainFirst(main)} is in control mode itself. Press Play here on one of the two.`,
    heading: 'No station plays',
    info: `${mainFirst(main)} has gone into control mode, so neither it nor this station makes a sound. Play here, on the one that is to sound, starts its audio.`,
  }),
}

/**
 * The main station's audio as a remote says it (`AudioPart`): one line for
 * each status, and the info view's text. `held` is the one that stays up as
 * a note: the main station waits for a click before it can sound. `error` is
 * what the main station gave as its reason, for `failed`.
 */
export function mainAudioNote(status: AudioStatus, main: string | null, error: string | null = null): StationNote {
  return MAIN_AUDIO[status](main, error)
}

/**
 * The audio status dot on a station with no audio of its own, whose status
 * is `remote`: what it says when pointed at, and the info view's text, which
 * adds how the main station's audio stands once that is known. `looking` is
 * the moment before: a browser remembered as a remote starts no audio until
 * it knows whether a main station is open, and is in control mode only then.
 */
export function remoteDot(main: string | null, audio: AudioStatus | null = null, looking = false): Described & { label: string } {
  if (looking) {
    return {
      label: 'Silent while it looks for a main station',
      heading: 'Audio',
      info: 'This browser is remembered as a remote, so this station starts no audio until it has looked for a main station. With one open it goes into control mode. With none it starts its own audio in a moment, and plays here.',
    }
  }
  const there = audio ? ` ${mainAudioNote(audio, main).text}` : ''
  return {
    label: `Silent here, heard on ${mainIn(main)}`,
    heading: 'Audio',
    info: `This station is in control mode: it has no audio of its own, and what is pressed here is heard on ${mainIn(main)}.${there}`,
  }
}

// What is switched off on a remote ---------------------------------------------------

/**
 * A pane or a control that is switched off on a remote: each reason the
 * routes table refuses for, and four things nothing refuses because they are
 * simply not there. The meters read the engine; New and a Sketch with words
 * make a sound; Vary gives a new stroke a variant of its sound.
 */
export type SwitchedOff = RefusalReason | 'meters' | 'new' | 'sketch' | 'vary'

/** After where a thing is worked: the other way to it. */
const OR_PLAY_HERE = 'Or press Play here.'

const OFF_LINES: Readonly<Record<SwitchedOff, (main: string | null) => string>> = {
  session: (main) => `Sessions are opened and saved on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  export: (main) => `The piece is exported on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  upload: (main) => `A track is uploaded from ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  recording: (main) => `Recording is made on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  keep: (main) => `Keep is pressed on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  'live-input': (main) => `Live input is taken on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  mixer: (main) => `The mixer is worked on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  chain: (main) => `Instruments and effects are chosen on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  sounds: (main) => `Sounds are made, kept and deleted on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  audio: (main) => `Audio output and plug-ins are set on ${mainInFull(main)}. ${OR_PLAY_HERE}`,
  meters: (main) => `The meters run on ${mainInFull(main)}, where the sound is. ${OR_PLAY_HERE}`,
  // The two of the focus mode's own row, on a phone: the shortest.
  new: (main) => `Sounds are made on ${mainIn(main)}. Press New there.`,
  sketch: (main) => `Sketch without words here: words make a new sound, on ${mainIn(main)} only.`,
  vary: () => 'Vary is off on a remote: a stroke laid here takes the plain sound.',
}

const OFF_INFO: Readonly<Record<SwitchedOff, (main: string | null) => string>> = {
  session: (main) =>
    `This station is in control mode and shows the piece of ${mainInFull(main)}. Sessions are opened, saved, shared and started new there, and the saves of this station are left alone meanwhile. ${WAY_BACK} brings this station's own session back.`,
  export: (main) =>
    `The piece sounds on ${mainInFull(main)}, so it is exported there. ${WAY_BACK} lets this station export its own piece.`,
  upload: (main) =>
    `A track is exported and uploaded from ${mainInFull(main)}, where the piece sounds. ${WAY_BACK} lets this station upload its own.`,
  recording: (main) =>
    `A recording is made on ${mainInFull(main)}, and its takes are kept there. ${WAY_BACK} lets this station record.`,
  keep: (main) =>
    `Keep takes what was just played, and that was played on ${mainInFull(main)}: press Keep there. ${WAY_BACK} gives this station its own Keep.`,
  'live-input': (main) =>
    `The live input is the one of ${mainInFull(main)}: a station in control mode listens to nothing. ${WAY_BACK} lets this station take an input of its own.`,
  mixer: (main) =>
    `The mixer reads the audio engine, and a station in control mode has none: the mix is set on ${mainInFull(main)}. ${WAY_BACK} gives this station its mixer back.`,
  chain: (main) =>
    `Instruments, effects, their presets and chains are loaded and changed on ${mainInFull(main)}, in whose audio engine they run. ${WAY_BACK} gives them back to this station.`,
  sounds: (main) =>
    `A made sound, a take and a local file are kept on the station that made them. A remote paints only what can be played on ${mainInFull(main)}. Sounds are made, kept and deleted there. ${WAY_BACK} gives this station its own sounds back.`,
  audio: (main) =>
    `The audio output and the plug-ins are those of ${mainInFull(main)}: a station in control mode has no audio of its own. ${WAY_BACK} lets this station set its own.`,
  meters: (main) =>
    `The meters read the audio engine, and a station in control mode has none: the levels show on ${mainInFull(main)}. ${WAY_BACK} gives this station its meters back.`,
  new: (main) =>
    `New makes a sound, and a made sound is kept on the station that makes it. A remote draws with the sounds that can be played on ${mainInFull(main)}, so New is pressed there. ${WAY_BACK} gives this station its own New.`,
  sketch: (main) =>
    `A sketch with words is filled by making a new sound from them, and sounds are made on ${mainInFull(main)}. Left without words, a sketch is filled from the hand at once, here as there. ${WAY_BACK} lets this station make sounds again.`,
  vary: (main) =>
    `Vary gives each new stroke a variant of its sound. A stroke laid on a remote takes the plain sound whatever Vary is set to, so Vary is switched off here. On ${mainInFull(main)}, a stroke is varied as Vary is set there. A stroke that has a variant already shows and moves as it is. ${WAY_BACK} switches Vary back on.`,
}

/**
 * The line of a pane or a control that is switched off on a remote: where
 * the thing is worked, and the way back to it. It is also what a person
 * reads when a key or a command of Find is refused for that reason.
 */
export function switchedOffLine(what: SwitchedOff, main: string | null): string {
  return OFF_LINES[what](main)
}

/** What the info view says of the same pane or control: why it is switched off, where it is worked, and the way back. */
export function switchedOffInfo(what: SwitchedOff, main: string | null): string {
  return OFF_INFO[what](main)
}

/**
 * Both as a pane is handed them: the line it shows where it says it is
 * switched off, and the info view's text for it.
 */
export function switchedOffNote(what: SwitchedOff, main: string | null): StationNote {
  return { text: switchedOffLine(what, main), heading: 'Switched off', info: switchedOffInfo(what, main) }
}

/**
 * The session's name cell on a remote, which shows the main station's
 * session (`RemoteStatus.session`) and is switched off: its label, and the
 * info view's text. `session` is null until the main station has said it.
 */
export function remoteSessionCell(main: string | null, session: Pick<SessionPart, 'name' | 'unsaved'> | null): Described & { label: string } {
  const named = session?.name ? `“${session.name}”` : 'one not saved under a name yet'
  const stands = session ? `The session on ${mainIn(main)} is ${named}${session.unsaved ? ', with changes that are not saved' : ''}. ` : ''
  return {
    label: session ? (session.name ?? 'Untitled') : 'Session',
    heading: 'Session',
    info: `${stands}${switchedOffInfo('session', main)}`,
  }
}
