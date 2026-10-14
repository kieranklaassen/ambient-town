import { afterEach, describe, expect, it } from 'vitest'

import { isLocalFileUrl, isWatchedUrl, WATCHED_ROUTE } from '@/audio/local-file-url'

import {
  findDesktopWatchedFolder,
  sameSamples,
  watchedFolderInfo,
  watchedFolderLine,
  watchedIds,
  watchedSamples,
  watchedUrl,
  type WatchedFile,
  type WatchedFolderStatus,
} from './watched-folder'

const key = (letter: string) => letter.repeat(32)
const file = (letter: string, name: string, modified: number, extra: Partial<WatchedFile> = {}): WatchedFile => ({
  key: key(letter),
  name,
  former: [],
  size: 4000,
  modified,
  ...extra,
})

const HUM = file('a', 'Kitchen hum.m4a', 1000)
const RAIN = file('b', 'Rain on the roof.m4a', 2000)
const BARE = file('c', '20261003 070455-9C31A6E0.m4a', 3000)
const NONE = new Map<string, number>()

const watching = (files: readonly WatchedFile[], extra: Partial<WatchedFolderStatus> = {}): WatchedFolderStatus => ({
  folder: { name: 'Recordings', path: '/Users/someone/Recordings' },
  files,
  error: null,
  more: 0,
  ...extra,
})

describe('where a watched file is fetched from', () => {
  it('is the shell’s route and the file’s key, and says nothing of where the file is', () => {
    expect(watchedUrl(HUM)).toBe(`/watched-folder/${key('a')}?v=1000-4000`)
    expect(watchedUrl(HUM).startsWith(WATCHED_ROUTE)).toBe(true)
  })

  it('is another address once the file is written again', () => {
    expect(watchedUrl({ ...HUM, modified: 1001 })).not.toBe(watchedUrl(HUM))
    expect(watchedUrl({ ...HUM, size: 4001 })).not.toBe(watchedUrl(HUM))
  })

  it('is a file of this computer, as a folder opened by hand is, and nothing else is', () => {
    expect(isWatchedUrl(watchedUrl(HUM))).toBe(true)
    expect(isLocalFileUrl(watchedUrl(HUM))).toBe(true)
    expect(isLocalFileUrl('blob:app://ambient-live/1')).toBe(true)
    for (const url of ['/rails/active_storage/blobs/1/rain.wav', 'https://example.com/watched-folder/1', 'packs/watched-folder/a.wav', '']) {
      expect(isWatchedUrl(url), url).toBe(false)
      expect(isLocalFileUrl(url), url).toBe(false)
    }
  })
})

