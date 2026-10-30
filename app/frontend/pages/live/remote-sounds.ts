// The sounds of a station in control mode, a remote: which it may paint with,
// and what its lists are made from.
//
// A remote makes no sound. A stroke painted on it is played by the main
// station, so a remote offers what the main station can play: every sound the
// piece already has, the factory bank, the packs the main station says it has,
// and the account's Library where the main station can play it (the Mac app
// lists none).
//
// A made sound, a take and a file of the local folder are numbered by the
// browser they are in: the first made sound of every browser is 2000000001.
// So a number of that kind in the piece names the main station's sound, and
// in this browser's own lists the same number names another. While the
// station is a remote its own are not offered, and the piece's are listed
// from the piece: the name and the colour its source has, and the kind, the
// length and the waveform of the look the main station sends, once that has
// arrived. Never from this browser's lists.
//
// A variant of a factory sound is in no list. A stroke that plays one stays
// as it is, and a new stroke laid on a remote takes the sound as it is
// listed, whatever Vary is set to: which variant comes next is the main
// station's to say.
//
// Pure: the page hands in the piece's sources, what the main station said of
// itself, its own lists and the looks it has, and reads the answers.

import type { ScoreSource, SoundKind } from '@kieranklaassen/live-mix'

import type { SoundEntry } from '@/agent/host'
import { sampleIdOf, soundMeta } from '@/audio/arrangement-score'
import { FACTORY_SAMPLE_ID_BASE, VARIANT_SAMPLE_ID_BASE } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, isMadeSampleId } from '@/audio/made-sounds'
import { isWayTakeSampleId } from '@/audio/way-takes'
import type { SoundLook } from '@/audio/sound-look'
import { isTakeSampleId } from '@/audio/takes'
import type { RosterStation } from '@/station/roster'

import { fillHand, type HandSound, type HandState } from './focus-hand'
import type { FactorySampleItem } from './sample-browser'
import type { SampleItem } from './sample-library'

/**
 * Why a remote does not offer a sound. `made`, `take` and `local`: it is this
 * station's own, and the piece has none under that number. `variant`: the
 * piece has no stroke on that variant. `pass`: a pass of the way a stroke is
 * played (`stroke-ways.ts`), which is no sound. `pack`: a sound of a pack the main
 * station has not said it has. `library`: the main station cannot play the
 * Library. `unknown`: a factory number this page lists no sound for (a pack
 * that has not arrived here), or a number no kind of sound has.
 */
export type RemoteRefusal = 'made' | 'take' | 'local' | 'variant' | 'pass' | 'pack' | 'library' | 'unknown'

/**
 * Whose a number is. `piece`: the piece's, as a remote's lists have it.
 * `own`: this browser's, for what the station held while it played and still
 * holds as it enters control mode (the brush, the slots of the hand): a made
 * sound, a take or a local file there is its own, whatever the piece has
 * under that number.
 */
export type SoundOf = 'piece' | 'own'

/** Whether a remote may paint with a sound, and which case it is when it may not. */
export type RemotePaint = { ok: true } | { ok: false; why: RemoteRefusal }

/** What the offer is worked out from. */
export interface RemoteOfferInput {
  /** The piece's sources, as the arrangement that follows the main station holds them (`score.sources`). */
  sources: readonly ScoreSource[]
  /** What the main station's `hello` says it can play, as the roster lists it. Null with no main station: the bank and the piece are all there is then. */
  main: Pick<RosterStation, 'packs' | 'library'> | null
  /** This page's own factory sounds: the bank's and, with their `pack`, the packs' that have arrived. */
  factory: readonly FactorySampleItem[]
  /** This page's own Library list. */
  library: readonly SampleItem[]
}

/** What a remote offers, ready to be asked about one sound after another. */
export interface RemoteOffer {
  /** The sounds the piece has by sample id, in the order they were first used: the variants its strokes play among them. */
  readonly piece: ReadonlyMap<number, ScoreSource>
  /** The packs the main station can play, by id. */
  readonly packs: ReadonlySet<string>
  /** Whether the main station can play the Library. */
  readonly library: boolean
  /** This page's own factory sounds by sample id, in the order the page lists them. */
  readonly factory: ReadonlyMap<number, FactorySampleItem>
  /** This page's own Library list. */
  readonly listed: readonly SampleItem[]
}

/** Where a sample id comes from, by the range it is in (`audio/takes.ts` lists them); null for a number in none. */
type Origin = 'local' | 'library' | 'factory' | 'made' | 'take' | 'variant' | 'pass'

