// The Sync view: the sound and a picture drawn against each other as they run, and how far apart they move.
//
// Three lines over the last seconds, newest at the right: the sound as it leaves the speakers, what the picture is
// handed of the strokes at the playhead, and how lit the picture really is. Under them, in words, how far apart
// they move and when the picture is seen against the sound (`visual-sync.ts`). It lies under the picture in the Visuals tab and over the foot of the
// picture where that fills the window or shows in a window of its own.
//
// It is styled here and nowhere else: in the window on a second screen none of the page's styles are loaded.

import { useEffect, useRef, useState, type CSSProperties } from 'react'

import { frameIntervalMs, infoProps, infoText, subscribeFrames, useFrameScheduler, type FrameScheduler, type InfoProps } from '@kieranklaassen/live-mix/react'

import { SYNC_PIECE, SYNC_SOUND, syncWords, type SyncPicture, type SyncReport, type VisualSync } from './visual-sync'

/** How many seconds the lines show, how often they are drawn a second, and how often the words are read anew, in milliseconds. */
const SHOWN_SEC = 6
const DRAWN_FPS = 20
const WORDS_EVERY_MS = 500
const LINES_PX = 42

const SOUND_COLOUR = '#f4f1e8'
const PIECE_COLOUR = '#e0a04a'
const PICTURE_COLOUR = '#6fc3d6'

const SEEN_COLOUR = '#b9b4a6'

/** What the strip says of itself in the info view. */
export const SYNC_STRIP_INFO: InfoProps = infoProps(
  'Sync',
  infoText(
    'Top: the sound at the speakers. Middle: the strokes as the picture is handed them. Bottom: how lit the picture is. Six seconds, newest at the right.',
    'Seen is when the picture reaches the eye, counting 25 ms for the screen, which is not measured. "Not sure": the two did not clearly move together.',
  ),
)

export interface VisualSyncStripProps {
  sync: VisualSync
  /** The picture this strip is about. */
  where: SyncPicture
  /** The frames of the window the strip is drawn in, where that is not this page's. */
  frame?: FrameScheduler
  /**
   * The picture's canvas, where nothing else tells the measure of its paints: the window on a second screen
   * paints its own, and the strip reads it there on that window's frames.
   */
  picture?: () => HTMLCanvasElement | null
  /** Laid over the foot of the picture, not under it. */
  over?: boolean
  /** What the info view says of it: `SYNC_STRIP_INFO` where nothing is said. */
  info?: InfoProps
  testId?: string
}

const BOX: CSSProperties = {
  boxSizing: 'border-box',
  background: 'rgba(8, 8, 8, 0.82)',
  color: SOUND_COLOUR,
  font: '10px/14px ui-monospace, SFMono-Regular, Menlo, monospace',
  padding: '3px 6px 4px',
  textAlign: 'left',
  cursor: 'default',
}
const OVER: CSSProperties = { position: 'absolute', left: 0, right: 0, bottom: 0, zIndex: 2 }
// Said in full: the window on a second screen stretches every canvas over itself.
const LINES: CSSProperties = { position: 'relative', inset: 'auto', display: 'block', width: '100%', height: LINES_PX, opacity: 1 }
const KEY: CSSProperties = { display: 'inline-block', width: 8, height: 2, marginRight: 4, verticalAlign: 'middle' }
const ROW: CSSProperties = { margin: 0, paddingLeft: 12, textIndent: -12 }

export interface SyncStripWords {
  sound: string
  piece: string
  picture: string
  seen: string
}

/** What the strip says under its lines: a line of words for each line drawn, and what they come to. */
export function syncStripWords(report: SyncReport, where: SyncPicture): SyncStripWords {
  const picture = report.pictures.find((line) => line.where === where)
  return {
    sound: report.hearing ? `Sound (the speakers take ${report.speakersMs} ms)` : 'Sound: start audio and play the piece',
    piece: `Strokes: ${syncWords(report.piece, report.hearing)}`,
    picture: picture
      ? `Picture: ${syncWords(picture.afterPiece, report.hearing, 'the strokes')}, painted ${picture.paintedPerSecond} times a second, ${picture.longestMs} ms apart at most`
      : 'Picture: not painted now',
    seen: `Seen: ${picture ? syncWords(picture.seen, report.hearing) : 'not measured'}`,
  }
}