describe('the sample id of a watched file', () => {
  it('is below zero and its own, in a piece that knows none of them', () => {
    const ids = watchedIds([HUM, RAIN, BARE], NONE, [], [])
    expect([...ids.values()].sort((a, b) => b - a)).toEqual([-1, -2, -3])
  })

  it('stays the same while the folder changes around it', () => {
    const first = watchedIds([HUM, RAIN], NONE, [], [])
    const newer = file('d', 'New Recording.m4a', 4000)
    const second = watchedIds([newer, RAIN, HUM], first, [], [])
    expect(second.get(HUM.key)).toBe(first.get(HUM.key))
    expect(second.get(RAIN.key)).toBe(first.get(RAIN.key))
    expect(second.get(newer.key)).toBe(-3)
  })

  it('is never one a file of this folder had before, once that file has gone', () => {
    const first = watchedIds([HUM, RAIN], NONE, [], [])
    // Rain is deleted and another recording made: strokes painted with Rain do not start playing the new one.
    const newer = file('d', 'New Recording.m4a', 4000)
    const second = watchedIds([HUM, newer], first, [], [])
    expect(second.get(newer.key)).not.toBe(first.get(RAIN.key))
    expect(second.get(newer.key)).toBe(-3)
  })

  it('is never one a file had before it went, also when the next recording comes in a later listing', () => {
    const first = watchedIds([HUM, RAIN], NONE, [], [])
    // Rain is deleted, and the page hears of that by itself; the recording made after it is another listing.
    const second = watchedIds([HUM], first, [], [])
    const newer = file('d', 'New Recording.m4a', 4000)
    const third = watchedIds([HUM, newer], second, [], [])
    expect(third.get(newer.key)).not.toBe(first.get(RAIN.key))
    expect(third.get(newer.key)).toBe(-3)
  })

  it('is the one it had when a file is back: one written again leaves the list while it settles', () => {
    const first = watchedIds([HUM, RAIN], NONE, [], [])
    const without = watchedIds([RAIN], first, [], [])
    const back = watchedIds([{ ...HUM, modified: 5000 }, RAIN], without, [], [])
    expect(back.get(HUM.key)).toBe(first.get(HUM.key))
    expect(back.get(RAIN.key)).toBe(first.get(RAIN.key))
  })

  it('is not kept for a file that went once another file is the piece’s sound under it', () => {
    // Rain was painted with, and is moved out of the folder; a file of its name takes its place and its strokes.
    const known = [{ id: -2, name: 'Rain on the roof.m4a' }]
    const first = watchedIds([HUM, RAIN], NONE, [], [])
    expect(first.get(RAIN.key)).toBe(-2)
    const other = file('d', 'Rain on the roof.m4a', 4000)
    const second = watchedIds([HUM, other], watchedIds([HUM], first, [], known), [], known)
    expect(second.get(other.key)).toBe(-2)
    // The first comes back beside it: the strokes stay with the file that has them now.
    const third = watchedIds([HUM, RAIN, other], second, [], known)
    expect(third.get(other.key)).toBe(-2)
    expect(third.get(RAIN.key)).toBe(-3)
    expect(new Set(third.values()).size).toBe(third.size)
  })

  it('steps round the sounds of a folder opened by hand', () => {
    const ids = watchedIds([HUM, RAIN], NONE, [{ id: -1 }, { id: -2 }], [])
    expect([...ids.values()].sort((a, b) => b - a)).toEqual([-3, -4])
  })

  it('is the id of the piece’s sound of its name, so strokes painted on an earlier launch sound again', () => {
    const ids = watchedIds([HUM, RAIN], NONE, [], [{ id: -7, name: 'Rain on the roof.m4a' }])
    expect(ids.get(RAIN.key)).toBe(-7)
    // The other is below every id in use, the piece's too.
    expect(ids.get(HUM.key)).toBe(-8)
  })

  it('is the piece’s sound of a name it went by before it was renamed', () => {
    const renamed = file('b', 'Storm.m4a', 2000, { former: ['Rain on the roof.m4a', '20261002 193012-0B7D44F1.m4a'] })
    const byLatest = watchedIds([renamed], NONE, [], [{ id: -7, name: 'Rain on the roof.m4a' }])
    expect(byLatest.get(renamed.key)).toBe(-7)
    const byFirst = watchedIds([renamed], NONE, [], [{ id: -9, name: '20261002 193012-0B7D44F1.m4a' }])
    expect(byFirst.get(renamed.key)).toBe(-9)
    // Its name now comes before any it had.
    const both = watchedIds([renamed], NONE, [], [{ id: -9, name: 'Rain on the roof.m4a' }, { id: -4, name: 'Storm.m4a' }])
    expect(both.get(renamed.key)).toBe(-4)
  })

  it('takes the piece’s id when a piece that knows it is opened after it was listed', () => {
    const held = watchedIds([HUM, RAIN], NONE, [], [])
    const ids = watchedIds([HUM, RAIN], held, [], [{ id: -40, name: 'Kitchen hum.m4a' }])
    expect(ids.get(HUM.key)).toBe(-40)
    expect(ids.get(RAIN.key)).toBe(held.get(RAIN.key))
  })

  it('keeps its own when the piece already uses it, whatever name the piece knows it by', () => {
    const held = new Map([[HUM.key, -5]])
    const ids = watchedIds([HUM], held, [], [{ id: -5, name: 'Older name.m4a' }, { id: -6, name: 'Kitchen hum.m4a' }])
    expect(ids.get(HUM.key)).toBe(-5)
  })

  it('stays the piece’s sound when another recording is given its title', () => {
    // Rain is painted with. An earlier recording is then titled the same, so the shell
    // tells the two apart by their file names, and Rain's name now has its file's beside it.
    const held = new Map([[HUM.key, -1], [RAIN.key, -2]])
    const twin = { ...HUM, name: 'Rain on the roof.m4a', former: ['Kitchen hum.m4a'] }
    const rain = { ...RAIN, name: 'Rain on the roof (20261002 193012-0B7D44F1).m4a', former: ['Rain on the roof.m4a'] }
    const ids = watchedIds([twin, rain], held, [], [{ id: -2, name: 'Rain on the roof.m4a' }])
    expect(ids.get(RAIN.key)).toBe(-2)
    expect(ids.get(HUM.key)).toBe(-1)
  })

  it('leaves a sound to the folder opened by hand when that already answers to the piece’s id', () => {
    const ids = watchedIds([HUM], NONE, [{ id: -7 }], [{ id: -7, name: 'Kitchen hum.m4a' }])
    expect(ids.get(HUM.key)).toBe(-8)
  })

  it('gives two files of one name ids of their own', () => {
    const twin = file('e', 'Kitchen hum.m4a', 1500)
    const ids = watchedIds([HUM, twin], NONE, [], [{ id: -7, name: 'Kitchen hum.m4a' }])
    expect(new Set(ids.values()).size).toBe(2)
    expect(ids.get(HUM.key)).toBe(-7)
  })

  it('never hands out the same id twice, whatever it is given', () => {
    const files = Array.from({ length: 40 }, (_, index) => file(String.fromCharCode(65 + index), `Take ${index % 7}.m4a`, index))
    const known = [{ id: -3, name: 'Take 1.m4a' }, { id: -3, name: 'Take 2.m4a' }, { id: -11, name: 'Take 5.m4a' }]
    const held = new Map([[files[0].key, -11], [files[1].key, -11], [files[2].key, -2]])
    const ids = watchedIds(files, held, [{ id: -2 }, { id: -5 }], known)
    expect(ids.size).toBe(files.length)
    expect(new Set(ids.values()).size).toBe(files.length)
    for (const id of ids.values()) {
      expect(id).toBeLessThan(0)
      expect([-2, -5]).not.toContain(id)
    }
  })
})

