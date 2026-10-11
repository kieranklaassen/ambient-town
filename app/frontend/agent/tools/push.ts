// An Ableton Push 2 or 3 on the page: whether one is connected, what its pads
// and its display are set to, what the display shows, and what each of its
// buttons does as the page stands. What the person does on the device itself
// (hit a pad, turn an encoder, press Play) goes through the same page
// functions the other tools call, so those have no tools of their own here.

import { PUSH_LAYOUTS, PUSH_OCTAVE_MAX, PUSH_OCTAVE_MIN, PUSH_PAD_MODES, PUSH_PAGES } from '@/push/model'
import type { PushSettings } from '@/push/model'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, integer, number, object, type AgentTool } from '../tool'

function describePush(host: AgentHost) {
  const status = host.push.status()
  const connected = status.midi === 'on'
  // The display as the page stands now, not as it was at the last tick.
  if (connected) host.push.frame()
  const screen = host.push.screen
  return {
    supported: { midi: status.midiSupported, screen: status.usbSupported },
    connected,
    model: status.model === null ? null : `Push ${status.model}`,
    screen: status.screen === 'on',
    ownPadColours: connected ? status.ownColors : null,
    error: status.error,
    screenError: status.screenError,
    pads: status.settings.pads,
    page: status.settings.page,
    layout: status.settings.layout,
    octave: status.settings.octave,
    accent: status.settings.accent,
    beatLight: status.settings.beat,
    display: screen
      ? {
          title: screen.title,
          status: screen.status,
          upperButtons: screen.top.map((button) => button?.label ?? ''),
          encoders: screen.cells.map((cell) => (cell ? { name: cell.label, value: cell.value } : null)),
          lowerButtons: screen.bottom.map((button) => button?.label ?? ''),
          ...(screen.note ? { note: screen.note } : {}),
          ...(screen.message ? { message: screen.message } : {}),
        }
      : null,
    // What every button of the device does right now, in the words its Help says, and whether it is lit.
    buttons: host.push.buttons().map(({ name, does, lit }) => ({ name, does, lit })),
  }
}

interface SetPushArguments extends Partial<PushSettings> {
  connected?: boolean
  screen?: boolean
}

export const pushTools: AgentTool[] = [
  {
    name: 'get_push',
    title: 'Read the Push',
    description:
      'An Ableton Push 2 or 3 as the Push part of the sheet of what plays the Keys shows it: whether this browser can talk to one (MIDI for pads, buttons and encoders; WebUSB for its screen), whether one is connected, what its pads are (notes, the chord grid over notes, the paint field, or the performance with its scenes, sounds and cues), which page its display and eight encoders are on, what the display shows right now (the labels over and under it, the name and value at each encoder or the rows of a list, and anything it is saying for a moment), and for every button of the device what it does as the page stands and whether it is lit. docs/push.md has the whole control map.',
    area: 'input',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describePush(host),
  },
  {
    name: 'set_push',
    title: 'Connect and set up the Push',
    description:
      'Connects or disconnects an Ableton Push 2 or 3 and sets what it is; give only what should change. connected: true looks for a Push among the MIDI devices (the first time the browser asks the person for MIDI, and only they can answer; Ableton Live must not be holding the Push). screen: true takes up its display if the person has allowed that USB device before; the first time they have to click Connect screen themselves, because a browser shows its USB chooser only on a click. pads: "notes" plays the instrument in the arrangement\'s key, "chords" puts the four chords on the upper rows and notes below, "field" shows the paint field (the whole piece across, the room from front to back down; a press selects, paints or keeps), "perform" lays the performance out as a session (the sounds across, the scenes down the far seven rows with their buttons beside them, the cues along the near row; a press brings one sound to where its scene has it). page is what the display and the eight encoders work: "device" (the shown channel\'s instrument and effects), "mix" (levels or pans of the painted sounds, or the channels), "stroke" (the selected stroke), "chords", "scale", "perform" (where the performance stands, the sounds on the lower buttons, and Energy, Space and Tone or the level of each sound on the encoders), "piece" (tempo, length, depth, seed, markers, tools), "browse" (sounds, presets, chains, instruments, effects as lists), "setup" (the live input and the device\'s lights), "sets" (saved sessions), "export". layout: "in-key" has only notes of the scale on the pads, "chromatic" all twelve. octave moves the pads up or down; accent plays every pad at full velocity; beat blinks Tap Tempo on every beat while the piece plays; ledBrightness and displayBrightness dim the lights of the device itself. pads: "perform" goes with page: "perform"; Session pressed twice on the device sets both and shows the perform deck in the bottom bar, which set_layout does for an agent. The settings are kept in this browser and can be set before a Push is connected.',
    area: 'input',
    input: object({
      connected: boolean('Connect the Push (true) or let go of it (false).'),
      screen: boolean('Take up the Push display (true) or let go of it (false).'),
      pads: choice('What the 64 pads are.', PUSH_PAD_MODES),
      page: choice('What the display and the encoders work.', PUSH_PAGES),
      layout: choice('Which notes are on the pads in notes mode.', PUSH_LAYOUTS),
      octave: integer('The octave of the bottom-left pad.', { minimum: PUSH_OCTAVE_MIN, maximum: PUSH_OCTAVE_MAX }),
      accent: boolean('Every pad plays at full velocity.'),
      beat: boolean('The beat light: Tap Tempo blinks on every beat while the piece plays. Nothing is heard.'),
      ledBrightness: number('How bright the pads and buttons are, from 0.05 to 1.', { minimum: 0.05, maximum: 1 }),
      displayBrightness: number('How bright the display is, from 0.05 to 1.', { minimum: 0.05, maximum: 1 }),
    }),
    run: async (args: SetPushArguments, host) => {
      const { connected, screen, ...settings } = args
      if (connected === undefined && screen === undefined && Object.keys(settings).length === 0) {
        fail('Give connected, screen, pads, page, layout, octave, accent, beat, ledBrightness or displayBrightness.')
      }
      if (connected === false) await host.push.disconnect()
      if (connected === true) {
        await host.push.connect()
        const status = host.push.status()
        if (status.midi !== 'on') fail(status.error ?? 'The Push did not connect.')
      }
      if (Object.keys(settings).length > 0) host.push.set(settings)
      if (screen !== undefined) {
        if (host.push.status().midi !== 'on') fail('Connect the Push first (connected: true): its screen comes with it.')
        if (screen) {
          await host.push.connectScreen(false)
          const status = host.push.status()
          if (status.screen !== 'on') {
            fail(
              status.screenError ??
                (status.usbSupported
                  ? 'The browser has not been allowed this USB device yet: the person clicks Connect screen under Push, in the sheet Set up inputs opens, once, and from then on it comes by itself.'
                  : 'This browser has no WebUSB, so the Push screen stays dark. Chrome, Edge and the desktop app have it.'),
            )
          }
        } else {
          await host.push.disconnectScreen()
        }
      }
      await host.settle()
      return describePush(host)
    },
  },
]
