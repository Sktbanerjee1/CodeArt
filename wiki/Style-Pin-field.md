<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_pinfield.jpg" width="100%" alt="Pin-field"/>

**A landscape built from thousands of thin glowing pins, seen from above at an angle, like a coral reef or a city of light.**

## Quick start

```r
library(codeart)
render_pinfield()                                                       # the default look
render_pinfield(pinfield_params(seed = 42))                             # a new composition
render_pinfield(pinfield_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(pinfield_params())`; explanations are in `?pinfield_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_pinfield.jpg" width="100%" alt="Pin-field colour variations"/>

Three palettes, from cool edges to a warm core. Any multi palette, your own colours (listed from
edge to core) or shades of one colour work too; the background, valley floor and pin tips are
matched automatically.

Palettes: `chromatic` · `aurora` · `ember`

```r
render_pinfield(pinfield_params(palette = "aurora"))
render_pinfield(pinfield_params(palette = c("#1B1F3B", "#5B6CFF", "#FF9F6E", "#FFE3B3")))
render_pinfield(pinfield_params(palette_mode = "mono", mono = "tomato"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette` | Colour scheme, or your own colours | `"chromatic"` | `"aurora"`, `"ember"`, `c("#1B1F3B", "#5B6CFF", "#FF9F6E")` |
| `palette_mode`, `mono` | Shades of one colour instead | `"multi"`, `"violet"` | `palette_mode = "mono", mono = "tomato"` |
| `bg`, `valley`, `tip` | Background, valley floor and pin tips (`NULL` = matching) | `NULL` | `bg = "#050505"` |
| `sea` | How much dark "valley floor" shows | `0.40` | `0.25` (more land), `0.5` (islands) |
| `spike` | Tall needle-like pins | `0.9` | `0.3` (calm), `1.5` (spiky) |
| `ridge_mix` | Crystalline texture on the crests | `0.55` | `0.2` (smooth), `0.8` |
| `gamma` | Peak shape: higher = sharper peaks | `1.4` | `1.0`, `2.0` |
| `warp` | How swirly the landforms are | `0.45` | `0.2`, `0.8` |
| `hue_freq` | Size of the colour zones (lower = bigger) | `1.1` | `0.6`, `2.0` |
| `core_bias` | Warm colours in the centre (negative flips it) | `0.9` | `0`, `-0.9` |
| `tip_strength` | White glow at the pin tips | `0.85` | `0.5`, `1.0` |
| `nx`, `ny` | Number of pins (more = finer and slower) | `300` | `200` (fast), `450` |

---

← [Colours and palettes](Colours-and-Palettes) · [Home](Home) · [Silk flow](Style-Silk-flow) →
