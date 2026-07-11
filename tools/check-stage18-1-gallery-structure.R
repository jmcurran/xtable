expected_hash <- "0c83583146bdce07abd309d896fd051df62d8ce469782d1179c163c90aed5de4"
original <- "vignettes/xtableGallery.Rnw"
parallel <- "vignettes/xtraTableGallery.Rnw"
audit <- "review/stage18.1-parallel-gallery-audit.md"

stopifnot(file.exists(original), file.exists(parallel), file.exists(audit))

hash <- unname(tools::md5sum(original))
# SHA-256 is checked through shasum below because base R's md5sum is portable.
sha <- system2("shasum", c("-a", "256", original), stdout = TRUE)
stopifnot(startsWith(sha, expected_hash))

extract_headings <- function(path) {
  lines <- readLines(path, warn = FALSE)
  lines[grepl("^\\\\(section|subsection|subsubsection)\\{", lines)]
}

stopifnot(identical(extract_headings(original), extract_headings(parallel)))

parallel_lines <- readLines(parallel, warn = FALSE)
markers <- sub("^% STAGE18-EXAMPLE: ", "", grep(
  "^% STAGE18-EXAMPLE: E[0-9]{2}$", parallel_lines, value = TRUE
))
expected <- sprintf("E%02d", seq_len(64))
stopifnot(identical(markers, expected))

audit_lines <- readLines(audit, warn = FALSE)
for (id in expected) {
  stopifnot(any(grepl(paste0("^\\| ", id, " \\|"), audit_lines)))
}

chunks <- grep("^<<", parallel_lines, value = TRUE)
stopifnot(identical(chunks, "<<setup, include=FALSE>>="))

cat("Stage 18.1 gallery structure check passed.\n")
