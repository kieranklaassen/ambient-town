// A visual on its way from the browser to the timeline: onto the Visuals section, where it is drawn for a stretch,
// or onto a stroke, which it is then linked to.

import type { DragEvent as ReactDragEvent } from 'react'

import { isVisualKind, lookFrom, PRESET_ID, type VisualLook } from '@kieranklaassen/live-mix/visuals'

export const VISUAL_DRAG_MIME = 'application/x-ambient-visual'

/** A visual as a drag carries it: a new one of a kind, in a preset or a look of it where one is picked, or one the piece already has, by its id. */
export type VisualDragPayload =
  | { kind: string; variation: 0 | 1; preset?: string; look?: VisualLook; name: string }
  | { visualId: string; name: string }

export function parseVisualDrag(raw: string | null | undefined): VisualDragPayload | null {
  if (raw == null || raw === '') return null
  try {
    const parsed: unknown = JSON.parse(raw)
    if (!parsed || typeof parsed !== 'object') return null
    const { kind, variation, preset, look, visualId, name } = parsed as Record<string, unknown>
    if (typeof name !== 'string') return null
    if (typeof visualId === 'string' && visualId !== '' && visualId.length <= 80) return { visualId, name }
    if (typeof kind !== 'string' || !isVisualKind(kind)) return null
    const worn = look === undefined ? null : lookFrom(look)
    return {
      kind,
      variation: variation === 1 ? 1 : 0,
      ...(typeof preset === 'string' && PRESET_ID.test(preset) ? { preset } : {}),
      ...(worn ? { look: worn } : {}),
      name,
    }
  } catch {
    return null
  }
}

export function setVisualDragData(dataTransfer: DataTransfer, payload: VisualDragPayload): void {
  dataTransfer.setData(VISUAL_DRAG_MIME, JSON.stringify(payload))
  // text/plain helps some browsers surface the drag; readers must not trust it alone.
  dataTransfer.setData('text/plain', payload.name)
  dataTransfer.effectAllowed = 'copy'
}

export function readVisualDragData(dataTransfer: DataTransfer): VisualDragPayload | null {
  // Only the typed MIME, never text/plain, which any page can forge on a drop.
  return parseVisualDrag(dataTransfer.getData(VISUAL_DRAG_MIME))
}

/** Whether a drag over the page carries a visual: its data cannot be read until it is let go, its type can. */
export function carriesVisual(event: DragEvent | ReactDragEvent): boolean {
  const types = event.dataTransfer?.types
  return types !== undefined && Array.from(types).includes(VISUAL_DRAG_MIME)
}
