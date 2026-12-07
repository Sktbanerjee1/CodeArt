#' Liquid neon parameters
#'
#' Default settings for [render_liquid()]: swirling liquid colour, like neon
#' inks marbled on black. A noise field is folded into itself several times
#' (domain warping), cut into bands that become glowing ribbons and fills,
#' with black between them, a wet sheen and a soft neon glow. Pass any setting
#' to override it; unknown names are an error.
#'
#' Main settings:
#' * `palette_mode`: "multi" (palette `multi`: a name from [LIQUID_PALETTES]
#'   or [MULTI_PALETTES], a registered palette, or your own colours, looped in
#'   the order given; see [custom_palette()]) or "mono" (shades of `mono`, any
#'   colour, light and dark).
#'   `n_tones`, `mono_L`, `mono_hue_shift`: number and lightness of the mono
#'   shades, see [tone_palette()].
#' * `scale`: size of the shapes (higher = smaller, busier shapes).
#' * `stretch`: below 1 stretches the flow sideways, above 1 upward.
#' * `octaves`: fine detail in the shapes (2 = smooth, 5 = intricate).
#' * `warp`: how strongly the liquid swirls into itself.
#' * `bands`, `band_shift`: number of colour ribbons and how much the colour
#'   jumps from one ribbon to the next (0 to 1 of the palette).
#' * `hue_freq`, `hue_warp`, `hue_cycles`: size of the colour regions, how
#'   much they follow the swirl, and how many times the palette repeats.
#' * `black`, `black_freq`: share of the image that is mostly black with thin
#'   neon lines (0 to 1), and the size of those dark areas.
#' * `fill_edge`, `line_edge`, `edge_soft`: ribbon width in the filled and in
#'   the dark areas (0 = wide, 1 = hairline) and the softness of their edges.
#' * `gloss`, `gloss_sharp`, `relief`: wet sheen on the ribbons.
#' * `glow`, `glow_r`: neon glow strength and radius (share of image height).
#' * `vignette`, `grain`: darkened corners and film grain.
#' * `compute_px`: long side of the internal raster (RAM grows with its square).
#' * Shared: `seed`, `aspect`, `W`, `dpi`, `out`, `out_dir`, `suffix`, `watermark`.
#'
#' @param ... Settings to override.
#' @return A named list of settings.
#' @examples
#' liquid_params(multi = "vapor", black = 0.4)
#' liquid_params(palette_mode = "mono", mono = "cobalt")
#' @export
liquid_params <- function(...) {
  defaults <- c(
    list(
      palette_mode = "multi", mono = "rose", multi = "psychedelic",
      n_tones = 6, mono_L = c(25, 85), mono_hue_shift = -10,
      compute_px = 1800,
      scale = 1.0, stretch = 0.8, octaves = 3, warp = 2.4,
      bands = 3, band_shift = 0.3, hue_freq = 0.6, hue_warp = 0.8, hue_cycles = 1.0,
      black = 0.6, black_freq = 0.7, fill_edge = 0.3, line_edge = 0.9, edge_soft = 0.12,
      gloss = 0.25, gloss_sharp = 40, relief = 0.004,
      glow = 0.2, glow_r = 0.01, vignette = 0.25, grain = 0.010
    ),
    common_defaults(seed = 21, aspect = "4:3", W = 16)
  )
  merge_params(defaults, list(...), "liquid_params")
}

