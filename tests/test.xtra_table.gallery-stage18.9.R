.findGalleryVignette = function() {
  packageDir = Sys.getenv("R_PACKAGE_DIR", unset = "")
  candidates = c(
    file.path("vignettes", "xtraTableGallery.Rnw"),
    file.path("..", "vignettes", "xtraTableGallery.Rnw")
  )

  if (nzchar(packageDir)) {
    candidates = c(
      candidates,
      file.path(packageDir, "vignettes", "xtraTableGallery.Rnw")
    )
  }

  matches = candidates[file.exists(candidates)]

  if (length(matches) == 0L) {
    message(
      "Skipping source-only Stage 18.9 gallery test: ",
      "vignette source is unavailable."
    )
    return(NULL)
  }

  ## Return
  matches[[1L]]
}

vignettePath = .findGalleryVignette()

if (!is.null(vignettePath)) {
  vignetteText = paste(readLines(vignettePath, warn = FALSE), collapse = "\n")

  defaultExample = paste(
    "xtra_table(dat)",
    sep = "\n"
  )
  automaticExample = paste(
    "xtra_table(dat) |>",
    "  set_alignment() |>",
    "  format_digits() |>",
    "  set_display()",
    sep = "\n"
  )
  explicitExample = paste(
    "xtra_table(dat) |>",
    "  set_alignment(\"*{6}{r}\") |>",
    "  format_digits(2) |>",
    "  set_display(\"*{6}{f}\")",
    sep = "\n"
  )
  historicalPipeline = paste(
    "set_alignment(xalign(dat, pad = FALSE)) |>",
    "  format_digits(xdigits(dat, pad = FALSE)) |>",
    "  set_display(xdisplay(dat, pad = FALSE))",
    sep = "\n"
  )

  defaultPosition = regexpr(defaultExample, vignetteText, fixed = TRUE)[1L]
  automaticPosition = regexpr(automaticExample, vignetteText, fixed = TRUE)[1L]
  explicitPosition = regexpr(explicitExample, vignetteText, fixed = TRUE)[1L]

  stopifnot(defaultPosition > 0L)
  stopifnot(automaticPosition > defaultPosition)
  stopifnot(explicitPosition > automaticPosition)
  stopifnot(!grepl(historicalPipeline, vignetteText, fixed = TRUE))
  stopifnot(grepl(
    "historical \\code{xalign}, \\code{xdigits}, and \\code{xdisplay} helpers",
    vignetteText,
    fixed = TRUE
  ))
}
