# Phones and iPads

Ambient Town is a web app: on an iPhone or an iPad it runs in Safari, or from the home screen once it is added there. This page says how the shell fits those screens, what a finger gets that a pointer does not, and what was never tried on a real device.

## The shell on a small screen

The shell is laid out in 20px cells (`workstation-layout.ts`). Two things make a screen small:

| Form | When | What changes |
|---|---|---|
| narrow | under 36 cells across (a phone upright, an iPad sharing its screen) | The browser is a drawer over the field. The info view is a strip above the bottom bar. The bottom bar has its row of tabs, as on every screen, and the view under it has the rows it was given: a chain has its fifteen, where its effects stand upright, on a phone too, as long as the screen leaves the field's pane fifteen rows over the bar: up to six for its tools, one for the ruler, one for the markers and seven to paint on. |
| short | under 28 rows down (a phone on its side) | The open bar gives way so that the field's pane keeps nine rows, down to a view of three, where a strip is its name, pan, mute and solo over a fader that lies flat, its figure and the way to its chain. The pan is a dial alone, and says its figure while it is turned. It has no meter: that stands beside an upright fader, in a view of nine rows and up, which a phone has upright. For the rest see below. |
| either | | The top bar is one row: playing, recording, undo and redo, in cells 30px wide so that all of them fit a phone drawn larger. The rest of its cells open under it from the Menu cell. The paint toolbar keeps the tools in one row and folds the piece's settings behind Piece. The browser starts put away and the bottom bar starts folded, so the field has the screen. |

An iPad on its own, upright or on its side, is neither: it has the desktop shell.

That shell is what Leave brings back. A touch screen opens in **focus mode** (`docs/focus.md`): the field alone, with a bar of five sounds to draw with on the foot, in one row on an iPad on its side and two on an upright iPad and on a phone. Leave, the last cell of that bar, shows the shell described here, and the app opens with it from then on.

Two switches are on every screen: the browser (Mod+Alt+B) and the bottom bar's fold (Mod+Alt+L). An agent has both in `set_layout` (`browserShown`, `barOpen`).

The status bar has no row on a small screen. Its cells are in the menu: the load, the computer keyboard's switch, the mapping modes, Info, the settings, the way to the Mac app where the site has it to download (`docs/desktop-download.md`), and **Perform** (`docs/perform.md`), which puts the perform deck in the bottom bar and opens it. A piece read in bars and beats has the status bar's Tap, tempo, signature, Grid and Click there as well, after Link and the zoom and before Key (`docs/bpm-mode.md`). Uploading and publishing have no cell of their own: they are the **Publish** page of **Export**, which is in the menu too (`docs/soundcloud.md`, `docs/publishing.md`).

A new cell in the top bar needs nothing for a phone: it lands in the menu. Give it `data-lead=""` only if it has to stay in the one row.

## Size

A 20px row is right for a pointer and small for a finger. On a touch screen the settings have a Size row, under Look: 100%, 125% or 150% (`display-size.ts`). A phone starts at 125%, an iPad at 100%.

The page is not scaled in CSS. The viewport is told a scale and held to it, so the browser lays the page out in fewer, larger pixels: every measure in the app stays in its own pixels and nothing has to divide by a scale. That only works where the page is the whole tab on a touch screen. A desktop browser takes no notice of the viewport, and there the row is not shown and `set_layout` refuses `displaySize`.

### Inside another page

A page shown inside another page (the try-it page) has no viewport of its own. The static build draws itself larger there another way (`standalone/display-host.ts`): the page becomes a host that shows the app in a frame of its own, laid out `100 / size` as wide and as high as the screen, and scales that frame up to fill it. The browser maps every touch into the frame, so inside it the app is again laid out in fewer, larger pixels and knows nothing of the scale.

- It is for the person to ask for. Inside another page a phone starts at 100%, and the first larger size starts the app again inside the frame: what is painted is kept, the sound starts again with the next press. The Size cells say so in the info view. After that every size is only a change of the frame's scale, and the choice is kept, so the next visit opens straight in the frame.
- The page in the frame tells its host it is up. A frame that has not said so after eight seconds (a host page that will not have one) is taken away: the app goes on at 100%, and shows no Size row for that visit.
- The frame borrows the host page's save capability, so an export from inside it is saved as before.
- An agent is refused the size that would start the page again (it would end its conversation) and told to ask the person.
- The Rails app has no such host: inside another page it shows no Size row.

## Touch

