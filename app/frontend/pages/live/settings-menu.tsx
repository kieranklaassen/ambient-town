import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
} from 'react'
import { createPortal } from 'react-dom'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import AudioRows, { type AudioSettings } from './audio-settings'
import { DISPLAY_SIZES, type DisplaySize } from './display-size'
import { keyLine } from './info-keys'
import type { LinkAudioState } from '@/audio/link-sync'
import SchemeSwitch, { type Scheme } from './scheme-switch'
import type { OutsideAgent } from './use-outside-agent'

/** Ableton Link's two switches, as the panel shows them. */
export interface LinkSettings {
  /** Link is on: the switches only do something then, and say so otherwise. */
  on: boolean
  startStopSync: boolean
  onStartStopSyncChange: (on: boolean) => void
  audio: LinkAudioState
  audioError: string | null
  onAudioChange: (on: boolean) => void
}

/** What the Link Audio row says at its right edge. */
export function linkAudioLabel(audio: LinkAudioState): string {
  switch (audio) {
    case 'off':
      return 'Off'
    case 'open':
      return 'Sending'
    case 'closed':
      return 'Stopped'
    case 'waiting':
    case 'connecting':
      return 'Waiting'
  }
}

interface SettingsMenuProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  scheme: Scheme
  onSchemeChange: (scheme: Scheme) => void
  /** Opens the keyboard shortcut sheet. */
  onShortcuts: () => void
  /** The local bridge an agent outside the app comes in over. */
  outsideAgent: OutsideAgent
  /** There is at least one stroke to take off the field. */
  canClear: boolean
  onClear: () => void
  /** The email signed in with; null when nobody is, or the build has no server. */
  account?: string | null
  onSignOut: () => void
  /** Ableton Link's switches; left out where Link cannot run (a browser tab). */
  link?: LinkSettings
  /**
   * How large the page is drawn; left out where it cannot be changed (a desktop, a page inside another that
   * cannot scale it). `restarts`: a size above 100 starts the page again here, and its info text says so.
   */
  displaySize?: { size: DisplaySize; onChange: (size: DisplaySize) => void; restarts?: boolean }
  /** The output and input devices and the buffer; left out where there is no audio to set up. */
  audio?: AudioSettings
}

/** What the info view says of each size. */
const DISPLAY_SIZE_INFO: Record<DisplaySize, string> = {
  100: 'Draws the page at its own size: a row is 20 points high. The most fits on the screen, and it suits a pencil better than a finger.',
  125: 'Draws the whole page a quarter larger: a row is 25 points high. What a phone starts at.',
  150: 'Draws the whole page half as large again: a row is 30 points high, the easiest for a finger. Less fits, and more of the top bar waits in its menu.',
}

/** What a larger size adds to its info where the page has to start again to be drawn larger. */
const RESTARTS_INFO =
  'Inside another page the app starts again to be drawn larger. What is painted is kept, and the sound starts again with the next press.'

/** Where the panel hangs: in the themed shell, under the Settings cell, right edges together. */
export interface PanelAnchor {
  host: HTMLElement
  top: number
  right: number
}

interface Box {
  bottom: number
  right: number
}

/** The settings panel's width: nine cells. */
const PANEL_WIDTH = 180

/**
 * The panel's place in the viewport under a cell, kept on screen: its right
 * edge on the cell's, unless the panel (`width`) would then start left of the
 * screen, as under a cell at the left of a phone's menu.
 */
export function panelPlace(cell: Box, viewportWidth: number, width = 0): { top: number; right: number } {
  const right = Math.min(viewportWidth - cell.right, viewportWidth - width)
  return { top: Math.max(0, cell.bottom), right: Math.max(0, right) }
}

/** A panel under the top bar is no taller than the screen under it: what does not fit scrolls inside it. */
export function panelFit(top: number): { maxHeight: string; maxWidth: string; overflowY: 'auto' } {
  return { maxHeight: `calc(100dvh - ${top}px)`, maxWidth: '100vw', overflowY: 'auto' }
}

