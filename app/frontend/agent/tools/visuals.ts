// The piece's visuals: pictures that follow the music (live-mix's `./visuals`). A
// visual is drawn in the Visuals section of the timeline, for the whole piece
// or for a stretch of it, or linked to a stroke; they are counted from the
// first from 1, so "visual 2" is the second in the list of the browser's
// Visuals tab. Every edit is the model's own, written to the arrangement as
// one undo step. What is shown of them (the tab, the section, the picture
// filling the window, the visual that is picked, whether the picture follows
// the performance) is the page's, and no step.

import { BEATS_PER_BAR, BEAT_SEC, LOOP_LENGTH_SEC, MAX_FIELD_BEATS } from '@/audio/tempo'
import { ladderOf, trackSound } from '@/pages/live/perform'
import { BEHIND_LEAST } from '@/pages/live/visual-behind'
import { performPicture, pictureWords } from '@/pages/live/perform-picture'
import type { SampleRegion } from '@/pages/live/timeline-model'
import {
  freeLookName,
  freshLookOf,
  freshLooks,
  namedLook,
  randomLook,
  savedLookOf,
  visualLookKey,
  withRandomLook,
  wornBy,
  type MadeVisualLook,
} from '@/pages/live/visual-looks'
import {
  addVisual,
  drawOrder,
  isVisualKind,
  isVisualSource,
  linkVisual,
  loadPresetWords,
  loadVisualPresets,
  LOOK_NAME_MAX,
  lookWords,
  paints,
  paintsWholePiece,
  placeVisual,
  presetName,
  removeVisual,
  sameVisualSet,
  setVisualGrain,
  setVisualKind,
  setVisualKnob,
  setVisualPalette,
  setVisualPreset,
  setVisualVariation,
  STYLE_KNOBS,
  type Visual,
  VISUAL_BENDS,
  VISUAL_FIRST_BEATS,
  VISUAL_GROUPS,
  VISUAL_LANES,
  VISUAL_MAX,
  VISUAL_PALETTES,
  VISUAL_SHORTEST_BEATS,
  VISUAL_SOURCES,
  VISUAL_STYLES,
  visualById,
  visualByNumber,
  visualKindName,
  type VisualKnobSpec,
  visualLabel,
  type VisualLook,
  visualLook,
  visualNumber,
  type VisualPlace,
  type VisualPreset,
  type VisualPresetWords,
  type VisualSet,
  type VisualSource,
  visualStyle,
  type VisualStyle,
} from '@kieranklaassen/live-mix/visuals'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, integer, list, number, object, round, string, type AgentTool } from '../tool'
import { percent, standingOf } from './perform'
import { describePedals, visualPedalTools } from './visual-pedals'

// Reading -------------------------------------------------------------------------

/** What the answers say where the browser cannot draw the picture. */
export const VISUALS_NOT_DRAWN =
  'This browser has no WebGL 2, so no picture is drawn here. The visuals can still be edited, and they are kept with the piece: a browser that has it draws them.'

/** How long the piece is, in beats. Read when a tool runs: the tempo and the bars are the piece's own. */
function pieceBeats(): number {
  return round(LOOP_LENGTH_SEC / BEAT_SEC, 3)
}

const groupNames = new Map<string, string>(VISUAL_GROUPS.map((group) => [group.id, group.name]))

const variationLetter = (variation: 0 | 1): 'a' | 'b' => (variation === 1 ? 'b' : 'a')

/** Where a visual is, as a tool tells it: on a stroke, over the whole piece, or on a stretch of the section. */
function describePlace(visual: Visual, strokes: ReadonlyMap<string, SampleRegion>) {
  if (visual.stroke !== null) {
    const stroke = strokes.get(visual.stroke)
    // A link to a stroke that is not on the field shows nothing: said, so that it is not taken for one that does.
    return stroke ? { stroke: visual.stroke, sound: stroke.name } : { stroke: visual.stroke, gone: true }
  }
  const row = visual.lane + 1
  if (visual.beats === null) return { wholePiece: true, row }
  return {
    row,
    startBeat: round(visual.beat),
    lengthBeats: round(visual.beats),
    startBar: Math.floor((visual.beat + 1e-7) / BEATS_PER_BAR) + 1,
  }
}

/** What a visual is drawn in that is no preset's: by its id where it was saved, or made in this visit. */
function describeLook(host: AgentHost, visual: Visual) {
  const { look } = wornBy(visual)
  if (!look) return {}
  const saved = savedLookOf(host.made.snapshot.looks, visual.kind, look)
  const made = saved ? null : freshLookOf(freshLooks().getSnapshot(), visual.kind, look)
  const id = saved?.id ?? made?.id
  return { look: { name: look.called ?? 'a look of its own', ...(id === undefined ? {} : { id }), saved: saved !== null, what: lookWords(look.world) } }
}

function describeVisual(
  host: AgentHost,
  visual: Visual,
  index: number,
  strokes: ReadonlyMap<string, SampleRegion>,
  selectedId: string | null,
) {
  const style = visualStyle(visual.kind)
  const knobs: Record<string, { value: number; follows?: VisualSource }> = {}
  for (const [id, knob] of Object.entries(visual.knobs)) {
    knobs[id] = knob.follows === null ? { value: knob.value } : { value: knob.value, follows: knob.follows }
  }
  return {
    visual: index + 1,
    kind: visual.kind,
    name: visualKindName(visual.kind),
    ...(style ? { variation: variationLetter(visual.variation), variationName: style.variations[visual.variation] } : {}),
    // The world a style is drawn in (list_visual_presets); left out, it is as it draws itself.
    ...(style && visual.preset !== undefined && visual.world === undefined ? { preset: visual.preset, presetName: presetName(visual.preset) } : {}),
    // Or the look it is drawn in, which is no preset's: one made by chance, or one the person saved (list_visual_looks).
    ...(style ? describeLook(host, visual) : {}),
    where: describePlace(visual, strokes),
    knobs,
    ...(visual.id === selectedId ? { selected: true } : {}),
    // A kind from a later build: kept as it came, and drawn by a build that has it.
    ...(isVisualKind(visual.kind) ? {} : { unknown: true }),
  }
}

/**
 * What the person has up of the visuals: the browser's tab, the section in the timeline, the picture filling the
 * window, the picture in a window of its own, the Sync view, and whether the picture follows the performance.
 */
function describeShown(host: AgentHost) {
  const state = host.state()
  return {
    tab: state.browserShown && state.browser.mode === 'visuals',
    section: state.visuals.section,
    full: state.visuals.full,
    screen: state.visuals.screen,
    sync: state.visuals.sync,
    perform: state.visuals.perform,
    behind: state.visuals.behind.on,
    behindStays: state.visuals.behind.stays,
    behindStrength: state.visuals.behind.strength,
  }
}

/** Said of the performance in the picture where it moves nothing, for each reason it can have. */
export const PERFORM_OFF =
  'The picture does not follow the performance (the Follow cell is off): it is drawn as its visuals alone make it. show_visuals with perform true has it follow again.'
export const PERFORM_AT_REST = 'Nothing in the performance moves the picture: it is as the piece has it.'
/** Said where the piece is thinned out and has visuals that do not leave with the others. */
export const PERFORM_NOT_COUNTED =
  'Visuals linked to a stroke or drawn for a stretch are not in the count: a linked one shows only while its sound does, and each is dimmer and further off like the rest.'

/**
 * What the performance is doing to the picture (`pages/live/perform-picture.ts`). It is where the picture is
 * heading, worked out from where the performance stands: the same with a picture painted or none, and on a remote
 * it is the main station's performance.
 */
