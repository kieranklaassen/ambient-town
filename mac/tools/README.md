# The sounds of the Mac app

One command compiles KKF files into a folder of libraries and writes the list
the app reads, `catalog.json`. A second one compares each sound with its
original in live-mix.

It needs `kkf`, Clang and Blood 0.0.22 on the path, and three checkouts: the
private `kkfonie-plugins` and `kkfonie-lang` side by side, and `kkfonie-studio`
at the commit that `package.json` pins for live-mix (`3e6fae9577`). Use
`ambient-town-sine` (`3eeb62822e`) in `kkfonie-plugins` and
`ambient-town-voices` (`c66a4129cb`) in `kkfonie-lang`.
Ember needs ordered key history for Mono and Legato. Felt uses a voice limit
and sostenuto protection. Glitch Kit lets each hit end while a key stays
down, and Zone Sampler loops part of a recording. Keep the compiler
in its checkout so it can find `src/prelude.kkf`.

```sh
cd mac
(cd ../../kkfonie-lang && mkdir -p build && blood build kk.main --release -o build/kkf)
export PATH="$PWD/../../kkfonie-lang/build:$PATH"
blood run --release town.tools.main -- build ../../kkfonie-plugins ../../kkfonie-studio /path/to/sounds
blood run --release town.tools.main -- compare ../../kkfonie-plugins ../../kkfonie-studio /path/to/sounds
```

Ids at the end limit either command to those sounds. `build` then writes a
catalog with only those. Both refuse to write inside this repository, because
it is public and the KKF sounds are not.

Use the folder as a whole. The memory a sound needs (`floats`) belongs to the
library built beside it, and with another build of the same sound it can be too
small. `sources.json` says which commits the folder came from.

In `catalog.json` the ranges, defaults and presets are live-mix's own numbers.
`Knob.real` turns one into what `kk_set` takes. For a sound with a library,
`build` fails if any knob on either side has no match.
`About.shown` lists numeric displays in `kk_shown` order, starting at zero.
The compiler reports only their count. Keep one `show` per line in the
effect file so the builder can read the names and check that count.

The menu lists the live-mix instruments and effects. The player gets Zone
Sampler separately in `catalog.zone_sampler` (`zoneSampler` in JSON). A full
build or one naming `zone-sampler` writes `zone_sampler.dylib` alongside the
catalog. The player supplies the stereo recording for slot 0 and sets times in
seconds. Full builds and builds naming `town-tick` also write `town_tick.dylib`.
The metronome uses `catalog.tick`, outside the menu, with pitch and velocity
from each note. When the private checkout includes `room-drive` and
`room-drift`, a full build adds `catalog.room_drive` and `catalog.room_drift`
outside the menu too. A partial build can request either id explicitly.
Drive delays the room send by 128 samples. Leave the direct path alone.

A sound with no compatible KKF version has a
`missing` reason instead of a library. Even a partial build checks the device
and Faust manifests for new ids. The tests also name the browser devices.
The extra KKF winds use their own ranges. `kkf-flute` and `kkf-clarinet`
are different instruments from the live-mix ones. Winds whose recordings
are for personal use have `terms: "personal"`.
An unpacked checkout with no `.git` is recorded as `unknown` in `sources.json`.

KKF writes recordings as interleaved floats with four silent frames on each
end. The build checks the frame count, guards and 48 kHz rate, and names the
files `.stereo.f32` for two channels or `.f32` for one. A recording at another
rate needs converting before the build: the engine uses the catalog rate for
every recording.

`compare` writes `compare.tsv`: a row for the defaults, for each preset, and for
each knob alone at both ends. Silence is measured after ten seconds of it. For
an instrument the `gated` columns give the time as the engine plays it, which
skips a sound while none of its notes is heard. The originals in C++ are compiled for this
machine, without the vector code that only their WebAssembly build has, so their
times can be higher than what ships. Rows of such devices say so. Utility has no
C++: it is compared with what Web Audio's formulas give, and its own time is not
measured.
