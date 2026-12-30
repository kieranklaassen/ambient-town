# Third-party notices

Live Mix is under the [MIT licence](./LICENSE). What is named here is other people's work, or
follows it. Where a notice is printed, it has to go along with an app that ships Live Mix: put a
copy of this page and of [LICENSE](./LICENSE) with your app.

The paths are those of the repository. In the package, what is built from `src` is in `dist`, and
`site` and `cpp/test` are not there.

## The hall reverb and the FET limiter

These two devices are written in Faust, and what its compiler wrote for them
(`cpp/faust/generated/`, and the two `.wasm` files made from it) holds functions of the
[Faust libraries](https://github.com/grame-cncm/faustlibraries):

- `zita_rev1_stereo`, by Julius O. Smith III after the reverb of Fons Adriaensen, with the three
  functions it is made of (`zita_in_delay`, `zita_distrib2` and `zita_rev_fdn`), and `smooth` and
  `tau2pole`: Copyright (C) 2003-2017 by Julius O. Smith III <jos@ccrma.stanford.edu>
- `allpass_comb`, `lowpass0_highpass1`, `lowpass`, `tf1`, `tf1s`:
  Copyright (C) 2003-2019 by Julius O. Smith III <jos@ccrma.stanford.edu>
- `compression_gain_mono`, `compressor_stereo`, `limiter_1176_R4_stereo`:
  Copyright (C) 2014-2020 by Julius O. Smith III <jos@ccrma.stanford.edu>
- `onePoleSwitching`, by Jonatan Liljedahl, revised by Dario Sanfilippo
- `amp_follower_ar`, by Jonatan Liljedahl, revised by Romain Michon

They are under the licence that the Faust libraries call STK-4.3:

```text
Permission is hereby granted, free of charge, to any person obtaining
a copy of this software and associated documentation files (the
"Software"), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be
included in all copies or substantial portions of the Software.

Any person wishing to distribute modifications to the Software is
asked to send the modifications to the original developer so that they
can be incorporated into the canonical version.  This is, however, not
a binding provision of this license.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

The other Faust functions in the two devices are by GRAME, but for `hadamard`, by Remy Muller,
revised by Romain Michon. They are under the LGPL, version 2.1 or later, with an exception for
what the Faust compiler makes of them: that may go out under any licence. Here it goes out under
the licence of Live Mix.

The picture of the hall reverb (`src/react/components/displays/reverb.ts`) has the delay lengths
of `zita_rev_fdn`.

## The C library in the compiled devices

[Emscripten](https://github.com/emscripten-core/emscripten) 4.0.15 compiled the `.wasm`
files of the devices. Each holds a few functions of Emscripten's runtime and of its C library,
musl: the ones that the device calls, most of them mathematics.

Emscripten: Copyright (c) 2010-2014 Emscripten authors, see AUTHORS file. It is under the
MIT licence, with the same words as the [licence of Live Mix](./LICENSE).

musl:

```text
Copyright © 2005-2020 Rich Felker, et al.

Permission is hereby granted, free of charge, to any person obtaining
a copy of this software and associated documentation files (the
"Software"), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be
included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

Some of its mathematics comes from elsewhere. Most of the exponentials, logarithms and
powers are Copyright (c) 2017-2018, Arm Limited, under the MIT licence with the same words.
The sines, the tangents, their inverses and some others came by way of FreeBSD, with this
notice:

```text
Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.

Developed at SunPro, a Sun Microsystems, Inc. business.
Permission to use, copy, modify, and distribute this
software is freely granted, provided that this notice
is preserved.
```

Some of the files say "Developed at SunSoft" there. The kernels of the tangents have this
notice:

```text
Copyright 2004 Sun Microsystems, Inc.  All Rights Reserved.

Permission to use, copy, modify, and distribute this
software is freely granted, provided that this notice
is preserved.
```

`cpp/common/vector_math.h` is source written after five files of that library, `__sindf.c`,
`__cosdf.c`, `sinf.c`, `expm1f.c` and `tanhf.c`, with vector instructions. The notice of 1993
stands at its head.

## The Ether reverb and the voices of the felt piano

`cpp/devices/ether-reverb/freeverb.h` follows the `Reverb` of
[JUCE](https://github.com/juce-framework/JUCE). That one is made after Freeverb, by Jezar at
Dreampoint, which is in the public domain. `felt_synth.h` and `felt_voice.h` in
`cpp/devices/felt-piano/` follow JUCE's `Synthesiser` and `SynthesiserVoice`. The ramps of both
devices follow its `SmoothedValue`, and so do those of several others, `thesis` and `ember` among
them. In JUCE 7.0.12 the files of these classes begin with this notice:

```text
This file is part of the JUCE library.
Copyright (c) 2022 - Raw Material Software Limited

JUCE is an open source library subject to commercial or open-source
licensing.

The code included in this file is provided under the terms of the ISC license
http://www.isc.org/downloads/software-support-policy/isc-license. Permission
To use, copy, modify, and/or distribute this software for any purpose with or
without fee is hereby granted provided that the above copyright notice and
this permission notice appear in all copies.

JUCE IS PROVIDED "AS IS" WITHOUT ANY WARRANTY, AND ALL WARRANTIES, WHETHER
EXPRESSED OR IMPLIED, INCLUDING MERCHANTABILITY AND FITNESS FOR PURPOSE, ARE
DISCLAIMED.
```

The ramps of the Ether reverb and the felt piano have the form of `LinearSmoothedValue` in JUCE
5.4.1. That file has the same notice under "Copyright (c) 2017 - ROLI Ltd.". The picture of the
Ether reverb, in `src/react/components/displays/reverb.ts`, has the delay lengths of Freeverb.

## The random numbers of the music selector

`src/agent/authoring/pythonRandom.ts` follows `Modules/_randommodule.c` of
[CPython](https://github.com/python/cpython). That file is made from the program of Takuji
Nishimura and Makoto Matsumoto:

```text
Copyright (C) 1997 - 2002, Makoto Matsumoto and Takuji Nishimura,
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions
are met:

  1. Redistributions of source code must retain the above copyright
     notice, this list of conditions and the following disclaimer.

  2. Redistributions in binary form must reproduce the above copyright
     notice, this list of conditions and the following disclaimer in the
     documentation and/or other materials provided with the distribution.

  3. The names of its contributors may not be used to endorse or promote
     products derived from this software without specific prior written
     permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR
CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO,
PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR
PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF
LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

The rest of `pythonRandom.ts` is our own code: how a seed is cut into words, and how a number
below n is drawn. It gives the numbers that Python's `random` gives.

## The compressors and the wave shaper

`src/headless/context/nodes/compressor.ts`, which plays where there is no browser, and the
curve in `src/core/devices/native/Compressor.ts` follow the DynamicsCompressor of WebKit and
Chromium:

```text
Copyright (C) 2011 Google Inc. All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions
are met:

1. Redistributions of source code must retain the above copyright
   notice, this list of conditions and the following disclaimer.
2. Redistributions in binary form must reproduce the above copyright
   notice, this list of conditions and the following disclaimer in the
   documentation and/or other materials provided with the distribution.
3. Neither the name of Apple Computer, Inc. ("Apple") nor the names of
   its contributors may be used to endorse or promote products derived
   from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY APPLE AND ITS CONTRIBUTORS "AS IS" AND ANY
EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL APPLE OR ITS CONTRIBUTORS BE LIABLE FOR ANY
DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

The two filters of the wave shaper (`src/headless/context/nodes/shaper.ts`), by which a sound goes
to twice its rate and back, follow `up_sampler.cc` and `down_sampler.cc` of Chromium:

```text
Copyright (C) 2013 Google Inc. All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

    * Redistributions of source code must retain the above copyright
notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
copyright notice, this list of conditions and the following disclaimer
in the documentation and/or other materials provided with the
distribution.
    * Neither the name of Google Inc. nor the names of its
contributors may be used to endorse or promote products derived from
this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## The loudness filter

`kWeightingCoefficients` in `src/core/analysis/loudness.ts`, and the same filter in
`site/labs/level-and-loudness.cpp`, follow `ebur128_init_filter` of
[libebur128](https://github.com/jiixyj/libebur128): Copyright (c) 2011 Jan Kokemüller. It is
under the MIT licence, with the same words as the [licence of Live Mix](./LICENSE).

## The separation of a track into stems

`src/separation/segments.ts` levels a track, cuts it, weighs the pieces and joins them again as
[Demucs](https://github.com/adefossez/demucs) does, and `src/separation/stft.ts` keeps its
conventions: Copyright (c) Meta Platforms, Inc. and affiliates. It is under the MIT licence,
with the same words as the [licence of Live Mix](./LICENSE). No model goes out with Live Mix.

## The visuals

The shaders of `src/visuals`, and the face of the device plates in
`src/react/components/studio-face.ts`, follow published functions in these places. The name before
an address at Shadertoy is the shader a function was published in. These functions are only in the
entries `./visuals` and `./react`. An app that uses neither holds none of them.

- `hash21` in `src/visuals/common.glsl` and in `studio-face.ts`, and `osHash` in
  `oil-slide.glsl`: after "Wavelet Noise" (https://www.shadertoy.com/view/wsBfzK) by Martijn
  Steinrucken, but with three numbers of our own. Nearly every shader calls it to scatter things.
- `hash31` in `common.glsl`, and functions of many shaders: after "Hash without Sine"
  (https://www.shadertoy.com/view/4djSRW) by David Hoskins.
- The cells with straight edges in `lake-ice.glsl`, `paper-screen.glsl` and `worn-floor.glsl`:
  after "Voronoi - distances" (https://www.shadertoy.com/view/ldl3W8) by Inigo Quilez. All that
  follow are his too, except the last two.
- Noise in three dimensions with its slope, in `half-made-world.glsl`: after "Noise - Value - 3D -
  Deriv" (https://www.shadertoy.com/view/XsXfRH).
- Noise in two dimensions with its slope, in `roost-rings.glsl`, `bent-tubes.glsl`,
  `burnt-gate.glsl`, `daylight-smoke.glsl`, `house-brush.glsl`, `lava-field.glsl`,
  `moonscape.glsl`, `mountain-shadow.glsl`, `toy-railway.glsl` and `wire-cabins.glsl`: after
  "Noise - Value - 2D - Deriv" (https://www.shadertoy.com/view/4dXBRH).
- The search for the nearest seed in `seed-heads.glsl` and `sunflower.glsl`: after "Inverse
  Spherical Fibonacci" (https://www.shadertoy.com/view/lllXz4), which follows Keinert,
  Innmann, Sänger and Stamminger, "Spherical Fibonacci Mapping", ACM Transactions on Graphics
  34(6), 2015.
- The soft shadow of a ball in `still-life.glsl` and that of a box in `wax-loaf.glsl`: after
  "Sphere - soft shadow" (https://www.shadertoy.com/view/4d2XWV) and "Box - fake soft shadow"
  (https://www.shadertoy.com/view/WslGz4).
- Which side of a box a ray hits, in `sun-yard.glsl`, `night-city.glsl`, `fizz.glsl`,
  `groaning-wheels.glsl` and `wave-machine.glsl`: after "Box - occlusion"
  (https://www.shadertoy.com/view/4djXDy).
- The hexagon and the rounded boxes in `studio-face.ts`: after "Hexagon - distance 2D"
  (https://www.shadertoy.com/view/fd3SRf), "Rounded Box - distance 2D"
  (https://www.shadertoy.com/view/4llXD7) and "Box - gradient 2D"
  (https://www.shadertoy.com/view/wlcXD2).
- The palette in `common.glsl`: after "Palettes" (https://www.shadertoy.com/view/ll2GD3).
- The smooth minimum in `common.glsl`, in `studio-face.ts` and in several shaders: after "Box
  mapping (aka triplanar)" (https://www.shadertoy.com/view/MtsGWH).
- The smooth maximum in several shaders: after the tab "Common" of "Elephant"
  (https://www.shadertoy.com/view/4dKGWm). Of that shader's four tabs only this one is under the
  MIT licence.
- The four chance numbers in `daylight-smoke.glsl`: after "Noise - value - 2D"
  (https://www.shadertoy.com/view/lsf3WH).
- The distance to an ellipsoid, and the surface normal taken from four points, in several
  shaders: after "Raymarching - Primitives" (https://www.shadertoy.com/view/Xds3zN).
- The place on a line that is nearest to a ray, in `dot-globe.glsl` and `dot-lattice.glsl`: after
  "Capsule - intersection" (https://www.shadertoy.com/view/Xt3SzX).
- The fold in `folded-stone.glsl`: after `Menger.frag` of
  [Fragmentarium Web](https://github.com/Syntopia/FragmentariumWeb) by Mikael Hvidtfeldt
  Christensen, which follows knighty's kaleidoscopic fractals.
- The numbers in `src/visuals/tint.ts`: OKLab (https://bottosson.github.io/posts/oklab/), by Björn
  Ottosson.

All of them are under the MIT licence:

```text
Copyright © 2020 Martijn Steinrucken
Copyright (c)2014 David Hoskins.
Copyright © 2013 Inigo Quilez
Copyright © 2014 Inigo Quilez
Copyright © 2015 Inigo Quilez
Copyright © 2016 Inigo Quilez
Copyright © 2017 Inigo Quilez
Copyright © 2018 Inigo Quilez
Copyright © 2020 Inigo Quilez
Copyright (c) 2026 Mikael Hvidtfeldt Christensen
Copyright (c) 2020 Björn Ottosson

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## The plug-in host

The source of the plug-in host (`native/host`) is our own, and neither JUCE nor Ableton Link comes
with it. A program built from it holds JUCE, under the AGPLv3 or the JUCE licence you hold. Unless
it was built with `--no-link`, it also holds Ableton Link, under the GPL, version 2 or later, or
Ableton's own licence. [Its README](./native/host/README.md) says so too. JUCE and Link bring
other people's code along, which their own files name.

## Pro UI

`pro-ui/`, and `dist/pro-ui` which is built from it, are a copy of Pro UI, which is worked on in
another repository. In the repository of Live Mix, `pro-ui/FROM.json` names that one, and the
commit.
The copy names no licence of its own, and goes out under the [licence of Live Mix](./LICENSE).

## Named, though nothing is asked for them

This is other people's work too, but nothing is asked for it here: they gave it away, or say
nothing about a licence, or none of their code is in it.

- The pink noise of `cpp/kit/osc.h` and `cpp/devices/vessel/vessel.h`, and of fourteen tests in
  `cpp/test`: two filters by Paul Kellett, number for number (`pink.txt`, updated March 2000,
  https://www.musicdsp.org/en/latest/Filters/76-pink-noise-filter.html). The file states no
  licence. Robin Whittle's page on pink noise (http://www.firstpr.com.au/dsp/pink-noise/),
  which collects these filters with others, says that "most or all of the work presented here
  has been placed in the public domain by its creators".
- The formants of the sung vowels in `cpp/devices/vowel-reverb/vowels.h` and in the picture of
  that device (`src/react/components/displays/tails.ts`), and all but four of the formant widths
  in `cpp/devices/choir/formants.h`: the values that Gerald Bennett and Xavier Rodet published in
  "Synthesis of the Singing Voice" (in _Current Directions in Computer Music Research_, edited by
  Max V. Mathews and John R. Pierce, MIT Press, 1989, pages 19-44).
- The filter sections in `cpp/devices/haze/quadrature.h`: worked out as in `PolyphaseIir2Designer`
  of HIIR by Laurent de Soras (2005), which is under the WTFPL, version 2.
- The eight numbers in `cpp/kit/hilbert.h`: Olli Niemitalo's (http://yehar.com/blog/?p=368).
- The distance to a curved stroke (a quadratic Bézier curve) in `gold-on-black.glsl`: after
  D. Nehab and H. Hoppe, "Random-Access Rendering of General Vector Graphics", ACM Transactions
  on Graphics 27(5), 2008.
- The conversion from RGB to HSV and back in `src/visuals/footer.glsl`: Sam Hocevar's, under the
  WTFPL, version 2.
- The grain in `pierced-drum.glsl`, `lit-cloud.glsl` and `light-doorway.glsl`: Jorge Jimenez's
  interleaved gradient noise (2014).
- The step that turns a sound's samples into its id (`src/library/entry.ts`): the one in the
  published specification of [xxHash](https://github.com/Cyan4973/xxHash) by Yann Collet.
- In the public domain: `lowbias32` and `prospector32` of
  [hash-prospector](https://github.com/skeeto/hash-prospector), the last step of MurmurHash3 by
  Austin Appleby, `splitmix64` and `xoroshiro128+` by Sebastiano Vigna and David Blackman, and
  `opt_med9` by Nicolas Devillard, the median of nine in `cpp/devices/sift/sift.h`.