/** Which row takes focus after `key`, among `count` rows with the `at`th focused; null when the key moves nothing. */
export function panelFocusStep(
  key: string,
  shiftKey: boolean,
  at: number,
  count: number,
): number | null {
  if (count <= 0) return null
  const forward = key === 'ArrowDown' || key === 'ArrowRight' || (key === 'Tab' && !shiftKey)
  const back = key === 'ArrowUp' || key === 'ArrowLeft' || (key === 'Tab' && shiftKey)
  if (!forward && !back) return null
  // Focus that is not on a row enters at the near end.
  if (at < 0) return forward ? 0 : count - 1
  return (at + (forward ? 1 : -1) + count) % count
}

/** Where the bridge stands, in a line under its switch. */
export function outsideAgentStatus(agent: Pick<OutsideAgent, 'on' | 'status' | 'agents' | 'desktop'>): string {
  if (!agent.on) return 'No agent outside the app can reach it.'
  if (agent.status !== 'connected') {
    return agent.desktop ? 'Looking for the bridge…' : 'No bridge found. Run npm run bridge.'
  }
  if (agent.agents.length === 0) return 'Bridge ready. No agent yet.'
  return `${agent.agents.join(', ')} connected.`
}

/** What each side of the switch does, and whether it is the side that is set. */
function outsideAgentSwitchInfo(on: boolean, agent: Pick<OutsideAgent, 'on' | 'desktop'>): string {
  if (on) {
    return infoText(
      'Lets an agent outside the app work in it over the bridge on this machine. What it suggests for the field arrives as ghost strokes that you keep or drop.',
      agent.on
        ? 'It is on.'
        : agent.desktop
          ? 'The desktop app runs the bridge itself.'
          : 'In a browser, start the bridge first: npm run bridge.',
    )
  }
  return infoText(
    'Shuts the bridge: no agent outside the app can reach it. The agent window is not touched.',
    !agent.on && 'It is off.',
  )
}

/** What the line under the switch is telling, at more length than the line has. */
function outsideAgentStatusInfo(agent: Pick<OutsideAgent, 'on' | 'status' | 'agents' | 'desktop'>): string {
  if (!agent.on) return 'The switch is off, so the app is not looking for the bridge and no outside agent can reach it.'
  if (agent.status !== 'connected') {
    return agent.desktop
      ? 'The app is looking for the bridge that the desktop app runs. It keeps trying until it finds it.'
      : 'Nothing answers on this machine. Run npm run bridge in a terminal in the app folder; the app keeps trying until it finds it.'
  }
  if (agent.agents.length === 0) {
    return 'The bridge is running and the app is on it, but no agent has come yet. The rows below copy the line that points one here.'
  }
  return 'The agents on the bridge now, by the name each gave. What they do shows for a moment in the top bar and as steps in the agent window.'
}

/** How long a copy row says Copied. */
const COPIED_MS = 1500

/**
 * The outside agent's rows: the switch, where the bridge stands, and the
 * line to run in a terminal so Claude Code or Codex finds the app.
 */
