\name{set_html_css}
\alias{set_html_css}
\title{Attach custom CSS to an HTML table}
\usage{
set_html_css(x, css = NULL)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{css}{\code{NULL}, or one non-empty character value containing CSS.}
}
\value{A modified \code{xtra_table} object.}
\description{Stores arbitrary CSS text and emits it immediately before the rendered HTML table. Use a table label or class to scope selectors.}
\examples{
table = xtra_table(data.frame(a = 1:2)) |>
  set_label("plain") |>
  set_html_css("#plain th { font-weight: normal; }")
render_html(table)
}
