# Stage 5 print argument validation

## Purpose

Stage 5 improves the readability of `print.xtable()` by extracting a small,
cohesive group of argument-validation and argument-adjustment operations into
internal helpers. The change preserves the public interface, validation order,
error and warning text, and rendered LaTeX and HTML output.

## Files changed

- `R/print.xtable.R`
- `tests/test.print.argument.validation.R`
- `review/stage5-print-argument-validation.md`

## Internal helpers extracted

- `.xtable.validate.print.arguments()` validates and normalises `type`, applies
  the existing `margintable` placement adjustment, validates
  `table.placement`, and validates `caption.placement`.
- `.xtable.adjust.longtable.floating()` applies the existing warning and
  disables floating when `tabular.environment = "longtable"`.

Both helpers remain internal and unexported.

## Behaviour-preservation choices

- Validation remains at its historical position after row-command preparation.
- The `longtable` adjustment remains inside the LaTeX branch.
- Existing error and warning text is unchanged.
- Existing argument defaults and option names are unchanged.
- LaTeX and HTML rendering code is not rewritten.
- Specialised print methods are unchanged.
- `NAMESPACE` and `.Rd` files are unchanged.

## Tests

The new script-style test protects:

- the exact errors for invalid `type`, `table.placement`, and
  `caption.placement` values;
- the exact `margintable` warning and removal of table placement;
- the exact `longtable` warning and disabling of the floating table wrapper.

The Stage 2 and Stage 3 characterisation tests continue to protect exact core
and specialised print output.

Run all script-style tests and the no-vignettes development check using:

```bash
tools/check-no-vignettes.R
```

The expected result remains:

```text
0 errors | 0 warnings | 0 notes
```
