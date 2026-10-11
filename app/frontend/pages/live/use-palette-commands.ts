import { useMemo, useRef } from 'react'

import type { PlateLook } from '@kieranklaassen/live-mix/react'

import { REALIGN_CHOICES, REALIGN_LABELS, type Realign } from '@/audio/realign'
import { MAX_BPM, MIN_BPM, bpmLabel, clampBpm } from '@/audio/tempo'
import { VIBES } from '@/audio/vibes'
import { PLACE } from '@/lib/place'
import type { StationChoice } from '@/station/station-storage'

import type { ShortcutAction } from './keymap'
import { shortcutCommands, type PaletteCommand, type TypedAnswer } from './palette'
import { PLATE_LOOKS } from './plate-look'
import { SCHEMES, type Scheme } from './scheme-switch'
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
  /** The piece's tempo, in beats a minute, and what sets it: the tempo has no control on the page, so Find is where a person sets it. */
  bpm: number
  onTempo: (bpm: number) => void
  /** The loop is on: played through once there is nothing to come round to, and Realign is locked. */
  loopEnabled: boolean
  /** A stroke is selected: muting, reversing, copying and cutting are about it. */
  strokeSelected: boolean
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
const NEEDS_STROKE: ReadonlySet<string> = new Set(['stroke.mute', 'stroke.reverse', 'stroke.copy', 'stroke.cut'])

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

/**
 * The commands of Find (`command-palette.tsx`): the shortcuts, then the
 * settings that are a choice among a few, each as a row of its own. The list
 * is built once and each row calls whatever the page handed over last, so
 * typing in the list does not build it again.
 */
export function usePaletteCommands(actions: PaletteActions): PaletteCommand[] {
  const latest = useRef(actions)
  latest.current = actions
  const { loopEnabled, strokeSelected, agentBusy, bpm } = actions
  const stations = actions.onStation !== undefined
  const activeChannel = actions.activeChannel ?? null
  const channels = actions.channels === undefined ? null : channelsKey(actions.channels)

  return useMemo(() => {
    const now = () => latest.current
    const shortcuts = shortcutCommands((action) => now().onShortcut(action)).map((command) =>
      NEEDS_STROKE.has(command.id) ? { ...command, disabled: !strokeSelected } : command,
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
        // The tempo's only place: its row says it, and "tempo 96" typed in the field sets it.
        id: 'tempo.set',
        title: `Tempo: ${bpmLabel(bpm)} bpm`,
        group: 'Piece',
        words: 'bpm speed slower faster set beats minute',
        fill: TEMPO_TYPED,
        typed: (query: string) => tempoAnswer(query, bpm, (next) => now().onTempo(next)),
        run: () => {},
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
        title: rows === 0 ? 'Age: keep the strokes' : `Age: ${rows} ${rows === 1 ? 'row' : 'rows'} a pass`,
        group: 'Piece',
        words: 'off sink fade',
        run: () => now().onAge(rows),
      })),
      ...REALIGN_CHOICES.map((choice) => ({
        id: `realign.${choice}`,
        title: `Realign: ${REALIGN_LABELS[choice].toLowerCase()}`,
        group: 'Piece',
        words: 'come round meet phase',
        disabled: !loopEnabled,
        run: () => now().onRealign(choice),
      })),
      {
        id: 'seed.another',
        title: 'Reseed',
        group: 'Piece',
        words: 'seed another take',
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
    // No key for either: Live has none for this.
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
    const own = [...settings, ...station, ...mix].map((command) => ({
      ...command,
      run: () => {
        if (!now().refused?.(command.id)) command.run()
      },
    }))
    return [...shortcuts, ...own]
    // `channels` stands for the list the rows are made of: the page hands a new one each time it draws.
  }, [loopEnabled, strokeSelected, agentBusy, bpm, stations, activeChannel, channels])
}
