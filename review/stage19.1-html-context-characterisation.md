# Stage 19.1 HTML context characterisation

## Goal

Complete the remaining characterisation needed before modernising HTML output.
This stage changes no production renderer code.

## Historical `print.xtable(type = "html")` coverage

The new focused tests record current behaviour for:

- escaping of ordinary headings, row names, cells, and missing-value text;
- raw caption insertion;
- the unquoted raw named-anchor label context;
- independent text, row-name, and column-name sanitiser functions;
- pass-through `html.table.attributes`, including class, ID, data, ARIA,
  style, width, cellspacing, and cellpadding attributes;
- raw HTML inserted through `add.to.row`; and
- blank and duplicate column headings.

These expectations intentionally retain output that is obsolete, malformed, or
unsafe by modern HTML5 standards. They are evidence for later design work, not
endorsement of the historical behaviour.

## `xtra_table::render_html()` coverage

The new tests record current behaviour for:

- escaping captions, table IDs, headings, row names, and cells;
- logical and non-finite numeric values;
- the current use of `th` for headings and `td` for row names;
- the absence of `scope` attributes;
- the continued use of presentational `align` attributes;
- zero-row and zero-column data frames;
- structured heading rows and `colspan`;
- rotated row and column names; and
- rule-position classes.

Existing tests continue to protect name inclusion, ordinary exact output,
formatting, renderer validation, and other structured-table features. Stage
19.1 adds only the contexts not already protected adequately.

## Stage 19.1.4 fixture repair

The historical HTML expectations distinguish the renderer's alignment matrix
from its final sanitisation pass. Row names retain the default right alignment,
whereas `sanitize.final()` removes `align="left"` from character data cells.
The repaired tests therefore record the actual historical fragments rather than
preferred or inferred markup. The assertion helper also prints the complete
actual output when a future expected-fragment check fails.

## Preservation boundary

Stage 19.1 must not alter:

- `print.xtable()` or its historical HTML output;
- `render_html()` or its current HTML output;
- any public argument, option, warning, error, S3 dispatch, or sanitiser hook;
- LaTeX output; or
- file-writing and printing behaviour.

## Next design direction

The characterisation supports a staged roadmap:

1. modernise `xtra_table::render_html()` as the new HTML5 reference renderer;
2. add semantic header associations and replace obsolete presentation with a
   deliberate CSS contract in small stages; and
3. later investigate an opt-in modern HTML route for historical `xtable`
   objects while leaving `type = "html"` unchanged.

## Stage 19.1.5 runner repair

The Stage 19.1.5 runner treats the characterisation test as the substantive
stage change and keeps routine validation output concise. It captures package
installation, script-test, and structural-check output in temporary logs,
printing those logs only when a command fails. It also excludes
`tools/check-source-equivalence.R` from the zero-argument maintenance-check
loop because that diagnostic requires explicit before and after source
directories.

## Stage 19.1.6 runner repair

The Stage 19.1.6 runner no longer executes every file matching
`tools/check-*.R`. Several permanent maintenance tools are diagnostics with
required arguments or historical source-pattern assumptions, so filename
matching is not a reliable indication that a check is valid without
configuration. The runner now performs the complete script-style test suite,
the permanent NEWS coverage check, and the established strict no-vignettes
package check. This repair changes runner logic only; production code and the
characterisation expectations remain unchanged.