describe('the sample id of a file of a folder added under Local', () => {
  // Such a file goes by its name alone, and its folder is listed whatever piece is open.
  const named = (letter: string, name: string, former: string[] = []): WatchedFile => ({ ...file(letter, name, 1000), former, byName: true })
  const KICK = named('k', 'Drums/Kick.wav')
  const SNARE = named('s', 'Drums/Snare.wav')

  it('is its own beside the recordings, in one run of ids', () => {
    const ids = watchedIds([HUM, RAIN, KICK, SNARE], NONE, [], [])
    expect(new Set(ids.values()).size).toBe(4)
    for (const id of ids.values()) expect(id).toBeLessThan(0)
  })

  it('is the id of the piece’s sound of its name, so strokes painted on an earlier visit sound again', () => {
    const ids = watchedIds([KICK, SNARE], NONE, [], [{ id: -12, name: 'Drums/Snare.wav' }])
    expect(ids.get(SNARE.key)).toBe(-12)
    expect(ids.get(KICK.key)).not.toBe(-12)
  })

  it('stays the piece’s sound from listing to listing while the piece knows it by that name', () => {
    const known = [{ id: -12, name: 'Drums/Snare.wav' }]
    const held = watchedIds([KICK, SNARE], NONE, [], known)
    expect(watchedIds([SNARE, KICK], held, [], known)).toEqual(held)
  })

  it('gives up an id that is another sound in the piece opened next, and leaves that sound to the file it names', () => {
    // Listed while one piece was open, Kick was -1. The piece opened next has another sound under -1.
    const held = new Map([[KICK.key, -1], [SNARE.key, -2]])
    const ids = watchedIds([KICK, SNARE], held, [], [{ id: -1, name: 'Field/Creek.flac' }])
    expect(ids.get(KICK.key)).not.toBe(-1)
    expect(ids.get(KICK.key)).toBeLessThan(-2)
    // Snare's id is no sound of this piece: it keeps it.
    expect(ids.get(SNARE.key)).toBe(-2)
    expect([...ids.values()]).not.toContain(-1)
  })

  it('takes the id of the piece’s sound of its name in place of one that is another sound there', () => {
    const held = new Map([[KICK.key, -1], [SNARE.key, -2]])
    const ids = watchedIds([KICK, SNARE], held, [], [{ id: -1, name: 'Drums/Snare.wav' }, { id: -2, name: 'Drums/Kick.wav' }])
    expect(ids.get(KICK.key)).toBe(-2)
    expect(ids.get(SNARE.key)).toBe(-1)
  })

  it('is the piece’s sound of the bare name it once went by', () => {
    // A browser that hands over files and no folder used to list a file by its bare name: a piece from then knows it so.
    const kick = named('k', 'Drums/Kick.wav', ['Kick.wav'])
    const ids = watchedIds([kick], NONE, [], [{ id: -30, name: 'Kick.wav' }])
    expect(ids.get(kick.key)).toBe(-30)
    // And keeps it on the next listing: the piece knows that sound by a name the file had.
    expect(watchedIds([kick], ids, [], [{ id: -30, name: 'Kick.wav' }]).get(kick.key)).toBe(-30)
  })

  it('does not take a recording’s id, nor lose its own to one', () => {
    // A recording is the piece's sound whatever it is called; a folder's file of that name is another file.
    const held = new Map([[HUM.key, -5]])
    const twin = named('t', 'Kitchen hum.m4a')
    const ids = watchedIds([HUM, twin], held, [], [{ id: -5, name: 'Kitchen hum.m4a' }])
    expect(ids.get(HUM.key)).toBe(-5)
    expect(ids.get(twin.key)).not.toBe(-5)
  })

  it('has a recording give up an id that is a file’s sound, by its name, in the piece opened next', () => {
    // Listed while another piece was open: the recordings -1 and -2, Kick -4. The piece opened next knows Kick as -2.
    const held = new Map([[HUM.key, -1], [RAIN.key, -2], [KICK.key, -4]])
    const ids = watchedIds([HUM, RAIN, KICK], held, [], [{ id: -2, name: 'Drums/Kick.wav' }])
    expect(ids.get(KICK.key)).toBe(-2)
    expect(ids.get(HUM.key)).toBe(-1)
    // The recording is no sound of this piece: it has an id of its own, and nothing plays it for the Kick.
    expect(ids.get(RAIN.key)).toBeLessThan(-4)
    expect(new Set(ids.values()).size).toBe(3)
  })

  it('leaves a recording the id the piece knows it by under an older title when no file goes by that title', () => {
    const held = new Map([[RAIN.key, -2], [KICK.key, -4]])
    const ids = watchedIds([RAIN, KICK], held, [], [{ id: -2, name: 'A title from long ago.m4a' }])
    expect(ids.get(RAIN.key)).toBe(-2)
    expect(ids.get(KICK.key)).toBe(-4)
  })

  it('gives two sounds of one name to the two files of that name, in the order they are listed', () => {
    // Two folders that each hold a Kick.wav, both painted with: the piece has two sounds called Kick.wav.
    const one = named('a', 'Kick.wav')
    const two = named('b', 'Kick.wav')
    const known = [{ id: -1, name: 'Kick.wav' }, { id: -2, name: 'Kick.wav' }]
    const ids = watchedIds([one, two], NONE, [], known)
    expect(ids.get(one.key)).toBe(-1)
    expect(ids.get(two.key)).toBe(-2)
    // And each keeps its own from then on, whichever is listed first.
    expect(watchedIds([two, one], ids, [], known)).toEqual(ids)
  })

  it('goes by the order the sounds were given their ids in, not the order they were painted with', () => {
    // Listed for the first time, the two files are given ids in the order they stand: the first the one nearest zero.
    const one = named('a', 'Kick.wav')
    const two = named('b', 'Kick.wav')
    const first = watchedIds([one, two], NONE, [], [])
    expect([first.get(one.key), first.get(two.key)]).toEqual([-1, -2])
    // Painted with the second folder's first, then the first folder's: that is the order the piece has its sounds in.
    const painted = [{ id: -2, name: 'Kick.wav' }, { id: -1, name: 'Kick.wav' }]
    // The next launch nothing is held, and each file is its own sound again.
    const again = watchedIds([one, two], NONE, [], painted)
    expect([again.get(one.key), again.get(two.key)]).toEqual([-1, -2])
  })

  describe('where the piece says which folder a sound is from', () => {
    // Two folders added, each with a Kick.wav at its top: the same name, and the piece keeps no more of a file than its name and its folder's.
    const inFolder = (letter: string, name: string, folder: string, former: string[] = []): WatchedFile => ({ ...named(letter, name, former), folder })
    const one = inFolder('a', 'Kick.wav', 'Pack one')
    const two = inFolder('b', 'Kick.wav', 'Pack two')
    const idOf = (ids: ReadonlyMap<string, number>, id: number) => [...ids].filter(([, given]) => given === id).map(([fileKey]) => fileKey)

    it('is the file of that folder, not the first file of its name', () => {
      // Painted with the second folder's Kick alone: with the name only, the first folder's would be the sound.
      const known = [{ id: -2, name: 'Kick.wav', folder: 'Pack two' }]
      const ids = watchedIds([one, two], NONE, [], known)
      expect(ids.get(two.key)).toBe(-2)
      expect(ids.get(one.key)).not.toBe(-2)
      // In whichever order the folders are listed.
      expect(watchedIds([two, one], NONE, [], known).get(two.key)).toBe(-2)
    })

    it('has two sounds of one name each be its own folder’s file, whichever was given its id first', () => {
      // The ids stand against the order the files are listed in: the folders were added in another order than they stand now.
      const known = [{ id: -1, name: 'Kick.wav', folder: 'Pack two' }, { id: -2, name: 'Kick.wav', folder: 'Pack one' }]
      const ids = watchedIds([one, two], NONE, [], known)
      expect([ids.get(one.key), ids.get(two.key)]).toEqual([-2, -1])
    })

    it('leaves the sound waiting while its folder is on the list and not read yet', () => {
      const known = [{ id: -2, name: 'Kick.wav', folder: 'Pack two' }]
      // At launch the folders are said before what is in them: the first is read, the second not yet.
      const early = watchedIds([one], NONE, [], known, ['Pack two'])
      expect(idOf(early, -2)).toEqual([])
      // Read, its file is the sound, and the other folder's file keeps the id it was given.
      const later = watchedIds([one, two], early, [], known)
      expect(idOf(later, -2)).toEqual([two.key])
      expect(later.get(one.key)).toBe(early.get(one.key))
    })

    it('is any file of its name once its folder is read and holds none, and its own folder’s again when that is back', () => {
      const known = [{ id: -2, name: 'Kick.wav', folder: 'Pack two' }]
      // The file was deleted or moved: the folder is read, and has other things.
      const gone = watchedIds([one, inFolder('s', 'Snare.wav', 'Pack two')], NONE, [], known)
      expect(gone.get(one.key)).toBe(-2)
      // It is back: the sound is its own folder's file from then on, and the one that stood in takes an id of its own.
      const back = watchedIds([one, inFolder('s', 'Snare.wav', 'Pack two'), two], gone, [], known)
      expect(back.get(two.key)).toBe(-2)
      expect(back.get(one.key)).not.toBe(-2)
      expect(new Set(back.values()).size).toBe(3)
    })

    it('is any file of its name when no folder of that name is on the list', () => {
      const known = [{ id: -2, name: 'Kick.wav', folder: 'Pack two' }]
      // The folder was taken off the list: the name finds a file, as it did before pieces kept a folder.
      expect(watchedIds([one], NONE, [], known).get(one.key)).toBe(-2)
      // Or it is called something else by now and was added again under that name, the only file of the name there is.
      const renamed = inFolder('r', 'Kick.wav', 'Pack 2')
      expect(watchedIds([renamed], NONE, [], known).get(renamed.key)).toBe(-2)
    })

    it('has the file that stood in give the sound up while its own folder is read again', () => {
      const known = [{ id: -2, name: 'Kick.wav', folder: 'Pack two' }]
      const without = watchedIds([one], NONE, [], known)
      expect(without.get(one.key)).toBe(-2)
      // The drive is back and the folder is being read: the sound waits for its file there.
      const reading = watchedIds([one], without, [], known, ['Pack two'])
      expect(idOf(reading, -2)).toEqual([])
      const read = watchedIds([one, two], reading, [], known)
      expect(read.get(two.key)).toBe(-2)
      expect(read.get(one.key)).toBe(reading.get(one.key))
    })

    it('gives a sound of a folder that is read to its file while another sound waits for a folder that is not', () => {
      const known = [{ id: -1, name: 'Kick.wav', folder: 'Pack two' }, { id: -2, name: 'Kick.wav', folder: 'Pack one' }]
      const ids = watchedIds([one], NONE, [], known, ['Pack two'])
      expect(ids.get(one.key)).toBe(-2)
      expect(idOf(ids, -1)).toEqual([])
    })

    it('gives a file a sound of its own folder before one the piece knows no folder of', () => {
      // One sound from before pieces kept a folder, one painted since: the second folder's file is listed first here.
      const known = [{ id: -1, name: 'Kick.wav' }, { id: -2, name: 'Kick.wav', folder: 'Pack two' }]
      const ids = watchedIds([two, one], NONE, [], known)
      expect([ids.get(one.key), ids.get(two.key)]).toEqual([-1, -2])
    })

    it('goes by the order they are listed in for two folders of one name', () => {
      // `Music/Samples` and `Downloads/Samples`: the folder's name does not tell them apart either.
      const first = inFolder('c', 'Kick.wav', 'Samples')
      const second = inFolder('d', 'Kick.wav', 'Samples')
      const known = [{ id: -1, name: 'Kick.wav', folder: 'Samples' }, { id: -2, name: 'Kick.wav', folder: 'Samples' }]
      const ids = watchedIds([first, second], NONE, [], known)
      expect([ids.get(first.key), ids.get(second.key)]).toEqual([-1, -2])
    })

    it('finds a file by the bare name it once went by, in the sound’s folder alone', () => {
      const nested = inFolder('n', 'Drums/Kick.wav', 'Pack two', ['Kick.wav'])
      const known = [{ id: -2, name: 'Kick.wav', folder: 'Pack two' }]
      const ids = watchedIds([one, nested], NONE, [], known)
      expect(ids.get(nested.key)).toBe(-2)
      expect(ids.get(one.key)).not.toBe(-2)
    })

    it('has a recording be a sound the piece knows no folder of, as before', () => {
      // A recording of the watched folder is in no folder added; the piece keeps none for its sound.
      const ids = watchedIds([RAIN, one], NONE, [], [{ id: -7, name: 'Rain on the roof.m4a', folder: null }])
      expect(ids.get(RAIN.key)).toBe(-7)
    })

    it('never hands out the same id twice, and never a sound to a file of another folder listed', () => {
      const packs = ['Pack one', 'Pack two', 'Pack three']
      // Every name is in every folder, three times over. The sounds are of each name, of the second folder or the
      // third or of none: the first folder's files, listed first, are none of the sounds that name a folder.
      const files = Array.from({ length: 36 }, (_, index) => inFolder(String.fromCharCode(65 + index), `Take ${index % 4}.wav`, packs[index % 3]))
      const known = Array.from({ length: 12 }, (_, index) => ({ id: -1 - index, name: `Take ${index % 4}.wav`, folder: index % 5 === 4 ? null : packs[1 + (index % 2)] }))
      let held: ReadonlyMap<string, number> = NONE
      // Listed in three orders, one after the other, each holding what the one before gave.
      for (const order of [files, [...files].reverse(), [...files.slice(18), ...files.slice(0, 18)]]) {
        const ids = watchedIds(order, held, [], known)
        expect(ids.size).toBe(files.length)
        expect(new Set(ids.values()).size).toBe(files.length)
        for (const sound of known) {
          const [fileKey] = idOf(ids, sound.id)
          const given = files.find((entry) => entry.key === fileKey)
          // Every sound has a file here: there are three of each name in each folder.
          expect(given?.name).toBe(sound.name)
          if (sound.folder !== null) expect(given?.folder).toBe(sound.folder)
        }
        held = ids
      }
    })
  })

  it('gives a sound to the file that has its name before one that only went by it once', () => {
    // A file input lists the folder's Kick before the one beside the folder; the piece knows `Kick.wav`.
    const nested = named('n', 'Drums/Kick.wav', ['Kick.wav'])
    const bare = named('b', 'Kick.wav')
    const ids = watchedIds([nested, bare], NONE, [], [{ id: -30, name: 'Kick.wav' }])
    expect(ids.get(bare.key)).toBe(-30)
    expect(ids.get(nested.key)).not.toBe(-30)
    // With no file of that very name, the one that went by it is the sound.
    expect(watchedIds([nested], NONE, [], [{ id: -30, name: 'Kick.wav' }]).get(nested.key)).toBe(-30)
  })

  it('never hands out the same id twice, whatever it is given', () => {
    const files = Array.from({ length: 30 }, (_, index) => named(String.fromCharCode(65 + index), `Folder ${index % 3}/Take ${index % 7}.wav`))
    const known = [{ id: -3, name: 'Folder 1/Take 1.wav' }, { id: -4, name: 'Folder 2/Take 2.wav' }, { id: -11, name: 'Nowhere.wav' }]
    const held = new Map([[files[0].key, -11], [files[1].key, -11], [files[2].key, -4], [files[3].key, -3]])
    const ids = watchedIds([HUM, ...files], held, [], known)
    expect(ids.size).toBe(files.length + 1)
    expect(new Set(ids.values()).size).toBe(files.length + 1)
    // The sound no file is named as waits for its file: nothing listed stands in for it.
    expect([...ids.values()]).not.toContain(-11)
  })
})

