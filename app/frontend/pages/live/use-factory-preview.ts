import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { PreviewCache, type FactoryRenderContext } from '@/audio/factory'
import type { LiveEngine } from '@/audio/live-engine'
import type { Urgency } from '@/audio/warmer'

/** What a preview is rendered with: the engine's rate, and how badly it is wanted (somebody pressed Play, or it is only likely to be). */
export type PreviewRenderContext = FactoryRenderContext & { urgency: Urgency }

export interface PreviewRequest {
  /** What the row is: the id its Play button lights up for. */
  id: string
  /** What was rendered, for the cache: a chain on one sound is not the chain on another. */
  cacheKey: string
  render: (context: PreviewRenderContext) => Promise<PlanarAudio>
  /** Renders it and keeps it for later without holding it here; left out, a preview in the background is not made. */
  keep?: (urgency: Urgency) => Promise<void>
}

interface UseFactoryPreviewOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Called as a preview starts, so the sample audition can stop: one thing is auditioned at a time. */
  onStart?: () => void
}

export interface FactoryPreview {
  /** The row sounding now. */
  previewingId: string | null
  /** The row whose audio is being rendered before it sounds. */
  renderingId: string | null
  /** How long what sounds now is, in seconds: the line along its row runs that long. */
  durationSec: number | null
  error: string | null
  play: (request: PreviewRequest) => Promise<void>
  /**
   * Has a preview ready before Play is pressed. `near` (the pointer is on its
   * row) renders it and holds it here; `idle` (its row is on screen) only
   * makes sure it is rendered and kept, where Play reads it back.
   */
  warm?: (request: PreviewRequest, urgency: Exclude<Urgency, 'now'>) => void
  stop: () => void
}

/**
 * Hear a preset or a chain before loading it: the audio is rendered off to
 * the side and played into the master, so the instrument, the effects and
 * the arrangement stay as they are. A new Play replaces the one before it,
 * while it renders or while it sounds.
 */
export function useFactoryPreview({ engineRef, onStart }: UseFactoryPreviewOptions): FactoryPreview {
  const [previewingId, setPreviewingId] = useState<string | null>(null)
  const [renderingId, setRenderingId] = useState<string | null>(null)
  const [durationSec, setDurationSec] = useState<number | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [cache] = useState(() => new PreviewCache())
  const rendering = useRef<AbortController | null>(null)
  const onStartRef = useRef(onStart)
  onStartRef.current = onStart

  const stop = useCallback(() => {
    rendering.current?.abort()
    rendering.current = null
    engineRef.current?.stopPreview()
    setRenderingId(null)
    setPreviewingId(null)
    setError(null)
  }, [engineRef])

  const play = useCallback(
    async (request: PreviewRequest) => {
      const engine = engineRef.current
      if (!engine) return
      stop()
      let audio = cache.get(request.cacheKey)
      if (!audio) {
        const controller = new AbortController()
        rendering.current = controller
        setRenderingId(request.id)
        try {
          audio = await request.render({
            sampleRate: engine.context.sampleRate,
            signal: controller.signal,
            urgency: 'now',
          })
        } catch (failure) {
          // Stopped, or replaced by another Play: that one owns the state now.
          if (controller.signal.aborted) return
          rendering.current = null
          setRenderingId(null)
          setError(failure instanceof Error ? failure.message : String(failure))
          return
        }
        if (controller.signal.aborted) return
        rendering.current = null
        setRenderingId(null)
        cache.set(request.cacheKey, audio)
      }
      if (engineRef.current !== engine) return
      onStartRef.current?.()
      // A row heard before it is used: at the preview volume.
      engine.playPreview(
        audio,
        () => setPreviewingId((current) => (current === request.id ? null : current)),
        { atPreviewVolume: true },
      )
      setDurationSec((audio.channels[0]?.length ?? 0) / audio.sampleRate)
      setPreviewingId(request.id)
    },
    [engineRef, cache, stop],
  )

  // What is being readied ahead of a Play, so a row the pointer rests on is rendered once.
  const warming = useRef(new Set<string>())
  const warm = useCallback(
    (request: PreviewRequest, urgency: Exclude<Urgency, 'now'>) => {
      const engine = engineRef.current
      if (!engine || cache.has(request.cacheKey) || warming.current.has(request.cacheKey)) return
      if (urgency === 'idle') {
        void request.keep?.('idle').catch(() => {})
        return
      }
      warming.current.add(request.cacheKey)
      request
        .render({ sampleRate: engine.context.sampleRate, urgency })
        .then((audio) => {
          if (engineRef.current === engine) cache.set(request.cacheKey, audio)
        })
        // A preview that cannot be rendered says so when Play is pressed, not when the pointer passes.
        .catch(() => {})
        .finally(() => warming.current.delete(request.cacheKey))
    },
    [engineRef, cache],
  )

  useEffect(() => () => rendering.current?.abort(), [])

  return { previewingId, renderingId, durationSec, error, play, warm, stop }
}
