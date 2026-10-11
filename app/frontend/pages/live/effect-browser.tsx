import { useEffect, useMemo, useReducer, useState } from 'react'

import type { DeviceDescriptor, DeviceRegistry, PatchCategory, PatchDevice } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { isInsertDevice } from '@kieranklaassen/live-mix/react'

import type { ChainPatch } from '@/audio/factory'
import type { PreviewModeProps } from './browser-list'
import { DEVICE_CHANNELS, type ActiveSound, type DeviceChannel } from './device-strip'
import { setEffectDragData } from './effect-drag'
import { CHANNEL_FITS, effectRows, type EffectRow } from './effect-picker'
import { effectCanPreview, effectPresetPreviewId } from './effect-presets'
import { OntoBar } from './factory-browser'
import type { MadeEffectPreset } from './made-library'
import PatchBrowser, { type PatchContext, type PatchRow } from './patch-browser'
import { deviceKey, presetKey } from './pick-prefs'
import { savedPresetNamed, useSavedEffectPresets } from './saved-effect-presets'
import type { FactoryPreview } from './use-factory-preview'

// The Effects tab of the browser: every effect there is, under its kind, each
// with its own presets on rows under it once its row is opened. A row is
// heard first like a chain is, and Return, a double-click or the cell at the
// foot adds it to the end of the channel lit in Onto: the effect as it
// starts, or on the preset whose row it is. Dragged onto the chain in the
// bottom bar, it lands in the gap the marker stands in. The presets the
// person saved from an effect lead its rows, and each can be deleted there.

/** The id an effect as it starts goes by in the list; a preset of it goes by the id its preview has everywhere. */
export function effectRowId(deviceId: string): string {
  return `effect:${deviceId}`
}

/** An effect as it starts, as a chain of one: what its row plays, adds and carries. */
function effectPatch(effect: EffectRow): ChainPatch {
  return {
    id: effectRowId(effect.id),
    name: effect.name,
    category: effect.kind,
    description: effect.description ?? '',
    effects: [{ deviceId: effect.id }],
  }
}

/** An effect on one of its own presets, as a chain of one: a preset the person saved by its knob values. */
function presetPatch(effect: EffectRow, preset: string, own?: MadeEffectPreset): ChainPatch {
  return {
    id: effectPresetPreviewId(effect.id, preset),
    name: preset,
    category: effect.kind,
    description: own
      ? `${effect.name} on ${preset}, a preset you saved: every knob where it stood.`
      : `${effect.name} on ${preset}, one of its own presets: every knob where the preset puts it.`,
    effects: [own ? { deviceId: effect.id, params: { ...own.params } } : { deviceId: effect.id, preset }],
  }
}

/**
 * The rows of the list: each effect, and under it its presets in the order
 * its panel steps through them, the ones the person saved first.
 */
export function effectBrowserRows(
  effects: readonly EffectRow[],
  saved: readonly MadeEffectPreset[] = [],
): {
  rows: PatchRow<ChainPatch>[]
  /** A row's key among the stars and recent picks: the one the Add effect list and the preset cell know it by. */
  keys: ReadonlyMap<string, string>
} {
  const rows: PatchRow<ChainPatch>[] = []
  const keys = new Map<string, string>()
  for (const effect of effects) {
    const head = effectPatch(effect)
    keys.set(head.id, deviceKey(effect.id))
    const count = effect.presets.length
    rows.push({
      patch: head,
      detail: count === 0 ? undefined : `${count} ${count === 1 ? 'preset' : 'presets'}`,
      meta: `${effect.kind} · ${effect.plugin ? [effect.format ?? 'plug-in', effect.maker].filter(Boolean).join(' · ') : 'built in'}`,
    })
    effect.presets.forEach((preset, index) => {
      const own = index < effect.yours ? savedPresetNamed(saved, effect.id, preset) : undefined
      const patch = presetPatch(effect, preset, own)
      keys.set(patch.id, presetKey(effect.id, preset))
      rows.push({
        patch,
        under: head.id,
        detail: own ? `yours · ${effect.name}` : effect.name,
        meta: own ? `Your preset of ${effect.name}` : `Preset of ${effect.name}`,
        ...(own ? { own: true } : {}),
      })
    })
  }
  return { rows, keys }
}

/** The app's own effects, as they are listed before sound is on and the engine has its registry. */
const STOCK_EFFECTS: readonly DeviceDescriptor[] = STOCK_WASM_DEVICES.filter(isInsertDevice)

const channelLabel = (id: DeviceChannel) => DEVICE_CHANNELS.find((channel) => channel.id === id)!.label

const NOTHING_LOADING = null

interface EffectBrowserProps extends PreviewModeProps {
  enabled: boolean
  /** The running engine's registry, which in the desktop app holds the plug-ins it found too; null before sound is on. */
  registry: DeviceRegistry | null
  /** The channel shown in the device strip: where an effect goes. */
  channel: DeviceChannel
  onChannelChange: (channel: DeviceChannel) => void
  /** The sound the Strokes channel edits, if there is one. */
  sound: ActiveSound | null
  /** The effects on that channel now, by registry id: their rows say so. */
  onChannel: readonly string[]
  preview: FactoryPreview
  error: string | null
  /** Adds the effect after the channel's effects (on the master, in front of its limiter). */
  onAdd: (effect: PatchDevice) => void
  /** A row has been picked up to be dragged: the page brings up the chain it can be dropped on. */
  onCarry?: () => void
  onPreview: (chain: ChainPatch) => void
}

