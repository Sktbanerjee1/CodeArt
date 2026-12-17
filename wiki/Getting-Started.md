From zero to your first artwork in a few minutes. You do not need to know R.

## Install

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

### Other ways to install

- **From a downloaded copy:** on <https://github.com/Sktbanerjee1/CodeArt> click
  **Code → Download ZIP**, unzip it, then run
  `remotes::install_local("path/to/the/unzipped/folder")`.
- **With Git:** `git clone https://github.com/Sktbanerjee1/CodeArt.git`, then
  `remotes::install_local("CodeArt")`.

**3. Load it** at the start of every session:

```r
library(codeart)
```

> **Tip:** In RStudio, use *File → New File → R Script* to keep your recipes in a file. Put the
> cursor on a line and press **Ctrl+Enter** (Windows/Linux) or **Cmd+Enter** (Mac) to run it.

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

[Home](Home) · [Colours and palettes](Colours-and-Palettes) →
