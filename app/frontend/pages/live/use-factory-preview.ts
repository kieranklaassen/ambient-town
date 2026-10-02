import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { PreviewCache, type FactoryRenderContext } from '@/audio/factory'
import type { LiveEngine } from '@/audio/live-engine'

export interface PreviewRequest {
  /** What the row is: the id its Play button lights up for. */
  id: string
  /** What was rendered, for the cache: a chain on one sound is not the chain on another. */
  cacheKey: string
  render: (context: FactoryRenderContext) => Promise<PlanarAudio>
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
      engine.playPreview(audio, () =>
        setPreviewingId((current) => (current === request.id ? null : current)),
      )
      setDurationSec((audio.channels[0]?.length ?? 0) / audio.sampleRate)
      setPreviewingId(request.id)
    },
    [engineRef, cache, stop],
  )

  useEffect(() => () => rendering.current?.abort(), [])

  return { previewingId, renderingId, durationSec, error, play, stop }
}
