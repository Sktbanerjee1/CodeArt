**Seeds.** The `seed` is the number behind the composition. The same seed always gives the same
picture; a different seed gives a new arrangement with the same style and colours.

```r
render_shards(shards_params(seed = 7))
```

**Fast drafts.** While exploring, render small and quick, then do the final at full size:

```r
draft <- silk_params(W = 6, dpi = 100, compute_px = 800, out_dir = "drafts")
render_silk(draft)
```

**Batches.** `render_variants()` renders every combination you list. Each file gets its own
name, so nothing is overwritten:

```r
# your own palettes side by side (a list), next to a built-in one
render_variants(render_cubes, cubes_params(palette_mode = "multi", out_dir = "my-art"),
                multi = list(c("#264653", "#2A9D8F", "#E9C46A"), "sunset"))

# every silk palette
render_variants(render_silk, silk_params(out_dir = "my-art"), palette = names(SILK_PALETTES))

# six seeds as quick drafts, to pick a composition
render_variants(render_silk, draft, seed = c(3, 7, 42, 101, 2025, 4242))

# every mono colour for cubes, without watermark
render_variants(render_cubes, cubes_params(), mono = names(MONO_COLOURS), clean = TRUE)

# combinations: 3 seeds x 2 colours = 6 images
render_variants(render_shards, shards_params(), seed = 1:3, mono = c("teal", "rose"))
```

Then render your favourite at full size by copying its seed into your final recipe.

A ready-made script with many examples ships with the package:

```r
file.edit(system.file("examples", "gallery.R", package = "codeart"))
```

---

← [Watermark](Watermark) · [Home](Home) · [Print and social media](Print-and-Social-Media) →
