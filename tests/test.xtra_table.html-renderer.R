### Exact-output tests for the initial xtra_table HTML renderer

library(xtable)

sourceData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, NA_real_),
  check.names = FALSE
)

configured = xtra_table(sourceData) |>
  set_caption("Regression & results") |>
  set_label("regression-results") |>
  set_alignment(c("left", "right")) |>
  format_digits(c(0, 3)) |>
  set_display(c("string", "fixed")) |>
  set_missing_value("<missing>")

expected = paste(
  c(
    "<table id=\"regression-results\">",
    "  <caption>Regression &amp; results</caption>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\"></th>",
    "      <th scope=\"col\">term</th>",
    "      <th scope=\"col\">estimate</th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">1</th>",
    "      <td style=\"text-align: left;\">Intercept</td>",
    "      <td style=\"text-align: right;\">1.250</td>",
    "    </tr>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">2</th>",
    "      <td style=\"text-align: left;\">Slope</td>",
    "      <td style=\"text-align: right;\">&lt;missing&gt;</td>",
    "    </tr>",
    "  </tbody>",
    "</table>"
  ),
  collapse = "\n"
)

rendered = unclass(render_html(configured))
stopifnot(identical(rendered, expected))

defaultData = data.frame(
  name = c("A<B", "C&D"),
  count = c(2L, 3L),
  value = c(1.2, 4.5)
)

defaultExpected = paste(
  c(
    "<table>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\"></th>",
    "      <th scope=\"col\">name</th>",
    "      <th scope=\"col\">count</th>",
    "      <th scope=\"col\">value</th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">1</th>",
    "      <td style=\"text-align: left;\">A&lt;B</td>",
    "      <td style=\"text-align: right;\">2</td>",
    "      <td style=\"text-align: right;\">1.20</td>",
    "    </tr>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">2</th>",
    "      <td style=\"text-align: left;\">C&amp;D</td>",
    "      <td style=\"text-align: right;\">3</td>",
    "      <td style=\"text-align: right;\">4.50</td>",
    "    </tr>",
    "  </tbody>",
    "</table>"
  ),
  collapse = "\n"
)

stopifnot(identical(unclass(render_html(xtra_table(defaultData))), defaultExpected))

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

unsupported = xtra_table(sourceData)
unsupported$renderers$html$class = "results"

stopifnot(
  identical(
    captureError(render_html(unsupported)),
    "Renderer-specific HTML settings are not supported yet."
  ),
  identical(
    captureError(render_html(data.frame(x = 1))),
    "x must be an xtra_table object."
  )
)
