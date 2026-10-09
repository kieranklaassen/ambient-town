// @vitest-environment jsdom
//
// The Library tab of the browser's samples: the account's library, the same
// list on the website and in the desktop app, with the row that uploads a
// file to it and the × that deletes one.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { LIBRARY_UNAVAILABLE, type AccountLibrary } from '@/pages/live/account-library'
import SampleBrowser from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

type Props = ComponentProps<typeof SampleBrowser>

const RAIN: SampleItem = { id: 12, name: 'Rain', url: '/library/12/audio' }

/** The account's library as the page hands it to the browser, signed in. */
function library(patch: Partial<NonNullable<Props['library']>> = {}): NonNullable<Props['library']> {
  return {
    state: 'ready',
    busy: false,
    error: null,
    add: vi.fn<AccountLibrary['add']>(async () => {}),
    remove: vi.fn<AccountLibrary['remove']>(async () => {}),
    ...patch,
  }
}

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [RAIN],
    view: { mode: 'samples', tab: 'library' },
    localSamples: [],
    localFolderName: null,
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
  return { props, ...render(<SampleBrowser {...props} />) }
}

const form = () => screen.getByTestId('sample-upload-form')
const FILE = new File([new Uint8Array(8)], 'bell.wav', { type: 'audio/wav' })

function choose(file: File, name = '') {
  fireEvent.change(form().querySelector('input[type="file"]')!, { target: { files: [file] } })
  if (name) fireEvent.change(screen.getByLabelText('Sample name'), { target: { value: name } })
}

describe('SampleBrowser Library tab', () => {
  it('uploads the chosen file to the account’s library under the name given, and empties the row', async () => {
    const account = library()
    const { container } = show({ library: account })
    expect((screen.getByText('Upload') as HTMLButtonElement).disabled).toBe(true)
    choose(FILE, ' Night bell ')
    expect(form().textContent).toContain('bell.wav')
    await act(async () => {
      fireEvent.submit(form())
    })
    expect(account.add).toHaveBeenCalledExactlyOnceWith('Night bell', FILE)
    expect(form().textContent).not.toContain('bell.wav')
    expect((screen.getByLabelText('Sample name') as HTMLInputElement).value).toBe('')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says why the library refused a file, and keeps the row as it was for another try', async () => {
    const account = library({ add: vi.fn<AccountLibrary['add']>(async () => Promise.reject(new Error('Audio file must be an audio file'))) })
    const view = show({ library: account })
    choose(FILE, 'Night bell')
    await act(async () => {
      fireEvent.submit(form())
    })
    expect(form().textContent).toContain('bell.wav')
    // The page holds what the server said, and hands it back.
    view.rerender(<SampleBrowser {...view.props} library={{ ...account, error: 'Audio file must be an audio file' }} />)
    expect(screen.getByTestId('library-error').textContent).toBe('Audio file must be an audio file')
    expect(screen.getByTestId('library-error').getAttribute('role')).toBe('alert')
  })

  it('holds Upload while a file is on its way', () => {
    show({ library: library({ busy: true }) })
    choose(FILE)
    expect((screen.getByText('Upload') as HTMLButtonElement).disabled).toBe(true)
  })

  it('deletes a sound of the library with the × on its row', () => {
    const account = library()
    const { container } = show({ library: account })
    fireEvent.click(screen.getByTestId('library-delete'))
    expect(account.remove).toHaveBeenCalledExactlyOnceWith(12)
    expect(undescribedControls(container)).toEqual([])
  })

  it('says to sign in where nobody is, with no row to upload on and no ×', () => {
    const { container } = show({ samples: [], library: library({ state: 'signed-out' }) })
    expect(screen.getByTestId('library-signed-out').textContent).toBe(LIBRARY_UNAVAILABLE['signed-out'])
    expect(screen.queryByTestId('sample-upload-form')).toBeNull()
    expect(screen.queryByTestId('library-delete')).toBeNull()
    expect(undescribedControls(container)).toEqual([])
  })

  it('says there is no account where the page has none, when a file is uploaded', () => {
    // A page with no server is handed a library all the same, one with nothing behind it: the static build is.
    const add = vi.fn<AccountLibrary['add']>(async () => Promise.reject(new Error(LIBRARY_UNAVAILABLE['no-server'])))
    for (const account of [undefined, library({ state: 'no-server', add })]) {
      const view = show({ samples: [], library: account })
      expect(screen.queryByTestId('library-delete')).toBeNull()
      expect(screen.queryByTestId('library-error')).toBeNull()
      choose(FILE)
      fireEvent.submit(form())
      expect(screen.getByTestId('library-error').textContent).toBe(LIBRARY_UNAVAILABLE['no-server'])
      view.unmount()
    }
    expect(add).not.toHaveBeenCalled()
  })
})
