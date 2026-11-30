#' Split-disc parameters
#'
#' Default settings for [render_discs()]: a grid of raised paper discs, each
#' cut along a line through its centre into two halves that can take different
#' colours, laid over a background of diagonal paper tiles. Pass any setting
#' to override it; unknown names are an error.
#'
#' Main settings:
#' * `palette_mode`: "multi" (palette `multi`) or "mono" (shades of `mono`
#'   plus the paper colour `mono_white`; set `mono_white = NA` for shades only).
#'   `n_tones`: number of colours (`NULL` = all colours of the multi palette,
#'   or 4 in mono mode); `mono_L`, `mono_hue_shift`: see [tone_palette()].
#' * `rows`: number of discs across the image height (bigger = smaller discs).
#' * `gap`: space between neighbouring discs, as a fraction of the grid step
#'   (0 = touching).
#' * `angle`: rotation of the whole grid, in degrees.
#' * `split_angles`: angles (degrees, relative to the grid) the discs can be
#'   cut along; one is picked at random per disc. `c(45, 135)` cuts along the
#'   diagonals, `c(0, 90)` horizontally and vertically.
#' * `p_whole`: chance that both halves of a disc get the same colour.
#' * `region_freq`, `tone_random`: colour regions vs random colour per piece.
#' * `thickness`, `half_lift`, `bg_relief`, `bevel`: paper relief (disc
#'   height, extra height of the raised half, height variation of the
#'   background tiles, width of the rounded edges), in grid steps.
#' * `light`, `diffuse`, `shadow_strength`, `shadow_soft`, `occlusion`:
#'   lighting (direction, edge shading, cast shadows, contact shadows).
#' * `paper`, `grain`, `vignette`: surface texture and corner darkening.
#' * `compute_px`: long side of the internal raster (RAM grows with its square).
#' * Shared: `seed`, `aspect`, `W`, `dpi`, `out`, `out_dir`, `suffix`, `watermark`.
#'
#' @param ... Settings to override.
#' @return A named list of settings.
#' @examples
#' discs_params(multi = "bauhaus", rows = 9)
#' discs_params(palette_mode = "mono", mono = "teal")
#' @export
discs_params <- function(...) {
  defaults <- c(
    list(
      palette_mode = "multi", mono = "crimson", multi = "sorbet",
      n_tones = NULL, mono_L = c(35, 80), mono_hue_shift = -6, mono_white = "#F3F0EA",
      compute_px = 2000,
      rows = 7, gap = 0.02, angle = 0, split_angles = c(45, 135), p_whole = 0.3,
      region_freq = 1.5, tone_random = 0.75,
      thickness = 0.08, half_lift = 0.4, bg_relief = 0.3, bevel = 0.03,
      light = c(-0.55, 0.60, 0.60), diffuse = 0.30,
      shadow_strength = 0.45, shadow_soft = 0.025, occlusion = 0.35,
      paper = 0.03, grain = 0.008, vignette = 0.10
    ),
    common_defaults(seed = 11, aspect = "3:2", W = 16)
  )
  merge_params(defaults, list(...), "discs_params")
}

