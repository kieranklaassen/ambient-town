// @vitest-environment jsdom

import { renderHook } from '@testing-library/react'
import { describe, expect, it } from 'vitest'

import type { ShortcutAction } from '@/pages/live/keymap'
import { NOT_COMMANDS, shortcutCommands } from '@/pages/live/palette'
import { usePaletteCommands, type PaletteActions } from '@/pages/live/use-palette-commands'

import {
  TOOL_ROUTES,
  findRoute,
  keymapRoute,
  mainStationCheck,
  refusalSentence,
  refusedOnRemote,
  toolRoute,
  type RefusalReason,
  type Routed,
  type StationRoute,
} from './station-routes'
import { AGENT_TOOLS } from './tools'

const TOOLS = AGENT_TOOLS.map((tool) => tool.name)

/** Every tool the table has to answer for. */
const ROUTED = TOOLS

const MAIN = 'Kitchen iPad'

/** Where a call goes, as one word; `none` for a tool or a command the table does not know. */
function where(routed: Routed | null): StationRoute | 'none' {
  return routed?.route ?? 'none'
}

/** Why a call is refused; null for one that is not. */
function reason(routed: Routed | null): RefusalReason | null {
  return routed?.route === 'refuse' ? routed.reason : null
}

/** Each reason the table refuses a tool for, once. */
function reasons(): RefusalReason[] {
  return [...new Set(ROUTED.map((tool) => reason(toolRoute(tool))).filter((each): each is RefusalReason => each !== null))]
}

// Each of these already means something else in the app, so none is a name for a station or for what stations do.
// "This device" is the one thing a sentence may say with the word: the machine in the person's hands.
const OTHER_MEANINGS = /\b(controllers?|devices?|link(s|ed|ing)?|sync(s|ed|ing)?|hosts?|peers?|mirror(s|ed|ing)?)\b/i

function otherMeanings(sentence: string): string[] {
  const found = OTHER_MEANINGS.exec(sentence.replace(/\bthis device\b/g, ''))
  return found ? [`"${found[0]}" in: ${sentence}`] : []
}

