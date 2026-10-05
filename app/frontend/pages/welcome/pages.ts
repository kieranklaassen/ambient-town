import type { ComponentType } from 'react'
import Welcome from './show'

/**
 * The pages this side of early access, by the name the server gives them. They are few and
 * light, so they are bundled whole: the browser's entry and the server's renderer both
 * read this list, and neither reaches the instrument's own page.
 */
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export const pages: Record<string, ComponentType<any>> = {
  'welcome/show': Welcome,
}
