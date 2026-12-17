\name{set_math_style_exponents}
\alias{set_math_style_exponents}
\title{Configure renderer-independent exponent formatting}
\usage{
set_math_style_exponents(x, style = c("off", "UTF-8"))
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{style}{Either \code{"off"} or \code{"UTF-8"}.}
}
\value{A modified \code{xtra_table} object.}
\description{
Configures the portable exponent styles supported by both the LaTeX and HTML
renderers. The setting is stored for both renderers so that the same table
object can be rendered reproducibly in either format.
}
\examples{
table = xtra_table(data.frame(value = c(1.2e-5, 3.4e6))) |>
  set_display("exponential") |>
  set_math_style_exponents("UTF-8")
cat(render_latex(table))
cat(render_html(table))
}
