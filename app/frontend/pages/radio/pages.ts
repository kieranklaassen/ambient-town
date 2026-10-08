import type { ComponentType } from 'react'
import Show from './show'

/**
 * The radio's page, by the name the server gives it. As with the landing page's and the
 * Square's, it is bundled whole into an entry of its own (entrypoints/radio.tsx), which
 * reaches nothing of the instrument.
 */
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export const pages: Record<string, ComponentType<any>> = {
  'radio/show': Show,
}
