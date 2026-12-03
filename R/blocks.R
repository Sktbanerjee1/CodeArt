#' Floating-block parameters
#'
#' Default settings for [render_blocks()]: a swarm of matte blocks floating
#' in space on a loose 3D grid, seen from below through a perspective camera,
#' lit from above so each block shows a bright face, a mid-tone face and a dark
#' underside, with soft shadows cast from block to block. Pass any setting to
#' override it; unknown names are an error.
#'
#' Main settings:
#' * `palette_mode`: "multi" (palette `multi`) or "mono" (shades of `mono`).
#'   `n_tones`: number of colours (`NULL` = all colours of the multi palette,
#'   or 5 in mono mode); `mono_L`, `mono_hue_shift`: see [tone_palette()].
#' * `spacing`: distance between neighbouring blocks (1 = touching).
#' * `density`: share of grid places that hold a block (0 to 1).
#' * `jitter`, `size_jitter`: random shift of positions and sizes.
#' * `yaw`, `pitch`, `roll`: turn of the blocks relative to the camera, in
#'   degrees; positive `pitch` looks up at their undersides.
#' * `fov`, `near`, `far`: camera lens angle (smaller = flatter, like a
#'   telephoto) and the nearest and farthest block distance, in block sizes.
#' * `region_freq`, `tone_random`: colour regions vs random colour per block.
#' * `light`, `key`, `ambient`: direction toward the main light (x right, y up,
#'   z away from the viewer), its strength, and soft light from the sky above.
#' * `light_size`, `shadow_soft`: angular size of the light in degrees (shadows
#'   are crisp where blocks touch and soften with distance) and a minimum edge
#'   softness in block sizes.
#' * `bounce`, `bounce_r`: light reflected from block to block (colour bleeding)
#'   and how far it spreads (share of image height).
#' * `occlusion`, `ao_r`, `ao_scale`: darkening in gaps and behind near blocks.
#' * `gloss`, `specular`, `shininess`: soft reflection of a bright studio above
#'   (strongest at grazing angles), and the highlight of the main light.
#' * `exposure`: overall brightness before the film-like tone curve.
#' * `fog`: how fast distant blocks fade into the dark background.
#' * `spot_x`, `spot_y`, `spot_r`, `spot_floor`: soft spotlight on the image.
#' * `grain`, `vignette`: film grain and darkened corners.
#' * `compute_px`, `smap_px`: long side of the internal image and of the
#'   shadow map (RAM and time grow with their squares).
#' * Shared: `seed`, `aspect`, `W`, `dpi`, `out`, `out_dir`, `suffix`, `watermark`.
#'
#' @param ... Settings to override.
#' @return A named list of settings.
#' @examples
#' blocks_params(multi = "ocean", spacing = 2)
#' blocks_params(palette_mode = "mono", mono = "cobalt", pitch = 40)
#' @export
blocks_params <- function(...) {
  defaults <- c(
    list(
      palette_mode = "multi", mono = "crimson", multi = "cherry_frost",
      n_tones = NULL, mono_L = c(15, 90), mono_hue_shift = -8,
      compute_px = 2000, smap_px = 2000,
      spacing = 1.5, density = 0.8, jitter = 0.08, size_jitter = 0.12,
      yaw = 40, pitch = 40, roll = 0, fov = 26, near = 26, far = 75,
      region_freq = 0.25, tone_random = 0.85,
      light = c(-0.50, 0.80, -0.35), key = 2.0, ambient = 0.08,
      light_size = 5, shadow_soft = 0.02,
      bounce = 0.45, bounce_r = 0.03, occlusion = 0.5, ao_r = 0.02, ao_scale = 1.0,
      gloss = 0.15, specular = 0.25, shininess = 14, exposure = 1.5, fog = 0.7,
      spot_x = -0.35, spot_y = 0.35, spot_r = 0.9, spot_floor = 0.6,
      grain = 0.010, vignette = 0.15
    ),
    common_defaults(seed = 7, aspect = "3:4", W = 12)
  )
  merge_params(defaults, list(...), "blocks_params")
}

