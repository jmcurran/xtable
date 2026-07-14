.findGalleryLayoutSource = function() {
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
    message("Skipping source-only gallery layout test: vignette source is unavailable.")
    return(NULL)
  }

  ## Return
  matches[[1L]]
}

vignettePath = .findGalleryLayoutSource()

if (!is.null(vignettePath)) {
  vignetteText = paste(readLines(vignettePath, warn = FALSE), collapse = "\n")

  requiredLayoutFragments = c(
    "\\usepackage{placeins}",
    "<<e32a, results='asis'>>=",
    "uncentered\n@\n\n\\FloatBarrier\n\n<<e32b, results='asis'>>=",
    "centered\n@\n\n\\FloatBarrier\n\\newpage\n\\subsection{Column alignment}",
    "flatCompactDisplay = gsub(",
    "renderer output itself is unchanged",
    "sessionLines = capture.output(sessionInfo())",
    "strwrap(sessionLines, width = 76, exdent = 2)",
    "\\code{\\textbackslash{}toprule}"
  )

  stopifnot(all(vapply(
    requiredLayoutFragments,
    grepl,
    logical(1),
    x = vignetteText,
    fixed = TRUE
  )))

  stopifnot(!grepl("\\clearpage\n\\section{Format examples}", vignetteText, fixed = TRUE))
  stopifnot(!grepl("\\footnotesize", vignetteText, fixed = TRUE))
  stopifnot(!grepl("\\setlength{\\tabcolsep}{4pt}", vignetteText, fixed = TRUE))
}
