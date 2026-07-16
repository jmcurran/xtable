### Structured table-level notes for xtra_table

library(xtable)

sourceData = data.frame(
  term = "Slope",
  estimate = 1.25,
  check.names = FALSE
)

original = xtra_table(sourceData)
configured = original |>
  add_table_note("Standard errors & confidence limits.") |>
  add_table_note("Preliminary <result>.", marker = "*")

stopifnot(
  identical(original$table$notes, list()),
  identical(
    configured$table$notes,
    list(
      list(
        text = "Standard errors & confidence limits.",
        marker = NULL,
        position = "below"
      ),
      list(
        text = "Preliminary <result>.",
        marker = "*",
        position = "below"
      )
    )
  )
)

rowEnd = " \\\\"
expectedLatex = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{llr}",
    "  \\hline",
    paste0("   & term & estimate", rowEnd),
    "  \\hline",
    paste0("  1 & Slope & 1.25", rowEnd),
    "  \\hline",
    "\\end{tabular}",
    "{\\footnotesize Standard errors \\& confidence limits.\\par}",
    "{\\footnotesize \\textsuperscript{*} Preliminary $<$result$>$.\\par}",
    "\\end{table}"
  ),
  collapse = "\n"
)

stopifnot(identical(unclass(render_latex(configured)), expectedLatex))

expectedHtml = paste(
  c(
    "<div class=\"xtra-table-container\">",
    "<table>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\" style=\"text-align: left;\"></th>",
    "      <th scope=\"col\" style=\"text-align: left;\">term</th>",
    "      <th scope=\"col\" style=\"text-align: right;\">estimate</th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">1</th>",
    "      <td style=\"text-align: left;\">Slope</td>",
    "      <td style=\"text-align: right;\">1.25</td>",
    "    </tr>",
    "  </tbody>",
    "</table>",
    "  <div class=\"xtra-table-notes xtra-table-notes-below\">",
    "    <div class=\"xtra-table-note\"><span class=\"xtra-table-note-text\">Standard errors &amp; confidence limits.</span></div>",
    "    <div class=\"xtra-table-note\"><span class=\"xtra-table-note-marker\">*</span> <span class=\"xtra-table-note-text\">Preliminary &lt;result&gt;.</span></div>",
    "  </div>",
    "</div>"
  ),
  collapse = "\n"
)

stopifnot(identical(unclass(render_html(configured)), expectedHtml))

longtable = configured |>
  set_latex_tabular_environment("longtable")
longtableLatex = unclass(render_latex(longtable))
stopifnot(
  grepl(
    "\\end{longtable}\n{\\footnotesize Standard errors",
    longtableLatex,
    fixed = TRUE
  ),
  length(gregexpr("Standard errors", longtableLatex, fixed = TRUE)[[1]]) == 1L
)

stopifnot(
  identical(
    unclass(render_latex(original)),
    unclass(render_latex(xtra_table(sourceData)))
  ),
  identical(
    unclass(render_html(original)),
    unclass(render_html(xtra_table(sourceData)))
  )
)

captureError = function(expr) {
  tryCatch(
    {
      force(expr)
      NULL
    },
    error = function(e) {
      conditionMessage(e)
    }
  )
}

invalidText = list(1, TRUE, character(), "", c("a", "b"), NA_character_)
textErrors = vapply(
  invalidText,
  function(value) captureError(add_table_note(original, value)),
  character(1)
)
stopifnot(all(
  textErrors == "text must be a non-missing, non-empty character value."
))

invalidMarker = list(1, TRUE, character(), "", c("a", "b"), NA_character_)
markerErrors = vapply(
  invalidMarker,
  function(value) captureError(add_table_note(original, "Note", value)),
  character(1)
)
stopifnot(all(
  markerErrors ==
    "marker must be NULL or a non-missing, non-empty character value."
))

malformed = original
malformed$table$notes = list(list(text = "Note"))
stopifnot(
  identical(
    captureError(add_table_note(data.frame(a = 1), "Note")),
    "x must be an xtra_table object."
  ),
  identical(
    captureError(add_table_note(malformed, "Note")),
    "x is not a valid xtra_table object."
  )
)
