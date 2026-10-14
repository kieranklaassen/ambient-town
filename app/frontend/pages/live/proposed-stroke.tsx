import { useMemo } from 'react'

import { slicePeaks, type SoundAnalysis, type WaveformPeaks } from '@kieranklaassen/live-mix'
import { Stroke } from '@kieranklaassen/live-mix/react'

import type { Proposal } from './proposals'
import { strokeSize } from './timeline-clip'
import { clipPhaseSec, clipRepeats, isClipLooping, levelWaveScale, passLengthSec, passSourceStartSec, soundingPassSec } from './timeline-clips'

/** What a ghost says on itself, after the sound's name. */
const PROPOSED_TAGS = ['proposed'] as const

interface ProposedStrokeProps {
  proposal: Proposal
  peaks: WaveformPeaks | null
  analysis: SoundAnalysis | null
  /** Brush colour of the sound, 1 … 6. */
  brush: number
  pxPerSec: number
  /** The height of one row of the room, which follows the pane. */
  rowPx: number
  /** The pointer is over it: the toolbar's hint line is about this one. */
  hot: boolean
}

/**
 * A proposed stroke: the stroke it would be, in place and at size, drawn as a
 * ghost. It takes no pointer of its own; the field answers presses on it by
 * where they land, so a ghost never comes between the pointer and the tool.
 */
export default function ProposedStroke({ proposal, peaks, analysis, brush, pxPerSec, rowPx, hot }: ProposedStrokeProps) {
  const { stroke } = proposal
  const { width, height } = strokeSize(stroke, pxPerSec, rowPx)
  const pass = passLengthSec(stroke)
  const from = passSourceStartSec(stroke) ?? stroke.offsetSec
  // As a painted stroke is drawn (`timeline-clip.tsx`): all of a pass once it repeats, from as far in as it begins.
  const audible = soundingPassSec(stroke) ?? stroke.durationSec
  const phase = pass != null && isClipLooping(stroke) ? clipPhaseSec(stroke) / pass : 0

  const passPeaks = useMemo(() => {
    if (!peaks || stroke.sourceDurationSec == null) return null
    const sliced = slicePeaks(peaks, from, audible, stroke.sourceDurationSec)
    return sliced.min.length === 0 ? null : sliced
  }, [peaks, from, audible, stroke.sourceDurationSec])

  return (
    <Stroke
      aria-hidden="true"
      className="al-proposed-stroke"
      // In the style, as a painted stroke has it: the kit's own rule for a stroke outranks a class here.
      style={{ position: 'absolute', left: stroke.startSec * pxPerSec, top: stroke.row * rowPx }}
      width={width}
      height={height}
      brush={brush}
      name={width >= 72 ? stroke.name : undefined}
      kind={analysis?.kind}
      peaks={passPeaks}
      repeats={clipRepeats(stroke)}
      phase={phase}
      fadeIn={stroke.durationSec > 0 ? stroke.fadeInSec / stroke.durationSec : 0}
      fadeOut={stroke.durationSec > 0 ? stroke.fadeOutSec / stroke.durationSec : 0}
      reversed={stroke.reversed}
      gain={levelWaveScale(stroke.gainDb)}
      tags={PROPOSED_TAGS}
      data-testid="proposed-stroke"
      data-proposal={proposal.id}
      data-hot={hot}
    />
  )
}