#' Render split paper discs
#'
#' Builds a height field of paper pieces (background tiles, discs, raised
#' half-discs) on an internal raster, shades it with edge lighting, cast
#' shadows and contact shadows in linear RGB, and adds paper texture.
#' Colour edges are anti-aliased analytically.
#'
#' @param params Settings from [discs_params()].
#' @inheritParams render_pinfield
#' @return The PNG path, invisibly.
#' @examples
#' \dontrun{
#' render_discs()                                               # multi "sorbet"
#' render_discs(discs_params(palette_mode = "mono", mono = "cobalt"))
#' render_discs(discs_params(multi = "pastel", angle = 45), clean = TRUE)
#' }
#' @export
render_discs <- function(params = discs_params(), clean = FALSE) {
  P <- apply_clean(params, clean)
  check_discs(P)
  pal  <- discs_palette(P)
  n_t  <- length(pal)
  A    <- parse_aspect(P$aspect); Hin <- P$W / A
  path <- output_path(P, "split_discs", tone_id(P), clean)

  d <- raster_dims(A, P$compute_px); w <- d[["w"]]; h <- d[["h"]]
  if (w < 8 || h < 8) stop("render_discs(): compute_px is too small for this aspect ratio", call. = FALSE)
  L <- discs_layout(P, w, h, n_t)            # sets the seed; geometry, colours, heights
  pal_lin <- to_linear(decode_colour(pal, to = "rgb")/255)

  # ---- edge lighting from the height gradient (y up, row 1 = top) ----
  Hm  <- L$H; pxi <- 1/h
  gx  <- (Hm[, c(2:w, w)] - Hm[, c(1, 1:(w - 1))])/(2*pxi)
  gy  <- (Hm[c(1, 1:(h - 1)), ] - Hm[c(2:h, h), ])/(2*pxi)
  Lv  <- unit_vec(P$light)
  lam <- pmax(0, (-gx*Lv[1] - gy*Lv[2] + Lv[3])/sqrt(gx^2 + gy^2 + 1))/Lv[3]   # flat = 1
  rm(gx, gy)

  # ---- cast shadows: march from each pixel toward the light ----
  S   <- matrix(0, h, w)
  Lxy <- sqrt(Lv[1]^2 + Lv[2]^2)
  if (Lxy > 1e-6 && max(Hm) > 0) {
    tanE <- Lv[3]/Lxy; dx <- Lv[1]/Lxy; dy <- Lv[2]/Lxy
    K    <- min(80L, as.integer(ceiling(max(Hm)/tanE*h))) + 1L
    eps  <- 0.15*P$thickness/P$rows                         # softness of the shadow edge
    rr <- seq_len(h); cc <- seq_len(w)
    for (k in seq_len(K)) {
      ox <- round(dx*k); oy <- round(-dy*k)
      if (ox == 0 && oy == 0) next
      Hs <- Hm[pmin(h, pmax(1, rr + oy)), pmin(w, pmax(1, cc + ox)), drop = FALSE]
      S  <- pmax(S, pmin(1, pmax(0, (Hs - Hm - sqrt(ox^2 + oy^2)*pxi*tanE)/eps)))
    }
    S <- box_blur(matrix(S, h, w), blur_radius(P$shadow_soft*h/P$rows, h, w))
  }

  # ---- contact shadows, paper texture, vignette ----
  AO  <- pmin(1, pmax(0, (box_blur(Hm, blur_radius(0.08*h/P$rows, h, w)) - Hm)/
                        (0.6*max(P$thickness, 1e-9)/P$rows)))
  tex <- 1 + 3*P$paper*box_blur(matrix(stats::runif(h*w, -1, 1), h, w), 1)
  X   <- matrix(rep((seq_len(w) - 0.5)/h - A/2, each = h), h, w)
  Y   <- matrix(0.5 - (seq_len(h) - 0.5)/h, h, w)
  vig <- 1 - P$vignette*((X/(A/2))^2 + (Y/0.5)^2)/2
  shade <- (1 - P$diffuse + P$diffuse*lam)*(1 - P$shadow_strength*S)*(1 - P$occlusion*AO)*vig*tex
  rm(Hm, S, AO, tex, X, Y, vig, lam)

  # ---- albedo (anti-aliased between pieces) x shading, in linear RGB ----
  img <- array(0, c(h, w, 3))
  for (j in 1:3) {
    cd <- pal_lin[L$tA, j]*(1 - L$side) + pal_lin[L$tB, j]*L$side       # disc halves
    cb <- pal_lin[L$tBg, j]*(1 - L$wb) + pal_lin[L$tBn, j]*L$wb         # background tiles
    v  <- (cb*(1 - L$aD) + cd*L$aD)*shade
    img[, , j] <- pmin(1, pmax(0, to_srgb(v) + stats::runif(h*w, -1, 1)*P$grain))
  }

  wm <- discs_watermark(P$watermark, img)
  open_canvas(path, P$W, Hin, P$dpi, pal[n_t], c(0, A), c(0, 1))
  on.exit(grDevices::dev.off(), add = TRUE)
  graphics::rasterImage(img, 0, 0, A, 1, interpolate = TRUE)
  draw_watermark(wm, c(0, A), c(0, 1), Hin)

  report(path, tone_id(P), P$W, Hin, P$dpi,
         sprintf("%d tones, %d discs, compute %d x %d", n_t, L$n_discs, w, h))
  invisible(path)
}

# ---- internals ---------------------------------------------------------------