#' Render liquid neon
#'
#' Builds a domain-warped noise field (two levels of warping), cuts it into
#' bands, colours each band from a cyclic palette driven by an equalised colour
#' field (so every colour appears equally often), keeps black between the
#' ribbons, then adds a wet sheen from the ribbon relief, a neon glow, vignette
#' and grain. Lighting is done in linear RGB.
#'
#' @param params Settings from [liquid_params()].
#' @inheritParams render_pinfield
#' @return The PNG path, invisibly.
#' @examples
#' \dontrun{
#' render_liquid()                                              # multi "psychedelic"
#' render_liquid(liquid_params(multi = "lava", black = 0.4))
#' render_liquid(liquid_params(palette_mode = "mono", mono = "cobalt"), clean = TRUE)
#' }
#' @export
render_liquid <- function(params = liquid_params(), clean = FALSE) {
  P <- apply_clean(params, clean)
  check_liquid(P)
  ramp <- liquid_ramp(P)                         # n x 3 linear RGB, cyclic
  A    <- parse_aspect(P$aspect); Hin <- P$W / A
  path <- output_path(P, "liquid_neon", tone_id(P), clean)

  d <- raster_dims(A, P$compute_px); w <- d[["w"]]; h <- d[["h"]]
  if (w < 8 || h < 8) stop("render_liquid(): compute_px is too small for this aspect ratio", call. = FALSE)
  Fl <- liquid_field(P, w, h)                    # sets the seed; pos (0..1) and bright (0..1)
  nr <- nrow(ramp)
  ci <- 1L + as.integer(floor(Fl$pos*(nr - 1)))

  # ---- wet sheen from the ribbon relief (y up, row 1 = top) ----
  Hm  <- box_blur(matrix(Fl$bright, h, w), 1)*P$relief*h
  gx  <- (Hm[, c(2:w, w)] - Hm[, c(1, 1:(w - 1))])/2
  gy  <- (Hm[c(1, 1:(h - 1)), ] - Hm[c(2:h, h), ])/2
  Lv  <- unit_vec(c(-0.5, 0.6, 0.62)); Hv <- unit_vec(Lv + c(0, 0, 1))
  spec <- pmax(0, (-gx*Hv[1] - gy*Hv[2] + Hv[3])/sqrt(gx^2 + gy^2 + 1))^P$gloss_sharp
  rm(Hm, gx, gy)

  X   <- rep((seq_len(w) - 0.5)/h - A/2, each = h)
  Y   <- rep(0.5 - (seq_len(h) - 0.5)/h, times = w)
  vig <- 1 - P$vignette*((X/(A/2))^2 + (Y/0.5)^2)/2
  rg  <- blur_radius(P$glow_r*h, h, w)
  img <- array(0, c(h, w, 3))
  for (j in 1:3) {
    v <- ramp[ci, j]*Fl$bright + P$gloss*spec*Fl$bright
    G <- box_blur(box_blur(matrix(v, h, w), rg), rg)          # neon glow
    v <- (v + P$glow*G)*vig
    img[, , j] <- pmin(1, pmax(0, to_srgb(v) + stats::runif(h*w, -1, 1)*P$grain))
  }

  wm <- adapt_watermark(P$watermark, img)
  open_canvas(path, P$W, Hin, P$dpi, "#000000", c(0, A), c(0, 1))
  on.exit(grDevices::dev.off(), add = TRUE)
  graphics::rasterImage(img, 0, 0, A, 1, interpolate = TRUE)
  draw_watermark(wm, c(0, A), c(0, 1), Hin)

  report(path, tone_id(P), P$W, Hin, P$dpi, sprintf("%d-colour ramp, compute %d x %d",
                                                    length(liquid_colours(P)), w, h))
  invisible(path)
}

# ---- internals ---------------------------------------------------------------

check_liquid <- function(P) {
  num1 <- function(x) is.numeric(x) && length(x) == 1 && !is.na(x)
  bad  <- character()
  for (nm in c("scale", "stretch", "bands", "hue_freq", "black_freq", "edge_soft", "gloss_sharp"))
    if (!(num1(P[[nm]]) && P[[nm]] > 0))             bad <- c(bad, paste(nm, "must be greater than 0"))
  for (nm in c("warp", "hue_warp", "hue_cycles", "gloss", "relief", "glow", "glow_r", "grain"))
    if (!(num1(P[[nm]]) && P[[nm]] >= 0))            bad <- c(bad, paste(nm, "must be 0 or more"))
  for (nm in c("black", "fill_edge", "line_edge", "band_shift", "vignette"))
    if (!(num1(P[[nm]]) && P[[nm]] >= 0 && P[[nm]] <= 1)) bad <- c(bad, paste(nm, "must be between 0 and 1"))
  if (!(num1(P$octaves) && P$octaves >= 1 && P$octaves <= 8 && P$octaves == round(P$octaves)))
    bad <- c(bad, "octaves must be a whole number from 1 to 8")
  if (!(num1(P$n_tones) && P$n_tones >= 2))          bad <- c(bad, "n_tones must be at least 2")
  if (!(num1(P$compute_px) && P$compute_px >= 16))   bad <- c(bad, "compute_px must be at least 16")
  if (!(is.character(P$palette_mode) && length(P$palette_mode) == 1 && P$palette_mode %in% c("mono", "multi"))) {
    bad <- c(bad, "palette_mode must be \"mono\" or \"multi\"")
  } else {
    msg <- tryCatch({ liquid_colours(P); NULL }, error = function(e) conditionMessage(e))
    if (!is.null(msg)) bad <- c(bad, msg)
  }
  if (length(bad)) stop("render_liquid(): ", paste(bad, collapse = "; "), call. = FALSE)
  invisible(TRUE)
}

# the colours a render cycles through, in order
liquid_colours <- function(P) {
  if (P$palette_mode == "mono") {
    sh <- tone_palette("mono", P$mono, P$multi, P$n_tones, L_range = P$mono_L,
                       hue_shift = P$mono_hue_shift, chroma_floor = 0.35)
    return(c(sh, rev(sh)[-c(1, length(sh))]))    # dark -> light -> dark, no repeats
  }
  m <- P$multi
  if (is.character(m) && length(m) == 1 && m %in% names(LIQUID_PALETTES)) return(LIQUID_PALETTES[[m]])
  if (is.character(m) && length(m) == 1 && m %in% names(MULTI_PALETTES)) {
    cols <- MULTI_PALETTES[[m]]                   # not made to loop: mirror it
    return(c(cols, rev(cols)[-c(1, length(cols))]))
  }
  resolve_multi(m, also = names(LIQUID_PALETTES)) # your own colours: looped in the order given
}

