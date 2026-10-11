// Whether the chain's effects stand upright, as pedals on a board: they do
// where the bottom bar has the rows for a plate 300 px high, and lie flat in a
// bar that was dragged lower or is on a small screen. The device strip says
// which; every chain in it reads it here.

import { createContext, useContext } from 'react'

import { WORKSTATION_CELL } from './workstation-layout'

/** An upright plate's height in px: the kit's (`UPRIGHT_PLATE_HEIGHT`). */
export const UPRIGHT_PLATE_PX = 300
/** The rows of the module an upright plate takes. */
export const UPRIGHT_PLATE_ROWS = UPRIGHT_PLATE_PX / WORKSTATION_CELL

/** Whether a chain view with so many rows stands its effects upright. */
export function standsUpright(rows: number): boolean {
  return rows >= UPRIGHT_PLATE_ROWS
}

/** The most an upright plate grows in a bar dragged taller: half as large again. */
export const MOST_PLATE_ZOOM = 1.5

/**
 * How much larger than the kit draws it an upright plate stands in a chain view with so many rows: as tall as
 * the rows, so the bar a chain shares with the mix is filled from its top to its foot. A plate that lies flat
 * is as the kit draws it.
 */
export function plateZoom(rows: number): number {
  return standsUpright(rows) ? Math.min(MOST_PLATE_ZOOM, rows / UPRIGHT_PLATE_ROWS) : 1
}

export const UprightPlates = createContext(false)

export function useUprightPlates(): boolean {
  return useContext(UprightPlates)
}
