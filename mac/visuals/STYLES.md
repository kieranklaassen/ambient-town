# Where the styles come from

The 241 files in `shaders/` come from `src/visuals` in live-mix at
`3e6fae9577f3ae357c286e70a29feb3af2d79d79`, the pin in `package.json`.
Each WGSL file holds both variations of one style, the common functions and
the footer. `styles.blood` holds the names, descriptions and preset data
from the same revision. The converter does not change that catalogue.

## Making the WGSL again

Only this step needs glslangValidator (15.2.0), spirv-opt (SPIRV-Tools
2025.1) and naga (31.0.1) on `PATH`. From `mac/`, with Blood 0.0.22:

```sh
blood run --release visuals/convert/convert.blood -- /path/to/live-mix visuals/shaders
```

The standalone Blood program makes a GLSL fragment shader with one uniform
block, a texture and a sampler. It reverses the pixel height and the sign
of the vertical derivative together. It supplies the outer product, loosens
six styles' nonconstant declarations and gives Spinning tops room for all
ten tops. glslang writes SPIR-V. spirv-opt simplifies it, except for Strung
form, where that makes a variable Naga cannot read. Naga writes WGSL.
The last pass shortens the names and moves constant tables out of functions
so a lookup need not copy the whole table. Packed sand keeps its local
tables because Naga cannot read it back otherwise.

Ship [LICENSE](shaders/LICENSE) and [THIRD-PARTY-NOTICES.md](shaders/THIRD-PARTY-NOTICES.md)
with the shaders. They are copies from that checkout. The section called
“The visuals” names the published work the shaders follow. Refresh both
copies when moving the pin.

## From WGSL to Metal

`town.paint.translate` reads the particular WGSL the converter writes, not
arbitrary WGSL. It reports the line of an unfamiliar construct. Metal still
has to check the types. Each fragment makes a `Picture` with its own zeroed
variables, a pointer to the 432-byte uniform block at buffer 0, the map at
texture 0 and its sampler at sampler 0. Only the uniform block has to match
the layout of bytes sent from Blood. Tables stay at program scope and arrays
copy by value. A loop runs its `continuing` block both on `continue` and at
the bottom of the body. There is no loop counter added by the translator.

Run the app from `mac/`. `shader_folder()` in `metal.blood` points at
`visuals/shaders`. For a packaged app put that directory, including both
notices, in the bundle's resources and point that function there instead.
Neither building nor running the app calls the conversion tools.

The first request for a style reads, translates and compiles it off the
window thread. The last picture stays while it works. The cache holds 32
pipelines, enough for all 24 visuals of a piece with room for recent ones.
A failed style reports why and is skipped. Compilation uses fast maths with
precise functions. Unlike the page, presets of one style share a pipeline:
the eight numbers of its world are uniforms rather than constants in the
shader text. Each layer has a fresh, immutable 64 by 32 RGBA8 map. A world
can change its colours without changing what another layer reads.

Only Mirror has been moved among the bends. Grain uses generated noise
rather than the page's tiles. The follower works from strokes, without the
audio spectrum. The browser's preview and the other windows are not here.

## What has been checked

On Linux the converter wrote 241 files, 19,822,976 bytes. Each matched the
corresponding file from the trial conversion byte for byte. Tests translate
every file and check small examples against hand-written Metal. All 241
outputs also passed a C++ syntax check with Clang 19 and a stand-in for
Metal's headers. That does not check the real Metal compiler or the pictures.
In a release build on Linux, translating Crystal hall alone took 3–6 ms,
not counting reading the file or compiling the Metal.

On Linux, for 60 preset captures at 320 by 180, the floats for every
uniform WebGL used and all 53 maps it sampled matched byte for byte. WebGL
leaves inactive uniforms out of the capture and does not recolour an unused
map. Blood supplies both even when unused.

On macOS 27 satellites, Metal compiled every style. The Blood renderer
completed 3,359 draws with uniforms captured from Chrome. That checks GPU
execution, not agreement. Some captures caught an earlier program or an
empty canvas, so there is no reliable comparison for every preset.

For the comparisons below, the Blood renderer made its own uniforms and
maps from the same stand-in signals at 6.2 seconds as live-mix in Chrome.
The measure is mean absolute RGB difference at 320 by 180, from 0 to 255.
All 60 sampled presets were below 0.22. Across both variations of every
plain style, 469 of 482 were below 1. The median was 0.0001. In the running
app, adding Printed moonrise over Dusk and Mirror changed the picture while
the playhead moved. Undo restored the earlier layers. This was a silent
piece, not a check of synchronisation with the speakers.

The initial translation had 53 pictures at or above 1. Switching Metal
from safe to fast maths took 41 below 1. Reversing the vertical derivative
with the picture fixed Dew web, False journey and Knotted cords. Nine
remained: both Soft city and Groaning wheels variations, Balloon morning B,
Oil slide B, Packed sand B, Grain yard A and Night city A. Even recompiling
Chrome's own Metal with different maths settings changes pictures in this
group. Rounding is a likely contributor, not a proven cause for every one.
Soft city differs most (16.07): Chrome showed black patches where Metal
through Blood drew buildings. The final translation also differs in Pond B,
Canopy B, Star wheel A and Loom draft B (1.44 to 3.60). Their exact causes
are unresolved.

At 960 by 540 on the same virtual GPU, Frost took 2.5–3.7 ms in Chrome and
1.1–2.0 ms in the converted Metal timing harness. Bent tubes took 3.1–3.9
and 1.1–1.5 ms respectively. Before moving the constant tables out of the
functions, the converted versions took 54 and 39 ms. These are warm GPU
times for a layer, not first-use compilation or total window frame times.
