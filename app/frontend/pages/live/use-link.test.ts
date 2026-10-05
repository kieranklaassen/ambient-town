// @vitest-environment jsdom
//
// Ableton Link on a remote. The piece on a remote's field is the main
// station's, so a Link session this machine is in writes nothing of it.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { LinkSync, type LinkField } from '@/audio/link-sync'
import type { PluginHost, PluginHostState } from '@/audio/plugin-host'

import { useLink } from './use-link'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
})

describe('useLink on a remote', () => {
  it('lets a session of this machine set neither the tempo nor the timeline of the main station\'s piece', async () => {
    // What the hook hands Link to write the field with.
    const given: { field: LinkField | null } = { field: null }
    vi.spyOn(LinkSync, 'open').mockImplementation(async (_client, field) => {
      given.field = field
      return { dispose: () => {}, onChange: () => () => {}, state: null } as unknown as LinkSync
    })
    const setTempo = vi.fn()
    const setPlaying = vi.fn()
    const station = { follows: true }
    const host = { connection: {} } as unknown as PluginHost
    const hostState = { status: 'ready' } as unknown as PluginHostState
    renderHook(() =>
      useLink({
        host,
        hostState,
        storage: null,
        field: { engine: () => null, bpm: () => 90, setTempo, setPlaying },
        remote: () => station.follows,
      }),
    )
    await act(async () => {})
    const field = given.field!

    field.setTempo(120)
    field.setPlaying(true)
    expect(setTempo).not.toHaveBeenCalled()
    expect(setPlaying).not.toHaveBeenCalled()

    // Where the station plays its own piece, the session sets both as it did.
    station.follows = false
    field.setTempo(120)
    field.setPlaying(true)
    expect(setTempo).toHaveBeenCalledWith(120)
    expect(setPlaying).toHaveBeenCalledWith(true)
  })
})
