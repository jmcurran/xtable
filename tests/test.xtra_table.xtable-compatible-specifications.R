library(xtable)

data = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.254, 0.748),
  note = c("baseline", "change")
)

full = xtra_table(data) |>
  set_alignment("rlcr") |>
  set_display("ssfs") |>
  format_digits(c(0, 0, 4, 0))

stopifnot(
  identical(as.vector(full$format$alignment), c("left", "center", "right")),
  identical(attr(full$format$alignment, "rowNameAlignment"), "right"),
  identical(full$format$display, c("string", "fixed", "string")),
  identical(full$format$digits, c(0L, 4L, 0L))
)

html = unclass(render_html(full))
stopifnot(
  grepl('<th scope="col" style="text-align: right;"></th>', html, fixed = TRUE),
  grepl('<th scope="row" style="text-align: right;">1</th>', html, fixed = TRUE)
)

legacy = xtra_table(data) |>
  set_alignment("lcr") |>
  set_display("sfs") |>
  format_digits(c(0, 4, 0))

stopifnot(
  identical(as.vector(legacy$format$alignment), c("left", "center", "right")),
  is.null(attr(legacy$format$alignment, "rowNameAlignment")),
  identical(legacy$format$display, c("string", "fixed", "string")),
  identical(legacy$format$digits, c(0L, 4L, 0L))
)

heading = xtra_table(data.frame(A = 1, B = 2)) |>
  add_heading_row(c("", "Model summary"), c(1, 2), "before") |>
  render_html() |>
  unclass()

stopifnot(grepl(
  '<th scope="colgroup" colspan="2" style="text-align: center;">Model summary</th>',
  heading,
  fixed = TRUE
))

scalar = xtra_table(data) |>
  set_alignment("r") |>
  set_display("f")

stopifnot(
  identical(scalar$format$alignment, rep("right", ncol(data))),
  is.null(attr(scalar$format$alignment, "rowNameAlignment")),
  identical(scalar$format$display, rep("fixed", ncol(data)))
)
