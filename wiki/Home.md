<p align="center">
  <img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/codeart_demo.gif" width="100%" alt="Typing one line of R per style and the artwork it renders"/>
</p>

**codeart** turns mathematical noise, light and geometry into high-resolution artworks with R. You do
not need to be a programmer: every artwork is made by changing a handful of plain settings, such as
colours, size and shape, and running one line. The same settings always give the same picture.

## Start here

1. [Getting started](Getting-Started): install everything and make your first artwork.
2. Pick a style below and open its page: a quick start, its palettes and the settings that matter.
3. Make it yours with [your own colours](Your-Own-Colours) and the right [size and shape](Size-Shape-and-Resolution).

```r
remotes::install_github("Sktbanerjee1/CodeArt")
library(codeart)
render_liquid()
```

## The styles

Click a picture to open the style's page.

| | Style | What it looks like | Made with |
|---|---|---|---|
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_pinfield.jpg" width="220"/>](Style-Pin-field) | **[Pin-field](Style-Pin-field)** | A landscape built from thousands of thin glowing pins, seen from above at an angle, like a coral reef or a city of light | `render_pinfield()` |
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_silk.jpg" width="220"/>](Style-Silk-flow) | **[Silk flow](Style-Silk-flow)** | Soft ribbons of colour folding over each other, with crisp edges, glow and film grain | `render_silk()` |
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_shards.jpg" width="220"/>](Style-Crystal-shards) | **[Crystal shards](Style-Crystal-shards)** | Layers of flat polygonal shards, from large to tiny, clustering into light and dark areas | `render_shards()` |
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_cubes.jpg" width="220"/>](Style-Iso-cubes) | **[Iso cubes](Style-Iso-cubes)** | A wall of glossy rounded blocks under a spotlight, with soft highlights on their edges | `render_cubes()` |
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_wires.jpg" width="220"/>](Style-Wire-flow) | **[Wire flow](Style-Wire-flow)** | Hundreds of fine glossy wires flowing like combed hair over smooth hills, under a dark sky | `render_wires()` |
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_discs.jpg" width="220"/>](Style-Split-discs) | **[Split discs](Style-Split-discs)** | Raised paper discs on a grid, each cut in two and coloured like cut-paper craft, with soft shadows | `render_discs()` |
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_blocks.jpg" width="220"/>](Style-Floating-blocks) | **[Floating blocks](Style-Floating-blocks)** | A swarm of matte blocks hanging in space, seen from below, lit from above, casting soft shadows on each other | `render_blocks()` |
| [<img src="https://raw.githubusercontent.com/Sktbanerjee1/CodeArt/main/man/figures/hero_liquid.jpg" width="220"/>](Style-Liquid-neon) | **[Liquid neon](Style-Liquid-neon)** | Swirling neon inks marbled on black: glowing ribbons, black gaps and a wet sheen | `render_liquid()` |

## Guides

| Page | What's in it |
|---|---|
| [Getting started](Getting-Started) | install R, RStudio and codeart; your first artwork; how a recipe works |
| [Colours and palettes](Colours-and-Palettes) | mono and multi modes, every palette name, number of tones, previewing colours |
| [Your own colours](Your-Own-Colours) | any hex code or colour name, naming and registering your palettes |
| [Size, shape and resolution](Size-Shape-and-Resolution) | aspect ratios, print and social-media sizes, sharper large prints |
| [Watermark](Watermark) | rendering without it, changing its text and look |
| [Seeds, drafts and batches](Seeds-Drafts-and-Batches) | exploring compositions, quick drafts, rendering many variants |
| [Print and social media](Print-and-Social-Media) | practical tips for paper and screens |
| [Troubleshooting](Troubleshooting) | common messages and what to do |
| [Glossary](Glossary) | the few technical words used here |
| [For developers](For-Developers) | package layout, tests, adding a style, README images, this wiki |

What changed in each version: [NEWS.md](https://github.com/Sktbanerjee1/CodeArt/blob/main/NEWS.md).

## Feedback and contributions

Found a bug, have an idea for a new style, or made something you'd like to share? Open an issue
at <https://github.com/Sktbanerjee1/CodeArt/issues>. Pull requests are welcome; please run
`devtools::test()` before sending one.

## License

The code is released under the MIT License © Saikat Bandyopadhyay. See [`LICENSE`](https://github.com/Sktbanerjee1/CodeArt/blob/main/LICENSE).

codeart places no restrictions on the images you create with it. A credit or a link back to the
repository is appreciated but not required; the default watermark does this for you.
