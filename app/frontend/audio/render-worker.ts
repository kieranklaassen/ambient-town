// A worker that renders: it takes a job (render-jobs.ts), runs the same
// device modules the engine plays, and hands the audio back without copying
// it, with what a list draws of it (sound-look.ts) where it will be drawn.
// It also reads audio the page has already (a file, a take) for that look.
// The page stays free while it works, and several of these work side by
// side (render-pool.ts). Nothing here touches a window or an audio context.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { audioTransfers, compactAudio, isDrawn, runRenderJob, type RenderJob } from './render-jobs'
import { describeAudio, lookTransfers, type SoundLook } from './sound-look'

export type RenderAsk =
  | { id: number; job: RenderJob; sampleRate: number }
  /** Audio the page has already (a file, a take), handed over to be read for its look. */
  | { id: number; read: PlanarAudio }

export type RenderAnswer =
  | { id: number; ok: true; sampleRate: number; channels: Float32Array[]; look?: SoundLook }
  /** What the audio handed over looks like; the audio itself is let go of here. */
  | { id: number; ok: true; read: SoundLook }
  | { id: number; ok: false; error: string }

interface WorkerScope {
  onmessage: ((event: MessageEvent<RenderAsk>) => void) | null
  postMessage(message: RenderAnswer, transfer?: Transferable[]): void
}

const scope = self as unknown as WorkerScope

function failed(id: number, failure: unknown): void {
  scope.postMessage({ id, ok: false, error: failure instanceof Error ? failure.message : String(failure) })
}

scope.onmessage = (event) => {
  const ask = event.data
  const { id } = ask
  if ('read' in ask) {
    try {
      const look = describeAudio(ask.read)
      scope.postMessage({ id, ok: true, read: look }, lookTransfers(look))
    } catch (failure) {
      failed(id, failure)
    }
    return
  }
  const { job, sampleRate } = ask
  // One job at a time and nobody else on this thread: it renders in one go.
  runRenderJob(job, { sampleRate, sliceMs: 0 }).then(
    (rendered) => {
      try {
        const audio = compactAudio(rendered)
        const channels = [...audio.channels]
        // A sound that will be drawn is read for its look here, where reading it holds nobody up.
        const look = isDrawn(job) ? describeAudio(audio) : undefined
        scope.postMessage({ id, ok: true, sampleRate: audio.sampleRate, channels, look }, [
          ...audioTransfers(audio),
          ...(look ? lookTransfers(look) : []),
        ])
      } catch (failure) {
        // Rendered, and it could not be read or handed back: said as a render that failed. Thrown from
        // here it would be nobody's to catch, and the pool (render-pool.ts) would wait on this job for ever.
        failed(id, failure)
      }
    },
    (failure: unknown) => failed(id, failure),
  )
}
