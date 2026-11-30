# Split discs: settings, palettes, geometry, rendering ---------------------------

disc_png_dims <- function(path) {
  con <- file(path, "rb"); on.exit(close(con))
  hdr <- readBin(con, "raw", 24)
  c(w = sum(as.integer(hdr[17:20]) * 256^(3:0)), h = sum(as.integer(hdr[21:24]) * 256^(3:0)))
}
disc_small <- list(W = 2, dpi = 60, out_dir = tempdir(), compute_px = 120)
layout_of  <- function(..., w = 200, h = 200, n_t = 4)
  codeart:::discs_layout(discs_params(...), w, h, n_t)

# ---- settings -------------------------------------------------------------------

test_that("discs_params has sensible defaults and accepts overrides", {
  p <- discs_params()
  expect_equal(p$palette_mode, "multi")
  expect_equal(p$multi, "sorbet")
  expect_null(p$n_tones)
  expect_equal(p$aspect, "3:2")
  expect_equal(discs_params(rows = 9)$rows, 9)
  expect_equal(discs_params(split_angles = c(0, 90))$split_angles, c(0, 90))
  expect_false(discs_params(watermark = list(enabled = FALSE))$watermark$enabled)
})

test_that("discs_params rejects typos and unnamed settings", {
  expect_error(discs_params(row = 5), "unknown parameter")
  expect_error(discs_params(5), "must be named")
})

test_that("impossible settings give plain-language errors", {
  chk <- function(...) codeart:::check_discs(discs_params(...))
  expect_true(chk())
  expect_error(chk(rows = 0), "rows must be a positive number")
  expect_error(chk(gap = 0.95), "gap must be between 0 and 0.9")
  expect_error(chk(p_whole = 1.5), "p_whole must be between 0 and 1")
  expect_error(chk(n_tones = 1), "n_tones must be NULL or at least 2")
  expect_error(chk(split_angles = numeric(0)), "split_angles")
  expect_error(chk(bevel = 0), "bevel must be greater than 0")
  expect_error(chk(thickness = -1), "thickness must be 0 or more")
  expect_error(chk(light = c(0, 0, -1)), "light must be")
  expect_error(chk(compute_px = 4), "compute_px must be at least 16")
  expect_error(chk(rows = 0, gap = 2), "rows.*; gap")              # all problems listed at once
})

# ---- palettes -------------------------------------------------------------------

test_that("the new multi palettes exist and are listed", {
  for (nm in c("sorbet", "bauhaus", "pastel")) {
    expect_true(nm %in% names(MULTI_PALETTES))
    expect_true(nm %in% list_palettes()$multi)
    expect_true(all(grepl("^#[0-9A-F]{6}$", MULTI_PALETTES[[nm]])))
  }
})

test_that("multi palettes keep their own colours by default", {
  pal <- codeart:::discs_palette(discs_params(multi = "sorbet"))
  expect_length(pal, length(MULTI_PALETTES$sorbet))
  got  <- farver::decode_colour(pal)
  want <- farver::decode_colour(MULTI_PALETTES$sorbet)
  want <- want[order(farver::decode_colour(MULTI_PALETTES$sorbet, to = "lab")[, 1]), ]
  expect_lte(max(abs(got - want)), 2)                         # same colours, dark -> light
  expect_length(codeart:::discs_palette(discs_params(multi = "bauhaus")), 5)
  expect_length(codeart:::discs_palette(discs_params(multi = "bauhaus", n_tones = 3)), 3)
})

test_that("mono palettes are shades plus the paper colour", {
  pal <- codeart:::discs_palette(discs_params(palette_mode = "mono", mono = "teal"))
  expect_length(pal, 4)
  expect_equal(toupper(pal[4]), "#F3F0EA")
  L <- farver::decode_colour(pal[1:3], to = "lab")[, 1]
  expect_true(all(diff(L) > 0))
  expect_length(codeart:::discs_palette(discs_params(palette_mode = "mono", n_tones = 6)), 6)
  only <- codeart:::discs_palette(discs_params(palette_mode = "mono", mono_white = NA))
  expect_length(only, 4)
  expect_false("#F3F0EA" %in% toupper(only))
  expect_equal(toupper(codeart:::discs_palette(
    discs_params(palette_mode = "mono", mono_white = "white"))[4]), "#FFFFFF")
})

# ---- geometry -------------------------------------------------------------------

test_that("layout matrices have the raster size and valid values", {
  L <- layout_of(w = 150, h = 100)
  for (nm in c("tA", "tB", "side", "aD", "tBg", "tBn", "wb", "H"))
    expect_equal(dim(L[[nm]]), c(100L, 150L), info = nm)
  for (nm in c("tA", "tB", "tBg", "tBn")) expect_true(all(L[[nm]] %in% 1:4), info = nm)
  for (nm in c("side", "aD")) expect_true(all(L[[nm]] >= 0 & L[[nm]] <= 1), info = nm)
  expect_true(all(L$wb >= 0 & L$wb <= 0.5))
  expect_gt(L$n_discs, 0)
})

test_that("disc coverage matches circle area", {
  # 4 rows in a square image = exactly 4 x 4 grid steps; coverage = pi r^2
  expect_equal(mean(layout_of(rows = 4, gap = 0, w = 400, h = 400)$aD), pi/4, tolerance = 0.01)
  expect_equal(mean(layout_of(rows = 4, gap = 0.5, w = 400, h = 400)$aD), pi/16, tolerance = 0.01)
  expect_equal(mean(layout_of(rows = 4, gap = 0, angle = 30, w = 400, h = 400)$aD), pi/4, tolerance = 0.03)
})