export function describePerformed(host: AgentHost) {
  const { state } = standingOf(host)
  const { visuals, sounds } = host.arrangement.snapshot
  const picture = performPicture(state, ladderOf(sounds), visuals, host.state().visuals.perform)
  if (!picture.on) return { follows: false, moves: [], note: PERFORM_OFF }
  if (picture.moves.length === 0) return { follows: true, moves: [], note: PERFORM_AT_REST }
  const named = (tracks: readonly string[]) =>
    tracks.map((track) => {
      const soundId = trackSound(track)
      return { soundId, name: sounds.find((sound) => sound.sampleId === soundId)?.name ?? track }
    })
  const tookOut = picture.causes.map((cause) =>
    cause.by === 'energy'
      ? { by: 'the Energy dial' }
      : cause.by === 'scene'
        ? { by: 'a scene', scene: cause.name, sounds: named(cause.tracks) }
        : { by: 'a hand', sounds: named(cause.tracks) },
  )
  const thinned = picture.full < 1
  // The ones that do not show, by number: the last drawn of those that paint for the whole piece.
  const out = drawOrder(visuals)
    .filter(paintsWholePiece)
    .slice(picture.shown)
    .map((visual) => visualNumber(visuals, visual.id))
    .sort((a, b) => a - b)
  const others = visuals.list.some((visual) => paints(visual.kind) && !paintsWholePiece(visual))
  return {
    follows: true,
    moves: picture.moves.map((move) => ({ from: move.from, does: move.does, amount: percent(move.amount) })),
    ...(thinned ? { full: percent(picture.full), wholePiece: picture.whole, showing: picture.shown, out, tookOut } : {}),
    says: pictureWords(picture),
    ...(thinned && others ? { note: PERFORM_NOT_COUNTED } : {}),
  }
}

/** Said with a measure that has nothing to say yet, for each reason it can have. */
const SYNC_OFF = 'The Sync view is off, so nothing is measured: show_visuals with sync true switches it on.'
const SYNC_NOT_HEARING = 'Audio has not started on this page, so there is no sound to measure against: start_audio first.'
const SYNC_NOT_PLAYING = 'The piece does not play: set_transport plays it. Measure after a few seconds in which sounds came in.'
const SYNC_NOTHING_CAME_IN = 'No sound came in during the last seconds: the measure needs strokes that start, not a passage that only holds. Play a part of the piece where sounds come in and ask again.'
const SYNC_NO_PICTURE = 'No picture is painted now: show_visuals with tab, full or screen shows one.'

/** Said when the browser kept a window for the picture from opening. */
const SCREEN_NOT_OPENED =
  'The browser did not let a window open: it does that only on a press of the person\'s own. Ask them to press Screen in the Visuals tab of the browser.'

/**
 * The piece's visuals as a tool answers with them: numbered from the first, with what is shown of them, and with
 * what the performance is doing to the picture while it does anything. A visual that was just added or changed
 * may be one a thinned picture leaves out, and the answer has to say so. Only get_visuals has `performed` always.
 */
export function describeVisuals(host: AgentHost) {
  const set = host.arrangement.snapshot.visuals
  const state = host.state()
  const strokes = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
  const performed = describePerformed(host)
  return {
    palette: set.palette,
    grain: set.grain,
    visuals: set.list.map((visual, index) => describeVisual(host, visual, index, strokes, state.visuals.selectedId)),
    // The effects that lie on the picture as pedals (`visual-pedals.ts`).
    pedals: describePedals(host),
    shown: describeShown(host),
    drawn: state.visuals.drawn,
    ...(state.visuals.drawn ? {} : { note: VISUALS_NOT_DRAWN }),
    ...(performed.moves.length > 0 ? { performed } : {}),
  }
}

/** The visuals in a line of get_state; null while the piece has none, nothing of them is shown and the picture follows the performance. */
export function describeVisualsBriefly(host: AgentHost) {
  const set = host.arrangement.snapshot.visuals
  const { section, full, screen, sync, perform } = host.state().visuals
  if (set.list.length === 0 && set.pedals.length === 0 && !section && !full && !screen && !sync && perform) return null
  // The pedals on the picture are counted once one lies there, the Sync view is named while it is on, and the
  // link to the performance while it is off.
  return {
    count: set.list.length,
    ...(set.pedals.length > 0 ? { pedals: set.pedals.length } : {}),
    palette: set.palette,
    grain: set.grain,
    section,
    full,
    screen,
    ...(sync ? { sync } : {}),
    ...(perform ? {} : { perform }),
  }
}

// Finding -------------------------------------------------------------------------

function need(host: AgentHost, number: number): Visual {
  const set = host.arrangement.snapshot.visuals
  const visual = visualByNumber(set, number)
  if (!visual) {
    const count = set.list.length
    fail(
      count === 0
        ? 'The piece has no visuals yet: add_visual adds one.'
        : `There is no visual ${number}: the piece has ${count === 1 ? 'one visual' : `visuals 1 to ${count}`} (get_visuals).`,
    )
  }
  return visual
}

/** A stroke of the piece, by its id: as the stroke tools find one. */
function findStroke(host: AgentHost, strokeId: string): SampleRegion {
  return (
    host.arrangement.strokes.find((stroke) => stroke.id === strokeId) ??
    fail(`There is no stroke "${strokeId}". Call list_strokes for the ids there are.`)
  )
}

function needKind(kind: string): void {
  if (!isVisualKind(kind)) {
    fail(`There is no style or bend "${kind.slice(0, 40)}". list_visual_styles has the ids there are, such as "${VISUAL_STYLES[0].id}" or "${VISUAL_BENDS[0].id}".`)
  }
}

/**
 * A preset of a style by its id, or null for "none". Refuses one the style does not have, with the ids it has, and
 * any preset for a bend.
 */
async function needPreset(kind: string, id: string): Promise<VisualPreset | null> {
  if (id === 'none') return null
  if (!paints(kind)) fail(`${visualKindName(kind)} is no style of this build and has no presets: leave preset out.`)
  const presets = await presetsOf(kind)
  return (
    presets.find((preset) => preset.id === id) ??
    fail(
      presets.length === 0
        ? `${visualKindName(kind)} has no presets in this build: leave preset out.`
        : `${visualKindName(kind)} has no preset "${id.slice(0, 40)}". It has ${presets.map((preset) => preset.id).join(', ')} (list_visual_presets).`,
    )
  )
}

/** A look of a style by its id: one the person saved, or one made in this visit. Refuses one of another style. */
function needLook(host: AgentHost, kind: string, id: string): VisualLook {
  const entry = host.made.look(id) ?? freshLooks().getSnapshot().find((made) => made.id === id)
  if (!entry) fail(`There is no look "${id.slice(0, 40)}". list_visual_looks has the ids there are.`)
  if (entry.kind !== kind) fail(`The look ${id} is of ${visualKindName(entry.kind)} (${entry.kind}), not of ${visualKindName(kind)}: a look is one style's.`)
  return entry.look
}

/** What a call draws a style in: the preset or the look it names, null for "none", and undefined where it names neither. */
async function needDress(host: AgentHost, kind: string, args: { preset?: string; look?: string }): Promise<VisualPreset | VisualLook | null | undefined> {
  if (args.preset !== undefined && args.look !== undefined) fail('Give preset or look, not both: a visual is drawn in one or the other.')
  if (args.look !== undefined) return needLook(host, kind, args.look)
  return args.preset === undefined ? undefined : needPreset(kind, args.preset)
}

