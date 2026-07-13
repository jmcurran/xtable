sourceFile = "vignettes/xtraTableGallery.Rnw"

if (!file.exists(sourceFile)) {
  stop("Missing ", sourceFile, call. = FALSE)
}

lines = readLines(sourceFile, warn = FALSE)

helperStart = which(lines == "italic = function(x) {")
expectedBody = '  paste0("{\\\\emph{", x, "}}")'
invalidBody = '  paste0("{\\\\\\\\emph{", x, "}}")'
expectedBodyCount = sum(lines == expectedBody)
invalidBodyCount = sum(lines == invalidBody)

if (length(helperStart) != 1L) {
  stop(
    "Expected exactly one italic() helper in ",
    sourceFile,
    "; found ",
    length(helperStart),
    ".",
    call. = FALSE
  )
}

helperLines = helperStart + 0:2
if (max(helperLines) > length(lines)) {
  stop("The italic() helper is incomplete in ", sourceFile, ".", call. = FALSE)
}

expectedHelper = c(
  "italic = function(x) {",
  expectedBody,
  "}"
)

if (!identical(lines[helperLines], expectedHelper)) {
  stop(
    "The corrected multi-line italic() helper is missing from ",
    sourceFile,
    ".",
    call. = FALSE
  )
}

if (expectedBodyCount != 1L) {
  stop(
    "Expected exactly one corrected italic() helper body in ",
    sourceFile,
    "; found ",
    expectedBodyCount,
    ".",
    call. = FALSE
  )
}

if (invalidBodyCount != 0L) {
  stop(
    "The invalid doubled-backslash italic() helper body remains in ",
    sourceFile,
    ".",
    call. = FALSE
  )
}

cat("Stage 18.6.2 vignette LaTeX repair check passed.\n")