#' Render floating blocks
#'
#' Places blocks on a jittered 3D grid inside the camera's view, ray-casts
#' them per pixel (analytic box intersection, nearest hit wins) and shades in
#' linear RGB: key light with soft shadows from an orthographic shadow map
#' (penumbra grows with the distance to the occluder), sky light, screen-space
#' bounce light and occlusion, a glossy studio reflection with Fresnel falloff,
#' a film-like tone curve, distance fog, spotlight, vignette and grain.
#'
#' @param params Settings from [blocks_params()].
#' @inheritParams render_pinfield
#' @return The PNG path, invisibly.
#' @examples
#' \dontrun{
#' render_blocks()                                              # multi "cherry_frost"
#' render_blocks(blocks_params(palette_mode = "mono", mono = "cobalt"))
#' render_blocks(blocks_params(multi = "bauhaus", spacing = 2.2), clean = TRUE)
#' }
#' @export
render_blocks <- function(params = blocks_params(), clean = FALSE) {
  P <- apply_clean(params, clean)
  check_blocks(P)
  pal  <- blocks_palette(P)
  n_t  <- length(pal)
  A    <- parse_aspect(P$aspect); Hin <- P$W / A
  path <- output_path(P, "floating_blocks", tone_id(P), clean)

  d <- raster_dims(A, P$compute_px); w <- d[["w"]]; h <- d[["h"]]
  if (w < 8 || h < 8) stop("render_blocks(): compute_px is too small for this aspect ratio", call. = FALSE)
  tf <- tan(P$fov*pi/360)
  S  <- blocks_scene(P, A, n_t)                     # sets the seed

  # ---- primary rays (camera at the origin, looking along +z, y up) ----
  DX <- rep(((seq_len(w) - 0.5)/w*2 - 1)*tf*A, each = h)    # raster order: rows fastest
  DY <- rep((1 - (seq_len(h) - 0.5)/h*2)*tf, times = w)
  hitr <- blocks_raycast(S$C[S$prim, , drop = FALSE], S$hs[S$prim], S$R, DX, DY, w, h, tf, A)
  ids  <- which(S$prim)
  hit  <- which(is.finite(hitr$t))
  pal_lin <- to_linear(decode_colour(pal, to = "rgb")/255)
  bg_lin  <- pal_lin[1, ]*0.12

  img <- array(rep(bg_lin, each = h*w), c(h, w, 3))
  if (length(hit)) {
    tt <- hitr$t[hit]; ax <- hitr$axis[hit]; sg <- hitr$sgn[hit]
    Px <- DX[hit]*tt; Py <- DY[hit]*tt; Pz <- tt             # hit points (z = distance)
    Nx <- S$R[1, ax]*sg; Ny <- S$R[2, ax]*sg; Nz <- S$R[3, ax]*sg
    Lv <- unit_vec(P$light)
    vis <- blocks_shadow(S$C, S$hs, S$R, cbind(Px, Py, Pz), cbind(Nx, Ny, Nz), Lv,
                         P$smap_px, P$shadow_soft, P$light_size)
    vm <- matrix(1, h, w); vm[hit] <- vis               # smooth the sampling noise
    vis <- box_blur(box_blur(vm, 2), 2)[hit]

    # ---- light terms (linear RGB) ----
    vl  <- sqrt(Px^2 + Py^2 + Pz^2)
    Vx  <- -Px/vl; Vy <- -Py/vl; Vz <- -Pz/vl              # toward the viewer
    ndl <- pmax(0, Nx*Lv[1] + Ny*Lv[2] + Nz*Lv[3])
    ndv <- pmin(1, pmax(0, Nx*Vx + Ny*Vy + Nz*Vz))
    sx  <- DX[hit]/(tf*A); sy <- DY[hit]/tf
    spot <- P$spot_floor + (1 - P$spot_floor)*exp(-((sx - P$spot_x)^2 + (sy - P$spot_y)^2)/(2*P$spot_r^2))
    sky  <- P$ambient*(0.55 + 0.45*Ny)*spot              # soft light from above
    Ry   <- -Vy + 2*ndv*Ny                               # reflected view ray, y part
    env  <- pmin(1, pmax(0, Ry + 0.2))^1.5*spot*1.6      # bright studio above, dark below
    Fr   <- 0.04 + 0.96*(1 - ndv)^5                      # Fresnel (Schlick)
    Hx <- Vx + Lv[1]; Hy <- Vy + Lv[2]; Hz <- Vz + Lv[3]; hl <- sqrt(Hx^2 + Hy^2 + Hz^2)
    spec <- pmax(0, (Nx*Hx + Ny*Hy + Nz*Hz)/pmax(hl, 1e-9))^P$shininess
    Z  <- matrix(P$far, h, w); Z[hit] <- tt
    AO <- pmin(1, pmax(0, (Z - box_blur(Z, blur_radius(P$ao_r*h, h, w)))/(P$ao_scale*P$spacing)))[hit]
    fz <- 1 - exp(-P$fog*pmin(1, pmax(0, (tt - P$near)/(P$far - P$near)))^1.5)
    rb <- blur_radius(P$bounce_r*h, h, w)
    keyc <- c(1, 0.96, 0.91); skyc <- c(0.85, 0.92, 1)   # warm key, cool sky
    tone <- S$tone[ids[hitr$id[hit]]]
    rm(Z, vm)
    for (j in 1:3) {
      alb <- pal_lin[tone, j]
      dlt <- alb*(P$key*ndl*vis*spot*keyc[j] + sky*skyc[j])     # direct light
      D <- matrix(0, h, w); D[hit] <- dlt
      B <- box_blur(box_blur(D, rb), rb)[hit]           # bounce light from nearby faces
      refl <- (P$gloss*Fr*env + P$specular*spec*vis*spot*(0.25 + 0.75*Fr))*keyc[j]
      v <- ((dlt + alb*B*P$bounce)*(1 - P$occlusion*AO) + refl*(1 - 0.5*AO))*P$exposure
      v <- v*(2.51*v + 0.03)/(v*(2.43*v + 0.59) + 0.14)  # film-like tone curve
      v <- v*(1 - fz) + bg_lin[j]*fz
      ch <- img[, , j]; ch[hit] <- v; img[, , j] <- ch
    }
  }

  # ---- vignette, back to sRGB, grain ----
  sxa <- DX/(tf*A); sya <- DY/tf
  vig <- 1 - P$vignette*(sxa^2 + sya^2)/2
  for (j in 1:3)
    img[, , j] <- pmin(1, pmax(0, to_srgb(img[, , j]*vig) + stats::runif(h*w, -1, 1)*P$grain))

  wm <- adapt_watermark(P$watermark, img)
  bg_hex <- encode_colour(matrix(to_srgb(bg_lin)*255, 1), from = "rgb")
  open_canvas(path, P$W, Hin, P$dpi, bg_hex, c(0, A), c(0, 1))
  on.exit(grDevices::dev.off(), add = TRUE)
  graphics::rasterImage(img, 0, 0, A, 1, interpolate = TRUE)
  draw_watermark(wm, c(0, A), c(0, 1), Hin)

  report(path, tone_id(P), P$W, Hin, P$dpi,
         sprintf("%d tones, %d blocks in view, compute %d x %d", n_t, sum(S$prim), w, h))
  invisible(path)
}

