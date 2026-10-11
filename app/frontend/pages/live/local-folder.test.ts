import { afterEach, describe, expect, it, vi } from 'vitest'
import {
  directoryPickerAbortReason,
  filesToLocalSamples,
  isAudioFile,
  isLocalFileOf,
  isAudioFileName,
  localFolderMode,
  nextLocalSampleId,
  pickLocalFolderSamples,
} from './local-folder'

describe('local-folder helpers', () => {
  it('recognizes common audio extensions', () => {
    expect(isAudioFileName('pad.wav')).toBe(true)
    expect(isAudioFileName('hit.MP3')).toBe(true)
    expect(isAudioFileName('readme.txt')).toBe(false)
  })
  it('recognizes every kind the app reads, whatever the case', () => {
    for (const name of [
      'a.wav',
      'a.wave',
      'a.aif',
      'a.AIFF',
      'a.aifc',
      'a.caf',
      'a.mp3',
      'a.m4a',
      'a.aac',
      'a.flac',
      'a.ogg',
      'a.oga',
      'a.opus',
      'a.weba',
    ]) {
      expect(isAudioFileName(name), name).toBe(true)
    }
    // Pictures, notes and film beside the sounds are not sounds.
    for (const name of ['cover.jpg', 'a.mid', 'a.mp4', 'a.mov', 'a.asd', 'wav', 'a.']) {
      expect(isAudioFileName(name), name).toBe(false)
    }
  })
  it('leaves out what the system hides and what only claims to be audio', () => {
    const file = (name: string, type = '') => new File([new Uint8Array([1])], name, { type })
    // A Mac leaves these beside the real file on a drive that is not its own.
    expect(isAudioFile(file('._Kick.wav', 'audio/wav'))).toBe(false)
    expect(isAudioFile(file('.DS_Store'))).toBe(false)
    expect(isAudioFile(file('song.mid', 'audio/midi'))).toBe(false)
    expect(isAudioFile(file('song.midi', 'audio/x-midi'))).toBe(false)
    // A kind the list does not name, that the browser says is audio: listed, and the decoder has the last word.
    expect(isAudioFile(file('voice.amr', 'audio/amr'))).toBe(true)
    expect(isAudioFile(file('Kick.aif'))).toBe(true)
  })
  it('lists a folder by name, numbers in counting order', () => {
    const audio = (name: string) => new File([new Uint8Array([1])], name)
    const samples = filesToLocalSamples(
      ['Pad 10.wav', 'pad 2.aif', 'Kick.mp3', 'drums/Snare.flac', 'Pad 1.caf', '._Kick.mp3'].map(audio),
    )
    expect(samples.map((sample) => sample.name)).toEqual([
      'drums/Snare.flac',
      'Kick.mp3',
      'Pad 1.caf',
      'pad 2.aif',
      'Pad 10.wav',
    ])
    for (const sample of samples) URL.revokeObjectURL(sample.url)
  })
  it('allocates descending negative ids away from server ids', () => {
    expect(nextLocalSampleId([{ id: 1 }, { id: 9 }])).toBe(-1)
    expect(nextLocalSampleId([{ id: -3 }, { id: 2 }])).toBe(-4)
  })
  it('maps audio files to local SampleItem rows with blob urls', () => {
    const wav = new File([new Uint8Array([1, 2, 3])], 'drone.wav', { type: 'audio/wav' })
    const txt = new File(['hi'], 'notes.txt', { type: 'text/plain' })
    const samples = filesToLocalSamples([wav, txt], [{ id: 12 }])
    expect(samples).toHaveLength(1)
    expect(samples[0]?.id).toBe(-1)
    expect(samples[0]?.name).toBe('drone.wav')
    expect(samples[0]?.url.startsWith('blob:')).toBe(true)
    for (const sample of samples) URL.revokeObjectURL(sample.url)
  })
  it('gives a file the id of a sound the arrangement already knows by that name', () => {
    const audio = (name: string) => new File([new Uint8Array([1])], name, { type: 'audio/wav' })
    const samples = filesToLocalSamples(
      [audio('new.wav'), audio('drone.wav'), audio('drone.wav'), audio('pad.wav')],
      [{ id: -2 }],
      [
        { id: -5, name: 'drone.wav' },
        { id: -1, name: 'pad.wav' },
        { id: -9, name: 'gone.wav' },
      ],
    )
    // A known name takes its sound's id once; everything else gets a fresh id below every id in use.
    expect(samples.map((sample) => [sample.name, sample.id])).toEqual([
      ['drone.wav', -5],
      ['drone.wav', -10],
      ['new.wav', -11],
      ['pad.wav', -1],
    ])
    for (const sample of samples) URL.revokeObjectURL(sample.url)
  })
  it('takes a listed file for a piece’s Local sound only when it has the sound’s number and its name', () => {
    // A folder opened before the piece: its first file is -1, and so is the piece's first Local sound.
    const listed = [
      { id: -1, name: 'kick.wav' },
      { id: -2, name: 'drone.wav' },
    ]
    expect(isLocalFileOf({ id: -1, name: 'kick.wav' }, listed)).toBe(true)
    expect(isLocalFileOf({ id: -1, name: 'drone.wav' }, listed)).toBe(false)
    expect(isLocalFileOf({ id: -3, name: 'drone.wav' }, listed)).toBe(false)
    expect(isLocalFileOf({ id: -1, name: 'kick.wav' }, [])).toBe(false)
  })
  it('takes a watched file for the sound whose number it has, whatever it is called by now', () => {
    // A recording painted with and given a title since: the watched folder knows it by the names it had,
    // and the piece still calls its sound by the first.
    const watched = [{ id: -1, name: 'Rain on the roof.m4a' }]
    expect(isLocalFileOf({ id: -1, name: '20261002 193012-0B7D44F1.m4a' }, [], watched)).toBe(true)
    expect(isLocalFileOf({ id: -2, name: 'Rain on the roof.m4a' }, [], watched)).toBe(false)
    // Beside a folder opened by hand, whose files go by their names.
    expect(isLocalFileOf({ id: -3, name: 'kick.wav' }, [{ id: -3, name: 'snare.wav' }], watched)).toBe(false)
  })
})

describe('directory picker fallback', () => {
  afterEach(() => {
    vi.unstubAllGlobals()
  })

  it('uses file-input when the File System Access API is absent', () => {
    expect(localFolderMode()).toBe('file-input')
  })

  it('treats sub-250ms AbortError as a picker that never appeared', () => {
    expect(directoryPickerAbortReason(0.66)).toBe('unavailable')
    expect(directoryPickerAbortReason(249)).toBe('unavailable')
    expect(directoryPickerAbortReason(250)).toBe('cancelled')
  })

  it('maps an instant AbortError from showDirectoryPicker to unavailable', async () => {
    vi.stubGlobal('window', {
      showDirectoryPicker: async () => {
        throw new DOMException("Failed to execute 'showDirectoryPicker' on 'Window': The user aborted a request.", 'AbortError')
      },
    })
    await expect(pickLocalFolderSamples()).resolves.toEqual({ status: 'unavailable' })
  })

  it('maps SecurityError from showDirectoryPicker to unavailable', async () => {
    vi.stubGlobal('window', {
      showDirectoryPicker: async () => {
        throw new DOMException("Failed to execute 'showDirectoryPicker' on 'Window': Cross origin sub frames aren't allowed to show a file picker.", 'SecurityError')
      },
    })
    await expect(pickLocalFolderSamples()).resolves.toEqual({ status: 'unavailable' })
  })
})
