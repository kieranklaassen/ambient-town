import type { ReactNode } from 'react'

import type { PaintTool } from './paint-tools'

/** What each tool is known by without reading: an arrow, a brush, a rubber, a line through its points, and a rise drawn over the ground. */
const DRAWN: Readonly<Record<PaintTool, ReactNode>> = {
  select: <path d="M3.5 1.8V11.4L6 9.1L7.7 12.7L9.3 12L7.6 8.5H11Z" />,
  paint: (
    <>
      <path d="M1.8 12.2C2 9.7 3.1 8.7 4.6 8.9C6 9.1 6.2 10.7 5.2 11.6C4.3 12.3 3 12.4 1.8 12.2Z" />
      <path d="M5.4 8.4L10.9 2.3C11.6 1.6 12.6 2.5 12 3.3L6.7 9.6" />
    </>
  ),
  erase: (
    <>
      <path d="M2.2 8.6L8 2.4L12 6.1L7 11.6H4.6L2.2 9.6Z" />
      <path d="M5 5.6L9 9.4M8.6 11.8H12.4" />
    </>
  ),
  automate: (
    <>
      <path d="M1 11L4.5 5.5M6.2 5.4L8.4 8.3M10 8.2L13 3" />
      <circle cx="5.2" cy="4.4" r="1.4" />
      <circle cx="9.2" cy="9.4" r="1.4" />
    </>
  ),
  sketch: <path d="M1.5 12H12.5M2 9.4C3.6 9.4 3.8 3 5.6 3C7.4 3 7 7.2 8.6 7.2C10 7.2 10.2 4.4 12 4.4" />,
}

/** A tool's glyph, before its name. */
export function ToolGlyph({ tool }: { tool: PaintTool }) {
  return (
    <svg
      viewBox="0 0 14 14"
      width="14"
      height="14"
      className="al-tool__glyph"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      {DRAWN[tool]}
    </svg>
  )
}
