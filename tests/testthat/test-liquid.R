# Liquid neon: settings, palettes, field, rendering -------------------------------

liq_png_dims <- function(path) {
  con <- file(path, "rb"); on.exit(close(con))
  hdr <- readBin(con, "raw", 24)
  c(w = sum(as.integer(hdr[17:20]) * 256^(3:0)), h = sum(as.integer(hdr[21:24]) * 256^(3:0)))
}
liq_small <- list(W = 2, dpi = 60, out_dir = tempdir(), compute_px = 80)
field_of  <- function(..., w = 120, h = 90) codeart:::liquid_field(liquid_params(...), w, h)

# ---- settings -------------------------------------------------------------------

test_that("liquid_params has sensible defaults and accepts overrides", {
  p <- liquid_params()
  expect_equal(p$palette_mode, "multi")
  expect_equal(p$multi, "psychedelic")
  expect_equal(p$aspect, "4:3")
  expect_equal(liquid_params(black = 0.3)$black, 0.3)
  expect_false(liquid_params(watermark = list(enabled = FALSE))$watermark$enabled)
})

test_that("liquid_params rejects typos and unnamed settings", {
  expect_error(liquid_params(blak = 0.3), "unknown parameter")
  expect_error(liquid_params(0.3), "must be named")
})

test_that("impossible settings give plain-language errors", {
  chk <- function(...) codeart:::check_liquid(liquid_params(...))
  expect_true(chk())
  expect_error(chk(scale = 0), "scale must be greater than 0")
  expect_error(chk(bands = -1), "bands must be greater than 0")
  expect_error(chk(warp = -1), "warp must be 0 or more")
  expect_error(chk(black = 1.5), "black must be between 0 and 1")
  expect_error(chk(line_edge = -0.1), "line_edge must be between 0 and 1")
  expect_error(chk(octaves = 2.5), "octaves must be a whole number")
  expect_error(chk(octaves = 12), "octaves must be a whole number")
  expect_error(chk(n_tones = 1), "n_tones must be at least 2")
  expect_error(chk(compute_px = 4), "compute_px must be at least 16")
  expect_error(chk(multi = "nope"), "multi must be one of: psychedelic")
  expect_error(chk(palette_mode = "rainbow"), "palette_mode must be")
  expect_error(chk(scale = 0, black = 2), "scale.*; black")          # all problems listed
})

# ---- palettes -------------------------------------------------------------------

test_that("liquid palettes are valid and listed", {
  expect_length(LIQUID_PALETTES, 8)
  for (nm in names(LIQUID_PALETTES))
    expect_true(all(grepl("^#[0-9A-F]{6}$", LIQUID_PALETTES[[nm]])), info = nm)
  expect_setequal(list_palettes()$liquid, names(LIQUID_PALETTES))
})

test_that("colour sets loop: own palettes as they are, mono and shared palettes mirrored", {
  cl <- function(...) codeart:::liquid_colours(liquid_params(...))
  expect_equal(cl(), LIQUID_PALETTES$psychedelic)
  m <- cl(palette_mode = "mono", mono = "cobalt", n_tones = 6)
  expect_length(m, 10)                                              # 6 up, 4 back down
  L <- farver::decode_colour(m, to = "lab")[, 1]
  expect_true(all(diff(L[1:6]) > 0)); expect_true(all(diff(L[6:10]) < 0))
  expect_length(cl(multi = "ocean"), 2*length(MULTI_PALETTES$ocean) - 2)
})

test_that("the colour ramp closes on itself without a seam", {
  r <- codeart:::liquid_ramp(liquid_params(), n = 256)
  expect_equal(dim(r), c(256L, 3L))
  expect_true(all(r >= 0 & r <= 1))
  step <- max(abs(diff(r)))                                         # largest step inside the ramp
  expect_lte(max(abs(r[256, ] - r[1, ])), 2*step)                   # wrap-around step is no bigger
})

# ---- field ----------------------------------------------------------------------

