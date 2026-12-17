Three settings control the image size:

| Setting | Meaning | Example |
|---|---|---|
| `aspect` | Shape, as width:height | `"16:9"`, `"1:1"`, `"4:5"`, `"9:16"`, `"210:297"` (A4) |
| `W` | Width in inches; the height follows from the shape | `16` |
| `dpi` | Pixels per inch | `300` for print |

**Pixel size = `W × dpi` wide.** For example, `W = 16, dpi = 300` gives an image 4800 pixels wide.

Ready-made sizes:

| Use | Settings | Result (pixels) |
|---|---|---|
| Instagram portrait post | `aspect = "4:5", W = 3.6, dpi = 300` | 1080 × 1350 |
| Instagram / TikTok story, phone wallpaper | `aspect = "9:16", W = 3.6, dpi = 300` | 1080 × 1920 |
| Square post | `aspect = "1:1", W = 3.6, dpi = 300` | 1080 × 1080 |
| 4K desktop wallpaper | `aspect = "16:9", W = 12.8, dpi = 300` | 3840 × 2160 |
| A4 print | `aspect = "210:297", W = 8.27, dpi = 300` | 2481 × 3508 |
| A3 print | `aspect = "297:420", W = 11.69, dpi = 300` | 3507 × 4960 |
| Large print | `aspect = "16:9", W = 16, dpi = 300` | 4800 × 2700 |

```r
render_cubes(cubes_params(aspect = "4:5", W = 3.6))
```

Each style has its own default shape: Pin-field 16:9, Silk flow 16:10, Crystal shards 9:16
(portrait), Iso cubes, Wire flow and Split discs 3:2, Floating blocks 3:4 (portrait), Liquid neon 4:3. All
defaults are 300 dpi.

The composition adapts to the shape: portrait formats get more rows of pins, cubes, shards,
wires, discs or blocks rather than a stretched picture.

**Sharper silk, cubes, discs, blocks and liquid.** These styles are painted on an internal canvas and then
enlarged smoothly. For the crispest large prints, raise `compute_px` (default `2000`) toward the
final pixel width, for example `compute_px = 4800`. It takes longer and needs more memory.

---

← [Your own colours](Your-Own-Colours) · [Home](Home) · [Watermark](Watermark) →
