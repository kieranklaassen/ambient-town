import { useCallback, useState, type ReactNode } from 'react'

import type { Device, SoundKind } from '@kieranklaassen/live-mix'
import {
  infoProps,
  infoText,
  shallowEqual,
  useDevice,
  useDeviceMeter,
  useExternalSnapshot,
} from '@kieranklaassen/live-mix/react'

import type { EffectChannel, EffectHost, LiveEngine } from '@/audio/live-engine'
import {
  STRIP_TOOL_METER,
  StripToolUnmade,
  setStripTool,
  stripTool,
  stripToolDevice,
  stripToolPreset,
  stripToolsFor,
  type StripTool,
  type StripToolId,
} from '@/audio/strip-tools'
import { useHeldReading } from './signal-flow'
import { useSwitchedOff } from './use-station-notes'

/** The reading that fills a cell's bar: this many dB taken off, and anything past it. */
export const TOOL_BAR_DB = 12
/** Under this a tool is not doing anything worth showing. */
const TOOL_AT_REST_DB = 0.1
/** A reading is a slow thing here: the tools move over seconds. */
const TOOL_FPS = 12
/** How long the number keeps the most a tool took off, in ms: long enough to read. */
const REDUCTION_HOLD_MS = 2000

/** What each tool is, as the info view says it. */
const TOOL_INFO: Record<StripToolId, string> = {
  eq: 'An EQ made for ambient sound: broad tone controls, and Clear, which turns down whatever rings on above the rest as layers and reverbs build up.',
  comp: 'A compressor made for ambient sound: a slow hand on the fader that rides swells over seconds, is not driven by sub rumble and leaves a dying tail to die away.',
  limit:
    'A true-peak ceiling on the whole mix, on from the start in every piece. Its Auto gain turns a quiet mix up until the loudest part sits at the ceiling and then holds that, so quiet passages stay quiet. A sustained swell is turned down smoothly first, so a drone leaning on it stays clean. A piece saved before Auto gain keeps its limiter as it was.',
}

/** What the bar along the foot of a cell measures. */
const TOOL_BAR_INFO: Record<StripToolId, string> = {
  eq: 'how much Clear is cutting',
  comp: 'how far it is turning the channel down',
  limit: 'how far it is holding the mix down',
}

/** A tool's reading as its tooltip says it: "3.2 dB". */
export function reductionText(db: number): string {
  return `${Math.abs(db).toFixed(1)} dB`
}

interface CellsProps {
  /** Null until audio has started: the cells show, switched off. */
  live: LiveEngine | null
  channel: EffectChannel
  /** Where the channel's effects are in the graph; null with no engine. */
  target: EffectHost | null
  /** For the Sound channel: the sound, and what kind of sound it is. */
  sampleId?: number
  kind?: SoundKind | null
  /** What the strip is called, in labels and test ids. */
  name: string
  id: string
  /** Which of the channel's tools these cells are; all of them where it is not said. */
  only?: readonly StripToolId[]
}

/**
 * The strip's own tools as a row of cells: EQ and Comp, and Limit on the
 * Master. A click on one the channel does not have adds it, set up for that
 * channel; after that the cell switches it on and off, and while it is on a
 * bar along its foot shows how much it is taking off. Its knobs are in the
 * channel's chain.
 */
export default function StripToolCells(props: CellsProps) {
  const { live, target } = props
  return live && target ? <LiveCells {...props} live={live} target={target} /> : <Cells {...props} devices={[]} />
}

/** The channel's own effects, re-read whenever its chain reports a change. */
function useEffects({ host, pinned }: EffectHost): readonly Device[] {
  const subscribe = useCallback((onChange: () => void) => host.onChange(() => onChange()), [host])
  const read = useCallback((): readonly Device[] => host.inserts.slice(pinned), [host, pinned])
  return useExternalSnapshot(subscribe, read, shallowEqual)
}

function LiveCells(props: CellsProps & { live: LiveEngine; target: EffectHost }) {
  return <Cells {...props} devices={useEffects(props.target)} />
}

