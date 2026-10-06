// @vitest-environment jsdom
//
// The settings panel's Audio rows: where the sound goes out, where the live
// input comes in, the buffer the output is asked for, and what stands in the
// way of the sound.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { findInfo } from '@kieranklaassen/live-mix/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { BUFFER_CHOICES } from '@/audio/audio-output'
import AudioRows, {
  audioNotes,
  audioStatusLine,
  bufferLabel,
  type AudioSettings,
} from '@/pages/live/audio-settings'
import SettingsMenu from '@/pages/live/settings-menu'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

/** A Mac in Chrome with an interface plugged in, audio running on the smallest buffer. */
function audio(overrides: Partial<Omit<AudioSettings, 'output' | 'input'>> & {
  output?: Partial<AudioSettings['output']>
  input?: Partial<AudioSettings['input']>
} = {}): AudioSettings {
  const { output, input, ...rest } = overrides
  return {
    output: {
      supported: true,
      devices: [
        { id: 'speakers', label: 'MacBook Pro Speakers (Built-in)' },
        { id: 'interface', label: 'Scarlett 2i2 USB' },
      ],
      systemLabel: 'MacBook Pro Speakers (Built-in)',
      deviceId: null,
      deviceLabel: null,
      missing: false,
      activeLabel: 'MacBook Pro Speakers (Built-in)',
      namesHidden: false,
      resampledFromHz: null,
      error: null,
      onDeviceChange: vi.fn(),
      onShowNames: vi.fn(),
      ...output,
    },
    input: {
      devices: [
        { id: 'mic', label: 'MacBook Pro Microphone (Built-in)' },
        { id: 'interface-in', label: 'Scarlett 2i2 USB' },
      ],
      deviceId: null,
      onDeviceChange: vi.fn(),
      ...input,
    },
    buffer: 'min',
    runningBuffer: 'min',
    onBufferChange: vi.fn(),
    latency: { sampleRate: 48000, baseLatencySec: 128 / 48000, outputLatencySec: 0.023 },
    onRestart: vi.fn(),
    ...rest,
  }
}

function draw(settings: AudioSettings) {
  const view = render(
    <div data-testid="rows">
      <AudioRows audio={settings} />
    </div>,
  )
  return { ...view, rows: screen.getByTestId('rows') }
}

const info = (element: Element) => findInfo(element, document.body)?.entry.text ?? ''

