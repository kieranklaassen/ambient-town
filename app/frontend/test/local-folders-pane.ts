import { vi } from 'vitest'

import { MEMOS_FOLDER_ID, type LocalFolderView, type LocalFoldersPane } from '@/pages/live/local-folders'
import type { SampleItem } from '@/pages/live/sample-library'

/** A folder the person added, as the Local tree is handed it. */
export function addedFolder(id: string, name: string, samples: readonly SampleItem[], overrides: Partial<LocalFolderView> = {}): LocalFolderView {
  return { id, kind: 'added', name, path: null, samples, error: null, more: 0, asks: false, reading: false, again: false, ...overrides }
}

/** The voice memos folder of the desktop app; `name` null while none is picked. */
export function memosFolder(name: string | null, samples: readonly SampleItem[] = [], overrides: Partial<LocalFolderView> = {}): LocalFolderView {
  return { id: MEMOS_FOLDER_ID, kind: 'memos', name, path: name && `/Users/someone/${name}`, samples, error: null, more: 0, asks: false, reading: false, again: false, ...overrides }
}

/** The folders under Local and what the pane does with them, each press a spy. */
export function localPane(folders: readonly LocalFolderView[], overrides: Partial<LocalFoldersPane> = {}) {
  return {
    folders,
    way: 'app',
    kept: true,
    busy: false,
    note: null,
    add: vi.fn<LocalFoldersPane['add']>(async () => {}),
    addFiles: vi.fn<LocalFoldersPane['addFiles']>(),
    remove: vi.fn<LocalFoldersPane['remove']>(),
    allow: vi.fn<LocalFoldersPane['allow']>(),
    look: vi.fn<LocalFoldersPane['look']>(),
    ...overrides,
  } satisfies LocalFoldersPane
}
