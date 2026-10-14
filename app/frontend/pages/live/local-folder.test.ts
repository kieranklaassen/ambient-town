import { afterEach, describe, expect, it, vi } from 'vitest'
import { collectAudioFilesFromDirectory, directoryPickerAbortReason, isAudioFile, isLocalFileOf, isAudioFileName, localFolderMode } from './local-folder'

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
  it('takes a file listed beneath its folder for the sound a piece knows by its bare name', () => {
    // A file input once listed a folder's files by their bare names; they go by their place beneath the folder now.
    const listed = [{ id: -4, name: 'Drums/kick.wav', former: ['kick.wav'] }]
    expect(isLocalFileOf({ id: -4, name: 'kick.wav' }, listed)).toBe(true)
    expect(isLocalFileOf({ id: -4, name: 'Drums/kick.wav' }, listed)).toBe(true)
    expect(isLocalFileOf({ id: -4, name: 'snare.wav' }, listed)).toBe(false)
  })
  it('reads a folder and the folders in it, each file under its place beneath the folder', async () => {
    const file = (name: string) => ({ kind: 'file' as const, name, getFile: async () => new File([new Uint8Array([1])], name, { type: 'audio/wav', lastModified: 5 }) })
    const directory = (name: string, entries: unknown[]): unknown => ({
      kind: 'directory' as const,
      name,
      values: async function* () {
        yield* entries
      },
    })
    const folder = directory('Sounds', [
      file('Pad.wav'),
      file('notes.txt'),
      file('._Pad.wav'),
      directory('Drums', [file('Kick.wav'), directory('Deep', [file('Sub.aif')])]),
      directory('.hidden', [file('Ghost.wav')]),
    ]) as FileSystemDirectoryHandle
    const files = await collectAudioFilesFromDirectory(folder)
    expect(files.map((found) => found.name)).toEqual(['Pad.wav', 'Drums/Kick.wav', 'Drums/Deep/Sub.aif'])
    expect(files[0].lastModified).toBe(5)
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
})
