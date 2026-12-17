\name{render}
\alias{render}
\alias{render.xtra_table}
\alias{print.xtra_table_rendered}
\alias{as.character.xtra_table_rendered}
\alias{knit_print.xtra_table}
\alias{knit_print.xtra_table_rendered}
\title{Render a table for LaTeX, HTML, or Word}
\usage{
render(x, format = NULL, ...)
\method{render}{xtra_table}(x, format = NULL, ...)
\method{print}{xtra_table_rendered}(x, ...)
\method{as.character}{xtra_table_rendered}(x, ...)
}
\arguments{
\item{x}{An \code{xtra_table}, or a rendered result for the printing and character methods.}
\item{format}{\code{NULL} for automatic selection, or \code{"latex"},
\code{"html"}, or \code{"docx"}. Unambiguous abbreviations are accepted.}
\item{...}{Arguments passed to the backend, such as \code{max_width} for Word.}
}
\value{\code{render()} returns an \code{xtra_table_rendered} object with
\code{format} and \code{value} components. The value is classed character output
for HTML or LaTeX, and a \code{flextable} for Word. Printing returns the result
invisibly. Character conversion extracts HTML or LaTeX text; Word conversion
to text produces an explanatory error.}
\description{Provides a common interface to the individual rendering backends.
Rendering creates an object without printing it or writing a file.}
\details{An explicit format always wins. Otherwise, when knitr is running,
the document target selects HTML, LaTeX (including PDF through LaTeX), or Word.
Unsupported or unknown document targets produce an error. Outside knitting,
\code{getOption("xtra_table.output", "latex")} selects the default.

The knitr methods allow a bare table or rendered result in R Markdown or a
Quarto document using the knitr engine. Word results delegate to flextable's
knitting method. Explicit \code{print()} calls also work in chunks and loops;
they emit raw table output without changing the chunk's options or the
formatting of ordinary console output.
Outside knitting, printing a Word result displays guidance for saving or
extracting it instead of opening a viewer.

\code{render_latex()}, \code{render_html()}, and \code{render_docx()} remain
available for direct backend access. In particular, \code{render_docx()} returns
a \code{flextable} for further styling. \code{render_table()} is the compatibility
interface returning the backend value directly. Base \code{cat()} is unchanged;
use \code{cat(as.character(result))} for a text result.

The name \code{render} is also used by rmarkdown. Use \code{xtable::render()}
and \code{rmarkdown::render()} to distinguish table and document rendering
when both packages are attached.}
\examples{
tbl = xtra_table(head(mtcars))
result = render(tbl, "html")
print(result)
if (requireNamespace("flextable", quietly = TRUE)) {
  result = render(tbl, "docx", max_width = 6)
  inherits(result$value, "flextable")
}
}
