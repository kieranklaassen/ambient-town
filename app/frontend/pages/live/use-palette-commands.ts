import { useMemo, useRef } from 'react'

import type { PlateLook } from '@kieranklaassen/live-mix/react'

import { deskName, deskWord } from '@/audio/desks'
import { REALIGN_CHOICES, REALIGN_LABELS, type Realign } from '@/audio/realign'
import {
  GRID_STEPS,
  MAX_BPM,
  MIN_BPM,
  bpmLabel,
  clampBpm,
  gridLabel,
  sameSignature,
  signatureFrom,
  signatureLabel,
  type FieldGrid,
  type GridStep,
  type TimeBase,
  type TimeSignature,
} from '@/audio/tempo'
import { VIBES } from '@/audio/vibes'
import { PLACE } from '@/lib/place'
import type { StationChoice } from '@/station/station-storage'

import type { DeskTools } from './desk-tools'
import type { ShortcutAction } from './keymap'
import { LOOP_WHOLE_COMMAND } from './loop-selection'
import { shortcutCommands, type PaletteCommand, type TypedAnswer } from './palette'
import { PLATE_LOOKS } from './plate-look'
import { SCHEMES, type Scheme } from './scheme-switch'
import { CLEAN_AUDIO, PULL_INSTRUMENT } from './sound-rows'
import { STATION_COMMANDS } from './station-words'
import { AGE_ROWS, type AgeRows } from './stroke-age'
import { MAX_STROKE_ROWS } from './timeline-model'

/** What the commands call: each is the function the control on the page calls for the same thing. */
export interface PaletteActions {
  onShortcut: (action: ShortcutAction) => void
  onScheme: (scheme: Scheme) => void
  onPlateLook: (look: PlateLook) => void
  onVibe: (id: string) => void
  onAge: (rows: AgeRows) => void
  onRealign: (realign: Realign) => void
  onBrushRows: (rows: number) => void
  onReseed: () => void
  onExportPanel: () => void
  onUploadPanel: () => void
  /** Opens the Export panel on its Publish page, turned to the site's public place, where a piece is published. */
  onPublishPanel: () => void
  onAgent: () => void
  /** Stops the agent where it is, whatever handed it the work: its window, Find, the Make row, a sketch. */
  onStopAgent: () => void
  onStripView: (view: 'mix' | 'chain') => void
  /** Focus mode on or off, and the hand's three cells. */
  onFocus: () => void
  onDeal: () => void
  onScatter: () => void
  onNewInHand: () => void
  /** Opens the selected stroke's menu, where its chords are set (`stroke-menu.tsx`): the keyboard's way to a right-click on it. */
  onStrokeChords: () => void
  /** Opens the selected stroke's menu on its Way part, where the way it is played is set (`stroke-ways.ts`), with the keyboard on the part's lit cell. */
  onStrokeWay: () => void
  /** Stay for the selected stroke: kept on the pass its lane is on, or let move again where it stays (`stroke-passes.ts`). */
  onStrokeStay: () => void
  /** The sound in hand by name, the selected stroke's or else the brush's: the one Clean audio and Pull instrument open. Null with none in hand. */
  soundInHand: string | null
  /** Opens the sound in hand in Clean or in Pull instrument, as the two rows of a sound's menu do (`sound-rows.tsx`). */
  onSoundWindow: (which: 'clean' | 'pull') => void
  /** The piece's tempo, in beats a minute, and what sets it: the tempo has no control on the page, so Find is where a person sets it. */
  bpm: number
  onTempo: (bpm: number) => void
  /**
   * How the piece is read, its time signature and the field's grid, and what
   * sets each: the settings and the bars have their controls, and Find is the
   * keyboard's way to them, and the only way to a signature that is not one
   * of the common ones.
   */
  time: PaletteTime
  onTimeBase: (by: TimeBase) => void
  onSignature: (signature: TimeSignature) => void
  onGrid: (grid: FieldGrid) => void
  /** The click, and what switches it: a tick on every count while a piece read by BPM plays. */
  click: boolean
  onClick: () => void
  /** The loop is on: played through once there is nothing to come round to, and Repeats is locked. */
  loopEnabled: boolean
  /** The loop brace is around a part of the piece (`audio/loop-brace.ts`): only then is there a whole piece to go back to. */
  braced?: boolean
  /** The loop is to be the whole piece again. */
  onLoopWhole?: () => void
  /** A stroke is selected: muting, reversing, copying and cutting are about it. */
  strokeSelected: boolean
  /** Exactly one stroke is selected: the way a stroke is played is one stroke's. */
  oneStrokeSelected: boolean
  /** A part of strokes is selected (`stroke-range.ts`): Crop is about it. */
  partSelected: boolean
  /** The agent is at work: there is something to stop. */
  agentBusy: boolean
  /**
   * Control mode or Play here for this station: Find's two commands for the
   * switch of the station list. Left out where the page has no station, and
   * the two are then not listed.
   */
  onStation?: (choice: StationChoice) => void
  /**
   * Asked before one of Find's own commands runs, with the command's id:
   * true when the page has said why it does nothing instead, as it does on a
   * remote for a command that is switched off there. A shortcut's command is
   * asked about where its key is (`onShortcut`).
   */
  refused?: (id: string) => boolean
  /** The sounds that have a strip in the mix, each with the sounds merged into its channel. Left out: none. */
  channels?: readonly PaletteChannel[]
  /** The channel in hand, whose strip is the marked one: the one a merge row carries into another. */
  activeChannel?: number | null
  /** Merges one channel into another, as carrying its name onto the other's in the mix does. */
  onMergeChannels?: (from: number, into: number) => void
  /** Gives a merged sound a strip of its own again. */
  onSplitChannel?: (sampleId: number) => void
  /** The desks the mix can stand on, and the one before that Compare goes back to. Left out where the mix is not worked: no rows. */
  desk?: PaletteDesk
}