function originOf(sampleId: number): Origin | null {
  if (!Number.isSafeInteger(sampleId) || sampleId === 0) return null
  if (sampleId < 0) return 'local'
  if (sampleId < FACTORY_SAMPLE_ID_BASE) return 'library'
  if (sampleId < MADE_SAMPLE_ID_BASE) return 'factory'
  if (isMadeSampleId(sampleId)) return 'made'
  if (isTakeSampleId(sampleId)) return 'take'
  if (isWayTakeSampleId(sampleId)) return 'pass'
  return sampleId >= VARIANT_SAMPLE_ID_BASE ? 'variant' : null
}

/** The offer of a remote, from the piece, the main station and this page's own factory and Library lists. */
export function remoteOffer({ sources, main, factory, library }: RemoteOfferInput): RemoteOffer {
  const piece = new Map<number, ScoreSource>()
  for (const source of sources) {
    const sampleId = sampleIdOf(source.id)
    if (sampleId !== null) piece.set(sampleId, source)
  }
  return {
    piece,
    packs: new Set(main?.packs ?? []),
    library: main?.library ?? false,
    factory: new Map(factory.map((sample) => [sample.id, sample])),
    listed: library,
  }
}

const OFFERED: RemotePaint = { ok: true }

/**
 * Whether a remote may paint with this sound: one the piece has, whatever it
 * is, and else a factory sound or a Library sample the main station can play.
 * A number the station held from before it was a remote is asked about as
 * its `own`.
 */
export function remoteMayPaint(offer: RemoteOffer, soundId: number, of: SoundOf = 'piece'): RemotePaint {
  const origin = originOf(soundId)
  const numberedHere = origin === 'made' || origin === 'take' || origin === 'local'
  if (of === 'own' && numberedHere) return { ok: false, why: origin }
  // A pass of a way is audio a stroke plays, with a source in the piece, and never a sound to paint with.
  if (origin === 'pass') return { ok: false, why: origin }
  if (offer.piece.has(soundId)) return OFFERED
  switch (origin) {
    case 'factory': {
      const own = offer.factory.get(soundId)
      // Which pack a sound is of is known from this page's list alone: one it does not list has not arrived here.
      if (!own) return { ok: false, why: 'unknown' }
      return own.pack === undefined || offer.packs.has(own.pack) ? OFFERED : { ok: false, why: 'pack' }
    }
    case 'library':
      return offer.library ? OFFERED : { ok: false, why: 'library' }
    case null:
      return { ok: false, why: 'unknown' }
    default:
      return { ok: false, why: origin }
  }
}

/**
 * A sound of the piece as a remote lists it. It has what a row of the browser
 * and an entry of the agent's list read (`SampleItem`, and `SoundEntry` but
 * for where it comes from); the kind and the length are left out until they
 * are known.
 */
export interface PieceSampleItem extends SampleItem {
  /** The colour its strokes have on the field; null for one that has none yet. */
  colour: number | null
  /** What the look says it is; left out until the look has arrived. */
  kind?: SoundKind
  /** The look's length, and until that has arrived the one the piece has, where it has one. */
  durationSec?: number
  /** Nothing: how a sound was made is not in the piece. */
  description: string
  /** The look the main station sent of it: its waveform among the rest. Null until it has arrived. */
  look: SoundLook | null
}

/** What the tabs of a remote's browser list. A tab the piece has no sound for is empty: the words for that are the browser's. */
export interface RemoteLists {
  /** This page's own factory sounds that are offered, the very rows it lists. */
  factory: FactorySampleItem[]
  /** The made sounds of the piece. */
  made: PieceSampleItem[]
  /** This page's own Library samples that are offered, and after them the samples of the piece it does not list itself. */
  library: SampleItem[]
  /** The local files of the piece. */
  local: PieceSampleItem[]
  /** The takes of the piece. */
  takes: PieceSampleItem[]
}

function pieceSound(sampleId: number, source: ScoreSource, look: SoundLook | undefined): PieceSampleItem {
  const meta = soundMeta(source)
  const kind = look?.analysis?.kind
  const durationSec = look?.durationSec ?? source.durationSec
  return {
    id: sampleId,
    name: meta.name ?? `Sample ${sampleId}`,
    // A local file's address is its own browser's and is not kept: there is none to give.
    url: source.url ?? '',
    colour: meta.colour ?? null,
    ...(kind === undefined ? {} : { kind }),
    ...(durationSec === undefined ? {} : { durationSec }),
    description: '',
    look: look ?? null,
  }
}

/**
 * The lists of a remote's browser. `looks` is what the main station has said
 * each sound of the piece looks like so far, by sample id (`station/looks.ts`).
 */
