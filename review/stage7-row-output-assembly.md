# Stage 7 row-output assembly extraction

## Purpose

Stage 7 improves the readability of `print.xtable()` by extracting the
cohesive row-output assembly block into an internal helper. The extraction
starts after cell formatting is complete and ends before table-closing,
caption, and label output begins.

## Files changed

- `R/print.xtable.R`
- `review/stage7-row-output-assembly.md`

## Internal helper extracted

- `.xtable.assemble.table.rows()` combines formatted row names and data cells
  with the renderer-specific row and cell delimiters prepared by
  `print.xtable()`. It also appends commands associated with each row boundary
  and preserves the special empty LaTeX fragment historically stored in the
  second assembly column.

The helper is internal and unexported. The public `print.xtable()` signature,
defaults, option names, and return value are unchanged.

## Why this boundary was selected

The remaining body of `print.xtable()` was inspected for another cohesive
implementation boundary. Row-output assembly was selected because it:

- has one clear responsibility;
- consumes already formatted cells and already prepared renderer tokens;
- is shared by LaTeX and HTML without coupling their environment construction;
- preserves output order in one independently understandable operation;
- requires a bounded argument list containing only assembly inputs; and
- removes low-level matrix indexing from the main print method.

Broader extraction of LaTeX or HTML environment construction was rejected for
this stage because those blocks remain tightly connected to captions, labels,
width handling, floating behaviour, and historical warning order. Combining
those concerns would create a larger and less reviewable change.

## Helper documentation and style

The helper has roxygen2-compatible source documentation covering its purpose,
parameters, return value, and preserved ordering. It follows the standing
helper conventions:

- braces are used for every control-flow body;
- the final value is returned implicitly;
- the implicit return is marked with `## Return`;
- styleR-like spacing and wrapping are used; and
- `@keywords internal` is included.

Roxygen2 is not run. `NAMESPACE` and `.Rd` files are not regenerated.

## Behaviour-preservation choices

- Cell formatting remains in `.xtable.format.table.cells()` at its existing
  point in `print.xtable()`.
- The five-fragment cell assembly layout is unchanged.
- The order of row starts, cell prefixes, cell contents, cell suffixes, row
  endings, and inserted row commands is unchanged.
- The LaTeX-specific empty second assembly column is preserved.
- `lastcol[2]` remains appended immediately before the assembled data rows.
- Table-closing, longtable caption and label handling, sanitisation, printing,
  and the invisible return are unchanged.
- LaTeX and HTML environment construction are unchanged.
- Existing errors, warnings, defaults, and specialised print methods are
  unchanged.

## Tests

No new test file is required. The Stage 2 characterisation tests already
compare exact representative LaTeX and HTML output, including row names,
column names, inserted row commands, sanitisation, and content-only output.
The Stage 3 tests continue to protect specialised print methods, and the Stage
5 tests protect argument validation and warning order.

Run every script-style test under `tests/`, remove generated top-level
`xtable.html` and `xtable.tex` files, and run the no-vignettes development
check. The stage is successful only if the check reports exactly:

```text
0 errors | 0 warnings | 0 notes
```
