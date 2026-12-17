\name{render_html}
\alias{render_html}
\title{Render an xtra table as HTML}
\usage{
render_html(x)
}
\arguments{
  \item{x}{An \code{xtra_table} object.}
}
\value{
A single character value of class \code{"xtra_table_html"} containing the
rendered HTML table.
}
\description{
Renders a validated \code{xtra_table} object as a deterministic HTML table
fragment. Rendering is side-effect free: the result is returned and is neither
printed nor written to a file.
}
\details{
The renderer supports the current renderer-independent table and formatting
state. It includes row and column names according to the logical table state,
applies alignment, digits, display, and missing-value settings, and emits
caption and label metadata when present. Column headings are emitted as scoped
column headers, structured spanning headings as column groups, and included row
names as scoped row headers. Ordinary column headings and body cells share the
resolved column alignment, emitted with CSS \code{text-align} declarations
rather than obsolete HTML \code{align} attributes. Structured spanning headings
remain centred by default.

Structured attributes for the opening table element may be configured with
\code{set_html_table_attributes()}. Attribute names are validated and values
are escaped. The table \code{id} remains controlled by \code{set_label()}.
Text and attribute values are escaped for ordinary HTML table use.
}
\examples{
data = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75)
)

html = xtra_table(data) |>
  set_caption("Regression results") |>
  render_html()

print(html)
}
