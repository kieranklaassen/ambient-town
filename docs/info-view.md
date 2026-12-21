# The info view

The box in the bottom left corner says what the control under the pointer is and does. **?** shows and hides it, as does **Info** in the status bar (in the top bar's menu on a small screen) and the × in the box; the choice is kept in the browser (`ambient-live.info-view`). An agent turns it on and off with `set_layout { infoView }`.

It takes the corner under the browser, as wide as the browser up to 18 cells, and wider while the bottom bar keeps 36 cells beside it. Under a browser of its own width it is eight rows tall, at the foot of the corner, and the browser comes down beside the bottom bar to meet it, so a tall bar costs the lists nothing more than those eight rows; the bar's own top edge is then the one that is dragged. Beside a wider browser, or with the browser put away, it is as tall as the bottom bar. The bottom bar starts to its right.

Its height does not follow its text, so nothing over it moves while the pointer crosses the page, and it covers nothing. A text longer than the box shows as many whole lines as there is room for, has a small arrow at the foot that says there is more, and scrolls: with the pointer over its words the box keeps them, where anywhere else it says what the pointer is on. It stays where it was scrolled to while the words of that control change, and goes back to its top with another control's. The first sentence says what the thing is and stands by itself, in the full ink; the rest is under it, muted and a size smaller. While the box is on screen the status bar leaves out the line on what the tool in hand does, which the box says in full, and keeps the one on the part of a stroke under the pointer.

## How a control gets its text

The view is the kit's (`InfoView` from `@kieranklaassen/live-mix/react`), mounted by `app/frontend/pages/live/info-pane.tsx`. It reads two data attributes off the element under the pointer, or the nearest element above it that has them:

```tsx
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'
import { keyLine } from './info-keys'

<button
  {...infoProps(
    'Loop',
    infoText(
      'Starts the field over each time playing reaches its end. Off, the field plays once and stops there.',
      keyLine('loop.toggle'),
    ),
  )}
>
```

- The **title** is what is printed on the control, or what a musician would call it.
- The **text** is one to three sentences on what it does to the music or the page, in the first paragraph. Where a press does something different by state (on or off, playing or stopped, disabled), the text follows the state.
- A **key** goes in a last paragraph of its own: `keyLine(action)` takes it from the keymap, so it follows the map when a key moves; `keysLine('Enter')` is for a key the keymap has no action for. The box shows it as a key beside the title and leaves the paragraph out, when it is no longer than a head has room for; a longer one stays a line of the text.
- The kit's controls take the text as a prop: `<Knob info="…">`, `<Fader info="…">`, `<Meter info="…">`, `<DeviceFrame info="…">`. A knob or a fader adds how it is worked (drag, scroll, Shift, double-click) by itself; a knob of two places, a switch, says a press or Enter switches it and Delete puts it back.
- A device's own knobs are described in live-mix: `description` on each parameter of its `device.json`.

An entry on a pane is what its empty space says; each control inside still needs its own.

Something drawn on the field that takes no pointer of its own cannot carry an entry the view would find. What lies under it speaks for it instead: while the pointer is over a ghost stroke, the field and any stroke under the ghost carry the ghost's entry (`proposalInfo` in `timeline.tsx`), and take their own back when it moves off. The same holds for a section that was played and is not kept yet (`keepGhostInfo` in `keep-ghost.tsx`): only the Select tool can press it, so with any other tool the field says what it is, and its corner, which always takes a press, has its own entry.

## The rule, and the test that holds it

Every control has an entry of its own. `undescribedControls(root)` in `app/frontend/test/info-coverage.ts` lists the controls under `root` that have none (a tooltip does not count, nor does the text of a pane with other controls in it), and the component tests end with

```tsx
expect(undescribedControls(container)).toEqual([])
```

in each state that shows different controls. A button added without its sentence fails there.

A text has to fit the box at the bottom bar's default height: about 300 characters in all, the key line and a knob's gesture line included.
