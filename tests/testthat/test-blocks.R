# Floating blocks: settings, palettes, geometry, shadows, rendering ---------------

blk_png_dims <- function(path) {
  con <- file(path, "rb"); on.exit(close(con))
  hdr <- readBin(con, "raw", 24)
  c(w = sum(as.integer(hdr[17:20]) * 256^(3:0)), h = sum(as.integer(hdr[21:24]) * 256^(3:0)))
}
blk_small <- list(W = 2, dpi = 60, out_dir = tempdir(), compute_px = 80, smap_px = 128)
tf20 <- tan(20*pi/180)
ray1 <- function(C, hs, R, n = 41)                     # square n x n view, 40 degree lens
  codeart:::blocks_raycast(C, hs, R,
                           rep(((seq_len(n) - 0.5)/n*2 - 1)*tf20, each = n),
                           rep((1 - (seq_len(n) - 0.5)/n*2)*tf20, times = n), n, n, tf20, 1)
at <- function(r, c, n = 41) r + (c - 1)*n             # pixel index (row, column)

# ---- settings -------------------------------------------------------------------

test_that("blocks_params has sensible defaults and accepts overrides", {
  p <- blocks_params()
  expect_equal(p$palette_mode, "multi")
  expect_equal(p$multi, "cherry_frost")
  expect_null(p$n_tones)
  expect_equal(p$aspect, "3:4")
  expect_equal(blocks_params(spacing = 2)$spacing, 2)
  expect_false(blocks_params(watermark = list(enabled = FALSE))$watermark$enabled)
})

test_that("blocks_params rejects typos and unnamed settings", {
  expect_error(blocks_params(spacng = 2), "unknown parameter")
  expect_error(blocks_params(2), "must be named")
})

test_that("impossible settings give plain-language errors", {
  chk <- function(...) codeart:::check_blocks(blocks_params(...))
  expect_true(chk())
  expect_error(chk(spacing = 0), "spacing must be greater than 0")
  expect_error(chk(density = 0), "density must be above 0")
  expect_error(chk(density = 1.2), "density must be above 0")
  expect_error(chk(jitter = -1), "jitter must be 0 or more")
  expect_error(chk(size_jitter = 1), "size_jitter must be between 0 and 1")
  expect_error(chk(fov = 180), "fov must be between")
  expect_error(chk(near = 0), "near must be greater than 0")
  expect_error(chk(near = 20, far = 10), "far must be greater than near")
  expect_error(chk(light = c(0, 0, 0)), "light must be")
  expect_error(chk(n_tones = 1), "n_tones must be NULL or at least 2")
  expect_error(chk(shadow_soft = -0.1), "shadow_soft must be 0 or more")
  expect_error(chk(light_size = 60), "light_size must be between 0 and 45")
  expect_error(chk(bounce = -1), "bounce must be 0 or more")
  expect_error(chk(gloss = -1), "gloss must be 0 or more")
  expect_error(chk(occlusion = 2), "occlusion must be between 0 and 1")
  expect_error(chk(exposure = 0), "exposure must be greater than 0")
  expect_error(chk(compute_px = 8), "compute_px must be at least 16")
  expect_error(chk(smap_px = 10), "smap_px must be at least 64")
  expect_error(chk(pitch = "up"), "pitch must be a number")
  expect_error(chk(spacing = 0, near = -1), "spacing.*; near")       # all problems listed
})

# ---- palettes -------------------------------------------------------------------

test_that("cherry_frost exists and is used whole by default", {
  expect_true("cherry_frost" %in% names(MULTI_PALETTES))
  expect_true("cherry_frost" %in% list_palettes()$multi)
  expect_length(codeart:::blocks_palette(blocks_params()), length(MULTI_PALETTES$cherry_frost))
  expect_length(codeart:::blocks_palette(blocks_params(n_tones = 3)), 3)
  mono <- codeart:::blocks_palette(blocks_params(palette_mode = "mono", mono = "cobalt"))
  expect_length(mono, 5)
  expect_true(all(diff(farver::decode_colour(mono, to = "lab")[, 1]) > 0))
})

# ---- geometry -------------------------------------------------------------------

