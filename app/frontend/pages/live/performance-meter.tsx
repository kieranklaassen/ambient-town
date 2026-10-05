import {
  useCallback,
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  useSyncExternalStore,
  type ReactNode,
} from 'react'
import { createPortal } from 'react-dom'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import {
  CPU_PRESSURES,
  PRESSURE_WORDS,
  cpuCell,
  formatBytes,
  formatShare,
  performanceNotes,
  shownMemoryBytes,
  type PerformanceMonitor,
  type PerformanceReading,
} from '@/audio/performance'
import { panelBlock, panelLift, panelPlace, type PanelAnchor } from './settings-menu'

interface PerformanceMeterProps {
  monitor: PerformanceMonitor
  open: boolean
  onOpenChange: (open: boolean) => void
  /** What a kind of device is called; the engine knows it by its id. */
  deviceName?: (deviceId: string) => string
  /** The load alone, as a cell two cells wide: the top bar's, where Ableton Live has its CPU load meter. */
  bare?: boolean
}

/** The panel's width: thirteen cells. */
const PANEL_WIDTH = 260

/** How many kinds of device the panel lists before it sums the rest. */
const DEVICE_ROWS = 6

/** How long the cell stays marked after the output ran dry. */
const DROPOUT_MARK_MS = 3000

// The middle step is said by the bar alone: its yellow cannot be read as a word on the light themes.
const TONE_TEXT = { calm: 'text-al-text', busy: 'text-al-text', over: 'text-al-danger' } as const
const TONE_BAR = { calm: 'bg-al-accent', busy: 'bg-al-solo', over: 'bg-al-danger' } as const

/**
 * Return held down comes again and again, and the browser presses the cell for each one: the panel opened and shut in
 * turn and stayed as the last repeat left it. A press is one press, as on the cells of the header's other panels.
 */
function keepHeldReturn(event: { key: string; repeat: boolean; preventDefault: () => void }) {
  if (event.key === 'Enter' && event.repeat) event.preventDefault()
}

/** What the cell says when it is pointed at: which figure it is showing. */
export function meterTitle(reading: PerformanceReading): string {
  const { audio, pressure, system } = reading
  const cpu =
    audio.load !== null
      ? 'CPU: the share of real time the audio engine takes'
      : pressure
        ? 'CPU: how busy the whole computer is (this page cannot time its audio)'
        : 'CPU: not available on this page'
  const ram = system
    ? 'RAM: what the system holds for the app'
    : 'RAM: what the page can count of itself'
  return `${cpu}. ${ram}. Click for the detail.`
}

function Heading({ children }: { children: ReactNode }) {
  return (
    <p className="flex h-5 items-center border-b border-al-border bg-al-sunken px-1.5 text-al-dim">
      {children}
    </p>
  )
}

function Row({
  label,
  value,
  detail,
  testId,
}: {
  label: ReactNode
  value: ReactNode
  /** A second figure, left of the value. */
  detail?: ReactNode
  testId?: string
}) {
  return (
    <p
      className="flex h-5 items-center gap-1.5 border-b border-al-border px-1.5"
      data-testid={testId}
    >
      <span className="min-w-0 flex-1 truncate text-al-muted">{label}</span>
      {detail !== undefined && (
        <span className="w-14 shrink-0 whitespace-nowrap text-right font-mono text-[10px] tabular-nums text-al-dim">
          {detail}
        </span>
      )}
      <span className="w-16 shrink-0 whitespace-nowrap text-right font-mono text-[10px] tabular-nums text-al-text">
        {value}
      </span>
    </p>
  )
}

const NONE = '—'

const sameName = (deviceId: string) => deviceId