export function remoteLists(offer: RemoteOffer, looks: ReadonlyMap<number, SoundLook>): RemoteLists {
  const offered = (sample: SampleItem) => remoteMayPaint(offer, sample.id).ok
  const lists: RemoteLists = {
    factory: [...offer.factory.values()].filter(offered),
    made: [],
    library: offer.listed.filter(offered),
    local: [],
    takes: [],
  }
  const listedHere = new Set(offer.listed.map((sample) => sample.id))
  for (const [sampleId, source] of offer.piece) {
    const origin = originOf(sampleId)
    let list: SampleItem[] | null = null
    if (origin === 'made') list = lists.made
    else if (origin === 'take') list = lists.takes
    else if (origin === 'local') list = lists.local
    // A sample of the account that this page does not list: the Mac app lists none.
    else if (origin === 'library' && !listedHere.has(sampleId)) list = lists.library
    list?.push(pieceSound(sampleId, source, looks.get(sampleId)))
  }
  return lists
}

/** A piece's sound as the agent's list has one. */
function pieceEntry(sound: SampleItem & Partial<PieceSampleItem>, source: SoundEntry['source']): SoundEntry {
  const { id, name, url, kind, durationSec, description } = sound
  return {
    id,
    name,
    url,
    source,
    ...(kind === undefined ? {} : { kind }),
    ...(durationSec === undefined ? {} : { durationSec }),
    ...(description === undefined ? {} : { description }),
  }
}

/** Every sound a remote lists, as Find and the agent's tools read them, in the order of the tabs. */
export function remoteSoundEntries(lists: RemoteLists): SoundEntry[] {
  return [
    ...lists.factory.map((sample): SoundEntry => ({ ...sample, source: 'factory' })),
    ...lists.made.map((sound) => pieceEntry(sound, 'made')),
    ...lists.library.map((sample) => pieceEntry(sample, 'library')),
    ...lists.local.map((sound) => pieceEntry(sound, 'local')),
    ...lists.takes.map((sound) => pieceEntry(sound, 'take')),
  ]
}

/**
 * The sounds a remote's hand is dealt from. As where the station plays, the
 * bank's sounds and the made ones are dealt, each among its kind, and every
 * other is listed with no kind: never dealt, and kept in a slot it was put
 * in. A made sound of the piece has its kind from its look, so it is dealt
 * once that has arrived.
 */
export function remoteHandSounds(lists: RemoteLists): HandSound[] {
  const undealt = ({ id, name, url }: SampleItem): HandSound => ({ id, name, url, kind: null })
  const bank = lists.factory.filter((sample) => sample.pack === undefined)
  const packs = lists.factory.filter((sample) => sample.pack !== undefined)
  return [
    ...bank.map(({ id, name, url, kind, durationSec, description }): HandSound => ({ id, name, url, kind, durationSec, description })),
    ...lists.made.map(({ id, name, url, kind, durationSec }): HandSound => ({
      id,
      name,
      url,
      kind: kind ?? null,
      ...(durationSec === undefined ? {} : { durationSec }),
    })),
    ...[...packs, ...lists.library, ...lists.local, ...lists.takes].map(undealt),
  ]
}

/**
 * The slots of a hand that hold a sound a remote does not offer, and so are
 * to be dealt again. `own` for the hand as it was while the station played,
 * on entering control mode; `piece` for one dealt since from a remote's
 * lists.
 */
export function slotsToDealAgain(ids: readonly (number | null)[], offer: RemoteOffer, of: SoundOf): number[] {
  return ids.flatMap((id, slot) => (id === null || remoteMayPaint(offer, id, of).ok ? [] : [slot]))
}

/**
 * The hand with those slots dealt again from `sounds`: each gets the next
 * sound of its kind, as a slot whose sound was deleted does, and stays empty
 * where there is none. The other slots keep theirs. The hand given is left
 * as it is: it is the station's own, to be had back when it plays again.
 */
export function dealtAgain(state: HandState, slots: readonly number[], sounds: readonly HandSound[]): HandState {
  const ids = state.ids.map((id, slot) => (slots.includes(slot) ? null : id))
  return fillHand({ ...state, ids }, sounds)
}

/**
 * A new stroke as a remote lays it: on its sound as it is listed, with no
 * variant, whatever Vary is set to. The stroke given when it has none.
 */
export function plainStroke<Stroke extends { variant?: number }>(stroke: Stroke): Stroke {
  if (stroke.variant === undefined) return stroke
  const plain = { ...stroke }
  delete plain.variant
  return plain
}
