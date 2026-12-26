// Generating sounds from the browser pane, and the key of the piece as the
// one key its sounds are in: a generated sound is made again when the key
// changes, and a factory sound is rendered and named where the key puts it.
// The tempo of the piece is followed the same way by the factory sounds that
// keep time (a drum loop, a pulse): each is rendered again at the tempo once
// it has stood still a moment, and swapped under its strokes. So is the
// piece's tuning, by the factory sounds and by every made sound that plays
// notes: a change of tuning, or of the root a tuning other than Equal stands
// on, renders each again in it and swaps it under its strokes.
// The page's Generate row calls what the agent's generate_sound tool calls.

import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { chordName, keyChord, type FactorySound, type KeyTuning } from '@kieranklaassen/live-mix/dsp'

import type { AgentHost } from '@/agent/host'
import { followKey, generateAndKeep, type GenerateArguments } from '@/agent/tools/generating'
import { passesMadeAgain } from '@/agent/tools/making'
import { chordKeyName, keyMode } from '@/audio/chords'
import { planarFromSample, renderSound } from '@/audio/factory'
import { factorySample } from '@/audio/factory-sounds'
import { factoryShift, pieceKey, type GeneratedKind } from '@/audio/generated-sounds'
import { madeKeyTuning, renderMadeSound } from '@/audio/made-render'
import type { MadeSound } from '@/audio/made-sounds'
import { EQUAL_TUNINGS, sameTunings, soundTunedAs, type PieceTunings } from '@/audio/own-tuning'
import type { ScaleLock } from '@/audio/play-tools'
import { sameJobTuning, soundJob, soundTempo } from '@/audio/render-jobs'
import { factoryTuning } from '@/audio/sample-loader'
import { DEFAULT_BPM } from '@/audio/tempo'

import { factorySampleItems, factorySoundName, packSampleItems } from './factory-browser'
import type { FactorySampleItem, GenerateControls } from './sample-browser'
import type { SampleItem } from './sample-library'
import { usePackSamples } from './use-pack-sounds'

export interface Generate {
  /** What the browser's Generate row and its generated rows need. */
  controls: GenerateControls
  /** The factory sounds as listed in the key of the piece: the bank's, then the packs' once they have arrived. */
  factoryItems: readonly FactorySampleItem[]
  /** The bank's own sounds among them: the ones that are made ready when the page starts. */
  bankItems: readonly FactorySampleItem[]
  /** How far the factory sounds are moved now, for whoever renders one. */
  shift: () => number
  /**
   * The tempo the factory sounds that keep time are played at now: the
   * piece's, once it has stood still for `TEMPO_SETTLE_MS`.
   */
  tempo: number
  /**
   * A factory sound was rendered at this shift, at this tempo as its job
   * names it (`soundTempo`), and in this tuning as its job carries it (none
   * under Equal): it is rendered again when the key moves on, the tempo
   * where it keeps time, or the tuning.
   */
  noteFactoryRender: (sampleId: number, shift: number, bpm?: number, keyTuning?: KeyTuning) => void
  /** The shift a factory sound's audio was last rendered at, where one was noted. */
  renderedShift: (sampleId: number) => number | undefined
  /** The tempo it was rendered at, as its job named it, where its shift was noted. */
  renderedTempo: (sampleId: number) => number | undefined
  /** The tuning it was rendered in, as its job carried it (none under Equal), where its shift was noted. */
  renderedTuning: (sampleId: number) => KeyTuning | undefined
  /**
   * Resolves once the key, the tempo and the tuning the piece has now have been followed:
   * the tempo has settled, and every sound in use that had to be rendered
   * again for it is under its strokes. What an export, or a tool that has
   * just set the tempo, waits for.
   */
  followed: () => Promise<void>
}