# ---- internals ---------------------------------------------------------------

check_blocks <- function(P) {
  num1 <- function(x) is.numeric(x) && length(x) == 1 && !is.na(x)
  bad  <- character()
  if (!(num1(P$spacing) && P$spacing > 0))                      bad <- c(bad, "spacing must be greater than 0")
  if (!(num1(P$density) && P$density > 0 && P$density <= 1))   bad <- c(bad, "density must be above 0 and at most 1")
  if (!(num1(P$jitter) && P$jitter >= 0))                       bad <- c(bad, "jitter must be 0 or more")
  if (!(num1(P$size_jitter) && P$size_jitter >= 0 && P$size_jitter < 1))
    bad <- c(bad, "size_jitter must be between 0 and 1")
  if (!(num1(P$fov) && P$fov > 1 && P$fov < 170))               bad <- c(bad, "fov must be between 1 and 170 degrees")
  if (!(num1(P$near) && P$near > 0))                            bad <- c(bad, "near must be greater than 0")
  if (!(num1(P$far) && num1(P$near) && P$far > P$near))         bad <- c(bad, "far must be greater than near")
  if (!(is.numeric(P$light) && length(P$light) == 3 && !anyNA(P$light) && sum(P$light^2) > 0))
    bad <- c(bad, "light must be c(x, y, z), not all zero")
  if (!is.null(P$n_tones) && !(num1(P$n_tones) && P$n_tones >= 2))
    bad <- c(bad, "n_tones must be NULL or at least 2")
  if (!(num1(P$shadow_soft) && P$shadow_soft >= 0))             bad <- c(bad, "shadow_soft must be 0 or more")
  if (!(num1(P$light_size) && P$light_size >= 0 && P$light_size < 45))
    bad <- c(bad, "light_size must be between 0 and 45 degrees")
  for (nm in c("bounce", "gloss", "specular", "key", "ambient"))
    if (!(num1(P[[nm]]) && P[[nm]] >= 0))                       bad <- c(bad, paste(nm, "must be 0 or more"))
  if (!(num1(P$occlusion) && P$occlusion >= 0 && P$occlusion <= 1))
    bad <- c(bad, "occlusion must be between 0 and 1")
  if (!(num1(P$exposure) && P$exposure > 0))                    bad <- c(bad, "exposure must be greater than 0")
  if (!(num1(P$compute_px) && P$compute_px >= 16))              bad <- c(bad, "compute_px must be at least 16")
  if (!(num1(P$smap_px) && P$smap_px >= 64))                    bad <- c(bad, "smap_px must be at least 64")
  for (nm in c("yaw", "pitch", "roll"))
    if (!num1(P[[nm]]))                                         bad <- c(bad, paste(nm, "must be a number (degrees)"))
  if (length(bad)) stop("render_blocks(): ", paste(bad, collapse = "; "), call. = FALSE)
  invisible(TRUE)
}

