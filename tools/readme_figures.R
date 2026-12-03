# ===== README figures =====
# Renders every image the README uses, at 1920 x 1080 px (16:9) with the current
# watermark, into renders/readme/. Run from the project folder:
#   source("tools/readme_figures.R")
# To render only some styles, set them first, e.g.
#   readme_styles <- "discs"; source("tools/readme_figures.R")
# The thumbnails, palette sheets and the animated GIF in man/figures/ are then
# built from these files. Takes 15-30 minutes for all styles; progress is printed per image.

if (requireNamespace("devtools", quietly = TRUE) && file.exists("DESCRIPTION")) {
  devtools::load_all(".", quiet = TRUE)
} else {
  library(codeart)
}

out  <- file.path("renders", "readme")
base <- list(aspect = "16:9", W = 6.4, dpi = 300, out_dir = out)  # 1920 x 1080 px

want <- function(style) !exists("readme_styles") || style %in% readme_styles

job <- function(render_fun, params_fun, file, ...) {
  p <- do.call(params_fun, c(base, list(out = file), list(...)))
  t0 <- Sys.time()
  render_fun(p)
  message(sprintf("  %-28s %5.1f s", file, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
}

if (want("pinfield")) {
message("Pin-field")
for (pl in c("chromatic", "aurora", "ember"))
  job(render_pinfield, pinfield_params, sprintf("pinfield_%s.png", pl), palette = pl)
}

if (want("silk")) {
message("Silk flow")
for (pl in names(SILK_PALETTES))
  job(render_silk, silk_params, sprintf("silk_%s.png", pl), palette = pl, compute_px = 1920)
}

mono_multi <- function(render_fun, params_fun, prefix, mono, multi, ...) {
  for (m in mono)  job(render_fun, params_fun, sprintf("%s_mono-%s.png", prefix, m),
                       palette_mode = "mono", mono = m, ...)
  for (m in multi) job(render_fun, params_fun, sprintf("%s_multi-%s.png", prefix, m),
                       palette_mode = "multi", multi = m, ...)
}

if (want("shards")) {
message("Crystal shards")
mono_multi(render_shards, shards_params, "shards",
           mono = c("teal", "cobalt", "crimson"), multi = c("tropical", "sunset", "berry"))
}

if (want("cubes")) {
message("Iso cubes")
mono_multi(render_cubes, cubes_params, "cubes",
           mono = c("steel_teal", "violet", "amber"), multi = c("sunset", "ocean", "neon"),
           compute_px = 1920)
}

if (want("wires")) {
message("Wire flow")
mono_multi(render_wires, wires_params, "wires",
           mono = c("silver", "amber", "violet"), multi = c("ocean", "neon", "sunset"))
}

if (want("discs")) {
message("Split discs")
mono_multi(render_discs, discs_params, "discs",
           mono = c("crimson", "teal", "cobalt"), multi = c("sorbet", "bauhaus", "pastel"),
           compute_px = 1920)
}

if (want("liquid")) {
message("Liquid neon")
for (pl in names(LIQUID_PALETTES))
  job(render_liquid, liquid_params, sprintf("liquid_multi-%s.png", pl), multi = pl, compute_px = 1920)
for (m in c("rose", "cobalt"))
  job(render_liquid, liquid_params, sprintf("liquid_mono-%s.png", m),
      palette_mode = "mono", mono = m, compute_px = 1920)
}

if (want("blocks")) {
message("Floating blocks")
mono_multi(render_blocks, blocks_params, "blocks",
           mono = c("crimson", "cobalt", "teal"), multi = c("cherry_frost", "ocean", "sorbet"),
           compute_px = 1920, smap_px = 2000)
}

message("Done: ", length(list.files(out, pattern = "\\.png$")), " images in ", normalizePath(out))
