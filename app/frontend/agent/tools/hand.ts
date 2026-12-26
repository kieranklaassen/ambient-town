// The hand: the five sounds focus mode draws with, one of each kind, dealt by
// lot from the sounds the page makes itself (`pages/live/focus-hand.ts`). What
// the person does on the bar under the field an agent does with these tools:
// read the hand, deal it again, pick a slot or Any as the brush, hold a sound
// or put one in a slot, and throw the hand onto the field. Focus mode itself,
// and full screen, are the view's: set_layout.

import { GENERATED_KIND_LABELS } from '@/audio/generated-sounds'
import { HAND_KINDS, anySlot, brushSlot, type HandKind } from '@/pages/live/focus-hand'
import { LOOP_LENGTH_SEC } from '@/pages/live/timeline-model'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, boolean, choice, fail, integer, object, round, type AgentTool } from '../tool'
import { NOTHING_SOUNDS, SOUND_ID, isHeard, paintSound } from './shared'
import { describeIn } from './strokes'

const SLOT_WORDS = 'drone, pad, texture, oneshot (a single hit) or melodic (a short phrase)'

const slotOf = (kind: HandKind): number => HAND_KINDS.indexOf(kind)

/** The hand as the tools hand it over: each slot's sound, which is the brush, and which the next stroke takes. */
export function describeHand(host: AgentHost) {
  const state = host.hand.snapshot
  const next = brushSlot(state)
  const after = state.pick === 'any' ? anySlot(state, state.strokes + 1) : null
  const named = (slot: number | null) => {
    const sound = slot === null ? null : host.hand.sound(slot)
    return slot === null || !sound ? null : { slot: HAND_KINDS[slot], soundId: sound.id, name: sound.name }
  }
  const { on: focus, bar } = host.state().focus
  // Why the person does not see the hand, when they do not.
  const note = !focus
    ? 'Focus mode is off, so the person does not see the hand and their brush is not the hand\'s: set_layout with focus true shows it. The hand can be read, dealt and thrown meanwhile.'
    : bar === 'perform'
      ? 'The perform bar is up in place of the hand, so the person does not see the hand: set_layout with focusBar "hand" shows it. While the perform bar is up a press on a stroke takes its sound out or brings it back. The hand can be read, dealt and thrown meanwhile, and its five sounds are the cues of the perform bar (play_cue with soundId).'
      : bar === 'play'
        ? 'The glass is up in place of the hand, so the person does not see the hand: set_layout with focusBar "hand" shows it. The hand can be read, dealt and thrown meanwhile.'
        : null
  return {
    focusMode: focus,
    // The brush of focus mode: one slot's sound, or `any`, each stroke the next sound of a round drawn by lot.
    pick: state.pick === 'any' ? 'any' : HAND_KINDS[state.pick],
    // The sound the next stroke painted in focus mode is of, and with Any the one after it.
    next: named(next),
    ...(after === null ? {} : { then: named(after) }),
    slots: HAND_KINDS.map((kind, slot) => {
      const sound = host.hand.sound(slot)
      return {
        slot: kind,
        label: GENERATED_KIND_LABELS[kind],
        soundId: sound?.id ?? null,
        name: sound?.name ?? null,
        // Deal leaves a held slot as it is.
        held: state.held[slot],
        ...(sound?.description ? { description: sound.description } : {}),
        // A sound put there by hand need not be of the slot's kind: it is thrown as the slot's kind falls all the same.
        ...(sound && sound.kind !== kind ? { soundKind: sound.kind ?? 'other' } : {}),
      }
    }),
    ...(note === null ? {} : { note }),
  }
}

