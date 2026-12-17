\name{set_html_math_style_exponents}
\alias{set_html_math_style_exponents}
\title{Configure HTML exponent formatting}
\usage{
set_html_math_style_exponents(x, style = c("off", "UTF-8"))
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{style}{Either \code{"off"} or \code{"UTF-8"}.}
}
\value{A modified \code{xtra_table} object.}
\description{
Converts values formatted in exponential notation to a multiplication sign,
power of ten, and Unicode superscript exponent. This avoids requiring MathJax
inside generated HTML table cells.
}
\examples{
table = xtra_table(data.frame(value = c(1.2e-5, 3.4e6))) |>
  set_display("exponential") |>
  set_html_math_style_exponents("UTF-8")
cat(render_html(table))
}
