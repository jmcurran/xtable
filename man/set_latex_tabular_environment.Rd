\name{set_latex_tabular_environment}
\alias{set_latex_tabular_environment}
\alias{set_latex_width}
\alias{set_latex_scalebox}
\alias{set_latex_longtable_continuation}
\title{Configure advanced xtra table LaTeX structures}
\usage{
set_latex_tabular_environment(x, environment = "tabular")

set_latex_width(x, width = NULL)

set_latex_scalebox(x, scale = NULL)

set_latex_longtable_continuation(
  x,
  enabled = TRUE,
  text = "Continued on next page"
)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{environment}{A single non-empty LaTeX tabular environment name.}
\item{width}{\code{NULL}, or a single non-empty raw LaTeX width expression.}
\item{scale}{\code{NULL}, or a single positive finite numeric scale.}
\item{enabled}{A single non-missing logical value.}
\item{text}{Text shown in the longtable continuation footer.}
}
\value{A modified \code{xtra_table} object.}
\description{Sets whole-table LaTeX structures needed by advanced gallery examples. The settings remain isolated under the LaTeX renderer and do not affect HTML.}
\examples{
table = xtra_table(data.frame(x = 1:3)) |>
  set_latex_tabular_environment("longtable") |>
  set_latex_longtable_continuation()
cat(render_latex(table))
}