export const handTools: AgentTool[] = [
  {
    name: 'get_hand',
    title: 'Read the hand',
    description:
      `The hand: the five sounds focus mode draws with, on the bar under the field. One slot for each kind (${SLOT_WORDS}), each holding one sound dealt by lot from the factory sounds and the made ones, in the key of the piece. For each slot, its sound (soundId, name, what it is) and whether it is held (Deal leaves it). pick is the brush of focus mode: one slot, or "any", where each stroke the person paints is the next sound of a round; next is the sound their next stroke takes. To lay one of these sounds yourself use add_strokes with its soundId, as the person drags a slot onto the field.`,
    area: 'strokes',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: async (_args: Record<string, never>, host) => {
      await host.settle()
      return describeHand(host)
    },
  },
  {
    name: 'deal_hand',
    title: 'Deal the hand',
    description:
      'Deals the hand again: Deal on the bar of focus mode, a shuffle of what there is to draw with. Every slot that is not held gets the next sound of its kind, at random; a kind goes through every sound it has before one comes round again, so dealing on is a walk through all of them. Nothing on the field changes, and it is no undo step: the hand is the person\'s own, like the brush. To keep a sound while the rest change, hold it first (set_hand). Returns the new hand.',
    area: 'strokes',
    input: NO_ARGUMENTS,
    run: async (_args: Record<string, never>, host) => {
      await host.settle()
      host.dealHand()
      await host.settle()
      const hand = describeHand(host)
      if (hand.slots.every((slot) => slot.soundId === null)) {
        fail('There is nothing to deal: no factory or made sounds are listed yet. Try again in a moment.')
      }
      return hand
    },
  },
  {
    name: 'set_hand',
    title: 'Pick, hold or fill a slot of the hand',
    description:
      'Changes the hand of focus mode, as a press on its bar does. pick makes one slot\'s sound the brush, or "any": each stroke the person paints is then the next sound of the hand, in an order drawn by lot. skip, with Any picked, passes over the sound that is next (Any pressed again). slot with held holds that slot\'s sound, so Deal leaves it, or lets it go. slot with soundId puts a sound in that slot, whatever its kind: one you made with generate_sound, say, which is what New on the bar does (generate_sound with the slot\'s kind, then this). Nothing on the field changes. Returns the hand. A pick does not play the sound: audition_sound does.',
    area: 'strokes',
    input: object({
      pick: choice('The brush of focus mode: a slot, or "any" for each sound in turn.', ['any', ...HAND_KINDS]),
      skip: boolean('With Any picked: pass over the sound that is next.'),
      slot: choice(`The slot to hold or to fill, by the kind it is dealt: ${SLOT_WORDS}.`, HAND_KINDS),
      held: boolean('Hold the slot\'s sound (true) so Deal leaves it, or let it go (false). Needs slot.'),
      soundId: { ...SOUND_ID, description: 'A sound to put in the slot (list_sounds). Needs slot.' },
    }),
    run: async (
      args: { pick?: 'any' | HandKind; skip?: boolean; slot?: HandKind; held?: boolean; soundId?: number },
      host,
    ) => {
      await host.settle()
      const { hand } = host
      if ((args.held !== undefined || args.soundId !== undefined) && args.slot === undefined) {
        fail('held and soundId are about one slot: give slot with them. Nothing was changed.')
      }
      if (args.slot !== undefined && args.held === undefined && args.soundId === undefined) {
        fail('slot names the slot that held or soundId is about: give one of them, or pick to make a slot the brush. Nothing was changed.')
      }
      if (args.soundId !== undefined) paintSound(host, args.soundId)
      // Refused before anything is changed: skip is about Any, as the pick will stand once this call is done.
      if (args.skip && (args.pick ?? (hand.snapshot.pick === 'any' ? 'any' : 'slot')) !== 'any') {
        fail('skip passes over the sound Any has come to: it needs pick "any". Nothing was changed.')
      }
      const picked = args.pick !== undefined && args.pick !== 'any' ? slotOf(args.pick) : null
      // The slot that is picked may be the one being filled in this call.
      if (picked !== null && hand.sound(picked) === null && !(args.slot === args.pick && args.soundId !== undefined)) {
        fail(`The ${args.pick} slot of the hand is empty: there is no sound of that kind to deal. Put one in it (slot with soundId), or pick another. Nothing was changed.`)
      }
      if (args.slot !== undefined && args.held !== undefined && args.soundId === undefined && hand.sound(slotOf(args.slot)) === null) {
        fail(`The ${args.slot} slot of the hand is empty, so there is nothing to hold. Nothing was changed.`)
      }
      if (args.slot !== undefined) {
        const slot = slotOf(args.slot)
        if (args.soundId !== undefined && !hand.put(slot, args.soundId)) {
          fail(`Sound ${args.soundId} is not one the page lists now, so it cannot go in the hand. Call list_sounds for the ones that are. Nothing was changed.`)
        }
        if (args.held !== undefined) hand.hold(slot, args.held)
      }
      if (args.pick !== undefined) hand.pick(args.pick === 'any' ? 'any' : slotOf(args.pick))
      if (args.skip) hand.turn()
      await host.settle()
      return describeHand(host)
    },
  },
  {
    name: 'scatter_hand',
    title: 'Scatter the hand on the field',
    description:
      'Throws the hand onto the field: Scatter on the bar of focus mode. Each sound of the hand lands as a few strokes placed by lot, shaped by its slot: the drone lies long at the back, the pad and the texture across some bars in the middle, the hit and the phrase near the front at their own length, more than once, the later ones on only some passes (their chance). A factory sound that keeps time and ends (ends in list_sounds: a rise, a sweep) lands whole from a bar line whatever its slot, with no fade. All of it is on the beat grid of the piece as it is, nothing lands on a stroke that is there, and a throw that finds no room for a stroke leaves it out. One undo step; the loop starts if it was stopped. again first takes back the throw before this one, when that is still the last thing done, so the hand is thrown another way in place of it, as Scatter pressed twice does; without it the throw adds to what is there. throw names a throw: the same number with the same hand on the same field lays the same strokes. A first sketch to listen to and paint over, not a finished piece. Returns the strokes it laid.',
    area: 'strokes',
    input: object({
      again: boolean('Take back the throw before this one first, when it is still the last thing done.'),
      throw: integer('Which throw: left out, a new one each time.', { minimum: 0, maximum: 4_294_967_295 }),
    }),
    run: async (args: { again?: boolean; throw?: number }, host) => {
      await host.settle()
      if (host.hand.hand().every((sound) => sound === null)) {
        fail('The hand is empty: there are no factory or made sounds to throw yet. Try again in a moment.')
      }
      const asked = host.scatterHand({ again: args.again === true, ...(args.throw === undefined ? {} : { throw: args.throw }) })
      // On a remote the throw before is the main station's to take back, and the hand is thrown once it has.
      const thrown = asked.later ? await asked.later : asked
      if (!thrown) {
        fail('The throw before this one was not taken back: the main station has done something since, so it stays on the field. Call scatter_hand without again to throw on top of it.')
      }
      await host.settle()
      const describe = describeIn(host)
      const laid = new Set(thrown.laid.map((stroke) => stroke.id))
      return {
        scattered: host.arrangement.strokes.filter((stroke) => laid.has(stroke.id)).map(describe),
        throw: thrown.throw,
        tookBackTheLast: thrown.again,
        total: host.arrangement.strokes.length,
        loopLengthSec: round(LOOP_LENGTH_SEC, 4),
        transport: host.state().transport,
        ...(thrown.laid.length === 0
          ? { note: 'Nothing was laid: the field has no room left where the hand\'s sounds fall. Remove some strokes (remove_strokes) or make the piece longer (set_length), and throw again.' }
          : {}),
        ...(isHeard(host) ? {} : { audio: NOTHING_SOUNDS }),
      }
    },
  },
]
