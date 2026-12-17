# Stage 17.5: minimal `xtra_table` LaTeX renderer

## Purpose

Add the first explicit, side-effect-free renderer for the parallel
`xtra_table` API without changing the established `xtable` API.

## Change boundary

Stage 17.5 adds `render_latex()`. It renders the currently supported logical
and formatting state to one deterministic LaTeX table fragment and returns the
fragment as a single character value. It does not print, write files, add a
print method, or add renderer-specific configuration verbs.

The renderer supports:

* caption and label metadata;
* inclusion of row and column names from the current object state;
* renderer-independent alignment;
* digits and display formats;
* missing-value representation; and
* escaping of ordinary LaTeX special characters.

Non-empty LaTeX renderer-specific state is rejected explicitly because no such
settings have yet been designed.

## Files changed

* `R/xtra-table.R`
* `NAMESPACE`
* `man/render_latex.Rd`
* `man/xtra-table-internal.Rd`
* `tests/test.xtra_table.latex-renderer.R`
* `tools/check-xtra-table-latex-renderer.R`
* `review/stage17-xtra-table-design.md`
* `review/stage17.5-xtra-table-latex-renderer.md`

## Design decisions

Default alignment is left for non-numeric columns and right for numeric and
logical columns. Default display is string for non-numeric columns, integer for
integer columns, and fixed with two digits for other numeric columns. Explicit
formatting state overrides these defaults.

The renderer always returns a complete `table` and `tabular` fragment. Caption
and label commands are omitted when their metadata are `NULL`.

## Tests and checks

Focused exact-output tests cover configured output, default output, text
escaping, missing values, side-effect-free return behaviour, malformed input,
and rejection of unsupported renderer state. The structural check verifies the
public export, documentation, exact-output test, design update, and absence of
an `xtra_table` print method or file-writing API.
