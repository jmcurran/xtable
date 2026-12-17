#!/usr/bin/env Rscript

# Check copied examples against the canonical source. Header options may differ
# by output format, but the parsed R expressions must match unless an explicit
# adaptation is recorded in the DOCX source. No rendered text is scraped.
checkDocxGalleryReference = function(packageRoot, writeReport = FALSE) {
  readChunks = function(path, markdown = FALSE) {
    lines = readLines(path, warn = FALSE)
    starts = if (markdown) "^```\\{r[ ,}]" else "^<<"
    chunks = list()
    section = character(3)
    i = 1L
    while (i <= length(lines)) {
      line = lines[[i]]
      if (!markdown && grepl("^\\\\(sub)*section\\{", line)) {
        level = if (startsWith(line, "\\subsubsection")) 3L else
          if (startsWith(line, "\\subsection")) 2L else 1L
        title = sub("^\\\\(sub)*section\\{(.*)\\}$", "\\2", line)
        section[level:3L] = ""
        section[[level]] = title
      }
      if (grepl(starts, line)) {
        label = if (markdown) sub("^```\\{r[ ]*([^, }]+).*", "\\1", line) else
          sub("^<<([^,>]+).*", "\\1", line)
        ending = if (markdown) "^```$" else "^@"
        remainder = seq.int(i + 1L, length(lines))
        end = remainder[which(grepl(ending, lines[remainder]))[[1L]]]
        code = if (end > i + 1L) lines[seq.int(i + 1L, end - 1L)] else character()
        if (label %in% names(chunks)) stop("Duplicate chunk label: ", label, call. = FALSE)
        chunks[[label]] = list(code = code,
          section = paste(section[nzchar(section)], collapse = " / "))
        i = end
      }
      i = i + 1L
    }
    list(chunks = chunks, lines = lines)
  }
  reference = readChunks(file.path(packageRoot, "vignettes", "xtraTableGallery.Rnw"))
  word = readChunks(file.path(packageRoot, "tools", "xtraTableDocxGallery.Rmd"), TRUE)
  seedCalls = function(code) {
    expressions = as.list(parse(text = code, keep.source = FALSE))
    Filter(function(expression) is.call(expression) &&
      identical(expression[[1L]], as.name("set.seed")), expressions)
  }
  if (!identical(seedCalls(reference$chunks$setup$code), seedCalls(word$chunks$setup$code))) {
    stop("The DOCX random seed differs from the reference setup.", call. = FALSE)
  }
  reference$chunks$setup = NULL
  word$chunks$setup = NULL
  word$chunks[["restore-options"]] = NULL
  unknown = setdiff(names(word$chunks), names(reference$chunks))
  if (length(unknown)) stop("Unmapped Word chunks: ", paste(unknown, collapse = ", "), call. = FALSE)
  adaptedLines = grep("^<!-- REFERENCE-ADAPTATION: ", word$lines, value = TRUE)
  adapted = sub("^<!-- REFERENCE-ADAPTATION: ([^;]+);.*", "\\1", adaptedLines)
  if (any(!adapted %in% names(word$chunks))) stop("Adaptation names an absent chunk.", call. = FALSE)
  rows = lapply(names(reference$chunks), function(label) {
    status = "Pending"
    note = ""
    if (label %in% names(word$chunks)) {
      if (label %in% adapted) {
        status = "Adapted"
        note = sub("^<!-- REFERENCE-ADAPTATION: [^;]+; (.*) -->$", "\\1",
          adaptedLines[match(label, adapted)])
      } else {
        sourceCode = parse(text = reference$chunks[[label]]$code, keep.source = FALSE)
        wordCode = parse(text = word$chunks[[label]]$code, keep.source = FALSE)
        if (!identical(sourceCode, wordCode)) {
          stop("DOCX example differs from its reference: ", label,
            ". Match the source or document the native Word adaptation.", call. = FALSE)
        }
        status = "Matched"
      }
    }
    data.frame(chunk = label, section = reference$chunks[[label]]$section,
      status = status, note = note, stringsAsFactors = FALSE)
  })
  coverage = do.call(rbind, rows)
  counts = table(factor(coverage$status, levels = c("Matched", "Adapted", "Pending")))
  message("DOCX reference coverage: ", counts[[1L]], " matched, ",
    counts[[2L]], " adapted, ", counts[[3L]], " pending R chunks.")
  if (writeReport) {
    report = c("# xtra_table DOCX gallery coverage", "",
      "Reference: `vignettes/xtraTableGallery.Rnw`. Word source: `tools/xtraTableDocxGallery.Rmd`.", "",
      paste0("R example chunks: **", counts[[1L]], " matched, ", counts[[2L]],
        " adapted, ", counts[[3L]], " pending**. Setup chunks are excluded."), "",
      "Matched means the parsed R expressions are identical to the reference.",
      "The setup random seed is checked separately. Word console summaries use a narrower line width.",
      "It does not establish visual parity; native-table output and Word layout are checked separately.", "",
      "Regenerate with `Rscript --vanilla tools/check-docx-gallery-reference.R --report`.", "",
      "| Reference chunk | Section | Status | Adaptation |", "| --- | --- | --- | --- |",
      vapply(seq_len(nrow(coverage)), function(i) {
        row = coverage[i, ]
        paste0("| `", row$chunk, "` | ", row$section, " | ", row$status, " | ", row$note, " |")
      }, character(1)))
    connection = file(file.path(packageRoot, "review", "xtra-table-docx-coverage.md"), "wb")
    tryCatch(writeLines(report, connection, useBytes = TRUE), finally = close(connection))
  }
  invisible(coverage)
}

if (sys.nframe() == 0L) {
  script = sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[[1L]])
  root = normalizePath(file.path(dirname(script), ".."), winslash = "/", mustWork = TRUE)
  checkDocxGalleryReference(root, "--report" %in% commandArgs(trailingOnly = TRUE))
}
