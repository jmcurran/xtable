#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) {
  stop("Usage: check-stage15-source-equivalence.R BEFORE_R_DIR AFTER_R_DIR",
       call. = FALSE)
}

before.dir <- args[[1]]
after.dir <- args[[2]]

before.files <- sort(list.files(before.dir, pattern = "[.]R$"))
after.files <- sort(list.files(after.dir, pattern = "[.]R$"))

if (!identical(before.files, after.files)) {
  stop("The R source file set changed during Stage 15.", call. = FALSE)
}

for (file in before.files) {
  before <- parse(file.path(before.dir, file), keep.source = FALSE)
  after <- parse(file.path(after.dir, file), keep.source = FALSE)

  if (!identical(before, after)) {
    stop("Parsed expressions differ for ", file, ".", call. = FALSE)
  }
}

cat("Stage 15 parsed-source equivalence checks passed for ",
    length(before.files), " R files.\n", sep = "")
