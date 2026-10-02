# Phones and iPads

Ambient Town is a web app: on an iPhone or an iPad it runs in Safari, or from the home screen once it is added there. This page says how the shell fits those screens, what a finger gets that a pointer does not, and what was never tried on a real device.

## The shell on a small screen

The shell is laid out in 20px cells (`workstation-layout.ts`). Two things make a screen small:

| Form | When | What changes |
|---|---|---|
| narrow | under 36 cells across (a phone upright, an iPad sharing its screen) | The browser is a drawer over the field. The info view is a strip above the bottom bar. The bottom bar's side column lies across its first row. |
| short | under 28 rows down (a phone on its side) | Nothing of its own: see below. |
| either | | The top bar is one row; the rest of its cells open under it from the Menu cell. The paint toolbar keeps the tools in one row and folds the piece's settings behind Piece. The browser starts put away and the bottom bar starts folded, so the field has the screen. |

An iPad on its own, upright or on its side, is neither: it has the desktop shell.

Two switches are on every screen, with Live's keys: the browser (Mod+Alt+B) and the bottom bar's fold (Mod+Alt+L). An agent has both in `set_layout` (`browserShown`, `barOpen`).

A new cell in the top bar needs nothing for a phone: it lands in the menu. Give it `data-lead=""` only if it has to stay in the one row.

## Size

A 20px row is right for a pointer and small for a finger. On a touch screen the Settings menu has a Size row: 100%, 125% or 150% (`display-size.ts`). A phone starts at 125%, an iPad at 100%.

The page is not scaled in CSS. The viewport is told a scale and held to it, so the browser lays the page out in fewer, larger pixels: every measure in the app stays in its own pixels and nothing has to divide by a scale. That only works where the page is the whole tab on a touch screen. A desktop browser takes no notice of the viewport, and a page shown inside another page (the try-it page) has none of its own: there the row is not shown and `set_layout` refuses `displaySize`.

## Touch

- A row's cells that show under the pointer (delete, another, save) always show where there is nothing to hover with (`al-on-hover`).
- With a finger, a × that takes something away for good asks for a second press (`use-two-presses.ts`): the first press turns it red for three seconds.
- The shell keeps clear of the notch and the home bar (`env(safe-area-inset-*)`), does not zoom on a double tap or when a field takes the focus, and does not bounce when a list reaches its end.
- Pen and finger on the paint field are in [pencil.md](pencil.md).

## Sound on iOS

- The page asks for the `playback` audio session (`audio-session.ts`), so the ring switch on silent does not mute it. Safari 16.4 and later.
- A context the browser holds is woken on `pointerup`, `touchend` and `click` as well as a key, and again when the page comes back to the front.

## Not tried on a device

Everything here was checked in headless Chromium with touch emulation, at nine phone and iPad sizes. Never on Safari on iOS itself: how audio starts there, the WASM devices and the audio worklets, the playback session, and the viewport scale are as the standards and Apple's notes describe them, not as seen.

Still small for a finger: the dividers between panes (six pixels; the browser cell and the fold cell do their work on a phone), and a fader's double-click to reset.
