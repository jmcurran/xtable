\name{set_horizontal_rules}
\alias{set_horizontal_rules}
\title{Set horizontal rules for an xtra table}
\usage{set_horizontal_rules(x, positions, style = c("standard", "booktabs"))}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{positions}{Integer rule positions between \code{-1} and the number of data rows. Use \code{integer()} to suppress all rules.}
\item{style}{Either \code{"standard"} or \code{"booktabs"}.}
}
\value{A modified \code{xtra_table} object.}
\description{Stores logical row boundaries at which renderers should draw horizontal rules.}
\examples{
table = xtra_table(data.frame(a = 1:3)) |>
  set_horizontal_rules(c(-1, 0, 1, 3), style = "booktabs")
cat(render_latex(table))
}