/**
 * How long the tempo has to stand still before the sounds that keep time are
 * rendered at it, in milliseconds, once it is on the move. A tempo dragged in
 * a Link session comes as a run of values a few hundredths apart: each would
 * be a render of every such sound in the piece, wanted for a moment and never
 * heard. A tempo that moves after standing still that long is taken up at
 * once: one typed into Find, one the agent set, the tempo of a piece that
 * was just opened.
 */
export const TEMPO_SETTLE_MS = 300

/**
 * The value once it has settled. A change after `ms` of standing still is
 * taken at once; the changes that follow it closely are waited out, and the
 * last of them is taken when the value has stayed what it is for `ms`.
 */
function useSettled<T>(value: T, ms: number): T {
  const [settled, setSettled] = useState(value)
  const last = useRef(value)
  // On the move: it changed less than `ms` ago. The timer that says it has stopped.
  const moving = useRef<ReturnType<typeof setTimeout> | null>(null)
  useEffect(() => {
    if (Object.is(value, last.current)) return
    last.current = value
    if (moving.current === null) setSettled(value)
    else clearTimeout(moving.current)
    moving.current = setTimeout(() => {
      moving.current = null
      setSettled(last.current)
    }, ms)
  }, [value, ms])
  useEffect(
    () => () => {
      if (moving.current !== null) clearTimeout(moving.current)
    },
    [],
  )
  return settled
}

/**
 * How long `followed` waits at most, in milliseconds: for a tempo that keeps
 * moving (a Link session being dragged) to stand still, and then for the
 * renders at it. A render that never ends (a worker that died) holds an
 * export, or the tool that set the tempo, no longer than this.
 */
export const FOLLOWED_WAIT_MS = 5000

/** Where a factory sound's audio was rendered: the shift, the tempo as its job names it, and the tuning it carries. */
interface Rendered {
  shift: number
  bpm: number | undefined
  tuning?: KeyTuning
}

/**
 * The tuning a factory sound's render is in where the bank is moved `shift`
 * and the piece has the tunings `piece`, as its job carries it: none under Equal, and
 * none for a kit, whose notes are never tuned.
 */
function factoryTuningAt(sampleId: number, shift: number, piece: PieceTunings): KeyTuning | undefined {
  const sample = factorySample(sampleId)
  return sample ? soundJob(sample.sound, shift, undefined, factoryTuning(sample.url, shift, soundTunedAs(piece, sampleId))).keyTuning : undefined
}

/**
 * Renders a factory sound at a shift somewhere other than here: the page's
 * render workers (renders.ts). Left out, or answering with nothing (audio has
 * not started), the sound is rendered on the page's own thread.
 */
export type FactoryRenderer = (
  sound: FactorySound,
  shift: number,
  /** Aborted once the key or the tempo has moved on: a render for the one before that has not started is then not made. */
  signal: AbortSignal,
  /** The tempo of the piece: what a sound that keeps time is played at. */
  bpm: number,
  /** The tuning it is rendered in (`factoryTuning`), none under Equal. */
  keyTuning?: KeyTuning,
) => Promise<PlanarAudio> | null | undefined

/**
 * `host` gives the page as the agent's tools reach it: every read through it
 * is of the page as it is at that moment, so a render that takes a while
 * still acts on what is on screen when it is done.
 */
