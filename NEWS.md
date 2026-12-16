# codeart 0.3.0

Your own colours in every style: custom multi palettes and any mono colour, in all eight styles.

## Your own colours in every style

* Every style now has a mono and a multi colour mode, and accepts your own colours: a vector of
  two or more colours wherever a multi palette goes (`multi = c(...)`, or `palette = c(...)` for
  pin-field and silk), and any single colour as `mono` (hex code or R colour name).
* Pin-field and silk gain `palette_mode`, `mono`, `n_tones`, `mono_L`, `mono_hue_shift`; pin-field
  gets `bg`, `valley`, `tip` and silk gets `bg`, with matching colours picked automatically for
  your own palettes. The built-in presets are unchanged.
* `custom_palette()` checks colours and names a palette for file names; `register_palette()`,
  `registered_palettes()` and `unregister_palette()` make a palette usable by name in any style
  and in `render_variants()`. Unnamed palettes get a stable `custom-xxxxxx` label.
* `render_variants()` accepts a list of palettes, e.g. `multi = list(c(...), "sunset")`.
* Clear messages for misspelled colours in every style.

# codeart 0.2.0

Three new styles, twelve new palettes and refreshed documentation. The package now has
eight styles.

## New styles

* `render_discs()` / `discs_params()`: raised paper discs on a grid, each cut in two along a
  diagonal (or any `split_angles`) with soft cast shadows, contact shadows and paper texture.
  Mono mode adds a paper white to the shades; multi palettes use all their colours by default.
  On light images the watermark switches to dark text automatically.

* `render_blocks()` / `blocks_params()`: a swarm of matte blocks floating on a loose 3D grid,
  seen from below through a perspective camera. Per-pixel ray casting; shadows from a shadow map
  whose penumbra grows with distance to the occluder (`light_size`); bounce light with colour
  bleeding, occlusion, a glossy studio reflection with Fresnel falloff and a film-like tone
  curve. Default shape 3:4.

* `render_liquid()` / `liquid_params()`: swirling neon inks marbled on black. Two levels of
  domain warping, colour ribbons with black between them (`black` sets the exact share of
  dark, thin-line areas), an equalised colour field so every palette colour is used, a wet
  sheen and a neon glow. Default shape 4:3.

## Palettes

* Three light multi palettes: `sorbet`, `bauhaus` and `pastel` (usable in every mono/multi style).
* `cherry_frost`: reds, pinks and steel blues, made for Floating blocks.
* `LIQUID_PALETTES`: 8 looping neon palettes for Liquid neon (`psychedelic`, `vapor`, `lava`,
  `toxic`, `oil_slick`, `candy`, `ice`, `dusk`); `list_palettes()` now lists them.

## Documentation

* README images are now 1920 x 1080 (click any picture to open it at full size), each style has
  a palette sheet and a style guide, and the demo GIF shows all eight styles.
* `tools/readme_figures.R` re-renders every README image; `readme_styles` limits it to some styles.

## Internals

* `adapt_watermark()` picks white or dark watermark text by contrast; used by discs, blocks and
  liquid.
* `blur_radius()` moved to the shared helpers; `man/figures` is no longer part of the package build.

# codeart 0.1.0

First public release.

## Styles

* `render_pinfield()`: an extruded pin-field terrain seen from an oblique camera.
* `render_silk()`: layered silk ribbons with crisp folds, cast shadows, bloom and film grain.
* `render_shards()`: stacked Voronoi crystal shards with posterised tones, drawn as vector polygons.
* `render_cubes()`: a wall of glossy rounded boxes, ray-cast with bevelled edges and a spotlight.
* `render_wires()`: tube-shaded wires following a flow field over smooth hills.

## Shared features

* One `*_params()` constructor per style; misspelled setting names are an error.
* Palette presets: 3 pin-field, 10 silk, and for shards, cubes and wires 10 mono base colours
  (or any hex colour) plus 10 multi-colour palettes (`tone_palette()`, `list_palettes()`,
  `preview_colours()`).
* Any aspect ratio (`aspect = "W:H"`), width in inches and dpi.
* Watermark "CodeArt" + project URL; render without it with `clean = TRUE`,
  `watermark_params(enabled = FALSE)` or session-wide with `set_watermark(FALSE)`.
* `render_variants()` renders every combination of palettes, seeds or other settings with
  unique file names.
