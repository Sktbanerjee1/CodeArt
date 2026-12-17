| Message or problem | What it means / what to do |
|---|---|
| `could not find function "render_silk"` | Run `library(codeart)` first. |
| `unknown parameter(s): ...` | A setting name is misspelled; the message lists the valid names. |
| `palette must be one of: ...` / `multi must be one of: ...` | The palette name is not in the list; check spelling (`rose_gold`, not `rose gold`), or give your own colours. |
| `...: not a colour: "..."` | One of your colours is misspelled; use a hex code like `"#E0457B"` or a name from `colors()`. |
| `aspect must look like "16:9"` | Write the shape with a colon and quotes: `aspect = "4:5"`. |
| `cannot allocate vector of size ...` | Not enough memory: lower `compute_px` (silk, cubes, discs, blocks, liquid) or `nx`/`ny` (pin-field). |
| It takes very long | Use draft settings (`W = 6, dpi = 100`, lower `compute_px`) while exploring. |
| I can't find the image | It is in `getwd()`, or in the folder you set with `out_dir`. |
| The watermark text is wrong, or still shows after `set_watermark(FALSE)` | `set_watermark()` only affects recipes made after it. Call it first, then create the settings (e.g. `silk_params()`), then render. |
| Holes or gaps in cubes | Add `search = 2` to `cubes_params()`. |
| `render_discs(): ... must be ...`, `render_blocks(): ...` or `render_liquid(): ...` | A setting is out of range; the message says which one and what is allowed. |
| Floating blocks look empty or very dark | Raise `density`, lower `spacing` or `fog`, or move the light pool with `spot_x`, `spot_y`. |
| Wire flow shows a lot of empty sky | Raise `zoom` or `row_gap`, or try another `pan` or `seed`; taller formats (4:5, 9:16) fill with terrain automatically. |

---

← [Print and social media](Print-and-Social-Media) · [Home](Home) · [Glossary](Glossary) →