function OutsideAgentRows({ agent }: { agent: OutsideAgent }) {
  const [copied, setCopied] = useState<string | null>(null)
  useEffect(() => {
    if (copied === null) return
    const timer = setTimeout(() => setCopied(null), COPIED_MS)
    return () => clearTimeout(timer)
  }, [copied])

  function copy(which: string, text: string) {
    void navigator.clipboard?.writeText(text).then(
      () => setCopied(which),
      // No clipboard here: the line is in the row's title to read off.
      () => {},
    )
  }

  const commands = agent.on ? agent.commands : null
  return (
    <>
      <p
        className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
        {...infoProps(
          'Outside agent',
          'Whether an agent outside the app, such as Claude Code or Codex, may work in it. It reaches the app over a bridge on this machine and uses the same tools as the agent window.',
        )}
      >
        Outside agent
      </p>
      <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Outside agent">
        {[false, true].map((on) => (
          <button
            key={String(on)}
            type="button"
            role="radio"
            aria-checked={agent.on === on}
            onClick={() => agent.setOn(on)}
            title={
              on
                ? 'Let an agent outside the app, such as Claude Code or Codex, work in it over the bridge on this machine'
                : 'Shut the bridge: no agent outside the app can reach it'
            }
            className={`al-cell w-[90px] last:border-r-0 ${agent.on === on ? 'al-cell--on' : ''}`}
            data-testid={`outside-agent-${on ? 'on' : 'off'}`}
            {...infoProps(on ? 'Outside agent on' : 'Outside agent off', outsideAgentSwitchInfo(on, agent))}
          >
            {on ? 'On' : 'Off'}
          </button>
        ))}
      </div>
      <p
        className="flex min-h-5 items-center border-b border-al-border px-1.5 py-0.5 text-[10px] text-al-muted"
        role="status"
        data-testid="outside-agent-status"
        data-status={agent.status}
        {...infoProps('Bridge', outsideAgentStatusInfo(agent))}
      >
        {outsideAgentStatus(agent)}
      </p>
      {commands &&
        (
          [
            ['claude-code', 'Copy line for Claude Code', commands.claudeCode],
            ['codex', 'Copy line for Codex', commands.codex],
          ] as const
        ).map(([which, label, line]) => (
          <button
            key={which}
            type="button"
            onClick={() => copy(which, line)}
            className="al-tab w-full"
            title={`Run once in a terminal: ${line}`}
            data-testid={`outside-agent-copy-${which}`}
            {...infoProps(
              label,
              `Copies the line that tells ${which === 'codex' ? 'Codex' : 'Claude Code'} where the app is. Run it once in a terminal; after that the agent finds the app whenever this switch is on.`,
            )}
          >
            {copied === which ? 'Copied' : label}
          </button>
        ))}
    </>
  )
}

/**
 * The header's last cell and the panel it opens: the colour scheme, the
 * shortcut sheet, the outside agent, clearing the field and, signed in, signing out. The header clips what
 * hangs out of it, so the panel is rendered into the shell beside it, where
 * the scheme's colours still reach it.
 */
