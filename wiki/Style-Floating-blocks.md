<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_blocks.jpg" width="100%" alt="Floating blocks"/>

**A swarm of matte blocks hanging in space, seen from below, lit from above, casting soft shadows on each other.**

## Quick start

```r
library(codeart)
render_blocks()                                                     # the default look
render_blocks(blocks_params(seed = 42))                             # a new composition
render_blocks(blocks_params(aspect = "9:16", W = 9), clean = TRUE)  # phone wallpaper, no watermark
```

See every setting and its default with `str(blocks_params())`; explanations are in `?blocks_params`.

## Colours

<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/palettes_blocks.jpg" width="100%" alt="Floating blocks colour variations"/>

Top row: mono `crimson`, `cobalt`, `teal`. Bottom row: multi `cherry_frost`, `ocean`, `sorbet`.

Colours: any mono preset or hex code, or any multi palette (see [Colours and palettes](Colours-and-Palettes)). Multi palettes use all
of their colours unless you set `n_tones`. Distant blocks fade into a dark tint of the darkest
colour.

```r
render_blocks(blocks_params(palette_mode = "mono", mono = "cobalt"))
render_blocks(blocks_params(palette_mode = "multi", multi = "ocean"))
```

Want your own colours? See [Your own colours](Your-Own-Colours).

## Settings that matter

Try one change at a time; anything not listed keeps its default.

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see [Colours](#colours)) | multi `"cherry_frost"` | multi `"ocean"`, mono `"cobalt"` |
| `spacing` | Distance between blocks (1 = touching) | `1.5` | `1.2` (crowded), `2.2` (airy) |
| `density` | Share of grid places that hold a block | `0.8` | `0.4` (sparse), `1` |
| `jitter`, `size_jitter` | Random shift of positions and sizes | `0.08`, `0.12` | `0` (orderly), `0.4` (chaotic) |
| `pitch`, `yaw`, `roll` | Turn of the blocks (degrees); positive `pitch` looks at the undersides | `40`, `40`, `0` | `pitch = 25`, `roll = -12` |
| `fov`, `near`, `far` | Lens angle and depth range: small `fov` looks flat, large looks dramatic | `26`, `26`, `75` | `fov = 50, near = 10` (close-up) |
| `light` | Direction toward the light `c(x, y, z)` (x right, y up, z away) | `c(-0.5, 0.8, -0.35)` | `c(0.5, 0.8, -0.35)` (from the right) |
| `light_size` | Size of the light (degrees): shadows stay crisp where blocks are close and soften with distance | `5` | `0` (sharp), `12` (very soft) |
| `bounce` | Light and colour reflected from block to block | `0.45` | `0` (none), `0.8` |
| `gloss` | Soft studio reflection on the faces, strongest at grazing angles | `0.15` | `0` (matte), `0.4` (satin) |
| `exposure` | Overall brightness | `1.5` | `1.1` (moody), `2` (high-key) |
| `fog` | How fast far blocks fade into darkness | `0.7` | `0.2` (clear), `2` (deep) |
| `spot_x`, `spot_y`, `spot_floor` | Where the light pool is, and brightness outside it | `-0.35`, `0.35`, `0.6` | `0`, `0`, `1` (even) |
| `tone_random` | 0 = colours cluster into areas, 1 = random per block | `0.85` | `0.3` |

> Blocks take longer than most styles (a ray pass, a shadow pass and light blurs). For drafts
> use `compute_px = 900, smap_px = 900`.

---

← [Split discs](Style-Split-discs) · [Home](Home) · [Liquid neon](Style-Liquid-neon) →