test_that("block rotation is a proper rotation and the default view is from below", {
  R <- codeart:::blocks_rotation(45, 30, 0)
  expect_equal(crossprod(R), diag(3), tolerance = 1e-12)
  expect_equal(det(R), 1, tolerance = 1e-12)
  expect_equal(codeart:::blocks_rotation(0, 0, 0), diag(3))
  # faces turned toward the camera (normal z < 0): one underside, two sides above it
  n <- cbind(R, -R); n <- n[, n[3, ] < 0]
  expect_equal(ncol(n), 3)
  expect_equal(sum(n[2, ] < -0.5), 1)
  expect_equal(sum(n[2, ] > 0), 2)
})

test_that("the slab test finds entry distance and face", {
  s <- codeart:::slab(0, 0, -5, 0, 0, 1, 0.5)          # ray along +z toward a block 5 away
  expect_equal(s$t, 4.5); expect_equal(s$axis, 3L); expect_equal(s$sgn, -1)
  expect_equal(codeart:::slab(2, 0, -5, 0, 0, 1, 0.5)$t, Inf)   # passes beside it
  expect_equal(codeart:::slab(0, 0, 5, 0, 0, 1, 0.5)$t, Inf)    # block behind the ray
})

test_that("ray casting hits the block in the centre and misses the corners", {
  r <- ray1(matrix(c(0, 0, 5), 1), 0.5, diag(3))
  expect_equal(r$t[at(21, 21)], 4.5)
  expect_equal(r$axis[at(21, 21)], 3L)
  expect_equal(r$t[at(1, 1)], Inf)
  # projected size: half width 0.5 / 4.5 of the lens half-width -> ~9 % of the view
  expect_gt(mean(is.finite(r$t)), 0.07); expect_lt(mean(is.finite(r$t)), 0.12)
})

test_that("nearer blocks hide farther ones whatever their order", {
  r <- ray1(rbind(c(0, 0, 8), c(0, 0, 5)), c(0.5, 0.5), diag(3))
  expect_equal(r$id[at(21, 21)], 2L)
  expect_equal(r$t[at(21, 21)], 4.5)
})

test_that("seen from below, the lower part of a block is its underside", {
  R <- codeart:::blocks_rotation(45, 30, 0)
  r <- ray1(matrix(c(0, 0, 6), 1), 0.5, R)
  below <- at(24, 21)                                   # a little under the centre
  above_l <- at(17, 18); above_r <- at(17, 24)
  expect_equal(r$axis[below], 2L); expect_equal(r$sgn[below], -1)
  expect_true(r$axis[above_l] != 2L && r$axis[above_r] != 2L)
  expect_true(r$axis[above_l] != r$axis[above_r])
})

test_that("shadow map: a block above casts a shadow on the one below", {
  P <- matrix(c(0, 0.5, 6), 1); N <- matrix(c(0, 1, 0), 1)       # top face of the lower block
  both <- rbind(c(0, 0, 6), c(0, 2, 6))
  sh <- function(C) codeart:::blocks_shadow(C, rep(0.5, nrow(C)), diag(3), P, N, c(0, 1, 0), 256, 0)
  expect_equal(sh(both), 0)
  expect_equal(sh(both[1, , drop = FALSE]), 1)
  # light from the side: the upper block no longer blocks it
  expect_equal(codeart:::blocks_shadow(both, c(0.5, 0.5), diag(3), matrix(c(0.5, 0, 6), 1),
                                       matrix(c(1, 0, 0), 1), c(1, 0, 0), 256, 0), 1)
  # soft edges give values in between, never outside [0, 1]
  v <- codeart:::blocks_shadow(both, c(0.5, 0.5), diag(3),
                               cbind(seq(-0.45, 0.45, length.out = 9), 0.5, 6),
                               matrix(c(0, 1, 0), 9, 3, byrow = TRUE), c(0.3, 1, 0)/sqrt(1.09),
                               256, 0.1)
  expect_true(all(v >= 0 & v <= 1))
})