describe('the routes of a station in control mode', () => {
  it('has a row for every tool the agent has', () => {
    const unrouted = TOOLS.filter((tool) => toolRoute(tool) === null)
    expect(
      unrouted,
      `Every agent tool needs a row in app/frontend/agent/station-routes.ts that says what it does on a station in control mode: here, main or refuse. Add one for ${unrouted.join(', ')}`,
    ).toEqual([])
  })

  it('names no tool that does not exist', () => {
    const tools = new Set(TOOLS)
    const unknown = Object.keys(TOOL_ROUTES).filter((name) => !tools.has(name))
    expect(unknown, `A row of app/frontend/agent/station-routes.ts names a tool that is gone: ${unknown.join(', ')}`).toEqual([])
  })

  it('reads the stations and switches this one on the station itself', () => {
    expect(toolRoute('get_stations')).toEqual({ route: 'here' })
    expect(toolRoute('set_station', { mode: 'alone' })).toEqual({ route: 'here' })
    // The main station runs neither for another station: a station is switched where its person or its agent is.
    expect(mainStationCheck('set_station')).toContain('does not run set_station')
  })

  it('assumes nothing for a tool with no row', () => {
    expect(toolRoute('a_tool_of_tomorrow')).toBeNull()
    // A script may hand over any name: one every object answers to is no row either.
    expect(toolRoute('constructor')).toBeNull()
  })

  it('edits the piece, reads it and keeps its own view on this station', () => {
    const here = [
      // Edits to the piece.
      'add_strokes',
      'update_strokes',
      'remove_strokes',
      'erase_span',
      'clear_strokes',
      'set_marker',
      'remove_marker',
      'set_seed',
      'set_depth',
      'set_loop',
      'set_loop_brace',
      'set_length',
      'swap_chord',
      'add_cue',
      'remove_scene',
      'set_perform_options',
      // The hand.
      'get_hand',
      'deal_hand',
      'set_hand',
      'scatter_hand',
      // Reading the piece.
      'get_state',
      'list_strokes',
      'list_stroke_passes',
      'get_chords',
      'get_guide',
      // This station's own view.
      'set_theme',
      'set_plate_look',
      'set_layout',
      'set_timeline_view',
      'select_stroke',
      'set_paint_tool',
      'set_brush',
      'find_tools',
      // The stations themselves.
      'get_stations',
      'set_station',
    ]
    expect(here.filter((tool) => where(toolRoute(tool)) !== 'here')).toEqual([])
  })

  it('sends what sounds, moves the transport, reads the engine, steps the history or performs to the main station', () => {
    const main = [
      'set_transport',
      'seek',
      'go_to_marker',
      'set_pass',
      'set_tempo',
      'undo',
      'redo',
      'note_on',
      'play_notes',
      'audition_sound',
      'audition_patch',
      'measure_patch',
      'go_to_scene',
      'set_sound_in',
      'set_dial',
      'play_cue',
      'reset_performance',
      'capture_scene',
      'get_mix',
      'get_channel',
      'get_performance',
      'get_live_input',
      'get_audio_output',
      // The chords a stroke takes in turn are audio, rendered where it sounds.
      'set_stroke_chords',
      // So is the pass a stroke is kept on, and a pass that is listened to is heard there.
      'set_stroke_stay',
      'play_stroke_pass',
      // The ways a stroke can be played are read off its sound's notes, and each pass of a way is audio.
      'list_stroke_ways',
      'set_stroke_way',
    ]
    expect(main.filter((tool) => where(toolRoute(tool)) !== 'main')).toEqual([])
  })

  it('refuses what is the main station\'s alone, and says which of its things it is', () => {
    const refused: [string, RefusalReason][] = [
      ['new_session', 'session'],
      ['open_session', 'session'],
      ['save_session', 'session'],
      ['save_now', 'session'],
      ['save_session_file', 'session'],
      ['export_audio', 'export'],
      ['upload_to_soundcloud', 'upload'],
      ['set_recording', 'recording'],
      ['save_take', 'recording'],
      ['keep_played', 'keep'],
      ['set_live_input', 'live-input'],
      ['set_sound_mix', 'mixer'],
      ['set_channel_mix', 'mixer'],
      ['reset_peaks', 'mixer'],
      ['set_desk', 'mixer'],
      ['set_instrument', 'chain'],
      ['add_effect', 'chain'],
      ['load_preset', 'chain'],
      ['load_chain', 'chain'],
      ['add_chain', 'chain'],
      ['create_sound', 'sounds'],
      ['generate_sound', 'sounds'],
      ['save_sound_to_library', 'sounds'],
      ['set_audio_output', 'audio'],
    ]
    expect(refused.filter(([tool, why]) => reason(toolRoute(tool)) !== why).map(([tool]) => tool)).toEqual([])
  })

  it('goes by the arguments where a tool does two things', () => {
    // The chords as the piece keeps them are an edit; the chords playing are a sound.
    expect(where(toolRoute('set_chords', { degrees: [0, 3, 4, 5], feel: 1 }))).toBe('here')
    expect(where(toolRoute('set_chords', { playing: true }))).toBe('main')
    expect(where(toolRoute('set_chords', { playing: false }))).toBe('main')
    expect(where(toolRoute('set_chords', { hold: null }))).toBe('main')
    expect(where(toolRoute('set_chords', { feel: 1, playing: true }))).toBe('main')
    // A scene renamed is an edit; a scene made what is sounding now is read off the engine.
    expect(where(toolRoute('edit_scene', { scene: 2, name: 'Thaw' }))).toBe('here')
    expect(where(toolRoute('edit_scene', { scene: 2, updateFromNow: true }))).toBe('main')
    expect(where(toolRoute('edit_scene', { scene: 2, updateFromNow: false }))).toBe('here')
    // With no arguments to go by, each is what it mostly is.
    expect(where(toolRoute('set_chords'))).toBe('here')
    expect(where(toolRoute('edit_scene'))).toBe('here')
  })

  it('sends every letting go to the main station, and never refuses one', () => {
    const lettingGo: [string, unknown][] = [
      ['note_off', { notes: [60] }],
      ['note_off', {}],
      ['stop_audition', {}],
      ['set_tape_speed', { speed: 1 }],
    ]
    for (const [tool, args] of lettingGo) {
      expect(where(toolRoute(tool, args)), tool).toBe('main')
      expect(mainStationCheck(tool), tool).toBeNull()
    }
  })
})

