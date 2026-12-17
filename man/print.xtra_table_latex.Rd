\name{print.xtra_table_latex}
\alias{print.xtra_table_latex}
\alias{print.xtra_table_html}
\title{Print rendered xtra table output}
\usage{
\method{print}{xtra_table_latex}(x, ...)

\method{print}{xtra_table_html}(x, ...)
}
\arguments{
  \item{x}{A rendered xtra table character value.}
  \item{...}{Additional arguments, currently unused.}
}
\value{
\code{x}, invisibly.
}
\description{
Prints a classed LaTeX or HTML rendering without quotes, indices, or escaped
backslashes. This permits rendered output to be emitted directly from an
\code{results = "asis"} vignette chunk while retaining the rendered value as a
character object.
}
