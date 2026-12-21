// A way of playing, drawn (`way-pictures.ts`): its passes side by side, each
// a small roll of the notes it plays, time left to right and pitch upward.
// It is drawn in the colour of the sound that plays it, as its stroke is on
// the field: a note the way wrote or moved in the whole colour, a note as
// written in a quieter one, and a written note the pass leaves out faint. A
// picture with nothing new in it says so of itself (`data-none-new`), and its
// notes as written are in the whole colour: beside nothing they have no reason
// to be quiet. It is a picture and takes no pointer: the control it stands in
// says what it shows.

import type { PassMark, PassPicture } from './way-pictures'

/** A dot in a picture `height` px high: its radius. A list's small picture has the smallest that is still read. */
const dotOf = (height: number): number => Math.max(1.3, height / 13)
/** A note this many dots long or longer in the picture is drawn as a bar; a shorter one is a dot. */
const BAR_FROM = 2.7

/** One pass in the list, in px. */
const LISTED_WIDE = 24
const LISTED_HIGH = 16

interface WayPictureProps {
  passes: readonly PassPicture[]
  /** Which pass sounds now, from 0: it is drawn lit. Left out, none is. */
  lit?: number | null
  /** The size of one pass, in px. */
  width?: number
  height?: number
  className?: string
  testId?: string
}

function Mark({ mark, width, height }: { mark: PassMark; width: number; height: number }) {
  const dot = dotOf(height)
  // The room a pass has around its notes.
  const pad = dot + 1.2
  const x = pad + mark.x * (width - 2 * pad)
  const y = height - pad - mark.y * (height - 2 * pad)
  const long = mark.w * (width - 2 * pad)
  const className = `al-way-pass__${mark.kind}`
  if (long >= BAR_FROM * dot) return <rect className={className} x={x} y={y - dot * 0.7} width={long} height={dot * 1.4} rx={dot * 0.7} />
  // A dot keeps inside the picture where its note is struck at the very end of the pass.
  return <circle className={className} cx={Math.min(x + dot, width - pad)} cy={y} r={dot} />
}

/** The passes of a way, each a small roll of its notes; the one that sounds is lit. */
export default function WayPicture({ passes, lit = null, width = LISTED_WIDE, height = LISTED_HIGH, className = '', testId }: WayPictureProps) {
  const noneNew = !passes.some((pass) => pass.marks.some((mark) => mark.kind === 'new'))
  return (
    <span className={`al-way-picture ${className}`} aria-hidden="true" data-testid={testId} data-none-new={noneNew ? '' : undefined}>
      {passes.map((pass, index) => (
        <svg
          key={index}
          className="al-way-pass"
          width={width}
          height={height}
          viewBox={`0 0 ${width} ${height}`}
          data-lit={lit === index ? '' : undefined}
          data-pass={index + 1}
        >
          {pass.marks.map((mark, at) => (
            <Mark key={at} mark={mark} width={width} height={height} />
          ))}
        </svg>
      ))}
    </span>
  )
}
