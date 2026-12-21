// @vitest-environment jsdom
//
// The transport bar without a tempo cell, its Link cell, which says what the
// tempo is, the arrow beside it with Link's menu, and Link's two switches in
// the settings panel.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import SettingsMenu, { linkAudioLabel, type LinkSettings } from '@/pages/live/settings-menu'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Transport, {
  linkAudioStands,
  linkInfo,
  linkLabel,
  linkPeerRows,
  linkTitle,
  tempoLine,
  type LinkCell,
  type LinkMenu,
} from '@/pages/live/transport'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const OFF: LinkCell = { status: 'off', peers: 0, waiting: false, unfollowedBpm: null, offsetBeats: 0 }
const ON: LinkCell = { ...OFF, status: 'on' }

function renderBar(props: Partial<Parameters<typeof Transport>[0]> = {}) {
  const onLinkToggle = vi.fn()
  const { container } = render(
    <Transport
      transport="stopped"
      playhead={createPlayheadStore()}
      loopEnabled
      onTransportChange={vi.fn()}
      onLoopEnabledChange={vi.fn()}
      onLinkToggle={onLinkToggle}
      bpm={120}
      {...props}
    />,
  )
  return { onLinkToggle, container }
}

describe('the tempo, which has no cell in the bar', () => {
  it('is not a field of the bar in any state: Find and the agent set it', () => {
    for (const link of [undefined, OFF, ON, { ...OFF, status: 'absent' as const }]) {
      const { container } = renderBar({ bpm: 96, link })
      expect(screen.queryByTestId('tempo')).toBeNull()
      expect(screen.queryByLabelText('Tempo')).toBeNull()
      // Nothing in the bar is typed into, and nothing in it reads "bpm".
      expect(container.querySelectorAll('input')).toHaveLength(0)
      expect(container.textContent).not.toMatch(/bpm/i)
      cleanup()
    }
  })

  it('still makes the loop as long as the piece is at that tempo, in minutes and seconds', () => {
    renderBar({ bpm: 96 })
    expect(screen.getByTestId('playhead-readout').textContent).toBe('0:00.00/ 0:40')
    cleanup()
    renderBar()
    expect(screen.getByTestId('playhead-readout').textContent).toBe('0:00.00/ 0:32')
    cleanup()
    renderBar({ bpm: 98.5 })
    expect(screen.getByTestId('playhead-readout').textContent).toBe('0:00.00/ 0:38.98')
  })

  it('gives a long piece the figures its length is written with, so neither number runs out of the readout or moves the bar', () => {
    const tape = { speed: 1, held: false, locked: false, onPointerDown: vi.fn(), onPointerMove: vi.fn(), onPointerUp: vi.fn(), answered: () => false }
    const lengthRoom = () => (screen.getByTestId('playhead-readout').lastElementChild!.lastElementChild as HTMLElement).style.minWidth
    // 256 bars at 98 bpm are ten minutes and 26.94 seconds: more figures than the drift has.
    renderBar({ bpm: 98, bars: 256, tape })
    const readout = screen.getByTestId('playhead-readout')
    expect(readout.textContent).toBe('0:00.00/ 10:26.94')
    expect((readout.firstElementChild as HTMLElement).dataset.figures).toBe('00:00.00')
    expect(lengthRoom()).toBe('8ch')
    cleanup()
    // A hand on the tape puts the drift where the length was, as wide.
    renderBar({ bpm: 98, bars: 256, tape: { ...tape, held: true } })
    expect(screen.getByTestId('tape-speed').style.minWidth).toBe('8ch')
    cleanup()
    // A short piece keeps the five the drift needs, and its time the seven of a piece under ten minutes.
    renderBar({ tape })
    expect(lengthRoom()).toBe('5ch')
    expect(screen.getByTestId('playhead-readout').textContent).toBe('0:00.00/ 0:32')
  })

  it('says how long the loop is in minutes and seconds, and neither bars nor beats', () => {
    renderBar({ bpm: 96 })
    const loop = resolveInfo(screen.getByTestId('transport-loop'), document.body)
    expect(loop?.text).toContain('reaches its end, at 0:40')
    expect(loop?.text).not.toMatch(/\bbars?\b|\bbeats?\b/)
  })

  it('is said by the Link cell, with where it is set, in every state of Link', () => {
    expect(tempoLine(98.5, true)).toBe('The tempo is 98.5 bpm. Find (⌘+K) sets it, typed as "tempo 96", and so does the agent')
    expect(tempoLine(120, false)).toContain('Find (Ctrl+K)')
    for (const link of [OFF, ON, { ...OFF, status: 'absent' as const }, { ...OFF, status: 'unavailable' as const }]) {
      renderBar({ bpm: 98.5, link })
      const cell = screen.getByTestId('transport-link')
      expect(cell.getAttribute('title'), link.status).toContain('The tempo is 98.5 bpm. Find (')
      expect(cell.getAttribute('title'), link.status).toBe(linkTitle(link, 98.5))
      const info = resolveInfo(cell, document.body)
      expect(info?.text, link.status).toContain('The tempo is 98.5 bpm')
      expect(info?.text, link.status).toContain('typed as "tempo 96", and so does the agent, anywhere from 40 to 240')
      cleanup()
    }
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
  it('has a sentence for the Link cell in every state', () => {
    for (const link of [OFF, ON, { ...OFF, status: 'absent' as const }, { ...OFF, status: 'unavailable' as const }]) {
      const { container } = renderBar({ link })
      expect(undescribedControls(container), link.status).toEqual([])
      cleanup()
    }
  })

  it('says of a session what joining it changes', () => {
    expect(linkInfo(OFF)).toBe(`${linkTitle(OFF)}.`)
    expect(linkInfo({ ...ON, peers: 2 })).toContain('Play waits for the bar')
    // With the tempo handed over, the tooltip and the info view both end on it.
    expect(linkTitle(OFF, 120)).toBe(`${linkTitle(OFF)}. ${tempoLine(120)}`)
    expect(linkInfo(OFF, 120).split('\n')[0]).toBe(`${linkTitle(OFF)}.`)
  })
})

describe("the arrow beside the Link cell, and Link's menu", () => {
  function menu(over: Partial<LinkMenu> = {}): LinkMenu {
    return {
      startStopSync: false,
      audio: 'off',
      audioError: null,
      named: [],
      onStartStopSyncChange: vi.fn(),
      onAudioChange: vi.fn(),
      onConfigure: vi.fn(),
      ...over,
    }
  }

  // A panel hangs in the themed shell, which is what the page renders the bar in.
  function renderInShell(link: LinkCell, linkMenu?: LinkMenu) {
    return render(
      <div data-lm-theme="graphite">
        <Transport
          transport="stopped"
          playhead={createPlayheadStore()}
          loopEnabled
          onTransportChange={vi.fn()}
          onLoopEnabledChange={vi.fn()}
          onLinkToggle={vi.fn()}
          bpm={120}
          link={link}
          linkMenu={linkMenu}
        />
      </div>,
    )
  }

  const rows = () => [...screen.getByTestId('transport-link-menu-panel').querySelectorAll('li')].map((row) => row.textContent)

  it('is a button of its own after the Link cell, lit with it while Link is on', () => {
    renderInShell({ ...ON, peers: 1 }, menu())
    const cell = screen.getByTestId('transport-link')
    const arrow = screen.getByTestId('transport-link-menu')
    expect(cell.nextElementSibling).toBe(arrow)
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(arrow.hasAttribute('data-on')).toBe(true)
    cleanup()
    renderInShell(OFF, menu())
    expect(screen.getByTestId('transport-link-menu').hasAttribute('data-on')).toBe(false)
  })

  it('opens the menu and leaves joining and leaving to the Link cell', () => {
    const onLinkToggle = vi.fn()
    render(
      <div data-lm-theme="graphite">
        <Transport
          transport="stopped"
          playhead={createPlayheadStore()}
          loopEnabled
          onTransportChange={vi.fn()}
          onLoopEnabledChange={vi.fn()}
          onLinkToggle={onLinkToggle}
          bpm={120}
          link={OFF}
          linkMenu={menu()}
        />
      </div>,
    )
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    expect(onLinkToggle).not.toHaveBeenCalled()
    expect(rows()).toEqual(['Link Start Stop Sync', 'Link Audio', 'Configure Link…'])
  })

  it('ticks what is on, and a press on a row switches it', () => {
    const linkMenu = menu({ startStopSync: true })
    renderInShell(ON, linkMenu)
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    const sync = screen.getByTestId('link-menu-start-stop')
    const audio = screen.getByTestId('link-menu-audio')
    expect(sync.textContent).toBe('Link Start Stop Sync')
    // Each row has the tick's place, so the words are in line whether it is on or not.
    expect([sync, audio].map((row) => row.querySelector('.al-panel__tick') !== null)).toEqual([true, true])
    expect([sync, audio].map((row) => row.querySelector('.al-panel__tick path') !== null)).toEqual([true, false])
    expect(sync.getAttribute('aria-pressed')).toBe('true')
    expect(audio.textContent).toBe('Link Audio')
    expect(audio.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(sync)
    expect(linkMenu.onStartStopSyncChange).toHaveBeenCalledWith(false)
    fireEvent.click(audio)
    expect(linkMenu.onAudioChange).toHaveBeenCalledWith(true)
  })

  it('says at the row\'s end when Link Audio is on and not sending', () => {
    expect(linkAudioStands('off')).toBe('')
    expect(linkAudioStands('open')).toBe('')
    expect(linkAudioStands('waiting')).toBe('Waiting')
    expect(linkAudioStands('connecting')).toBe('Waiting')
    expect(linkAudioStands('closed')).toBe('Stopped')
    renderInShell(ON, menu({ audio: 'waiting', audioError: 'No output device' }))
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    const audio = screen.getByTestId('link-menu-audio')
    expect(audio.textContent).toBe('Link AudioWaiting')
    expect(audio.getAttribute('title')).toBe('No output device')
  })

  it('names the programs that have a name, each once, and counts the rest', () => {
    expect(linkPeerRows(0, [])).toEqual([])
    expect(linkPeerRows(1, [])).toEqual([{ name: '1 program', stands: 'In time' }])
    expect(linkPeerRows(3, [])).toEqual([{ name: '3 programs', stands: 'In time' }])
    expect(linkPeerRows(1, ['Studio', 'Studio'])).toEqual([{ name: 'Studio', stands: 'Connected' }])
    expect(linkPeerRows(3, ['Studio'])).toEqual([
      { name: 'Studio', stands: 'Connected' },
      { name: '2 other programs', stands: 'In time' },
    ])
    // A name with no peer counted yet is still a program that sends: it is listed, and nothing is counted below zero.
    expect(linkPeerRows(0, ['Studio'])).toEqual([{ name: 'Studio', stands: 'Connected' }])
    renderInShell({ ...ON, peers: 2 }, menu({ named: ['Studio'] }))
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    expect(rows()).toEqual([
      'Link Start Stop Sync',
      'Link Audio',
      'StudioConnected',
      '1 other programIn time',
      'Configure Link…',
    ])
  })

  it('lists nobody while Link is off, whatever was last heard of', () => {
    renderInShell({ ...OFF, peers: 2 }, menu({ named: ['Studio'] }))
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    expect(screen.queryAllByTestId('link-menu-peer')).toHaveLength(0)
  })

  it('goes to the settings from its last row, and shuts', () => {
    const linkMenu = menu()
    renderInShell(ON, linkMenu)
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    fireEvent.click(screen.getByTestId('link-menu-configure'))
    expect(linkMenu.onConfigure).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('transport-link-menu-panel')).toBeNull()
  })

  it('stays shut when Link comes back after it went away with the menu open', () => {
    const linkMenu = menu()
    const bar = (link: LinkCell, shown?: LinkMenu) => (
      <div data-lm-theme="graphite">
        <Transport
          transport="stopped"
          playhead={createPlayheadStore()}
          loopEnabled
          onTransportChange={vi.fn()}
          onLoopEnabledChange={vi.fn()}
          onLinkToggle={vi.fn()}
          bpm={120}
          link={link}
          linkMenu={shown}
        />
      </div>
    )
    const { rerender } = render(bar(ON, linkMenu))
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    expect(screen.queryByTestId('transport-link-menu-panel')).not.toBeNull()
    // The plug-in host went away and took Link with it: the arrow is switched off and the menu is gone.
    rerender(bar({ ...OFF, status: 'unavailable' }))
    expect(screen.queryByTestId('transport-link-menu-panel')).toBeNull()
    expect(screen.getByTestId<HTMLButtonElement>('transport-link-menu').disabled).toBe(true)
    // The host is back. Nobody pressed the arrow: the menu does not come up by itself and take the keys.
    rerender(bar(OFF, linkMenu))
    expect(screen.queryByTestId('transport-link-menu-panel')).toBeNull()
    expect(screen.getByTestId('transport-link-menu').getAttribute('aria-expanded')).toBe('false')
    // A press opens it as ever.
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    expect(screen.queryByTestId('transport-link-menu-panel')).not.toBeNull()
  })

  it('is there and does nothing where Link cannot run', () => {
    for (const status of ['absent', 'unavailable'] as const) {
      renderInShell({ ...OFF, status }, menu())
      const arrow = screen.getByTestId<HTMLButtonElement>('transport-link-menu')
      expect(arrow.disabled).toBe(true)
      fireEvent.click(arrow)
      expect(screen.queryByTestId('transport-link-menu-panel')).toBeNull()
      cleanup()
    }
    renderInShell(OFF)
    expect(screen.getByTestId<HTMLButtonElement>('transport-link-menu').disabled).toBe(true)
  })

  it('has every row described for the info view', () => {
    const { container } = renderInShell({ ...ON, peers: 1 }, menu({ named: ['Studio'] }))
    fireEvent.click(screen.getByTestId('transport-link-menu'))
    expect(undescribedControls(container)).toEqual([])
    expect(resolveInfo(screen.getByTestId('transport-link-menu'))?.title).toBe('Link menu')
    expect(resolveInfo(screen.getByTestId('link-menu-configure'))?.title).toBe('Configure Link')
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
    expect(row.querySelector('.al-panel__label')?.textContent).toBe('Start and stop together')
    expect(row.querySelector('.al-panel__says')?.textContent).toBe('Off')
    fireEvent.click(row)
    expect(onStartStopSyncChange).toHaveBeenCalledWith(true)
    expect(screen.getByTestId('settings-panel')).toBeTruthy()
  })

  it('switches Link Audio on and off, and says whether it is sending', () => {
    const { onAudioChange } = renderSettings({ audio: 'open' })
    const row = screen.getByTestId('link-audio')
    expect(row.querySelector('.al-panel__label')?.textContent).toBe('Send audio to Link')
    expect(row.querySelector('.al-panel__says')?.textContent).toBe('Sending')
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
