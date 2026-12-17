# Stage 18.12.6: restore default longtable typography

## Problem

The parallel gallery applied `\footnotesize` and a reduced `\tabcolsep` to its longtable examples after an earlier rendered-width overrun. A direct comparison of `xtable()` and `xtra_table()` output for the same matrix showed identical heading and data rows. The only structural difference was the row-name alignment column (`r` versus `l`), which does not justify smaller typography or reduced column spacing.

## Change

The longtable example now uses the document font and LaTeX's default column separation. The explicit table-scoped command

```r
set_latex_table_commands(
  "\\footnotesize\\setlength{\\tabcolsep}{4pt}"
)
```

has been removed. The continuation example inherits the same default typography from `bigTable`.

The Section 5.1 float barriers introduced in Stage 18.12.5 are retained unchanged.

## Validation

Focused source checks require the default longtable pipeline and reject the former `\footnotesize` and `4pt` `\tabcolsep` workaround. The runner rebuilds the installed vignette artefacts, runs the complete script-style suite, runs focused gallery checks, and requires a clean no-vignettes package check.

## Change boundary

This stage changes vignette presentation and its focused checks only. It makes no production-code or public-API changes.
