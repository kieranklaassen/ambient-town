# The sounds of the Mac app

One command compiles KKF files into a folder of libraries and writes the list
the app reads, `catalog.json`. A second one compares each sound with its
original in live-mix.

It needs `kkf`, Clang and Blood 0.0.22 on the path, and three checkouts: the
private `kkfonie-plugins` and `kkfonie-lang` side by side, and `kkfonie-studio`
at the commit that `package.json` pins for live-mix. The Sine, a lighter Drone and a
closer Tides are on the branch `ambient-town-sine` of `kkfonie-plugins`. `kkf` must be built from the
`kkfonie-lang` that lies there.

```sh
cd mac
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
`Knob.real` turns
one into what `kk_set` takes. A preset can name a knob that
KKF lacks: it is then not among `knobs`, and `build` prints it.

The list holds the twelve sounds that `standalone/public/town.ambient`
needs and the reverbs. The other devices of live-mix are still to be added.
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
