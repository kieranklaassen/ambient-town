// @vitest-environment jsdom
//
// The Local tab while the desktop app watches a folder: its recordings are
// rows like any other local sound, the newest first, and a line under the
// tab's own row says which folder they come from. In a browser, which watches
// nothing, the tab is as it was.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import SampleBrowser, { type BrowserView } from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'
import { watchedIds, watchedSamples, type WatchedFile, type WatchedFolderStatus } from '@/pages/live/watched-folder'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

type Props = ComponentProps<typeof SampleBrowser>

const recording = (letter: string, name: string, modified: number): WatchedFile => ({
  key: letter.repeat(32),
  name,
  former: [],
  size: 4000,
  modified,
})
const FILES = [recording('a', 'Kitchen hum.m4a', 1000), recording('b', 'Rain on the roof.m4a', 2000)]
const RECORDINGS: WatchedFolderStatus = {
  folder: { name: 'Recordings', path: '/Users/someone/Recordings' },
  files: FILES,
  error: null,
  more: 0,
}
const NOT_WATCHING: WatchedFolderStatus = { folder: null, files: [], error: null, more: 0 }
const SHUT_OUT = 'The folder is not there now. Its recordings are listed again when it is back.'
const WATCHED = watchedSamples(FILES, watchedIds(FILES, new Map(), [], []))
const OPENED: SampleItem = { id: -9, name: 'Air.aif', url: 'blob:Air.aif' }
const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [],
    localSamples: WATCHED,
    watchedFolder: RECORDINGS,
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    onLocalSamplesChange: vi.fn<Props['onLocalSamplesChange']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    ...overrides,
  } satisfies Props
  const view = render(<SampleBrowser {...props} />)
  return { props, ...view }
}

const names = () => screen.getAllByTestId('sample-row').map((row) => within(row).getByText(/\.\w+$/).textContent)
const line = () => screen.queryByTestId('watched-folder-line')

describe('the Local tab while a folder is watched', () => {
  it('lists the folder’s recordings as rows, the newest first, with no folder opened by hand', () => {
    show()
    expect(names()).toEqual(['Rain on the roof.m4a', 'Kitchen hum.m4a'])
    // No folder was opened here, so there is none to close.
    expect(screen.queryByTestId('clear-local-folder')).toBeNull()
  })

  it('says under its own row which folder is watched and how much it holds', () => {
    show()
    expect(line()!.textContent).toBe('Watching Recordings · 2 audio files')
    expect(line()!.getAttribute('title')).toBe('/Users/someone/Recordings')
    expect(line()!.className).not.toContain('al-head__line--alarm')
    const info = resolveInfo(line()!)!
    expect(info.title).toBe('Watched folder')
    expect(info.text).toContain('The app watches Recordings')
    expect(info.text).toContain('Settings has the folder and Stop watching.')
  })

  it('says why in red when the folder cannot be read, in whole', () => {
    show({ localSamples: [], watchedFolder: { ...RECORDINGS, files: [], error: SHUT_OUT } })
    expect(line()!.textContent).toBe(SHUT_OUT)
    expect(line()!.className).toContain('al-head__line--alarm')
    // A reason is read, so it wraps where a count is cut short.
    expect(line()!.className).not.toContain('al-head__line--one')
  })

  it('picks a recording as the brush like any local sound', () => {
    const { props } = show()
    fireEvent.click(screen.getAllByTestId('sample-row')[0])
    expect(props.onPickBrush).toHaveBeenCalledWith(WATCHED[0])
  })

  it('keeps the watched folder’s rows beside those of a folder opened by hand, and says Clear leaves them', () => {
    show({ localSamples: [...WATCHED, OPENED], localFolderName: 'Sounds' })
    expect(names()).toEqual(['Rain on the roof.m4a', 'Kitchen hum.m4a', 'Air.aif'])
    expect(resolveInfo(screen.getByTestId('clear-local-folder'))!.text).toContain('The watched folder’s stay: Settings has Stop watching.')
  })

  it('has no line while the desktop app watches nothing, and says on the tab where a watched folder would show', () => {
    show({ localSamples: [], watchedFolder: NOT_WATCHING })
    expect(line()).toBeNull()
    expect(resolveInfo(screen.getByTestId('browser-tab-local'))!.text).toContain('A folder watched from Settings is listed here by itself.')
  })

  it('has no line before the app has answered', () => {
    show({ localSamples: [], watchedFolder: null })
    expect(line()).toBeNull()
  })

  it('is as it was in a browser: no line, and no word of a watched folder', () => {
    show({ localSamples: [OPENED], localFolderName: 'Sounds', watchedFolder: undefined })
    expect(line()).toBeNull()
    expect(resolveInfo(screen.getByTestId('browser-tab-local'))!.text).not.toContain('watched')
    expect(resolveInfo(screen.getByTestId('clear-local-folder'))!.text).toContain('Closes the folder and empties this list.')
  })

  it('says in the info view what every control does, in each state the folder can be in', () => {
    for (const watchedFolder of [RECORDINGS, { ...RECORDINGS, more: 40 }, { ...RECORDINGS, files: [], error: SHUT_OUT }, NOT_WATCHING, null]) {
      const { container } = show({ watchedFolder, localSamples: watchedFolder?.files.length ? [...WATCHED, OPENED] : [OPENED], localFolderName: 'Sounds' })
      expect(undescribedControls(container), JSON.stringify(watchedFolder)).toEqual([])
      cleanup()
    }
  })
})