function Cells({ live, channel, sampleId, kind = null, name, id, only, devices }: CellsProps & { devices: readonly Device[] }) {
  const tools = stripToolsFor(channel).filter((tool) => !only || only.includes(tool.id))
  // On a remote the cells wait for no audio: the mix is the main station's.
  const mixOff = useSwitchedOff('mixer')
  // A tool being added: its device is on its way into the chain.
  const [adding, setAdding] = useState<readonly string[]>([])
  // A press that failed, by tool: the cell goes back to how it was, so it says what happened itself, until a
  // press of it goes through.
  const [faults, setFaults] = useState<Partial<Record<StripToolId, string>>>({})
  const set = (tool: StripTool, on: boolean, had: boolean) => {
    if (!live) return
    setAdding((ids) => [...ids, tool.id])
    void setStripTool(live, { channel, sampleId, tool: tool.id, on, kind })
      .then((outcome) => {
        if (outcome === 'changed' || outcome === 'unchanged') setFaults(({ [tool.id]: _gone, ...rest }) => rest)
      })
      .catch((error: unknown) => {
        console.error(`Ambient Town: ${tool.name} could not be switched`, error)
        // A tool whose device could not be made says so in a sentence written for a person.
        const fault =
          error instanceof StripToolUnmade
            ? error.message
            : `${tool.name} could not be ${had ? `switched ${on ? 'on' : 'off'}` : 'added'}. The console has what went wrong.`
        setFaults((all) => ({ ...all, [tool.id]: fault }))
      })
      .finally(() => setAdding((ids) => ids.filter((other) => other !== tool.id)))
  }
  return (
    <div className="al-strip__tools" data-testid={tools.length > 1 ? `mixer-strip-${id}-tools` : undefined}>
      {tools.map((tool) => {
        const device = stripToolDevice(devices, tool)
        const shared = {
          tool,
          name,
          disabled: !live || adding.includes(tool.id),
          testId: `mixer-strip-${id}-${tool.id}`,
          fault: faults[tool.id],
        }
        return device ? (
          <ToolCell key={tool.id} {...shared} device={device} onChange={(on) => set(tool, on, true)} />
        ) : (
          <button
            key={tool.id}
            type="button"
            aria-pressed={false}
            aria-label={`${tool.name} on ${name}`}
            title={
              shared.fault ??
              `${tool.name}: ${tool.does}. Click to add it, set for ${stripToolPreset(tool.id, channel, kind, sampleId ?? null)}.`
            }
            disabled={shared.disabled}
            onClick={() => set(tool, true, false)}
            className={`al-cell al-tool ${shared.fault ? FAULT_CLASS : ''}`}
            data-state="none"
            data-fault={shared.fault}
            data-testid={shared.testId}
            {...infoProps(
              tool.name,
              infoText(
                TOOL_INFO[tool.id],
                shared.fault && faultInfo(shared.fault),
                `Not on this channel yet. Adds it after the other effects of the channel, starting from its ${stripToolPreset(tool.id, channel, kind, sampleId ?? null)} preset, and switches it on.`,
                !live && (mixOff?.info ?? 'Works once audio has started.'),
              ),
            )}
          >
            {tool.label}
          </button>
        )
      })}
    </div>
  )
}

/** How a cell whose last press failed is drawn: its label in the colour the page's other faults are said in. */
const FAULT_CLASS = 'text-al-danger'

/** What the info view says over a cell whose last press failed. */
function faultInfo(fault: string): string {
  return `The last press on this cell did not go through: ${fault}`
}

/** A tool the channel has: on or off, and what it is taking off while it is on. */
function ToolCell({
  tool,
  name,
  disabled,
  testId,
  fault,
  device,
  onChange,
}: {
  tool: StripTool
  name: string
  disabled: boolean
  testId: string
  /** What went wrong at the last press of this cell, until one goes through. */
  fault: string | undefined
  device: Device
  onChange: (on: boolean) => void
}) {
  const on = !useDevice(device).bypass
  const reduction = useDeviceMeter(device, STRIP_TOOL_METER, { active: on, fps: TOOL_FPS })
  const working = on && reduction <= -TOOL_AT_REST_DB
  return (
    <button
      type="button"
      aria-pressed={on}
      aria-label={`${tool.name} on ${name}`}
      title={
        fault ??
        (on
          ? `${tool.name}: on${working ? `. ${tool.reading} ${reductionText(reduction)}` : ''}. Click to switch it off; its knobs are in the chain.`
          : `${tool.name}: off, its settings kept. Click to switch it on.`)
      }
      disabled={disabled}
      onClick={() => onChange(!on)}
      className={`al-cell al-tool ${on ? 'al-cell--on' : 'al-tool--kept'} ${working ? 'al-tool--working' : ''} ${fault ? FAULT_CLASS : ''}`}
      data-state={on ? 'on' : 'off'}
      data-fault={fault}
      data-reduction={working ? reduction.toFixed(1) : undefined}
      data-testid={testId}
      {...infoProps(
        tool.name,
        infoText(
          TOOL_INFO[tool.id],
          fault && faultInfo(fault),
          on
            ? `On. The line along the foot of the cell fills to show ${TOOL_BAR_INFO[tool.id]} right now: it is full at ${TOOL_BAR_DB} dB, and while it is empty the sound is left alone. Switches it off, with its settings kept; its knobs are in the chain of this channel.`
            : 'Switched off, with its settings kept. Switches it back on.',
        ),
      )}
    >
      {tool.label}
      {working && (
        <span
          aria-hidden="true"
          className="al-tool__bar"
          style={{ inlineSize: `${Math.min(1, -reduction / TOOL_BAR_DB) * 100}%` }}
        />
      )}
    </button>
  )
}

