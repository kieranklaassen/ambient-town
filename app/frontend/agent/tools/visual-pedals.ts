// Pedals on the picture: an effect of the piece drawn over its visuals as its own plate, the way gear lies on a
// table that is filmed from above (`pages/live/visual-pedals.ts`). The piece keeps which effect lies where, so
// laying, moving and lifting one are edits of the piece, each one undo step. An effect is named here as the device
// tools name it: its channel, the sound for the Strokes channel, and its place in the chain. A pedal that lies on
// the picture has a number, counted from the first from 1: the last is drawn over the others.

import {
  layPedal,
  liftPedal,
  liftPedals,
  PEDAL_FIRST_SIZE,
  PEDAL_LEAST_SIZE,
  PEDAL_MOST_SIZE,
  PEDAL_MOST_TURN,
  pedalOf,
  sameVisualSet,
  VISUAL_PEDALS_MAX,
  type VisualSet,
  withoutLostPedals,
} from '@kieranklaassen/live-mix/visuals'

import type { EffectChannel, LiveEngine } from '@/audio/live-engine'
import { soundsOf } from '@/pages/live/arrangement'
import { pedalDevices, type PedalDevice } from '@/pages/live/visual-pedals'

import type { AgentHost } from '../host'
import { boolean, fail, integer, number, object, type AgentTool } from '../tool'
import { CHANNEL_ARGUMENTS, findSound, needEngine } from './shared'

/** Every effect of the piece that is in the graph now; none while there is no engine. */
function effectsOf(engine: LiveEngine | null): PedalDevice[] {
  return engine ? pedalDevices(engine, soundsOf(engine.arbiter.score)) : []
}

/**
 * The pedals on the picture as a tool tells them: numbered from the first from 1, each with the effect it shows as
 * the device tools name it, and where it lies. `gone` marks one whose effect is not in the piece now: it is not
 * drawn, and an undo that brings the effect back brings it back.
 */
export function describePedals(host: AgentHost) {
  const set = host.arrangement.snapshot.visuals
  if (set.pedals.length === 0) return []
  const engine = host.engine()
  const effects = new Map(effectsOf(engine).map((effect) => [effect.id, effect]))
  const picked = host.state().visuals.pedal
  return set.pedals.map((pedal, index) => {
    const effect = effects.get(pedal.device)
    return {
      pedal: index + 1,
      ...(effect
        ? {
            channel: effect.channel,
            ...(effect.sampleId !== null ? { soundId: effect.sampleId, sound: effect.where } : {}),
            index: effect.index,
            deviceId: effect.device.id,
            name: effect.name,
          }
        : // With no engine there is no chain to find it in: nothing is said of where it is.
          engine
          ? { gone: true }
          : {}),
      x: pedal.x,
      y: pedal.y,
      size: pedal.size,
      turn: pedal.turn,
      // Only a pedal that is drawn is picked: one whose effect went shows nowhere.
      ...(effect && pedal.device === picked ? { selected: true } : {}),
    }
  })
}

/** The id the piece knows an effect by, found by its channel and its place in the chain. */
async function effectId(host: AgentHost, args: { channel: EffectChannel; soundId?: number; index: number }): Promise<string> {
  const engine = needEngine(host)
  // An undo or the person's own edit may still be on its way into the graph, and an effect is found by its place there.
  await engine.whenRendered()
  if (args.channel === 'sound' && args.soundId == null) fail('The "sound" channel needs a soundId: which sound\'s strokes?')
  const sound = args.channel === 'sound' ? findSound(host, args.soundId!) : null
  const target = engine.effectHost(args.channel, sound?.id ?? null)
  const effects = target ? target.host.inserts.slice(target.pinned) : []
  const device =
    effects[args.index] ??
    fail(
      effects.length === 0
        ? `${sound ? `"${sound.name}"` : 'That channel'} has no effects: add_effect puts one on it, and get_channel lists the ones there are.`
        : `There is no effect ${args.index}: the chain has ${effects.length} (0 to ${effects.length - 1}; get_channel lists them).`,
    )
  return (
    engine.arbiter.deviceIdFor(device) ??
    fail('That effect is not kept with the piece, and the picture shows only what the piece keeps: put it on the channel anew with add_effect.')
  )
}

const X = number('Where its middle is across the picture: 0 is the left edge, 1 the right. Left out, a new pedal takes the next free spot of the table, and one that lies there stays.', { minimum: 0, maximum: 1 })
const Y = number('Where its middle is down the picture: 0 is the top, 1 the bottom.', { minimum: 0, maximum: 1 })
const SIZE = number(`How tall it is, as a share of the picture's height: ${PEDAL_LEAST_SIZE} to ${PEDAL_MOST_SIZE}; a new pedal is ${PEDAL_FIRST_SIZE}.`, { minimum: PEDAL_LEAST_SIZE, maximum: PEDAL_MOST_SIZE })
const TURN = number(`How far it is turned, in degrees: ${-PEDAL_MOST_TURN} to ${PEDAL_MOST_TURN}, 0 is upright. A new pedal lies a little askew, as one that was put down by hand.`, { minimum: -PEDAL_MOST_TURN, maximum: PEDAL_MOST_TURN })