export default function SettingsMenu({
  open,
  onOpenChange,
  scheme,
  onSchemeChange,
  onShortcuts,
  outsideAgent,
  canClear,
  onClear,
  account = null,
  onSignOut,
  link,
  displaySize,
  audio,
}: SettingsMenuProps) {
  const buttonRef = useRef<HTMLButtonElement>(null)
  const panelRef = useRef<HTMLDivElement>(null)
  const [anchor, setAnchor] = useState<PanelAnchor | null>(null)

  useLayoutEffect(() => {
    if (!open) {
      setAnchor(null)
      return
    }
    const place = () => {
      const button = buttonRef.current
      const host = button?.closest<HTMLElement>('[data-lm-theme]')
      if (!button || !host) return
      // The bar's rule is below its cells: the panel starts under it, on the next row.
      const bar = button.closest<HTMLElement>('.al-bar') ?? button
      const cell = {
        bottom: bar.getBoundingClientRect().bottom,
        right: button.getBoundingClientRect().right,
      }
      setAnchor({ host, ...panelPlace(cell, document.documentElement.clientWidth, PANEL_WIDTH) })
    }
    place()
    window.addEventListener('resize', place)
    return () => window.removeEventListener('resize', place)
  }, [open])

  const shown = anchor !== null

  // Focus goes into the panel when it opens and back to the cell when it closes.
  useEffect(() => {
    if (!shown) return
    const button = buttonRef.current
    panelRef.current?.querySelector<HTMLElement>('[role="radio"][aria-checked="true"]')?.focus()
    return () => {
      // The focused row left with the panel; a press elsewhere keeps the focus it took.
      const active = document.activeElement
      if (!active || active === document.body || panelRef.current?.contains(active)) button?.focus()
    }
  }, [shown])

  useEffect(() => {
    if (!open) return
    const onPointerDown = (event: PointerEvent) => {
      const target = event.target as Node | null
      if (panelRef.current?.contains(target) || buttonRef.current?.contains(target)) return
      onOpenChange(false)
    }
    document.addEventListener('pointerdown', onPointerDown, true)
    return () => document.removeEventListener('pointerdown', onPointerDown, true)
  }, [open, onOpenChange])

  // Tab and the arrows walk the rows and stay in the panel; Escape is the page's own dismiss key.
  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // In a list of devices the arrows pick a device; Tab still moves on.
    if (event.target instanceof HTMLSelectElement && event.key !== 'Tab') return
    const rows = [
      ...event.currentTarget.querySelectorAll<HTMLElement>('button:not(:disabled), select:not(:disabled)'),
    ]
    const next = panelFocusStep(
      event.key,
      event.shiftKey,
      rows.indexOf(document.activeElement as HTMLElement),
      rows.length,
    )
    if (next === null) return
    event.preventDefault()
    rows[next]?.focus()
  }

  function run(action: () => void) {
    onOpenChange(false)
    action()
  }

  return (
    <>
      <button
        ref={buttonRef}
        type="button"
        onClick={() => onOpenChange(!open)}
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls="settings-panel"
        className={`al-cell w-[60px] border-r-0 border-l border-al-border ${open ? 'al-cell--on' : ''}`}
        data-testid="settings-toggle"
        {...infoProps(
          'Settings',
          open
            ? infoText('Closes the settings panel. A press anywhere outside it does the same.', keyLine('overlay.dismiss'))
            : 'Opens a panel with the colour scheme, the audio devices and buffer, the list of keyboard shortcuts, Clear field and Sign out.',
        )}
      >
        Settings
      </button>
      {anchor &&
        createPortal(
          <div
            ref={panelRef}
            id="settings-panel"
            role="dialog"
            aria-label="Settings"
            className="fixed z-40 bg-al-panel text-[11px] outline outline-al-rule"
            style={{ top: anchor.top, right: anchor.right, width: PANEL_WIDTH, ...panelFit(anchor.top) }}
            onKeyDown={handleKeyDown}
            data-testid="settings-panel"
            {...infoProps(
              'Settings',
              'The colour scheme, the audio devices and buffer, the list of keyboard shortcuts, clearing the field and signing out. Tab and the arrow keys move through the rows; Esc or a press outside closes the panel.',
            )}
          >
            <p
              className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
              {...infoProps(
                'Colour scheme',
                'The row below picks the colours the whole page is drawn in. The choice is kept in this browser.',
              )}
            >
              Colour scheme
            </p>
            <SchemeSwitch scheme={scheme} onSchemeChange={onSchemeChange} className="al-bar" />
            {displaySize && (
              <>
                <p
                  className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
                  {...infoProps(
                    'Size',
                    'The row below picks how large the whole page is drawn on this touch screen. Larger is easier for a finger and shows less. The choice is kept in this browser.',
                  )}
                >
                  Size
                </p>
                <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Size">
                  {DISPLAY_SIZES.map((size) => (
                    <button
                      key={size}
                      type="button"
                      role="radio"
                      aria-checked={displaySize.size === size}
                      onClick={() => displaySize.onChange(size)}
                      className={`al-cell w-[60px] last:border-r-0 ${displaySize.size === size ? 'al-cell--on' : ''}`}
                      data-testid={`display-size-${size}`}
                      {...infoProps(
                        `Size ${size}%`,
                        infoText(DISPLAY_SIZE_INFO[size], displaySize.restarts && size > 100 && RESTARTS_INFO),
                      )}
                    >
                      {size}%
                    </button>
                  ))}
                </div>
              </>
            )}
            {audio && <AudioRows audio={audio} />}
            {link && (
              <>
                <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim">
                  Ableton Link
                </p>
                <button
                  type="button"
                  onClick={() => link.onStartStopSyncChange(!link.startStopSync)}
                  aria-pressed={link.startStopSync}
                  className="al-tab w-full justify-between"
                  title={`Play and Stop here start and stop Live and other Link apps that have Start Stop Sync on too, and theirs start and stop this.${link.on ? '' : ' It takes effect once Link is on (the Link cell in the transport).'}`}
                  data-testid="link-start-stop"
                  {...infoProps(
                    'Start and stop together',
                    infoText(
                      'Play and Stop here start and stop Ableton Live and other Link apps that have Start Stop Sync on, and theirs start and stop this.',
                      !link.on && 'It takes effect once Link is on: the Link cell in the transport.',
                    ),
                  )}
                >
                  Start and stop together
                  <span className={link.startStopSync ? 'text-al-control-value' : 'text-al-dim'}>
                    {link.startStopSync ? 'On' : 'Off'}
                  </span>
                </button>
                <button
                  type="button"
                  onClick={() => link.onAudioChange(link.audio === 'off')}
                  aria-pressed={link.audio !== 'off'}
                  className="al-tab w-full justify-between"
                  title={
                    link.audioError ??
                    `Link Audio: the master goes to the session as a channel named Main, on the beat, for Live to monitor or record.${link.on ? '' : ' It sends once Link is on (the Link cell in the transport).'}`
                  }
                  data-testid="link-audio"
                  data-audio={link.audio}
                  {...infoProps(
                    'Send audio to Link',
                    infoText(
                      'Link Audio: the master goes to the Link session as a channel named Main, on the beat, for Ableton Live to monitor or record.',
                      link.audioError !== null && `It is not sending: ${link.audioError}`,
                      !link.on && 'It sends once Link is on: the Link cell in the transport.',
                    ),
                  )}
                >
                  Send audio to Link
                  <span className={link.audio === 'open' ? 'text-al-control-value' : 'text-al-dim'}>
                    {linkAudioLabel(link.audio)}
                  </span>
                </button>
              </>
            )}
            <button
              type="button"
              onClick={() => run(onShortcuts)}
              className="al-tab w-full justify-between"
              data-testid="settings-shortcuts"
              {...infoProps(
                'Keyboard shortcuts',
                infoText('Opens the list of every key the page answers to, with what each one does.', keyLine('overlay.shortcuts')),
              )}
            >
              Keyboard shortcuts
              <kbd className="font-mono text-[10px] text-al-dim">?</kbd>
            </button>
            <OutsideAgentRows agent={outsideAgent} />
            <button
              type="button"
              onClick={() => run(onClear)}
              disabled={!canClear}
              className={`al-tab w-full ${account ? '' : 'border-b-0'}`}
              title="Take every stroke off the field (undo brings them back)"
              data-testid="clear-field"
              {...infoProps(
                'Clear field',
                canClear
                  ? 'Takes every stroke off the field in one step. Undo brings them back.'
                  : 'The field is empty already: there are no strokes to take off.',
              )}
            >
              Clear field
            </button>
            {account && (
              <button
                type="button"
                onClick={() => run(onSignOut)}
                className="al-tab w-full justify-between gap-1.5 border-b-0"
                title={`Signed in as ${account}`}
                data-testid="sign-out"
                {...infoProps(
                  'Sign out',
                  `Signs ${account} out. What is on the field stays in this browser; the sessions saved to the account wait there until you sign in again.`,
                )}
              >
                Sign out
                <span className="min-w-0 truncate text-[10px] text-al-dim">{account}</span>
              </button>
            )}
          </div>,
          anchor.host,
        )}
    </>
  )
}
