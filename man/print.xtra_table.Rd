\name{print.xtra_table}
\alias{print.xtra_table}
\title{Print an xtra table}
\usage{
\method{print}{xtra_table}(x, ..., format = NULL)
}
\arguments{
  \item{x}{An \code{xtra_table} object.}
  \item{...}{Arguments passed to the selected renderer.}
  \item{format}{Output format. When \code{NULL}, the value of
  document target is detected while knitting; otherwise
  \code{getOption("xtra_table.output", "latex")} is used.
  Explicit choices are \code{"latex"}, \code{"html"}, and \code{"docx"}.}
}
\value{
The original \code{xtra_table} object, invisibly.
}
\description{
Selects the configured output renderer and prints its classed rendered result.
This method delegates to \code{render()} and prints its result. In knitr
documents it emits the native table, including Word output. Outside knitting,
Word output displays saving guidance. The individual renderers remain
side-effect free.
}
\examples{
oldOption = getOption("xtra_table.output")
options(xtra_table.output = "latex")
xtra_table(data.frame(value = 1:2))
options(xtra_table.output = oldOption)
}
