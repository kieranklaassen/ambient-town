import Timeline, { type TimelineProps } from './timeline'
import { useValue, type ReadableValue } from './value-store'

/**
 * The timeline at the zoom a store holds. A step of the wheel is a render of
 * the field alone: what stands around it is told nothing, and is not worked
 * out again sixty times a second while a hand zooms.
 */
export default function ZoomedTimeline({ zoom, ...timeline }: Omit<TimelineProps, 'zoom'> & { zoom: ReadableValue<number> }) {
  return <Timeline {...timeline} zoom={useValue(zoom)} />
}