/** The desk of the mix as Find has it. */
export type PaletteDesk = Pick<DeskTools, 'desks' | 'onPick' | 'onCompare'> & { state: Pick<DeskTools['state'], 'desk' | 'last'> }

/** A row for each desk and for none, and one that changes places with the desk before. */
export function deskCommands(desk: PaletteDesk, now: () => PaletteDesk | undefined): PaletteCommand[] {
  const group = 'Mix'
  const words = 'desk mixer console colour character sum analog warm'
  const { last } = desk.state
  return [
    ...[null, ...desk.desks].map((which) => ({
      id: `desk.${which ?? 'none'}`,
      title:
        which === null
          ? 'Mix on no desk'
          : `Mix on ${deskName(which)}: ${deskWord(which).toLowerCase()}`,
      group,
      words,
      disabled: which === desk.state.desk,
      run: () => now()?.onPick(which),
    })),
    {
      id: 'desk.compare',
      title: last === undefined ? 'Compare desks: pick another one first' : `Compare with ${last === null ? 'no desk' : deskName(last)}`,
      group,
      words: `${words} against before last hold`,
      disabled: last === undefined || (last !== null && !desk.desks.some((one) => one === last)),
      run: () => now()?.onCompare(),
    },
  ]
}

/** A piece's time as Find reads it. */
export interface PaletteTime {
  by: TimeBase
  signature: TimeSignature
  grid: FieldGrid
}

/** A channel of the mix as Find names it. */
export interface PaletteChannel {
  sampleId: number
  name: string
  merged: readonly { sampleId: number; name: string }[]
}

/** Everything about the channels a row is made of, as one value to compare. */
function channelsKey(channels: readonly PaletteChannel[]): string {
  return channels
    .map((channel) => [channel.sampleId, channel.name, ...channel.merged.flatMap((sound) => [sound.sampleId, sound.name])].join('\u0001'))
    .join('\u0002')
}

/**
 * The rows that merge and split channels of the mix: the channel in hand
 * into each of the others, and each merged sound off the channel it is in.
 * The keyboard's way to what a drag of a strip's name does.
 */
