.findGallerySource = function() {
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
    message("Skipping source-only gallery explanation test: vignette source is unavailable.")
    return(NULL)
  }

  ## Return
  matches[[1L]]
}

vignettePath = .findGallerySource()

if (!is.null(vignettePath)) {
  vignetteText = paste(readLines(vignettePath, warn = FALSE), collapse = "\n")

  requiredConcepts = c(
    "default before it is rendered",
    "custom text sanitizer",
    "only the row name is treated as trusted LaTeX",
    "vertical rule at the new left edge",
    "requires \\code{\\textbackslash{}usepackage\\{rotating\\}}",
    "position \\code{-1} produces a",
    "\\code{\\textbackslash{}heavyrulewidth}",
    "renderer-specific layout commands rather than semantic table formatting",
    "non-floating table",
    "without claiming unrestricted raw-command parity",
    "rotates the complete floating table",
    "rescales the complete rendered table",
    "Ordinary \\code{p\\{...\\}} columns are fixed-width and left aligned",
    "Columns of type \\code{X} expand to fill the available space",
    "computedCaption = glue(\"Printed on {now}\")"
  )

  stopifnot(all(vapply(
    requiredConcepts,
    grepl,
    logical(1),
    x = vignetteText,
    fixed = TRUE
  )))

  stopifnot(grepl("\\FloatBarrier\n\\newpage\n\\subsection{Column alignment}", vignetteText, fixed = TRUE))
  stopifnot(grepl("library(glue)", vignetteText, fixed = TRUE))
  stopifnot(!grepl("captionTable = xtra_table(Cohort)", vignetteText, fixed = TRUE))
  stopifnot(!grepl("rotatedNames = fixedWidth", vignetteText, fixed = TRUE))
  stopifnot(!grepl("scaledTable = xtra_table", vignetteText, fixed = TRUE))
}
