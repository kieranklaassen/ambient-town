// Why a sound has no audio, for each sound that could not be read: a file
// that is not audio the browser decodes, one that has gone from its folder,
// a take the browser no longer keeps. The reason is a sentence for the
// person (audio-file.ts words it); the browser's row shows it, and so does
// what an agent reads of the sound.

/** The reason each unreadable sound gave, by sample id. */
export type SampleFaults = ReadonlyMap<number, string>

export const NO_FAULTS: SampleFaults = new Map()

/** The faults with this one among them; the same map when it is already there in the same words. */
export function withFault(faults: SampleFaults, sampleId: number, reason: string): SampleFaults {
  if (faults.get(sampleId) === reason) return faults
  return new Map(faults).set(sampleId, reason)
}

/** The faults without those of these sounds; the same map when it has none of them. */
export function withoutFaults(faults: SampleFaults, sampleIds: Iterable<number>): SampleFaults {
  let next: Map<number, string> | null = null
  for (const sampleId of sampleIds) {
    if (!faults.has(sampleId)) continue
    next ??= new Map(faults)
    next.delete(sampleId)
  }
  return next ?? faults
}
