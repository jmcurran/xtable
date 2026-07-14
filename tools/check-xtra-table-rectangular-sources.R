requiredFiles = c(
  "R/xtra-table.R",
  "man/xtra_table.Rd",
  "man/xtra-table-internal.Rd",
  "tests/test.xtra_table.constructor.R",
  "tests/test.xtra_table.rectangular-sources.R",
  "review/stage17-gallery-parity-audit.md",
  "review/stage17.8-xtra-table-rectangular-sources.md",
  "review/stage17.8-context.md"
)

missingFiles = requiredFiles[!file.exists(requiredFiles)]
if (length(missingFiles) > 0L) {
  stop("Missing xtra_table rectangular-source files: ", paste(missingFiles, collapse = ", "))
}

sourceText = paste(readLines("R/xtra-table.R", warn = FALSE), collapse = "\n")
constructorManual = paste(
  readLines("man/xtra_table.Rd", warn = FALSE),
  collapse = "\n"
)
internalManual = paste(
  readLines("man/xtra-table-internal.Rd", warn = FALSE),
  collapse = "\n"
)
testText = paste(
  readLines("tests/test.xtra_table.rectangular-sources.R", warn = FALSE),
  collapse = "\n"
)
auditText = paste(
  readLines("review/stage17-gallery-parity-audit.md", warn = FALSE),
  collapse = "\n"
)
reviewText = paste(
  readLines("review/stage17.8-xtra-table-rectangular-sources.md", warn = FALSE),
  collapse = "\n"
)

requiredDefinitions = c(
  "xtra_table = function(x)",
  ".xtraRectangularData = function(x)",
  ".xtraTableData = function(x)",
  ".xtraTimeSeriesData = function(x)"
)

for (definition in requiredDefinitions) {
  if (!grepl(definition, sourceText, fixed = TRUE)) {
    stop("Missing Stage 17.8 source definition: ", definition)
  }
}

requiredDispatchOrder = c(
  'is.data.frame(x)',
  'inherits(x, "table")',
  'inherits(x, "ts")',
  'is.matrix(x)'
)

dispatchPositions = vapply(
  requiredDispatchOrder,
  function(pattern) {
    position = regexpr(pattern, sourceText, fixed = TRUE)[1]
    if (position < 0L) {
      stop("Missing rectangular dispatch condition: ", pattern)
    }
    position
  },
  integer(1)
)

if (!identical(dispatchPositions, sort(dispatchPositions))) {
  stop("Rectangular source dispatch order is not conservative.")
}

requiredSourcePatterns = c(
  "data.frame(x, check.names = FALSE)",
  "dimensions == 1L",
  "dimensions == 2L",
  "table objects of one or two dimensions only",
  "period = trunc(time(x))",
  "cycleNumber = trunc(cycle(x))",
  "rep(NA, start(x)[2] - 1)",
  "rep(NA, frequency(x) - end(x)[2])"
)

for (pattern in requiredSourcePatterns) {
  if (!grepl(pattern, sourceText, fixed = TRUE)) {
    stop("Incomplete Stage 17.8 adapter implementation: ", pattern)
  }
}

requiredConstructorManual = c(
  "data frame, matrix, one- or two-dimensional",
  "canonical data-frame representation",
  "Time-series objects use the same rectangular layout rules",
  "tables of more than two dimensions remain outside"
)

for (pattern in requiredConstructorManual) {
  if (!grepl(pattern, constructorManual, fixed = TRUE)) {
    stop("Incomplete xtra_table manual update: ", pattern)
  }
}

requiredInternalAliases = c(
  "\\alias{.xtraRectangularData}",
  "\\alias{.xtraTableData}",
  "\\alias{.xtraTimeSeriesData}"
)

for (pattern in requiredInternalAliases) {
  if (!grepl(pattern, internalManual, fixed = TRUE)) {
    stop("Missing internal manual alias: ", pattern)
  }
}

requiredTests = c(
  "matrixSource = matrix(",
  "oneDimensionalTable = table(",
  "twoDimensionalTable = table(",
  "quarterly = ts(",
  "multivariateSource = ts(",
  "identical(render_latex(matrixTable), matrixLatex)",
  "identical(render_html(matrixTable), matrixHtml)",
  "higherDimensionalTable = table("
)

for (pattern in requiredTests) {
  if (!grepl(pattern, testText, fixed = TRUE)) {
    stop("Incomplete Stage 17.8 focused tests: ", pattern)
  }
}

requiredAudit = c(
  "Matrix design matrix",
  "Univariate monthly time series",
  "Two-dimensional contingency table (`Cohort`)",
  "Flat table (`ftable`) examples",
  "Stage 17.12",
  "Stage 17.9"
)

for (pattern in requiredAudit) {
  if (!grepl(pattern, auditText, fixed = TRUE)) {
    stop("Incomplete Stage 17.8 gallery audit: ", pattern)
  }
}

requiredReview = c(
  "## Change boundary",
  "## Compatibility model",
  "## Deliberate exclusions",
  "## Gallery parity",
  "No change to the seven-stage roadmap is required"
)

for (pattern in requiredReview) {
  if (!grepl(pattern, reviewText, fixed = TRUE)) {
    stop("Incomplete Stage 17.8 review: ", pattern)
  }
}

legacyFiles = c("R/xtable.R", "R/print.xtable.R")
if (any(!file.exists(legacyFiles))) {
  stop("Established xtable source files are missing.")
}

cat("xtra_table rectangular-source structural checks passed.\n")
