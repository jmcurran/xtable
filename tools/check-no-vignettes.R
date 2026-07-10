#!/usr/bin/env Rscript

# Run the xtable development check used for the staged modernisation work.
#
# This intentionally avoids rebuilding vignettes. The current baseline was
# established this way because TeX was not available on the development machine.
# The command still checks package source, examples, documentation, namespace,
# and the existing script-style tests.

if (!requireNamespace("devtools", quietly = TRUE)) {
  stop("The devtools package is required to run this check.", call. = FALSE)
}

devtools::check(
  document = FALSE,
  build_args = "--no-build-vignettes",
  args = "--ignore-vignettes"
)
