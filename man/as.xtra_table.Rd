\name{as.xtra_table}
\alias{as.xtra_table}
\alias{as.xtra_table.default}
\alias{as.xtra_table.xtra_table}
\alias{as.xtra_table.xtable}
\title{Coerce an object to an xtra table}
\usage{
as.xtra_table(x, ...)
\method{as.xtra_table}{default}(x, ...)
\method{as.xtra_table}{xtra_table}(x, ...)
\method{as.xtra_table}{xtable}(x, ...)
}
\arguments{
\item{x}{An object to convert.}
\item{...}{Arguments passed to \code{xtra_table()} by the default method.}
}
\value{An object of class \code{xtra_table}.}
\description{Converts an existing table, preserving supported classic formatting,
or constructs a new table from a supported source. Existing \code{xtra_table}
objects are validated and returned unchanged.}
\details{The \code{xtable} method preserves the rectangular data, row and column
names, digits (including per-cell matrices), supported display codes, portable
alignment and vertical rules, full caption, and label. Negative digits select
scientific notation when consistent within a column. Mixed scientific and fixed
digits within a column cannot be represented and produce an error. Display
codes not supported by \code{set_display()} also produce an error.
LaTeX-specific alignment is retained for LaTeX with a warning that other formats
infer alignment. A short caption is omitted with a warning. Options supplied
only to \code{print.xtable()} are not stored in the source and cannot be recovered.}
\examples{
old = xtable(head(mtcars), digits = 1, caption = "Six cars")
tbl = as.xtra_table(old)
render(tbl, format = "html")
}