describe('the main station\'s check of a call from another station', () => {
  it('passes every tool the table sends to the main station', () => {
    const sent = ROUTED.filter((tool) => where(toolRoute(tool)) === 'main')
    expect(sent.length).toBeGreaterThan(0)
    expect(sent.filter((tool) => mainStationCheck(tool) !== null)).toEqual([])
  })

  it('passes no other, but the two that go there for some arguments', () => {
    const others = ROUTED.filter((tool) => where(toolRoute(tool)) !== 'main')
    expect(others.filter((tool) => mainStationCheck(tool) === null)).toEqual(['set_chords', 'edit_scene'])
  })

  it('refuses the rest in a sentence that names the tool', () => {
    for (const tool of ['add_strokes', 'get_state', 'new_session', 'export_audio', 'set_station', 'a_tool_of_tomorrow']) {
      expect(mainStationCheck(tool), tool).toContain(tool)
      expect(mainStationCheck(tool), tool).toContain('main station')
    }
  })

  it('uses no word that means something else in the app', () => {
    const refusals = ROUTED.flatMap((tool) => {
      const sentence = mainStationCheck(tool)
      // The tool's own name is not the sentence's wording.
      return sentence === null ? [] : otherMeanings(sentence.split(tool).join(''))
    })
    expect(refusals).toEqual([])
  })
})

describe('a refusal on a station in control mode', () => {
  it('names the main station it is given, and says what to do instead', () => {
    expect(reasons().length).toBeGreaterThan(0)
    for (const why of reasons()) {
      const sentence = refusalSentence(why, MAIN)
      expect(sentence, why).toContain(`the main station, ${MAIN}`)
      expect(sentence, why).toContain('Play here')
    }
  })

  it('says the main station without a name while there is none to name', () => {
    expect(reasons().length).toBeGreaterThan(0)
    for (const why of reasons()) {
      const sentence = refusalSentence(why, null)
      expect(sentence, why).toContain('the main station')
      expect(sentence, why).toBe(refusalSentence(why, MAIN).replace(`, ${MAIN}`, ''))
    }
  })

  it('has a sentence of its own for each reason', () => {
    const sentences = reasons().map((why) => refusalSentence(why, MAIN))
    expect(new Set(sentences).size).toBe(sentences.length)
  })

  it('uses no word that means something else in the app', () => {
    expect(reasons().flatMap((why) => [...otherMeanings(refusalSentence(why, MAIN)), ...otherMeanings(refusalSentence(why, null))])).toEqual([])
  })

  it('lists what is refused in a few words each, one entry for every reason some tool is refused for', () => {
    const listed = refusedOnRemote().split('; ')
    expect(listed).toHaveLength(reasons().length)
    expect(new Set(listed).size).toBe(listed.length)
    for (const named of ['sessions', 'the mixer', 'recording and takes', 'the audio output and plug-ins']) expect(listed).toContain(named)
    expect(otherMeanings(refusedOnRemote())).toEqual([])
  })

  it('finds those words where they are', () => {
    expect(otherMeanings('Recording is made on the main device.')).toHaveLength(1)
    expect(otherMeanings('The mix is kept in sync with the host.')).toHaveLength(1)
    expect(otherMeanings('Press Play here to record on this device.')).toEqual([])
  })
})

