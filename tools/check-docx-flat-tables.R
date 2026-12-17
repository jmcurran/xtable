#!/usr/bin/env Rscript

# Check the semantic equivalence of the Word adaptations separately from the
# literal R-expression comparison in check-docx-gallery-reference.R.
checkDocxFlatTables = function(packageRoot) {
  library(xtable)
  for (package in c("flextable", "xml2")) {
    if (!requireNamespace(package, quietly = TRUE)) {
      stop("Install ", package, " to check Word flat-table output.", call. = FALSE)
    }
  }
  evaluateChunks = function(path, markdown = FALSE) {
    lines = readLines(path, warn = FALSE)
    environment = new.env(parent = globalenv())
    values = list()
    for (label in paste0("e", 15:20)) {
      startPattern = if (markdown) paste0("^```\\{r ", label, "[,}]") else
        paste0("^<<", label, "[,>]")
      start = grep(startPattern, lines)
      if (length(start) != 1L) stop("Missing or duplicate flat-table chunk: ", label, call. = FALSE)
      remainder = seq.int(start + 1L, length(lines))
      endPattern = if (markdown) "^```$" else "^@"
      end = remainder[which(grepl(endPattern, lines[remainder]))[[1L]]]
      code = lines[seq.int(start + 1L, end - 1L)]
      invisible(capture.output(value <- eval(parse(text = code), environment)))
      values[label] = list(value)
    }
    list(environment = environment, values = values)
  }
  reference = evaluateChunks(file.path(packageRoot, "vignettes", "xtraTableGallery.Rnw"))
  word = evaluateChunks(file.path(packageRoot, "tools", "xtraTableDocxGallery.Rmd"), TRUE)
  sourceTables = list(reference$environment$flatCompactSource, reference$values$e17,
    reference$environment$flatColumnCompact, reference$environment$flatCompact,
    reference$environment$flatStyled)
  wordTables = list(word$environment$flatCompactSource, word$values$e17,
    word$environment$flatColumnCompact, word$environment$flatCompact,
    word$environment$flatStyled)
  normalize = function(data) {
    data = as.matrix(data)
    values = gsub("$\\vert$", "|", data, fixed = TRUE)
    values = gsub("{\\emph{six}}", "six", values, fixed = TRUE)
    matrix(trimws(values), nrow = nrow(data), ncol = ncol(data))
  }
  for (i in seq_along(sourceTables)) {
    if (!identical(normalize(sourceTables[[i]]$data), normalize(wordTables[[i]]$data))) {
      stop("Word flat-table labels or counts differ for E", i + 15L, ".", call. = FALSE)
    }
    stopifnot(identical(sourceTables[[i]]$table$rules, wordTables[[i]]$table$rules),
      identical(sourceTables[[i]]$format, wordTables[[i]]$format))
  }
  stopifnot(identical(as.integer(reference$environment$tbl), as.integer(word$environment$tbl)),
    sum(word$environment$tbl) == nrow(word$environment$mtcars))

  path = tempfile(fileext = ".docx")
  extracted = tempfile("xtable-flat-xml-")
  on.exit(unlink(c(path, extracted), recursive = TRUE), add = TRUE)
  outputs = c(lapply(wordTables[1:4], render_docx), list(word$environment$wordFlat))
  do.call(flextable::save_as_docx, c(outputs, list(path = path)))
  document = xml2::read_xml(unzip(path, "word/document.xml", exdir = extracted))
  ns = xml2::xml_ns(document)
  tables = xml2::xml_find_all(document, ".//w:body/w:tbl", ns)
  stopifnot(length(tables) == 5L)
  text = xml2::xml_text(xml2::xml_find_all(document, ".//w:t", ns))
  stopifnot(!any(grepl("$\\vert$", text, fixed = TRUE)),
    !any(grepl("\\emph", text, fixed = TRUE)))
  styled = tables[[5L]]
  sixColumn = word$environment$sixColumn
  six = xml2::xml_find_first(styled, paste0("./w:tr[1]/w:tc[", sixColumn, "]"), ns)
  stopifnot(length(xml2::xml_find_all(six, ".//w:i[@w:val='true' or @w:val='1']", ns)) > 0L,
    length(xml2::xml_find_all(styled,
      "./w:tr[2]/w:trPr/w:trHeight[@w:hRule='exact' and @w:val='1152']", ns)) == 1L,
    length(xml2::xml_find_all(styled,
      "./w:tr[2]/w:tc[position() <= 2]//w:textDirection[@w:val='btLr']", ns)) == 2L,
    length(xml2::xml_find_all(styled,
      "./w:tr[position() <= 2]/w:tc[3]//w:b[@w:val='true' or @w:val='1']", ns)) >= 2L)
  message("Word flat tables: labels, counts, layouts, rules, and native styling verified.")
  invisible(TRUE)
}

if (sys.nframe() == 0L) {
  script = sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[[1L]])
  root = normalizePath(file.path(dirname(script), ".."), winslash = "/", mustWork = TRUE)
  checkDocxFlatTables(root)
}