/**
 * The pedal tools. `describe` is what they answer with: the piece's visuals as get_visuals gives them, which
 * `tools/visuals.ts` hands in, since it is that file that tells the visuals.
 */
export function visualPedalTools(describe: (host: AgentHost) => object): AgentTool[] {
  return [
    {
      name: 'lay_pedal',
      title: 'Lay an effect on the picture as a pedal',
      description: `Lays one of the piece's effects on the picture of its visuals as a pedal: the effect's own plate, drawn over the picture the way gear lies on a table filmed from above, with its knobs where they stand, its lamp for its bypass and its display showing what it does. It is what a press on an effect's row does in the Pedals part of the browser's Visuals tab, and what dragging a pedal on the picture does. The effect is named as the device tools name it: channel, soundId for the "sound" channel, and index, its place in the chain (get_channel). x and y are where its middle is, as shares of the picture; size is its height as a share of the picture's; turn is in degrees. For an effect that already lies there, what is given changes and the rest stays, and it comes to lie over the other pedals; with nothing but the effect given it is only picked, so that its knobs show under Pedals. A pedal is shown, never played: the effect is turned with the device tools, and the pedal follows. The same pedals show in the Visuals tab, with the picture filling the window and in the window of its own (show_visuals), and the table style ("table" in list_visual_styles) is a ground made for them. The picture holds ${VISUAL_PEDALS_MAX}. Saved with the piece; one undo step. An effect that is removed takes its pedal with it. On a station in control mode it runs on the main station, where the effects are. Returns the pedal's number and the piece's visuals, with pedals as get_visuals gives them.`,
      area: 'strokes',
      input: object({ ...CHANNEL_ARGUMENTS, index: integer('Which effect: its place in the chain, 0 first (see get_channel).', { minimum: 0 }), x: X, y: Y, size: SIZE, turn: TURN }, ['channel', 'index']),
      needsAudio: true,
      run: async (args: { channel: EffectChannel; soundId?: number; index: number; x?: number; y?: number; size?: number; turn?: number }, host) => {
        const id = await effectId(host, args)
        const before = host.arrangement.snapshot.visuals
        const lies = pedalOf(before, id) !== null
        // A pedal whose effect went from the piece holds a place nothing is drawn in: those go when a new one is laid.
        const from: VisualSet = lies ? before : withoutLostPedals(before, new Set(effectsOf(host.engine()).map((effect) => effect.id)))
        const { set, pedal } = layPedal(from, id, {
          ...(args.x !== undefined ? { x: args.x } : {}),
          ...(args.y !== undefined ? { y: args.y } : {}),
          ...(args.size !== undefined ? { size: args.size } : {}),
          ...(args.turn !== undefined ? { turn: args.turn } : {}),
        })
        if (!pedal) fail(`The picture holds ${VISUAL_PEDALS_MAX} pedals and has them: lift_pedal takes one off.`)
        // A call that leaves the pedal as it lay writes nothing, and is no step.
        if (!sameVisualSet(before, set)) host.arrangement.setVisuals(set, lies ? 'Move pedal' : 'Lay pedal on the picture')
        host.selectPedal(id)
        await host.settle()
        return { pedal: host.arrangement.snapshot.visuals.pedals.findIndex((each) => each.device === id) + 1, ...describe(host) }
      },
    },
    {
      name: 'lift_pedal',
      title: 'Take a pedal off the picture',
      description:
        'Takes a pedal off the picture of the piece\'s visuals: Take off, under the picked pedal in the Pedals part of the browser\'s Visuals tab, or a press on its row there. pedal is its number in get_visuals, counted from the first from 1; the pedals after it each count one lower. With all: true every pedal goes. The effects themselves stay in the piece as they are, and sound as before: only the picture changes. One undo step. Returns the piece\'s visuals.',
      area: 'strokes',
      input: object({
        pedal: integer('The pedal, by its number in get_visuals: counted from the first from 1.', { minimum: 1, maximum: VISUAL_PEDALS_MAX }),
        all: boolean('Take every pedal off the picture.'),
      }),
      run: async (args: { pedal?: number; all?: boolean }, host) => {
        if (args.all && args.pedal !== undefined) fail('Give pedal or all, not both.')
        const set = host.arrangement.snapshot.visuals
        if (args.all) {
          if (set.pedals.length > 0) host.arrangement.setVisuals(liftPedals(set), 'Take pedals off the picture')
          host.selectPedal(null)
        } else {
          if (args.pedal === undefined) fail('Say which pedal to take off (pedal, its number in get_visuals), or all: true.')
          const count = set.pedals.length
          const pedal =
            set.pedals[args.pedal - 1] ??
            fail(
              count === 0
                ? 'No pedal lies on the picture: lay_pedal lays one.'
                : `There is no pedal ${args.pedal}: ${count === 1 ? 'one pedal lies' : `pedals 1 to ${count} lie`} on the picture (get_visuals).`,
            )
          host.arrangement.setVisuals(liftPedal(set, pedal.device), 'Take pedal off the picture')
          if (host.state().visuals.pedal === pedal.device) host.selectPedal(null)
        }
        await host.settle()
        return describe(host)
      },
    },
  ]
}
