import { findInfo, isInfoControl } from '@kieranklaassen/live-mix/react'

import { PRO_CONTROLS } from '@/pro/inner'

/** An element of Pro UI is a control as a whole: its parts are inside it, where nothing outside can be written on them. */
const CONTROLS = `button, a[href], input, select, textarea, summary, [role], ${PRO_CONTROLS}`

/** How a control is named in a failure: its test id, else its label, else its text. */
function nameOf(element: Element): string {
  const id = element.getAttribute('data-testid')
  if (id) return `[data-testid="${id}"]`
  const label = element.getAttribute('aria-label')
  if (label) return `${element.tagName.toLowerCase()}[aria-label="${label}"]`
  return `${element.tagName.toLowerCase()} "${(element.textContent ?? '').trim().slice(0, 40)}"`
}

function controlsIn(root: Element): Element[] {
  return [...root.querySelectorAll(CONTROLS)].filter(
    (element) => (isInfoControl(element) || element.matches(PRO_CONTROLS)) && !element.closest('[hidden], [aria-hidden="true"]'),
  )
}

/**
 * The controls under `root` the info view has nothing written for. A control
 * is described when it carries its own entry (`infoProps`), or sits alone in
 * an element that does (a knob in its cell, a field in its label). A tooltip
 * does not count, nor does the text of a pane with other controls in it:
 * pointing at the control has to say what that control does.
 *
 * Every component test that draws controls ends with
 * `expect(undescribedControls(container)).toEqual([])`, so a button added
 * without its sentence fails there.
 */
export function undescribedControls(root: Element): string[] {
  const missing: string[] = []
  for (const control of controlsIn(root)) {
    const found = findInfo(control, root)
    const own =
      found !== null &&
      found.source.hasAttribute('data-lm-info') &&
      (found.source === control || controlsIn(found.source).length === 1)
    if (!own || !found.entry.title.trim() || !found.entry.text.trim()) missing.push(nameOf(control))
  }
  return missing
}