- A row's cells that show under the pointer (delete, another, save) always show where there is nothing to hover with (`al-on-hover`).
- With a finger, a × that takes something away for good asks for a second press (`use-two-presses.ts`): the first press turns it red for three seconds.
- The on-screen keys are a piano under a finger (`pointer-coarse` in `keyboard.tsx`): nine white keys 32px wide, each black key over the line between two. Every finger that is down is a note of its own, and a held finger keeps its key however it drifts: the chain does not scroll under a key. It scrolls from a frame's title row.
- An effect's plate always shows its preset cell. Its move and remove cells always show on a touch screen and keep their room there, so the preset cell is often its chevron alone, which opens the list; under a pointer they show while the plate is pointed at, over the end of the name. Under a finger each is a row high and at least a cell wide.
- The Add effect list has no room on a phone for its list and its detail side by side: the detail goes under the list as the picked effect's name and the cell that adds it. A press on a row picks it, a press on that cell adds it. The list of chains that Add chain opens does the same with the picked chain's name and its cell. The kinds are a row that goes sideways over the list. The list of instruments keeps its presets beside it, since a preset is picked there and nowhere else: a row of either column is its name alone there, but for a preset that a search found in another instrument, which has the instrument's name on a line of small type under its own. The stars are at the head of the presets and on the preset in hand. The tick that sorts the list stands under the chips where it does not fit beside them, so it is seen without scrolling, and is as tall as they are under a finger, 30px.
- The perform deck's cells are at least 40px tall and wide under a finger, and in a bar under 36 cells wide its blocks stand one under another and scroll up and down (`docs/perform.md`). The perform bar of focus mode gives its five cues a row of their own on a phone.
- A mixer strip's upright fader takes a press over its scale as well as on its line, 50px across in all, and its pan takes one 2 or 3px round its dial: in a low strip, where the dial is 28px, 33px across. What reaches over mute and solo is theirs.
- The Mic strip's switch in the Mix takes a press 8px over it, 12px under it and 4px at each side, 40px high in all; the strip is laid out as under a pointer.
- In the Mix on a phone upright a strip is 100px wide and the Master 104px, so two strips stand whole beside the Master at 390 across and the arrow into the chain of the second is under a finger with nothing scrolled. In every strip the fader and the meter share one scale. Reset for every strip's peak is a sign in the 40px row of the bottom bar's tabs there, before the arrow that folds the bar, and after Clear while a strip is soloed. It is 31px wide and 24px high at 390, 375 and 360 across, and takes a press on no more than that. At 360 with a strip soloed the tabs scroll sideways before it, and the sign keeps its place.
- The shell keeps clear of the notch and the home bar (`env(safe-area-inset-*)`), does not zoom on a double tap or when a field takes the focus, and does not bounce when a list reaches its end.
- Pen and finger on the paint field are in [pencil.md](pencil.md). Two fingers tapped together on the field undo and three redo, as in a drawing app; a line says what was taken back.
- The offer a station gets when another one of the account plays (Control mode, or Play here) stands with the notes: on the hand's top edge in focus mode, and on the field's foot everywhere else (`station-offer.tsx`). Its two cells are 40px tall and at least 64px wide under a finger, as the Draw and Perform tab beside them is: the answer is remembered for the browser, so a wrong press stays. On a phone held upright, 390px across, the two cells take at least 128px between them, and the sentence before them, which names the main station first, is cut off where its room ends; the whole sentence is its title. Under a mouse the offer is 24px tall.
- In focus mode the station list opens from a mark on the field's top right corner, 20px each way under a pointer and 40px each way under a finger (`StationMark` in `station-cell.tsx`). The hand's bar gains no cell for it. The mark lies over that corner of the field, so a stroke that ends under it is taken hold of further left. The list hangs under the mark, 260px wide, with its right edge on the mark's; the two sides of its switch are 40px tall under a finger.

## Sound on iOS

- The page asks for the `playback` audio session (`audio-session.ts`), so the ring switch on silent does not mute it. Safari 16.4 and later.
- A playback session has no microphone: Safari refuses one under it, and the panel could only say "The microphone could not be opened." So every microphone is asked for through `openMicrophone` and let go of through `closeMicrophone` (the live input, a second input, a catch on a walk, the ask that brings the device names): while one is asked for or open the session is `play-and-record`, which the ring switch does not mute either, and it is `playback` again once the last is closed. A refusal the app has no words for now carries the browser's own name for it, "The microphone could not be opened (InvalidStateError).", so that a picture of the line says what it was.
- A context the browser holds is woken on `pointerup`, `touchend` and `click` as well as a key, and again when the page comes back to the front.

## On the home screen

Added to a home screen from Safari's share sheet, the app opens without the browser's bars (`apple-mobile-web-app-capable`, and `display: standalone` in `public/manifest.webmanifest`). Its icon is `public/apple-touch-icon.png`, a full square that iOS rounds itself; `public/icon.png` is the same drawing with round corners, for the browser tab and the desktop app on Windows and Linux, and `public/icon-maskable.png` is the square at 512px for Android. All three are one drawing: the paint field at night, three sounds as lit strokes with their waveforms, and the playhead that has just crossed them. `public/icon.svg` is the small version of it for a browser tab, the same three strokes and playhead drawn flat on a step that lands on whole pixels at 32px (a tab on a dense screen), because the full drawing turns to specks at tab size. The Mac app has `desktop/icon.png`, the full drawing on Apple's grid (from `desktop/icon.svg`). The static build (`npm run standalone`) carries no icon.

## Not tried on a device

Everything here was checked in headless Chromium with touch emulation, at nine phone and iPad sizes. Never on Safari on iOS itself: how audio starts there, the WASM devices and the audio worklets, the playback session and the recording one a microphone needs, and the viewport scale are as the standards and Apple's notes describe them, not as seen. The microphone's session was tried in Chromium with a stand-in that refuses a microphone under `playback` as Safari is taken to; what an iPhone does to the speaker's level and to where the sound comes out while its microphone is open was not. The scaled frame was tried inside a page of another origin, and inside a sandboxed one, in that same Chromium: never inside the try-it page's own host, and never in Safari, where a scaled frame may draw less sharply or map a touch differently.

The offer's cells and the mark on the field's corner were not measured in a browser at all, with or without touch: the sizes above are what their classes ask for under a coarse pointer (`pointer-coarse:h-10!` and `pointer-coarse:min-w-16` on the offer, `pointer-coarse:size-10` on the mark), and the component tests check the classes, since their test page has no layout.

Still small for a finger: the dividers between panes (six pixels; the browser cell and the fold cell do their work on a phone), and a fader's double-click to reset.