describe('the Audio rows', () => {
  it('list the outputs under the system output, named as the system has it now', () => {
    const settings = audio()
    draw(settings)
    const select = screen.getByTestId('audio-output-select') as HTMLSelectElement
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'System: MacBook Pro Speakers (Built-in)',
      'MacBook Pro Speakers (Built-in)',
      'Scarlett 2i2 USB',
    ])
    expect(select.value).toBe('system')
    fireEvent.change(select, { target: { value: 'interface' } })
    expect(settings.output.onDeviceChange).toHaveBeenCalledWith('interface')
    fireEvent.change(select, { target: { value: 'system' } })
    expect(settings.output.onDeviceChange).toHaveBeenLastCalledWith(null)
  })

  it('pick the same input as the Mic tab does', () => {
    const settings = audio({ input: { deviceId: 'interface-in' } })
    draw(settings)
    const select = screen.getByTestId('audio-input-select') as HTMLSelectElement
    expect(select.value).toBe('interface-in')
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Default input',
      'MacBook Pro Microphone (Built-in)',
      'Scarlett 2i2 USB',
    ])
    fireEvent.change(select, { target: { value: 'system' } })
    expect(settings.input.onDeviceChange).toHaveBeenCalledWith(null)
    expect(info(select)).toContain('Mic tab')
  })

  it('keep a chosen device in its list while it is unplugged, and say where the sound goes meanwhile', () => {
    draw(
      audio({
        output: { deviceId: 'gone', deviceLabel: 'Apollo Twin', missing: true },
        input: { deviceId: 'gone-in' },
      }),
    )
    const out = screen.getByTestId('audio-output-select') as HTMLSelectElement
    expect(out.value).toBe('gone')
    expect(out.selectedOptions[0].textContent).toBe('Apollo Twin')
    expect((screen.getByTestId('audio-input-select') as HTMLSelectElement).selectedOptions[0].textContent).toBe(
      'Chosen input',
    )
    expect(screen.getByTestId('audio-note-missing').textContent).toBe(
      'Apollo Twin is not connected. Playing on the system output until it is back.',
    )
  })

  it('offer the five buffers, the smallest first, and say what choosing another does', () => {
    const settings = audio()
    draw(settings)
    const group = screen.getByRole('radiogroup', { name: 'Buffer' })
    const cells = within(group).getAllByRole('radio')
    expect(cells.map((cell) => cell.textContent)).toEqual(['Min', '256', '512', '1k', '2k'])
    expect(BUFFER_CHOICES.map(bufferLabel)).toEqual(['Min', '256', '512', '1k', '2k'])
    expect(cells.map((cell) => cell.getAttribute('aria-checked'))).toEqual(['true', 'false', 'false', 'false', 'false'])
    expect(info(cells[0])).toContain('It is the one in use.')
    expect(info(cells[2])).toContain('10.7 ms')
    expect(info(cells[2])).toContain('starts the app again')
    fireEvent.click(cells[2])
    expect(settings.onBufferChange).toHaveBeenCalledWith(512)
  })

  it('say what the output runs at: rate, the buffer the device gave, and the delay on the way out', () => {
    draw(audio())
    expect(screen.getByTestId('audio-status').textContent).toBe('48 kHz · 128 frames · 25.7 ms out')
    expect(audioStatusLine(null)).toBe('Audio has not started.')
    // A browser that reports no figures still has a rate.
    expect(audioStatusLine({ sampleRate: 44100, baseLatencySec: 0, outputLatencySec: 0 })).toBe('44.1 kHz')
  })

  it('show a buffer an agent kept as waiting, with the way to take it', () => {
    const settings = audio({ buffer: 512, runningBuffer: 'min' })
    draw(settings)
    expect(screen.getByTestId('audio-note-buffer-waits').textContent).toBe('512 waits for the app to start again.')
    expect(info(screen.getByTestId('audio-buffer-min'))).toContain('in use until the app starts again')
    fireEvent.click(screen.getByTestId('audio-restart'))
    expect(settings.onRestart).toHaveBeenCalledTimes(1)
  })

  it('say what the output gave when it is not the size asked for', () => {
    // Chromium on Linux gives 10 ms for anything above the smallest.
    draw(
      audio({
        buffer: 256,
        runningBuffer: 256,
        latency: { sampleRate: 44100, baseLatencySec: 0.01, outputLatencySec: 0.03 },
      }),
    )
    expect(screen.getByTestId('audio-status').textContent).toBe('44.1 kHz · 441 frames · 40.0 ms out')
    expect(screen.getByTestId('audio-note-buffer-given').textContent).toBe('Asked for 256 frames; this output gave 441.')
    expect(info(screen.getByTestId('audio-note-buffer-given'))).toContain('takes only its own buffer sizes')
    // Nothing waits: the size chosen is the one asked for.
    expect(screen.queryByTestId('audio-restart')).toBeNull()
    cleanup()

    // A device whose smallest buffer is not one render quantum.
    draw(audio({ latency: { sampleRate: 48000, baseLatencySec: 0.01, outputLatencySec: 0.02 } }))
    expect(screen.getByTestId('audio-note-buffer-given').textContent).toBe(
      'The smallest buffer this output gives is 480 frames.',
    )
    cleanup()

    // The size asked for: nothing to add.
    draw(
      audio({
        buffer: 256,
        runningBuffer: 256,
        latency: { sampleRate: 48000, baseLatencySec: 256 / 48000, outputLatencySec: 0.023 },
      }),
    )
    expect(screen.queryByTestId('audio-note-buffer-given')).toBeNull()
  })

  it('have nothing to start again for while what runs is what was chosen', () => {
    draw(audio())
    expect(screen.queryByTestId('audio-restart')).toBeNull()
    expect(screen.queryByTestId('audio-show-names')).toBeNull()
    expect(audioNotes(audio())).toEqual([])
  })

  it('say when a headset is in call mode, which no buffer mends', () => {
    // As found on the Mac this was written for: the headset's own microphone was the input.
    draw(
      audio({
        output: { activeLabel: 'HDB 630 (Bluetooth)', systemLabel: 'HDB 630 (Bluetooth)' },
        latency: { sampleRate: 16000, baseLatencySec: 128 / 16000, outputLatencySec: 0.018 },
      }),
    )
    expect(screen.getByTestId('audio-note-call-mode').textContent).toBe(
      'The output runs at 16 kHz: a headset in call mode. Pick another input or output.',
    )
    expect(screen.queryByTestId('audio-note-bluetooth')).toBeNull()
    expect(screen.getByTestId('audio-status').textContent).toBe('16 kHz · 128 frames · 26.0 ms out')
  })

  it('say so too when the headset dropped to call mode after the app had started', () => {
    // The app runs on at 48 kHz; the live input opened the headset's microphone, and the headset now plays at 16.
    draw(
      audio({
        output: { activeLabel: 'HDB 630 (Bluetooth)', systemLabel: 'HDB 630 (Bluetooth)', resampledFromHz: 16000 },
      }),
    )
    expect(screen.getByTestId('audio-note-call-mode').textContent).toBe(
      'The output runs at 16 kHz: a headset in call mode. Pick another input or output.',
    )
    expect(screen.queryByTestId('audio-note-bluetooth')).toBeNull()
    expect(screen.queryByTestId('audio-note-resampled')).toBeNull()
  })

  it('say no such thing of the output the sound was moved to from a headset in call mode', () => {
    // Started on the headset at 16 kHz; the sound has since been moved to the speakers, which run at 48.
    draw(
      audio({
        output: { resampledFromHz: 48000 },
        latency: { sampleRate: 16000, baseLatencySec: 128 / 16000, outputLatencySec: 0.018 },
      }),
    )
    expect(screen.queryByTestId('audio-note-call-mode')).toBeNull()
    expect(screen.getByTestId('audio-note-resampled').textContent).toBe(
      'This output runs at 48 kHz, the app at 16 kHz until it starts again.',
    )
    expect(screen.getByTestId('audio-restart')).toBeTruthy()
  })

  it('say that Bluetooth adds a delay the figures cannot see', () => {
    draw(audio({ output: { activeLabel: 'HDB 630 (Bluetooth)' } }))
    expect(screen.getByTestId('audio-note-bluetooth').textContent).toContain('Bluetooth adds a delay')
  })

  it('say when the output runs at another rate than the app, and offer to start again on it', () => {
    const settings = audio({
      output: { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', activeLabel: 'Scarlett 2i2 USB', resampledFromHz: 96000 },
    })
    draw(settings)
    expect(screen.getByTestId('audio-note-resampled').textContent).toBe(
      'This output runs at 96 kHz, the app at 48 kHz until it starts again.',
    )
    expect(screen.getByTestId('audio-restart')).toBeTruthy()
  })

  it('offer to ask for device names while the browser hides them', () => {
    const settings = audio({ output: { devices: [], systemLabel: null, activeLabel: null, namesHidden: true } })
    draw(settings)
    const select = screen.getByTestId('audio-output-select') as HTMLSelectElement
    expect([...select.options].map((option) => option.textContent)).toEqual(['System output'])
    expect(info(select)).toContain('Show device names')
    fireEvent.click(screen.getByTestId('audio-show-names'))
    expect(settings.output.onShowNames).toHaveBeenCalledTimes(1)
  })

  it('lock the output where the browser cannot choose one, and say where to choose it instead', () => {
    draw(audio({ output: { supported: false, devices: [], systemLabel: null, activeLabel: null } }))
    const select = screen.getByTestId('audio-output-select') as HTMLSelectElement
    expect(select.disabled).toBe(true)
    expect(info(select)).toContain('system sound settings')
    expect(screen.queryByTestId('audio-show-names')).toBeNull()
  })

  it('pass on what the browser said when the output would not move', () => {
    draw(audio({ output: { error: 'NotFoundError: the device is not found.' } }))
    expect(screen.getByTestId('audio-note-error').textContent).toBe('NotFoundError: the device is not found.')
  })

  it('say in the info view what every control does, in every state', () => {
    for (const settings of [
      audio(),
      audio({ buffer: 1024, runningBuffer: 'min' }),
      audio({ output: { devices: [], systemLabel: null, activeLabel: null, namesHidden: true }, latency: null }),
      audio({ output: { supported: false, devices: [], error: 'refused', missing: true, deviceId: 'gone' } }),
      audio({ output: { resampledFromHz: 44100, activeLabel: 'AirPods' } }),
    ]) {
      const { rows, unmount } = draw(settings)
      expect(undescribedControls(rows)).toEqual([])
      // Every line of text there has its own entry too, short enough for the box.
      for (const line of rows.querySelectorAll('p, span')) {
        expect(info(line).length).toBeGreaterThan(20)
        expect(info(line).length).toBeLessThanOrEqual(330)
      }
      for (const control of rows.querySelectorAll('button, select')) {
        expect(info(control).length).toBeLessThanOrEqual(330)
      }
      unmount()
    }
  })
})

