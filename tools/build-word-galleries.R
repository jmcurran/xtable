#!/usr/bin/env Rscript

# From the repository root:
# Rscript --vanilla tools/build-word-galleries.R [output-directory]
# Install the optional dependencies first; the checkout itself is installed in
# a temporary library so the galleries always exercise the current source.
buildWordGalleries = function(outputDirectory = file.path("build", "word")) {
  required = c("flextable", "officer", "knitr", "rmarkdown", "xml2", "zoo", "survival")
  missing = required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) {
    stop("Install these packages first: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  if (utils::packageVersion("flextable") < "0.10.1") {
    stop("flextable 0.10.1 or newer is required.", call. = FALSE)
  }
  if (!rmarkdown::pandoc_available()) stop("Pandoc is required.", call. = FALSE)
  packageRoot = normalizePath(".", winslash = "/", mustWork = TRUE)
  if (!file.exists(file.path(packageRoot, "R", "xtra-table-docx.R"))) {
    stop("Run this script from the xtable repository root.", call. = FALSE)
  }
  if ("xtable" %in% loadedNamespaces()) {
    stop("Run in a fresh R session so the checkout can be installed and loaded.", call. = FALSE)
  }
  referenceCheck = new.env(parent = globalenv())
  sys.source(file.path(packageRoot, "tools", "check-docx-gallery-reference.R"), referenceCheck)
  referenceCheck$checkDocxGalleryReference(packageRoot)
  dir.create(outputDirectory, recursive = TRUE, showWarnings = FALSE)
  outputDirectory = normalizePath(outputDirectory, winslash = "/", mustWork = TRUE)
  libraryDirectory = tempfile("xtable-word-library-")
  dir.create(libraryDirectory)
  on.exit(unlink(libraryDirectory, recursive = TRUE), add = TRUE)
  oldLibraries = .libPaths()
  on.exit(.libPaths(oldLibraries), add = TRUE)
  status = system2(file.path(R.home("bin"), "R"), c(
    "CMD", "INSTALL", "--no-multiarch", "-l", shQuote(libraryDirectory), shQuote(packageRoot)
  ))
  if (status != 0L) stop("Could not install the checkout.", call. = FALSE)
  .libPaths(c(libraryDirectory, oldLibraries))
  sys.source(file.path(packageRoot, "tests", "test.xtra_table.docx-renderer.R"),
    envir = new.env(parent = globalenv()))
  flatCheck = new.env(parent = globalenv())
  sys.source(file.path(packageRoot, "tools", "check-docx-flat-tables.R"), flatCheck)
  flatCheck$checkDocxFlatTables(packageRoot)
  galleries = c("xtraTableDocxGallery.Rmd", "OtherPackagesWordGallery.Rmd",
    "margintableWordGallery.Rmd")
  outputs = vapply(galleries, function(gallery) {
    intermediates = tempfile("xtable-word-intermediates-")
    dir.create(intermediates)
    on.exit(unlink(intermediates, recursive = TRUE), add = TRUE)
    rmarkdown::render(file.path(packageRoot, "tools", gallery),
      output_dir = outputDirectory, intermediates_dir = intermediates,
      envir = new.env(parent = globalenv()), quiet = TRUE)
  }, character(1))
  message("Built Word galleries:\n", paste(outputs, collapse = "\n"))
  invisible(outputs)
}

arguments = commandArgs(trailingOnly = TRUE)
if (length(arguments) > 1L) stop("Usage: build-word-galleries.R [output-directory]")
if (length(arguments)) buildWordGalleries(arguments[[1]]) else buildWordGalleries()
