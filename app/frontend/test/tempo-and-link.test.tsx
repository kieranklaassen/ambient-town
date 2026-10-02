// @vitest-environment jsdom
//
// The transport bar's tempo field and Link cell, and Link's two switches in
// the settings panel.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import SettingsMenu, { linkAudioLabel, type LinkSettings } from '@/pages/live/settings-menu'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Transport, { linkInfo, linkLabel, linkTitle, type LinkCell } from '@/pages/live/transport'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const OFF: LinkCell = { status: 'off', peers: 0, waiting: false, unfollowedBpm: null, offsetBeats: 0 }
const ON: LinkCell = { ...OFF, status: 'on' }

function renderBar(props: Partial<Parameters<typeof Transport>[0]> = {}) {
  const onBpmChange = vi.fn()
  const onLinkToggle = vi.fn()
  function Bar() {
    const [bpm, setBpm] = useState(props.bpm ?? 120)
    return (
      <Transport
        transport="stopped"
        playhead={createPlayheadStore()}
        loopEnabled
        onTransportChange={vi.fn()}
        onLoopEnabledChange={vi.fn()}
        onBpmChange={(next) => {
          setBpm(next)
          onBpmChange(next)
        }}
        onLinkToggle={onLinkToggle}
        {...props}
        bpm={bpm}
      />
    )
  }
  const { container } = render(<Bar />)
  return { onBpmChange, onLinkToggle, container }
}

describe('the tempo field', () => {
  it('shows the tempo, and the loop as long as sixteen bars of it are', () => {
    renderBar({ bpm: 96 })
    expect(screen.getByTestId<HTMLInputElement>('tempo').value).toBe('96')
    expect(screen.getByTestId('playhead-readout').textContent).toBe('00.00/40s')
  })

  it('reads 32 seconds at 120, as the loop always did', () => {
    renderBar()
    expect(screen.getByTestId('playhead-readout').textContent).toBe('00.00/32s')
  })

  it('sets a tempo typed into it, and waits while what is typed is not one yet', () => {
    const { onBpmChange } = renderBar()
    const field = screen.getByTestId<HTMLInputElement>('tempo')
    // "9" on the way to "98": under the slowest tempo, so nothing yet.
    fireEvent.change(field, { target: { value: '9' } })
    expect(onBpmChange).not.toHaveBeenCalled()
    expect(field.value).toBe('9')
    fireEvent.change(field, { target: { value: '98' } })
    expect(onBpmChange).toHaveBeenLastCalledWith(98)
    fireEvent.change(field, { target: { value: '98.5' } })
    expect(onBpmChange).toHaveBeenLastCalledWith(98.5)
    expect(screen.getByTestId('playhead-readout').textContent).toBe('00.00/38.98s')
  })

  it('leaves a tempo past either end alone, and shows the tempo again when the field is left', () => {
    const { onBpmChange } = renderBar()
    const field = screen.getByTestId<HTMLInputElement>('tempo')
    fireEvent.change(field, { target: { value: '500' } })
    expect(onBpmChange).not.toHaveBeenCalled()
    fireEvent.blur(field)
    expect(field.value).toBe('120')
  })

  it('is not there when the bar is given no tempo to set', () => {
    render(
      <Transport
        transport="stopped"
        playhead={createPlayheadStore()}
        loopEnabled
        onTransportChange={vi.fn()}
        onLoopEnabledChange={vi.fn()}
      />,
    )
    expect(screen.queryByTestId('tempo')).toBeNull()
    expect(screen.queryByTestId('transport-link')).toBeNull()
  })
})

