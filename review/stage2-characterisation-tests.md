# Stage 2: Characterisation tests for core rendering

## Purpose

This stage adds script-style characterisation tests for representative
`print.xtable()` output. The intent is to capture current behaviour before any
later refactoring of `R/print.xtable.R` or related internals.

## Changes

- Added `tests/test.print.xtable.characterisation.R`.
- Covered representative LaTeX output from `print.xtable()`.
- Covered HTML output from `print.xtable()`.
- Covered `include.rownames`, `include.colnames`, `booktabs`,
  `sanitize.*.function`, and `only.contents` behaviour.
- Added `tools/xtable_finish_stacked_branch.sh` as an optional branch finish/tag helper.

## Validation

Run the no-vignettes development check:

```r
devtools::check(
  document = FALSE,
  build_args = "--no-build-vignettes",
  args = "--ignore-vignettes"
)
```

## Deliberately not changed

- No production R code was changed.
- No public API behaviour was changed.
- No roxygen2 conversion was attempted.
- `NAMESPACE` and `.Rd` files were not regenerated.
- The existing script-style test approach was retained.

## Notes

The exact expected output includes current quirks such as the repeated LaTeX
rule emitted when both row names and column names are suppressed. This is
intentional characterisation, not an endorsement of changing or preserving that
quirk forever.
