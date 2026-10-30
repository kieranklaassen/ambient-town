// Generating sounds: a new drone, pad, texture, hit or phrase from a seed, in
// the key of the piece. The Generate row of the browser and the agent's tool
// both come through here, so what a person makes with a click an agent makes
// the same way, and either can make the same sound again from its seed.

import { chordKeyName } from '@/audio/chords'
import {
  GENERATED_KINDS,
  freeName,
  generatedRecipe,
  newSeed,
  pieceKey,
  plainDegree,
  recipeInKey,
  sameKey,
  type GeneratedKind,
} from '@/audio/generated-sounds'
import { madeSoundUrl, type MadeSound } from '@/audio/made-sounds'

import type { AgentHost } from '../host'
import { boolean, choice, fail, integer, object, type AgentTool } from '../tool'
import { inTurn, passesMadeAgain, renderAndKeep, renderRecipe } from './making'
import { SOUND_ID, findSound } from './shared'
import { describeSound } from './sounds'

export interface GenerateArguments {
  kind?: GeneratedKind
  seed?: number
  /** The chord of the key, 1 to 7. */
  chord?: number
  /** A generated sound to put the new one in the place of. */
  soundId?: number
  audition?: boolean
  brush?: boolean
  /** False where the sound goes straight to where it was asked for (a sketch): the browser stays as it is. */
  show?: boolean
}

/**
 * Generates a sound in the key of the piece, renders it and keeps it in the
 * Made tab; with `soundId`, in the place of that generated sound, whose kind
 * and chord it keeps unless others are given.
 */
export function generateAndKeep(host: AgentHost, args: GenerateArguments) {
  // In the place of a sound it waits its turn with update_sound: asked while a change of that sound
  // renders, it would read the sound as it was and land on top of what the change was answered it kept.
  return args.soundId === undefined ? generate(host, args) : inTurn(args.soundId, () => generate(host, args))
}

/** The generated sounds that are rendering now, by the library they will be kept in: each has its name already. */
const rendering = new WeakMap<object, Set<MadeSound>>()

async function generate(host: AgentHost, args: GenerateArguments) {
  const current = args.soundId === undefined ? undefined : host.made.sound(args.soundId)
  if (args.soundId !== undefined && !current?.generated) {
    fail(
      current
        ? `"${current.name}" was not generated (or its recipe was changed by hand since), so there is no other like it to make. Leave soundId out for a new sound.`
        : `Sound ${args.soundId} is not a made sound. Leave soundId out for a new sound.`,
    )
  }
  const from = current?.generated
  const lock = host.arrangement.snapshot.key
  const sampleId = current?.sampleId ?? host.made.claimSampleId()
  const key = pieceKey(lock)
  // A chord that is asked for is taken as asked; the one a replaced sound sat on is kept by number.
  const kept = args.chord === undefined ? from?.degree : undefined
  const generated = generatedRecipe(
    sampleId,
    {
      seed: args.seed ?? newSeed(),
      kind: args.kind ?? from?.kind,
      degree: args.chord !== undefined ? args.chord - 1 : kept === undefined ? undefined : plainDegree(key, kept),
    },
    key,
  )
  const recipe: MadeSound =
    kept !== undefined && generated.generated
      ? { ...generated, generated: { ...generated.generated, degree: kept } }
      : generated
  // A sound that is still rendering is not in the Made tab yet and has its name all the same: two made at
  // once are numbered as two made one after the other are.
  const ahead = rendering.get(host.made) ?? new Set<MadeSound>()
  rendering.set(host.made, ahead)
  const named = { ...recipe, name: freeName(recipe.name, sampleId, [...host.made.snapshot.sounds, ...ahead]) }
  ahead.add(named)
  let made: Awaited<ReturnType<typeof renderAndKeep>>
  try {
    made = await renderAndKeep(host, named, current !== undefined)
  } finally {
    ahead.delete(named)
  }
  // The key moved on while it rendered, after the sounds that were there had followed it: this one follows now.
  if (!sameKey(pieceKey(host.arrangement.snapshot.key), key)) await followKey(host)
  const entry = findSound(host, sampleId)
  if (args.show !== false) host.showBrowser({ mode: 'samples', tab: 'made' })
  if (args.brush) host.pickBrush(entry)
  if (args.audition && host.engine()) await host.playSample(entry)
  await host.settle()
  // As it is kept, which is in the key the piece has now.
  const how = host.made.sound(sampleId)?.generated ?? recipe.generated
  return {
    ...made,
    ...describeSound(host, findSound(host, sampleId)),
    seed: how?.seed,
    asked: how?.kind,
    key: chordKeyName(host.arrangement.snapshot.key),
    chord: how?.pitched ? how.chord : null,
    chordNumber: how?.pitched ? how.degree + 1 : null,
    followsKey: how?.pitched ?? false,
    url: madeSoundUrl(sampleId),
    where: 'Browser, Samples, From: Made',
  }
}

