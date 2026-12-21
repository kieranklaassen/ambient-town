// @vitest-environment jsdom
//
// The Local tab as a tree of folders: in the desktop app the voice memos
// folder first, the one that is always there, then every folder the person
// added, each under a head of its own with its folders as rows that fold.
// A folder is added, not opened: nothing here replaces what is listed.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { LOCAL_FOLDS_STORAGE_KEY, type LocalFolderView } from '@/pages/live/local-folders'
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

// Recordings as the page hands them over: the newest first.
const RAIN = sound('Rain on the roof.m4a')
const HUM = sound('Kitchen hum.m4a')
const MEMOS = memosFolder('Recordings', [RAIN, HUM])
// A folder's files in the order its tree has them: folders first, then files, each by name.
const KICK = sound('Drums/Kick.wav')
const SUB = sound('Drums/Deep/Sub.aif')
const SNARE = sound('Drums/Snare.wav')
const BELL = sound('Bell.wav')
const PAD = sound('Pad.wav')
const SOUNDS = addedFolder('sounds', 'Sounds', [SUB, KICK, SNARE, BELL, PAD], { path: '/Users/someone/Sounds' })
const FIELD = addedFolder('field', 'Field', [sound('Creek.flac')])
const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }

function show(folders: readonly LocalFolderView[], pane: Parameters<typeof localPane>[1] = {}, overrides: Partial<Props> = {}) {
  const localFolders = localPane(folders, pane)
  const props = {
    samples: [],
    localSamples: folders.flatMap((folder) => [...folder.samples]),
    localFolders,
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
  const view = render(<SampleBrowser {...props} />)
  return { props, localFolders, ...view }
}

const folders = () => screen.getAllByTestId('local-folder')
const folder = (label: string) => screen.getByRole('region', { name: label })
const head = (label: string) => within(folder(label)).getByTestId('local-folder-head')
const count = (label: string) => within(head(label)).getByTestId('group-count').textContent
/** What a folder shows under its head, top to bottom: a folder inside it as `[name count]`, a file by the name on its row. */
const rowsOf = (label: string) =>
  [...folder(label).querySelectorAll('[data-testid="local-subfolder"], [data-testid="sample-row"]')].map((row) =>
    row.getAttribute('data-testid') === 'local-subfolder'
      ? `[${row.querySelector('.al-row__name')!.textContent} ${within(row as HTMLElement).getByTestId('local-subfolder-count').textContent}]`
      : row.querySelector('[data-depth]')!.textContent,
  )
const depthOf = (name: string) => Number(screen.getByText(name).closest('[data-depth]')!.getAttribute('data-depth'))
const subfolder = (name: string) => screen.getAllByTestId('local-subfolder-fold').find((button) => button.textContent!.startsWith(name))!

describe('the Local tab as a tree of folders', () => {
  it('lists the voice memos folder first, then each folder added, in the order they were added', () => {
    show([MEMOS, SOUNDS, FIELD])
    expect(folders().map((section) => section.getAttribute('aria-label'))).toEqual(['Voice memos', 'Sounds', 'Field'])
    expect(folders().map((section) => section.getAttribute('data-folder'))).toEqual(['memos', 'added', 'added'])
    // The voice memos folder goes by what it is for; the name of the folder picked for it stands beside that.
    expect(within(head('Voice memos')).getByTestId('local-folder-name').textContent).toBe('Recordings')
    expect(within(head('Voice memos')).getByTestId('local-folder-fold').getAttribute('title')).toBe('/Users/someone/Recordings')
    // Recordings are not sorted into folders: the newest first, each under its whole name.
    expect(rowsOf('Voice memos')).toEqual(['Rain on the roof.m4a', 'Kitchen hum.m4a'])
    expect(count('Voice memos')).toBe('2')
    // The folder that is always there is not one to take off the list.
    expect(within(head('Voice memos')).queryByTestId('local-folder-remove')).toBeNull()
    expect(within(head('Sounds')).getByTestId('local-folder-remove')).toBeTruthy()
  })

  it('shows a folder’s own folders as rows that are shut until pressed, then its files, each by its own name', () => {
    show([SOUNDS])
    // Drums holds three files, one of them a folder further down; the head counts every file, shown or not.
    expect(rowsOf('Sounds')).toEqual(['[Drums 3]', 'Bell.wav', 'Pad.wav'])
    expect(count('Sounds')).toBe('5')
    expect(subfolder('Drums').getAttribute('aria-expanded')).toBe('false')

    fireEvent.click(subfolder('Drums'))
    expect(rowsOf('Sounds')).toEqual(['[Drums 3]', '[Deep 1]', 'Kick.wav', 'Snare.wav', 'Bell.wav', 'Pad.wav'])
    expect(subfolder('Drums').getAttribute('aria-expanded')).toBe('true')
    // A row stands a step in for each folder it is under.
    expect(depthOf('Bell.wav')).toBe(0)
    expect(depthOf('Kick.wav')).toBe(1)
    expect(Number(subfolder('Deep').closest('[data-depth]')!.getAttribute('data-depth'))).toBe(1)

    fireEvent.click(subfolder('Deep'))
    expect(rowsOf('Sounds')).toEqual(['[Drums 3]', '[Deep 1]', 'Sub.aif', 'Kick.wav', 'Snare.wav', 'Bell.wav', 'Pad.wav'])
    expect(depthOf('Sub.aif')).toBe(2)

    // Shut again, what is under it goes with it; opened once more, Deep is as it was left.
    fireEvent.click(subfolder('Drums'))
    expect(rowsOf('Sounds')).toEqual(['[Drums 3]', 'Bell.wav', 'Pad.wav'])
    fireEvent.click(subfolder('Drums'))
    expect(rowsOf('Sounds')).toContain('Sub.aif')
  })

  it('folds a folder away under its head, and keeps the folds for the next visit', () => {
    const first = show([MEMOS, SOUNDS])
    fireEvent.click(subfolder('Drums'))
    fireEvent.click(within(head('Voice memos')).getByTestId('local-folder-fold'))
    expect(rowsOf('Voice memos')).toEqual([])
    expect(count('Voice memos')).toBe('2')
    expect(within(head('Voice memos')).getByTestId('local-folder-fold').getAttribute('aria-expanded')).toBe('false')
    expect(JSON.parse(window.localStorage.getItem(LOCAL_FOLDS_STORAGE_KEY)!)).toEqual(['sounds/Drums', 'memos'])
    first.unmount()

    show([MEMOS, SOUNDS])
    expect(rowsOf('Voice memos')).toEqual([])
    expect(rowsOf('Sounds')).toEqual(['[Drums 3]', '[Deep 1]', 'Kick.wav', 'Snare.wav', 'Bell.wav', 'Pad.wav'])
    // Everything as it is drawn again keeps nothing.
    fireEvent.click(within(head('Voice memos')).getByTestId('local-folder-fold'))
    fireEvent.click(subfolder('Drums'))
    expect(window.localStorage.getItem(LOCAL_FOLDS_STORAGE_KEY)).toBeNull()
  })

  it('picks a file of the tree as the brush like any local sound', () => {
    const { props } = show([MEMOS, SOUNDS])
    fireEvent.click(screen.getByText('Bell.wav').closest('[data-testid="sample-row"]')!)
    expect(props.onPickBrush).toHaveBeenCalledWith(BELL)
    fireEvent.click(screen.getByText('Rain on the roof.m4a').closest('[data-testid="sample-row"]')!)
    expect(props.onPickBrush).toHaveBeenCalledWith(RAIN)
  })

  it('is one list again for a search and for a chip, each file under its whole name', () => {
    show([MEMOS, SOUNDS])
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'kick' } })
    expect(screen.queryByTestId('local-folder')).toBeNull()
    // A file inside a folder that is shut is found all the same.
    expect(screen.getAllByTestId('sample-row').map((row) => row.textContent)).toEqual([expect.stringContaining('Drums/Kick.wav')])
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: '' } })
    expect(folders()).toHaveLength(2)

    fireEvent.click(within(screen.getByText('Pad.wav').closest('[data-testid="sample-row"]') as HTMLElement).getByTestId('sample-star'))
    fireEvent.click(screen.getByTestId('sample-scope-starred'))
    expect(screen.queryByTestId('local-folder')).toBeNull()
    expect(screen.getAllByTestId('sample-row')).toHaveLength(1)
  })

  it('takes a folder off the list with its ×, and says no file is deleted', () => {
    const { localFolders } = show([MEMOS, SOUNDS, FIELD])
    const remove = within(head('Field')).getByTestId('local-folder-remove')
    expect(remove.getAttribute('aria-label')).toBe('Take Field off the list')
    expect(resolveInfo(remove)!.text).toContain('no file is deleted')
    fireEvent.click(remove)
    expect(localFolders.remove).toHaveBeenCalledWith('field')
    expect(localFolders.remove).toHaveBeenCalledTimes(1)
  })

  it('asks a finger twice before it takes a folder off the list', () => {
    const real = window.matchMedia
    window.matchMedia = ((query: string) => ({ matches: query === '(hover: none)' })) as unknown as typeof window.matchMedia
    try {
      const { localFolders } = show([SOUNDS, FIELD])
      const remove = () => within(head('Field')).getByTestId('local-folder-remove')
      fireEvent.click(remove())
      expect(localFolders.remove).not.toHaveBeenCalled()
      expect(remove().getAttribute('aria-label')).toBe('Take Field off the list: press again')
      expect(remove().className).toContain('al-cell--armed')
      // The first press on one folder is not the second on another.
      fireEvent.click(within(head('Sounds')).getByTestId('local-folder-remove'))
      expect(localFolders.remove).not.toHaveBeenCalled()
      fireEvent.click(within(head('Sounds')).getByTestId('local-folder-remove'))
      expect(localFolders.remove).toHaveBeenCalledWith('sounds')
      expect(localFolders.remove).toHaveBeenCalledTimes(1)
    } finally {
      window.matchMedia = real
    }
  })

  it('adds a folder with Add folder in the desktop app, and never replaces what is listed', () => {
    const { localFolders } = show([MEMOS, SOUNDS])
    const add = screen.getByTestId('add-local-folder')
    // A plus at the end of the sources, named for a screen reader and in its tooltip.
    expect(add.getAttribute('aria-label')).toBe('Add folder')
    expect(add.title).toBe('Add folder')
    expect(resolveInfo(add)!.text).toContain('The app keeps it listed and watches it.')
    fireEvent.click(add)
    expect(localFolders.add).toHaveBeenCalledTimes(1)
    // Kept by the app: nothing warns that it is listed for now only, and there is nothing to read again by hand.
    expect(screen.queryByTestId('local-folders-kept')).toBeNull()
    expect(screen.queryByTestId('local-folder-look')).toBeNull()
  })

  it('says Adding while a folder is being added, and why the last press added none', () => {
    show([SOUNDS], { busy: true, note: '32 folders are listed, which is as many as are kept. Take one off the list to add another.' })
    const add = screen.getByTestId('add-local-folder') as HTMLButtonElement
    expect(add.getAttribute('aria-label')).toBe('Adding…')
    expect(add.disabled).toBe(true)
    expect(screen.getByTestId('local-folders-note').textContent).toContain('32 folders are listed')
    expect(screen.getByTestId('local-folders-note').getAttribute('role')).toBe('alert')
  })

  it('offers the voice memos folder to be chosen while none is, in the desktop app', () => {
    const chooseMemos = vi.fn()
    show([memosFolder(null), SOUNDS], { chooseMemos })
    expect(within(folder('Voice memos')).getByTestId('local-folder-line').textContent).toContain('Choose the folder your voice memos are recorded into')
    expect(within(head('Voice memos')).queryByTestId('local-folder-name')).toBeNull()
    fireEvent.click(within(head('Voice memos')).getByTestId('local-folder-choose'))
    expect(chooseMemos).toHaveBeenCalledTimes(1)
    // Before the app has answered there is nothing to choose yet.
    cleanup()
    show([memosFolder(null, [], { reading: true })], { chooseMemos })
    expect(screen.queryByTestId('local-folder-choose')).toBeNull()
    expect(screen.getByTestId('local-folder-line').textContent).toBe('Asking the app…')
  })

  it('says under a folder’s head why it cannot be read, in red, and what it holds beyond what is listed', () => {
    const gone = 'The folder is not there now. Its recordings are listed again when it is back.'
    show([memosFolder('Recordings', [], { error: gone }), { ...SOUNDS, more: 40 }, addedFolder('empty', 'Empty', [])])
    const line = (label: string) => within(folder(label)).getByTestId('local-folder-line')
    expect(line('Voice memos').textContent).toBe(gone)
    expect(line('Voice memos').className).toContain('al-list__line--alarm')
    expect(line('Voice memos').getAttribute('role')).toBe('alert')
    expect(line('Sounds').textContent).toBe('It holds 40 more than are listed.')
    expect(line('Sounds').className).not.toContain('al-list__line--alarm')
    expect(line('Empty').textContent).toBe('No audio files in it.')
  })

  describe('in a browser with a folder picker', () => {
    it('has no voice memos folder, keeps a folder listed, and reads one again with its arrow', () => {
      const { localFolders } = show([{ ...SOUNDS, again: true }], { way: 'directory-picker', kept: true })
      expect(folders().map((section) => section.getAttribute('aria-label'))).toEqual(['Sounds'])
      expect(resolveInfo(screen.getByTestId('add-local-folder'))!.text).toContain('This browser keeps it listed, and may ask you to allow it again on a later visit.')
      expect(resolveInfo(screen.getByTestId('browser-tab-local'))!.text).toContain('This browser keeps them listed.')
      expect(screen.queryByTestId('local-folders-kept')).toBeNull()
      fireEvent.click(within(head('Sounds')).getByTestId('local-folder-look'))
      expect(localFolders.look).toHaveBeenCalledWith('sounds')
    })

    it('asks to be allowed again for a folder kept from an earlier visit, from its head or its Allow', () => {
      const waits = addedFolder('sounds', 'Sounds', [], { asks: true, again: true })
      const { localFolders } = show([waits], { way: 'directory-picker', kept: true })
      expect(screen.getByTestId('local-folder-line').textContent).toBe('The browser asks before it reads this folder again. Press Allow.')
      // There is nothing to read again until it is allowed.
      expect(screen.queryByTestId('local-folder-look')).toBeNull()
      fireEvent.click(screen.getByTestId('local-folder-allow'))
      expect(localFolders.allow).toHaveBeenLastCalledWith('sounds')
      fireEvent.click(screen.getByTestId('local-folder-fold'))
      expect(localFolders.allow).toHaveBeenCalledTimes(2)
      // The head asked: it did not fold.
      expect(window.localStorage.getItem(LOCAL_FOLDS_STORAGE_KEY)).toBeNull()
      // It is still one to take off the list.
      expect(screen.getByTestId('local-folder-remove')).toBeTruthy()
    })

    it('has no arrow to read again on a folder whose files came through the file input', () => {
      show([{ ...SOUNDS, again: true }, FIELD], { way: 'directory-picker', kept: true })
      expect(within(head('Sounds')).getByTestId('local-folder-look')).toBeTruthy()
      expect(within(head('Field')).queryByTestId('local-folder-look')).toBeNull()
      expect(resolveInfo(within(head('Field')).getByTestId('local-folder-fold'))!.text).toContain('It is listed until the page closes.')
    })

    it('opens the file input when the picker never appeared', async () => {
      const { localFolders } = show([], { way: 'directory-picker', kept: false, add: vi.fn(async () => 'input' as const) })
      const input = screen.getByTestId('local-file-input') as HTMLInputElement
      const opened = vi.spyOn(input, 'click').mockImplementation(() => {})
      fireEvent.click(screen.getByTestId('add-local-folder'))
      await waitFor(() => expect(opened).toHaveBeenCalledTimes(1))
      expect(localFolders.add).toHaveBeenCalledTimes(1)
      // Storage refused: it says so beside the button.
      expect(screen.getByTestId('local-folders-kept').textContent).toBe('Listed until the page closes')
    })
  })

  describe('in a browser that hands over files and no folder', () => {
    it('adds through the file input in the press itself, and says what is added is listed until the page closes', () => {
      const { localFolders } = show([], { way: 'file-input', kept: false })
      const add = screen.getByTestId('add-local-folder')
      expect(add.getAttribute('aria-label')).toBe('Add files')
      expect(screen.getByTestId('local-folders-kept').textContent).toBe('Listed until the page closes')
      expect(resolveInfo(add)!.text).toContain('They are listed until the page closes')
      expect(screen.getByText('No folder added yet. Add one, and its audio files are listed here.')).toBeTruthy()
      const input = screen.getByTestId('local-file-input') as HTMLInputElement
      const opened = vi.spyOn(input, 'click').mockImplementation(() => {})
      fireEvent.click(add)
      expect(opened).toHaveBeenCalledTimes(1)
      // The empty list has the same press, in words.
      expect(screen.getByTestId('empty-list-way').textContent).toBe('Add files')
      fireEvent.click(screen.getByTestId('empty-list-way'))
      expect(opened).toHaveBeenCalledTimes(2)
      // The picker is the browser's own: the page's way of adding is not asked.
      expect(localFolders.add).not.toHaveBeenCalled()

      const files = [new File(['a'], 'rain.wav', { type: 'audio/wav' }), new File(['b'], 'hum.wav', { type: 'audio/wav' })]
      fireEvent.change(input, { target: { files } })
      expect(localFolders.addFiles).toHaveBeenCalledWith(files)
    })
  })

  it('says in the info view what every control does, in each state a folder can be in', () => {
    const states: [string, readonly LocalFolderView[], Parameters<typeof localPane>[1]][] = [
      ['the app, with memos and folders', [MEMOS, SOUNDS, FIELD], {}],
      ['the app, no memos folder picked', [memosFolder(null), SOUNDS], { chooseMemos: () => {} }],
      ['the app, memos folder gone', [memosFolder('Recordings', [], { error: 'The folder is not there now.' })], {}],
      ['the app, nothing added', [memosFolder('Recordings', [RAIN])], { busy: true, note: 'The app did not answer. Try again.' }],
      ['a picker, kept', [{ ...SOUNDS, again: true }, addedFolder('waits', 'Waits', [], { asks: true, again: true }), addedFolder('reads', 'Reads', [], { reading: true, again: true })], { way: 'directory-picker' }],
      ['a picker, not kept', [{ ...SOUNDS, again: true }], { way: 'directory-picker', kept: false }],
      // The picker never appeared and the file input stood in for it: files only, with nothing to read again.
      ['a picker that never appeared', [SOUNDS], { way: 'directory-picker' }],
      ['a file input', [SOUNDS], { way: 'file-input', kept: false }],
      ['a file input, nothing added', [], { way: 'file-input', kept: false }],
    ]
    for (const [name, list, pane] of states) {
      const { container } = show(list, pane)
      for (const button of screen.queryAllByTestId('local-subfolder-fold')) fireEvent.click(button)
      expect(undescribedControls(container), name).toEqual([])
      cleanup()
      window.localStorage.clear()
    }
  })

  it('lists the local sounds flat, with nothing to add, where the page hands over no folders', () => {
    // A station that controls another lists that station's local sounds: this browser's folders are not among them.
    show([], {}, { localSamples: [BELL, PAD], localFolders: undefined })
    expect(screen.queryByTestId('local-folder-controls')).toBeNull()
    expect(screen.queryByTestId('local-folder')).toBeNull()
    expect(screen.getAllByTestId('sample-row')).toHaveLength(2)
  })
})
