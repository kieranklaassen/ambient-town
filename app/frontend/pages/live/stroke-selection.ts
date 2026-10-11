// Which strokes are selected. One at a time, as ever, is one stroke: the one
// the toolbar, the handles and the Strokes channel are about. With Shift held
// a press adds a stroke to the selection or takes it out again, as Shift and
// a click do in Ableton Live, and then the stroke picked last is that one
// and the others are selected with it: what works on a selection (Merge,
// Delete, Mute, Reverse, Quantize) works on all of them.
//
// Pure, so the rules can be read and tested without the page. An id whose
// stroke has left the field names nothing: `selectedStrokes` passes it over,
// and the page never has to chase a stroke that an undo, an erase or an aged
// pass took away.

/** The stroke picked last, and the others selected with it in the order they were picked. */
export interface StrokeSelection {
  /** The stroke the toolbar and the handles are about; null with nothing selected. */
  id: string | null
  /** The other strokes of the selection, oldest first. Never holds `id`. */
  also: readonly string[]
}

export const NO_SELECTION: StrokeSelection = { id: null, also: [] }

/** One stroke selected by itself, or with null nothing. */
export function selectOnly(id: string | null): StrokeSelection {
  return id === null ? NO_SELECTION : { id, also: [] }
}

/** These strokes selected, the last of them picked last. Each is there once. */
export function selectAll(ids: readonly string[]): StrokeSelection {
  const each = [...new Set(ids)]
  const id = each.pop()
  return id === undefined ? NO_SELECTION : { id, also: each }
}

/** Every id of the selection, in the order picked: the one picked last comes last. */
export function selectedIds(selection: StrokeSelection): string[] {
  return selection.id === null ? [...selection.also] : [...selection.also, selection.id]
}

export function isSelected(selection: StrokeSelection, id: string): boolean {
  return selection.id === id || selection.also.includes(id)
}

/**
 * Shift and a press on a stroke: one that is not selected joins the
 * selection and is the one picked last; one that is selected leaves it, and
 * the one picked before it is then the last.
 */
export function toggleSelected(selection: StrokeSelection, id: string): StrokeSelection {
  if (!isSelected(selection, id)) return selectAll([...selectedIds(selection), id])
  return selectAll(selectedIds(selection).filter((each) => each !== id))
}

/**
 * A stroke becomes the one picked last and the selection keeps the others:
 * a right-click on one of several selected (its menu is about that stroke
 * and, where a row can be, about them all), or an agent that adds a stroke.
 * One that was not selected joins the selection.
 */
export function pickLast(selection: StrokeSelection, id: string): StrokeSelection {
  if (selection.id === id) return selection
  return selectAll([...selectedIds(selection).filter((each) => each !== id), id])
}

/**
 * The stroke the toolbar and the handles are about, given the strokes of the
 * selection that are on the field (`selectedStrokes`): the last of them. So
 * when the stroke picked last leaves the field (an undo, an erase, an aged
 * pass) and others of the selection are still there, the one picked before
 * it is the one, and what is about one stroke and what is about them all go
 * by the same strokes. With none of them on the field it is the id picked
 * last, which names a stroke that is not there yet or no longer.
 */
export function leadId(selection: StrokeSelection, onField: readonly { id: string }[]): string | null {
  return onField.length > 0 ? onField[onField.length - 1].id : selection.id
}

/**
 * The strokes of the selection that are on the field, in the order they were
 * picked. `strokes` is the field's.
 */
export function selectedStrokes<Stroke extends { id: string }>(
  selection: StrokeSelection,
  strokes: readonly Stroke[],
): Stroke[] {
  const byId = new Map(strokes.map((stroke) => [stroke.id, stroke]))
  return selectedIds(selection).flatMap((id) => byId.get(id) ?? [])
}