blocks_palette <- function(P) {
  n <- P$n_tones
  if (is.null(n)) n <- if (P$palette_mode == "multi" && P$multi %in% names(MULTI_PALETTES))
    length(MULTI_PALETTES[[P$multi]]) else 5
  tone_palette(P$palette_mode, P$mono, P$multi, n, L_range = P$mono_L,
               hue_shift = P$mono_hue_shift, chroma_floor = 0.35)
}

# rotation of the blocks relative to the camera: columns = block axes
blocks_rotation <- function(yaw, pitch, roll) {
  y <- yaw*pi/180; p <- pitch*pi/180; r <- roll*pi/180
  Ry <- matrix(c(cos(y), 0, -sin(y),  0, 1, 0,  sin(y), 0, cos(y)), 3, 3)
  Rx <- matrix(c(1, 0, 0,  0, cos(p), sin(p),  0, -sin(p), cos(p)), 3, 3)
  Rz <- matrix(c(cos(r), sin(r), 0,  -sin(r), cos(r), 0,  0, 0, 1), 3, 3)
  Rz %*% Rx %*% Ry
}

# block centres (camera space, rows), half sizes, tones; prim = inside the view
blocks_scene <- function(P, A, n_t) {
  set.seed(P$seed)
  R  <- blocks_rotation(P$yaw, P$pitch, P$roll)
  tf <- tan(P$fov*pi/360)
  corners <- as.matrix(expand.grid(sx = c(-1, 1), sy = c(-1, 1), z = c(P$near, P$far)))
  corners <- cbind(corners[, "sx"]*tf*A*corners[, "z"], corners[, "sy"]*tf*corners[, "z"], corners[, "z"])
  lc <- (corners %*% R)/P$spacing                     # frustum corners in grid coordinates
  lo <- floor(apply(lc, 2, min)) - 2; hi <- ceiling(apply(lc, 2, max)) + 2
  G  <- as.matrix(expand.grid(i = lo[1]:hi[1], j = lo[2]:hi[2], k = lo[3]:hi[3]))
  G  <- G*P$spacing + matrix(stats::runif(length(G), -1, 1), ncol = 3)*P$jitter*P$spacing
  C  <- G %*% t(R)
  hs <- 0.5*(1 + stats::runif(nrow(C), -1, 1)*P$size_jitter)
  keep <- stats::runif(nrow(C)) < P$density
  C <- C[keep, , drop = FALSE]; hs <- hs[keep]
  ro <- hs*sqrt(3)
  prim <- (C[, 3] - ro > 0.5*P$near) & (C[, 3] < P$far) &
          (abs(C[, 1]) - ro < tf*A*C[, 3]) & (abs(C[, 2]) - ro < tf*C[, 3])
  tone <- integer(nrow(C))
  if (nrow(C)) {
    reg <- fracture(gen_simplex, fbm, octaves = 3, x = C[, 1]*P$region_freq,
                    y = C[, 2]*P$region_freq, z = C[, 3]*P$region_freq, seed = P$seed)
    tt  <- (1 - P$tone_random)*rank(reg)/length(reg) + P$tone_random*stats::runif(length(reg))
    tone <- pmin(n_t, 1L + as.integer(floor(tt*n_t)))
  }
  list(C = C, hs = hs, R = R, tone = tone, prim = prim)
}