export function channelCommands(
  channels: readonly PaletteChannel[],
  active: number | null,
  merge: (from: number, into: number) => void,
  split: (sampleId: number) => void,
): PaletteCommand[] {
  const group = 'Mix'
  const words = 'channel channels strip strips mixer sounds combine join together one bus sum'
  const from = channels.find((channel) => channel.sampleId === active)
  const merges: PaletteCommand[] =
    from && channels.length > 1
      ? channels
          .filter((channel) => channel !== from)
          .map((into) => ({
            id: `mix.merge.${from.sampleId}.${into.sampleId}`,
            title: `Merge ${from.name} into ${into.name}`,
            group,
            words,
            run: () => merge(from.sampleId, into.sampleId),
          }))
      : [
          {
            id: 'mix.merge',
            title:
              channels.length > 1
                ? 'Merge channels: pick the sound to merge first'
                : 'Merge channels: the mix needs two sounds',
            group,
            words,
            disabled: true,
            run: () => {},
          },
        ]
  const splits = channels.flatMap((channel) =>
    channel.merged.map((sound) => ({
      id: `mix.split.${sound.sampleId}`,
      title: `Split ${sound.name} off ${channel.name}`,
      group,
      words: 'channel strip mixer unmerge separate apart own',
      run: () => split(sound.sampleId),
    })),
  )
  return [...merges, ...splits]
}

/** The shortcuts that do nothing without a stroke selected. */
const NEEDS_STROKE: ReadonlySet<string> = new Set(['stroke.mute', 'stroke.reverse', 'stroke.quantize', 'stroke.copy', 'stroke.cut', 'stroke.merge'])

/** What is typed after the tempo's name for Find to write it there: Enter on its row puts this in the field. */
export const TEMPO_TYPED = 'tempo '

/**
 * The tempo typed into Find: "tempo 96", "96 bpm", "bpm 96", "tempo 98.5",
 * or "tempo 98,5" from a keyboard whose decimal key is a comma. The number,
 * `bare` for the name alone ("tempo", "bpm"), or null for anything else.
 */
export function typedTempo(query: string): number | 'bare' | null {
  const typed = query.trim().toLowerCase().replace(/\s+/g, ' ')
  if (typed === 'tempo' || typed === 'bpm') return 'bare'
  const figure = '(\\d+(?:[.,]\\d*)?)'
  const found =
    new RegExp(`^(?:tempo|bpm) ?(?:to |= ?)?${figure} ?(?:bpm)?$`).exec(typed) ??
    new RegExp(`^${figure} ?(?:bpm|tempo)$`).exec(typed)
  return found ? Number(found[1].replace(',', '.')) : null
}

/**
 * What the tempo's row says for what is typed. The name alone says the tempo
 * and how to set it; with a number in range the row sets it; with one out of
 * range it says the range and does nothing.
 */
export function tempoAnswer(query: string, bpm: number, set: (bpm: number) => void): TypedAnswer | null {
  const typed = typedTempo(query)
  if (typed === null) return null
  if (typed === 'bare') {
    return {
      title: `Tempo: ${bpmLabel(bpm)} bpm. Type a number after it, ${MIN_BPM} to ${MAX_BPM}, to set it`,
      fill: TEMPO_TYPED,
      run: () => {},
    }
  }
  // The figure as it would be set and as the row names it, to a hundredth: 39.996 is 40, which is in range.
  const figure = Math.round(typed * 100) / 100
  if (figure < MIN_BPM || figure > MAX_BPM) {
    return {
      title: `The tempo goes from ${MIN_BPM} to ${MAX_BPM} bpm: ${bpmLabel(typed)} is ${figure < MIN_BPM ? 'under' : 'over'} it`,
      disabled: true,
      run: () => {},
    }
  }
  const next = clampBpm(typed)
  return { title: `Set the tempo to ${bpmLabel(next)} bpm`, run: () => set(next) }
}

/** What is typed after the signature's name for Find to write it there. */
export const SIGNATURE_TYPED = 'signature '

/**
 * The time signature typed into Find: "signature 3/4", "time signature 6/8",
 * "3/4 time", or the fraction alone. The signature, `bare` for the name
 * alone, `none` for a fraction that is no signature the piece can take, or
 * null for anything else.
 */
