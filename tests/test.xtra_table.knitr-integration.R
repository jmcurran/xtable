library(xtable)

# Exercise knitr's evaluation and output hooks, not just simulated format
# options. All three formats use exactly the same chunk bodies.
if (all(vapply(c("knitr", "rmarkdown", "xml2", "flextable"),
    requireNamespace, logical(1), quietly = TRUE)) && rmarkdown::pandoc_available()) local({
  directory = tempfile("xtable-knitr-integration-")
  dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE), add = TRUE)
  input = file.path(directory, "table.Rmd")
  writeLines(c(
    "---", "title: 'Table output integration'", "---", "",
    "```{r setup, include=FALSE}", "library(xtable)",
    "options(xtra_table.output = 'html')",
    "tbl = xtra_table(data.frame(Label = 'North & South', Value = 1.25)) |>",
    "  set_latex_floating(FALSE)", "```", "",
    "# Bare table", "", "```{r bare, echo=FALSE}", "tbl", "```", "",
    "# Rendered table", "", "```{r rendered, echo=FALSE}", "xtable::render(tbl)", "```", "",
    "# Explicit print", "", "```{r printed, echo=FALSE}",
    "cat('before table\\n')", "print(tbl)", "cat('after table\\n')", "```", "",
    "# Loop", "", "```{r loop, echo=FALSE}", "for (i in 1:2) print(tbl)", "```"
  ), input)
  for (format in c("html_document", "latex_document", "word_document")) {
    output = rmarkdown::render(input, output_format = format,
      envir = new.env(parent = globalenv()), quiet = TRUE)
    if (format == "word_document") {
      extracted = file.path(directory, "extracted")
      document = xml2::read_xml(unzip(output, "word/document.xml", exdir = extracted))
      ns = xml2::xml_ns(document)
      tables = xml2::xml_find_all(document, ".//w:body/w:tbl", ns)
      stopifnot(length(tables) == 5L,
        all(vapply(tables, function(table) {
          "North & South" %in% xml2::xml_text(xml2::xml_find_all(table, ".//w:t", ns))
        }, logical(1))))
    } else {
      text = paste(readLines(output, warn = FALSE), collapse = "\n")
      count = if (format == "html_document") {
        length(xml2::xml_find_all(xml2::read_html(output), ".//table"))
      } else length(gregexpr("\\begin{tabular}", text, fixed = TRUE)[[1]])
      stopifnot(count == 5L, !grepl("XTABLE_RAW_", text, fixed = TRUE),
        grepl(if (format == "html_document") "North &amp; South" else "North \\& South",
          text, fixed = TRUE))
    }
  }
  # A second render checks that the temporary output hook is restored and
  # does not swallow or duplicate output on subsequent document builds.
  repeated = rmarkdown::render(input, output_format = "word_document",
    envir = new.env(parent = globalenv()), quiet = TRUE)
  document = xml2::read_xml(unzip(repeated, "word/document.xml",
    exdir = file.path(directory, "repeated")))
  stopifnot(length(xml2::xml_find_all(document, ".//w:body/w:tbl", xml2::xml_ns(document))) == 5L)
  if (nzchar(Sys.which("pdflatex"))) {
    pdf = rmarkdown::render(input, output_format = "pdf_document",
      envir = new.env(parent = globalenv()), quiet = TRUE)
    stopifnot(file.exists(pdf), file.info(pdf)$size > 0)
  }
})
