import { useCallback, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import { decodeAudioFile } from '@/audio/audio-file'
import {
  instrumentFileReport,
  layInstrumentFile,
  pickedFile,
  planInstrumentFile,
  readInstrumentFile,
  safeFileName,
  writeInstrumentFiles,
  type InstrumentFormat,
  type PickedFile,
  type ReadInstrumentFile,
} from '@/audio/instrument-files'
import type { LiveEngine } from '@/audio/live-engine'
import { instrumentSummary, type MadeInstrument } from '@/audio/made-instruments'
import type { MadeLibrary } from './made-library'
import { makeInstrument, type InstrumentMaker } from './use-sample-instrument'
import { zipFiles } from './zip'

// Instruments in and out as files. In: the person picks an `.sfz` or a
// `.dspreset` file with its samples (loose files, or a folder), it is read,
// and it becomes a made instrument under the keys; what the file asks for
// that is not played is said in plain words, and one that does not fit the
// Zone Sampler's memory waits for the person to say "load less". Out: a made
// instrument is written as either kind with its samples, in one zip.

/** What opening an instrument file came to. */
export interface ImportOutcome {
  /** The instrument that was made; null when none was. */
  instrument: MadeInstrument | null
  /** What there is to say about it, each a sentence. */
  report: string[]
  /** It did not fit the memory budget, and waits for Load less. */
  overBudget: boolean
}

/** What writing an instrument out came to. */
export interface ExportOutcome {
  /** The file that went to the downloads; null when none did. */
  saved: string | null
  /** What the format could not hold, or why nothing was written. */
  report: string[]
}

export const IMPORT_NO_FILE = 'No .sfz or .dspreset file was among the files picked: pick the instrument file together with its samples, or the folder that holds them. Other instrument formats are not read.'
export const IMPORT_NOTHING_WAITS = 'No instrument is waiting to be loaded thinned.'
const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

interface UseInstrumentFilesOptions extends InstrumentMaker {
  engineRef: RefObject<LiveEngine | null>
  made: Pick<MadeLibrary, 'freeInstrumentName' | 'saveInstrument' | 'instrument'>
  /** The audio of a take; null when this browser does not have it. */
  takeAudio: (sampleId: number) => Promise<PlanarAudio | null>
  /** Makes the WAV bytes of a sound. */
  encodeWav: (audio: PlanarAudio) => ArrayBuffer
  /** Hands a file to the person's downloads. */
  save: (blob: Blob, name: string) => void
  /** Decodes a file's bytes; left out, the engine's context does. A test's own. */
  decode?: (bytes: ArrayBuffer) => Promise<PlanarAudio>
}

export function useInstrumentFiles(options: UseInstrumentFilesOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef } = options
  const [note, setNote] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)
  /** An instrument that was read and did not fit: it waits here for Load less. */
  const waiting = useRef<ReadInstrumentFile | null>(null)
  const [canThin, setCanThin] = useState(false)

  const hold = useCallback((read: ReadInstrumentFile | null) => {
    waiting.current = read
    setCanThin(read !== null)
  }, [])

  /** Makes an instrument of what was read, whole or thinned; says what there is to say. */
  const finish = useCallback(
    async (read: ReadInstrumentFile, thin: boolean): Promise<ImportOutcome> => {
      const plan = planInstrumentFile(read, thin)
      const report = instrumentFileReport(read, plan)
      const laid = layInstrumentFile(read, plan)
      if (!laid) {
        const overBudget = !plan.ok && plan.bytes > plan.budgetBytes
        hold(overBudget ? read : null)
        if (plan.ok && read.map.zones.length > 0) report.push(`None of the samples “${read.name}” names could be had, so no instrument was made.`)
        setNote(report.join('\n'))
        return { instrument: null, report, overBudget }
      }
      hold(null)
      const outcome = await makeInstrument(laid, read.name, 'imported', optionsRef.current, Date.now, { attackSec: read.hints.attackSec, releaseSec: read.hints.releaseSec })
      if (!outcome.made) {
        report.push(outcome.reason)
        setNote(report.join('\n'))
        return { instrument: null, report, overBudget: false }
      }
      report.unshift(`Opened “${outcome.instrument.name}”: ${instrumentSummary(outcome.instrument)}, in ${outcome.instrument.zones.length} ${outcome.instrument.zones.length === 1 ? 'zone' : 'zones'}. It is under the keys.`)
      if (outcome.notLoaded) report.push(outcome.notLoaded)
      setNote(report.join('\n'))
      return { instrument: outcome.instrument, report, overBudget: false }
    },
    [hold],
  )

  /** Opens the instrument file among the files the person picked. */
  const importFiles = useCallback(
    async (files: readonly (File | PickedFile)[]): Promise<ImportOutcome> => {
      const refuse = (reason: string): ImportOutcome => {
        setNote(reason)
        return { instrument: null, report: [reason], overBudget: false }
      }
      const engine = engineRef.current
      const decode =
        optionsRef.current.decode ??
        (engine
          ? async (bytes: ArrayBuffer): Promise<PlanarAudio> => {
              const buffer = await decodeAudioFile(engine.context, bytes)
              return { sampleRate: buffer.sampleRate, channels: Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) => buffer.getChannelData(index)) }
            }
          : null)
      if (!decode) return refuse(NO_AUDIO)
      hold(null)
      setNote(null)
      setBusy(true)
      try {
        const read = await readInstrumentFile(files.map((file) => ('bytes' in file && typeof file.bytes === 'function' && 'path' in file ? (file as PickedFile) : pickedFile(file as File))), decode)
        if (!read) return refuse(IMPORT_NO_FILE)
        return await finish(read, false)
      } catch (failure) {
        return refuse(failure instanceof Error ? failure.message : String(failure))
      } finally {
        setBusy(false)
      }
    },
    [engineRef, finish, hold],
  )

  /** Load less: the instrument that did not fit is loaded thinned until it does. */
  const thin = useCallback(async (): Promise<ImportOutcome> => {
    const read = waiting.current
    if (!read) {
      setNote(IMPORT_NOTHING_WAITS)
      return { instrument: null, report: [IMPORT_NOTHING_WAITS], overBudget: false }
    }
    setBusy(true)
    try {
      return await finish(read, true)
    } finally {
      setBusy(false)
    }
  }, [finish])

  const dismiss = useCallback(() => {
    hold(null)
    setNote(null)
  }, [hold])

  /** Writes a made instrument as an `.sfz` or `.dspreset` file with its samples, in one zip in the downloads. */
  const exportInstrument = useCallback(async (id: string, format: InstrumentFormat): Promise<ExportOutcome> => {
    const refuse = (reason: string): ExportOutcome => {
      setNote(reason)
      return { saved: null, report: [reason] }
    }
    const instrument = optionsRef.current.made.instrument(id)
    if (!instrument) return refuse('That instrument is not in the library.')
    setBusy(true)
    try {
      const take = await optionsRef.current.takeAudio(instrument.take).catch(() => null)
      if (!take) return refuse(`The recording that holds the sounds of “${instrument.name}” is not in this browser, so there is nothing to write.`)
      const written = writeInstrumentFiles(instrument, take, format, optionsRef.current.encodeWav)
      if (written.files.length < 2) return refuse(`“${instrument.name}” has no sound that could be written.`)
      const folder = safeFileName(instrument.name)
      const name = `${folder} ${format}.zip`
      optionsRef.current.save(zipFiles(written.files.map((file) => ({ name: `${folder}/${file.name}`, bytes: file.bytes }))), name)
      const report = [`“${instrument.name}” was written as ${name}: a .${format} file and ${written.files.length - 1} ${written.files.length === 2 ? 'sample' : 'samples'} as WAV files.`, ...written.warnings]
      setNote(report.join('\n'))
      return { saved: name, report }
    } catch (failure) {
      return refuse(failure instanceof Error ? failure.message : String(failure))
    } finally {
      setBusy(false)
    }
  }, [])

  return { note, canThin, busy, importFiles, thin, dismiss, exportInstrument }
}

export type InstrumentFiles = ReturnType<typeof useInstrumentFiles>
