// The stations: every open copy of the app signed in to the account. One of
// them plays and is the main station. A station in control mode, a remote, is
// silent, shows the main station's piece and sends what is pressed on it
// there (`station/station.ts`). What the station cell in the top bar shows
// and switches, an agent reads and switches with these two tools.
//
// What every other tool does on a remote is not here: `station-routes.ts`
// says where each one runs, and `run.ts` sends it there. What get_state says
// of the stations is here, for `session.ts` to put into the state: this
// station as the two tools name it, the hint for the situation it is in, and
// the state as a remote says it.

import { inControlMode, otherMain } from '@/station/roster'

import type { AgentHost, AgentStation, AgentStationState } from '../host'
import { mainStationNamed, refusedOnRemote } from '../station-routes'
import { NO_ARGUMENTS, boolean, choice, fail, object, round, type AgentTool } from '../tool'
import type { Remote } from './shared'

/** How long set_station waits for the main station's piece after control mode was chosen. */
const ENTER_WAIT_MS = 5_000
const ENTER_POLL_MS = 50

const NO_ACCOUNT =
  'There are no stations here: a station is an open copy of Ambient Town signed in to an account, and there is no account here. The static build has none, and the desktop app has one only once its server has answered. This copy plays on its own, and nothing is to be switched.'
const SIGNED_OUT =
  'Nobody is signed in, so this copy of Ambient Town is no station and knows of no other: a station is an open copy signed in to an account. Signing in is the person\'s: ask them to use Sign in at the top right, or under File in the desktop app. Until then this copy plays on its own.'

/** Stops a station tool where the page has no stations, in words about stations: no account, or nobody signed in to it. */
function stationOf(host: AgentHost): AgentStation {
  const { session } = host.state()
  if (!session.available) fail(NO_ACCOUNT)
  if (session.account === null) fail(SIGNED_OUT)
  return (
    host.station ??
    fail('The stations are not known yet: this page is still opening its line to the account. Try again in a moment.')
  )
}

// What get_state says of the stations ---------------------------------------------------

/** The station as get_state and get_stations say it: what set_station sets, what this station is, and where what is done on it is heard. */
export function describeStation(station: AgentStationState) {
  return {
    // What set_station sets: control mode, or playing here.
    mode: inControlMode(station.role) ? 'control' : 'alone',
    role: station.role,
    name: station.name,
    mainStation: station.main,
    // Where what is done on this station is heard; null while nothing sounds it.
    heardOn: station.heard === 'here' ? 'this station' : station.heard === 'main' ? station.main : null,
    stationsOpen: station.open,
    // The stations in control mode on this one.
    ...(station.remotes.length > 0 ? { remotes: station.remotes } : {}),
    // Another station plays, and the person has not answered whether this one is to be its remote.
    ...(station.offered ? { offered: true } : {}),
  }
}

/** What a remote's state leaves out, as the hint names it: the main station's own, which it does not send. */
const NOT_SENT =
  'transport.positionSec and transport.placedSec, timeline.save, session.saved and the rest of session but its name and unsavedChanges, devices.effects, liveInput, auditioning, export and made'

/** How the main station's audio stands, for a remote whose own there is none of. Nothing while it is live. */
function mainAudioHint(state: ReturnType<AgentHost['state']>, main: string): string | null {
  const { status, error } = state.audio
  if (status === 'live') return null
  if (status === 'held') {
    return `The browser of ${main} is holding sound back until someone clicks or presses a key there. Everything works meanwhile, but nothing is heard: ask the person to click once on the main station.`
  }
  if (status === 'failed') return `The audio of ${main} did not start${error ? `: ${error}` : ''}. Nothing is heard until Retry is pressed there.`
  return `The audio of ${main} has not started yet: nothing is heard until it has. It starts by itself there.`
}