export default function VisualSyncStrip({ sync, where, frame, picture, over = false, info = SYNC_STRIP_INFO, testId = 'visual-sync-strip' }: VisualSyncStripProps) {
  const canvasRef = useRef<HTMLCanvasElement>(null)
  const own = useFrameScheduler()
  const scheduler = frame ?? own
  const pictureRef = useRef(picture)
  pictureRef.current = picture
  const [words, setWords] = useState(() => syncStripWords(sync.report(), where))

  useEffect(() => {
    const read = () => setWords(syncStripWords(sync.report(), where))
    read()
    const timer = window.setInterval(read, WORDS_EVERY_MS)
    return () => window.clearInterval(timer)
  }, [sync, where])

  // A picture this page does not paint is read here, on the frames of its window.
  const reads = picture !== undefined
  useEffect(() => {
    if (!reads) return
    return subscribeFrames(scheduler, frameIntervalMs(60), () => {
      const canvas = pictureRef.current?.()
      if (canvas) sync.painted(where, canvas)
    })
  }, [reads, scheduler, sync, where])

  useEffect(() => {
    const canvas = canvasRef.current
    const context = canvas?.getContext('2d')
    if (!canvas || !context) return
    return subscribeFrames(scheduler, frameIntervalMs(DRAWN_FPS), () => {
      const view = canvas.ownerDocument.defaultView ?? window
      const scale = Math.min(view.devicePixelRatio || 1, 2)
      const width = Math.round(canvas.clientWidth * scale)
      const height = Math.round(canvas.clientHeight * scale)
      if (width === 0 || height === 0) return
      if (canvas.width !== width || canvas.height !== height) {
        canvas.width = width
        canvas.height = height
      }
      context.clearRect(0, 0, width, height)
      const now = sync.now()
      // A point for each two pixels is as fine as the lines are seen.
      const count = Math.max(2, Math.round(width / (2 * scale)))
      const rows = [
        [SYNC_SOUND, SOUND_COLOUR],
        [SYNC_PIECE, PIECE_COLOUR],
        [where, PICTURE_COLOUR],
      ] as const
      const rowHeight = height / rows.length
      rows.forEach(([trace, colour], row) => {
        const line = sync.scope.line(trace, now - SHOWN_SEC, now, count)
        // The picture's light is drawn between the least and the most it reached: how lit it is matters less than when it moves.
        let least = 0
        let most = 1
        if (trace === where) {
          least = Infinity
          most = -Infinity
          for (const level of line) {
            if (level < least) least = level
            if (level > most) most = level
          }
          if (most - least < 0.01) most = least + 0.01
        }
        const foot = (row + 1) * rowHeight - scale
        const reach = rowHeight - 3 * scale
        context.beginPath()
        for (let index = 0; index < count; index++) {
          const x = (index / (count - 1)) * width
          const y = foot - ((line[index] - least) / (most - least)) * reach
          if (index === 0) context.moveTo(x, y)
          else context.lineTo(x, y)
        }
        context.strokeStyle = colour
        context.lineWidth = scale
        context.stroke()
      })
    })
  }, [scheduler, sync, where])

  return (
    <div role="group" aria-label="Sound and picture, drawn against each other" style={over ? { ...BOX, ...OVER } : BOX} data-testid={testId} onClick={(event) => event.stopPropagation()} {...info}>
      <canvas ref={canvasRef} aria-hidden="true" style={LINES} />
      <p style={ROW} data-testid={`${testId}-sound`}>
        <span style={{ ...KEY, background: SOUND_COLOUR }} />
        {words.sound}
      </p>
      <p style={ROW} data-testid={`${testId}-piece`}>
        <span style={{ ...KEY, background: PIECE_COLOUR }} />
        {words.piece}
      </p>
      <p style={ROW} data-testid={`${testId}-picture`}>
        <span style={{ ...KEY, background: PICTURE_COLOUR }} />
        {words.picture}
      </p>
      <p style={{ ...ROW, color: SEEN_COLOUR }} data-testid={`${testId}-seen`}>
        <span style={{ ...KEY, background: 'transparent' }} />
        {words.seen}
      </p>
    </div>
  )
}
