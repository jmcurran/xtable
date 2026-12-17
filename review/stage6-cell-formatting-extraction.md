# Stage 6 cell-formatting extraction

## Purpose

Stage 6 improves the readability of `print.xtable()` by extracting the
cohesive table-body cell-formatting block into an internal helper. It also adds
roxygen2-compatible source documentation to all internal helpers introduced in
Stages 4-6 without activating roxygen2 or regenerating package documentation.

## Files changed

- `R/print.xtable.R`
- `review/stage6-cell-formatting-extraction.md`

## Internal helper extracted

- `.xtable.format.table.cells()` prepares row names and data cells for final
  LaTeX or HTML assembly. It retains factor and list conversion, scalar and
  matrix-valued digit handling, `formatC()` arguments, missing-value
  replacement, numeric sanitisation, text sanitisation, and optional row-name
  rotation.

The helper remains internal and unexported. The public `print.xtable()`
signature, defaults, and option names are unchanged.

## Helper documentation

Roxygen2-compatible source documentation has been added to:

- `.xtable.caption()`;
- `.xtable.validate.add.to.row()`;
- `.xtable.prepare.row.commands()`;
- `.xtable.validate.print.arguments()`;
- `.xtable.adjust.longtable.floating()`;
- `.xtable.format.table.cells()`.

The documentation describes each helper's responsibility, parameters, return
value, and important historical behaviour. Selective internal comments explain
matrix-valued digit handling and the order of missing-value replacement and
sanitisation.

Roxygen2 is not run in this stage. No `.Rd` files or `NAMESPACE` entries are
generated or changed.

## Internal coding conventions

All extracted helpers use braced blocks for every control-flow statement, even
when a branch or loop contains only one statement. Helpers return their final
expression implicitly unless an explicit early return is genuinely required.


## Behaviour-preservation choices

- Cell formatting remains at its historical position after column-name output
  and before final row assembly.
- Existing row-name, factor, list, numeric, missing-value, and sanitisation
  behaviour is retained.
- The existing `format.args` defaulting and decimal-mark handling are retained.
- LaTeX and HTML environment construction is unchanged.
- Final string assembly is unchanged.
- Existing errors, warnings, defaults, and output ordering are unchanged.
- Specialised print methods are unchanged.

## Tests

No new test file is required. The Stage 2 characterisation tests already cover
representative numeric and text cell formatting, row names, missing values,
sanitisation, LaTeX output, and HTML output. The Stage 3 tests continue to
protect specialised print methods, and the Stage 5 test protects argument
validation and adjustment.

Run every script-style test under `tests/` and the no-vignettes development
check. The required result is exactly:

```text
0 errors | 0 warnings | 0 notes
```

- Marks each implicit helper return with a `## Return` comment.

## Formatting follow-up

After the initial Stage 6 commit, the extracted helpers were reformatted without
changing their expressions or behaviour. The cleanup:

* removes avoidable whitespace warnings and awkward inherited line breaks;
* uses braces for every conditional and loop body;
* formats long conditions and function calls consistently;
* keeps implicit return values marked with `## Return`;
* leaves `print.xtable()` outside the extracted helper region unchanged;
* does not run roxygen2 or regenerate `NAMESPACE` or `.Rd` files.

The complete script-style test suite and the strict no-vignettes development
check must still report exactly `0 errors | 0 warnings | 0 notes` before the
formatting follow-up is committed.