describe('the watched files as Local sounds', () => {
  const ids = new Map([[HUM.key, -1], [RAIN.key, -2], [BARE.key, -3]])

  it('lists the newest first, each under its name and at its address', () => {
    expect(watchedSamples([HUM, BARE, RAIN], ids)).toEqual([
      { id: -3, name: BARE.name, url: watchedUrl(BARE) },
      { id: -2, name: RAIN.name, url: watchedUrl(RAIN) },
      { id: -1, name: HUM.name, url: watchedUrl(HUM) },
    ])
  })

  it('orders files written in the same moment by name', () => {
    const [first, second] = watchedSamples([file('b', 'B.m4a', 5), file('a', 'A.m4a', 5)], new Map([[key('a'), -1], [key('b'), -2]]))
    expect([first.name, second.name]).toEqual(['A.m4a', 'B.m4a'])
  })

  it('leaves out what is not audio the app reads, and a file with no id', () => {
    const notes = file('n', 'Notes.txt', 9000)
    const layered = file('q', 'Layered.qta', 9001)
    const stray = file('s', 'Stray.m4a', 9002)
    const all = new Map([...ids, [notes.key, -4], [layered.key, -5]])
    expect(watchedSamples([notes, layered, stray, HUM], all).map((sample) => sample.name)).toEqual(['Kitchen hum.m4a'])
  })

  it('does not reorder the list it was given', () => {
    const given = [HUM, BARE, RAIN]
    watchedSamples(given, ids)
    expect(given).toEqual([HUM, BARE, RAIN])
  })
})