/**
 * Brings every generated sound into the key of the piece as it is now: each
 * is made again from its seed there. One whose audio is in use is rendered
 * and swapped under its strokes, and so are the passes strokes play of it a
 * way; the others only have their recipe changed, and are rendered when
 * next needed. Stops early when the key changes again
 * meanwhile (whoever changed it calls this again). Returns how many moved.
 */
export async function followKey(host: AgentHost): Promise<number> {
  const key = pieceKey(host.arrangement.snapshot.key)
  const current = () => sameKey(pieceKey(host.arrangement.snapshot.key), key)
  let moved = 0
  for (const { sampleId } of host.made.snapshot.sounds) {
    if (!current()) break
    // Read again each time: an earlier render took a while, and the list may have changed under it.
    const sound = host.made.sound(sampleId)
    const next = sound && recipeInKey(sound, key)
    if (!sound || !next) continue
    const recipe: MadeSound = {
      ...next,
      // Named as the analysis named it when it was first rendered: the notes moved, the sound did not.
      kind: sound.kind,
      name: freeName(next.name, sampleId, host.made.snapshot.sounds),
    }
    const engine = host.engine()
    const audio = engine?.sample(sampleId) ? await renderRecipe(host, recipe) : null
    // The render took a while. The key moved on: whoever moved it follows it again.
    if (!current()) break
    // The sound was deleted, or another was put in its place, meanwhile: this render is of
    // a sound that is no longer there, and the rest still have to follow.
    if (host.made.sound(sampleId) !== sound) continue
    host.made.saveSound(recipe)
    host.arrangement.soundRenamed(sampleId, recipe.name)
    if (audio) await host.adoptSample(sampleId, audio, true)
    // A stroke that plays it a way plays passes of it, which may be loaded where the sound itself is not.
    await passesMadeAgain(host, sampleId, audio ?? undefined)
    moved += 1
  }
  if (moved > 0) await host.settle()
  return moved
}

export const generatingTools: AgentTool[] = [
  {
    name: 'generate_sound',
    title: 'Generate a sound',
    description:
      'Makes a new sound from a seed, in the key of the piece, and puts it in the browser under Made: a drone, a pad, a texture (wind, rain, a grain cloud), a single hit (a bell, a bowl, a piano note) or a short phrase in free time. The seed decides which instrument plays, how it is set and, for a phrase, the line; the key (set_play_tools, root and scale) and the chord of the key decide the notes. The same seed, kind and chord in the same key always give the same sound, so a sound can be made again from what the result says. With soundId the new sound takes the place of a generated one, and its strokes play the new one: leave seed out for another of the same kind on the same chord, or give its seed and a chord to move it to that chord. A generated sound follows the key: when the key changes it is made again there (weather with no pitch stays as it is). The result says what was rendered: detected kind, level, length, the chord by name. Paint it with add_strokes; nothing is on the timeline until you do. For a sound described part by part, use create_sound.',
    area: 'making',
    input: object({
      kind: choice(
        'What to make. Left out, the seed decides; with soundId, the kind of the sound being replaced.',
        GENERATED_KINDS,
      ),
      seed: integer('Any whole number from 0 to 4294967295. Left out, one is drawn.', {
        minimum: 0,
        maximum: 4_294_967_295,
      }),
      chord: integer(
        'The chord of the key it sits on: 1 is the key\'s own chord, 4 and 5 the ones a fourth and a fifth up, to 7. Left out, the seed decides (the key\'s own most often); with soundId, the chord of the sound being replaced.',
        { minimum: 1, maximum: 7 },
      ),
      soundId: { ...SOUND_ID, description: 'A generated sound (list_sounds, source made) to put the new one in the place of.' },
      audition: boolean('Play it once when it is ready (needs audio running).'),
      brush: boolean('Make it the brush, so the person can paint with it straight away.'),
    }),
    run: (args: GenerateArguments, host) => generateAndKeep(host, args),
  },
]
