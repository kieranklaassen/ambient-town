# Which of today's styles Blood's shader package can take

Today's 241 styles are GLSL in live-mix. Blood 0.0.22 turns a part of WGSL
into Metal's language. `dusk` and `dot-screen` are written in that part, in both
variations and without presets. This is what stands in the way of the rest.

The map and the loops were counted while each style drew one moment, in both
variations and with no preset, so a preset can add to them. The rest was
counted in the text of the shaders.

## What the package has no way to do

- **Read the small picture of the piece.** 212 styles do. The package takes no
  textures. `paint/map.blood` gets round it: it replaces the body of one
  function in the Metal text, and refuses to go on if that text has changed.
  `dot-screen` is drawn this way. These 29 do not read it: balance,
  bead-curtain, canopy, clouds, crystal-hall, curtains, curved-lattice, dusk,
  false-journey, five-shadows, flock, folded-stone, haze-beams, hide-shadows,
  hills, iron-filings, light-doorway, moire, night-city, one-spiral,
  pierced-drum, prism, quick-garden, ribbons, roost-rings, smoke-streams,
  soft-lights, stage-ghost, star.
- **Run more than 256 rounds of its loops for one pixel.** Three do:
  folded-stone (417), star (297) and jelly-palace (261).
- **Ask how fast a value changes from one pixel to the next.** The text of 36
  does, and each needs another way to smooth its edges. `dusk` and `dot-screen`
  do it only in presets, which are not moved yet. The 36: agate, banded-planet, clouds, daylight-smoke,
  dew-web, dot-screen, dusk, empty-square, false-journey, finish-strip,
  fish-sky, floated-ink, floating-signs, hedge-maze, knotted-cords,
  light-doorway, loom-draft, melt, mirror-column, moire, old-courses,
  one-spiral, poured-veils, prism, ribbons, scratched-film, silk, slow-stripes,
  smoke-streams, spinning-tops, stand-up-page, sunflower, umbrella-square,
  vapour-tracks, wood-print, worn-floor.

## What has to be written another way

The package has no arrays (138 styles use them), matrices (219), structures (21)
or functions that hand back more than one value (153). None of these stops a
style, but each has to be rewritten by hand.
