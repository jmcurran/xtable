requiredFiles = c(
  "R/xtra-table.R",
  "man/xtra_table.Rd",
  "tests/test.xtra_table.constructor.R",
  "review/stage17-xtra-table-design.md",
  "review/stage17.2-xtra-table-constructor.md",
  "NAMESPACE"
)

missingFiles = requiredFiles[!file.exists(requiredFiles)]
if (length(missingFiles) > 0) {
  stop(
    "Missing xtra_table constructor files: ",
    paste(missingFiles, collapse = ", "),
    call. = FALSE
  )
}

readFile = function(path) {
  paste(readLines(path, warn = FALSE), collapse = "\n")
}

sourceText = readFile("R/xtra-table.R")
rdText = readFile("man/xtra_table.Rd")
testText = readFile("tests/test.xtra_table.constructor.R")
designText = readFile("review/stage17-xtra-table-design.md")
reviewText = readFile("review/stage17.2-xtra-table-constructor.md")
namespaceText = readFile("NAMESPACE")

requiredSourcePatterns = c(
  "#' Construct an xtra table",
  "#' @param x",
  "#' @return",
  "#' @examples",
  "#' @export",
  "xtra_table = function\\(x\\)",
  "class = \"xtra_table\"",
  "includeRowNames = TRUE",
  "includeColumnNames = TRUE",
  "missingValue = \"\"",
  "x must be a data frame\\."
)

for (pattern in requiredSourcePatterns) {
  if (!grepl(pattern, sourceText)) {
    stop("Missing source pattern: ", pattern, call. = FALSE)
  }
}

requiredRdPatterns = c(
  "\\\\name\\{xtra_table\\}",
  "\\\\alias\\{xtra_table\\}",
  "\\\\usage\\{",
  "xtra_table\\(x\\)",
  "\\\\arguments\\{",
  "\\\\value\\{",
  "\\\\examples\\{"
)

for (pattern in requiredRdPatterns) {
  if (!grepl(pattern, rdText)) {
    stop("Missing Rd pattern: ", pattern, call. = FALSE)
  }
}

requiredTestPatterns = c(
  "identical\\(class\\(table\\), \"xtra_table\"\\)",
  "emptyRows",
  "emptyColumns",
  "x must be a data frame\\."
)

for (pattern in requiredTestPatterns) {
  if (!grepl(pattern, testText)) {
    stop("Missing test pattern: ", pattern, call. = FALSE)
  }
}

if (!grepl('"xtra_table"', namespaceText, fixed = TRUE)) {
  stop("xtra_table is not exported in NAMESPACE.", call. = FALSE)
}

if (!grepl("Resolved Stage 17.2 object structure", designText, fixed = TRUE)) {
  stop("The authoritative design does not record the Stage 17.2 structure.",
       call. = FALSE)
}

if (!grepl("Initial object structure", reviewText, fixed = TRUE)) {
  stop("The Stage 17.2 review does not describe the object structure.",
       call. = FALSE)
}

source("R/xtra-table.R", local = TRUE)
exampleData = data.frame(a = 1:2, b = c("x", "y"))
exampleTable = xtra_table(exampleData)

stopifnot(
  identical(class(exampleTable), "xtra_table"),
  identical(exampleTable$data, exampleData),
  identical(names(exampleTable),
            c("data", "table", "format", "renderers"))
)

cat("xtra_table constructor checks passed.\n")
