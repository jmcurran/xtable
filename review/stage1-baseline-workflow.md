# Stage 1: baseline hygiene and development workflow

## Purpose

This stage establishes a repeatable development check workflow for conservative
modernisation of `xtable`. It does not change package source code, exported
behaviour, documentation generation, or tests.

The package currently has `.Rnw` vignettes and a full vignette rebuild requires a
working TeX installation. Until that is available, the agreed baseline check is a
package check with vignette rebuilding disabled.

## Check command

The check can be run directly with:

```r
devtools::check(
  document = FALSE,
  build_args = "--no-build-vignettes",
  args = "--ignore-vignettes"
)
```

or from the package root with:

```bash
Rscript tools/check-no-vignettes.R
```

## Expected baseline

The current expected result is:

```text
0 errors | 0 warnings | 0 notes
```

## Scope deliberately avoided

This stage deliberately avoids:

- changing files under `R/`;
- changing script-style tests under `tests/`;
- converting documentation to roxygen2;
- regenerating `NAMESPACE` or files under `man/`;
- changing documented defaults or public behaviour;
- rewriting or refactoring `print.xtable()`.

## Next stage

The next recommended stage is to add characterisation tests for representative
`print.xtable()` output before any production-code refactoring.
