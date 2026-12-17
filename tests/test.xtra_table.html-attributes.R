### Structured HTML table attribute tests

library(xtable)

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

table = xtra_table(data.frame(value = 1:2)) |>
  set_label("results-table") |>
  set_html_table_attributes(c(
    class = "results compact",
    `data-role` = "summary <table>",
    `aria-label` = "Results & estimates"
  ))

expectedOpeningTag = paste0(
  '<table id="results-table" class="results compact" ',
  'data-role="summary &lt;table&gt;" ',
  'aria-label="Results &amp; estimates">'
)
rendered = unclass(render_html(table))
stopifnot(startsWith(rendered, expectedOpeningTag))

cleared = set_html_table_attributes(table, NULL)
stopifnot(
  identical(cleared$renderers$html, list(tableAttributes = NULL)),
  startsWith(unclass(render_html(cleared)), '<table id="results-table">')
)

stopifnot(
  identical(
    captureError(set_html_table_attributes(table, c("results"))),
    "attributes must be NULL or a named character vector with unique valid names."
  ),
  identical(
    captureError(set_html_table_attributes(table, c(class = NA_character_))),
    "attributes must be NULL or a named character vector with unique valid names."
  ),
  identical(
    captureError(set_html_table_attributes(
      table,
      structure(c("a", "b"), names = c("class", "class"))
    )),
    "attributes must be NULL or a named character vector with unique valid names."
  ),
  identical(
    captureError(set_html_table_attributes(table, c(`bad name` = "value"))),
    "attributes must be NULL or a named character vector with unique valid names."
  ),
  identical(
    captureError(set_html_table_attributes(table, c(id = "other-table"))),
    "Use set_label() to configure the HTML table id."
  ),
  identical(
    captureError(set_html_table_attributes(table, c(ID = "other-table"))),
    "Use set_label() to configure the HTML table id."
  )
)

invalid = xtra_table(data.frame(value = 1))
invalid$renderers$html$unknown = "value"
stopifnot(
  identical(
    captureError(render_html(invalid)),
    "x is not a valid xtra_table object."
  )
)
