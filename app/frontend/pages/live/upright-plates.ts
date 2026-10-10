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

export const UprightPlates = createContext(false)

export function useUprightPlates(): boolean {
  return useContext(UprightPlates)
}
