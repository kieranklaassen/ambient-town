// Generating sounds from the browser pane, and the key of the piece as the
// one key its sounds are in: a generated sound is made again when the key
// changes, and a factory sound is rendered and named where the key puts it.
// The page's Generate row calls what the agent's generate_sound tool calls.

import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { chordName, keyChord, type FactorySound } from '@kieranklaassen/live-mix/dsp'

import type { AgentHost } from '@/agent/host'
import { followKey, generateAndKeep, type GenerateArguments } from '@/agent/tools/generating'
import { chordKeyName, keyMode } from '@/audio/chords'
import { renderSound } from '@/audio/factory'
import { factorySample } from '@/audio/factory-sounds'
import { factoryShift, pieceKey, type GeneratedKind } from '@/audio/generated-sounds'
import type { MadeSound } from '@/audio/made-sounds'
import type { ScaleLock } from '@/audio/play-tools'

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
  /** A factory sound was rendered at this shift: it is rendered again when the key moves on. */
  noteFactoryRender: (sampleId: number, shift: number) => void
  /** The shift a factory sound's audio was last rendered at, where one was noted. */
  renderedShift: (sampleId: number) => number | undefined
}

/**
 * Renders a factory sound at a shift somewhere other than here: the page's
 * render workers (renders.ts). Left out, or answering with nothing (audio has
 * not started), the sound is rendered on the page's own thread.
 */
export type FactoryRenderer = (
  sound: FactorySound,
  shift: number,
  /** Aborted once the key has moved on: a render for the key before that has not started is then not made. */
  signal: AbortSignal,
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
): Generate {
  const renderFactoryRef = useRef(renderFactory)
  renderFactoryRef.current = renderFactory
  const root = scale.root
  const mode = keyMode(scale)
  const shift = factoryShift(scale)
  const shiftRef = useRef(shift)
  shiftRef.current = shift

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

  // The sounds whose audio was rendered for a key: sample id, and the shift it was rendered at.
  const factoryRenders = useRef(new Map<number, number>())
  // One key change is followed at a time, in the order the changes came.
  const following = useRef<Promise<void>>(Promise.resolve())
  // What stops the wait for the renders of the key being followed now.
  const followed = useRef<AbortController | null>(null)
  const follow = useCallback(() => {
    following.current = following.current
      .then(async () => {
        const page = host()
        if (!page) return
        await followKey(page)
        // Strokes painted with a factory sound go by its name in the key of the piece.
        for (const item of factorySampleItems(shiftRef.current)) {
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
          for (const [sampleId, renderedAt] of factoryRenders.current) {
            const sound = factorySample(sampleId)?.sound
            if (renderedAt === started || !sound || !page.engine()?.sample(sampleId)) continue
            const rendering = renderFactoryRef.current?.(sound, started, key.signal)
            if (!rendering) continue
            // One that is given up on below (the key moved again) fails or lands unheard.
            rendering.catch(() => {})
            ahead.set(sampleId, rendering)
          }
          for (const [sampleId, renderedAt] of [...factoryRenders.current]) {
            const now = shiftRef.current
            // The key moved on between two sounds: the next change in line renders the rest there.
            if (now !== started) break
            const engine = page.engine()
            const sound = factorySample(sampleId)?.sound
            if (renderedAt === now || !sound || !engine?.sample(sampleId)) continue
            const audio = await (ahead.get(sampleId) ??
              renderFactoryRef.current?.(sound, now, key.signal) ??
              renderSound(sound, page.renderContext(), now))
            // The key moved on while this rendered: the next change in line renders it there.
            if (shiftRef.current !== now) break
            await page.adoptSample(sampleId, audio, true)
            factoryRenders.current.set(sampleId, now)
          }
        } finally {
          key.abort()
        }
      })
      // A render that fails leaves the sound as it was; the next key change tries again.
      .catch(() => {})
  }, [host])
  useEffect(() => {
    // The key moved: whatever is still rendering for the key before is not waited for.
    followed.current?.abort()
    follow()
  }, [root, mode, follow])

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
  const bankItems = useMemo(() => factorySampleItems(shift), [shift])
  const factoryItems = useMemo(
    () => (packs.length === 0 ? bankItems : [...bankItems, ...packSampleItems(packs, shift)]),
    [bankItems, packs, shift],
  )

  return {
    controls,
    factoryItems,
    bankItems,
    shift: useCallback(() => shiftRef.current, []),
    renderedShift: useCallback((sampleId: number) => factoryRenders.current.get(sampleId), []),
    noteFactoryRender: useCallback(
      (sampleId: number, renderedAt: number) => {
        factoryRenders.current.set(sampleId, renderedAt)
        // The key moved on while it rendered, and the change was followed before this sound was there to follow it.
        if (renderedAt !== shiftRef.current) follow()
      },
      [follow],
    ),
  }
}