# corners of a block (8 x 3, camera space)
.cube_signs <- as.matrix(expand.grid(c(-1, 1), c(-1, 1), c(-1, 1)))
block_corners <- function(c, h, R) {
  s <- (.cube_signs*h) %*% t(R)
  s[, 1] <- s[, 1] + c[1]; s[, 2] <- s[, 2] + c[2]; s[, 3] <- s[, 3] + c[3]
  s
}

# slab test of rays (origin o, direction d, both in block coordinates) against
# a block of half size h; returns entry distance (Inf = miss) and entry face
slab <- function(o1, o2, o3, d1, d2, d3, h) {
  fix <- function(d) ifelse(abs(d) < 1e-12, 1e-12, d)
  d1 <- fix(d1); d2 <- fix(d2); d3 <- fix(d3)
  a1 <- (-h - o1)/d1; b1 <- (h - o1)/d1
  a2 <- (-h - o2)/d2; b2 <- (h - o2)/d2
  a3 <- (-h - o3)/d3; b3 <- (h - o3)/d3
  n1 <- pmin(a1, b1); n2 <- pmin(a2, b2); n3 <- pmin(a3, b3)
  tmin <- pmax(n1, n2, n3); tmax <- pmin(pmax(a1, b1), pmax(a2, b2), pmax(a3, b3))
  axis <- ifelse(n1 >= n2 & n1 >= n3, 1L, ifelse(n2 >= n3, 2L, 3L))
  dax  <- ifelse(axis == 1L, d1, ifelse(axis == 2L, d2, d3))
  list(t = ifelse(tmin <= tmax & tmin > 0, tmin, Inf), axis = axis, sgn = -sign(dax))
}

