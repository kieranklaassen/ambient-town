// @vitest-environment jsdom
//
// The Plug-ins sheet, on states of the host as the page is handed them: what
// it says of the host, what a press asks of it, and the lists it found.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { PluginHostState } from '@/audio/plugin-host'
import PluginsPanel from '@/pages/live/plugins-panel'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const plugin = (id: string, name: string, isInstrument: boolean, format: string): PluginHostState['plugins'][number] => ({
  id,
  name,
  vendor: 'A maker',
  category: '',
  version: '1',
  isInstrument,
  format,
  file: `/plug-ins/${id}`,
})

const READY: PluginHostState = {
  status: 'ready',
  info: { protocol: 1, name: 'host', version: '1', juce: '9', formats: ['VST3', 'AudioUnit'], platform: 'mac' },
  plugins: [plugin('hall', 'Long hall', false, 'VST3'), plugin('glass', 'Glass voices', true, 'AudioUnit')],
  failed: ['/plug-ins/old.vst3'],
  crashed: ['/plug-ins/Loose.vst3'],
  names: { '/plug-ins/old.vst3': 'Old comb' },
  reasons: { '/plug-ins/old.vst3': 'It is built for another processor.' },
  scanning: null,
  stopped: false,
  error: null,
  buffer: 'auto',
}

function show(state: Partial<PluginHostState> = {}) {
  const asked = { onScan: vi.fn(), onRetry: vi.fn(), onStop: vi.fn(), onBufferChange: vi.fn() }
  const { container } = render(<PluginsPanel state={{ ...READY, ...state }} {...asked} />)
  return { container, ...asked }
}

describe('the Plug-ins sheet', () => {
  it('says what the host found, and lists each plug-in with its maker, its kind and its format', () => {
    show()
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Ready · 1 effect, 1 instrument')
    expect(screen.getAllByTestId('plugin-row').map((row) => [...row.querySelectorAll('.al-panel__words, .al-panel__aside')].map((part) => part.textContent))).toEqual([
      ['Long hall', 'A maker', 'Effect · VST3'],
      ['Glass voices', 'A maker', 'Instrument · AU'],
    ])
  })

  it('scans, scans all over again, and takes another buffer', () => {
    const { onScan, onBufferChange } = show()
    fireEvent.click(screen.getByTestId('plugin-host-scan'))
    fireEvent.click(screen.getByTestId('plugin-host-rescan'))
    expect(onScan.mock.calls).toEqual([[false], [true]])
    const buffer = screen.getByTestId('plugin-host-buffer') as HTMLSelectElement
    fireEvent.change(buffer, { target: { value: buffer.options[1].value } })
    expect(onBufferChange).toHaveBeenCalledTimes(1)
  })

  it('has Stop in the place of Rescan all while a scan runs, and names what it is on', () => {
    const { onStop } = show({ status: 'scanning', scanning: '/plug-ins/Deep field.vst3' })
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Scanning Deep field.vst3')
    expect(screen.queryByTestId('plugin-host-rescan')).toBeNull()
    fireEvent.click(screen.getByTestId('plugin-host-stop'))
    expect(onStop).toHaveBeenCalledTimes(1)
  })

  it('says why a file could not be loaded, under its name, and tries that one again', () => {
    const { onRetry } = show()
    const failed = within(screen.getByTestId('plugin-host-failed'))
    expect(failed.getByTestId('plugin-host-left-out').querySelector('.al-panel__words')?.textContent).toBe('Old comb')
    expect(failed.getByTestId('plugin-host-reason').textContent).toBe('It is built for another processor.')
    fireEvent.click(failed.getByTestId('plugin-host-retry'))
    expect(onRetry).toHaveBeenCalledWith('/plug-ins/old.vst3')
  })

  it('has an info entry for every control, in each state of the host', () => {
    const states: Partial<PluginHostState>[] = [
      {},
      { stopped: true, plugins: [] },
      { status: 'scanning', scanning: 'Deep field', plugins: [], failed: [], crashed: [] },
      { status: 'connecting', info: null, plugins: [], failed: [], crashed: [] },
      { status: 'lost', error: 'The plug-in host has stopped. Restart the app to use plug-ins again.' },
      { status: 'absent', info: null, plugins: [], failed: [], crashed: [] },
    ]
    for (const state of states) {
      const { container } = show(state)
      expect(undescribedControls(container)).toEqual([])
      cleanup()
    }
  })
})
