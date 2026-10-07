import type { ComponentType } from 'react'
import Index from './index'
import Show from './show'

/**
 * The pages of the public place for published pieces, by the name the server gives them.
 * As with the landing page's, they are bundled whole: the browser's entry and the server's
 * renderer both read this list, and neither reaches the instrument's own page.
 */
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export const pages: Record<string, ComponentType<any>> = {
  'public-pieces/index': Index,
  'public-pieces/show': Show,
}