# nearest block hit for every pixel; each block only tests the pixels in its
# projected bounding box. Returns t (= depth z, Inf for sky), id, axis, sgn.
blocks_raycast <- function(C, hs, R, DX, DY, w, h, tf, A) {
  N <- length(DX)
  best <- rep(Inf, N); id <- integer(N); axis <- integer(N); sgn <- numeric(N)
  for (k in seq_len(nrow(C))[order(C[, 3])]) {
    Pk <- block_corners(C[k, ], hs[k], R)
    if (any(Pk[, 3] <= 1e-6)) next
    px <- Pk[, 1]/Pk[, 3]/(tf*A); py <- Pk[, 2]/Pk[, 3]/tf
    c0 <- max(1L, floor((min(px) + 1)/2*w)); c1 <- min(w, ceiling((max(px) + 1)/2*w) + 1L)
    r0 <- max(1L, floor((1 - max(py))/2*h)); r1 <- min(h, ceiling((1 - min(py))/2*h) + 1L)
    if (c0 > c1 || r0 > r1) next
    idx <- rep(r0:r1, times = c1 - c0 + 1) + (rep(c0:c1, each = r1 - r0 + 1) - 1L)*h
    dx <- DX[idx]; dy <- DY[idx]
    o  <- -drop(C[k, ] %*% R)
    s  <- slab(o[1], o[2], o[3],
               dx*R[1, 1] + dy*R[2, 1] + R[3, 1],
               dx*R[1, 2] + dy*R[2, 2] + R[3, 2],
               dx*R[1, 3] + dy*R[2, 3] + R[3, 3], hs[k])
    win <- which(s$t < best[idx])
    if (!length(win)) next
    ii <- idx[win]
    best[ii] <- s$t[win]; id[ii] <- k; axis[ii] <- s$axis[win]; sgn[ii] <- s$sgn[win]
  }
  list(t = best, id = id, axis = axis, sgn = sgn)
}

