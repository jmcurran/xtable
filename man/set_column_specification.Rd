\name{set_column_specification}
\alias{set_column_specification}
\title{Configure a renderer-independent column specification}
\usage{
set_column_specification(x, specification = NULL)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{specification}{\code{NULL}, or one specification with one \code{l},
\code{c}, or \code{r} alignment letter per displayed column and optional
vertical bars. When row names are included, the first letter configures the
row-name column.}
}
\value{A modified \code{xtra_table} object.}
\description{
Configures the portable \code{l}, \code{c}, \code{r}, and \code{|} subset of
LaTeX tabular column specifications for both the LaTeX and HTML renderers. Use
\code{set_latex_alignment()} for LaTeX-only specifications outside this
portable subset.
}
\examples{
table = xtra_table(data.frame(a = 1, b = 2, c = 3)) |>
  omit_row_names() |>
  set_column_specification("l|c|r")
cat(render_latex(table))
cat(render_html(table))
}
