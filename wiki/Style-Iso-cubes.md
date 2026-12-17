<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_cubes.jpg" width="100%" alt="Iso cubes"/>

**A wall of glossy rounded blocks under a spotlight, with soft highlights on their edges.**

## Quick start

```r
library(codeart)
render_cubes()                                                    # the default look
render_cubes(cubes_params(seed = 42))                             # a new composition
render_cubes(cubes_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(cubes_params())`; explanations are in `?cubes_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_cubes.jpg" width="100%" alt="Iso cubes colour variations"/>

Top row: mono `steel_teal`, `violet`, `amber`. Bottom row: multi `sunset`, `ocean`, `neon`.

Colours: any mono preset or hex code, or any multi palette (see [Colours and palettes](Colours-and-Palettes)).

```r
render_cubes(cubes_params(palette_mode = "mono", mono = "violet"))
render_cubes(cubes_params(palette_mode = "multi", multi = "ocean"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see [Colours](#colours)) | mono `"steel_teal"` | mono `"amber"` |
| `cube_size` | Block size (share of image height) | `0.16` | `0.10`, `0.25` |
| `elongation` | Block shape: 1 = perfect cubes, higher = taller | `1.7` | `1`, `2` |
| `bevel` | How rounded the edges are | `0.20` | `0.1`, `0.35` |
| `spacing` | 1 = touching, above 1 = gaps between blocks | `1` | `1.05`, `1.15` |
| `yaw`, `pitch` | Turn the blocks (degrees) | `0`, `0` | `8`, `-6` |
| `specular`, `shininess` | Gloss strength and highlight sharpness | `0.40`, `16` | `0.7`, `40` |
| `spot_x`, `spot_y`, `spot_r` | Spotlight position and size | `0`, `0`, `0.42` | `-0.5`, `0.2`, `0.3` |
| `spot_floor` | Brightness at the dark edges | `0.20` | `0.05` (dramatic), `0.6` (even) |
| `tone_random` | 0 = colour regions, 1 = random colour per block | `0.5` | `0`, `1` |

> If you push `yaw`, `pitch` or `elongation` far and see holes, add `search = 2`.

---

← [Crystal shards](Style-Crystal-shards) · [Home](Home) · [Wire flow](Style-Wire-flow) →
