library(xtable)

local({
  old = options(xtra_table.output = "latex")
  on.exit(options(old))
  table = xtra_table(data.frame(value = c(1.25, 2.5)))
  latex = render(table)
  html = render(table, "html")
  stopifnot(inherits(latex, "xtra_table_rendered"),
    identical(latex$format, "latex"), identical(latex$value, render_latex(table)),
    identical(html$value, render_html(table)),
    identical(as.character(html), as.character(render_html(table))),
    identical(render_table(table, "html"), render_html(table)),
    identical(withVisible(print(table, format = "html"))$visible, FALSE))
  options(xtra_table.output = "html")
  stopifnot(identical(render(table)$format, "html"),
    identical(render(table, "latex")$format, "latex"))
  error = function(expr) tryCatch({force(expr); NULL}, error = conditionMessage)
  stopifnot(!is.null(error(render(table, "unknown"))),
    !is.null(error(render(table, NA_character_))),
    !is.null(error(render(table, c("html", "docx")))))

  if (requireNamespace("knitr", quietly = TRUE)) {
    oldKnitting = options(knitr.in.progress = TRUE)
    oldKnitOptions = knitr::opts_knit$get()
    on.exit({options(oldKnitting); knitr::opts_knit$restore(oldKnitOptions)}, add = TRUE)
    for (target in c("html", "latex", "docx")) {
      knitr::opts_knit$set(rmarkdown.pandoc.to = target, out.format = "markdown")
      stopifnot(identical(xtable::render(table, "latex")$format, "latex"))
      if (target != "docx" || requireNamespace("flextable", quietly = TRUE)) {
        stopifnot(identical(xtable::render(table)$format, target))
      }
    }
    knitr::opts_knit$set(rmarkdown.pandoc.to = "pptx")
    stopifnot(grepl("Unsupported document output format", error(xtable::render(table))))
    knitr::opts_knit$set(rmarkdown.pandoc.to = "html")
    output = knitr::knit_print(table)
    stopifnot(inherits(output, "knit_asis"), grepl("<table", output, fixed = TRUE))
    options(knitr.in.progress = FALSE)
  }
  if (requireNamespace("flextable", quietly = TRUE) && requireNamespace("xml2", quietly = TRUE)) {
    word = xtable::render(table, "docx", max_width = 3)
    stopifnot(inherits(word, "xtra_table_rendered"), inherits(word$value, "flextable"),
      sum(dim(word$value)$widths) <= 3.001,
      !is.null(error(as.character(word))), !is.null(error(cat(word))))
    path = tempfile(fileext = ".docx")
    extracted = tempfile()
    on.exit(unlink(c(path, extracted), recursive = TRUE), add = TRUE)
    write_xtra_table(table, path, "docx")
    xml = xml2::read_xml(unzip(path, "word/document.xml", exdir = extracted))
    stopifnot(length(xml2::xml_find_all(xml, ".//w:tbl", xml2::xml_ns(xml))) == 1L,
      !is.null(error(write_xtra_table(table, path, "docx", append = TRUE))))
  }
})