/** What get_state says of the stations: a hint for the situation this station is in, and on a remote for what its state leaves out. */
export function stationHints(host: AgentHost, remote: Remote | null): string[] {
  const state = host.state()
  const { station } = state
  if (!station) return []
  const main = mainStationNamed(station.role === 'main' ? null : station.main)
  const lineDown = host.station !== null && host.station.snapshot().line !== 'on'
  if (remote?.waiting) {
    return [
      `This station is in control mode, and ${main} is not there: closed, asleep or off the line. The piece stays as it was and nothing done here is kept until it is back; after thirty seconds another station that plays is followed, if there is one. set_station with mode "alone" plays here again, on this station's own piece.`,
      `What this state says of the sound, the transport, the history and the session is what the main station last said. Left out, because the main station does not send them: ${NOT_SENT}.`,
    ]
  }
  if (remote) {
    const audio = mainAudioHint(state, main)
    return [
      `This station is in control mode: it is silent and shows the piece of ${main}, where everything is heard. A tool that sounds, moves the transport, steps the history or performs is run there and answers from there; an edit to the piece is made here and handed over; what is worked on the main station alone refuses in a sentence that says so: ${refusedOnRemote()}. Nothing is to be started here. set_station with mode "alone" plays here again, on this station's own piece.`,
      ...(lineDown ? ['This station\'s line is down right now, so nothing reaches the main station: a call there is refused until the line is back, which it tries by itself.'] : []),
      ...(audio ? [audio] : []),
      `What this state says of the sound, the transport, the history and the session is the main station's. Left out, because the main station does not send them to a station in control mode: ${NOT_SENT}. set_transport and seek answer with the position; get_mix, get_channel and get_live_input read the main station's own.`,
    ]
  }
  switch (station.role) {
    case 'remote':
    case 'waiting':
      return [
        `Control mode is chosen, and the piece of ${main} has not arrived yet: until it has, this station still plays its own piece. get_stations says how it stands.`,
      ]
    case 'main':
      if (station.remotes.length === 0) return []
      return [
        `This is the main station: ${station.remotes.join(', ')} ${station.remotes.length === 1 ? 'is' : 'are'} in control mode on it, silent, and what is pressed there is heard here. Of what an agent does there, a call that is run here is listed here under that station's name.`,
      ]
    case 'offered':
      return [
        `Another station already plays, ${main}, and this one is offered control mode: a note at the foot of the field asks the person. The answer is theirs, so set_station gives it only when they say which.`,
      ]
    case 'alone':
      return [`This station plays its own piece beside ${main}. set_station with mode "control" makes it a remote of that one.`]
    case 'alone-unclaimed':
      return [
        'This browser is remembered as a remote, and no station plays for it to follow: it plays its own piece until one does, and then enters control mode by itself if nothing was done here meanwhile. A press of the person\'s counts as done here, and so does a call of an agent\'s that changed something: the person is then offered control mode instead.',
      ]
    case 'signed-out':
      return [
        'The account turned this station away as signed out, so it plays on its own and knows no other station. Signing in again is the person\'s.',
      ]
    default:
      return []
  }
}

/** The state as a remote says it: without what the main station does not send, and the session as the main station names it. */
export function onRemote<
  Whole extends {
    transport: { positionSec: number; placedSec: number }
    timeline: { save: unknown }
    session: { account: string | null; unsavedChanges: boolean }
    devices: { effects: unknown }
    liveInput: unknown
    auditioning: unknown
    export: unknown
    made: unknown
  },
>(whole: Whole, host: AgentHost, remote: Remote) {
  const { liveInput: _input, auditioning: _auditioning, export: _export, made: _made, ...sent } = whole
  const { positionSec: _position, placedSec: _placed, ...transport } = whole.transport
  const { save: _save, ...timeline } = whole.timeline
  const { effects: _effects, ...devices } = whole.devices
  return {
    ...sent,
    // How long the main station's timeline has run, every pass counted in: its playhead is not sent.
    transport: { ...transport, elapsedSec: round(host.state().elapsedSec, 2) },
    timeline,
    session: {
      account: whole.session.account,
      // The session the main station has on its field, by name; null for one never saved.
      name: remote.status.session.get()?.name ?? null,
      unsavedChanges: whole.session.unsavedChanges,
    },
    devices,
  }
}

// The two tools ----------------------------------------------------------------------------

/** The stations as the station cell lists them, and this one among them. */
async function describeStations(host: AgentHost) {
  const station = stationOf(host)
  await host.settle()
  const { stations, main, line } = station.snapshot()
  const mine = host.state().station
  return {
    ...(mine ? { station: describeStation(mine) } : {}),
    stations: stations.map((each) => ({
      name: each.name,
      ...(each.self ? { thisStation: true } : {}),
      kind: each.kind,
      // It sounds: the main station, or one that plays its own piece beside it.
      plays: each.plays,
      mainStation: each.id === main?.id,
      // In control mode on this station.
      ...(each.remote ? { remoteOfThisStation: true } : {}),
      // Off the line for less than thirty seconds: its place is kept that long.
      ...(each.self || each.here ? {} : { gone: true }),
      // Another build of the app than this station's: the two do not work together until the older is reloaded or updated.
      ...(each.pairs ? {} : { otherBuild: true, older: each.older === 'this' ? 'this station' : each.older === 'that' ? each.name : null }),
    })),
    // This station's line to the account, over which the stations hear of each other: "on" when it is up.
    line,
  }
}

