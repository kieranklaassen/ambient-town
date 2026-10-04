// An effect on its way from the browser to a chain of the bottom bar: what the
// drag carries, and where in the chain it would land. The chain itself draws
// the marker in the gap (the kit's, the one a carry inside the chain shows).

import type { DragEvent as ReactDragEvent } from 'react'

export const EFFECT_DRAG_MIME = 'application/x-ambient-effect'

/** An effect as a drag carries it: which one, and the settings it lands on. */
export interface EffectDragPayload {
  deviceId: string
  /** One of the effect's own presets by name. */
  preset?: string
  /** Knob values of a preset the person saved: written as they are, never by name. */
  params?: Record<string, number>
  /** What the row said, for the words of the place it lands. */
  name: string
}

export function parseEffectDrag(raw: string | null | undefined): EffectDragPayload | null {
  if (raw == null || raw === '') return null
  try {
    const parsed: unknown = JSON.parse(raw)
    if (!parsed || typeof parsed !== 'object') return null
    const record = parsed as Record<string, unknown>
    const { deviceId, preset, params, name } = record
    if (typeof deviceId !== 'string' || deviceId === '' || typeof name !== 'string') return null
    if (preset !== undefined && typeof preset !== 'string') return null
    let values: Record<string, number> | undefined
    if (params !== undefined) {
      if (!params || typeof params !== 'object' || Array.isArray(params)) return null
      values = {}
      for (const [key, value] of Object.entries(params)) {
        if (typeof value !== 'number' || !Number.isFinite(value)) return null
        values[key] = value
      }
    }
    return {
      deviceId,
      name,
      ...(preset !== undefined ? { preset } : {}),
      ...(values !== undefined ? { params: values } : {}),
    }
  } catch {
    return null
  }
}

export function setEffectDragData(dataTransfer: DataTransfer, payload: EffectDragPayload): void {
  dataTransfer.setData(EFFECT_DRAG_MIME, JSON.stringify(payload))
  // text/plain helps some browsers surface the drag; readers must not trust it alone.
  dataTransfer.setData('text/plain', payload.name)
  dataTransfer.effectAllowed = 'copy'
}

export function readEffectDragData(dataTransfer: DataTransfer): EffectDragPayload | null {
  // Only the typed MIME, never text/plain, which any page can forge on a drop.
  return parseEffectDrag(dataTransfer.getData(EFFECT_DRAG_MIME))
}

/** Whether a drag over the page carries an effect: its data cannot be read until it is let go, its type can. */
export function carriesEffect(event: DragEvent | ReactDragEvent): boolean {
  const types = event.dataTransfer?.types
  return types !== undefined && Array.from(types).includes(EFFECT_DRAG_MIME)
}
