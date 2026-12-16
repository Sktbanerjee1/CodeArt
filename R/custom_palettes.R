# Your own colours: checking, naming and resolving palettes -------------------

.codeart <- new.env(parent = emptyenv())
.codeart$palettes <- list()

#' Use your own colours in any style
#'
#' Every style accepts your own colours, in two ways:
#' * **Multi:** wherever a multi palette name goes, pass a vector of two or
#'   more colours instead: `multi = c("#0B3954", "#087E8B", "#FF5A5F")` for
#'   shards, cubes, wires, discs, blocks and liquid, or
#'   `palette = c(...)` for pin-field and silk.
#' * **Mono:** set `palette_mode = "mono"` and pass any single colour as
#'   `mono`, e.g. `mono = "#E0457B"` or `mono = "tomato"`. The style builds
#'   the shades from it.
#'
#' Colours can be hex codes (`"#RRGGBB"`) or R colour names (see
#' [grDevices::colors()]).
#'
#' `custom_palette()` checks the colours and can give the palette a short name
#' that is used in file names; without a name, files get a stable label such
#' as `custom-3fa91c`. `register_palette()` keeps a palette for the session,
#' so you can use its name in any style and in [render_variants()], just like
#' a built-in palette.
#'
#' @param colours Two or more colours.
#' @param name A short name: letters, digits, `_` or `-`.
#' @return `custom_palette()`: the colours as hex codes (with the name attached).
#'   `register_palette()`, `unregister_palette()`: the name, invisibly.
#'   `registered_palettes()`: a named list of the registered palettes.
#' @examples
#' beach <- custom_palette(c("#0B3954", "#087E8B", "#BFD7EA", "#FF5A5F"), name = "beach")
#' beach
#' preview_colours(beach)
#' \dontrun{
#' render_cubes(cubes_params(palette_mode = "multi", multi = beach))
#' render_silk(silk_params(palette = beach))
#' render_discs(discs_params(palette_mode = "mono", mono = "tomato"))
#'
#' register_palette("beach", beach)
#' render_variants(render_discs, discs_params(), multi = c("beach", "sorbet"))
#' }
#' @name custom_palettes
NULL

#' @rdname custom_palettes
#' @export
custom_palette <- function(colours, name = NULL) {
  hex <- check_colours(colours, min_n = 2, what = "colours")
  if (!is.null(name)) attr(hex, "palette_name") <- check_palette_name(name)
  hex
}

#' @rdname custom_palettes
#' @export
register_palette <- function(name, colours) {
  name <- check_palette_name(name)
  builtin <- c(names(MULTI_PALETTES), names(LIQUID_PALETTES), names(SILK_PALETTES),
               names(PINFIELD_PALETTES), names(MONO_COLOURS))
  if (name %in% builtin)
    stop("\"", name, "\" is already a built-in palette or colour; pick another name", call. = FALSE)
  hex <- check_colours(colours, min_n = 2, what = "colours")
  attr(hex, "palette_name") <- name
  .codeart$palettes[[name]] <- hex
  invisible(name)
}

#' @rdname custom_palettes
#' @export
registered_palettes <- function() .codeart$palettes

#' @rdname custom_palettes
#' @export
unregister_palette <- function(name) {
  .codeart$palettes[[name]] <- NULL
  invisible(name)
}

# ---- internals ---------------------------------------------------------------

check_palette_name <- function(name) {
  if (!(is.character(name) && length(name) == 1 && !is.na(name) && grepl("^[A-Za-z0-9_-]+$", name)))
    stop("a palette name must be one word of letters, digits, '_' or '-'", call. = FALSE)
  name
}

# validate colours; returns plain upper-case hex codes (no alpha)
check_colours <- function(x, min_n = 1, what = "colours") {
  need <- if (min_n > 1) paste("at least", min_n, "colours") else "one colour"
  hint <- " (hex codes like \"#E0457B\" or R colour names like \"tomato\")"
  if (!is.character(x) || length(x) < min_n || anyNA(x) || (min_n == 1 && length(x) != 1))
    stop(what, " must be ", need, hint, call. = FALSE)
  ok <- vapply(x, function(v) {
    m <- tryCatch(decode_colour(v), error = function(e) NULL)
    !is.null(m) && !anyNA(m)
  }, logical(1))
  if (!all(ok))
    stop(what, ": not a colour: ", paste0("\"", x[!ok], "\"", collapse = ", "), hint, call. = FALSE)
  unname(encode_colour(decode_colour(unname(x))))
}

# a multi palette: built-in or registered name, or a vector of colours
resolve_multi <- function(multi, what = "multi", also = character()) {
  if (is.character(multi) && length(multi) == 1 && !is.na(multi)) {
    if (multi %in% names(MULTI_PALETTES)) return(MULTI_PALETTES[[multi]])
    if (multi %in% names(.codeart$palettes)) return(.codeart$palettes[[multi]])
    known <- c(also, names(MULTI_PALETTES), names(.codeart$palettes))
    stop(what, " must be one of: ", paste(known, collapse = ", "),
         " (or a vector of two or more colours, or a palette from register_palette())", call. = FALSE)
  }
  check_colours(multi, min_n = 2, what = what)
}

# a mono base colour: a MONO_COLOURS name or any single colour
resolve_mono <- function(mono) {
  if (is.character(mono) && length(mono) == 1 && !is.na(mono) && mono %in% names(MONO_COLOURS))
    return(MONO_COLOURS[[mono]])
  if (!(is.character(mono) && length(mono) == 1))
    stop("mono must be one colour: a name from MONO_COLOURS (", paste(names(MONO_COLOURS), collapse = ", "),
         "), a hex code or an R colour name", call. = FALSE)
  check_colours(mono, min_n = 1, what = "mono")
}

# label for file names: a palette name, the attached name, or custom-<hash>
palette_label <- function(x) {
  nm <- attr(x, "palette_name", exact = TRUE)
  if (!is.null(nm)) return(nm)
  if (is.character(x) && length(x) == 1) return(gsub("[^A-Za-z0-9_-]", "", x))
  hex <- tryCatch(check_colours(x, min_n = 2), error = function(e) as.character(x))
  paste0("custom-", colour_hash(hex))
}

# short, stable hash of a set of colours (same colours = same label)
colour_hash <- function(cols) {
  v <- utf8ToInt(toupper(paste(cols, collapse = "")))
  h <- 7
  for (b in v) h <- (h*31 + b) %% 16777213
  sprintf("%06x", as.integer(h))
}

# palette label of a style that has palette_mode + mono + (multi or palette)
style_id <- function(P, multi_key = "multi") {
  if (identical(P$palette_mode, "mono")) paste0("mono-", palette_label(P$mono)) else palette_label(P[[multi_key]])
}

check_palette_mode <- function(m) {
  if (!(is.character(m) && length(m) == 1 && m %in% c("mono", "multi")))
    stop("palette_mode must be \"mono\" or \"multi\"", call. = FALSE)
  invisible(m)
}