test_that("p_whole controls one-colour vs two-colour discs", {
  expect_true(all(layout_of(p_whole = 1)$tA == layout_of(p_whole = 1)$tB))
  L0 <- layout_of(p_whole = 0)
  expect_true(all(L0$tA != L0$tB))
})

test_that("cut direction follows split_angles", {
  # horizontal cuts (angle 0): along a pixel row the half never changes,
  # down a pixel column it does
  L <- layout_of(rows = 2, gap = 0.2, split_angles = 0, p_whole = 0, w = 200, h = 200)
  solid <- L$aD == 1 & (L$side == 0 | L$side == 1)
  mixed <- function(i, by_row) {
    s <- if (by_row) L$side[i, solid[i, ]] else L$side[solid[, i], i]
    length(unique(s)) > 1
  }
  expect_false(any(sapply(1:200, mixed, by_row = TRUE)))
  expect_true(any(sapply(1:200, mixed, by_row = FALSE)))
  # vertical cuts (angle 90): the other way round
  L <- layout_of(rows = 2, gap = 0.2, split_angles = 90, p_whole = 0, w = 200, h = 200)
  solid <- L$aD == 1 & (L$side == 0 | L$side == 1)
  expect_true(any(sapply(1:200, mixed, by_row = TRUE)))
  expect_false(any(sapply(1:200, mixed, by_row = FALSE)))
})

test_that("heights stay between 0 and the raised-half top", {
  P <- discs_params(rows = 5)
  L <- codeart:::discs_layout(P, 200, 200, 4)
  top <- P$thickness*(P$bg_relief + 1 + P$half_lift)/P$rows
  expect_gte(min(L$H), 0)
  expect_lte(max(L$H), top + 1e-12)
  expect_gt(max(L$H), 0.9*P$thickness*(P$bg_relief + 1)/P$rows)
  expect_true(all(layout_of(thickness = 0)$H == 0))
})

test_that("layout is reproducible for a seed and changes with it", {
  expect_identical(layout_of(seed = 5), layout_of(seed = 5))
  expect_false(identical(layout_of(seed = 5)$tA, layout_of(seed = 6)$tA))
})

# ---- watermark ------------------------------------------------------------------

test_that("watermark turns dark on light images only", {
  light <- array(0.9, c(40, 60, 3)); dark <- array(0.1, c(40, 60, 3))
  wm <- watermark_params()
  expect_equal(codeart:::discs_watermark(wm, light)$colour, "#1E1E1E")
  expect_equal(codeart:::discs_watermark(wm, dark)$colour, "#FFFFFF")
  expect_equal(codeart:::discs_watermark(watermark_params(colour = "#FF0000"), light)$colour, "#FF0000")
  expect_equal(codeart:::discs_watermark(watermark_params(position = "top-left"), light)$colour, "#1E1E1E")
  mid <- array(0.6, c(40, 60, 3))                     # mid-tone (e.g. mustard/coral): dark reads better
  expect_equal(codeart:::discs_watermark(wm, mid)$colour, "#1E1E1E")
  deep <- array(0.3, c(40, 60, 3))                    # deep tones keep white text
  expect_equal(codeart:::discs_watermark(wm, deep)$colour, "#FFFFFF")
  expect_true(codeart:::discs_watermark(watermark_params(enabled = FALSE), light)$colour == "#FFFFFF")
})

# ---- rendering ------------------------------------------------------------------

test_that("discs render in both palette modes with the expected names and size", {
  f <- suppressMessages(render_discs(do.call(discs_params, disc_small)))
  expect_true(file.exists(f))
  expect_equal(basename(f), "split_discs_sorbet_3x2.png")
  d <- disc_png_dims(f)
  expect_equal(unname(d[["w"]]), 120)
  expect_lt(abs(d[["h"]] - 80), 1.01)
  f <- suppressMessages(render_discs(do.call(discs_params, c(disc_small, list(palette_mode = "mono")))))
  expect_equal(basename(f), "split_discs_mono-crimson_3x2.png")
})

test_that("clean, portrait, rotated and unusual settings render", {
  f <- suppressMessages(render_discs(do.call(discs_params, disc_small), clean = TRUE))
  expect_match(f, "_clean\\.png$")
  p <- do.call(discs_params, c(disc_small, list(aspect = "9:16", multi = "pastel", angle = 45,
                                                split_angles = c(0, 90))))
  d <- disc_png_dims(suppressMessages(render_discs(p)))
  expect_gt(d[["h"]], d[["w"]])
  for (extra in list(list(rows = 0.6), list(rows = 30), list(thickness = 0),
                     list(light = c(0, 0, 1)), list(multi = "ocean", gap = 0.3),
                     list(palette_mode = "mono", mono = "#2266AA", mono_white = NA))) {
    p <- do.call(discs_params, c(disc_small, extra))
    expect_true(file.exists(suppressMessages(render_discs(p))), info = paste(names(extra), collapse = ","))
  }
})

test_that("render_discs stops on bad settings before writing anything", {
  out <- file.path(tempdir(), "discs-bad")
  expect_error(render_discs(discs_params(rows = -1, out_dir = out)), "rows must be")
  expect_false(dir.exists(out))
})

test_that("render_variants works with render_discs", {
  p <- do.call(discs_params, c(disc_small, list(compute_px = 60)))
  f <- suppressMessages(render_variants(render_discs, p, multi = c("sorbet", "bauhaus"), seed = 1:2))
  expect_length(unique(f), 4)
  expect_true(all(file.exists(f)))
})
