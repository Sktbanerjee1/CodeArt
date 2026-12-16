# Your own colours in every style --------------------------------------------------

cp_small <- list(W = 2, dpi = 60, out_dir = tempdir())
my_cols  <- c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F")

# tiny settings per style, and the name of its multi setting
styles <- list(
  pinfield = list(fun = render_pinfield, par = pinfield_params, key = "palette", prefix = "chromatic_pinfield",
                  small = list(nx = 40, ny = 40)),
  silk     = list(fun = render_silk,     par = silk_params,     key = "palette", prefix = "silk_flow",
                  small = list(compute_px = 120)),
  shards   = list(fun = render_shards,   par = shards_params,   key = "multi",   prefix = "crystal_shards",
                  small = list(n_layers = 3, size = c(0.3, 0.1))),
  cubes    = list(fun = render_cubes,    par = cubes_params,    key = "multi",   prefix = "iso_cubes",
                  small = list(compute_px = 120)),
  wires    = list(fun = render_wires,    par = wires_params,    key = "multi",   prefix = "wire_flow",
                  small = list(nx = 40, ny = 40, n_wires = 60, steps = 40)),
  discs    = list(fun = render_discs,    par = discs_params,    key = "multi",   prefix = "split_discs",
                  small = list(compute_px = 120)),
  blocks   = list(fun = render_blocks,   par = blocks_params,   key = "multi",   prefix = "floating_blocks",
                  small = list(compute_px = 80, smap_px = 128)),
  liquid   = list(fun = render_liquid,   par = liquid_params,   key = "multi",   prefix = "liquid_neon",
                  small = list(compute_px = 80))
)
make <- function(st, ...) do.call(st$par, c(cp_small, st$small, list(...)))

# ---- checking and naming ----------------------------------------------------------

test_that("custom_palette checks colours and returns hex codes", {
  p <- custom_palette(c("#0b3954", "tomato", "white"), name = "beach")
  expect_equal(as.character(p), c("#0B3954", "#FF6347", "#FFFFFF"))
  expect_equal(attr(p, "palette_name"), "beach")
  expect_error(custom_palette("#0B3954"), "at least 2 colours")
  expect_error(custom_palette(c("#0B3954", "nocolour", "#12")), "not a colour: \"nocolour\", \"#12\"")
  expect_error(custom_palette(c("#0B3954", NA)), "at least 2 colours")
  expect_error(custom_palette(my_cols, name = "my beach"), "one word")
})

test_that("register_palette makes a name usable everywhere", {
  on.exit(unregister_palette("beach_test"), add = TRUE)
  register_palette("beach_test", my_cols)
  expect_true("beach_test" %in% names(registered_palettes()))
  expect_true("beach_test" %in% list_palettes()$registered)
  expect_equal(as.character(codeart:::resolve_multi("beach_test")), my_cols)
  expect_length(tone_palette("multi", multi = "beach_test", n = 6), 6)
  expect_error(register_palette("sunset", my_cols), "built-in")
  expect_error(register_palette("teal", my_cols), "built-in")
  unregister_palette("beach_test")
  expect_false("beach_test" %in% names(registered_palettes()))
  expect_error(codeart:::resolve_multi("beach_test"), "multi must be one of")
})

test_that("file labels: names, attached names, or a stable hash", {
  lab <- codeart:::palette_label
  expect_equal(lab("sunset"), "sunset")
  expect_equal(lab("#E0457B"), "E0457B")
  expect_equal(lab(custom_palette(my_cols, name = "beach")), "beach")
  expect_match(lab(my_cols), "^custom-[0-9a-f]{6}$")
  expect_equal(lab(my_cols), lab(tolower(my_cols)))                  # same colours, same label
  expect_false(lab(my_cols) == lab(rev(my_cols)))                    # order matters
})

test_that("mono accepts preset names, hex codes and R colour names", {
  expect_length(tone_palette("mono", "tomato", n = 4), 4)
  expect_length(tone_palette("mono", "#2EC4B6", n = 4), 4)
  expect_error(tone_palette("mono", "nocolour"), "not a colour")
  expect_error(tone_palette("mono", c("red", "blue")), "mono must be one colour")
})

test_that("custom multi palettes are sorted dark to light for shading styles", {
  pal <- tone_palette("multi", multi = rev(my_cols), n = 4)
  L <- farver::decode_colour(pal, to = "lab")[, 1]
  expect_true(all(diff(L) > 0))
})

# ---- pin-field and silk: background colours -----------------------------------

