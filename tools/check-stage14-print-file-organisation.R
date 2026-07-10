#!/usr/bin/env Rscript

expected <- list(
  "R/print.xtable.R" = c("print.xtable"),
  "R/print-helpers.R" = c(
    ".xtableCaption",
    ".xtableValidateAddToRow",
    ".xtablePrepareRowCommands",
    ".xtableValidatePrintArguments",
    ".xtableAdjustLongtableFloating",
    ".xtableFormatTableCells",
    ".xtableAssembleTableRows",
    ".xtableAssembleColumnHeading"
  ),
  "R/print-latex.R" = ".xtablePrepareLatexEnvelope",
  "R/print-html.R" = ".xtablePrepareHtmlRenderer",
  "R/string.R" = c("+.string", "print.string", "string", "as.string", "is.string")
)

all.files <- list.files("R", pattern = "[.]R$", full.names = TRUE)
all.definitions <- unlist(lapply(all.files, function(file) {
  expressions <- parse(file)
  vapply(expressions, function(expression) {
    if (is.call(expression) && identical(expression[[1]], as.name("<-"))) {
      as.character(expression[[2]])
    } else {
      NA_character_
    }
  }, character(1))
}), use.names = FALSE)
all.definitions <- all.definitions[!is.na(all.definitions)]

for (file in names(expected)) {
  expressions <- parse(file)
  definitions <- vapply(expressions, function(expression) {
    if (is.call(expression) && identical(expression[[1]], as.name("<-"))) {
      as.character(expression[[2]])
    } else {
      NA_character_
    }
  }, character(1))
  definitions <- definitions[!is.na(definitions)]

  missing <- setdiff(expected[[file]], definitions)
  if (length(missing) > 0) {
    stop(file, " is missing: ", paste(missing, collapse = ", "), call. = FALSE)
  }
}

moved <- unique(unlist(expected[names(expected) != "R/print.xtable.R"]))
for (name in moved) {
  if (sum(all.definitions == name) != 1) {
    stop(name, " must be defined exactly once in R/.", call. = FALSE)
  }
}

print.definitions <- vapply(parse("R/print.xtable.R"), function(expression) {
  if (is.call(expression) && identical(expression[[1]], as.name("<-"))) {
    as.character(expression[[2]])
  } else {
    NA_character_
  }
}, character(1))
print.definitions <- print.definitions[!is.na(print.definitions)]

if (!identical(print.definitions, "print.xtable")) {
  stop("R/print.xtable.R must define only print.xtable().", call. = FALSE)
}

cat("Stage 14 print file organisation checks passed.\n")