describe('two lists of sounds', () => {
  const a = watchedSamples([HUM, RAIN], new Map([[HUM.key, -1], [RAIN.key, -2]]))

  it('are the same when every sound has the same id, name and address, in the same order', () => {
    expect(sameSamples(a, a.map((sample) => ({ ...sample })))).toBe(true)
    expect(sameSamples([], [])).toBe(true)
  })

  it('differ by a sound more or fewer, another order, name, id or address', () => {
    expect(sameSamples(a, a.slice(1))).toBe(false)
    expect(sameSamples(a, [...a].reverse())).toBe(false)
    expect(sameSamples(a, [{ ...a[0], name: 'Storm.m4a' }, a[1]])).toBe(false)
    expect(sameSamples(a, [{ ...a[0], id: -9 }, a[1]])).toBe(false)
    expect(sameSamples(a, [{ ...a[0], url: watchedUrl({ ...RAIN, modified: 2001 }) }, a[1]])).toBe(false)
  })
})

describe('the line that says where the watched folder stands', () => {
  it('says the app is being asked, before it has answered', () => {
    expect(watchedFolderLine(null)).toBe('Asking the app…')
    expect(watchedFolderInfo(null)).toContain('being asked')
  })

  it('says nothing is watched, and what choosing one would do', () => {
    const none = watching([], { folder: null })
    expect(watchedFolderLine(none)).toBe('No folder is watched.')
    expect(watchedFolderInfo(none)).toContain('Choose folder picks one')
  })

  it('names the folder and counts its audio files', () => {
    expect(watchedFolderLine(watching([]))).toBe('Watching Recordings · no audio files yet')
    expect(watchedFolderLine(watching([HUM]))).toBe('Watching Recordings · 1 audio file')
    expect(watchedFolderLine(watching([HUM, RAIN]))).toBe('Watching Recordings · 2 audio files')
    expect(watchedFolderLine(watching([HUM, RAIN], { more: 12 }))).toBe('Watching Recordings · 2 audio files, 12 more not listed')
    expect(watchedFolderInfo(watching([HUM, RAIN], { more: 12 }))).toContain('It holds 12 more than are listed.')
    expect(watchedFolderInfo(watching([HUM]))).not.toContain('more than are listed')
  })

  it('gives the reason in place of a count when the folder cannot be read', () => {
    const shut = watching([], { error: 'The folder is not there now. Its recordings are listed again when it is back.' })
    expect(watchedFolderLine(shut)).toBe('The folder is not there now. Its recordings are listed again when it is back.')
    expect(watchedFolderInfo(shut)).toContain('The app keeps trying')
  })

  it('keeps what the info view says within its box', () => {
    for (const status of [null, watching([], { folder: null }), watching([HUM]), watching([HUM], { more: 1988 })]) {
      expect(watchedFolderInfo(status).length).toBeLessThanOrEqual(320)
    }
  })
})

describe('finding the shell’s watched folder', () => {
  const scope = globalThis as { ambientLiveDesktop?: unknown }
  afterEach(() => {
    delete scope.ambientLiveDesktop
  })

  const whole = { status: async () => null, choose: async () => null, forget: async () => null, look: async () => null, onChange: () => () => {} }

  it('finds none in a browser', () => {
    expect(findDesktopWatchedFolder()).toBeNull()
  })

  it('finds none in a desktop app from before it watched a folder', () => {
    scope.ambientLiveDesktop = { isDesktop: true }
    expect(findDesktopWatchedFolder()).toBeNull()
  })

  it('finds the one the preload script exposes', () => {
    scope.ambientLiveDesktop = { watchedFolder: whole }
    expect(findDesktopWatchedFolder()).toBe(whole)
  })

  it('takes nothing that is short of a part', () => {
    for (const part of Object.keys(whole)) {
      scope.ambientLiveDesktop = { watchedFolder: { ...whole, [part]: undefined } }
      expect(findDesktopWatchedFolder(), part).toBeNull()
    }
  })
})