function PerformancePanel({
  reading,
  deviceName,
}: {
  reading: PerformanceReading
  deviceName: (deviceId: string) => string
}) {
  const { audio, memory, pressure, system } = reading
  const measured = audio.load !== null
  const listed = audio.devices.slice(0, DEVICE_ROWS)
  const rest = audio.devices.slice(DEVICE_ROWS)
  return (
    <>
      <Heading>Audio engine</Heading>
      <Row
        label="Load"
        value={measured && audio.load !== null ? formatShare(audio.load) : NONE}
        testId="performance-load"
      />
      <Row
        label="Peak, last 10 s"
        value={measured && audio.peak !== null ? formatShare(audio.peak) : NONE}
      />
      <Row
        label="Dropouts"
        value={audio.dropouts === null ? 'not counted' : audio.dropouts}
        detail={
          audio.dropoutSec !== null && audio.dropouts ? `${audio.dropoutSec.toFixed(2)} s` : undefined
        }
        testId="performance-dropouts"
      />
      {audio.sampleRate !== null && (
        <Row
          label="Output"
          value={`${(audio.sampleRate / 1000).toFixed(1)} kHz`}
          detail={
            audio.outputLatencySec !== null
              ? `${Math.round(audio.outputLatencySec * 1000)} ms`
              : undefined
          }
        />
      )}
      {!measured && (
        <Row
          label="Computer"
          value={pressure ? `${CPU_PRESSURES.indexOf(pressure) + 1} of 4` : NONE}
          detail={pressure ? PRESSURE_WORDS[pressure] : undefined}
          testId="performance-pressure"
        />
      )}

      {listed.length > 0 && <Heading>Devices</Heading>}
      {listed.map((device) => (
        <Row
          key={device.label}
          label={
            device.count > 1
              ? `${deviceName(device.label)} × ${device.count}`
              : deviceName(device.label)
          }
          detail={measured ? formatShare(device.load) : undefined}
          value={formatBytes(device.memoryBytes)}
          testId="performance-device"
        />
      ))}
      {rest.length > 0 && (
        <Row
          label={`${rest.reduce((sum, device) => sum + device.count, 0)} more`}
          detail={
            measured ? formatShare(rest.reduce((sum, device) => sum + device.load, 0)) : undefined
          }
          value={formatBytes(rest.reduce((sum, device) => sum + device.memoryBytes, 0))}
        />
      )}

      <Heading>Memory</Heading>
      <Row
        label={`Sounds (${memory.sampleCount})`}
        value={formatBytes(memory.samplesBytes)}
        testId="performance-sounds"
      />
      <Row label={`Devices (${memory.deviceCount})`} value={formatBytes(memory.devicesBytes)} />
      <Row
        label="Page script"
        value={memory.heapBytes === null ? NONE : formatBytes(memory.heapBytes)}
      />
      {system && (
        <>
          <Row
            label="App, as the system sees it"
            value={formatBytes(system.app.memoryBytes)}
            testId="performance-app-memory"
          />
          {system.host && <Row label="Plug-in host" value={formatBytes(system.host.memoryBytes)} />}
          <Row
            label={`Computer, of ${formatBytes(system.system.memoryBytes)}`}
            value={formatBytes(system.system.memoryBytes - system.system.freeMemoryBytes)}
          />
          <Heading>Processor</Heading>
          <Row
            label="App, of one core"
            value={system.app.cpu === null ? NONE : formatShare(system.app.cpu)}
            testId="performance-app-cpu"
          />
          {system.host && (
            <Row
              label="Plug-in host, of one core"
              value={system.host.cpu === null ? NONE : formatShare(system.host.cpu)}
            />
          )}
          <Row
            label={`Computer, ${system.system.cores} cores`}
            value={system.system.cpu === null ? NONE : formatShare(system.system.cpu)}
          />
        </>
      )}
      {performanceNotes(reading).map((note) => (
        <p key={note} className="border-b border-al-border px-1.5 py-[3px] leading-[14px] text-al-dim last:border-b-0">
          {note}
        </p>
      ))}
    </>
  )
}

/**
 * The CPU and memory cell, and the panel it opens. The cell shows the audio
 * engine's load where the page can measure it and the computer's pressure
 * where it cannot, with a bar under it, and beside it the memory the app
 * holds; it turns red for a moment when the output ran dry. At the right end
 * of the top bar it is the load alone (`bare`), and the memory is in the
 * panel. The panel says where each figure comes from. Like the settings panel
 * it is rendered into the shell, since the header clips what hangs out of it.
 */