const NO_OTHER_PLAYS =
  'No other station plays, so there is nothing to control: control mode needs a main station, another open copy of Ambient Town signed in to this account that sounds. Open one where the piece is to be heard, then call this again. Nothing was changed.'

/** Waits until the station has the main station's piece, has stopped being a remote, or the wait is over. */
async function entered(station: AgentStation): Promise<boolean> {
  const deadline = Date.now() + ENTER_WAIT_MS
  for (;;) {
    const { follows, role } = station.snapshot()
    if (follows) return true
    // It plays after all, or its main station went before the piece came.
    if (role !== 'remote' || Date.now() >= deadline) return false
    await new Promise((resolve) => setTimeout(resolve, ENTER_POLL_MS))
  }
}

export const stationTools: AgentTool[] = [
  {
    name: 'get_stations',
    title: 'Read the stations',
    description:
      'The stations of the account: every open copy of Ambient Town signed in to it, each with its name, whether it plays, and which is the main station, the one that sounds for the others. station says what this one is among them: its mode ("control" or "alone", what set_station sets), its name, the main station\'s name, where what is done on it is heard, and whether an offer of control mode waits for the person\'s answer. A station in control mode, a remote, is silent: it shows the piece of the main station and sends what is pressed on it there. The station cell in the top bar. Needs an account and the person signed in; otherwise it says so.',
    area: 'session',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describeStations(host),
  },
  {
    name: 'set_station',
    title: 'Control mode or play here',
    description:
      'Switches this station between control mode and playing here: Control mode and Play here in the station cell of the top bar, and the two answers to the offer a station gets when another one already plays. mode "control" makes it a remote of the main station: its own piece is put aside, its sound stops, and it shows the main station\'s piece and sends what is pressed on it there; refused in a sentence when no other station plays. mode "alone" plays here again, on this station\'s own piece as it was. The browser keeps the answer for the next visit. On a main station that has remotes, control mode leaves them waiting, so it is refused until the person has said yes: ask them, then call again with confirmed true. With no arguments it reports, as get_stations does. Needs an account and the person signed in; otherwise it says so.',
    area: 'session',
    input: object({
      mode: choice('Control mode, or playing here.', ['control', 'alone']),
      confirmed: boolean('The person has said yes to a main station with remotes entering control mode.'),
    }),
    run: async (args: { mode?: 'control' | 'alone'; confirmed?: boolean }, host) => {
      const station = stationOf(host)
      if (args.mode === undefined) return describeStations(host)
      const { role, stations } = station.snapshot()
      if (args.mode === 'alone') {
        station.choose('play')
        return {
          ...(await describeStations(host)),
          note: 'This station plays here, on its own piece. Coming out of control mode its audio starts again by itself: get_state says when it is live.',
        }
      }
      if (inControlMode(role)) {
        return { ...(await describeStations(host)), note: 'This station is in control mode already.' }
      }
      const remotes = stations.filter((each) => each.remote && each.here).map((each) => each.name)
      // Asked only where it could go in: with no other station playing it is refused below, whatever the person says.
      if (remotes.length > 0 && args.confirmed !== true && stations.some((each) => !each.self && each.plays)) {
        fail(
          `This is the main station, and ${remotes.join(', ')} ${remotes.length === 1 ? 'is' : 'are'} in control mode on it. Entering control mode here stops the sound here, puts this station's piece aside, and leaves ${remotes.length === 1 ? 'that station' : 'those stations'} waiting until another station plays for ${remotes.length === 1 ? 'it' : 'them'}; nothing done there meanwhile is kept. Ask the person first; once they say yes, call again with confirmed: true. Nothing was changed.`,
        )
      }
      const chosen = station.choose('control')
      if (!chosen.ok) {
        if (chosen.why === 'no-main') fail(NO_OTHER_PLAYS)
        const other = otherMain(station.snapshot())
        fail(
          `The station that plays${other ? `, ${other.name},` : ''} runs another build of Ambient Town than this one, and the two do not work together until the older is reloaded or updated. Nothing was changed.`,
        )
      }
      const inside = await entered(station)
      return {
        ...(await describeStations(host)),
        note: inside
          ? 'This station is in control mode: silent, showing the main station\'s piece, with its own put aside until mode "alone" brings it back. get_state says what is run on the main station, what is done here and what is refused.'
          : 'Control mode is chosen, and the main station\'s piece has not arrived yet: until it has, this station plays its own piece. get_stations says how it stands.',
      }
    },
  },
]
