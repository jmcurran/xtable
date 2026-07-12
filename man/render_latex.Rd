\name{render_latex}
\alias{render_latex}
\title{Render an xtra table as LaTeX}
\usage{
render_latex(x)
}
\arguments{
  \item{x}{An \code{xtra_table} object.}
}
\value{
A single character value of class \code{"xtra_table_latex"} containing the
rendered LaTeX table.
}
\description{
Renders a validated \code{xtra_table} object as a deterministic LaTeX table
fragment. Rendering is side-effect free: the result is returned and is neither
printed nor written to a file.
}
\details{
The renderer supports the current renderer-independent table and formatting
state. It includes row and column names according to the logical table state,
applies alignment, digits, display, and missing-value settings, and emits
caption and label metadata when present.

Supported renderer-specific settings control floating output, placement,
nested environments, raw tabular alignment, table-level commands, and caption
position. Text values are escaped for ordinary LaTeX table use. The default
floating setting is read from the \code{xtra_table.floating} option and defaults
to \code{TRUE} when that option is unset. An explicit setting made with
\code{set_latex_floating()} takes precedence.
}
\examples{
data = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75)
)

latex = xtra_table(data) |>
  set_caption("Regression results") |>
  render_latex()

print(latex)
}
