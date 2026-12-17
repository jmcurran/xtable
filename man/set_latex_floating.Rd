\name{set_latex_floating}
\alias{set_latex_floating}
\alias{set_latex_floating_environment}
\alias{set_latex_placement}
\alias{set_latex_environments}
\alias{set_latex_alignment}
\alias{set_latex_table_commands}
\alias{set_latex_caption_position}
\title{Configure xtra table LaTeX output}
\usage{
set_latex_floating(x, floating = TRUE)
set_latex_floating_environment(x, environment = "table")
set_latex_placement(x, placement = "ht")
set_latex_environments(x, environments = "center")
set_latex_alignment(x, alignment)
set_latex_table_commands(x, commands = NULL)
set_latex_caption_position(x, position = c("bottom", "top"))
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{floating}{A single non-missing logical value.}
\item{environment}{A single non-empty floating-environment name.}
\item{placement}{\code{NULL}, or a placement specification using \code{h}, \code{t}, \code{b}, \code{p}, and \code{!}.}
\item{environments}{\code{NULL}, or nested LaTeX environment names. \code{"center"} emits \code{\\centering}.}
\item{alignment}{\code{NULL}, or one raw LaTeX tabular alignment specification.}
\item{commands}{\code{NULL}, or LaTeX commands inserted before the tabular environment.}
\item{position}{Either \code{"bottom"} or \code{"top"}.}
}
\value{A modified \code{xtra_table} object.}
\description{Sets renderer-specific LaTeX configuration without changing logical table or HTML renderer state.}
\examples{
table = xtra_table(data.frame(x = 1:2)) |>
  set_latex_placement("ht") |>
  set_latex_alignment("|r|r|")
}
