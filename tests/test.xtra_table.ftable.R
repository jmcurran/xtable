library(xtable)

tableSource = ftable(
  mtcars$cyl,
  mtcars$vs,
  mtcars$am,
  mtcars$gear,
  row.vars = c(2, 4),
  col.vars = c(1, 3)
)

for (method in c("non.compact", "row.compact", "col.compact", "compact")) {
  object = xtra_table(tableSource, ftableMethod = method)
  stopifnot(
    inherits(object, "xtra_table"),
    !object$table$includeRowNames,
    !object$table$includeColumnNames,
    nrow(object$data) > 0L,
    ncol(object$data) > 0L,
    grepl("\\begin{tabular}", render_latex(object), fixed = TRUE)
  )
}

cylinders = factor(
  mtcars$cyl,
  levels = c(4, 6, 8),
  labels = c("four", "{\\emph{six}}", "eight")
)
styledSource = ftable(
  cylinders,
  mtcars$vs,
  mtcars$am,
  mtcars$gear,
  row.vars = c(2, 4),
  col.vars = c(1, 3),
  dnn = c("Cylinders", "V/S", "Transmission", "Gears")
)
styledTable = xtra_table(styledSource, ftableMethod = "row.compact") |>
  set_latex_sanitizers(text = identity)
styledLatex = unclass(render_latex(styledTable))
stopifnot(grepl("{\\emph{six}}", styledLatex, fixed = TRUE))
