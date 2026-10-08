import type { PublicPiece } from './piece'

/**
 * What the playback asks of an audio element. The page hands it the one in its layout
 * (player.tsx), and a test hands it a stand-in.
 */
export interface Sound {
  src: string
  currentTime: number
  readonly duration: number
  play(): Promise<void>
  pause(): void
  addEventListener(type: string, heard: () => void): void
  removeEventListener(type: string, heard: () => void): void
}

/** `loading` is from a press of play until the element says it plays. */
export type Status = 'stopped' | 'loading' | 'playing'

/** What the page draws of the playback. It changes with a press or a word from the element, never by the second. */
export interface Playing {
  /** The piece that is loaded: nothing until the first play. */
  piece: PublicPiece | null
  status: Status
  /** The loaded piece cannot be played: it was taken down, or the browser cannot play its bytes. */
  failed: boolean
}

const NOTHING: Playing = { piece: null, status: 'stopped', failed: false }

export type Playback = ReturnType<typeof createPlayback>

/**
 * What plays on the public pages: one audio element, the piece loaded into it, and the rows
 * that piece was started from, so the next one follows when it ends. Where the piece stands
 * by the second is the element's own clock, read with `seconds()` and never kept here.
 */
export function createPlayback() {
  let sound: Sound | null = null
  let state = NOTHING
  /** The list the loaded piece was started from. */
  let rows: PublicPiece[] = []
  /** Where the piece is to start, until the element has read enough of the file to be there. */
  let from: number | null = null
  /** The loaded piece was reached by the one before it ending, not by a press. */
  let followed = false
  const listening = new Set<() => void>()

  /** A word from the element that changes nothing, a `playing` after a seek, is no news to the page. */
  const set = (change: Partial<Playing>) => {
    const after = { ...state, ...change }
    if (after.piece === state.piece && after.status === state.status && after.failed === state.failed) return
    state = after
    for (const changed of listening) changed()
  }

  const loaded = (piece: PublicPiece) => state.piece?.slug === piece.slug
  /** The element's own length once it has one. Until then, and for a stream with none, the server's. */
  const known = () => sound !== null && Number.isFinite(sound.duration) && sound.duration > 0
  const length = () => (known() ? sound!.duration : (state.piece?.durationSec ?? 0))

  function load(piece: PublicPiece, at: number, after = false) {
    // A playable piece with no audio beside it has no file to play here: it is played on its own page (stage.tsx).
    if (!sound || piece.audio === null) return
    followed = after
    sound.src = piece.audio
    from = at > 0 ? at : null
    if (from !== null) sound.currentTime = from
    set({ piece, status: 'stopped', failed: false })
  }

  function start() {
    if (!sound) return
    const piece = state.piece
    set({ status: 'loading' })
    // A play that another press overtook is refused too, and that one is no news.
    sound.play().catch((refusal: unknown) => {
      const overtaken = refusal instanceof Error && refusal.name === 'AbortError'
      if (!overtaken && state.piece === piece && state.status === 'loading') set({ status: 'stopped' })
    })
  }

  function go(to: number) {
    if (!sound) return
    const at = Math.min(Math.max(0, to), length())
    sound.currentTime = at
    from = known() ? null : at
  }

  /**
   * Plays the row after the loaded piece, in the list it was started from: the next one that
   * has audio, since a playable piece with none is played on its own page. False at the end
   * of the list.
   */
  function next(): boolean {
    const at = rows.findIndex((row) => row.slug === state.piece?.slug)
    const after = at < 0 ? undefined : rows.slice(at + 1).find((row) => row.audio !== null)
    if (!after) return false
    load(after, 0, true)
    start()
    return true
  }

  const heard: Record<string, () => void> = {
    playing: () => {
      if (state.piece) set({ status: 'playing' })
    },
    pause: () => {
      if (state.status !== 'stopped') set({ status: 'stopped' })
    },
    ended: () => {
      if (!next()) set({ status: 'stopped' })
    },
    error: () => {
      if (!state.piece) return
      const passedTo = followed
      set({ status: 'stopped', failed: true })
      // A piece nobody pressed is not stopped at: the row after it is tried, and so on to the end of the list.
      if (passedTo) next()
    },
    // Some browsers drop a time set before they have read the file, so it is set again here.
    loadedmetadata: () => {
      if (!sound || from === null) return
      sound.currentTime = from
      from = null
    },
  }

  return {
    /** Takes the audio element. What comes back lets go of it. */
    attach(element: Sound): () => void {
      sound = element
      for (const [event, hear] of Object.entries(heard)) element.addEventListener(event, hear)
      return () => {
        for (const [event, hear] of Object.entries(heard)) element.removeEventListener(event, hear)
        if (sound === element) sound = null
      }
    },

    subscribe(changed: () => void): () => void {
      listening.add(changed)
      return () => {
        listening.delete(changed)
      }
    },

    /** The same object until something changes, so React can hold it. */
    playing: (): Playing => state,

    /**
     * Play, on a piece: it plays, or is paused if it is the one playing. `list` is the rows it
     * is started from; left out, or for a piece already loaded, the rows stay as they were.
     */
    toggle(piece: PublicPiece, list?: PublicPiece[]) {
      if (!sound || piece.audio === null) return
      if (!loaded(piece) || state.failed) {
        if (list) rows = list
        load(piece, 0)
        start()
      } else if (state.status === 'stopped') {
        start()
      } else {
        sound.pause()
        set({ status: 'stopped' })
      }
    },

    /**
     * Goes to a point of a piece, given as a part of its length from 0 to 1. The loaded piece
     * is moved and plays or stays paused as it was; any other is loaded and played from there.
     */
    seek(piece: PublicPiece, part: number, list?: PublicPiece[]) {
      if (piece.audio === null) return
      if (loaded(piece) && !state.failed) return go(part * length())
      if (list) rows = list
      load(piece, part * piece.durationSec)
      start()
    },

    /** Pauses what plays, for something else that is about to sound: a playable piece on its page. */
    pause() {
      if (!sound || state.status === 'stopped') return
      sound.pause()
      set({ status: 'stopped' })
    },

    /**
     * Lets go of a piece that was deleted: it stops if it is the one loaded, nothing is loaded
     * in its place, and it is no longer among the rows that play on.
     */
    drop(piece: PublicPiece) {
      rows = rows.filter((row) => row.slug !== piece.slug)
      if (!loaded(piece)) return
      sound?.pause()
      from = null
      set(NOTHING)
    },

    /** Moves the loaded piece by so many seconds, and no further than its ends. */
    move(by: number) {
      if (sound && state.piece) go((from ?? sound.currentTime) + by)
    },

    /** Takes over a piece that was started on the browser's own control: at its second, playing if it was. */
    adopt(piece: PublicPiece, at: number, playing: boolean) {
      rows = [piece]
      load(piece, at)
      if (playing) start()
    },

    /** Where the loaded piece stands, by the element's clock. */
    seconds: (): number => from ?? sound?.currentTime ?? 0,

    length,
  }
}
