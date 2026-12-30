# Ambient Town for the Mac

The Mac preview uses Blood for its Pro UI and audio graph. It loads instruments
and effects compiled from KKF. There is no web page in it and no React.
[The plan](../docs/plans/2026-12-30-1130-refactor-blood-mac-app-plan.md)
says who builds which part and what is left.

## Build and run

It takes a Mac with macOS 15 or later and Blood 0.0.22 (`workspace.blood` pins it).

```sh
cd mac
blood check --all-errors    # types, on Linux too
blood test                  # use macOS for the full suite
blood build town.main --release --lto thin -o build/town
TOWN_PIECE=../standalone/public/town.ambient TOWN_SOUNDS=/path/to/sounds build/town
```

Start it in `mac`, or name the folder of `pro/fonts` in `TOWN_FONTS`.
The recipes of the factory sounds are in `library/bank.zip`, or in the file
`TOWN_BANK` names.
`TOWN_SOUNDS` is a folder with `catalog.json` and one library for each sound. They are compiled
from KKF files and are not in this repository, which is public while the KKF
instruments and effects are not.

## A local Mac preview

From `mac`, set `TOWN_SOUNDS` to a fresh [sound build](tools/README.md).
This makes an ad hoc signed test app outside the checkout. Use a new folder
each time so a partial build cannot leave old libraries in the app. Do not
distribute it: the compiled sounds are private and some are personal use only.

```sh
set -eu
app="$(mktemp -d)/Ambient Town.app"
bin="$app/Contents/MacOS"
res="$app/Contents/Resources"
mkdir -p "$bin" "$res/pro" "$res/library" "$res/visuals" "$res/sounds"
cp app/Info.plist "$app/Contents/"
cp ../standalone/public/town.ambient "$res/"
cp -R pro/fonts "$res/pro/"
cp library/bank.zip "$res/library/"
cp -R visuals/shaders "$res/visuals/"
cp "$TOWN_SOUNDS/catalog.json" "$res/sounds/"
find "$TOWN_SOUNDS" -type f \( -name '*.dylib' -o -name '*.f32' \) -exec cp {} "$res/sounds/" \;
blood pkg fetch
blood build town.main --release --lto thin -o "$bin/town"
blood build town.agent.main --release -o "$bin/town-stdio"
blood build town.plughost.main --release -o "$bin/plughost"
codesign --force --deep -s - "$app"
codesign --verify --deep --strict "$app"
open "$app"
```

The preview keeps a local copy and up to twelve recent session paths in
`~/Library/Application Support/Ambient Town/Blood`. `TOWN_KEPT` changes the
parent directory. A restored piece opens without a save target. Saving it
asks for a file instead of replacing the original. Running the loose binary
with an explicit `TOWN_PIECE` bypasses automatic recovery for fixture runs.

On a macOS 27 satellite, the ten strokes of Town played and exported at
48 kHz with 28 libraries. A later preview with 36 libraries played Town
with Tape at 70%. Shift+Space held the position and pass, Space restarted
from the placed mark, and Stop returned to the mark, then to zero. With
BlackHole as output, macOS asked for microphone access at launch. Declining
still allowed playback. These checks did not use physical speakers or a
notarized build. On Linux the UI dependency's `wgpu_linux.c` used
inline assembly that the local compiler refused. Check the `refused` count
as well as the test command's exit status.

## The parts

Each folder is a member of the workspace, with a namespace of its own.

| Folder | What it does |
|---|---|
| `score` | The piece as it is saved, and the operations that change it. The names are the file's. |
| `desk` | What every part sees (`Town`) and what a part can ask for (`Ask`). |
| `piece` | Applies an operation and takes it back. |
| `engine` | Plays the piece: strips, clips, sends, lanes, and the way out to the speakers. |
| `sound` | Loads one compiled KKF sound, and the list of them. |
| `tools` | Compiles the KKF files into that list and compares each with its original. |
| `pro` | Pro UI in Blood: the controls, measures and nine colour schemes. |
| `field` | The timeline a person paints on. |
| `panels` | The top bar, the mixer and chains along the bottom, settings and Find. |
| `library` | The browser down the left. |
| `visuals` | The pictures behind the strokes. |
| `ports` | Keys, MIDI, the microphone, Link and exports. |
| `plugins` | Other makers' plug-ins. |
| `takes` | Recording, takes, made instruments and work on a wave. |
| `play` | Keys, chords, note makers, tunings, performing and mapping. |
| `net` | HTTPS requests through the Mac's own network code, never holding the window up. |
| `cloud` | The account, stations, sharing and publishing. |
| `agent` | The agent's tools and the talk with it. |
| `app` | The window. It is the only place where an `Ask` is carried out. |

