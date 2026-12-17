\name{print.xtra_table}
\alias{print.xtra_table}
\title{Print an xtra table}
\usage{
\method{print}{xtra_table}(x, ..., format = NULL)
}
\arguments{
  \item{x}{An \code{xtra_table} object.}
  \item{...}{Additional arguments, currently unused.}
  \item{format}{Output format. When \code{NULL}, the value of
  \code{getOption("xtra_table.output", "latex")} is used.}
}
\value{
The original \code{xtra_table} object, invisibly.
}
\description{
Selects the configured output renderer and prints its classed rendered result.
This method is a display facade; \code{render_latex()} and
\code{render_html()} remain side-effect free.
}
\examples{
oldOption = getOption("xtra_table.output")
options(xtra_table.output = "latex")
xtra_table(data.frame(value = 1:2))
options(xtra_table.output = oldOption)
}