describe('the Link cell', () => {
  it('says Link while it is off and counts the others while it is on', () => {
    expect(linkLabel(OFF)).toBe('Link')
    expect(linkLabel(ON)).toBe('0 Links')
    expect(linkLabel({ ...ON, peers: 1 })).toBe('1 Link')
    expect(linkLabel({ ...ON, peers: 3 })).toBe('3 Links')
  })

  it('joins and leaves on a click', () => {
    const { onLinkToggle } = renderBar({ link: OFF })
    const cell = screen.getByTestId('transport-link')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(cell)
    expect(onLinkToggle).toHaveBeenCalledTimes(1)
  })

  it('shows it is on, and how many are in the session', () => {
    renderBar({ link: { ...ON, peers: 2 } })
    const cell = screen.getByTestId('transport-link')
    expect(cell.textContent).toBe('2 Links')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(cell.className).toContain('al-cell--on')
    expect(cell.getAttribute('title')).toContain('In time with 2 other programs')
  })

  it('is there in a browser tab, switched off, and says why', () => {
    const { onLinkToggle } = renderBar({ link: { ...OFF, status: 'absent' } })
    const cell = screen.getByTestId<HTMLButtonElement>('transport-link')
    expect(cell.disabled).toBe(true)
    expect(cell.getAttribute('title')).toContain('desktop app')
    fireEvent.click(cell)
    expect(onLinkToggle).not.toHaveBeenCalled()
  })

  it('says what it is waiting for, what it does not follow, and where the tape was left', () => {
    expect(linkTitle({ ...ON, peers: 1, waiting: true })).toContain('waiting for the bar')
    expect(linkTitle({ ...ON, peers: 1, unfollowedBpm: 300 })).toContain('300 bpm')
    expect(linkTitle({ ...ON, peers: 1, unfollowedBpm: 300 })).toContain('not following')
    expect(linkTitle({ ...ON, peers: 1, offsetBeats: -0.12 })).toContain('0.12 of a beat behind the bar')
    expect(linkTitle({ ...ON, peers: 1, offsetBeats: 0.5 })).toContain('0.50 of a beat ahead of the bar')
    expect(linkTitle({ ...OFF, status: 'unavailable' })).toContain('desktop:host')
    expect(linkTitle(ON)).toContain('Nobody else is in the session yet')
  })
})

describe('what the info view says', () => {
  it('has a sentence for the tempo field and for the Link cell in every state', () => {
    for (const link of [OFF, ON, { ...OFF, status: 'absent' as const }, { ...OFF, status: 'unavailable' as const }]) {
      const { container } = renderBar({ link })
      expect(undescribedControls(container), link.status).toEqual([])
      cleanup()
    }
  })

  it('says of a session what joining it changes', () => {
    expect(linkInfo(OFF)).toBe(`${linkTitle(OFF)}.`)
    expect(linkInfo({ ...ON, peers: 2 })).toContain('Play waits for the bar')
  })
})

describe('Link in the settings panel', () => {
  function renderSettings(link?: Partial<LinkSettings>) {
    const onStartStopSyncChange = vi.fn()
    const onAudioChange = vi.fn()
    const { container } = render(
      <main data-lm-theme="graphite">
        <SettingsMenu
          open
          onOpenChange={vi.fn()}
          scheme="graphite"
          onSchemeChange={vi.fn()}
          onShortcuts={vi.fn()}
          outsideAgent={{
            on: false,
            status: 'off',
            agents: [],
            commands: null,
            desktop: false,
            note: null,
            setOn: vi.fn(),
          }}
          canClear
          onClear={vi.fn()}
          onSignOut={vi.fn()}
          link={
            link && {
              on: true,
              startStopSync: false,
              audio: 'off',
              audioError: null,
              onStartStopSyncChange,
              onAudioChange,
              ...link,
            }
          }
        />
      </main>,
    )
    return { onStartStopSyncChange, onAudioChange, container }
  }

  it('has a sentence in the info view for each of its rows, on and off', () => {
    for (const on of [true, false]) {
      const { container } = renderSettings({ on, audioError: on ? null : 'The session has no room for another channel' })
      expect(undescribedControls(container), String(on)).toEqual([])
      cleanup()
    }
  })

  it('has no Link rows where Link cannot run', () => {
    renderSettings()
    expect(screen.queryByTestId('link-start-stop')).toBeNull()
    expect(screen.queryByTestId('link-audio')).toBeNull()
  })

  it('flips start and stop together, and stays open for the next switch', () => {
    const { onStartStopSyncChange } = renderSettings({})
    const row = screen.getByTestId('link-start-stop')
    expect(row.textContent).toBe('Start and stop togetherOff')
    fireEvent.click(row)
    expect(onStartStopSyncChange).toHaveBeenCalledWith(true)
    expect(screen.getByTestId('settings-panel')).toBeTruthy()
  })

  it('switches Link Audio on and off, and says whether it is sending', () => {
    const { onAudioChange } = renderSettings({ audio: 'open' })
    const row = screen.getByTestId('link-audio')
    expect(row.textContent).toBe('Send audio to LinkSending')
    expect(row.getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(row)
    expect(onAudioChange).toHaveBeenCalledWith(false)
  })

  it('names each state of Link Audio', () => {
    expect((['off', 'waiting', 'connecting', 'open', 'closed'] as const).map(linkAudioLabel)).toEqual([
      'Off',
      'Waiting',
      'Waiting',
      'Sending',
      'Stopped',
    ])
  })

  it('says why Link Audio is not sending when the host said so', () => {
    renderSettings({ audio: 'closed', audioError: 'The plug-in host closed the channel' })
    expect(screen.getByTestId('link-audio').getAttribute('title')).toBe('The plug-in host closed the channel')
  })
})