/** What a tool is doing to its channel right now. */
interface Reduction {
  /** `none`: the channel does not have the tool. `off`: it has it, bypassed. */
  state: 'none' | 'off' | 'on'
  /** dB taken off, 0 or above. */
  db: number
}

const NO_REDUCTION: Reduction = { state: 'none', db: 0 }

/** Reads one tool of a channel for whatever draws it; before audio there is nothing to read. */
function WithReduction({
  target,
  tool,
  children,
}: {
  target: EffectHost | null
  tool: StripToolId
  children: (reduction: Reduction) => ReactNode
}) {
  return target ? (
    <ChannelReduction target={target} tool={tool}>
      {children}
    </ChannelReduction>
  ) : (
    <>{children(NO_REDUCTION)}</>
  )
}

function ChannelReduction({
  target,
  tool,
  children,
}: {
  target: EffectHost
  tool: StripToolId
  children: (reduction: Reduction) => ReactNode
}) {
  const device = useEffects(target).find((found) => found.id === stripTool(tool).deviceId)
  return device ? <DeviceReduction device={device}>{children}</DeviceReduction> : <>{children(NO_REDUCTION)}</>
}

function DeviceReduction({ device, children }: { device: Device; children: (reduction: Reduction) => ReactNode }) {
  const on = !useDevice(device).bypass
  const reading = useDeviceMeter(device, STRIP_TOOL_METER, { active: on, fps: TOOL_FPS })
  return <>{children(on ? { state: 'on', db: Math.max(0, -reading) } : { state: 'off', db: 0 })}</>
}

/**
 * How far a tool is turning its channel down, as a meter that fills from the
 * top: the way a console shows gain reduction, beside the level it acts on.
 * Full at `TOOL_BAR_DB`.
 */
export function ToolReductionMeter({
  target,
  tool,
  testId,
}: {
  target: EffectHost | null
  tool: StripToolId
  testId: string
}) {
  const { name } = stripTool(tool)
  return (
    <WithReduction target={target} tool={tool}>
      {({ state, db }) => (
        <div
          role="meter"
          aria-label={`${name} gain reduction`}
          aria-valuemin={0}
          aria-valuemax={TOOL_BAR_DB}
          aria-valuenow={Math.min(TOOL_BAR_DB, Number(db.toFixed(1)))}
          aria-valuetext={state === 'on' ? `${reductionText(db)} taken off` : 'Not working'}
          className="al-strip__gr"
          data-state={state}
          data-testid={testId}
          {...infoProps(
            `${name} at work`,
            `How far the ${name} is holding the mix down right now. It fills from the top: nothing lit and the mix passes untouched, full is ${TOOL_BAR_DB} dB taken off. A mix that keeps it lit is leaning on the limiter: bring the loudest channel down, or the limiter's Gain. The Master fader helps only while the limiter's Auto gain is off: Auto gain makes the fader up.`,
          )}
        >
          {db >= TOOL_AT_REST_DB && <i style={{ blockSize: `${Math.min(1, db / TOOL_BAR_DB) * 100}%` }} />}
        </div>
      )}
    </WithReduction>
  )
}

/** The same reading as a number after the tool's own cell, holding the most taken off for a moment. */
export function ToolReductionReadout({
  target,
  tool,
  testId,
}: {
  target: EffectHost | null
  tool: StripToolId
  testId: string
}) {
  return (
    <WithReduction target={target} tool={tool}>
      {(reduction) => <ReductionRow tool={tool} testId={testId} {...reduction} />}
    </WithReduction>
  )
}

function ReductionRow({ tool, testId, state, db }: Reduction & { tool: StripToolId; testId: string }) {
  const { name } = stripTool(tool)
  const held = useHeldReading(db, REDUCTION_HOLD_MS, 0)
  const working = state === 'on' && held >= TOOL_AT_REST_DB
  return (
    <output
      className="al-strip__reading al-strip__reduction"
      title={`${name}: dB taken off`}
      data-working={working || undefined}
      data-testid={testId}
      {...infoProps(
        `${name} at work`,
        `Gain reduction: how many dB the ${name} is taking off the mix, held for two seconds so it can be read. At 0.0 it is leaving the mix alone; a number that stays up means the mix is pushing into it.`,
      )}
    >
      {/* The tool's own cell stands before it: what the number is needs saying only where the line is read out. */}
      <span className="sr-only">GR </span>
      <b>{state === 'on' ? (working ? `−${held.toFixed(1)}` : '0.0') : 'off'}</b>
      {state === 'on' && <span className="al-strip__unit"> dB</span>}
    </output>
  )
}