/** The presets of a style, fetched if they are not here yet. */
async function presetsOf(kind: string): Promise<readonly VisualPreset[]> {
  try {
    return await loadVisualPresets(kind)
  } catch {
    return fail(`The presets of ${visualKindName(kind)} could not be fetched: try again in a few seconds.`)
  }
}

/** The visual of that id in a set being edited. */
function inSet(set: VisualSet, id: string): Visual {
  return visualById(set, id) ?? fail('The visual went while it was being changed: get_visuals has the ones there are.')
}

// Placing -------------------------------------------------------------------------

/**
 * A stretch of the piece, in beats: the start as given, the length held to
 * the end of the piece. Refuses a start that leaves no room for the shortest
 * stretch there is. `given` says whether the start is the caller's own.
 */
function stretchOf(start: number, length: number, given: boolean): { beat: number; beats: number } {
  const total = pieceBeats()
  const last = round(total - VISUAL_SHORTEST_BEATS)
  if (start > last + 1e-9) {
    const how = `The piece is ${total} beats long (${round(total / BEATS_PER_BAR, 2)} bars) and beats count from 0 at its start, so a visual starts at beat ${last} or before: the shortest stretch is ${VISUAL_SHORTEST_BEATS} of a beat.`
    fail(
      given
        ? `startBeat ${start} is ${start >= total ? 'at or past the end of the piece' : 'too near the end of the piece'}. ${how}`
        : `The visual starts at beat ${start}, past the end of the piece as it is now: give startBeat too. ${how}`,
    )
  }
  return { beat: start, beats: Math.max(VISUAL_SHORTEST_BEATS, Math.min(length, total - start)) }
}

interface PlaceArgs {
  strokeId?: string
  wholePiece?: boolean
  row?: number
  startBeat?: number
  lengthBeats?: number
}

const inSection = (args: PlaceArgs): boolean => args.row !== undefined || args.startBeat !== undefined || args.lengthBeats !== undefined

const ONE_PLACE =
  'Give strokeId to link the visual to a stroke, or a place in the Visuals section (row, startBeat, lengthBeats), not both: a visual is in one or the other.'

// Knobs ---------------------------------------------------------------------------

interface KnobArgs {
  knob: string
  value?: number
  follows?: VisualSource | 'none'
}

const knobLine = (visual: Visual): string => {
  const ids = Object.keys(visual.knobs)
  return ids.length > 0 ? `it has ${ids.join(', ')}` : 'it has none this build can turn'
}

/** Turns knobs of one visual of a set, one after the other; refuses a knob its kind does not have. */
function turnKnobs(set: VisualSet, id: string, number: number, knobs: readonly KnobArgs[]): VisualSet {
  let next = set
  for (const { knob, value, follows } of knobs) {
    const visual = inSet(next, id)
    // Only a knob the visual itself has: a name every object answers to ("constructor") is no knob.
    if (!Object.prototype.hasOwnProperty.call(visual.knobs, knob)) {
      fail(`${visualKindName(visual.kind)} has no knob "${knob}": ${knobLine(visual)} (list_visual_styles says what each does).`)
    }
    if (value === undefined && follows === undefined) {
      fail(`Each entry of knobs gives value, follows or both: the one for "${knob}" gave neither.`)
    }
    if (follows === 'stroke' && visual.stroke === null) {
      fail(
        `Visual ${number} is not linked to a stroke, so "${knob}" has no stroke to follow: link it with strokeId, in this call or before it, or have the knob follow something else ("mix" is everything together).`,
      )
    }
    next = setVisualKnob(next, id, knob, {
      ...(value !== undefined ? { value } : {}),
      ...(follows !== undefined ? { follows: follows === 'none' || !isVisualSource(follows) ? null : follows } : {}),
    })
  }
  return next
}

// Schemas -------------------------------------------------------------------------

const VISUAL = integer('The visual, by its number in get_visuals: counted from the first from 1.', { minimum: 1, maximum: VISUAL_MAX })
const KIND = string(`A style's id or a bend's, from list_visual_styles: "${VISUAL_STYLES[0].id}", "${VISUAL_BENDS[0].id}".`, { maxLength: 40 })
const VARIATION = choice('Which of a style\'s two variations it is drawn in: a, the first, or b. A bend has none.', ['a', 'b'])
const PRESET = string(
  'A preset of the style, by its id from list_visual_presets: it is then drawn in that world, in the preset\'s own variation and with Size, Glow and Colour where the preset has them. "none" draws it as the style draws itself.',
  { maxLength: 40 },
)
const LOOK = string(
  'A look of the style, by its id from list_visual_looks (one the person saved, or one made by chance in this visit), in place of preset: it is drawn in it, with the variation, Size, Glow and Colour the look has.',
  { maxLength: 80 },
)
const STROKE_ID = string('A stroke id from list_strokes or add_strokes: the visual is linked to it, and shows while that stroke sounds.')
const ROW = integer(`Its row in the Visuals section, 1 at the top to ${VISUAL_LANES}: a visual in a lower row is drawn over the ones above. Left out, a new visual takes the first free row.`, { minimum: 1, maximum: VISUAL_LANES })
const START_BEAT = number('Where its stretch starts, in beats from 0 at the start of the piece (a quarter note is one beat).', { minimum: 0, maximum: MAX_FIELD_BEATS })
const LENGTH_BEATS = number(`How long its stretch is, in beats. Held to the end of the piece; left out for a new stretch, ${VISUAL_FIRST_BEATS} beats.`, { minimum: VISUAL_SHORTEST_BEATS, maximum: MAX_FIELD_BEATS })
const KNOBS = list(
  'Knobs to turn. Each entry names a knob of the visual\'s kind and gives value, follows or both.',
  object(
    {
      knob: string('The knob\'s id: level, size, glow or colour for a style; a bend has its own (list_visual_styles).', { maxLength: 24 }),
      value: number('Where the knob stands, 0 to 1. For a knob that follows something, how far it is moved.', { minimum: 0, maximum: 1 }),
      follows: choice('What moves the knob: a source from list_visual_styles, or "none" for a knob that stays where it stands. "stroke" needs a visual that is linked to one.', [
        ...VISUAL_SOURCES.map((source) => source.id),
        'none',
      ]),
    },
    ['knob'],
  ),
  { maxItems: 8 },
)

const describeKnobSpec = (knob: VisualKnobSpec) => ({
  id: knob.id,
  name: knob.name,
  what: knob.what,
  first: knob.first,
  ...(knob.follows ? { follows: knob.follows } : {}),
})

/** The words of a query, each of which a style must have somewhere to be listed. */
const queryWords = (query: string | undefined): string[] => query?.toLowerCase().match(/[a-z0-9]+/g) ?? []

const hasWords = (words: readonly string[], ...texts: readonly string[]): boolean => {
  const text = texts.join(' ').toLowerCase()
  return words.every((word) => text.includes(word))
}

/** A style by name, as it is listed when none was asked for by its group or its words: the words of all of them are too many to send. */
const nameStyle = (style: VisualStyle) => ({
  id: style.id,
  name: style.name,
  group: groupNames.get(style.group) ?? style.group,
  a: style.variations[0],
  b: style.variations[1],
})

const describeStyle = (style: VisualStyle) => ({ ...nameStyle(style), what: style.what, follows: style.follows })

/** Said where the browser does not keep what is saved. */
const LOOKS_NOT_KEPT = 'This browser is not keeping what is made: a saved look lasts until the page closes.'

/** How many presets one answer lists at most. */
const PRESETS_LISTED = 40

const GROUP_IDS = [...VISUAL_GROUPS.map((group) => group.id), 'bends'] as const

// The tools -----------------------------------------------------------------------