# setting checks with plain-language messages
check_discs <- function(P) {
  num1 <- function(x) is.numeric(x) && length(x) == 1 && !is.na(x)
  bad  <- character()
  if (!(num1(P$rows) && P$rows > 0))                 bad <- c(bad, "rows must be a positive number")
  if (!(num1(P$gap) && P$gap >= 0 && P$gap < 0.9))   bad <- c(bad, "gap must be between 0 and 0.9")
  if (!(num1(P$p_whole) && P$p_whole >= 0 && P$p_whole <= 1))
    bad <- c(bad, "p_whole must be between 0 and 1")
  if (!is.null(P$n_tones) && !(num1(P$n_tones) && P$n_tones >= 2))
    bad <- c(bad, "n_tones must be NULL or at least 2")
  if (!(is.numeric(P$split_angles) && length(P$split_angles) >= 1 && !anyNA(P$split_angles)))
    bad <- c(bad, "split_angles must be one or more angles in degrees")
  if (!(num1(P$bevel) && P$bevel > 0))               bad <- c(bad, "bevel must be greater than 0")
  for (nm in c("thickness", "half_lift", "bg_relief"))
    if (!(num1(P[[nm]]) && P[[nm]] >= 0))            bad <- c(bad, paste(nm, "must be 0 or more"))
  if (!(is.numeric(P$light) && length(P$light) == 3 && !anyNA(P$light) && P$light[3] > 0))
    bad <- c(bad, "light must be c(x, y, z) with z > 0")
  if (!(num1(P$compute_px) && P$compute_px >= 16))   bad <- c(bad, "compute_px must be at least 16")
  if (length(bad)) stop("render_discs(): ", paste(bad, collapse = "; "), call. = FALSE)
  invisible(TRUE)
}

# palette: mono shades plus the paper colour, or a multi palette
discs_palette <- function(P) {
  n <- P$n_tones
  if (is.null(n)) n <- if (P$palette_mode == "multi" && P$multi %in% names(MULTI_PALETTES))
    length(MULTI_PALETTES[[P$multi]]) else 4
  white <- P$mono_white
  if (P$palette_mode == "mono" && length(white) == 1 && !is.na(white)) {
    shades <- tone_palette("mono", P$mono, P$multi, max(1, n - 1), L_range = P$mono_L,
                           hue_shift = P$mono_hue_shift, chroma_floor = 0.35)
    return(c(shades, encode_colour(decode_colour(white))))
  }
  tone_palette(P$palette_mode, P$mono, P$multi, n, L_range = P$mono_L,
               hue_shift = P$mono_hue_shift, chroma_floor = 0.35)
}

# box-blur radius in pixels, at least 1 and short enough for the raster
blur_radius <- function(r, h, w) max(1L, min(as.integer(round(r)), (min(h, w) - 1L) %/% 2L))