test_that("shadows are crisp near the occluder and soften with distance", {
  # a wide receiver (top at y = 0.5) and a block hovering `gap` above it, light from above
  edge_width <- function(gap, size) {
    C  <- rbind(c(0, -1.5, 6), c(0, 0.5 + gap + 0.5, 6))
    pts <- cbind(seq(-1.2, 1.2, by = 0.01), 0.5, 6)
    v <- codeart:::blocks_shadow(C, c(2, 0.5), diag(3), pts, matrix(c(0, 1, 0), nrow(pts), 3, byrow = TRUE),
                                 c(0, 1, 0), 1024, 0, size)
    expect_true(all(v >= 0 & v <= 1))
    expect_lt(min(v), 0.05)                              # the core is in full shadow
    expect_gt(v[1], 0.95)                                # far to the side is lit
    sum(v > 0.02 & v < 0.98)                             # points in the penumbra
  }
  expect_lte(edge_width(0.5, 0), 6)                      # point light: hard edge
  expect_gt(edge_width(4, 5), edge_width(0.5, 5))        # larger gap, wider penumbra
  expect_gt(edge_width(1, 10), edge_width(1, 2))         # larger light, wider penumbra
})

test_that("the scene fills the view, stays in front of the camera and is reproducible", {
  P <- blocks_params()
  S <- codeart:::blocks_scene(P, 0.75, 7)
  expect_gt(sum(S$prim), 50)
  expect_true(all(S$C[S$prim, 3] > P$near/2))
  expect_true(all(S$tone %in% 1:7))
  expect_true(all(S$hs > 0))
  expect_identical(S, codeart:::blocks_scene(P, 0.75, 7))
  expect_lt(sum(codeart:::blocks_scene(blocks_params(density = 0.3), 0.75, 7)$prim), sum(S$prim))
  expect_false(identical(S$C, codeart:::blocks_scene(blocks_params(seed = 8), 0.75, 7)$C))
})

# ---- rendering ------------------------------------------------------------------

test_that("blocks render in both palette modes with the expected names and size", {
  f <- suppressMessages(render_blocks(do.call(blocks_params, blk_small)))
  expect_true(file.exists(f))
  expect_equal(basename(f), "floating_blocks_cherry_frost_3x4.png")
  d <- blk_png_dims(f)
  expect_equal(unname(d[["w"]]), 120)
  expect_lt(abs(d[["h"]] - 160), 1.01)
  f <- suppressMessages(render_blocks(do.call(blocks_params, c(blk_small, list(palette_mode = "mono")))))
  expect_equal(basename(f), "floating_blocks_mono-crimson_3x4.png")
})

test_that("clean, landscape and unusual settings render", {
  f <- suppressMessages(render_blocks(do.call(blocks_params, blk_small), clean = TRUE))
  expect_match(f, "_clean\\.png$")
  d <- blk_png_dims(suppressMessages(render_blocks(do.call(blocks_params, c(blk_small, list(aspect = "16:9"))))))
  expect_gt(d[["w"]], d[["h"]])
  for (extra in list(list(density = 0.01), list(shadow_soft = 0), list(spacing = 1),
                     list(fov = 80, near = 2, far = 10), list(light = c(0, -1, 0)),
                     list(pitch = -30, roll = 20), list(multi = "sorbet", jitter = 0.5, size_jitter = 0.5),
                     list(palette_mode = "mono", mono = "#2266AA", n_tones = 3))) {
    p <- do.call(blocks_params, c(blk_small, extra))
    expect_true(file.exists(suppressMessages(render_blocks(p))), info = paste(names(extra), collapse = ","))
  }
})

test_that("render_blocks stops on bad settings before writing anything", {
  out <- file.path(tempdir(), "blocks-bad")
  expect_error(render_blocks(blocks_params(spacing = -1, out_dir = out)), "spacing must be")
  expect_false(dir.exists(out))
})

test_that("render_variants works with render_blocks", {
  p <- do.call(blocks_params, c(blk_small, list(compute_px = 48, palette_mode = "mono")))
  f <- suppressMessages(render_variants(render_blocks, p, seed = 1:2, mono = c("teal", "rose")))
  expect_length(unique(f), 4)
  expect_true(all(file.exists(f)))
})
