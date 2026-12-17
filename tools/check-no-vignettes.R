#!/usr/bin/env Rscript

# Run the xtable development check used for the staged modernisation work.
#
# The check is performed on a temporary package copy with all vignette source,
# installed vignette output, and cached vignette metadata removed. This keeps
# the package working tree untouched and avoids R versions that inspect
# vignette metadata even when --ignore-vignettes is supplied.

if (!requireNamespace("devtools", quietly = TRUE)) {
  stop("The devtools package is required to run this check.", call. = FALSE)
}

packageRoot = normalizePath(".", winslash = "/", mustWork = TRUE)
temporaryRoot = tempfile("xtable-check-no-vignettes-")
temporaryPackage = file.path(temporaryRoot, "xtable")

dir.create(temporaryPackage, recursive = TRUE)
on.exit(unlink(temporaryRoot, recursive = TRUE, force = TRUE), add = TRUE)

files = list.files(
  packageRoot,
  all.files = TRUE,
  no.. = TRUE,
  full.names = TRUE
)

excludedNames = c(
  ".git",
  ".stage-lib",
  "xtable.Rcheck",
  "xtable.html",
  "xtable.tex"
)
files = files[!basename(files) %in% excludedNames]

copied = file.copy(
  files,
  temporaryPackage,
  recursive = TRUE,
  copy.date = TRUE
)

if (!all(copied)) {
  stop("Could not create the temporary package copy.", call. = FALSE)
}

descriptionFile = file.path(temporaryPackage, "DESCRIPTION")
descriptionLines = readLines(descriptionFile, warn = FALSE)
descriptionLines = descriptionLines[!grepl("^VignetteBuilder:", descriptionLines)]
writeLines(descriptionLines, descriptionFile, useBytes = TRUE)

unlink(file.path(temporaryPackage, "vignettes"), recursive = TRUE, force = TRUE)
unlink(file.path(temporaryPackage, "inst", "doc"), recursive = TRUE, force = TRUE)
unlink(file.path(temporaryPackage, "build"), recursive = TRUE, force = TRUE)
unlink(file.path(temporaryPackage, "MD5"), force = TRUE)

oldWorkingDirectory = getwd()
on.exit(setwd(oldWorkingDirectory), add = TRUE)
setwd(temporaryRoot)

devtools::check(
  pkg = temporaryPackage,
  document = FALSE,
  build_args = "--no-build-vignettes",
  args = c("--ignore-vignettes", "--no-manual")
)
