# Stage 20.4.1: LaTeX test backslash expectation repair

## Diagnosis

The Stage 20.4 implementation completed package installation and reached the new focused alignment test. The test then failed because its fixed-string assertion searched for two literal backslashes before `begin`:

```r
grepl("\\\\begin{tabular}{crlclr}", latexBefore, fixed = TRUE)
```

The rendered LaTeX correctly contains one backslash, as do the established exact-output tests elsewhere in the package.

## Repair

The focused test now searches for the established LaTeX fragment:

```r
grepl("\\begin{tabular}{crlclr}", latexBefore, fixed = TRUE)
```

No production code, public interface, documentation, or renderer behaviour changes in this repair.

## Preservation boundary

Stage 20.4.1 preserves all Stage 20.4 implementation changes and reruns the complete script-style test suite and no-vignettes package check before committing.
