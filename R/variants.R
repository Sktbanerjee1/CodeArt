#' Render a batch of variants
#'
#' Renders every combination of the values given in `...`, starting from a
#' base parameter list. Settings that are not already part of the automatic
#' file name (anything other than palette, mono, multi, palette_mode and
#' aspect) are added to it as a suffix, so no render overwrites another.
#'
#' @param render_fun Any `render_*()` function, e.g. [render_silk()] or [render_discs()].
#' @param params Base settings from the matching `*_params()` function.
#' @param ... Named vectors of values to vary, e.g. `palette = names(SILK_PALETTES)`.
#'   To vary your own colours, give a list: `multi = list(c("#0B3954", "#FF5A5F"), "sunset")`.
#' @param clean `TRUE` to render without watermark.
#' @return Character vector of PNG paths, invisibly.
#' @examples
#' \dontrun{
#' render_variants(render_silk, silk_params(), palette = names(SILK_PALETTES))
#' render_variants(render_cubes, cubes_params(), mono = names(MONO_COLOURS), clean = TRUE)
#' render_variants(render_shards, shards_params(), seed = 1:6)
#' }
#' @export
render_variants <- function(render_fun, params, ..., clean = FALSE) {
  vary <- list(...)
  if (!length(vary) || is.null(names(vary)) || any(names(vary) == ""))
    stop("give named vectors to vary, e.g. palette = c(\"nebula\", \"ocean\")", call. = FALSE)
  bad <- setdiff(names(vary), names(params))
  if (length(bad)) stop("unknown parameter(s): ", paste(bad, collapse = ", "), call. = FALSE)

  in_name <- c("palette", "mono", "multi", "palette_mode", "aspect")
  idx   <- expand.grid(lapply(vary, seq_along), KEEP.OUT.ATTRS = FALSE)   # works for lists too
  paths <- character(nrow(idx))
  label <- function(v) if (length(v) == 1) as.character(v) else palette_label(v)
  for (i in seq_len(nrow(idx))) {
    p <- params
    val <- lapply(names(vary), function(k) vary[[k]][[idx[i, k]]]); names(val) <- names(vary)
    for (key in names(val)) p[key] <- list(val[[key]])
    extra <- setdiff(names(val), in_name)
    if (length(extra))
      p$suffix <- paste0(params$suffix, paste0("_", extra, "-", vapply(extra, function(k) label(val[[k]]), ""), collapse = ""))
    paths[i] <- render_fun(p, clean = clean)
  }
  invisible(paths)
}