/** Every effect with its presets: the picked row is added to the channel lit in the Onto bar. */
export default function EffectBrowser({
  enabled,
  registry,
  channel,
  onChannelChange,
  sound,
  onChannel,
  preview,
  error,
  onAdd,
  onCarry,
  onPreview,
  previewMode,
  onPreviewModeChange,
}: EffectBrowserProps) {
  const needsSound = channel === 'sound' && !sound
  // A scan in the desktop app changes what the registry lists.
  const [listed, relist] = useReducer((count: number) => count + 1, 0)
  useEffect(() => registry?.onChange(relist), [registry])
  const saved = useSavedEffectPresets()
  const effects = useMemo(
    () => effectRows(registry ? registry.list().filter(isInsertDevice) : STOCK_EFFECTS, saved.all),
    // `listed` stands for what the registry holds, which the registry itself does not show React.
    [registry, listed, saved.all],
  )
  const { rows, keys } = useMemo(() => effectBrowserRows(effects, saved.all), [effects, saved.all])
  const kinds = useMemo(
    (): PatchCategory[] => [...new Set(effects.map((effect) => effect.kind))].map((kind) => ({ id: kind, label: kind })),
    [effects],
  )
  // An effect a preview cannot render (a plug-in, a node of the browser) says so in the list's own line.
  const [unheard, setUnheard] = useState<string | null>(null)

  const target = channelLabel(channel)
  const onto = channel === 'sound' && sound ? `${target} (${sound.name})` : target
  // The kinds that suit the channel lit in Onto lead the list; the others follow, none is hidden.
  const context = useMemo((): PatchContext<ChainPatch> => {
    const order = CHANNEL_FITS[channel]
    const lead = [...new Set(order.flatMap((category) => effects.filter((effect) => effect.category === category).map((effect) => effect.kind)))]
    return {
      label: `For ${target}`,
      title: `Puts the kinds of effect that suit ${target} first: ${lead.join(', ')}`,
      has: (row) => lead.includes(row.patch.category),
      lead,
    }
  }, [channel, target, effects])
  // One string of them, so the rows are marked anew only when the chain changes. Parted by a line break:
  // a plug-in's id has its name in it, spaces and all.
  const on = onChannel.join('\n')
  const loadedOn = useMemo(
    () => new Map(on === '' ? [] : on.split('\n').map((id): [string, string] => [effectRowId(id), target])),
    [on, target],
  )

  return (
    <PatchBrowser
      noun="effect"
      things="effects and presets"
      searchFor="effects"
      pickKey={(id) => keys.get(id) ?? id}
      context={context}
      rows={rows}
      categories={kinds}
      enabled={enabled}
      canLoad={!needsSound}
      loadedOn={loadedOn}
      loadingId={NOTHING_LOADING}
      previewingId={preview.previewingId}
      renderingId={preview.renderingId}
      previewSec={preview.durationSec}
      onLoad={(patch) => {
        setUnheard(null)
        onAdd(patch.effects[0])
      }}
      onPreview={(patch) => {
        const { deviceId } = patch.effects[0]
        if (effectCanPreview(deviceId)) {
          setUnheard(null)
          onPreview(patch)
          return
        }
        preview.stop()
        const name = effects.find((effect) => effect.id === deviceId)?.name ?? deviceId
        setUnheard(`${name} cannot be previewed: a preview renders the app's own effects only. Add it and listen there.`)
      }}
      onStopPreview={preview.stop}
      loadLabel={`Add to ${target}`}
      loadHint={`Adds this to the end of the effects on ${onto}`}
      auditionInfo={
        channel === 'sound' && sound
          ? `Eight seconds through the effect on ${sound.name}, the sound it would go onto.`
          : needsSound
            ? 'Eight seconds through the effect on a dry electric piano, as there is no sound to hear it on.'
            : 'Eight seconds through the effect on a dry electric piano. With Onto on Strokes, it is heard on the painted sound instead.'
      }
      loadInfo={`Adds the picked effect after the effects on ${onto}${channel === 'master' ? ', in front of the limiter while that is last' : ''}: as it starts, or on the preset whose row is picked. The bottom bar turns to ${target} and scrolls to it, and undo takes it out. To put it between two effects, drag its row onto the chain in the bottom bar.`}
      holdInfo={`Held until there is a sound: ${target} has none to put an effect on. Pick a sample as the brush, or select a stroke on the field.`}
      detailInfo="The dim text at the right says how many presets an effect has, and on a preset which effect it is of, with “yours” in front of one you saved."
      groupInfo="One kind of effect. Each effect of it is a row that adds it as it starts; the cell in front of its name opens its own presets under it."
      onDragRow={(patch, dataTransfer) => {
        const { deviceId, preset, params } = patch.effects[0]
        setEffectDragData(dataTransfer, {
          deviceId,
          ...(preset !== undefined ? { preset } : {}),
          // One of your own presets is carried as its knob values, which is how it lands.
          ...(params !== undefined ? { params: { ...params } } : {}),
          name: patch.name,
        })
        onCarry?.()
      }}
      onDelete={(patch) => {
        const { deviceId } = patch.effects[0]
        // Only a preset the person saved has the cell; the name on its row is the name it was saved under.
        saved.remove(deviceId, patch.name)
      }}
      deleteNoun="preset"
      deleteInfo="Deletes this preset of yours for good: undo does not bring it back. An effect that is on it stays as it is set, and a piece that used it keeps its knob values."
      dragInfo="Drag it onto the chain in the bottom bar to put it at a place of your own: a line marks the gap it lands in, and the Add effect cell takes it at the end. With the bar folded or on the Mix, the chain comes up as the drag starts."
      error={error ?? preview.error ?? unheard}
      previewMode={previewMode}
      onPreviewModeChange={onPreviewModeChange}
    >
      <OntoBar noun="effect" channel={channel} onChannelChange={onChannelChange} sound={sound} />
    </PatchBrowser>
  )
}
