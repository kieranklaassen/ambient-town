// Which of the session panels is open. Kept apart from the panels themselves
// (`session-controls.tsx`, and the ones of a shared piece beside it), so that
// each of them names this file and none of them names another back.

/** Which of the session panels is open; the page holds it so a shortcut can open one. */
export type SessionPanel = 'file' | 'new' | 'open' | 'save' | 'sign-in' | 'account' | 'newer' | 'silent'
