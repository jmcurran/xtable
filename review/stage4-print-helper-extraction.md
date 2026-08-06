# Stage 4 print helper extraction

## Purpose

Stage 4 improves the readability of `print.xtable()` by extracting a small number of cohesive internal helpers while preserving its public interface and observable output.

This is a conservative refactoring stage. The existing LaTeX and HTML environment construction remains in `print.xtable()` because those branches are tightly coupled and would create a substantially larger review surface if extracted at the same time.

## Files changed

- `R/print.xtable.R`
- `review/stage4-print-helper-extraction.md`

## Internal helpers extracted

- `.xtable.caption()` separates the full and short caption values stored on the `xtable` object.
- `.xtable.validate.add.to.row()` validates and normalises the existing `add.to.row` structure without changing its accepted forms or error messages.
- `.xtable.prepare.row.commands()` constructs the existing row-ending commands, including ordinary rules and `booktabs` rules.

All helpers are internal and unexported. The signature, defaults, and option names of `print.xtable()` are unchanged.

## Behaviour-preservation choices

- The original execution order is retained, including the historical position of `type` normalisation and validation.
- Existing error and warning text is retained.
- Existing `hline.after`, `add.to.row`, and `booktabs` handling is retained.
- LaTeX and HTML environment assembly is not rewritten.
- Cell formatting and final string assembly are not rewritten.
- Specialised print methods are unchanged.
- `NAMESPACE` and `.Rd` files are unchanged.

## Tests

No new tests are added. The Stage 2 and Stage 3 characterisation tests already exercise representative `print.xtable()`, `print.xtableList()`, `print.xtableFtable()`, and `print.xtableMatharray()` output across the boundaries affected by this refactoring.

Run all existing script-style tests through the package check using:

```bash
tools/check-no-vignettes.R
```

The expected result remains:

```text
0 errors | 0 warnings | 0 notes
```