# cyclic colour ramp (last colour blends back into the first), linear RGB
liquid_ramp <- function(P, n = 512) {
  cols <- liquid_colours(P)
  hex  <- grDevices::colorRampPalette(c(cols, cols[1]), space = "Lab")(n + 1)[seq_len(n)]
  to_linear(decode_colour(hex, to = "rgb")/255)
}

# noise field with a fixed spread (standard deviation 0.22)
liquid_noise <- function(x, y, seed, octaves) {
  v <- fracture(gen_simplex, fbm, octaves = octaves, x = x, y = y, seed = seed)
  s <- stats::sd(v)
  if (!is.finite(s) || s == 0) return(v*0)
  0.22*(v - mean(v))/s
}

# rank in (0, 1]: an equalised version of a field
liquid_rank <- function(v) rank(v, ties.method = "first")/length(v)

# palette position (0..1) and brightness (0..1) per pixel, raster order
liquid_field <- function(P, w, h) {
  set.seed(P$seed)
  A <- w/h
  X <- rep((seq_len(w) - 0.5)/h - A/2, each = h)
  Y <- rep(0.5 - (seq_len(h) - 0.5)/h, times = w)
  x <- X*P$scale*P$stretch; y <- Y*P$scale/P$stretch
  rm(X, Y)
  s0 <- P$seed*10L; oc <- P$octaves; k <- P$warp
  # two levels of domain warping
  qx <- liquid_noise(x, y, s0, oc);              qy <- liquid_noise(x + 5.2, y + 1.3, s0 + 1L, oc)
  rx <- liquid_noise(x + k*qx + 1.7, y + k*qy + 9.2, s0 + 2L, oc)
  ry <- liquid_noise(x + k*qx + 8.3, y + k*qy + 2.8, s0 + 3L, oc)
  rm(qx, qy)
  f  <- liquid_noise(x + k*rx, y + k*ry, s0 + 4L, oc)
  # colour field (equalised) and dark areas (equalised, exactly `black` of the image)
  hr <- liquid_rank(liquid_noise(x*P$hue_freq + P$hue_warp*rx, y*P$hue_freq + P$hue_warp*ry, s0 + 5L, 3L))
  wr <- liquid_rank(liquid_noise(x*P$black_freq + rx, y*P$black_freq + ry, s0 + 6L, 3L))
  rm(x, y, rx, ry)
  wf <- smooth01(1 - P$black - 0.12, 1 - P$black + 0.12, wr)            # 1 = thin lines on black
  # bands: ribbons whose width depends on the area, black between them
  t  <- f*P$bands
  ph <- t - floor(t)
  sv <- abs(sin(pi*ph))
  lo <- P$fill_edge + (P$line_edge - P$fill_edge)*wf
  bright <- smooth01(lo, lo + P$edge_soft, sv)*(0.4 + 0.6*sv^0.7)
  pos <- (hr*P$hue_cycles + floor(t)*P$band_shift + 0.08*ph) %% 1
  list(pos = pos, bright = bright, black_share = mean(wf > 0.5))
}

#' Liquid neon palettes
#'
#' Looping colour sets for [render_liquid()]: each runs through its colours
#' and back to the first without a seam. Any [MULTI_PALETTES] name also works
#' (it is mirrored to loop).
#' @format A named list of character vectors (hex colours).
#' @examples
#' names(LIQUID_PALETTES)
#' preview_colours(LIQUID_PALETTES$vapor)
#' @export
LIQUID_PALETTES <- list(
  psychedelic = c("#FF1E3C", "#FF2BD6", "#7A2BFF", "#1E5BFF", "#1ED8FF", "#1EFF6A", "#FFF01E", "#FF8A1E"),
  vapor       = c("#FF3EA5", "#B23BFF", "#5B3BFF", "#2EC8FF", "#7DFFF0", "#FF8AD8"),
  lava        = c("#7A0010", "#E0121E", "#FF4A12", "#FF8C1A", "#FFD21E", "#FF5A3C"),
  toxic       = c("#0E7A2E", "#2EFF4A", "#C8FF1E", "#FFF01E", "#1EFFC8", "#1E9BFF"),
  oil_slick   = c("#2B1B6B", "#1E8BFF", "#1EFFD2", "#C8FF6A", "#FF6AD2", "#8A2BFF"),
  candy       = c("#FF5FA2", "#FFB3D1", "#7FD6FF", "#B28CFF", "#FFE38A", "#FF8A8A"),
  ice         = c("#0A2A6B", "#1E6BFF", "#5FD2FF", "#E6FBFF", "#7A8CFF", "#2E3BB2"),
  dusk        = c("#3D1A78", "#B2287A", "#FF4A5A", "#FF9A3C", "#FFD86B", "#FF6A8A")
)
