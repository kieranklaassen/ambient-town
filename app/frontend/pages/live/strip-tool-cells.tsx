import { useCallback, useState } from 'react'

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
  setStripTool,
  stripToolPreset,
  stripToolsFor,
  type StripTool,
  type StripToolId,
} from '@/audio/strip-tools'

/** The reading that fills a cell's bar: this many dB taken off, and anything past it. */
export const TOOL_BAR_DB = 12
/** Under this a tool is not doing anything worth showing. */
const TOOL_AT_REST_DB = 0.1
/** A reading is a slow thing here: the tools move over seconds. */
const TOOL_FPS = 12

/** What each tool is, as the info view says it. */
const TOOL_INFO: Record<StripToolId, string> = {
  eq: 'An EQ made for ambient sound: broad tone controls, and Clear, which turns down whatever rings on above the rest as layers and reverbs build up.',
  comp: 'A compressor made for ambient sound: a slow hand on the fader that rides swells over seconds, is not driven by sub rumble and leaves a dying tail to die away.',
  limit:
    'A true-peak ceiling on the whole mix, on from the start in every piece and set soft: it leaves quiet music as it is. It turns a sustained swell down smoothly first, so a drone leaning on it stays clean.',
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

function Cells({ live, channel, sampleId, kind = null, name, id, devices }: CellsProps & { devices: readonly Device[] }) {
  const tools = stripToolsFor(channel)
  // A tool being added: its device is on its way into the chain.
  const [adding, setAdding] = useState<readonly string[]>([])
  const set = (tool: StripTool, on: boolean) => {
    if (!live) return
    setAdding((ids) => [...ids, tool.id])
    void setStripTool(live, { channel, sampleId, tool: tool.id, on, kind })
      .catch((error: unknown) => console.error(`Ambient Town: ${tool.name} could not be switched`, error))
      .finally(() => setAdding((ids) => ids.filter((other) => other !== tool.id)))
  }
  return (
    <div className="al-strip__row al-strip__cells" data-testid={`mixer-strip-${id}-tools`}>
      {tools.map((tool, index) => {
        const device = devices.find((found) => found.id === tool.deviceId)
        const shared = {
          tool,
          name,
          last: index === tools.length - 1,
          disabled: !live || adding.includes(tool.id),
          testId: `mixer-strip-${id}-${tool.id}`,
        }
        return device ? (
          <ToolCell key={tool.id} {...shared} device={device} onChange={(on) => set(tool, on)} />
        ) : (
          <button
            key={tool.id}
            type="button"
            aria-pressed={false}
            aria-label={`${tool.name} on ${name}`}
            title={`${tool.name}: ${tool.does}. Click to add it, set for ${stripToolPreset(tool.id, channel, kind)}.`}
            disabled={shared.disabled}
            onClick={() => set(tool, true)}
            className={`al-cell al-tool flex-1 ${shared.last ? 'border-r-0' : ''}`}
            data-state="none"
            data-testid={shared.testId}
            {...infoProps(
              tool.name,
              infoText(
                TOOL_INFO[tool.id],
                `Not on this channel yet. Adds it after the other effects of the channel, starting from its ${stripToolPreset(tool.id, channel, kind)} preset, and switches it on.`,
                !live && 'Works once audio has started.',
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

/** A tool the channel has: on or off, and what it is taking off while it is on. */
function ToolCell({
  tool,
  name,
  last,
  disabled,
  testId,
  device,
  onChange,
}: {
  tool: StripTool
  name: string
  last: boolean
  disabled: boolean
  testId: string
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
        on
          ? `${tool.name}: on${working ? `. ${tool.reading} ${reductionText(reduction)}` : ''}. Click to switch it off; its knobs are in the chain.`
          : `${tool.name}: off, its settings kept. Click to switch it on.`
      }
      disabled={disabled}
      onClick={() => onChange(!on)}
      className={`al-cell al-tool flex-1 ${last ? 'border-r-0' : ''} ${on ? 'al-cell--on' : 'al-tool--kept'}`}
      data-state={on ? 'on' : 'off'}
      data-reduction={working ? reduction.toFixed(1) : undefined}
      data-testid={testId}
      {...infoProps(
        tool.name,
        infoText(
          TOOL_INFO[tool.id],
          on
            ? `On. The bar along the foot of the cell shows ${TOOL_BAR_INFO[tool.id]} right now: it is full at ${TOOL_BAR_DB} dB, and with no bar the sound is left alone. Switches it off, with its settings kept; its knobs are in the chain of this channel.`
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