describe('a key on a station in control mode', () => {
  // Every action of the keymap: the ones Find lists as commands, and the ones it leaves out.
  const actions = [...shortcutCommands(() => {}).map((command) => command.id), ...NOT_COMMANDS] as ShortcutAction[]

  it('has a route for every action of the keymap', () => {
    expect(actions.length).toBeGreaterThan(60)
    const unrouted = actions.filter((action) => findRoute(action) === null)
    expect(
      unrouted,
      `Every action of the keymap needs a row in app/frontend/agent/station-routes.ts. Add one for ${unrouted.join(', ')}`,
    ).toEqual([])
    for (const action of actions) expect(['here', 'main', 'refuse'], action).toContain(keymapRoute(action).route)
  })

  it('goes where the tool it stands for goes', () => {
    const keys: [ShortcutAction, StationRoute][] = [
      ['transport.spaceStop', 'main'],
      ['transport.continue', 'main'],
      ['transport.home', 'main'],
      ['marker.next', 'main'],
      ['history.undo', 'main'],
      ['history.redo', 'main'],
      ['marker.set', 'here'],
      ['loop.toggle', 'here'],
      ['stroke.delete', 'here'],
      ['stroke.paste', 'here'],
      ['chord.pick.4', 'here'],
      ['chord.nudgeUp', 'here'],
      ['transport.record', 'refuse'],
      ['transport.keep', 'refuse'],
      ['session.new', 'refuse'],
      ['session.open', 'refuse'],
      ['session.save', 'refuse'],
      ['session.saveAs', 'refuse'],
      ['session.export', 'refuse'],
      ['mixer.solo', 'refuse'],
      ['mixer.mute.3', 'refuse'],
      ['device.swap', 'refuse'],
    ]
    expect(keys.filter(([action, route]) => keymapRoute(action).route !== route).map(([action]) => action)).toEqual([])
    expect(reason(keymapRoute('transport.record'))).toBe('recording')
    expect(reason(keymapRoute('session.save'))).toBe('session')
    expect(reason(keymapRoute('mixer.mute.3'))).toBe('mixer')
    expect(reason(keymapRoute('device.swap'))).toBe('chain')
  })

  it('keeps what is this page\'s own view on this station, the panes that are switched off included', () => {
    const view: ShortcutAction[] = [
      'view.follow',
      'view.zoomIn',
      'view.fullScreen',
      'view.mixer',
      'view.detail',
      'view.perform',
      'view.settings',
      'view.info',
      'overlay.palette',
      'overlay.dismiss',
      'tool.paint',
      'tool.sketch',
      'keyboard.toggle',
      'stroke.copy',
      'browser.focusFilter',
    ]
    expect(view.filter((action) => keymapRoute(action).route !== 'here')).toEqual([])
  })

  it('moves what is selected here, and with nothing selected the playhead on the main station', () => {
    expect(keymapRoute('nudge.left').route).toBe('here')
    expect(keymapRoute('nudge.right', true).route).toBe('here')
    expect(keymapRoute('nudge.left', false).route).toBe('main')
    expect(keymapRoute('nudge.right', false).route).toBe('main')
    // A key that does one thing either way is not moved by it.
    expect(keymapRoute('stroke.delete', false).route).toBe('here')
    expect(keymapRoute('history.undo', false).route).toBe('main')
  })
})

