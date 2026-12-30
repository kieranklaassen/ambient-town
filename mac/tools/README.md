# The sounds of the Mac app

One command compiles KKF files into a folder of libraries and writes the list
the app reads, `catalog.json`. A second one compares each sound with its
original in live-mix.

It needs `kkf`, Clang and Blood 0.0.22 on the path, and three checkouts: the
private `kkfonie-plugins` and `kkfonie-lang` side by side, and `kkfonie-studio`
at the commit that `package.json` pins for live-mix. The Sine is on the branch
`ambient-town-sine` of `kkfonie-plugins`. `kkf` must be built from the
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
`kk_set` takes a number times the knob's `scale`. A preset can name a knob that
KKF lacks: it is then not among `knobs`, and `build` prints it.

`compare` writes `compare.tsv`. The originals in C++ are compiled for this
machine, without the vector code that only their WebAssembly build has, so their
times can be higher than what ships. Rows of such devices say so. Utility has no
C++: it is compared with what Web Audio's formulas give, and its own time is not
measured.
