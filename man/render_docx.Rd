\name{render_docx}
\alias{render_docx}
\title{Render an xtra table for Word}
\usage{
render_docx(x, max_width = 6.5)
}
\arguments{
\item{x}{An \code{xtra_table} object.}

\item{max_width}{Maximum table width in inches. The default fits US Letter
pages with one-inch margins.}
}
\value{
A \code{flextable} object.
}
\description{
Converts an xtra table to an editable Word table. The returned object can be
used in a Word R Markdown document, saved with
\code{flextable::save_as_docx()}, or added to an existing document with
\code{flextable::body_add_flextable()}.
}
\details{
The renderer uses the shared cell formatting, alignment, and labels.
It supports grouped headings, horizontal rules, captions, table notes,
and name rotation. The heading region repeats across Word pages.
Labels and cell values are rendered as ordinary text.
}
\examples{
if (requireNamespace("flextable", quietly = TRUE)) {
  table = xtra_table(head(mtcars)) |>
    set_caption("Fuel economy of six cars") |>
    set_row_name_label("Model")
  word_table = render_docx(table)
}
}
