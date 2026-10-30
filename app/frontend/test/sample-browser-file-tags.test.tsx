// @vitest-environment jsdom
//
// The colour tags a Mac keeps on a file, under Local: dots on the file's row,
// and chips that narrow the list to one colour. The desktop app reads them;
// nothing here gives a file a tag.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import type { FileTag } from '@/pages/live/file-tags'
import type { LocalFolderView } from '@/pages/live/local-folders'
import SampleBrowser, { type BrowserView } from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'

import { undescribedControls } from './info-coverage'
import { addedFolder, localPane, memosFolder } from './local-folders-pane'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  window.localStorage.clear()
})

type Props = ComponentProps<typeof SampleBrowser>

let nextId = -1
const sound = (name: string): SampleItem => ({ id: nextId--, name, url: `blob:${name}` })

const RAIN = sound('Rain on the roof.m4a')
const HUM = sound('Kitchen hum.m4a')
const KICK = sound('Drums/Kick.wav')
const SNARE = sound('Drums/Snare.wav')
const BELL = sound('Bell.wav')
const PAD = sound('Pad.wav')
const MEMOS = memosFolder('Recordings', [RAIN, HUM])
const SOUNDS = addedFolder('sounds', 'Sounds', [KICK, SNARE, BELL, PAD])

const RED: FileTag = { name: 'Red', colour: 'red' }
const KEEP: FileTag = { name: 'Keepers', colour: 'blue' }
const PLAIN: FileTag = { name: 'To sort', colour: null }
/** Rain is red; the Kick is red and blue; the Bell has a tag with no colour; the rest have none. */
const TAGS = new Map<number, FileTag[]>([
  [RAIN.id, [RED]],
  [KICK.id, [RED, KEEP]],
  [BELL.id, [PLAIN]],
])

const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }

function props(folders: readonly LocalFolderView[], tags: ReadonlyMap<number, readonly FileTag[]> | null, overrides: Partial<Props> = {}) {
  return {
    samples: [sound('In the library.wav')],
    localSamples: folders.flatMap((folder) => [...folder.samples]),
    localFolders: localPane(folders, tags ? { tags } : {}),
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    ...overrides,
  } satisfies Props
}
const show = (folders: readonly LocalFolderView[] = [MEMOS, SOUNDS], tags: ReadonlyMap<number, readonly FileTag[]> | null = TAGS, overrides: Partial<Props> = {}) =>
  render(<SampleBrowser {...props(folders, tags, overrides)} />)

const rowOf = (name: string) => screen.getByText(name).closest('[data-testid="sample-row"]') as HTMLElement
const dotsOf = (name: string) => [...rowOf(name).querySelectorAll('.al-filetag')].map((dot) => dot.getAttribute('data-colour'))
const names = () => screen.getAllByTestId('sample-row').map((row) => row.querySelector('.truncate')!.textContent)
const chip = (colour: string) => screen.getByTestId(`local-tag-${colour}`)
const chips = () => within(screen.getByTestId('local-tags')).getAllByRole('button').map((button) => `${button.getAttribute('data-testid')} ${within(button).getByTestId('kind-count').textContent}`)
const openDrums = () => fireEvent.click(screen.getAllByTestId('local-subfolder-fold').find((button) => button.textContent!.startsWith('Drums'))!)

describe('the colour tags on a local file’s row', () => {
  it('are dots after its name, one for each colour, with the tags’ names in words', () => {
    show()
    openDrums()
    expect(dotsOf('Rain on the roof.m4a')).toEqual(['red'])
    expect(dotsOf('Kick.wav')).toEqual(['red', 'blue'])
    const tags = within(rowOf('Kick.wav')).getByTestId('sample-tags')
    expect(tags.getAttribute('title')).toBe('Tagged on this Mac: Red, Keepers')
    expect(tags.getAttribute('aria-label')).toBe('Tagged Red, Keepers')
    // They stand right after the name, before the row's other marks.
    expect(tags.previousElementSibling?.textContent).toBe('Kick.wav')
  })

  it('are none for a file with no tags, and one hollow dot for a file whose tags have no colour', () => {
    show()
    openDrums()
    expect(within(rowOf('Kitchen hum.m4a')).queryByTestId('sample-tags')).toBeNull()
    expect(within(rowOf('Snare.wav')).queryByTestId('sample-tags')).toBeNull()
    // Tagged, with no colour: it is named all the same, and no colour chip counts it.
    expect(dotsOf('Bell.wav')).toEqual(['none'])
    expect(within(rowOf('Bell.wav')).getByTestId('sample-tags').getAttribute('title')).toBe('Tagged on this Mac: To sort')
    expect(resolveInfo(rowOf('Bell.wav'))!.text).toContain('the tags its file has on this Mac (To sort)')
  })

  it('are three at most', () => {
    const five = new Map([[PAD.id, (['red', 'orange', 'yellow', 'green', 'blue'] as const).map((colour) => ({ name: colour, colour }))]])
    show([SOUNDS], five)
    expect(dotsOf('Pad.wav')).toEqual(['yellow', 'green', 'blue'])
    expect(within(rowOf('Pad.wav')).getByTestId('sample-tags').getAttribute('title')).toBe('Tagged on this Mac: red, orange, yellow, green, blue')
  })

  it('are said in the row’s info text, with the tags’ names', () => {
    show()
    expect(resolveInfo(rowOf('Rain on the roof.m4a'))!.text).toContain('the tags its file has on this Mac (Red)')
    expect(resolveInfo(rowOf('Kitchen hum.m4a'))!.text).not.toContain('tags its file has')
  })

  it('names a few of a file’s many tags in the info text, and cuts a long name', () => {
    const many = new Map([[PAD.id, [{ name: 'A tag with a name that goes on and on', colour: 'red' as const }, ...['Two', 'Three', 'Four', 'Five', 'Six'].map((name) => ({ name, colour: null }))]]])
    show([SOUNDS], many)
    expect(resolveInfo(rowOf('Pad.wav'))!.text).toContain('the tags its file has on this Mac (A tag with a name that…, Two, Three, Four and 2 more)')
  })

  it('are not there where no tags are read: a browser, and an app that is not on a Mac', () => {
    show([MEMOS, SOUNDS], null)
    expect(screen.queryByTestId('sample-tags')).toBeNull()
    expect(screen.queryByTestId('local-tags')).toBeNull()
  })

  it('are a thing of the Local list alone', () => {
    // A library sound that happens to have a local sound's number shows nothing of that file's tags.
    show([MEMOS, SOUNDS], TAGS, { view: { mode: 'samples', tab: 'library' }, samples: [{ id: RAIN.id, name: 'In the library.wav', url: 'blob:library' }] })
    expect(screen.queryByTestId('sample-tags')).toBeNull()
    expect(screen.queryByTestId('local-tags')).toBeNull()
  })
})

