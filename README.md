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

<p align="center"><b>📖 Full guide: <a href="https://github.com/Sktbanerjee1/CodeArt/wiki">the codeart wiki</a></b></p>

---

## The styles

Click a picture to open the style's guide in the wiki: palettes, examples and the settings that matter.

| | Style | What it looks like | Made with |
|---|---|---|---|
| [<img src="man/figures/hero_pinfield.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Pin-field) | **[Pin-field](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Pin-field)** | A landscape built from thousands of thin glowing pins, seen from above at an angle, like a coral reef or a city of light | `render_pinfield()` |
| [<img src="man/figures/hero_silk.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Silk-flow) | **[Silk flow](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Silk-flow)** | Soft ribbons of colour folding over each other, with crisp edges, glow and film grain | `render_silk()` |
| [<img src="man/figures/hero_shards.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Crystal-shards) | **[Crystal shards](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Crystal-shards)** | Layers of flat polygonal shards, from large to tiny, clustering into light and dark areas | `render_shards()` |
| [<img src="man/figures/hero_cubes.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Iso-cubes) | **[Iso cubes](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Iso-cubes)** | A wall of glossy rounded blocks under a spotlight, with soft highlights on their edges | `render_cubes()` |
| [<img src="man/figures/hero_wires.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Wire-flow) | **[Wire flow](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Wire-flow)** | Hundreds of fine glossy wires flowing like combed hair over smooth hills, under a dark sky | `render_wires()` |
| [<img src="man/figures/hero_discs.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Split-discs) | **[Split discs](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Split-discs)** | Raised paper discs on a grid, each cut in two and coloured like cut-paper craft, with soft shadows | `render_discs()` |
| [<img src="man/figures/hero_blocks.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Floating-blocks) | **[Floating blocks](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Floating-blocks)** | A swarm of matte blocks hanging in space, seen from below, lit from above, casting soft shadows on each other | `render_blocks()` |
| [<img src="man/figures/hero_liquid.jpg" width="220"/>](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Liquid-neon) | **[Liquid neon](https://github.com/Sktbanerjee1/CodeArt/wiki/Style-Liquid-neon)** | Swirling neon inks marbled on black: glowing ribbons, black gaps and a wet sheen | `render_liquid()` |

## Install

You need R and RStudio (both free); [Getting started](https://github.com/Sktbanerjee1/CodeArt/wiki/Getting-Started) walks you through it.
Then, in the RStudio console:

```r
install.packages("remotes")
remotes::install_github("Sktbanerjee1/CodeArt")
```

## Your first artwork

```r
library(codeart)
render_silk()                                                     # saved in your working folder
render_silk(silk_params(palette = "ocean", aspect = "4:5", out_dir = "my-art"))
render_discs(discs_params(palette_mode = "mono", mono = "tomato"), clean = TRUE)   # no watermark
```

Every style has a settings function (`silk_params()`, `discs_params()`, ...); write only the
settings you want to change. [How a recipe works →](https://github.com/Sktbanerjee1/CodeArt/wiki/Getting-Started#how-a-recipe-works)

## Your own colours

Every style takes any colours you like, as hex codes or R colour names:

```r
render_cubes(cubes_params(palette_mode = "multi", multi = c("#0B3954", "#087E8B", "#FF5A5F")))
render_pinfield(pinfield_params(palette_mode = "mono", mono = "#2EC4B6"))
```

[Your own colours →](https://github.com/Sktbanerjee1/CodeArt/wiki/Your-Own-Colours)

## Learn more in the wiki

| Page | What's in it |
|---|---|
| [Getting started](https://github.com/Sktbanerjee1/CodeArt/wiki/Getting-Started) | install R, RStudio and codeart; your first artwork; how a recipe works |
| [Colours and palettes](https://github.com/Sktbanerjee1/CodeArt/wiki/Colours-and-Palettes) | mono and multi modes, every palette name, number of tones, previewing colours |
| [Your own colours](https://github.com/Sktbanerjee1/CodeArt/wiki/Your-Own-Colours) | any hex code or colour name, naming and registering your palettes |
| [Size, shape and resolution](https://github.com/Sktbanerjee1/CodeArt/wiki/Size-Shape-and-Resolution) | aspect ratios, print and social-media sizes, sharper large prints |
| [Watermark](https://github.com/Sktbanerjee1/CodeArt/wiki/Watermark) | rendering without it, changing its text and look |
| [Seeds, drafts and batches](https://github.com/Sktbanerjee1/CodeArt/wiki/Seeds-Drafts-and-Batches) | exploring compositions, quick drafts, rendering many variants |
| [Print and social media](https://github.com/Sktbanerjee1/CodeArt/wiki/Print-and-Social-Media) | practical tips for paper and screens |
| [Troubleshooting](https://github.com/Sktbanerjee1/CodeArt/wiki/Troubleshooting) | common messages and what to do |
| [Glossary](https://github.com/Sktbanerjee1/CodeArt/wiki/Glossary) | the few technical words used here |
| [For developers](https://github.com/Sktbanerjee1/CodeArt/wiki/For-Developers) | package layout, tests, adding a style, README images, this wiki |

What changed in each version: [NEWS.md](NEWS.md).

## Feedback and contributions

Found a bug, have an idea for a new style, or made something you'd like to share? Open an issue
at <https://github.com/Sktbanerjee1/CodeArt/issues>. Pull requests are welcome; please run
`devtools::test()` before sending one.

## License

The code is released under the MIT License © Saikat Bandyopadhyay. See [`LICENSE`](LICENSE).

codeart places no restrictions on the images you create with it. A credit or a link back to the
repository is appreciated but not required; the default watermark does this for you.