export function typedSignature(query: string): TimeSignature | 'bare' | 'none' | null {
  const typed = query.trim().toLowerCase().replace(/\s+/g, ' ')
  if (typed === 'signature' || typed === 'time signature' || typed === 'meter' || typed === 'metre') return 'bare'
  const fraction = '(\\d{1,3} ?/ ?\\d{1,3})'
  const found =
    new RegExp(`^(?:time signature|signature|meter|metre) ?(?:to |= ?)?${fraction}$`).exec(typed) ??
    new RegExp(`^${fraction}(?: time| signature)?$`).exec(typed)
  if (!found) return null
  return signatureFrom(found[1].replace(/ /g, '')) ?? 'none'
}

/**
 * What the signature's row says for what is typed: the name alone says the
 * signature and how to set it, a signature sets it, and a fraction that is
 * none says what a signature may be.
 */
export function signatureAnswer(query: string, time: PaletteTime, set: (signature: TimeSignature) => void): TypedAnswer | null {
  const typed = typedSignature(query)
  if (typed === null) return null
  if (typed === 'bare') {
    return { title: `Time signature: ${signatureLabel(time.signature)}. Type one after it, as 3/4 or 6/8, to set it`, fill: SIGNATURE_TYPED, run: () => {} }
  }
  if (typed === 'none') {
    return {
      title: 'A time signature is 1 to 32 beats of a half, quarter, eighth or sixteenth note, and a bar of 1 to 16 quarter notes',
      disabled: true,
      run: () => {},
    }
  }
  if (sameSignature(typed, time.signature) && time.by === 'bpm') {
    return { title: `The time signature is ${signatureLabel(typed)} already`, disabled: true, run: () => {} }
  }
  return {
    title: time.by === 'bpm' ? `Set the time signature to ${signatureLabel(typed)}` : `Set the time signature to ${signatureLabel(typed)}, and read the piece in bars`,
    run: () => set(typed),
  }
}

/** What is typed after the grid's name for Find to write it there. */
export const GRID_TYPED = 'grid '

/**
 * The grid typed into Find: "grid 1/16", "grid 2 bars", "grid bar", "grid
 * 1/8t" or "grid 1/8 triplets", "grid off", "grid on". What it changes of the
 * grid, `bare` for the name alone, `none` for a step that is no step of the
 * grid, or null for anything else.
 */
export function typedGrid(query: string): Partial<FieldGrid> | 'bare' | 'none' | null {
  const typed = query.trim().toLowerCase().replace(/\s+/g, ' ')
  if (typed === 'grid' || typed === 'snap') return 'bare'
  const found = /^(?:grid|snap)(?: to)? (.+)$/.exec(typed)
  if (!found) return null
  const rest = found[1]
  if (rest === 'off' || rest === 'free') return { snap: false }
  if (rest === 'on') return { snap: true }
  if (rest === 'triplets' || rest === 'triplet') return { triplet: true }
  if (rest === 'straight') return { triplet: false }
  const step = /^(1\/\d{1,2}|[1248] ?bars?|bar)( ?t| ?triplets?)?$/.exec(rest)
  if (!step) return 'none'
  const named = step[1] === 'bar' ? '1 bar' : step[1].replace(/^(\d) ?bars?$/, (_, count: string) => (count === '1' ? '1 bar' : `${count} bars`))
  const known = GRID_STEPS.find((one) => one === named) as GridStep | undefined
  if (!known) return 'none'
  return { step: known, triplet: step[2] !== undefined }
}

/** What the grid's row says for what is typed: the name alone says the grid, a step or a switch sets it. */
export function gridAnswer(query: string, time: PaletteTime, set: (grid: FieldGrid) => void): TypedAnswer | null {
  const typed = typedGrid(query)
  if (typed === null) return null
  if (time.by !== 'bpm') {
    return { title: 'The field has a grid once the piece is read by BPM: "bpm based" switches it', disabled: true, run: () => {} }
  }
  if (typed === 'bare') {
    return {
      title: `Grid: ${gridLabel(time.grid)}${time.grid.snap ? '' : ', snap off'}. Type a step after it, as 1/16 or 2 bars, or off, to set it`,
      fill: GRID_TYPED,
      run: () => {},
    }
  }
  if (typed === 'none') {
    return { title: `The grid's steps are ${GRID_STEPS.join(', ')}, each with "t" after it for triplets`, disabled: true, run: () => {} }
  }
  const next = { ...time.grid, ...typed }
  const words =
    typed.step !== undefined
      ? `Set the grid to ${gridLabel(next)}`
      : typed.snap !== undefined
        ? `Switch the snap ${typed.snap ? 'on' : 'off'}`
        : `Switch the grid's triplets ${typed.triplet ? 'on' : 'off'}`
  return { title: words, run: () => set(next) }
}