test_that("pin-field: presets keep their colours, others get matching dark/light ones", {
  pre <- codeart:::pinfield_palette(pinfield_params())
  expect_equal(pre$fixed, PINFIELD_PALETTES$chromatic$fixed)
  cu  <- codeart:::pinfield_palette(pinfield_params(palette = my_cols))
  expect_equal(cu$ramp, my_cols)
  L <- unname(farver::decode_colour(unname(cu$fixed[c("bg", "valley", "tip")]), to = "lab")[, 1])
  expect_lt(L[1], 12); expect_lt(L[2], 35); expect_gt(L[3], 90)
  mo  <- codeart:::pinfield_palette(pinfield_params(palette_mode = "mono", mono = "tomato", n_tones = 6))
  expect_length(mo$ramp, 6)
  ov  <- codeart:::pinfield_palette(pinfield_params(palette = "aurora", bg = "black", tip = "#FFFFFF"))
  expect_equal(ov$fixed[["bg"]], "#000000"); expect_equal(ov$fixed[["tip"]], "#FFFFFF")
  expect_equal(ov$fixed[["valley"]], PINFIELD_PALETTES$aurora$fixed[["valley"]])
  expect_error(codeart:::pinfield_palette(pinfield_params(palette = "nope")), "palette must be one of: chromatic")
  expect_error(codeart:::pinfield_palette(pinfield_params(palette_mode = "duo")), "palette_mode must be")
})

test_that("silk: presets keep their background, others get a deep tint", {
  expect_equal(codeart:::silk_palette(silk_params())$bg, SILK_PALETTES$nebula$bg)
  cu <- codeart:::silk_palette(silk_params(palette = my_cols))
  expect_equal(cu$ramp, my_cols)
  expect_lt(farver::decode_colour(cu$bg, to = "lab")[1, 1], 8)
  expect_length(codeart:::silk_palette(silk_params(palette_mode = "mono", mono = "#2EC4B6"))$ramp, 5)
  expect_equal(codeart:::silk_palette(silk_params(palette = "sunset", bg = "#101010"))$bg, "#101010")
  expect_equal(codeart:::silk_palette(silk_params(palette = "jade_night"))$ramp, MULTI_PALETTES$jade_night)
})

test_that("liquid: your own colours loop in the order given", {
  expect_equal(as.character(codeart:::liquid_colours(liquid_params(multi = my_cols))), my_cols)
  expect_error(codeart:::check_liquid(liquid_params(multi = c("#000000", "nope"))), "not a colour")
})

test_that("discs and blocks use every colour of a custom palette by default", {
  expect_length(codeart:::discs_palette(discs_params(multi = my_cols)), 4)
  expect_length(codeart:::blocks_palette(blocks_params(multi = c(my_cols, "#FFFFFF"))), 5)
})

# ---- every style renders with your own colours ------------------------------------

test_that("every style renders a custom multi palette, named in the file", {
  beach <- custom_palette(my_cols, name = "beach")
  for (nm in names(styles)) {
    st <- styles[[nm]]
    args <- list(palette_mode = "multi"); args[[st$key]] <- beach
    f <- suppressMessages(st$fun(do.call(make, c(list(st), args))))
    expect_true(file.exists(f), info = nm)
    expect_match(basename(f), paste0("^", st$prefix, "_beach_"), info = nm)
    args[[st$key]] <- my_cols                                         # unnamed: hash label
    f <- suppressMessages(st$fun(do.call(make, c(list(st), args))))
    expect_match(basename(f), paste0("^", st$prefix, "_custom-[0-9a-f]{6}_"), info = nm)
  }
})

test_that("every style renders a custom mono colour", {
  for (nm in names(styles)) {
    st <- styles[[nm]]
    f <- suppressMessages(st$fun(make(st, palette_mode = "mono", mono = "#E0457B")))
    expect_true(file.exists(f), info = nm)
    expect_match(basename(f), paste0("^", st$prefix, "_mono-E0457B_"), info = nm)
    f <- suppressMessages(st$fun(make(st, palette_mode = "mono", mono = "tomato")))
    expect_match(basename(f), "_mono-tomato_", info = nm)
  }
})

test_that("bad colours stop with a clear message in every style", {
  for (nm in names(styles)) {
    st <- styles[[nm]]
    args <- list(palette_mode = "multi"); args[[st$key]] <- c("#000000", "not-a-colour")
    expect_error(st$fun(do.call(make, c(list(st), args))), "not a colour", info = nm)
  }
})

test_that("render_variants takes a list of palettes, own and built-in", {
  st <- styles$discs
  p  <- make(st, compute_px = 60)
  f  <- suppressMessages(render_variants(render_discs, p,
          multi = list(custom_palette(my_cols, name = "beach"), my_cols, "sorbet")))
  expect_length(unique(f), 3)
  expect_true(all(file.exists(f)))
  expect_match(basename(f[1]), "_beach_"); expect_match(basename(f[3]), "_sorbet_")
})
