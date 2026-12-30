# Ambient Town for the Mac

The Mac app, written in Blood, with every sound made by KKF. There is no web
page in it and no React. [The plan](../docs/plans/2026-12-30-1130-refactor-blood-mac-app-plan.md)
says who builds which part and what is left.

## Build and run

It takes a Mac with macOS 15 or later and Blood 0.0.22 (`workspace.blood` pins it).

```sh
cd mac
blood check --all-errors    # types, on Linux too
blood test                  # every test, on Linux too
blood build town.main --release -o build/town
TOWN_PIECE=../standalone/public/town.ambient TOWN_SOUNDS=/path/to/sounds build/town
```

`TOWN_SOUNDS` is a folder with one library for each sound. They are compiled
from KKF files and are not in this repository, which is public while the KKF
instruments and effects are not.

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
| `cloud` | The account, stations, sharing and publishing. |
| `agent` | The agent's tools and the talk with it. |
| `app` | The window. It is the only place where an `Ask` is carried out. |

A part that is drawn has the same four names: `State`, `Msg`, `draw` and `on`.
`draw` only reads. `on` changes the part's own `State`, asks for the rest with
`out.ask(..)`, and does later work through `cmds`. No part changes the piece
itself or reaches into another part.

## Traps in Blood 0.0.22

- Two services that call outside Blood need `provide { std.Unsafe }` around the
  `provide` that names them, and not beside them in one list.
- `for x in move xs` takes the items out of a list. `Clone` needs no `@derive`.
- A parameter or local named `town` hides the namespace `town.*`. Call it `desk`.
- A type that holds itself cannot carry a JSON tag, so `batch` keeps its
  operations as JSON values.
- The audio thread takes no lock and asks for no memory. Numbers cross to it
  through a ring with one writer and `std.sync.fence` (`engine/audio.blood`).
- After a change to a `package.blood`, run `blood pkg lock`.
