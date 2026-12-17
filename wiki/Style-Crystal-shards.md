<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_shards.jpg" width="100%" alt="Crystal shards"/>

**Layers of flat polygonal shards, from large to tiny, clustering into light and dark areas.**

## Quick start

```r
library(codeart)
render_shards()                                                     # the default look
render_shards(shards_params(seed = 42))                             # a new composition
render_shards(shards_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(shards_params())`; explanations are in `?shards_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_shards.jpg" width="100%" alt="Crystal shards colour variations"/>

Top row: mono `teal`, `cobalt`, `crimson`. Bottom row: multi `tropical`, `sunset`, `berry`.

Colours: any mono preset or hex code, or any multi palette (see [Colours and palettes](Colours-and-Palettes)).

```r
render_shards(shards_params(palette_mode = "mono", mono = "cobalt"))
render_shards(shards_params(palette_mode = "multi", multi = "tropical"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see [Colours](#colours)) | mono `"teal"` | multi `"desert"` |
| `n_tones` | Number of colour steps | `6` | `3`, `8` |
| `size` | Shard size, largest and smallest | `c(0.14, 0.012)` | `c(0.25, 0.03)` (chunky) |
| `n_layers` | Layers of shards | `6` | `3`, `8` |
| `cluster` | 0 = small shards scattered, 1 = in tight patches | `0.6` | `0.2`, `0.9` |
| `overlay` | Large shards on top of the detail | `0.12` | `0`, `0.3` |
| `alpha` | See-through-ness of the upper layers | `0.88` | `0.6`, `1` |
| `tone_random` | 0 = colours follow light/dark areas, 1 = random | `0.35` | `0`, `0.8` |
| `tone_gamma` | Above 1 = darker overall, below 1 = lighter | `1.25` | `0.8`, `1.6` |

---

← [Silk flow](Style-Silk-flow) · [Home](Home) · [Iso cubes](Style-Iso-cubes) →
