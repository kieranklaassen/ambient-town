// The passes of ways whose audio a page keeps -------------------------------
//
// A pass of a way (stroke-ways.ts) is audio as long as its sound, rendered
// under an id of its own. The page asks for the ones the piece's strokes
// name and the ones a press is making; one that no stroke names any longer
// (another way was set, the press was dropped or replaced, an undo) is let
// go of, and a stroke that names it again has it read back from where
// renders are kept.
//
// The keeper holds the ids that were asked for and decides when one may go.
// It is no part of React: the page gives it the strokes as they are and what
// forgets a sample in the engine.

import { wayAudioIds, wayPassesUnnamed } from './stroke-ways'

type Played = Parameters<typeof wayAudioIds>[0]

export interface WayPassKeeperHost {
  /** The piece's strokes as they are now. */
  strokes: () => readonly Played[]
  /** Lets a pass's audio go where the page plays from. */
  forget: (id: number) => void
}

export class WayPassKeeper {
  private readonly held = new Set<number>()
  /** The passes being made for presses that have not ended, one list for each press. */
  private readonly inWork = new Set<readonly number[]>()
  /** How many loads of each pass are on their way. */
  private readonly loading = new Map<number, number>()

  constructor(private readonly host: WayPassKeeperHost) {}

  /**
   * A pass's audio is asked for: it is held from here. With the load that
   * brings it, it is not let go of while that is on its way (audio that
   * arrives after it was let go would stay for good), and is looked at again
   * once the load has ended, however it ended.
   */
  hold(id: number, load?: Promise<unknown>): void {
    this.held.add(id)
    if (!load) return
    this.loading.set(id, (this.loading.get(id) ?? 0) + 1)
    const ended = () => {
      const left = (this.loading.get(id) ?? 1) - 1
      if (left > 0) this.loading.set(id, left)
      else this.loading.delete(id)
      this.letGo()
    }
    load.then(ended, ended)
  }

  /** These strokes' passes are being made, until what it returns is called: then every pass no stroke names is let go of. */
  making(strokes: readonly Played[]): () => void {
    const mine = strokes.flatMap((stroke) => wayAudioIds(stroke) ?? [])
    this.inWork.add(mine)
    return () => {
      this.inWork.delete(mine)
      this.letGo()
    }
  }

  /** Lets go of every held pass that no stroke names, no press is making and no load is bringing. */
  letGo(): void {
    if (this.held.size === 0) return
    const inWork = new Set([...this.inWork].flat())
    for (const id of wayPassesUnnamed(this.host.strokes(), this.held)) {
      if (inWork.has(id) || this.loading.has(id)) continue
      this.held.delete(id)
      this.host.forget(id)
    }
  }
}
