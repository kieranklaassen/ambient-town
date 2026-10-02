// A worker that renders: it takes a job (render-jobs.ts), runs the same
// device modules the engine plays, and hands the audio back without copying
// it. The page stays free while it works, and several of these render side by
// side (render-pool.ts). Nothing here touches a window or an audio context.

import { audioTransfers, compactAudio, runRenderJob, type RenderJob } from './render-jobs'

export interface RenderAsk {
  id: number
  job: RenderJob
  sampleRate: number
}

export type RenderAnswer =
  | { id: number; ok: true; sampleRate: number; channels: Float32Array[] }
  | { id: number; ok: false; error: string }

interface WorkerScope {
  onmessage: ((event: MessageEvent<RenderAsk>) => void) | null
  postMessage(message: RenderAnswer, transfer?: Transferable[]): void
}

const scope = self as unknown as WorkerScope

scope.onmessage = (event) => {
  const { id, job, sampleRate } = event.data
  // One job at a time and nobody else on this thread: it renders in one go.
  runRenderJob(job, { sampleRate, sliceMs: 0 }).then(
    (rendered) => {
      const audio = compactAudio(rendered)
      const channels = [...audio.channels]
      scope.postMessage({ id, ok: true, sampleRate: audio.sampleRate, channels }, audioTransfers(audio))
    },
    (failure: unknown) => {
      scope.postMessage({
        id,
        ok: false,
        error: failure instanceof Error ? failure.message : String(failure),
      })
    },
  )
}