describe('a command of Find on a station in control mode', () => {
  function page(): PaletteActions {
    const nothing = () => {}
    return {
      onShortcut: nothing,
      onScheme: nothing,
      onVibe: nothing,
      onAge: nothing,
      onRealign: nothing,
      onBrushRows: nothing,
      onReseed: nothing,
      onExportPanel: nothing,
      onUploadPanel: nothing,
      onPublishPanel: nothing,
      onAgent: nothing,
      onStopAgent: nothing,
      onStripView: nothing,
      onFocus: nothing,
      onDeal: nothing,
      onScatter: nothing,
      onNewInHand: nothing,
      onStrokeChords: nothing,
      soundInHand: null,
      onSoundWindow: nothing,
      bpm: 90,
      onTempo: nothing,
      time: { by: 'time', signature: { beats: 4, unit: 4 }, grid: { step: '1/4', triplet: false, snap: true } },
      onTimeBase: nothing,
      onSignature: nothing,
      onGrid: nothing,
      loopEnabled: true,
      strokeSelected: false,
      agentBusy: false,
      // A mix with a channel that carries a sound: Find has a row to merge and one to split.
      channels: [
        { sampleId: 7, name: 'Rain', merged: [{ sampleId: 8, name: 'Tin' }] },
        { sampleId: 9, name: 'Choir', merged: [] },
      ],
      activeChannel: 7,
      desk: { state: { desk: null }, desks: ['iron-desk'], onPick: nothing, onCompare: nothing },
    }
  }

  it('has a route for every command Find lists', () => {
    const { result } = renderHook(() => usePaletteCommands(page()))
    const commands = result.current.map((command) => command.id)
    expect(commands.length).toBeGreaterThan(80)
    expect(commands).toEqual(
      expect.arrayContaining(['mix.merge.7.9', 'mix.split.8', 'desk.none', 'desk.iron-desk', 'desk.compare', 'panel.publish', 'stroke.chords', 'loop.whole']),
    )
    const unrouted = commands.filter((id) => findRoute(id) === null)
    expect(
      unrouted,
      `Every command of Find needs a row in app/frontend/agent/station-routes.ts. Add one for ${unrouted.join(', ')}`,
    ).toEqual([])
  })

  it('routes a shortcut as its key is routed', () => {
    expect(findRoute('transport.spaceStop')).toEqual(keymapRoute('transport.spaceStop'))
    expect(findRoute('session.save')).toEqual(keymapRoute('session.save'))
    expect(findRoute('mixer.mute.3')).toEqual(keymapRoute('mixer.mute.3'))
    expect(findRoute('view.mixer')).toEqual(keymapRoute('view.mixer'))
  })

  it('routes the settings that are only in Find', () => {
    const commands: [string, StationRoute][] = [
      ['tempo.set', 'main'],
      // Stay for the selected stroke is set_stroke_stay, on the main station.
      ['stroke.stay', 'main'],
      ['hand.scatter', 'here'],
      ['scheme.dark', 'here'],
      ['plates.studio', 'here'],
      ['vibe.tape', 'here'],
      ['age.0', 'here'],
      ['realign.bar', 'here'],
      ['brush.3', 'here'],
      ['seed.another', 'here'],
      ['hand.deal', 'here'],
      ['focus.toggle', 'here'],
      ['strip.mix', 'here'],
      ['strip.chain', 'here'],
      ['panel.agent', 'here'],
      ['agent.stop', 'here'],
      // The station cell's two: a remote leaves with Play here.
      ['station.control', 'here'],
      ['station.play', 'here'],
      // The panel turned to the public place: what the account has there is read and taken down on any station.
      ['panel.publish', 'here'],
      // The menu of a stroke's chords opens on this page; what is set in it is set_stroke_chords, on the main station.
      ['stroke.chords', 'here'],
      // The loop brace is the piece's, like its loop switch: taking it off is an edit made here (set_loop_brace).
      ['loop.whole', 'here'],
      ['hand.new', 'refuse'],
      ['panel.export', 'refuse'],
      ['panel.upload', 'refuse'],
      // The mix is worked on the main station: its rows, one for each pair of channels and each merged sound.
      ['mix.merge', 'refuse'],
      ['mix.merge.7.9', 'refuse'],
      ['mix.split.9', 'refuse'],
      ['desk.iron-desk', 'refuse'],
      ['desk.compare', 'refuse'],
    ]
    expect(commands.filter(([id, route]) => where(findRoute(id)) !== route).map(([id]) => id)).toEqual([])
    expect(reason(findRoute('hand.new'))).toBe('sounds')
    expect(reason(findRoute('panel.export'))).toBe('export')
    expect(reason(findRoute('panel.upload'))).toBe('upload')
    expect(reason(findRoute('mix.merge.7.9'))).toBe('mixer')
    expect(reason(findRoute('mix.split.9'))).toBe('mixer')
  })

  it('has no route for what is no command', () => {
    expect(findRoute('station.tomorrow')).toBeNull()
    expect(findRoute('constructor')).toBeNull()
    expect(findRoute('')).toBeNull()
  })
})