# light visibility (0 = in shadow, 1 = lit) of surface points P (n x 3) with
# normals Nrm, from an orthographic shadow map seen along the light direction
# Lv. Soft edges: the penumbra radius is the light's angular size times the
# average height of the occluders above the point (at least `soft`, block
# sizes), then percentage-closer filtering over that radius.
blocks_shadow <- function(C, hs, R, P, Nrm, Lv, smap_px, soft, light_size = 0) {
  if (!nrow(P) || !nrow(C)) return(rep(1, nrow(P)))
  up <- if (abs(Lv[3]) < 0.9) c(0, 0, 1) else c(1, 0, 0)
  e1 <- unit_vec(c(Lv[2]*up[3] - Lv[3]*up[2], Lv[3]*up[1] - Lv[1]*up[3], Lv[1]*up[2] - Lv[2]*up[1]))
  e2 <- c(Lv[2]*e1[3] - Lv[3]*e1[2], Lv[3]*e1[1] - Lv[1]*e1[3], Lv[1]*e1[2] - Lv[2]*e1[1])
  q1 <- drop(P %*% e1); q2 <- drop(P %*% e2)
  tl  <- tan(light_size*pi/180)
  pad <- 0.1 + soft + 3*tl
  m1 <- min(q1) - pad; m2 <- min(q2) - pad
  ts <- max(max(q1) + pad - m1, max(q2) + pad - m2)/smap_px            # texel size
  sw <- as.integer(ceiling((max(q1) + pad - m1)/ts)) + 1L
  sh <- as.integer(ceiling((max(q2) + pad - m2)/ts)) + 1L
  smap <- rep(-Inf, sw*sh)
  big  <- 1e4
  dl   <- -drop(Lv %*% R)                                            # ray direction in block coordinates
  # only blocks whose shadow can reach the points: inside the map and not
  # entirely below (away from the light) every point
  ext <- function(v) hs*sum(abs(drop(v %*% R)))                      # half extent of each block along v
  ca <- drop(C %*% e1); cb <- drop(C %*% e2); cl <- drop(C %*% Lv)
  ea <- ext(e1); eb <- ext(e2); el <- ext(Lv)
  casters <- which(ca + ea >= m1 & ca - ea <= m1 + sw*ts & cb + eb >= m2 & cb - eb <= m2 + sh*ts &
                   cl + el >= min(drop(P %*% Lv)) - 1)
  for (k in casters) {
    Pk <- block_corners(C[k, ], hs[k], R)
    a <- drop(Pk %*% e1); b <- drop(Pk %*% e2)
    i0 <- max(0L, floor((min(a) - m1)/ts)); i1 <- min(sw - 1L, ceiling((max(a) - m1)/ts))
    j0 <- max(0L, floor((min(b) - m2)/ts)); j1 <- min(sh - 1L, ceiling((max(b) - m2)/ts))
    if (i0 > i1 || j0 > j1) next
    I <- rep(i0:i1, times = j1 - j0 + 1); J <- rep(j0:j1, each = i1 - i0 + 1)
    ua <- m1 + (I + 0.5)*ts; ub <- m2 + (J + 0.5)*ts
    Ox <- ua*e1[1] + ub*e2[1] + big*Lv[1] - C[k, 1]
    Oy <- ua*e1[2] + ub*e2[2] + big*Lv[2] - C[k, 2]
    Oz <- ua*e1[3] + ub*e2[3] + big*Lv[3] - C[k, 3]
    s <- slab(Ox*R[1, 1] + Oy*R[2, 1] + Oz*R[3, 1],
              Ox*R[1, 2] + Oy*R[2, 2] + Oz*R[3, 2],
              Ox*R[1, 3] + Oy*R[2, 3] + Oz*R[3, 3], dl[1], dl[2], dl[3], hs[k])
    hit <- which(is.finite(s$t))
    if (!length(hit)) next
    cell <- I[hit] + J[hit]*sw + 1L
    smap[cell] <- pmax(smap[cell], big - s$t[hit])                   # height toward the light
  }
  ndl <- pmin(1, pmax(0.05, drop(Nrm %*% Lv)))
  Po  <- P + Nrm*(2*ts)                                              # normal offset against acne
  hp  <- drop(Po %*% Lv) + ts*(2 + 2*pmin(10, sqrt(1 - ndl^2)/ndl))  # bias grows at grazing light
  ga  <- (drop(Po %*% e1) - m1)/ts - 0.5; gb <- (drop(Po %*% e2) - m2)/ts - 0.5
  look <- function(ox, oy) {
    ia <- pmin(sw - 1L, pmax(0L, round(ga + ox))); ib <- pmin(sh - 1L, pmax(0L, round(gb + oy)))
    smap[ia + ib*sw + 1L]
  }
  # sample pattern: a spiral disk, turned randomly per point (noise instead of banding)
  ns <- 24L; gi <- 0:(ns - 1L); rr <- sqrt((gi + 0.5)/ns); ph <- gi*2.399963
  th <- stats::runif(nrow(P), 0, 2*pi)
  # 1. blocker search: mean height of the occluders above each point
  sr <- 3*tl/ts; acc <- numeric(nrow(P)); cnt <- numeric(nrow(P))
  if (sr > 0) {
    for (k in seq(1L, ns, by = 2L)) {
      v <- look(rr[k]*cos(ph[k] + th)*sr, rr[k]*sin(ph[k] + th)*sr); occ <- v > hp
      acc <- acc + ifelse(occ, v - hp, 0); cnt <- cnt + occ
    }
  }
  rad <- pmax(soft, tl*ifelse(cnt > 0, acc/pmax(cnt, 1), 0))/ts   # penumbra radius, texels
  # 2. percentage-closer filtering over that radius
  vis <- numeric(nrow(P))
  for (k in seq_len(ns))
    vis <- vis + (look(rr[k]*cos(ph[k] + th)*rad, rr[k]*sin(ph[k] + th)*rad) <= hp)
  vis/ns
}
