// What an undo or a redo did, in a line: for where the step shows nowhere
// else, as on a Push's display, or after fingers tapped the field.

// A step the page named reads as words ("Paint stroke"). The mixer names its own steps by the
// track they are on ("mute brush-3000000001"), which is nothing to show a person.
const SPOKEN_STEP = /^[A-Z][^\d_]*$/

/**
 * The line for an undo, or a redo. `label` is what the step was named, read
 * before it was taken; `done` is false when there was no step to take.
 */
export function historyLine(action: 'undo' | 'redo', label: string | null, done: boolean): string {
  const redo = action === 'redo'
  if (!done) return redo ? 'Nothing to redo' : 'Nothing to undo'
  if (label && SPOKEN_STEP.test(label)) return `${redo ? 'Redo' : 'Undo'}: ${label}`
  return redo ? 'Redone' : 'Undone'
}
