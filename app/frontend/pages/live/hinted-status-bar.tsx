import { toolHint, type PaintTool, type StrokeHover } from './paint-tools'
import { proposalHint, type Proposal } from './proposals'
import StatusBar, { type StatusBarProps } from './status-bar'
import { useValue, type ReadableValue } from './value-store'

interface HintedStatusBarProps extends Omit<StatusBarProps, 'hint' | 'hintIsHover' | 'hintIsTool'> {
  /** What was just done, while it stands in the line in place of the hint. */
  says: string | null
  tool: PaintTool
  /** The part of a stroke under the pointer. */
  strokeHover: ReadableValue<StrokeHover | null>
  /** The ghost under the pointer. */
  proposalHover: ReadableValue<Proposal | null>
  hasBrush: boolean
  pencil: boolean
}

/**
 * The status bar with its line: what the tool in hand does, or what a press
 * would do to what is under the pointer. The bar alone hears of the pointer.
 */
export default function HintedStatusBar({ says, tool, strokeHover, proposalHover, hasBrush, pencil, ...bar }: HintedStatusBarProps) {
  const stroke = useValue(strokeHover)
  const proposal = useValue(proposalHover)
  const hint = says ?? (proposal ? proposalHint(proposal, tool) : toolHint(tool, stroke, { hasBrush, pencil }))
  const hover = stroke !== null || proposal !== null
  return <StatusBar {...bar} hint={hint} hintIsHover={says === null && hover} hintIsTool={says === null && !hover} />
}
