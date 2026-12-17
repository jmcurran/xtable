\name{set_html_table_attributes}
\alias{set_html_table_attributes}
\title{Set structured HTML table attributes}
\usage{
set_html_table_attributes(x, attributes = NULL)
}
\arguments{
  \item{x}{An \code{xtra_table} object.}

  \item{attributes}{A named character vector of HTML attribute values, or
  \code{NULL} to remove all configured attributes. Attribute names must be
  unique valid HTML-style names and must not be \code{id}.}
}
\value{
The modified \code{xtra_table} object.
}
\description{
Sets escaped attributes on the opening HTML table element produced by
\code{render_html()}. The table \code{id} remains controlled by
\code{set_label()} and cannot be supplied here.
}
\examples{
table = xtra_table(data.frame(x = 1:2)) |>
  set_html_table_attributes(c(
    class = "results",
    `aria-label` = "Regression results"
  ))

render_html(table)
}
