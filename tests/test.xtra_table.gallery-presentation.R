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
      "Skipping source-only gallery structure test: ",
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

  stopifnot(grepl(
    "The default formatting is deliberately general",
    vignetteText,
    fixed = TRUE
  ))
  stopifnot(grepl(
    "The no-argument formatting verbs inspect the data already stored in the",
    vignetteText,
    fixed = TRUE
  ))
  stopifnot(grepl(
    "historical \\code{xalign}, \\code{xdigits}, and \\code{xdisplay} helpers",
    vignetteText,
    fixed = TRUE
  ))
  stopifnot(grepl(
    "<<e25-utf8-code, eval=FALSE>>=",
    vignetteText,
    fixed = TRUE
  ))
  stopifnot(grepl(
    "<<e25-utf8-output, echo=FALSE, results='asis'>>=",
    vignetteText,
    fixed = TRUE
  ))
  stopifnot(!grepl(
    "<<e25-utf8, results='asis'>>=",
    vignetteText,
    fixed = TRUE
  ))
  stopifnot(!grepl(
    "The original gallery first shows the default table.",
    vignetteText,
    fixed = TRUE
  ))
  stopifnot(!grepl(
    "The same inferred formatting is available directly from the verbs",
    vignetteText,
    fixed = TRUE
  ))
}
