### Package layout, tests and adding a style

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
wiki/                 the pages of this wiki (published to the GitHub wiki, see below)
man/figures/          README and wiki images (1920 x 1080) and demo GIF, built from tools/readme_figures.R renders;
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
`test-discs.R`) and a page in this wiki (`wiki/Style-<Name>.md`, plus links in `Home.md`, `_Sidebar.md` and the README styles table).

Dependencies: [ambient](https://cran.r-project.org/package=ambient) (noise),
[deldir](https://cran.r-project.org/package=deldir) (Voronoi tiles),
[farver](https://cran.r-project.org/package=farver) (colour spaces),
[ragg](https://cran.r-project.org/package=ragg) (high-quality PNG output).

## Updating this wiki

The wiki pages are kept in the main repository, in the `wiki/` folder, so they are reviewed and
versioned with the code (the folder is not part of the package build). GitHub shows them from a
separate wiki repository. To publish changes:

```bash
# once: create any first page on the Wiki tab, then clone the wiki next to the project
git clone git@github.com:Sktbanerjee1/CodeArt.wiki.git ../CodeArt.wiki

# every time
cp wiki/*.md ../CodeArt.wiki/
cd ../CodeArt.wiki
git add -A && git commit -m "Update wiki" && git push
```

Images in the wiki load from `man/figures/` on the `main` branch, so new README figures appear
in the wiki once they are merged.

---

← [Glossary](Glossary) · [Home](Home)