# geometry, colours and heights on a w x h raster.
# Grid units: one step between disc centres; image units: image height = 1.
# Returns h x w matrices: tA, tB (tone of each disc half), side (0..1, half B
# coverage), aD (disc coverage), tBg, tBn, wb (background tile, nearest
# neighbour tile and its blend weight), H (height, image units); plus n_discs.
discs_layout <- function(P, w, h, n_t) {
  set.seed(P$seed)
  as_m <- function(x) { dim(x) <- c(h, w); x }
  A  <- w/h
  s  <- 1/P$rows                                   # grid step, image units
  px <- 1/(h*s)                                    # pixel size, grid units
  th <- P$angle*pi/180
  X  <- matrix(rep((seq_len(w) - 0.5)/h - A/2, each = h), h, w)
  Y  <- matrix(0.5 - (seq_len(h) - 0.5)/h, h, w)
  u  <- ( cos(th)*X + sin(th)*Y)/s
  v  <- (-sin(th)*X + cos(th)*Y)/s
  rm(X, Y)
  to_img <- function(a, b) list(x = s*(cos(th)*a - sin(th)*b), y = s*(sin(th)*a + cos(th)*b))
  pick <- function(xy, k) {                        # noise regions + per-piece randomness
    reg <- fracture(gen_simplex, fbm, octaves = 3, x = xy$x*P$region_freq,
                    y = xy$y*P$region_freq, seed = P$seed + k)
    tt  <- (1 - P$tone_random)*rank(reg)/length(reg) + P$tone_random*stats::runif(length(reg))
    pmin(n_t, 1L + as.integer(floor(tt*n_t)))
  }

  # ---- discs: one per grid cell ----
  ci <- round(u); cj <- round(v)
  lx <- u - ci;   ly <- v - cj
  dd <- sqrt(lx^2 + ly^2)
  r  <- 0.5*(1 - P$gap)
  i0 <- min(ci); j0 <- min(cj); ni <- max(ci) - i0 + 1; nj <- max(cj) - j0 + 1
  I  <- rep(seq_len(ni) + i0 - 1, times = nj)      # cell table, i fastest
  J  <- rep(seq_len(nj) + j0 - 1, each = ni)
  nc <- length(I)
  tA <- pick(to_img(I, J), 0L)
  other <- (tA - 1L + sample.int(n_t - 1L, nc, replace = TRUE)) %% n_t + 1L   # always a different tone
  tB <- ifelse(stats::runif(nc) < P$p_whole, tA, other)
  sa <- P$split_angles[sample.int(length(P$split_angles), nc, replace = TRUE)]*pi/180
  lift <- sample(c(-1, 1), nc, replace = TRUE)*(stats::runif(nc) < 0.85)  # which half is raised
  kc <- (ci - i0) + (cj - j0)*ni + 1
  sak  <- sa[kc]
  sd   <- lx*(-sin(sak)) + ly*cos(sak)             # signed distance to the cut line
  side <- pmin(1, pmax(0, sd/px + 0.5))
  aD   <- pmin(1, pmax(0, (r - dd)/px + 0.5))
  n_discs <- length(unique(kc[aD > 0]))
  rm(ci, cj, lx, ly, sak)

  # ---- background tiles: diamonds between the lines u + v = n and u - v = m ----
  p  <- u + v; q <- u - v
  kp <- floor(p); kq <- floor(q); fp <- p - kp; fq <- q - kq
  p0 <- min(kp) - 1; q0 <- min(kq) - 1
  np <- max(kp) - p0 + 2; nq <- max(kq) - q0 + 2
  Pt <- rep(seq_len(np) + p0 - 1, times = nq)
  Qt <- rep(seq_len(nq) + q0 - 1, each = np)
  tD <- pick(to_img((Pt + Qt + 1)/2, (Pt - Qt)/2), 1L)
  hD <- stats::runif(length(tD))
  dp <- pmin(fp, 1 - fp)/sqrt(2); dq <- pmin(fq, 1 - fq)/sqrt(2)
  kself <- (kp - p0) + (kq - q0)*np + 1
  near_p <- dp < dq
  knb <- ifelse(near_p, (kp + ifelse(fp > 0.5, 1, -1) - p0) + (kq - q0)*np + 1,
                        (kp - p0) + (kq + ifelse(fq > 0.5, 1, -1) - q0)*np + 1)
  de <- pmin(dp, dq)
  wb <- pmax(0, 0.5 - de/px)
  rm(u, v, p, q, fp, fq, dp, dq, near_p)

  # ---- heights (grid units -> image units) ----
  rim <- smooth01(0, P$bevel, r - dd)
  Hb  <- P$thickness*P$bg_relief*hD[kself]*smooth01(0, P$bevel, de)
  lk  <- lift[kc]
  top <- P$thickness*(P$bg_relief + 1 +
                      P$half_lift*ifelse(lk != 0, smooth01(0, 0.6*P$bevel, lk*sd), 0))
  H   <- (Hb + rim*(top - Hb))*s

  list(tA = as_m(tA[kc]), tB = as_m(tB[kc]), side = as_m(side), aD = as_m(aD),
       tBg = as_m(tD[kself]), tBn = as_m(tD[knb]), wb = as_m(wb), H = as_m(H),
       n_discs = n_discs)
}

# dark watermark text where it reads better than white (higher contrast
# against the corner it sits on), unless the user picked a colour
discs_watermark <- function(wm, img, dark = "#1E1E1E") {
  if (!isTRUE(wm$enabled) || !identical(toupper(wm$colour), "#FFFFFF")) return(wm)
  h <- dim(img)[1]; w <- dim(img)[2]
  rr <- if (grepl("top", wm$position)) seq_len(ceiling(h*0.12)) else seq.int(max(1, floor(h*0.88)), h)
  cc <- if (grepl("right", wm$position)) seq.int(max(1, floor(w*0.6)), w) else seq_len(ceiling(w*0.4))
  rel <- function(r, g, b) 0.2126*to_linear(r) + 0.7152*to_linear(g) + 0.0722*to_linear(b)
  Y  <- mean(rel(img[rr, cc, 1], img[rr, cc, 2], img[rr, cc, 3]))      # relative luminance
  dk <- farver::decode_colour(dark)/255
  Yd <- rel(dk[1], dk[2], dk[3])
  if ((Y + 0.05)/(Yd + 0.05) > 1.05/(Y + 0.05)) wm$colour <- dark       # WCAG contrast ratios
  wm
}
