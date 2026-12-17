<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_liquid.jpg" width="100%" alt="Liquid neon"/>

**Swirling neon inks marbled on black: glowing ribbons, black gaps and a wet sheen.**

## Quick start

```r
library(codeart)
render_liquid()                                                     # the default look
render_liquid(liquid_params(seed = 42))                             # a new composition
render_liquid(liquid_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(liquid_params())`; explanations are in `?liquid_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_liquid.jpg" width="100%" alt="Liquid neon colour variations"/>

The eight looping neon palettes, then mono `rose` and `cobalt`.

Palettes: `psychedelic` · `vapor` · `lava` · `toxic` · `oil_slick` · `candy` · `ice` · `dusk`. Any
multi palette from the shared list works too (it is mirrored so it loops). In mono mode the
shades run dark → light → dark.

```r
render_liquid(liquid_params(multi = "vapor"))
render_liquid(liquid_params(palette_mode = "mono", mono = "cobalt"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see [Colours](#colours)) | multi `"psychedelic"` | `"vapor"`, `"lava"`, mono `"cobalt"` |
| `black` | Share of the image that is black with thin neon lines | `0.6` | `0.3` (full colour), `0.85` (mostly dark) |
| `scale` | Size of the shapes: higher = smaller and busier | `1.0` | `0.6` (big pools), `1.8` |
| `warp` | How strongly the liquid swirls into itself | `2.4` | `1` (gentle), `4` (wild) |
| `octaves` | Fine detail in the shapes (whole number) | `3` | `2` (smooth), `5` (intricate) |
| `stretch` | Below 1 drags the flow sideways, above 1 upward | `0.8` | `0.5`, `1.5` |
| `bands`, `band_shift` | Number of colour ribbons and colour jump between them | `3`, `0.3` | `6`, `0.1` (smooth) |
| `hue_cycles` | How many times the palette repeats across the image | `1` | `2`, `3` |
| `fill_edge`, `line_edge` | Ribbon width in coloured and in dark areas (0 = wide, 1 = hairline) | `0.3`, `0.9` | `0.1`, `0.95` |
| `gloss`, `glow` | Wet sheen and neon glow | `0.25`, `0.2` | `0` (flat), `0.5` |

---

← [Floating blocks](Style-Floating-blocks) · [Home](Home) · [Your own colours](Your-Own-Colours) →
