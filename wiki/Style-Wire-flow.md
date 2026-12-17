<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_wires.jpg" width="100%" alt="Wire flow"/>

**Hundreds of fine glossy wires flowing like combed hair over smooth hills, under a dark sky.**

## Quick start

```r
library(codeart)
render_wires()                                                    # the default look
render_wires(wires_params(seed = 42))                             # a new composition
render_wires(wires_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(wires_params())`; explanations are in `?wires_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_wires.jpg" width="100%" alt="Wire flow colour variations"/>

Top row: mono `silver`, `amber`, `violet`. Bottom row: multi `ocean`, `neon`, `sunset`.

Colours: any mono preset or hex code, or any multi palette (see [Colours and palettes](Colours-and-Palettes)). The sky takes a dark tint of the palette automatically; set your own with `bg = "#0E1B1E"`.

```r
render_wires(wires_params(palette_mode = "mono", mono = "amber"))
render_wires(wires_params(palette_mode = "multi", multi = "neon"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see [Colours](#colours)); the darkest tone colours the surface under the wires | mono `"silver"` | multi `"ocean"`, mono `"amber"` |
| `bg` | Sky colour; `NULL` picks a dark tint of the palette | `NULL` | `"#0E1B1E"` |
| `n_wires`, `wire_width` | How many wires and how thick | `1200`, `0.25` | `600`, `0.4` (bold) / `2000`, `0.18` (fine) |
| `swirl`, `flow_freq` | How much the wires bend, and the size of the swirls | `1.9`, `0.5` | `0.8` (calm), `3` (wild) |
| `flow_angle` | Main direction of the flow (radians) | `0.25` | `0`, `0.8` |
| `freq`, `contrast`, `h_scale` | Size, steepness and height of the mound | `0.25`, `0.6`, `70` | `0.15` (one big hill), `0.4` (rolling hills) |
| `zoom`, `pan` | Close-up factor and sideways shift of the camera | `1.7`, `0` | `1.2` (wide), `2.5` (close), `pan = 0.2` |
| `row_gap` | Camera tilt: higher looks more from above | `0.62` | `0.45`, `0.9` |
| `end_lift`, `end_len` | Lift the wire ends off the surface (off by default) | `0`, `0.12` | `0.02`, `0.15` |
| `highlight` | Shine along each wire | `0.5` | `0.2`, `0.8` |
| `steps` | Length of each wire | `260` | `120` (short strands), `400` |

> More wires and longer wires take longer to draw. For drafts use `n_wires = 400`.

---

← [Iso cubes](Style-Iso-cubes) · [Home](Home) · [Split discs](Style-Split-discs) →
