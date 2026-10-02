// The timeline's markers: places the playhead can be sent to, as Ableton
// Live's locators are. They are counted from the left, so "marker 3" is the
// third from the start wherever it was set from.

import { LOOP_LENGTH_SEC } from '@/audio/live-engine'
import {
  MARKER_MAX,
  MARKER_NAME_MAX,
  addMarker,
  describeMarker,
  markerByNumber,
  markerNumber,
  markerPlaceFor,
  moveMarker,
  nextMarker,
  previousMarker,
  removeMarker,
  renameMarker,
  type Marker,
} from '@/pages/live/markers'

import { boolean, choice, fail, integer, number, object, round, string, type AgentTool } from '../tool'
import type { AgentHost } from '../host'
import { needEngine } from './shared'

/** The markers as a tool answers with them: numbered from the left. */
export function describeMarkers(host: AgentHost) {
  const { markers } = host.arrangement.snapshot
  const selected = host.state().selectedMarkerId
  return markers.map((marker, index) => ({
    marker: index + 1,
    positionSec: round(marker.sec, 3),
    ...(marker.name !== '' ? { name: marker.name } : {}),
    ...(marker.id === selected ? { selected: true } : {}),
  }))
}

function need(host: AgentHost, number: number): Marker {
  const marker = markerByNumber(host.arrangement.snapshot.markers, number)
  if (!marker) {
    const count = host.arrangement.snapshot.markers.length
    fail(
      count === 0
        ? 'There are no markers yet: set_marker sets one.'
        : `There is no marker ${number}: the timeline has ${count === 1 ? 'one marker' : `markers 1 to ${count}`}.`,
    )
  }
  return marker
}

const MARKER = integer('The marker, counted from the left from 1.', { minimum: 1, maximum: MARKER_MAX })
const POSITION = number('Seconds from the start of the timeline.', { minimum: 0, maximum: LOOP_LENGTH_SEC })

export const markerTools: AgentTool[] = [
  {
    name: 'set_marker',
    title: 'Set a marker',
    description: `Markers are places on the timeline to send the playhead to, as locators are in Ableton Live: they stand in a lane under the ruler, are saved with the piece and are an undo step. They are counted from the left, so marker 3 is the third from the start, and a marker moved past another takes the number of where it lands. With no marker given, this sets one at positionSec, or where the playhead is (what the Set cell and Shift+M do; while it plays, on the nearest half second); a place that has a marker already keeps that one. With marker, it moves that marker to positionSec and, with name, names it (an empty name goes back to its number). Up to ${MARKER_MAX} markers, names up to ${MARKER_NAME_MAX} characters. The answer lists every marker.`,
    area: 'transport',
    input: object({
      marker: MARKER,
      positionSec: POSITION,
      name: string('What the marker is called in the lane; left out, it shows its number.', {
        maxLength: MARKER_NAME_MAX,
      }),
    }),
    run: async (args: { marker?: number; positionSec?: number; name?: string }, host) => {
      const { markers } = host.arrangement.snapshot
      let changed: Marker | null
      if (args.marker !== undefined) {
        const marker = need(host, args.marker)
        if (args.positionSec === undefined && args.name === undefined) {
          fail('Give positionSec to move the marker, name to name it, or both.')
        }
        let next = markers
        if (args.positionSec !== undefined) next = moveMarker(next, marker.id, args.positionSec)
        if (args.name !== undefined) next = renameMarker(next, marker.id, args.name)
        host.arrangement.setMarkers(next, args.positionSec !== undefined ? 'Move marker' : 'Name marker')
        changed = marker
      } else {
        const state = host.state()
        const at = args.positionSec ?? markerPlaceFor(state.playheadSec, state.transport === 'playing')
        const edit = addMarker(markers, at, args.name === undefined ? {} : { name: args.name })
        if (!edit.marker) fail(`The timeline has its ${MARKER_MAX} markers: remove one first.`)
        host.arrangement.setMarkers(edit.markers, 'Set marker')
        changed = edit.marker
      }
      host.selectMarker(changed.id)
      await host.settle()
      return {
        marker: markerNumber(host.arrangement.snapshot.markers, changed.id),
        markers: describeMarkers(host),
      }
    },
  },
  {
    name: 'remove_marker',
    title: 'Remove a marker',
    description:
      'Takes a marker off the timeline (Delete with it selected, or the Set cell, which reads Del while the playhead stands on one). The markers after it each count one lower, so a key or pad mapped to "marker 3" then means the marker that was fourth. With all: true, every marker goes. One undo step.',
    area: 'transport',
    input: object({ marker: MARKER, all: boolean('Remove every marker.') }),
    run: async (args: { marker?: number; all?: boolean }, host) => {
      if (args.all && args.marker !== undefined) fail('Give marker or all, not both.')
      if (args.all) {
        host.arrangement.setMarkers([], 'Remove markers')
      } else {
        if (args.marker === undefined) fail('Say which marker to remove (marker), or all: true.')
        const marker = need(host, args.marker)
        host.arrangement.setMarkers(
          removeMarker(host.arrangement.snapshot.markers, marker.id),
          'Remove marker',
        )
      }
      host.selectMarker(null)
      await host.settle()
      return { markers: describeMarkers(host) }
    },
  },
  {
    name: 'go_to_marker',
    title: 'Go to a marker',
    description:
      'Puts the playhead on a marker: by its number (what a click on it does, and what a key or pad mapped to it does), or the next one after the playhead or the one before it (the two cells beside the transport; the , and . keys). Playing, the timeline carries on from there at once. Before the first marker, "previous" goes to the start; after the last, "next" stays where it is. With play: true it also starts playing from there, as a double click on a marker does.',
    area: 'transport',
    input: object({
      marker: MARKER,
      step: choice('Instead of a number: the marker after the playhead, or the one before it.', [
        'next',
        'previous',
      ]),
      play: boolean('Start playing from the marker.'),
    }),
    needsAudio: true,
    run: async (args: { marker?: number; step?: 'next' | 'previous'; play?: boolean }, host) => {
      needEngine(host)
      if ((args.marker === undefined) === (args.step === undefined)) {
        fail('Give marker (its number) or step ("next" or "previous"), one of the two.')
      }
      const { markers } = host.arrangement.snapshot
      const state = host.state()
      let target: Marker | null
      let positionSec: number | null
      if (args.marker !== undefined) {
        target = need(host, args.marker)
        positionSec = target.sec
      } else if (args.step === 'next') {
        target = nextMarker(markers, state.playheadSec)
        positionSec = target?.sec ?? null
      } else {
        target = previousMarker(markers, state.playheadSec, state.transport === 'playing')
        positionSec = target?.sec ?? 0
      }
      if (positionSec !== null) host.seek(positionSec)
      if (args.play && host.state().transport !== 'playing') host.setTransport('playing')
      await host.settle()
      const after = host.state()
      return {
        went: target
          ? describeMarker(target, markerNumber(markers, target.id))
          : positionSec === null
            ? 'nowhere: there is no marker after the playhead'
            : 'the start: there is no marker before the playhead',
        transport: after.transport,
        positionSec: round(after.playheadSec, 2),
        markers: describeMarkers(host),
      }
    },
  },
]