export function useGenerate(
  scale: ScaleLock,
  madeSounds: readonly MadeSound[],
  host: () => AgentHost | null,
  renderFactory?: FactoryRenderer,
  /** The tempo of the piece. */
  bpm: number = DEFAULT_BPM,
  /** The piece's tuning and the sounds' own. */
  tunings: PieceTunings = EQUAL_TUNINGS,
): Generate {
  const renderFactoryRef = useRef(renderFactory)
  renderFactoryRef.current = renderFactory
  const root = scale.root
  const mode = keyMode(scale)
  const shift = factoryShift(scale)
  const shiftRef = useRef(shift)
  shiftRef.current = shift
  const tempo = useSettled(bpm, TEMPO_SETTLE_MS)
  const tempoRef = useRef(tempo)
  tempoRef.current = tempo
  const bpmRef = useRef(bpm)
  bpmRef.current = bpm
  const tuningsRef = useRef(tunings)
  // The same object for as long as it tunes everything alike: what follows it runs when it changes.
  if (!sameTunings(tuningsRef.current, tunings)) tuningsRef.current = tunings
  const tuned = tuningsRef.current
  // The tunings the made sounds in the engine were last followed to: they were rendered in them.
  const madeTunedAt = useRef<PieceTunings>(tuned)
  // The made sounds that are still in the tunings from before those: a follow cut short, or a render that failed.
  const madeTunedApart = useRef(new Map<number, PieceTunings>())

  const [busy, setBusy] = useState<GeneratedKind | number | null>(null)
  const [error, setError] = useState<string | null>(null)

  const run = useCallback(
    async (mark: GeneratedKind | number, args: GenerateArguments) => {
      const page = host()
      if (!page) return
      setBusy(mark)
      setError(null)
      try {
        await generateAndKeep(page, args)
      } catch (failure) {
        setError(failure instanceof Error ? failure.message : String(failure))
      } finally {
        setBusy(null)
      }
    },
    [host],
  )

  // The sounds whose audio was rendered for a key, a tempo and a tuning: sample id, and where it was rendered.
  const factoryRenders = useRef(new Map<number, Rendered>())

  /**
   * Renders every made sound in the engine that plays notes again in the
   * tuning the piece has now, where that is not the one it was rendered in,
   * and swaps it under its strokes, with the passes of it that strokes play
   * a way. A generated sound that following the key has just made again was
   * rendered in that tuning already (`before` is what each sound was before
   * then). Stops when the tuning moves on meanwhile: the next change in line
   * follows each sound from the tuning it was left in.
   */
  const followTuning = useCallback(async (page: AgentHost, before: ReadonlyMap<number, MadeSound | undefined>) => {
    const was = madeTunedAt.current
    const apart = madeTunedApart.current
    const now = tuningsRef.current
    if (sameTunings(was, now) && apart.size === 0) return
    const movedOn = () => !sameTunings(tuningsRef.current, now)
    for (const { sampleId } of page.made.snapshot.sounds) {
      if (movedOn()) return
      // Read again each time: an earlier render took a while, and the list may have changed under it.
      const recipe = page.made.sound(sampleId)
      const engine = page.engine()
      if (!recipe || !engine?.sample(sampleId)) continue
      // Made again by following the key, so in this tuning already.
      if (recipe !== before.get(sampleId)) {
        apart.set(sampleId, now)
        continue
      }
      const at = apart.get(sampleId) ?? was
      const keyTuning = madeKeyTuning(recipe, soundTunedAs(now, sampleId))
      if (sameJobTuning(madeKeyTuning(recipe, soundTunedAs(at, sampleId)), keyTuning)) continue
      // One that plays another sound's audio plays it as it is loaded now.
      const from = recipe.source === null ? undefined : engine.sample(recipe.source)
      if (recipe.source !== null && !from) continue
      const source = from && planarFromSample(from.buffer)
      let audio: PlanarAudio
      try {
        // Off the page's thread where the page can, and kept; here, in the tuning, where it cannot.
        audio = await (page.renderMade?.(recipe, source) ??
          renderMadeSound(recipe, { ...page.renderContext(), source, keyTuning }))
      } catch {
        // A render that fails leaves the sound as it was, and the next follow tries it again.
        apart.set(sampleId, at)
        continue
      }
      if (movedOn()) return
      // The sound was deleted, or changed, meanwhile: this render is of a sound that is no longer there.
      if (page.made.sound(sampleId) !== recipe) continue
      await page.adoptSample(sampleId, audio, true)
      apart.set(sampleId, now)
      await passesMadeAgain(page, sampleId, audio)
    }
    madeTunedAt.current = now
    // Only the sounds still there, and still in another tuning, stay apart.
    const there = new Set(page.made.snapshot.sounds.map(({ sampleId }) => sampleId))
    for (const [sampleId, at] of apart) if (!there.has(sampleId) || sameTunings(at, now)) apart.delete(sampleId)
  }, [])
  // One change of key or tempo is followed at a time, in the order the changes came.
  const following = useRef<Promise<void>>(Promise.resolve())
  // What stops the wait for the renders of the key and tempo being followed now.
  const followed = useRef<AbortController | null>(null)
  const follow = useCallback(() => {
    following.current = following.current
      .then(async () => {
        const page = host()
        if (!page) return
        const before = new Map(page.made.snapshot.sounds.map(({ sampleId }) => [sampleId, page.made.sound(sampleId)]))
        await followKey(page)
        // Strokes painted with a factory sound go by its name in the key of the piece.
        for (const item of factorySampleItems(shiftRef.current, bpmRef.current)) {
          page.arrangement.soundRenamed(item.id, item.name)
        }
        // Of the packs' thousands only the ones the piece uses have strokes to rename.
        for (const { sampleId } of page.arrangement.snapshot.sounds) {
          const sound = factorySample(sampleId)?.sound
          if (sound?.pack) page.arrangement.soundRenamed(sampleId, factorySoundName(sound, shiftRef.current))
        }
        // Renders for this key are no longer waited for once the key moves on: the next change in line asks for its own.
        const key = new AbortController()
        followed.current = key
        try {
          // Where there are render workers, every sound that has to follow starts rendering now, side by side.
          const ahead = new Map<number, Promise<PlanarAudio>>()
          const started = shiftRef.current
          const startedAt = tempoRef.current
          const tunedIn = tuningsRef.current
          const movedOn = () =>
            shiftRef.current !== started ||
            tempoRef.current !== startedAt ||
            !sameTunings(tuningsRef.current, tunedIn)
          const tuningOf = (sampleId: number) => factoryTuningAt(sampleId, started, tunedIn)
          // A sound with no beat to it is in the same place at every tempo, so only the key and the tuning move it.
          const behind = (sampleId: number, sound: FactorySound, renderedAt: Rendered) =>
            renderedAt.shift !== started ||
            renderedAt.bpm !== soundTempo(sound, startedAt) ||
            !sameJobTuning(renderedAt.tuning, tuningOf(sampleId))
          for (const [sampleId, renderedAt] of factoryRenders.current) {
            const sound = factorySample(sampleId)?.sound
            if (!sound || !behind(sampleId, sound, renderedAt) || !page.engine()?.sample(sampleId)) continue
            const rendering = renderFactoryRef.current?.(sound, started, key.signal, startedAt, tuningOf(sampleId))
            if (!rendering) continue
            // One that is given up on below (the key or the tempo moved again) fails or lands unheard.
            rendering.catch(() => {})
            ahead.set(sampleId, rendering)
          }
          for (const [sampleId, renderedAt] of [...factoryRenders.current]) {
            // The key or the tempo moved on between two sounds: the next change in line renders the rest there.
            if (movedOn()) break
            const engine = page.engine()
            const sound = factorySample(sampleId)?.sound
            if (!sound || !behind(sampleId, sound, renderedAt) || !engine?.sample(sampleId)) continue
            const keyTuning = tuningOf(sampleId)
            const audio = await (ahead.get(sampleId) ??
              renderFactoryRef.current?.(sound, started, key.signal, startedAt, keyTuning) ??
              renderSound(sound, page.renderContext(), started, startedAt, keyTuning))
            // It moved on while this rendered: the next change in line renders it there.
            if (movedOn()) break
            await page.adoptSample(sampleId, audio, true)
            factoryRenders.current.set(sampleId, { shift: started, bpm: soundTempo(sound, startedAt), tuning: keyTuning })
          }
        } finally {
          key.abort()
        }
        // The made sounds that play notes follow the tuning, or the root under a tuning, as the generated ones follow
        // the key: once the factory sounds have, so one that plays a factory sound's audio plays it as it is now.
        await followTuning(page, before)
      })
      // A render that fails leaves the sound as it was; the next key change tries again.
      .catch(() => {})
  }, [host, followTuning])
  useEffect(() => {
    // The key, the tempo or the tuning moved: whatever is still rendering for the one before is not waited for.
    followed.current?.abort()
    follow()
  }, [root, mode, tempo, tuned, follow])

  const controls = useMemo<GenerateControls>(() => {
    const key = pieceKey({ root, scale: scale.scale })
    return {
      keyName: chordKeyName({ root, scale: scale.scale }),
      chords: Array.from({ length: 7 }, (_, degree) => chordName(keyChord(key, degree))),
      busy,
      error,
      onGenerate: (kind, chord) =>
        void run(kind, {
          kind,
          chord: chord === null ? undefined : chord + 1,
          brush: true,
          audition: true,
        }),
      generated: new Set(
        madeSounds.filter((sound) => sound.generated).map((sound) => sound.sampleId),
      ),
      onAnother: (sample: SampleItem) => void run(sample.id, { soundId: sample.id, audition: true }),
    }
  }, [root, scale.scale, busy, error, run, madeSounds])

  const packs = usePackSamples()
  // At the tempo the piece has, not the one its sounds were last rendered at: a stroke painted now is as long as the sound is about to be.
  const bankItems = useMemo(() => factorySampleItems(shift, bpm), [shift, bpm])
  const factoryItems = useMemo(
    () => (packs.length === 0 ? bankItems : [...bankItems, ...packSampleItems(packs, shift)]),
    [bankItems, packs, shift],
  )

  return {
    controls,
    factoryItems,
    bankItems,
    shift: useCallback(() => shiftRef.current, []),
    tempo,
    renderedShift: useCallback((sampleId: number) => factoryRenders.current.get(sampleId)?.shift, []),
    renderedTempo: useCallback((sampleId: number) => factoryRenders.current.get(sampleId)?.bpm, []),
    renderedTuning: useCallback((sampleId: number) => factoryRenders.current.get(sampleId)?.tuning, []),
    followed: useCallback(async () => {
      // The tempo is taken up once it has stood still, and following it is queued a render of the page after that.
      const deadline = Date.now() + FOLLOWED_WAIT_MS
      while (!Object.is(bpmRef.current, tempoRef.current) && Date.now() < deadline) {
        await new Promise((resolve) => setTimeout(resolve, TEMPO_SETTLE_MS / 4))
      }
      // The page is drawn with the settled tempo before following it is queued: let that happen.
      await new Promise((resolve) => setTimeout(resolve, 0))
      // One change is followed after another: wait for the last in line, and for any that joined meanwhile.
      const inLine = async () => {
        let line: Promise<void>
        do {
          line = following.current
          await line
        } while (line !== following.current)
      }
      // A render that never ends is not waited for past the deadline: whoever waits goes on with the piece as it is.
      let late: ReturnType<typeof setTimeout> | undefined
      const givenUp = new Promise<void>((resolve) => {
        late = setTimeout(resolve, Math.max(0, deadline - Date.now()))
      })
      await Promise.race([inLine(), givenUp])
      clearTimeout(late)
    }, []),
    noteFactoryRender: useCallback(
      (sampleId: number, renderedAt: number, renderedBpm?: number, renderedTuning?: KeyTuning) => {
        factoryRenders.current.set(sampleId, { shift: renderedAt, bpm: renderedBpm, tuning: renderedTuning })
        const sound = factorySample(sampleId)?.sound
        // The key, the tempo or the tuning moved on while it rendered, and the change was followed before this sound
        // was there to follow it.
        if (
          renderedAt !== shiftRef.current ||
          (sound && renderedBpm !== soundTempo(sound, tempoRef.current)) ||
          (sound && !sameJobTuning(renderedTuning, factoryTuningAt(sampleId, shiftRef.current, tuningsRef.current)))
        ) {
          follow()
        }
      },
      [follow],
    ),
  }
}
