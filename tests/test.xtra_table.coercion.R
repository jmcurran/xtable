library(xtable)

old = xtable(data.frame(Estimate = c(1.234, 2.345), Group = c("A", "B"),
  row.names = c("First", "Second")), digits = c(0, 3, 0),
  align = c("l", "r", "c"), caption = "Legacy caption", label = "tab:legacy")
converted = as.xtra_table(old)
stopifnot(
  inherits(converted, "xtra_table"),
  identical(as.xtra_table(converted), converted),
  identical(xtra_table(old), converted),
  identical(converted$data$Estimate, old$Estimate),
  identical(rownames(converted$data), c("First", "Second")),
  identical(converted$format$digits, c(3L, 0L)),
  identical(converted$format$display, c("fixed", "string")),
  identical(as.character(converted$format$alignment), c("right", "center")),
  identical(converted$table$caption, "Legacy caption"),
  identical(converted$table$label, "tab:legacy"),
  grepl("1.234", render_html(converted), fixed = TRUE),
  identical(as.xtra_table(matrix(1:4, 2))$data, xtra_table(matrix(1:4, 2))$data)
)
digits(old) = matrix(c(0, 0, 1, 3, 0, 0), nrow = 2)
stopifnot(identical(as.xtra_table(old)$format$digits,
  matrix(c(1L, 3L, 0L, 0L), nrow = 2)))
scientific = as.xtra_table(xtable(data.frame(value = 0.000123), digits = c(0, -2)))
stopifnot(grepl("1.23e-04", render_html(scientific), fixed = TRUE))

if (requireNamespace("zoo", quietly = TRUE)) {
  dates = as.Date("2003-02-01") + c(0, 2, 6, 8, 13)
  series = zoo::zoo(c(1.25, NA, 3.5, 4.75, 5), dates)
  table = xtra_table(series)
  stopifnot(nrow(table$data) == 5L,
    identical(rownames(table$data), as.character(dates)),
    identical(table$data$Value, c(1.25, NA, 3.5, 4.75, 5)))
  multi = zoo::zoo(cbind(First = 1:5, Second = 6:10), dates)
  stopifnot(identical(names(xtra_table(multi)$data), c("First", "Second")),
    identical(rownames(xtra_table(multi)$data), as.character(dates)))
}
if (requireNamespace("survival", quietly = TRUE)) {
  fit = survival::coxph(survival::Surv(time, status) ~ age, data = survival::lung)
  expected = xtable(fit)
  table = xtra_table(fit)
  stopifnot(identical(names(table$data), names(expected)),
    isTRUE(all.equal(unname(as.matrix(table$data)), unname(as.matrix(expected)),
      check.attributes = FALSE)))
}