A part that is drawn has the same four names: `State`, `Msg`, `draw` and `on`.
Its `Msg` has `Begin`, which comes once when the window opens, `Answer`,
which comes once for each ask, and `Do`, an errand from another part or from an
agent's tool (`Ask.Have`). An errand is answered with `Ask.Reply`, at once or
when it is done.
`draw` only reads. `on` changes the part's own `State`, asks for the rest with
`out.ask(..)`, and does later work through `cmds`. No part changes the piece
itself or reaches into another part.

Slow work leaves the window's thread. A part that has some gives a `Bench` with
two channels, jobs and results, and a function `work(bench)` that takes jobs
until the channel closes. `main` forks one for each such part, closes it at the
end and hands the bench to the part's `on`, which looks for results with
`cmds.after`. Four workers run
beside the window like this on a Mac.

The window's outer column hears the keys, and `town.play.hears` says at once
which of them it plays. The rest go on to the shortcuts (`v.key`). A click on
anything but a text field gives the focus back to that column (`astray` in
`app/main.blood`), so no part has to.

`COVERAGE.md` in a folder lists what that part answers for and what of it works.

## Traps in Blood 0.0.22

- Two services that call outside Blood need `provide { std.Unsafe }` around the
  `provide` that names them, and not beside them in one list.
- `for x in move xs` takes the items out of a list. `Clone` needs no `@derive`.
- A parameter or local named `town` hides the namespace `town.*`. Call it `desk`.
- A type that holds itself cannot carry a JSON tag, so `batch` keeps its
  operations as JSON values.
- The audio thread takes no lock and asks for no memory. Numbers cross to it
  through a ring with one writer and `std.sync.fence` (`engine/audio.blood`).
- Only `main`, a test and a `@c_fn` may `provide` a service. Every function on the
  way says what it needs with `needs { .. }`, so a part that calls a new service
  adds it to its `on`, to `on` in `app/main.blood` and to the `provide` there.
- A package that calls outside Blood names each symbol under `ffi`, and only such
  a package may hold `std.Unsafe`. What a package may do (`caps`) is repeated in
  `app/package.blood`.
- `ui.desktop` has file dialogs, notifications and the keychain. On a Mac `ui`
  hands on no right clicks, though `on_input` has a name for them, and a `v.canvas` draws 256 strokes at most (`v.tris` draws more).
- A font file is drawn in its first weight, whatever weight is asked for. So each
  weight is a file and a slot of its own (`pro/look.blood`).
- On a Mac only a press and the keys carry modifiers. A `.Move` or an `.Up` has
  none, so a drag keeps those of its press and follows `ui.InputKind.Mods`,
  which comes to whatever has the focus.
- Without `--lto thin` the audio thread slows down as the program grows: Blood
  then calls a check for null at each read of a pointer. `blood test` has no
  such flag, so its times are slower than the app's.
- The space bar comes as `ui.KeyIn.Space`, never as a `Char` or as `Text`.
- `blood test` fails on Linux for a part that draws when libharfbuzz-dev is
  installed, as `.agents/setup` does: `ui` then uses inline assembly that Blood
  refuses. Point `BLOOD_CC` at a small Clang wrapper that leaves out
  `-I/usr/include/harfbuzz`, or run the tests on a Mac.
- After a change to a `package.blood`, run `blood pkg lock`.
- A worker may reach only services marked `shareable`, and `std.sys.Env` is not
  one. `blood check` and `blood test` let it pass, and only a build refuses it.
