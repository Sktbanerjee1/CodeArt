<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_discs.jpg" width="100%" alt="Split discs"/>

**Raised paper discs on a grid, each cut in two and coloured like cut-paper craft, with soft shadows.**

## Quick start

```r
library(codeart)
render_discs()                                                    # the default look
render_discs(discs_params(seed = 42))                             # a new composition
render_discs(discs_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(discs_params())`; explanations are in `?discs_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_discs.jpg" width="100%" alt="Split discs colour variations"/>

Top row: mono `crimson`, `teal`, `cobalt`. Bottom row: multi `sorbet`, `bauhaus`, `pastel`.

Colours: any mono preset or hex code, or any multi palette (see [Colours and palettes](Colours-and-Palettes)). In mono mode the
shades come with a paper white (`mono_white`); set `mono_white = NA` for shades only. Multi
palettes use all of their colours unless you set `n_tones`.

```r
render_discs(discs_params(palette_mode = "mono", mono = "teal"))
render_discs(discs_params(palette_mode = "multi", multi = "bauhaus"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see [Colours](#colours)) | multi `"sorbet"` | multi `"bauhaus"`, mono `"teal"` |
| `n_tones` | Number of colours; `NULL` uses every colour of the palette | `NULL` | `3`, `6` |
| `rows` | Number of discs across the image height (more = smaller discs) | `7` | `4` (bold), `12` (busy) |
| `gap` | Space between discs (0 = touching) | `0.02` | `0`, `0.15` |
| `split_angles` | Directions the discs are cut along (degrees) | `c(45, 135)` | `c(0, 90)`, `c(0, 45, 90, 135)` |
| `angle` | Turn the whole grid (degrees) | `0` | `45`, `15` |
| `p_whole` | Chance a disc is one colour instead of two | `0.3` | `0` (always split), `1` (never) |
| `tone_random` | 0 = colours cluster into areas, 1 = random per piece | `0.75` | `0.2`, `1` |
| `thickness`, `half_lift` | How raised the paper is, and the extra height of one half | `0.08`, `0.4` | `0.04` (flat), `0.15` (deep) |
| `shadow_strength`, `light` | Shadow darkness and light direction `c(x, y, z)` | `0.45`, `c(-0.55, 0.6, 0.6)` | `0.7`, `c(0.6, 0.6, 0.6)` (light from the right) |
| `paper` | Paper texture | `0.03` | `0` (smooth), `0.06` |

---

← [Wire flow](Style-Wire-flow) · [Home](Home) · [Floating blocks](Style-Floating-blocks) →