export default function PerformanceMeter({
  monitor,
  open,
  onOpenChange,
  deviceName = sameName,
  bare = false,
}: PerformanceMeterProps) {
  const reading = useSyncExternalStore(
    useCallback((listener: () => void) => monitor.subscribe(listener), [monitor]),
    () => monitor.snapshot,
    () => monitor.snapshot,
  )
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
      setAnchor({
        host,
        ...panelPlace(cell, document.documentElement.clientWidth, PANEL_WIDTH),
        lift: panelLift(bar, document.documentElement.clientHeight),
      })
    }
    place()
    window.addEventListener('resize', place)
    return () => window.removeEventListener('resize', place)
  }, [open])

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

  // A dropout is over in a moment; the cell keeps its mark long enough to be seen.
  const { dropouts } = reading.audio
  const seenDropouts = useRef(dropouts)
  const [dropped, setDropped] = useState(false)
  // The mark's own clock: a count that later stays or falls (audio restarted) must not stop it, or the cell stays red.
  const dropTimer = useRef<ReturnType<typeof setTimeout> | null>(null)
  useEffect(() => {
    const before = seenDropouts.current
    seenDropouts.current = dropouts
    if (dropouts === null || before === null || dropouts <= before) return
    setDropped(true)
    if (dropTimer.current !== null) clearTimeout(dropTimer.current)
    dropTimer.current = setTimeout(() => setDropped(false), DROPOUT_MARK_MS)
  }, [dropouts])
  useEffect(
    () => () => {
      if (dropTimer.current !== null) clearTimeout(dropTimer.current)
    },
    [],
  )

  const cpu = cpuCell(reading)
  const tone = dropped ? 'over' : cpu.tone
  // The wide cell's two names are dim on the bar; on the tint of a cell whose panel is open they take the cell's ink.
  const dim = open ? '' : 'text-al-dim'
  const ram = reading.system ? 'what the system holds for the app' : 'what the page can count of itself'
  const cellInfo = infoProps(
    bare ? 'CPU' : 'CPU and memory',
    infoText(
      reading.audio.load !== null
        ? 'CPU is the load of the audio engine, as in Live: the share of real time it needs to make the sound. At 100% the sound drops out, and the cell turns red for a moment when it does.'
        : reading.pressure
          ? 'CPU is how busy the whole computer is, in four steps: this page cannot time its own audio. The cell turns red for a moment when the sound drops out.'
          : 'CPU cannot be read on this page. The cell still turns red for a moment when the sound drops out, where the browser counts that.',
      bare
        ? `A press ${open ? 'shuts' : 'opens'} the figures behind it, and the memory: ${ram}.`
        : `RAM is ${ram}. A press ${open ? 'shuts' : 'opens'} the figures behind both.`,
    ),
  )
  return (
    <>
      {bare ? (
        <button
          ref={buttonRef}
          type="button"
          onClick={() => onOpenChange(!open)}
          onKeyDown={keepHeldReturn}
          aria-haspopup="dialog"
          aria-expanded={open}
          aria-controls="performance-panel"
          title={meterTitle(reading)}
          className={`al-cell al-gap relative w-10 shrink-0 border-l border-r-0 px-0 ${open ? 'al-cell--on' : ''}`}
          data-testid="performance-meter"
          data-tone={tone}
          {...cellInfo}
        >
          <span className="sr-only">CPU</span>
          <span
            className={`font-mono text-[10px] tabular-nums ${TONE_TEXT[tone]}`}
            data-testid="performance-cpu"
          >
            {cpu.text}
          </span>
          {/* The bar's ground covers two pixels at the foot of its row: the load is drawn over them. */}
          <span
            aria-hidden="true"
            className={`absolute bottom-0.5 left-1 h-0.5 ${TONE_BAR[tone]}`}
            style={{ width: `calc((100% - 4px) * ${cpu.level})` }}
          />
        </button>
      ) : (
        <>
          {/*
            The one cell of the bar that gives way: its place shrinks when the bar's other cells need the room, whatever
            they are, and the cell fits itself to what is left. The memory half goes first, then the cell.
          */}
          <span className="@container flex min-w-0 shrink grow-0 basis-[140px] justify-end overflow-hidden [contain-intrinsic-inline-size:140px]">
            <button
              ref={buttonRef}
              type="button"
              onClick={() => onOpenChange(!open)}
              onKeyDown={keepHeldReturn}
              aria-haspopup="dialog"
              aria-expanded={open}
              aria-controls="performance-panel"
              title={meterTitle(reading)}
              className={`al-cell hidden w-[60px] border-l border-r-0 p-0 @min-[60px]:inline-flex @min-[140px]:w-[140px] ${open ? 'al-cell--on' : ''}`}
              data-testid="performance-meter"
              data-tone={tone}
              {...cellInfo}
            >
              <span className="relative flex h-full w-[60px] items-center justify-between px-1.5">
                <span className={dim}>CPU</span>
                <span
                  className={`font-mono text-[10px] tabular-nums ${TONE_TEXT[tone]}`}
                  data-testid="performance-cpu"
                >
                  {cpu.text}
                </span>
                <span
                  aria-hidden="true"
                  className={`absolute bottom-0 left-0 h-0.5 ${TONE_BAR[tone]}`}
                  style={{ width: `${cpu.level * 100}%` }}
                />
              </span>
              <span className="hidden h-full w-20 items-center justify-between border-l border-al-border px-1.5 @min-[140px]:flex">
                <span className={dim}>RAM</span>
                <span
                  className="font-mono text-[10px] tabular-nums text-al-text"
                  data-testid="performance-ram"
                >
                  {formatBytes(shownMemoryBytes(reading), true)}
                </span>
              </span>
            </button>
          </span>
        </>
      )}
      {anchor &&
        createPortal(
          <div
            ref={panelRef}
            id="performance-panel"
            role="dialog"
            aria-label="Processor and memory"
            className="fixed z-40 bg-al-panel text-[11px] outline outline-al-rule"
            style={{ right: anchor.right, width: PANEL_WIDTH, ...panelBlock(anchor) }}
            data-testid="performance-panel"
            {...infoProps(
              'Processor and memory',
              'The figures behind the cell: the load of the audio engine now and at its busiest, what each kind of device takes of it, the dropouts counted, and memory. Dropouts with load to spare ask for a larger buffer: Settings, Audio. A figure that cannot be measured here is shown as missing; none is estimated.',
            )}
          >
            <PerformancePanel reading={reading} deviceName={deviceName} />
          </div>,
          anchor.host,
        )}
    </>
  )
}