test_that("noise is centred with a fixed spread", {
  v <- codeart:::liquid_noise(seq(0, 5, length.out = 2000), seq(0, 3, length.out = 2000), 3, 3)
  expect_equal(mean(v), 0, tolerance = 1e-10)
  expect_equal(stats::sd(v), 0.22, tolerance = 1e-10)
  expect_true(all(codeart:::liquid_noise(rep(1, 10), rep(1, 10), 3, 3) == 0))   # flat input: no NaN
})

test_that("field values stay in range and have the raster size", {
  Fl <- field_of()
  expect_length(Fl$pos, 120*90); expect_length(Fl$bright, 120*90)
  expect_true(all(Fl$pos >= 0 & Fl$pos < 1))
  expect_true(all(Fl$bright >= 0 & Fl$bright <= 1))
})

test_that("black sets the share of dark, thin-line areas exactly", {
  for (b in c(0.2, 0.6, 0.85)) expect_equal(field_of(black = b)$black_share, b, tolerance = 0.01)
  expect_gt(mean(field_of(black = 0.2)$bright), mean(field_of(black = 0.8)$bright))
})

test_that("ribbon width follows fill_edge", {
  expect_gt(mean(field_of(fill_edge = 0.1, black = 0)$bright), mean(field_of(fill_edge = 0.6, black = 0)$bright))
})

test_that("every part of the palette is used about equally", {
  pos <- field_of(band_shift = 0, w = 200, h = 150)$pos
  share <- tabulate(1 + floor(pos*4), 4)/length(pos)
  expect_true(all(share > 0.12 & share < 0.38))
})

test_that("the field is reproducible for a seed and changes with it", {
  expect_identical(field_of(seed = 4), field_of(seed = 4))
  expect_false(identical(field_of(seed = 4)$pos, field_of(seed = 5)$pos))
})

# ---- rendering ------------------------------------------------------------------

test_that("liquid renders in both palette modes with the expected names and size", {
  f <- suppressMessages(render_liquid(do.call(liquid_params, liq_small)))
  expect_true(file.exists(f))
  expect_equal(basename(f), "liquid_neon_psychedelic_4x3.png")
  d <- liq_png_dims(f)
  expect_equal(unname(d[["w"]]), 120)
  expect_lt(abs(d[["h"]] - 90), 1.01)
  f <- suppressMessages(render_liquid(do.call(liquid_params, c(liq_small, list(palette_mode = "mono")))))
  expect_equal(basename(f), "liquid_neon_mono-rose_4x3.png")
  f <- suppressMessages(render_liquid(do.call(liquid_params, c(liq_small, list(multi = "ocean")))))
  expect_equal(basename(f), "liquid_neon_ocean_4x3.png")
})

test_that("clean, portrait and unusual settings render", {
  f <- suppressMessages(render_liquid(do.call(liquid_params, liq_small), clean = TRUE))
  expect_match(f, "_clean\\.png$")
  d <- liq_png_dims(suppressMessages(render_liquid(do.call(liquid_params, c(liq_small, list(aspect = "9:16"))))))
  expect_gt(d[["h"]], d[["w"]])
  for (extra in list(list(octaves = 1), list(warp = 0), list(black = 0), list(black = 1),
                     list(glow = 0, gloss = 0), list(stretch = 2, bands = 10),
                     list(multi = "lava", hue_cycles = 3), list(palette_mode = "mono", mono = "#22AA66"))) {
    p <- do.call(liquid_params, c(liq_small, extra))
    expect_true(file.exists(suppressMessages(render_liquid(p))), info = paste(names(extra), collapse = ","))
  }
})

test_that("render_liquid stops on bad settings before writing anything", {
  out <- file.path(tempdir(), "liquid-bad")
  expect_error(render_liquid(liquid_params(multi = "nope", out_dir = out)), "multi must be one of")
  expect_false(dir.exists(out))
})

test_that("render_variants works with render_liquid", {
  p <- do.call(liquid_params, c(liq_small, list(compute_px = 48)))
  f <- suppressMessages(render_variants(render_liquid, p, multi = c("vapor", "lava"), seed = 1:2))
  expect_length(unique(f), 4)
  expect_true(all(file.exists(f)))
})
