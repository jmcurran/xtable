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
      "Skipping source-only UTF-8 gallery test: ",
      "vignette source is unavailable."
    )
    return(NULL)
  }

  ## Return
  matches[[1L]]
}

vignettePath = .findGalleryVignette()

if (!is.null(vignettePath)) {
  vignette = readLines(vignettePath, warn = FALSE)
  text = paste(vignette, collapse = "\n")

  stopifnot(grepl('set_latex_math_style_exponents\\("UTF-8"\\)', text))
  stopifnot(grepl('sprintf\\("\\\\\\\\u%04X", codePoint\\)', text))
  stopifnot(grepl('This gallery is built', text, fixed = TRUE))
  stopifnot(grepl(
    'with pdfLaTeX, which cannot typeset all of those characters without additional',
    text,
    fixed = TRUE
  ))
  stopifnot(!grepl(
    "<<e25-utf8, results='asis'>>=\nxtra_table",
    text,
    fixed = TRUE
  ))
}