describe('the Audio rows in the settings panel', () => {
  function panel(settings: AudioSettings) {
    function Shell() {
      const [open, setOpen] = useState(true)
      return (
        <main data-lm-theme="graphite">
          <SettingsMenu
            open={open}
            onOpenChange={setOpen}
            scheme="graphite"
            onSchemeChange={() => {}}
            onShortcuts={() => {}}
            outsideAgent={{ on: false, status: 'off', agents: [], commands: null, desktop: false, note: null, setOn: () => {} }}
            canClear={false}
            onClear={() => {}}
            onSignOut={() => {}}
            audio={settings}
          />
        </main>
      )
    }
    render(<Shell />)
    return screen.getByTestId('settings-panel')
  }

  it('sit under the colour scheme, and every control of the panel is still described', () => {
    const settings = panel(audio())
    expect(within(settings).getByTestId('audio-output-select')).toBeTruthy()
    expect(undescribedControls(settings)).toEqual([])
  })

  it('leave the arrow keys to a list of devices, and walk on from it with Tab', () => {
    const settings = panel(audio())
    const out = within(settings).getByTestId('audio-output-select')
    const into = within(settings).getByTestId('audio-input-select')
    // The window walks the rows of the section that shows, so Audio is picked first.
    fireEvent.click(within(settings).getByTestId('settings-section-audio'))
    out.focus()
    // An arrow in the list picks a device: the panel does not take it for a step to the next row.
    expect(fireEvent.keyDown(out, { key: 'ArrowDown' })).toBe(true)
    expect(document.activeElement).toBe(out)
    // Tab moves on to the next row, which is the input's list.
    expect(fireEvent.keyDown(out, { key: 'Tab' })).toBe(false)
    expect(document.activeElement).toBe(into)
    // And the arrows walk on from a cell that is not a list.
    const min = within(settings).getByTestId('audio-buffer-min')
    min.focus()
    fireEvent.keyDown(min, { key: 'ArrowRight' })
    expect(document.activeElement).toBe(within(settings).getByTestId('audio-buffer-256'))
  })
})
