# Stage 3 specialised print tests

## Purpose

Stage 3 adds characterisation tests for specialised `xtable` print methods before any internal rendering refactor work.

The target methods are:

- `print.xtableList()`
- `print.xtableFtable()`
- `print.xtableMatharray()`

The tests are deliberately script-style tests under `tests/`, matching the existing package testing approach. They do not introduce `testthat`, roxygen2, regenerated documentation, or production-code changes.

## Files added

- `tests/test.specialised.print.characterisation.R`

## Behaviour captured

The new tests capture current behaviour for:

- default `print.xtableMatharray()` LaTeX array rendering;
- scaled `print.xtableMatharray()` output;
- grouped `print.xtableList()` LaTeX rendering with subheadings and message text;
- current unsupported-HTML errors for `print.xtableList()` and `print.xtableFtable()`;
- representative `print.xtableFtable()` LaTeX rendering features for row labels, column labels, and formatted column headings.

## Constraints observed

- No production code was changed.
- No global restyling was performed.
- `NAMESPACE` was not regenerated.
- `.Rd` files were not regenerated.
- Existing exploratory test scripts were left untouched.
- The tests are intended to preserve current behaviour before later refactoring.

## Validation

Validate using the existing no-vignettes development check:

```bash
bash ~/Downloads/xtable_run_stage3.sh --install-files --changes-zip ~/Downloads/xtable_stage3_changes.zip
```

The runner uses `tools/check-no-vignettes.R` when that file is present.

## Expectation corrections during validation

The `print.xtableFtable()` column-heading assertion allows the whitespace
inserted by `format.ftable()` between the opening brace and the heading value.
The LaTeX command, arguments, and heading value remain explicitly checked.
No production code was changed.
