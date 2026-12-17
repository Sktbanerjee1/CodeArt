Every image carries a small two-line watermark in the bottom-right corner: **CodeArt** in bold,
with the project address **https://github.com/Sktbanerjee1/CodeArt** underneath, so people who
see your art can find the tool that made it.

## Rendering without the watermark

There are three ways, depending on how much you want to switch off:

| You want | Do this |
|---|---|
| One image without watermark | Add `clean = TRUE` to the render call. The file name gets `_clean`, so it never overwrites the signed version. |
| A recipe that is always clean | Put `watermark = watermark_params(enabled = FALSE)` in the settings. |
| Nothing watermarked for the rest of the session | Run `set_watermark(FALSE)` once, at the top of your script. |

```r
# one image
render_silk(silk_params(palette = "ocean"), clean = TRUE)
# -> silk_flow_ocean_16x10_clean.png

# one recipe
clean_recipe <- cubes_params(watermark = watermark_params(enabled = FALSE))
render_cubes(clean_recipe)

# the whole session (run this first, then build your recipes)
set_watermark(FALSE)
render_wires()
set_watermark(TRUE)        # switch it back on
```

> `set_watermark()` affects recipes created **after** you call it. A recipe saved earlier
> keeps the watermark setting it was made with.

## Changing the text or the look

```r
# your own caption under "CodeArt", for the whole session
set_watermark(TRUE, caption = "Your Name")

# a different look for one image
render_silk(silk_params(
  watermark = watermark_params(position = "top-left", alpha = 0.5, size = 0.025)
))
```

| Watermark setting | Meaning |
|---|---|
| `enabled` | `TRUE` to draw it, `FALSE` for a clean image |
| `caption` | Second line (default: the project address) |
| `label` | Bold first line (default: `CodeArt`) |
| `position` | `"bottom-right"`, `"bottom-left"`, `"top-right"`, `"top-left"` |
| `size` | Text size as a share of the image height (`0.02` = 2%) |
| `alpha` | Opacity, from `0` (invisible) to `1` (solid) |
| `colour` | Text colour, e.g. `"#FFFFFF"`. Split discs and Floating blocks switch to dark text on light corners automatically unless you set a colour. |

---

← [Size, shape and resolution](Size-Shape-and-Resolution) · [Home](Home) · [Seeds, drafts and batches](Seeds-Drafts-and-Batches) →
