expectedTools = c(
  "check-no-vignettes.R",
  "check-source-equivalence.R"
)
actualTools = sort(list.files("tools", pattern = "[.]R$"))
if (!identical(actualTools, sort(expectedTools))) {
  stop(
    "Unexpected tools directory contents: ",
    paste(actualTools, collapse = ", ")
  )
}

cat("Tools layout test passed.\n")
