# codeart

**Generative art from code: describe a picture with a few settings, press run, get a print-ready image.**

codeart turns mathematical noise, light and geometry into high-resolution artworks. You do not
need to be a programmer: every artwork is made by changing a handful of plain settings, such as
colours, size and shape, and running one line. The same settings always give the same picture,
so you can explore freely and come back to a favourite later.

<p align="center">
  <img src="man/figures/codeart_demo.gif" width="100%" alt="Typing one line of R per style and the artwork it renders"/>
</p>

<p align="center"><em>One line of R per artwork: Liquid neon (lava), Floating blocks (cherry_frost), Pin-field (ember), Silk flow (neon), Crystal shards (berry), Iso cubes (sunset), Wire flow (sunset), Split discs (mono crimson).</em></p>

---

## Contents

1. [The styles](#the-styles)
2. [Getting started (first-time setup)](#getting-started)
3. [Your first artwork](#your-first-artwork)
4. [How a recipe works](#how-a-recipe-works)
5. [Colours and palettes](#colours-and-palettes) (including [your own colours](#your-own-colours))
6. [Size, shape and resolution](#size-shape-and-resolution)
7. [Signing your work (watermark)](#signing-your-work)
8. [Exploring: seeds, drafts and batches](#exploring-seeds-drafts-and-batches)
9. [Style guides: the settings that matter](#style-guides)
10. [Tips for print and social media](#tips-for-print-and-social-media)
11. [Troubleshooting](#troubleshooting)
12. [Glossary](#glossary)
13. [For developers](#for-developers)
14. [Feedback and contributions](#feedback-and-contributions)
15. [License](#license)

---

## The styles

Click any picture to open it at full size (1920 × 1080).

| | Style | What it looks like | Made with |
|---|---|---|---|
| <img src="man/figures/hero_pinfield.jpg" width="220"/> | **Pin-field** | A landscape built from thousands of thin glowing pins, seen from above at an angle, like a coral reef or a city of light | `render_pinfield()` |
| <img src="man/figures/hero_silk.jpg" width="220"/> | **Silk flow** | Soft ribbons of colour folding over each other, with crisp edges, glow and film grain | `render_silk()` |
| <img src="man/figures/hero_shards.jpg" width="220"/> | **Crystal shards** | Layers of flat polygonal shards, from large to tiny, clustering into light and dark areas | `render_shards()` |
| <img src="man/figures/hero_cubes.jpg" width="220"/> | **Iso cubes** | A wall of glossy rounded blocks under a spotlight, with soft highlights on their edges | `render_cubes()` |
| <img src="man/figures/hero_wires.jpg" width="220"/> | **Wire flow** | Hundreds of fine glossy wires flowing like combed hair over smooth hills, under a dark sky | `render_wires()` |
| <img src="man/figures/hero_discs.jpg" width="220"/> | **Split discs** | Raised paper discs on a grid, each cut in two and coloured like cut-paper craft, with soft shadows | `render_discs()` |
| <img src="man/figures/hero_blocks.jpg" width="220"/> | **Floating blocks** | A swarm of matte blocks hanging in space, seen from below, lit from above, casting soft shadows on each other | `render_blocks()` |
| <img src="man/figures/hero_liquid.jpg" width="220"/> | **Liquid neon** | Swirling neon inks marbled on black: glowing ribbons, black gaps and a wet sheen | `render_liquid()` |

---

## Getting started

You only do this once.

**1. Install R and RStudio (both free).**
- R, the engine: <https://cloud.r-project.org>
- RStudio, the friendly window you work in: <https://posit.co/download/rstudio-desktop/>

**2. Install codeart.** The package lives on GitHub at
**<https://github.com/Sktbanerjee1/CodeArt>**. Open RStudio, click into the **Console** (the panel
with the `>` prompt), paste these two lines and press Enter:

```r
install.packages("remotes")
remotes::install_github("Sktbanerjee1/CodeArt")
```

This downloads codeart from the repository above together with everything it needs
(ambient, deldir, farver, ragg). If R asks whether to update other packages, typing `1`
(All) or `3` (None) are both fine.

To get the newest version later, run `remotes::install_github("Sktbanerjee1/CodeArt")` again.

<details>
<summary>Other ways to install</summary>

- **From a downloaded copy:** on <https://github.com/Sktbanerjee1/CodeArt> click
  **Code → Download ZIP**, unzip it, then run
  `remotes::install_local("path/to/the/unzipped/folder")`.
- **With Git:** `git clone https://github.com/Sktbanerjee1/CodeArt.git`, then
  `remotes::install_local("CodeArt")`.

</details>

**3. Load it** at the start of every session:

```r
library(codeart)
```

> **Tip:** In RStudio, use *File → New File → R Script* to keep your recipes in a file. Put the
> cursor on a line and press **Ctrl+Enter** (Windows/Linux) or **Cmd+Enter** (Mac) to run it.

---

## Your first artwork

```r
library(codeart)
render_silk()
```

That's it. After a short wait (seconds to a couple of minutes, depending on style and size) the
console shows a line like:

```
saved ./silk_flow_nebula_16x10.png  (nebula, 4800 x 3000 px, compute 2000 x 1250)
```

The image is saved in your **working folder**. To see where that is, run `getwd()`, or in
RStudio open the **Files** tab. To keep things tidy, send all images to a folder of your choice:

```r
render_silk(silk_params(out_dir = "my-art"))
```

Try the other styles the same way:

```r
render_pinfield()
render_shards()
render_cubes()
render_wires()
render_discs()
render_blocks()
render_liquid()
```

---

## How a recipe works

Every artwork has two parts:

| Part | What it is | Example |
|---|---|---|
| **Settings** ("the recipe card") | A list of choices: colours, size, shapes, light | `silk_params(palette = "ocean")` |
| **Render** ("cook it") | Turns the settings into an image file | `render_silk(...)` |

Each style has its own pair:

| Style | Settings | Render |
|---|---|---|
| Pin-field | `pinfield_params()` | `render_pinfield()` |
| Silk flow | `silk_params()` | `render_silk()` |
| Crystal shards | `shards_params()` | `render_shards()` |
| Iso cubes | `cubes_params()` | `render_cubes()` |
| Wire flow | `wires_params()` | `render_wires()` |
| Split discs | `discs_params()` | `render_discs()` |
| Floating blocks | `blocks_params()` | `render_blocks()` |
| Liquid neon | `liquid_params()` | `render_liquid()` |

You only write the settings you want to **change**; everything else keeps its default.
Separate several changes with commas:

```r
render_silk(silk_params(palette = "sunset", aspect = "1:1", seed = 42))
```

You can also save a recipe under a name and reuse it:

```r
my_recipe <- silk_params(palette = "sunset", aspect = "4:5", W = 8, out_dir = "my-art")
render_silk(my_recipe)
```

To see every setting a style offers (and its default value):

```r
str(silk_params())     # a quick list
?silk_params           # the help page, with explanations
```

> **Typo protection:** if you misspell a setting, codeart stops and lists the correct names,
> e.g. `silk_params(pallete = "ocean")` → *unknown parameter(s): pallete*.

---

## Colours and palettes

Every style comes with ready-made colour schemes, and **every style accepts your own colours**.
All eight styles have two colour modes:

| Mode | What you get | How to choose |
|---|---|---|
| **Mono** | Shades of a single colour, from deep shadow to light | `palette_mode = "mono", mono = "cobalt"`, or **any colour**: a hex code like `mono = "#E0457B"` or an R colour name like `mono = "tomato"` |
| **Multi** | A set of several colours | a palette name, e.g. `multi = "tropical"`, or **your own colours**: `multi = c("#0B3954", "#087E8B", "#FF5A5F")` |

Pin-field and Silk flow call their multi setting `palette` (`palette = "aurora"` or
`palette = c(...)`) and keep their own named palettes; Liquid neon adds its looping neon palettes.
Multi is the default for pin-field, silk, discs, blocks and liquid; mono for shards, cubes and wires.

Mono presets (any style): `steel_teal` · `teal` · `emerald` · `cobalt` · `violet` · `crimson` · `amber` · `rose` · `slate` · `silver`

Multi palettes (any style): `jade_night` · `tropical` · `sunset` · `ocean` · `forest` · `ember` · `berry` · `desert` · `neon` · `slate_accent` · `sorbet` · `bauhaus` · `pastel` · `cherry_frost`

`sorbet`, `bauhaus` and `pastel` are light, paper-like palettes made for Split discs; `cherry_frost`
(reds, pinks and steel blues) was made for Floating blocks. All of them work in the other styles too.

### Your own colours

Use any colours you like, in any style. Colours can be hex codes (`"#RRGGBB"`, from any colour
picker) or R colour names (run `colors()` to see them all).

```r
# multi: two or more colours
render_cubes(cubes_params(palette_mode = "multi", multi = c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F")))
render_silk(silk_params(palette = c("#3B2BD9", "#E0286E", "#FFC46B")))

# mono: one colour, the style makes the shades
render_discs(discs_params(palette_mode = "mono", mono = "tomato"))
render_pinfield(pinfield_params(palette_mode = "mono", mono = "#2EC4B6"))
```

**Give it a name.** `custom_palette()` checks the colours and names the palette, so files are
called `..._beach_...` instead of `..._custom-3fa91c_...`:

```r
beach <- custom_palette(c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F"), name = "beach")
preview_colours(beach)                                   # see it first
render_liquid(liquid_params(multi = beach))
```

**Use it everywhere by name.** `register_palette()` keeps a palette for the session, so its name
works like a built-in one, including in batches:

```r
register_palette("beach", c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F"))
render_blocks(blocks_params(multi = "beach"))
render_variants(render_discs, discs_params(), multi = c("beach", "sorbet", "pastel"))
```

Or try several of your own palettes at once by giving a list:

```r
render_variants(render_shards, shards_params(palette_mode = "multi"),
                multi = list(c("#264653", "#2A9D8F", "#E9C46A"), c("#22223B", "#9A8C98", "#F2E9E4")))
```

How each style uses your colours:

| Style | Your colours are used… |
|---|---|
| Pin-field | in the order given, from the edges to the glowing core; background, valley floor and pin tips are picked to match (or set `bg`, `valley`, `tip`) |
| Silk flow | in the order given along the ribbons; the background is a deep tint of the first colour (or set `bg`) |
| Shards, cubes, wires, discs, blocks | sorted from dark to light for shading; `n_tones` blends more or fewer steps |
| Liquid neon | in the order given, looping back to the first colour |

### Pin-field

<img src="man/figures/palettes_pinfield.jpg" width="100%" alt="Pin-field colour variations"/>

Three palettes, from cool edges to a warm core. Any multi palette, your own colours (listed from
edge to core) or shades of one colour work too; the background, valley floor and pin tips are
matched automatically.

Palettes: `chromatic` · `aurora` · `ember`

```r
render_pinfield(pinfield_params(palette = "aurora"))
render_pinfield(pinfield_params(palette = c("#1B1F3B", "#5B6CFF", "#FF9F6E", "#FFE3B3")))
render_pinfield(pinfield_params(palette_mode = "mono", mono = "tomato"))
```

### Silk flow

<img src="man/figures/palettes_silk.jpg" width="100%" alt="Silk flow colour variations"/>

Ten palettes, each with its own deep background tone. Any multi palette, your own colours (in
the order the ribbons should run through them) or shades of one colour work too, on a deep tint
of the first colour.

Palettes: `nebula` · `aurora` · `sunset` · `ocean` · `ember` · `orchid` · `citrus` · `rose_gold` · `neon` · `graphite`

```r
render_silk(silk_params(palette = "citrus"))
render_silk(silk_params(palette = c("#3B2BD9", "#E0286E", "#FFC46B")))
render_silk(silk_params(palette_mode = "mono", mono = "#2EC4B6"))
```

### Crystal shards

<img src="man/figures/palettes_shards.jpg" width="100%" alt="Crystal shards colour variations"/>

Top row: mono `teal`, `cobalt`, `crimson`. Bottom row: multi `tropical`, `sunset`, `berry`.

Colours: any mono preset or hex code, or any multi palette (lists above).

```r
render_shards(shards_params(palette_mode = "mono", mono = "cobalt"))
render_shards(shards_params(palette_mode = "multi", multi = "tropical"))
```

### Iso cubes

<img src="man/figures/palettes_cubes.jpg" width="100%" alt="Iso cubes colour variations"/>

Top row: mono `steel_teal`, `violet`, `amber`. Bottom row: multi `sunset`, `ocean`, `neon`.

Colours: any mono preset or hex code, or any multi palette (lists above).

```r
render_cubes(cubes_params(palette_mode = "mono", mono = "violet"))
render_cubes(cubes_params(palette_mode = "multi", multi = "ocean"))
```

### Wire flow

<img src="man/figures/palettes_wires.jpg" width="100%" alt="Wire flow colour variations"/>

Top row: mono `silver`, `amber`, `violet`. Bottom row: multi `ocean`, `neon`, `sunset`.

Colours: any mono preset or hex code, or any multi palette (lists above). The sky takes a dark tint of the palette automatically; set your own with `bg = "#0E1B1E"`.

```r
render_wires(wires_params(palette_mode = "mono", mono = "amber"))
render_wires(wires_params(palette_mode = "multi", multi = "neon"))
```

### Split discs

<img src="man/figures/palettes_discs.jpg" width="100%" alt="Split discs colour variations"/>

Top row: mono `crimson`, `teal`, `cobalt`. Bottom row: multi `sorbet`, `bauhaus`, `pastel`.

Colours: any mono preset or hex code, or any multi palette (lists above). In mono mode the
shades come with a paper white (`mono_white`); set `mono_white = NA` for shades only. Multi
palettes use all of their colours unless you set `n_tones`.

```r
render_discs(discs_params(palette_mode = "mono", mono = "teal"))
render_discs(discs_params(palette_mode = "multi", multi = "bauhaus"))
```

### Floating blocks

<img src="man/figures/palettes_blocks.jpg" width="100%" alt="Floating blocks colour variations"/>

Top row: mono `crimson`, `cobalt`, `teal`. Bottom row: multi `cherry_frost`, `ocean`, `sorbet`.

Colours: any mono preset or hex code, or any multi palette (lists above). Multi palettes use all
of their colours unless you set `n_tones`. Distant blocks fade into a dark tint of the darkest
colour.

```r
render_blocks(blocks_params(palette_mode = "mono", mono = "cobalt"))
render_blocks(blocks_params(palette_mode = "multi", multi = "ocean"))
```

### Liquid neon

<img src="man/figures/palettes_liquid.jpg" width="100%" alt="Liquid neon colour variations"/>

The eight looping neon palettes, then mono `rose` and `cobalt`.

Palettes: `psychedelic` · `vapor` · `lava` · `toxic` · `oil_slick` · `candy` · `ice` · `dusk`. Any
multi palette from the shared list works too (it is mirrored so it loops). In mono mode the
shades run dark → light → dark.

```r
render_liquid(liquid_params(multi = "vapor"))
render_liquid(liquid_params(palette_mode = "mono", mono = "cobalt"))
```

### Number of tones

For shards, cubes, wires, discs and blocks, `n_tones` sets how many colour steps are used: fewer gives a
bold, poster-like look; more gives smoother shading.

```r
render_shards(shards_params(mono = "violet", n_tones = 4))
```

### Previewing colours before rendering

```r
list_palettes()                                    # all palette names, by style
preview_colours(SILK_PALETTES$sunset$ramp)         # show a silk palette as swatches
preview_colours(tone_palette("mono", "#E0457B", n = 6))   # the shades of your own colour
preview_colours(c("#0B3954", "#087E8B", "#FF5A5F"))      # your own multi colours
```

---

## Size, shape and resolution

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

## Signing your work

Every image carries a small two-line watermark in the bottom-right corner: **CodeArt** in bold,
with the project address **https://github.com/Sktbanerjee1/CodeArt** underneath, so people who
see your art can find the tool that made it.

### Rendering without the watermark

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

### Changing the text or the look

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

## Exploring: seeds, drafts and batches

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

## Style guides

Each table lists the settings that change the look the most. Try one change at a time.

### Pin-field: `pinfield_params()`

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

### Silk flow: `silk_params()`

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

### Crystal shards: `shards_params()`

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see above) | mono `"teal"` | multi `"desert"` |
| `n_tones` | Number of colour steps | `6` | `3`, `8` |
| `size` | Shard size, largest and smallest | `c(0.14, 0.012)` | `c(0.25, 0.03)` (chunky) |
| `n_layers` | Layers of shards | `6` | `3`, `8` |
| `cluster` | 0 = small shards scattered, 1 = in tight patches | `0.6` | `0.2`, `0.9` |
| `overlay` | Large shards on top of the detail | `0.12` | `0`, `0.3` |
| `alpha` | See-through-ness of the upper layers | `0.88` | `0.6`, `1` |
| `tone_random` | 0 = colours follow light/dark areas, 1 = random | `0.35` | `0`, `0.8` |
| `tone_gamma` | Above 1 = darker overall, below 1 = lighter | `1.25` | `0.8`, `1.6` |

### Iso cubes: `cubes_params()`

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see above) | mono `"steel_teal"` | mono `"amber"` |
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

### Wire flow: `wires_params()`

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see above); the darkest tone colours the surface under the wires | mono `"silver"` | multi `"ocean"`, mono `"amber"` |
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

### Split discs: `discs_params()`

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see above) | multi `"sorbet"` | multi `"bauhaus"`, mono `"teal"` |
| `n_tones` | Number of colours; `NULL` uses every colour of the palette | `NULL` | `3`, `6` |
| `rows` | Number of discs across the image height (more = smaller discs) | `7` | `4` (bold), `12` (busy) |
| `gap` | Space between discs (0 = touching) | `0.02` | `0`, `0.15` |
| `split_angles` | Directions the discs are cut along (degrees) | `c(45, 135)` | `c(0, 90)`, `c(0, 45, 90, 135)` |
| `angle` | Turn the whole grid (degrees) | `0` | `45`, `15` |
| `p_whole` | Chance a disc is one colour instead of two | `0.3` | `0` (always split), `1` (never) |
| `tone_random` | 0 = colours cluster into areas, 1 = random per piece | `0.75` | `0.2`, `1` |
| `thickness`, `half_lift` | How raised the paper is, and the extra height of one half | `0.08`, `0.4` | `0.04` (flat), `0.15` (deep) |
| `shadow_strength`, `light` | Shadow darkness and light direction `c(x, y, z)` | `0.45`, `c(-0.55, 0.6, 0.6)` | `0.7`, `c(0.6, 0.6, 0.6)` (light from the right) |
| `paper` | Paper texture | `0.03` | `0` (smooth), `0.06` |

### Floating blocks: `blocks_params()`

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see above) | multi `"cherry_frost"` | multi `"ocean"`, mono `"cobalt"` |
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

### Liquid neon: `liquid_params()`

| Setting | What it changes | Default | Try |
|---|---|---|---|
| `palette_mode`, `mono`, `multi` | Colours (see above) | multi `"psychedelic"` | `"vapor"`, `"lava"`, mono `"cobalt"` |
| `black` | Share of the image that is black with thin neon lines | `0.6` | `0.3` (full colour), `0.85` (mostly dark) |
| `scale` | Size of the shapes: higher = smaller and busier | `1.0` | `0.6` (big pools), `1.8` |
| `warp` | How strongly the liquid swirls into itself | `2.4` | `1` (gentle), `4` (wild) |
| `octaves` | Fine detail in the shapes (whole number) | `3` | `2` (smooth), `5` (intricate) |
| `stretch` | Below 1 drags the flow sideways, above 1 upward | `0.8` | `0.5`, `1.5` |
| `bands`, `band_shift` | Number of colour ribbons and colour jump between them | `3`, `0.3` | `6`, `0.1` (smooth) |
| `hue_cycles` | How many times the palette repeats across the image | `1` | `2`, `3` |
| `fill_edge`, `line_edge` | Ribbon width in coloured and in dark areas (0 = wide, 1 = hairline) | `0.3`, `0.9` | `0.1`, `0.95` |
| `gloss`, `glow` | Wet sheen and neon glow | `0.25`, `0.2` | `0` (flat), `0.5` |

---

## Tips for print and social media

- **Print at 300 dpi.** Set `W` to the printed width in inches (A4 = 8.27, A3 = 11.69,
  12×18 in poster = 12) and the `aspect` to match the paper.
- **Silk, cubes, discs and blocks for large prints:** raise `compute_px` (e.g. `4000`–`4800`) for crisper edges.
- **Pin-field for large prints:** raise `nx` (e.g. `400`) for finer pins; renders take longer.
- **Social media:** use the ready-made sizes above; upload the PNG as-is.
- **Dark backgrounds** look best on screens; for paper, try lighter palettes (`orchid`,
  `rose_gold`, `desert`, mono `slate`), raise `spot_floor` for cubes, or use Split discs with
  `sorbet` or `pastel`.
- **Keep your recipes.** Save the settings of every image you like in a script; the same
  settings and seed recreate the same picture.

---

## Troubleshooting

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

## Glossary

| Word | Meaning |
|---|---|
| **Seed** | A number that fixes the random choices; same seed = same picture. |
| **Aspect ratio** | The shape of the image, width:height (16:9 is wide, 9:16 is tall, 1:1 square). |
| **dpi** | Dots (pixels) per inch; 300 is standard for print, 72–150 is enough for screens. |
| **Palette** | A set of colours used together. |
| **Hex code** | A colour written as `#RRGGBB`, e.g. `#E0457B`; any colour picker shows it. |
| **Mono / multi** | Shades of one colour / several different colours. |
| **R colour name** | A colour R knows by name, e.g. `"tomato"` or `"steelblue"`; `colors()` lists all 657. |
| **Registered palette** | Your own colours saved under a name with `register_palette()`, usable in any style for the session. |
| **Render** | Calculating the image and saving it as a file. |
| **Clean** | The same image without the watermark (`clean = TRUE`). |

---

## For developers

<details>
<summary>Package layout, tests and adding a style</summary>

```
R/
  codeart-package.R   package doc + imports
  utils.R             aspect parsing, blur, colour-space helpers, params merge, file naming
  canvas.R            ragg device setup, render report
  watermark.R         watermark_params(), set_watermark(), drawing
  palettes.R          palette presets, tone_palette(), list/preview helpers
  custom_palettes.R   your own colours: custom_palette(), register_palette(), checks and file labels
  pinfield.R          pinfield_params(), render_pinfield()
  silk.R              silk_params(), render_silk()
  shards.R            shards_params(), render_shards()
  cubes.R             cubes_params(), render_cubes()
  wires.R             wires_params(), render_wires()
  discs.R             discs_params(), render_discs()
  blocks.R            blocks_params(), render_blocks()
  liquid.R            liquid_params(), render_liquid(), LIQUID_PALETTES
  variants.R          render_variants()
man/figures/          README images (1920 x 1080) and demo GIF, built from tools/readme_figures.R renders;
                      not included in the package build
tools/                readme_figures.R: renders every README image (not part of the package build)
tests/testthat/       parameter + tiny render tests
inst/examples/        gallery.R
inst/legacy/          the original standalone scripts (kept in the repository, not installed with the package)
```

Development loop:

```r
devtools::document()   # rebuild help pages and NAMESPACE
devtools::test()       # run the tests
devtools::install()    # install locally
```

**Adding a style:** write `<style>_params()` (style defaults combined with `common_defaults()`
via `merge_params()`) and `render_<style>()`, which calls `output_path()`, draws on
`open_canvas()`, then `draw_watermark()` and `report()`, and returns the file path invisibly.
Add tests (a tiny render in `tests/testthat/test-render.R`, or a file of its own such as
`test-discs.R`) and a section to this README.

Dependencies: [ambient](https://cran.r-project.org/package=ambient) (noise),
[deldir](https://cran.r-project.org/package=deldir) (Voronoi tiles),
[farver](https://cran.r-project.org/package=farver) (colour spaces),
[ragg](https://cran.r-project.org/package=ragg) (high-quality PNG output).

</details>

---

## Feedback and contributions

Found a bug, have an idea for a new style, or made something you'd like to share? Open an issue
at <https://github.com/Sktbanerjee1/CodeArt/issues>. Pull requests are welcome; please run
`devtools::test()` before sending one.

---

## License

The code is released under the MIT License © Saikat Bandyopadhyay. See `LICENSE`.

codeart places no restrictions on the images you create with it. A credit or a link back to this
repository is appreciated but not required; the default watermark does this for you.
