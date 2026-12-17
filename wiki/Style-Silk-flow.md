<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_silk.jpg" width="100%" alt="Silk flow"/>

**Soft ribbons of colour folding over each other, with crisp edges, glow and film grain.**

## Quick start

```r
library(codeart)
render_silk()                                                   # the default look
render_silk(silk_params(seed = 42))                             # a new composition
render_silk(silk_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(silk_params())`; explanations are in `?silk_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_silk.jpg" width="100%" alt="Silk flow colour variations"/>

Ten palettes, each with its own deep background tone. Any multi palette, your own colours (in
the order the ribbons should run through them) or shades of one colour work too, on a deep tint
of the first colour.

Palettes: `nebula` · `aurora` · `sunset` · `ocean` · `ember` · `orchid` · `citrus` · `rose_gold` · `neon` · `graphite`

```r
render_silk(silk_params(palette = "citrus"))
render_silk(silk_params(palette = c("#3B2BD9", "#E0286E", "#FFC46B")))
render_silk(silk_params(palette_mode = "mono", mono = "#2EC4B6"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette` | Colour scheme, or your own colours | `"nebula"` | any of the 10, `c("#3B2BD9", "#E0286E", "#FFC46B")` |
| `palette_mode`, `mono` | Shades of one colour instead | `"multi"`, `"rose"` | `palette_mode = "mono", mono = "#2EC4B6"` |
| `bg` | Background colour (`NULL` = preset or deep tint) | `NULL` | `"#0A0A12"` |
| `n_sheets` | Number of ribbons | `4` | `3` (minimal), `6` (busy) |
| `flow_angle` | Main direction of the folds (in radians; 0 = horizontal) | `-0.35` | `0`, `0.6` |
| `amp` | How wavy the ribbons are | `0.16` | `0.08`, `0.25` |
| `edge` | Sharpness of the folds (smaller = crisper) | `0.003` | `0.001`, `0.01` |
| `width` | How far each ribbon fades | `c(0.18, 0.50)` | `c(0.1, 0.3)` |
| `shadow` | Darkness under each fold | `0.5` | `0.2`, `0.8` |
| `bloom` | Glow around bright areas | `0.35` | `0`, `0.6` |
| `grain` | Film grain | `0.010` | `0`, `0.02` |
| `vignette` | Darkened corners | `0.30` | `0`, `0.5` |

---

← [Pin-field](Style-Pin-field) · [Home](Home) · [Crystal shards](Style-Crystal-shards) →