/** The shortcuts that are about the grid: nothing to do while the piece is read by time. */
const NEEDS_GRID: ReadonlySet<string> = new Set(['grid.narrow', 'grid.widen', 'grid.triplet', 'grid.snap'])

/**
 * The commands of Find (`command-palette.tsx`): the shortcuts, then the
 * settings that are a choice among a few, each as a row of its own. The list
 * is built once and each row calls whatever the page handed over last, so
 * typing in the list does not build it again.
 */
export function usePaletteCommands(actions: PaletteActions): PaletteCommand[] {
  const latest = useRef(actions)
  latest.current = actions
  const { loopEnabled, strokeSelected, oneStrokeSelected, partSelected, agentBusy, bpm } = actions
  const braced = actions.braced ?? false
  const byTempo = actions.time.by === 'bpm'
  const signature = signatureLabel(actions.time.signature)
  const grid = gridLabel(actions.time.grid)
  const snap = actions.time.grid.snap
  const click = actions.click
  const stations = actions.onStation !== undefined
  const soundInHand = actions.soundInHand !== null
  const activeChannel = actions.activeChannel ?? null
  const channels = actions.channels === undefined ? null : channelsKey(actions.channels)
  // What the desks' rows are made of, as one value to compare.
  const desk = actions.desk === undefined ? null : JSON.stringify([actions.desk.state.desk, actions.desk.state.last ?? null, actions.desk.state.last === undefined])

  return useMemo(() => {
    const now = () => latest.current
    const shortcuts = shortcutCommands((action) => now().onShortcut(action)).map((command) =>
      // Quantize needs both: a stroke to put, and a grid to put it on.
      command.id === 'stroke.quantize'
        ? { ...command, disabled: !strokeSelected || !byTempo }
        : NEEDS_STROKE.has(command.id)
          ? { ...command, disabled: !strokeSelected }
          : command.id === 'stroke.crop'
            ? { ...command, disabled: !partSelected }
            : NEEDS_GRID.has(command.id)
              ? { ...command, disabled: !byTempo }
              : command,
    )
    const settings: PaletteCommand[] = [
      ...SCHEMES.map(({ scheme, label }) => ({
        id: `scheme.${scheme}`,
        title: `Theme: ${label.toLowerCase()}`,
        group: 'Colour scheme',
        words: 'colors',
        run: () => now().onScheme(scheme),
      })),
      ...PLATE_LOOKS.map(({ look, label }) => ({
        id: `plates.${look}`,
        title: `Effects and instruments: ${label.toLowerCase()}`,
        group: 'Look',
        words: look === 'studio' ? 'plates pedals stomp boxes 3d photo real knobs' : 'plates pedals stomp boxes minimal plain 2d',
        run: () => now().onPlateLook(look),
      })),
      {
        // The tempo's place while the piece is read by time: its row says it, and "tempo 96" typed in the field sets it.
        id: 'tempo.set',
        title: `Tempo: ${bpmLabel(bpm)} bpm`,
        group: 'Piece',
        words: 'bpm speed slower faster set beats minute',
        fill: TEMPO_TYPED,
        typed: (query: string) => tempoAnswer(query, bpm, (next) => now().onTempo(next)),
        run: () => {},
      },
      {
        id: 'time.time',
        title: 'Time based: read the piece in seconds',
        group: 'Piece',
        words: 'mode seconds clock free ambient no grid bars off bpm based',
        run: () => now().onTimeBase('time'),
      },
      {
        id: 'time.bpm',
        title: 'BPM based: read the piece in bars and beats, on a grid',
        group: 'Piece',
        words: 'mode tempo bars beats grid snap signature house rhythm time based',
        run: () => now().onTimeBase('bpm'),
      },
      {
        id: 'signature.set',
        title: `Time signature: ${signature}`,
        group: 'Piece',
        words: 'meter metre bar beats 3/4 4/4 6/8 waltz bpm',
        fill: SIGNATURE_TYPED,
        typed: (query: string) => signatureAnswer(query, now().time, (next) => now().onSignature(next)),
        run: () => {},
      },
      {
        id: 'grid.set',
        title: byTempo ? `Grid: ${grid}${snap ? '' : ', snap off'}` : 'Grid: the piece is read by time, and has none',
        group: 'Piece',
        words: 'snap lines step quantize triplets bars sixteenth eighth bpm',
        fill: byTempo ? GRID_TYPED : undefined,
        disabled: !byTempo,
        typed: (query: string) => gridAnswer(query, now().time, (next) => now().onGrid(next)),
        run: () => {},
      },
      {
        id: 'click.toggle',
        title: byTempo ? `Click ${click ? 'off' : 'on'}: a tick on every count while it plays` : 'Click: for a piece read by BPM',
        group: 'Piece',
        words: 'metronome tick count beat in time record bpm',
        disabled: !byTempo,
        run: () => now().onClick(),
      },
      ...VIBES.map((vibe) => ({
        id: `vibe.${vibe.id}`,
        title: `Vibe: ${vibe.name.toLowerCase()}`,
        group: 'Piece',
        words: 'room medium sound',
        run: () => now().onVibe(vibe.id),
      })),
      ...AGE_ROWS.map((rows) => ({
        id: `age.${rows}`,
        title: rows === 0 ? 'Age: never' : `Age: ${rows} ${rows === 1 ? 'row' : 'rows'} a pass`,
        group: 'Piece',
        words: 'off keep sink fade',
        run: () => now().onAge(rows),
      })),
      ...REALIGN_CHOICES.map((choice) => ({
        id: `realign.${choice}`,
        title: `Repeats: ${REALIGN_LABELS[choice].toLowerCase()}`,
        group: 'Piece',
        words: 'realign come round meet phase',
        disabled: !loopEnabled,
        run: () => now().onRealign(choice),
      })),
      // No key: there is no usual one for this. A double-click on the brace does it too.
      {
        id: LOOP_WHOLE_COMMAND.id,
        title: LOOP_WHOLE_COMMAND.title,
        group: LOOP_WHOLE_COMMAND.group,
        words: LOOP_WHOLE_COMMAND.words,
        disabled: !braced,
        run: () => now().onLoopWhole?.(),
      },
      {
        id: 'seed.another',
        title: 'New seed',
        group: 'Piece',
        words: 'reseed another take',
        run: () => now().onReseed(),
      },
      ...Array.from({ length: MAX_STROKE_ROWS }, (_, index) => index + 1).map((rows) => ({
        id: `brush.${rows}`,
        title: `Brush size ${rows}`,
        group: 'Tools',
        words: 'rows stroke height',
        run: () => now().onBrushRows(rows),
      })),
      {
        id: 'panel.export',
        title: 'Show or hide the export panel',
        group: 'Panels',
        words: 'audio file render',
        run: () => now().onExportPanel(),
      },
      {
        id: 'panel.upload',
        title: 'Show or hide Publish in the export panel, where a piece is uploaded',
        group: 'Panels',
        words: 'upload soundcloud cover share',
        run: () => now().onUploadPanel(),
      },
      // The same page, turned to the site's public place: shown, and left open when it already is.
      {
        id: 'panel.publish',
        title: `Show Publish for ${PLACE.name}`,
        group: 'Panels',
        words: 'publish public place piece listen address delete remove take down unpublish',
        run: () => now().onPublishPanel(),
      },
      {
        id: 'panel.agent',
        title: 'Show or hide the agent',
        group: 'Panels',
        words: 'ask chat words',
        run: () => now().onAgent(),
      },
      {
        id: 'agent.stop',
        title: 'Stop the agent',
        group: 'Agent',
        words: 'halt cancel end working',
        disabled: !agentBusy,
        run: () => now().onStopAgent(),
      },
      {
        id: 'focus.toggle',
        title: 'Focus mode on or off',
        group: 'View',
        words: 'field alone hand panes bars hide zen draw',
        keys: 'Shift+F, twice',
        run: () => now().onFocus(),
      },
      {
        id: 'hand.deal',
        title: 'Deal the hand: five other sounds',
        group: 'The hand',
        words: 'focus random lot shuffle next sounds',
        run: () => now().onDeal(),
      },
      {
        id: 'hand.scatter',
        title: 'Scatter the hand onto the field',
        group: 'The hand',
        words: 'focus random lot throw strokes sketch',
        run: () => now().onScatter(),
      },
      {
        id: 'hand.new',
        title: 'New sound in the hand',
        group: 'The hand',
        words: 'focus generate make seed fresh',
        run: () => now().onNewInHand(),
      },
      {
        id: 'stroke.chords',
        title: 'Chords of the selected stroke',
        group: 'Editing',
        words: 'chord chords progression pattern harmony change turns passes random menu right click options',
        disabled: !strokeSelected,
        run: () => now().onStrokeChords(),
      },
      // The Way part of the stroke's menu: the way is one stroke's, so it is offered with exactly one selected.
      {
        id: 'stroke.way',
        title: 'Way the selected stroke is played',
        group: 'Editing',
        words: 'way ways of playing play notes passes different pattern arpeggio order turn rising rests generator none another how far holds menu right click',
        disabled: !oneStrokeSelected,
        run: () => now().onStrokeWay(),
      },
      // Stay of the stroke's menu, on the pass that sounds: the cells of its passes, to keep another, are in the menu.
      {
        id: 'stroke.stay',
        title: 'Stay: keep the selected stroke on the pass that sounds, or let it move',
        group: 'Editing',
        words: 'stay keep hold pass passes listen same every time move again chance chord',
        disabled: !strokeSelected,
        run: () => now().onStrokeStay(),
      },
      // The two rows of a sound's menu, for the sound in hand: the selected stroke's, or else the brush's. No key for either.
      {
        id: 'sound.clean',
        title: `${CLEAN_AUDIO}: cut the sudden loud parts out of the sound in hand`,
        group: 'Sounds',
        words: 'cleaner scissors remove noise cough knock door click pop bang window copy sample stroke right click menu',
        disabled: !soundInHand,
        run: () => now().onSoundWindow('clean'),
      },
      {
        id: 'sound.pull',
        title: `${PULL_INSTRUMENT}: make an instrument of the notes in the sound in hand`,
        group: 'Sounds',
        words: 'create new build sampler hits keys extract recording take sample stroke right click menu',
        disabled: !soundInHand,
        run: () => now().onSoundWindow('pull'),
      },
      {
        id: 'strip.mix',
        title: 'Show the mix in the bottom bar',
        group: 'Panels',
        words: 'mixer faders strips',
        run: () => now().onStripView('mix'),
      },
      {
        id: 'strip.chain',
        title: 'Show the chain in the bottom bar',
        group: 'Panels',
        words: 'effects devices instrument',
        run: () => now().onStripView('chain'),
      },
    ]
    // No key for either.
    const station: PaletteCommand[] = stations
      ? (['control', 'play'] satisfies StationChoice[]).map((choice) => ({
          id: `station.${choice}`,
          title: STATION_COMMANDS[choice].title,
          group: STATION_COMMANDS.group,
          words: STATION_COMMANDS[choice].words,
          run: () => now().onStation?.(choice),
        }))
      : []
    // A page that hands over no channels has no mix to merge in: no rows, not a row that says why not.
    const mix =
      latest.current.channels === undefined
        ? []
        : channelCommands(
            latest.current.channels,
            activeChannel,
            (from, into) => now().onMergeChannels?.(from, into),
            (sampleId) => now().onSplitChannel?.(sampleId),
          )
    const desks = latest.current.desk === undefined ? [] : deskCommands(latest.current.desk, () => now().desk)
    const own = [...settings, ...station, ...mix, ...desks].map((command) => ({
      ...command,
      run: () => {
        if (!now().refused?.(command.id)) command.run()
      },
    }))
    return [...shortcuts, ...own]
    // `channels` stands for the list the rows are made of: the page hands a new one each time it draws.
  }, [loopEnabled, braced, strokeSelected, oneStrokeSelected, partSelected, agentBusy, bpm, byTempo, signature, grid, snap, click, stations, soundInHand, activeChannel, channels, desk])
}