export const visualTools: AgentTool[] = [
  {
    name: 'list_visual_styles',
    title: 'List the visual styles and bends',
    description: `What there is to draw a piece's visuals with. Visuals are pictures that follow the music; the person finds them in the browser's Visuals tab, where the Styles part lists every style in its group and the bends, and a click on a row shows it alone in the picture. A style paints: each has two variations (a and b), presets, which are worlds of its own to be drawn in (list_visual_presets), and the knobs Level, Size, Glow and Colour. A bend (${VISUAL_BENDS.map((bend) => bend.name).join(', ')}) draws nothing itself and works on what was painted before it, with knobs of its own. The answer has the groups, the styles (id, name, group, a and b), the bends with their knobs, the knobs every style has (first is where a knob stands on a new visual), the palettes, the sources a knob can follow, and the limits: how many visuals a piece holds and how many rows the Visuals section has. There are ${VISUAL_STYLES.length} styles. With neither group nor query they are listed by name alone; narrowed, each has what (what the picture is) and follows (what in the music it follows) as well. group lists one group (or "bends" for the bends alone), and query lists the styles that have every one of its words in their name, variations, picture or what they follow ("water night"), as the search field of the Styles part does. An agent cannot see the picture: what and follows are what it picks by. add_visual and update_visual take an id from here as kind.`,
    area: 'strokes',
    input: object({
      group: choice(`Only the styles of this group (${VISUAL_GROUPS.map((group) => `${group.id}: ${group.name}`).join(', ')}), or "bends" for the bends and no styles.`, GROUP_IDS),
      query: string('Words a style must all have, in its name, its variations, what it draws or what it follows: "tunnel", "water night".', { maxLength: 120 }),
    }),
    readOnly: true,
    run: (args: { group?: (typeof GROUP_IDS)[number]; query?: string }) => {
      const words = queryWords(args.query)
      const styles =
        args.group === 'bends'
          ? []
          : VISUAL_STYLES.filter(
              (style) =>
                (args.group === undefined || style.group === args.group) &&
                hasWords(words, style.id, style.name, style.variations[0], style.variations[1], style.what, style.follows),
            )
      // The bends are few: listed whole unless a group of styles was asked for, and narrowed by the words like the styles.
      const bends =
        args.group === undefined || args.group === 'bends'
          ? VISUAL_BENDS.filter((bend) => hasWords(words, bend.id, bend.name, bend.what, ...bend.knobs.map((knob) => `${knob.name} ${knob.what}`)))
          : []
      const narrowed = args.group !== undefined || words.length > 0
      return {
        groups: VISUAL_GROUPS.map((group) => ({
          id: group.id,
          name: group.name,
          styles: VISUAL_STYLES.filter((style) => style.group === group.id).length,
        })),
        styles: styles.map(narrowed ? describeStyle : nameStyle),
        bends: bends.map((bend) => ({ id: bend.id, name: bend.name, what: bend.what, knobs: bend.knobs.map(describeKnobSpec) })),
        styleKnobs: STYLE_KNOBS.map(describeKnobSpec),
        palettes: VISUAL_PALETTES.map((palette) => ({ id: palette.id, name: palette.name })),
        sources: VISUAL_SOURCES.map((source) => ({ id: source.id, name: source.name, what: source.what })),
        limits: { visuals: VISUAL_MAX, rows: VISUAL_LANES, shortestBeats: VISUAL_SHORTEST_BEATS },
        ...(narrowed && styles.length === 0 && bends.length === 0
          ? { note: 'No style or bend has all of that: use fewer words, or another group. With neither, every style is listed by name.' }
          : {}),
      }
    },
  },
  {
    name: 'list_visual_presets',
    title: 'List the presets of the visual styles',
    description: `The presets of the visual styles: each is a whole saved look of one style, a world of its own (another place, light, hour, form), and about ten are there for each of the ${VISUAL_STYLES.length} styles. They are the Preset menu at the foot of the Styles part of the browser's Visuals tab and over the knobs of a visual of the piece, and its search finds them by name. Give kind, a style's id, for all the presets of that style; give query for the presets of every style that have all of its words in their name, what they show or their style ("snow night"), the first ${PRESETS_LISTED} of them with found, how many there are; or give both. Each has kind (the style), preset (the id add_visual and update_visual take), name, variation (a or b, the one it is drawn in) and what is seen in a sentence. An agent cannot see the picture: what is what it picks by. A preset sets the variation, the world and the knobs Size, Glow and Colour; Level stays, and each knob can be turned after it.`,
    area: 'strokes',
    input: object({
      kind: string('Only the presets of this style, by its id from list_visual_styles: "melt".', { maxLength: 40 }),
      query: string('Words a preset must all have, in its name, what it shows or its style: "snow", "pale paper".', { maxLength: 120 }),
    }),
    readOnly: true,
    run: async (args: { kind?: string; query?: string }) => {
      const asked = queryWords(args.query)
      if (args.kind === undefined && asked.length === 0) fail('Give kind (a style\'s id from list_visual_styles), query (words), or both: the presets of every style are too many to list.')
      if (args.kind !== undefined) {
        needKind(args.kind)
        if (!paints(args.kind)) fail(`${visualKindName(args.kind)} is a bend and has no presets.`)
      }
      let all: readonly VisualPresetWords[]
      try {
        all = await loadPresetWords()
      } catch {
        return fail('The presets could not be fetched: try again in a few seconds.')
      }
      const found = all.filter(
        (preset) =>
          (args.kind === undefined || preset.style === args.kind) && hasWords(asked, preset.name, preset.what, preset.style, visualKindName(preset.style)),
      )
      // Those with every word in their name lead, as they do in the search of the Styles part.
      const named = (preset: VisualPresetWords) => (hasWords(asked, preset.name) ? 0 : 1)
      return {
        found: found.length,
        presets: [...found]
          .sort((a, b) => named(a) - named(b))
          .slice(0, PRESETS_LISTED)
          .map((preset) => ({ kind: preset.style, preset: preset.id, name: preset.name, variation: variationLetter(preset.variation), what: preset.what })),
        ...(found.length > PRESETS_LISTED ? { note: `The first ${PRESETS_LISTED} are listed: another word, or kind, narrows it.` } : {}),
        ...(found.length === 0 ? { note: 'No preset has all of that: use fewer words, or another style.' } : {}),
      }
    },
  },
  {
    name: 'get_visuals',
    title: 'Read the piece\'s visuals',
    description: `The visuals of the piece: pictures that follow the music, saved with the piece and undone with it. It is what the In piece part of the browser's Visuals tab lists: palette and grain, which lie over every visual alike, and the visuals numbered from 1 in the order they were added. Each has its kind (a style, which paints, or a bend, which works on what was painted before it), its name, its variation (a or b, styles only), its preset where it is drawn in one (list_visual_presets) or its look where it is drawn in one that is no preset's (list_visual_looks: name, what is seen in a few words, saved, and an id where it was saved or made in this visit), where it is, and its knobs: value is where a knob stands, 0 to 1, and follows is there when something in the music moves it; where it stands then says how far. where is one of three: the stroke it is linked to (it shows while that stroke sounds; a stroke that is removed takes its visual with it, and a stroke that is cut passes it on to its first part), the whole piece in a row of the Visuals section, or a stretch of the section: row, startBeat counted from 0 at the start of the piece, lengthBeats, and startBar counted from 1. The section is a lane under the ruler of the timeline with ${VISUAL_LANES} rows, and a visual in a lower row is drawn over the ones above. selected marks the visual picked in the list; unknown marks a kind this build cannot draw, which is kept as it came. shown says what the person has up: the Visuals tab, the section in the timeline, the picture filling the window, and perform, whether the picture follows the performance (show_visuals). performed is what the performance is doing to the whole picture now, with nothing set up for it: moves has one entry for each thing that is moved, with from (sounds, tone or space), does and amount from 0 to 100, and none for a piece as composed. With fewer sounds in, the picture thins: the visuals drawn for the whole piece leave one after another, the last drawn first and the first never (they are drawn row by row from the top, and within a row as they are numbered, so the one that stays is the first in the top row, not always number 1), and every visual is dimmer, further off and less vivid. A knob that follows Energy is handed the lower of the dial and that fullness, so it drops when a scene or a hand takes sounds out. full is how full the piece stands (0 with one painted sound left), showing of wholePiece says how many of those visuals show, out which of them do not, by number, and tookOut names what took the sounds out (the Energy dial, a scene, a hand). Tone under its middle softens and dims the picture and over it sharpens it, taking the broad light away; Space over its middle rings, the light staying and spreading, and under it dries, cutting the piece's trails short. says is the same in a sentence, as the Follow cell's info has it. It reads where the picture is heading, whether or not one is painted; reset_performance gives the picture back. pedals are the effects that lie on the picture as pedals (lay_pedal), numbered from 1 with the last drawn over the others: each has the effect as the device tools name it (channel, soundId for a sound's, index, deviceId), x and y, where its middle is as shares of the picture, size, its height as a share of the picture's, and turn in degrees; gone marks one whose effect is not in the piece now, which is not drawn. drawn is false where the browser has no WebGL 2: no picture is drawn there, and the visuals can still be edited and are kept.`,
    area: 'strokes',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: async (_args: Record<string, never>, host) => {
      await host.settle()
      return { ...describeVisuals(host), performed: describePerformed(host) }
    },
  },
  {
    name: 'add_visual',
    title: 'Add a visual',
    description: `Adds a visual to the piece: a style or a bend from list_visual_styles, as Add in the Styles part of the browser's Visuals tab does, or a row dragged from there. Where it goes is one of three. With no place given it is drawn for the whole piece, in the first free row of the Visuals section (Add). With row, startBeat and lengthBeats it is drawn for that stretch of the piece (a row dragged onto the section): beats count from 0 at the start of the piece, startBeat alone gives it ${VISUAL_FIRST_BEATS} beats, a length is held to the end of the piece, and the section comes up in the timeline so that its block is seen. With strokeId it is linked to that stroke and shows while the stroke sounds (a row dragged onto a stroke). variation b picks a style's second variation; preset draws a style in one of its worlds (list_visual_presets), in the variation that preset is of, and look in a look the person saved (list_visual_looks); knobs turns knobs in the same step, as update_visual takes them. The new visual is the one picked in the list. One undo step, saved with the piece, which holds up to ${VISUAL_MAX}. Returns its number and the piece's visuals as get_visuals gives them. While sounds are out, a visual added for the whole piece is drawn last and is the first to leave: the answer then says which visuals do not show, as get_visuals does.`,
    area: 'strokes',
    input: object(
      {
        kind: KIND,
        variation: VARIATION,
        preset: PRESET,
        look: LOOK,
        strokeId: STROKE_ID,
        row: ROW,
        startBeat: START_BEAT,
        lengthBeats: LENGTH_BEATS,
        knobs: KNOBS,
      },
      ['kind'],
    ),
    run: async (args: PlaceArgs & { kind: string; variation?: 'a' | 'b'; preset?: string; look?: string; knobs?: KnobArgs[] }, host) => {
      needKind(args.kind)
      if (args.variation === 'b' && !paints(args.kind)) {
        fail(`${visualKindName(args.kind)} is a bend and has no variations: leave variation out.`)
      }
      if (args.strokeId !== undefined && inSection(args)) fail(ONE_PLACE)
      // Fetched before the piece is read: a stroke that goes meanwhile gets nothing.
      const preset = (await needDress(host, args.kind, args)) ?? null
      let place: VisualPlace = {}
      if (args.strokeId !== undefined) {
        place = { stroke: findStroke(host, args.strokeId).id }
      } else if (args.startBeat !== undefined || args.lengthBeats !== undefined) {
        const stretch = stretchOf(args.startBeat ?? 0, args.lengthBeats ?? VISUAL_FIRST_BEATS, true)
        place = { ...(args.row !== undefined ? { lane: args.row - 1 } : {}), ...stretch }
      } else if (args.row !== undefined) {
        place = { lane: args.row - 1 }
      }
      const letter = preset && variationLetter(preset.variation)
      if (letter && args.variation !== undefined && args.variation !== letter) {
        fail(`The ${args.look === undefined ? 'preset' : 'look'} ${args.look ?? args.preset} is of variation ${letter}: leave variation out, or give ${letter}.`)
      }
      const before = host.arrangement.snapshot.visuals
      const edit = addVisual(before, args.kind, place, args.variation === 'b' ? 1 : 0, preset)
      if (!edit.visual) fail(`The piece has its ${VISUAL_MAX} visuals: remove one first (remove_visual).`)
      const { id } = edit.visual
      // The knobs with it, so that undo takes back the visual and what was turned on it together.
      const next = args.knobs ? turnKnobs(edit.set, id, before.list.length + 1, args.knobs) : edit.set
      host.arrangement.setVisuals(next, `Add ${visualLabel(edit.visual)}`)
      host.selectVisual(id)
      // A stretch is seen as a block of the section, so the section comes up; the whole piece and a link need none.
      if (args.startBeat !== undefined || args.lengthBeats !== undefined) host.showVisuals({ section: true })
      await host.settle()
      return { visual: visualNumber(host.arrangement.snapshot.visuals, id), ...describeVisuals(host) }
    },
  },
  {
    name: 'update_visual',
    title: 'Change a visual',
    description: `Changes one visual of the piece, by its number in get_visuals: what its row in the In piece part of the browser's Visuals tab and its block in the Visuals section do. kind gives it another style or bend where it is (its knobs start anew when the new kind has other knobs), variation switches a style between its two variations, and preset draws it in one of its style's worlds (list_visual_presets), in that preset's variation and with Size, Glow and Colour where it has them, before variation and knobs of the same call; "none" draws it as the style draws itself. look draws it in a look instead, one the person saved or one made by chance in this visit (list_visual_looks; randomize_visual makes one). A preset or a look comes off with another kind. knobs turns knobs: value is where a knob stands, 0 to 1, and follows names what moves it, a source from list_visual_styles (the whole mix, its stroke, low, mid or high, a kind of sound, hits, cues, keys, the live input, a dial of the perform deck, the place in the piece), or "none" for a knob that stays where it stands. A knob that follows is moved by its source, and where it stands says how far. Where it is: strokeId links it to a stroke, so it shows while that stroke sounds (Link, or the visual dragged onto a stroke); wholePiece true draws it for the whole piece (Unlink, Whole piece, a double click on its block); row, startBeat and lengthBeats put it on a stretch of the section (its block dragged, or an end of it; the arrow keys): what is left out stays as it is, beats count from 0 at the start of the piece, a length is held to its end, and with a stretch given the section comes up in the timeline. Everything given in one call is one undo step, saved with the piece. Returns the visual's number and the piece's visuals.`,
    area: 'strokes',
    input: object(
      {
        visual: VISUAL,
        kind: KIND,
        variation: VARIATION,
        preset: PRESET,
        look: LOOK,
        knobs: KNOBS,
        strokeId: STROKE_ID,
        wholePiece: boolean('true draws it for the whole piece, in the Visuals section: a linked visual lets go of its stroke. With row, in that row.'),
        row: ROW,
        startBeat: START_BEAT,
        lengthBeats: LENGTH_BEATS,
      },
      ['visual'],
    ),
    run: async (
      args: PlaceArgs & { visual: number; kind?: string; variation?: 'a' | 'b'; preset?: string; look?: string; knobs?: KnobArgs[] },
      host,
    ) => {
      const was = need(host, args.visual)
      const { id } = was
      const whole = args.wholePiece === true
      const stretch = args.startBeat !== undefined || args.lengthBeats !== undefined
      const placed = args.strokeId !== undefined || whole || inSection(args)
      if (args.kind === undefined && args.variation === undefined && args.preset === undefined && args.look === undefined && !args.knobs?.length && !placed) {
        fail('Give something to change: kind, variation, preset, look, knobs, or where it is (strokeId, wholePiece true, or row, startBeat and lengthBeats).')
      }
      if (args.strokeId !== undefined && (whole || inSection(args))) fail(ONE_PLACE)
      if (whole && stretch) fail('Give wholePiece true for the whole piece, or startBeat and lengthBeats for a stretch of it, not both.')

      if (args.kind !== undefined) needKind(args.kind)
      // Fetched before the piece is read: nothing is written over what changed meanwhile.
      const preset = await needDress(host, args.kind ?? was.kind, args)
      const before = host.arrangement.snapshot.visuals
      let next = before
      if (preset && args.kind === undefined && inSet(before, id).kind !== was.kind) {
        fail(`The visual became ${visualKindName(inSet(before, id).kind)} meanwhile, which does not have that preset or look: read it again (get_visuals).`)
      }
      if (args.kind !== undefined) next = setVisualKind(next, id, args.kind)
      if (preset !== undefined) next = setVisualPreset(next, id, preset)
      if (args.variation !== undefined) {
        const { kind } = inSet(next, id)
        if (!paints(kind)) fail(`${visualKindName(kind)} is no style of this build and has no variations: leave variation out, or give it a style as kind.`)
        next = setVisualVariation(next, id, args.variation === 'b' ? 1 : 0)
      }
      // Where it is before its knobs, so that a knob can follow the stroke it is linked to in the same call.
      const lane = args.row !== undefined ? { lane: args.row - 1 } : {}
      if (args.strokeId !== undefined) {
        next = linkVisual(next, id, findStroke(host, args.strokeId).id)
      } else if (whole) {
        next = placeVisual(next, id, { ...lane, beat: 0, beats: null })
      } else if (stretch) {
        // A visual that has a stretch keeps what of it is not given; one that had none starts a new one.
        const start = was.stroke === null && was.beats !== null ? was.beat : 0
        const length = was.stroke === null && was.beats !== null ? was.beats : VISUAL_FIRST_BEATS
        next = placeVisual(next, id, { ...lane, ...stretchOf(args.startBeat ?? start, args.lengthBeats ?? length, args.startBeat !== undefined) })
      } else if (args.row !== undefined) {
        if (was.stroke !== null) {
          fail(`Visual ${args.visual} is linked to a stroke and has no row: give wholePiece true, or startBeat and lengthBeats, to draw it in the Visuals section instead, and row with it.`)
        }
        next = placeVisual(next, id, lane)
      }
      if (args.knobs) next = turnKnobs(next, id, args.visual, args.knobs)

      const now = inSet(next, id)
      const moved = now.stroke !== was.stroke || now.lane !== was.lane || now.beat !== was.beat || now.beats !== was.beats
      const onlyMoved = moved && args.kind === undefined && args.variation === undefined && args.preset === undefined && args.look === undefined && !args.knobs?.length
      const label = onlyMoved ? (args.strokeId !== undefined ? 'Link' : 'Move') : 'Change'
      // One write for all of it: one undo step. A call that leaves the visual as it was writes nothing.
      if (!sameVisualSet(before, next)) host.arrangement.setVisuals(next, `${label} ${visualLabel(now)}`)
      host.selectVisual(id)
      if (stretch) host.showVisuals({ section: true })
      await host.settle()
      return { visual: visualNumber(host.arrangement.snapshot.visuals, id), ...describeVisuals(host) }
    },
  },
  {
    name: 'randomize_visual',
    title: 'Draw a visual in a new look made by chance',
    description: `Makes a new look of a visual's style by chance and draws the visual in it: Randomize over the knobs of a visual in the In piece part of the browser's Visuals tab, and at the foot of Styles for a style that is only looked at. The look is a variation of what the visual is drawn in now (a preset, a saved look, or the style itself): other numbers for its form, other colours, another pace. It is bred from the style's presets and drawn small and looked at before it is put in: one that comes out black, burnt out, flat or like what it came from is made again. Run again it is another variation of the same thing, and not of the last one; a look the person saved is varied itself. Level and the knobs the person turned stay. It takes about a second. One undo step, saved with the piece. The look is kept for this visit (list_visual_looks, justMade), so that one before can be gone back to with update_visual and its id; save_visual_look keeps it for good. An agent cannot see the picture: look.what says it in a few words. Only a style can be randomized, not a bend. Returns the look's id and name, the visual's number and the piece's visuals.`,
    area: 'strokes',
    input: object({ visual: VISUAL }, ['visual']),
    run: async (args: { visual: number }, host) => {
      const was = need(host, args.visual)
      if (!paints(was.kind)) fail(`${visualKindName(was.kind)} is no style of this build: only a style can be randomized.`)
      const saved = host.made.snapshot.looks
      const look = await randomLook(wornBy(was), saved)
      if (!look) return fail('No look could be made: the presets of the style may not have come. Try again in a few seconds.')
      // Made in about a second, in which the visual may have gone or been given another style.
      const set = host.arrangement.snapshot.visuals
      const now = inSet(set, was.id)
      if (now.kind !== was.kind) fail('The visual was given another style while the look was being made: get_visuals has it as it is now.')
      const next = withRandomLook(set, was.id, look, freshLooks().getSnapshot(), host.made.snapshot.looks)
      host.arrangement.setVisuals(next, `Randomize ${visualLabel(now)}`)
      host.selectVisual(was.id)
      await host.settle()
      return { visual: visualNumber(host.arrangement.snapshot.visuals, was.id), look: freshLookOf(freshLooks().getSnapshot(), was.kind, look)?.id, name: look.called, ...describeVisuals(host) }
    },
  },
  {
    name: 'list_visual_looks',
    title: 'List the looks of the visual styles',
    description:
      'The looks of the visual styles that are no preset\'s. saved are the ones the person saved: under Yours in the Styles part of the browser\'s Visuals tab and in the Preset menu of their style. They are kept in this browser, for every piece. justMade are the ones made by chance in this visit that were not saved (randomize_visual, Randomize), the latest last, gone when the page closes. Each has look (the id add_visual and update_visual take as look), kind (its style), name, variation, what (what is seen, in a few words), and starred for a saved one that is (set_starred with "visual-look:<look>"). kind lists those of one style. A piece carries the look of each visual whole, so it opens the same where none of these are.',
    area: 'strokes',
    input: object({ kind: string('Only the looks of this style, by its id from list_visual_styles.', { maxLength: 40 }) }),
    readOnly: true,
    run: (args: { kind?: string }, host) => {
      if (args.kind !== undefined) needKind(args.kind)
      const all = host.made.snapshot.looks
      const { starred } = host.picks.getSnapshot()
      const mine = (entry: { kind: string }) => args.kind === undefined || entry.kind === args.kind
      const line = (id: string, kind: string, name: string, look: VisualLook) => ({
        look: id,
        kind,
        name,
        variation: variationLetter(look.variation),
        what: lookWords(look.world),
      })
      return {
        saved: all.filter(mine).map((made) => ({
          ...line(made.id, made.kind, made.name, made.look),
          ...(starred.has(visualLookKey(made.id)) ? { starred: true } : {}),
        })),
        justMade: freshLooks()
          .getSnapshot()
          .filter((made) => mine(made) && !savedLookOf(all, made.kind, made.look))
          .map((made) => line(made.id, made.kind, made.look.called ?? 'Look', made.look)),
        ...(host.made.saved ? {} : { note: LOOKS_NOT_KEPT }),
      }
    },
  },
  {
    name: 'save_visual_look',
    title: 'Save a visual\'s look as a preset of the person\'s',
    description: `Keeps a visual of the piece as it is drawn now (its world, its variation, Size, Glow and Colour) as a look of its style under a name: Save over its knobs in the In piece part of the browser's Visuals tab. It is then under Yours in Styles and in the Preset menu of the style, for every piece, in this browser. With look in place of visual it keeps one made by chance in this visit (list_visual_looks, justMade). Left out, the name is the look's own. The name of a look of the same style that was saved before puts this one in its place. star true stars it too, as the star beside Save does. A visual that is saved then goes by the name, which is an undo step; the saved look itself is not undone (delete_visual_look). Returns the look as list_visual_looks gives it.`,
    area: 'strokes',
    input: object({
      visual: VISUAL,
      look: string('In place of visual: a look made in this visit, by its id in list_visual_looks (justMade).', { maxLength: 80 }),
      name: string(`What it is called, up to ${LOOK_NAME_MAX} characters. Left out, its own name.`, { maxLength: LOOK_NAME_MAX }),
      star: boolean('Star it as well, so that it leads the list of Styles.'),
    }),
    run: async (args: { visual?: number; look?: string; name?: string; star?: boolean }, host) => {
      if ((args.visual === undefined) === (args.look === undefined)) fail('Give visual (its number in get_visuals) or look (an id from list_visual_looks, justMade), one of them.')
      const all = host.made.snapshot.looks
      let kept: MadeVisualLook
      if (args.look !== undefined) {
        const made = freshLooks().getSnapshot().find((entry) => entry.id === args.look)
        if (!made) {
          return fail(host.made.look(args.look) ? `${args.look} is saved already.` : `There is no look "${args.look.slice(0, 40)}" among those made in this visit (list_visual_looks, justMade).`)
        }
        kept = host.made.saveLook(made.kind, args.name ?? freeLookName(all, made.kind, made.look.called ?? 'Look'), made.look)
      } else {
        const visual = need(host, args.visual!)
        if (!paints(visual.kind)) fail(`${visualKindName(visual.kind)} is no style of this build: only a style has looks.`)
        const worn = wornBy(visual)
        const preset = worn.preset === null ? null : await needPreset(visual.kind, worn.preset)
        const now = inSet(host.arrangement.snapshot.visuals, visual.id)
        if (now.kind !== visual.kind) fail('The visual was given another style meanwhile: get_visuals has it as it is now.')
        const look = visualLook(now, preset) ?? fail('This version does not have the preset the visual is drawn in, so it cannot be saved here.')
        const own = worn.look?.called ?? (worn.preset === null ? `My ${visualKindName(visual.kind)}` : presetName(worn.preset))
        kept = host.made.saveLook(visual.kind, args.name ?? freeLookName(all, visual.kind, own), look)
        const set = host.arrangement.snapshot.visuals
        const next = namedLook(set, visual.id, kept.look)
        if (!sameVisualSet(set, next)) host.arrangement.setVisuals(next, `Save ${visualLabel(now)}`)
      }
      if (args.star) host.picks.setStarred(visualLookKey(kept.id), true)
      await host.settle()
      return {
        look: kept.id,
        kind: kept.kind,
        name: kept.name,
        variation: variationLetter(kept.look.variation),
        what: lookWords(kept.look.world),
        ...(args.star ? { starred: true } : {}),
        ...(host.made.saved ? {} : { note: LOOKS_NOT_KEPT }),
      }
    },
  },
  {
    name: 'delete_visual_look',
    title: 'Delete a saved look of a visual style',
    description:
      'Deletes a look the person saved (save_visual_look, or Save in the browser\'s Visuals tab), with its star: the cross on its row under Yours in Styles. It is gone for good; undo does not bring it back. A visual that is drawn in it keeps it, and so does every piece. The presets a style came with cannot be deleted.',
    area: 'strokes',
    // Gone for good: an agent asks before it runs this, as for every other delete of the made library.
    consequential: true,
    input: object({ look: string('The saved look, by its id in list_visual_looks.', { maxLength: 80 }) }, ['look']),
    run: async (args: { look: string }, host) => {
      const kept = host.made.look(args.look) ?? fail(`There is no saved look "${args.look.slice(0, 40)}". list_visual_looks has the ids there are.`)
      host.made.removeLook(kept.id)
      host.picks.forget(visualLookKey(kept.id))
      await host.settle()
      return { deleted: kept.name, kind: kept.kind, left: host.made.snapshot.looks.length }
    },
  },
  {
    name: 'remove_visual',
    title: 'Remove a visual',
    description:
      'Takes a visual out of the piece: Remove in the In piece part of the browser\'s Visuals tab, or Delete with its block selected in the Visuals section. The visuals after it each count one lower, so the one that was third is then visual 2. With all: true every visual goes; the palette and the grain stay as they are. One undo step. Returns the piece\'s visuals.',
    area: 'strokes',
    input: object({ visual: VISUAL, all: boolean('Remove every visual of the piece.') }),
    run: async (args: { visual?: number; all?: boolean }, host) => {
      if (args.all && args.visual !== undefined) fail('Give visual or all, not both.')
      const set = host.arrangement.snapshot.visuals
      if (args.all) {
        if (set.list.length > 0) host.arrangement.setVisuals({ ...set, list: [] }, 'Remove visuals')
        host.selectVisual(null)
      } else {
        if (args.visual === undefined) fail('Say which visual to remove (visual, its number in get_visuals), or all: true.')
        const visual = need(host, args.visual)
        host.arrangement.setVisuals(removeVisual(set, visual.id), `Remove ${visualLabel(visual)}`)
        if (host.state().visuals.selectedId === visual.id) host.selectVisual(null)
      }
      await host.settle()
      return describeVisuals(host)
    },
  },
  {
    name: 'set_visual_look',
    title: 'Set the palette and grain of the picture',
    description:
      'Sets what lies over every visual of the piece alike: the palette and the grain, the first row of the In piece part of the browser\'s Visuals tab. A visual draws itself in the colours of the sounds; the palette then takes the vividness down and can fold every colour into one family (list_visual_styles has the palettes), and a visual\'s own Colour knob turns its colours before that. grain is how much film grain lies over the picture, 0 to 1. Both are saved with the piece, and one call is one undo step. Returns the piece\'s visuals.',
    area: 'strokes',
    input: object({
      palette: choice('The palette the picture is shown in, by its id.', VISUAL_PALETTES.map((palette) => palette.id)),
      grain: number('How much film grain lies over the picture: 0 is none, 1 the most.', { minimum: 0, maximum: 1 }),
    }),
    run: async (args: { palette?: string; grain?: number }, host) => {
      if (args.palette === undefined && args.grain === undefined) fail('Give palette (an id from list_visual_styles), grain (0 to 1), or both.')
      const before = host.arrangement.snapshot.visuals
      let next = before
      if (args.palette !== undefined) next = setVisualPalette(next, args.palette)
      if (args.grain !== undefined) next = setVisualGrain(next, args.grain)
      if (!sameVisualSet(before, next)) {
        const label = args.palette === undefined ? 'Change grain' : args.grain === undefined ? 'Change palette' : 'Change palette and grain'
        host.arrangement.setVisuals(next, label)
      }
      await host.settle()
      return describeVisuals(host)
    },
  },
  {
    name: 'show_visuals',
    title: 'Show the Visuals tab, section, picture or window',
    description:
      'Changes what the person sees of the visuals, never the piece: nothing here is saved with it, and nothing is an undo step. tab true brings up the browser\'s Visuals tab, with the picture of the piece at its top, and shows the browser if it was put away; tab false goes back to the samples. section shows the Visuals section in the timeline, a lane under the ruler where a visual is drawn for a stretch of the piece, or puts it away (the Section cell; kept in this browser). full has the picture fill the window (the Full cell): the person brings the page back with Escape or a click, and full false does the same. screen true opens the picture of the piece in a window of its own, to put on a second screen or to share in a call (the Screen cell), or brings that window forward; screen false closes the one this page opened. A browser opens a window only on the person\'s own press, so there screen true may open none: the answer then says so in a note, and the person presses Screen. sync switches the Sync view on or off (the Sync cell): it measures how far the picture is behind the sound and draws the two against each other under the picture, and get_visual_sync reads what it measures. perform has the picture follow the performance (the Follow cell; on until switched off, and kept in this browser): with fewer sounds in it thins out, Tone filters it as it does the mix and Space lets its light ring on; perform false draws the picture as its visuals alone make it, whatever is performed. The answer then has performed, as get_visuals does. behind draws the picture behind the strokes of the field, as it would look on a screen behind them (the Behind cell; on until switched off): a preview that is there while the Visuals tab is open, and where a style the person tries shows too. behindStays keeps it there when the tab is put away (Stay), and behindStrength is how strong it is, 0.1 to 1. All three are kept in this browser. select picks a visual by its number in get_visuals, as a click on its row or on its block does, so that the In piece part shows its knobs; 0 picks none. With nothing given it only reads. Returns shown (tab, section, full, screen, sync, perform, behind, behindStays, behindStrength), the number of the visual that is picked, and drawn, which is false where this browser has no WebGL 2 and draws no picture.',
    area: 'strokes',
    input: object({
      tab: boolean('Bring up the Visuals tab of the browser (true), or go back to its samples if that tab is up (false).'),
      section: boolean('Show the Visuals section in the timeline, or put it away.'),
      full: boolean('Have the picture fill the window, or bring the page back.'),
      screen: boolean('Open the picture in a window of its own or bring it forward (true), or close the one this page opened (false).'),
      sync: boolean('Switch the Sync view on, which measures the picture against the sound, or off.'),
      perform: boolean('Have the picture follow the performance (true), or draw it as its visuals alone make it (false).'),
      behind: boolean('Draw the picture behind the strokes of the field, or no longer.'),
      behindStays: boolean('Keep the picture behind the strokes when the Visuals tab is put away (true), or have it there only while the tab is open (false).'),
      behindStrength: number('How strong the picture is behind the strokes.', { minimum: BEHIND_LEAST, maximum: 1 }),
      select: integer('The visual to pick, by its number in get_visuals; 0 picks none.', { minimum: 0, maximum: VISUAL_MAX }),
    }),
    run: async (args: { tab?: boolean; section?: boolean; full?: boolean; screen?: boolean; sync?: boolean; perform?: boolean; behind?: boolean; behindStays?: boolean; behindStrength?: number; select?: number }, host) => {
      // Looked up first: a number that is no visual's changes nothing.
      const picked = args.select === undefined || args.select === 0 ? null : need(host, args.select)
      const state = host.state()
      if (args.tab === true) {
        host.showBrowser({ mode: 'visuals' })
        if (!state.browserShown) host.setBrowserShown(true)
      } else if (args.tab === false && state.browser.mode === 'visuals') {
        host.showBrowser({ mode: 'samples' })
      }
      if (args.section !== undefined || args.full !== undefined || args.sync !== undefined || args.perform !== undefined) {
        host.showVisuals({
          ...(args.section !== undefined ? { section: args.section } : {}),
          ...(args.full !== undefined ? { full: args.full } : {}),
          ...(args.sync !== undefined ? { sync: args.sync } : {}),
          ...(args.perform !== undefined ? { perform: args.perform } : {}),
        })
      }
      if (args.behind !== undefined || args.behindStays !== undefined || args.behindStrength !== undefined) {
        host.showVisuals({
          behind: {
            ...(args.behind !== undefined ? { on: args.behind } : {}),
            ...(args.behindStays !== undefined ? { stays: args.behindStays } : {}),
            ...(args.behindStrength !== undefined ? { strength: args.behindStrength } : {}),
          },
        })
      }
      if (args.select !== undefined) host.selectVisual(picked ? picked.id : null)
      const opened = args.screen === undefined ? true : host.showVisualScreen(args.screen)
      await host.settle()
      const after = host.state().visuals
      const selected = after.selectedId === null ? 0 : visualNumber(host.arrangement.snapshot.visuals, after.selectedId)
      const notes = [...(after.drawn ? [] : [VISUALS_NOT_DRAWN]), ...(opened ? [] : [SCREEN_NOT_OPENED])]
      return {
        shown: describeShown(host),
        ...(args.perform !== undefined ? { performed: describePerformed(host) } : {}),
        ...(selected > 0 ? { selected } : {}),
        drawn: after.drawn,
        ...(notes.length > 0 ? { note: notes.join(' ') } : {}),
      }
    },
  },
  {
    name: 'get_visual_sync',
    title: 'Measure the picture against the sound',
    description:
      'How far the picture of the visuals is behind the sound, measured on this machine as the piece plays: what the Sync view of the browser\'s Visuals tab draws and says (the Sync cell). An agent cannot see the picture or hear the sound; this is how it checks that the two move together. It measures only while the view is on (show_visuals with sync true) and audio runs, over the last spanSec seconds, from where the sound rises and where the others rise: so play a part of the piece where sounds come in, wait a few seconds, then ask. speakersMs is how long the sound takes from the engine to the speakers as far as the browser says, which the picture allows for. piece is what the picture is handed of the strokes at the playhead, held against the sound: it reads a little before the sound, since a frame is worked out for the moment it will be seen. pictures has a line for each picture that is painted now (tab, full, screen), held against the sound too, with afterPiece (how long after the strokes were handed over the picture shows them), seen (when the picture is seen against the sound: piece and afterPiece together and screenMs, what a screen is taken to add, which nothing here can measure), paintedPerSecond and longestMs, the longest it went unpainted. In each line behindMs is how long after the other it moves, in milliseconds, under nothing where it moves first, null where it cannot be told; sure is false where the two did not clearly move together and behindMs is a guess, as with a sound that swells in slowly. seen within about 50 ms either way is with the sound; a picture painted fewer than about fifteen times a second is behind for that alone. A note says why there is nothing to read, where there is not.',
    area: 'strokes',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args: Record<string, never>, host) => {
      const report = host.visualSync()
      const playing = host.state().transport === 'playing'
      const note = !report.on
        ? SYNC_OFF
        : !report.hearing
          ? SYNC_NOT_HEARING
          : report.pictures.length === 0
            ? SYNC_NO_PICTURE
            : report.piece.behindMs === null && report.pictures.every((line) => line.behindMs === null)
              ? playing
                ? SYNC_NOTHING_CAME_IN
                : SYNC_NOT_PLAYING
              : null
      return { ...report, playing, ...(note ? { note } : {}) }
    },
  },
  ...visualPedalTools(describeVisuals),
]
