// What the session panels have in common: which of them is open, and the
// foot they end in. Kept apart from the panels themselves
// (`session-controls.tsx`, and the ones of a shared piece beside it), so that
// each of them names this file and none of them names another back.

import type { ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'

/** Which of the session panels is open; the page holds it so a shortcut can open one. */
export type SessionPanel = 'file' | 'new' | 'open' | 'save' | 'sign-in' | 'account' | 'newer' | 'silent'

/** The two-button foot of a panel: what it does, and a way out. */
export function PanelActions({
  action,
  info,
  onAction,
  onCancel,
  disabled = false,
  submit = false,
  wide = false,
  testId,
  children,
}: {
  action: string
  /** What the action does, for the info view. */
  info: string
  onAction?: () => void
  onCancel: () => void
  disabled?: boolean
  /** The action submits the form it is in. */
  submit?: boolean
  /** Three answers: they share the row between them, and Cancel has the row beneath. */
  wide?: boolean
  testId: string
  children?: ReactNode
}) {
  const answers = (
    <>
      <button
        type={submit ? 'submit' : 'button'}
        onClick={onAction}
        disabled={disabled}
        className="al-cell al-cell--on flex-1"
        data-testid={testId}
        {...infoProps(action, info)}
      >
        {action}
      </button>
      {children}
    </>
  )
  const cancel = (
    <button
      type="button"
      onClick={onCancel}
      className={`al-cell border-r-0 ${wide ? 'flex-1' : 'w-[60px]'}`}
      {...infoProps('Cancel', infoText('Shuts the panel and changes nothing.', keyLine('overlay.dismiss')))}
    >
      Cancel
    </button>
  )
  if (wide) {
    return (
      <>
        <div className="al-bar flex h-5 border-b border-al-border">{answers}</div>
        <div className="al-bar flex h-5">{cancel}</div>
      </>
    )
  }
  return (
    <div className="al-bar flex h-5">
      {answers}
      {cancel}
    </div>
  )
}