describe('narrowing the Local list to a colour', () => {
  it('offers a chip for each colour a file is tagged with, in the Mac’s order, with how many files have it', () => {
    show()
    expect(chips()).toEqual(['local-tag-red 2', 'local-tag-blue 1'])
    expect(chip('red').textContent).toContain('Red')
    expect(screen.getByRole('group', { name: 'Tag colours' })).toBeTruthy()
  })

  it('offers none while no file has a colour', () => {
    show([MEMOS, SOUNDS], new Map([[BELL.id, [PLAIN]]]))
    expect(screen.queryByTestId('local-tags')).toBeNull()
    show([MEMOS, SOUNDS], new Map())
    expect(screen.queryByTestId('local-tags')).toBeNull()
  })

  it('shows the files of that colour as one list, each under its whole name, and the tree again on a second press', () => {
    show()
    expect(screen.getAllByTestId('local-folder')).toHaveLength(2)

    fireEvent.click(chip('red'))
    expect(chip('red').getAttribute('aria-pressed')).toBe('true')
    // No folders now: a tagged file is not to be looked for behind a shut one.
    expect(screen.queryByTestId('local-folder')).toBeNull()
    expect(names()).toEqual(['Rain on the roof.m4a', 'Drums/Kick.wav'])
    expect(dotsOf('Drums/Kick.wav')).toEqual(['red', 'blue'])

    fireEvent.click(chip('blue'))
    expect(names()).toEqual(['Drums/Kick.wav'])
    expect(chip('red').getAttribute('aria-pressed')).toBe('false')

    fireEvent.click(chip('blue'))
    expect(screen.getAllByTestId('local-folder')).toHaveLength(2)
    expect(chip('blue').getAttribute('aria-pressed')).toBe('false')
  })

  it('counts on each chip what the search leaves, and narrows what the search found', () => {
    show()
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'kick' } })
    expect(chips()).toEqual(['local-tag-red 1', 'local-tag-blue 1'])
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'rain' } })
    expect(chips()).toEqual(['local-tag-red 1', 'local-tag-blue 0'])
    expect((chip('blue') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(chip('red'))
    expect(names()).toEqual(['Rain on the roof.m4a'])
  })

  it('goes back to every file when the colour it was narrowed to is on no file any more', () => {
    const view = show()
    fireEvent.click(chip('blue'))
    expect(names()).toEqual(['Drums/Kick.wav'])
    // The tag is taken off in the Mac's file window: the app reads the file's tags again.
    view.rerender(<SampleBrowser {...props([MEMOS, SOUNDS], new Map([[RAIN.id, [RED]]]))} />)
    expect(chips()).toEqual(['local-tag-red 1'])
    expect(screen.getAllByTestId('local-folder')).toHaveLength(2)
  })

  it('says what the chips are in the info view, and leaves nothing in the pane without its text', () => {
    const { container } = show()
    expect(resolveInfo(chip('red'))!.text).toContain('Narrows the list to Red alone; another press shows every colour again.')
    expect(resolveInfo(chip('red'))!.text).toContain('the app reads them and changes none')
    expect(chip('red').getAttribute('title')).toBe('Show Red alone')
    fireEvent.click(chip('red'))
    expect(chip('red').getAttribute('title')).toBe('Showing Red alone. Click to show every colour again.')
    expect(resolveInfo(screen.getByTestId('local-tags-menu'))!.title).toBe('Every colour')
    expect(undescribedControls(container)).toEqual([])
    // Each chip's text and the list's fit what the info view has room for.
    const described = [...within(screen.getByTestId('local-tags')).getAllByRole('button'), screen.getByTestId('local-tags-menu')]
    expect(described.length).toBe(3)
    for (const element of described) expect(resolveInfo(element)!.text.length).toBeLessThanOrEqual(300)
  })
})
