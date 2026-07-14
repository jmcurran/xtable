# Stage 17.6: minimal `xtra_table` HTML renderer

## Purpose

Add the second explicit, side-effect-free renderer for the parallel
`xtra_table` API and test whether the current logical and formatting state can
be interpreted independently by both LaTeX and HTML renderers.

## Change boundary

Stage 17.6 adds `render_html()`. It renders the currently supported logical and
formatting state to one deterministic HTML table fragment and returns the
fragment as a single character value. It does not print, write files, add a
print method, add renderer-specific configuration verbs, or alter the existing
`xtable()` / `print.xtable()` implementation.

The renderer supports:

* caption and label metadata;
* inclusion of row and column names from the current object state;
* renderer-independent alignment;
* digits and display formats;
* missing-value representation; and
* escaping of ordinary HTML special characters.

Non-empty HTML renderer-specific state is rejected explicitly because no such
settings have yet been designed.

## Files changed

* `R/xtra-table.R`
* `NAMESPACE`
* `man/render_html.Rd`
* `man/xtra-table-internal.Rd`
* `tests/test.xtra_table.html-renderer.R`
* `tools/check-xtra-table-html-renderer.R`
* `review/stage17-xtra-table-design.md`
* `review/stage17.6-xtra-table-html-renderer.md`

## Design decisions

The renderer emits a complete `<table>` fragment with optional `<caption>`, an
optional table `id` derived from the renderer-independent label, a `<thead>`
when column names are included, and a `<tbody>` in all cases. Alignment is
represented explicitly on data cells so that the currently supported logical
alignment state remains visible in deterministic output.

Default alignment and numeric formatting match the rules already established
for `render_latex()`: non-numeric columns are left aligned, numeric and logical
columns are right aligned, integer columns use integer display, numeric columns
use fixed display, and default digits are two.

The HTML implementation has renderer-specific helpers rather than refactoring
the new LaTeX renderer into shared infrastructure. Although some formatting
logic is currently parallel, a shared abstraction is not yet necessary to
complete this coherent boundary and would increase the risk of changing the
already validated LaTeX output.

## Tests and checks

The focused tests capture exact configured and default HTML output, including
metadata, alignment, number formatting, missing values, row and column names,
and escaping. They also verify errors for non-empty HTML renderer state and
invalid input.

The structural check verifies the source definitions, export, documentation,
exact-output tests, resolved design statement, and continued absence of print
or file-writing behaviour.

## Behaviour deliberately unchanged

The existing `xtable` class, constructor, print methods, specialised methods,
LaTeX and HTML output, warnings, errors, options, and documentation are not
changed. `render_latex()` is not refactored and its exact-output tests remain
the behavioural guard.

## Further structural stages

No further structural stage is warranted at this point. The current object
model has now supported two independent renderers without renderer-specific
state leaking into logical or formatting components. Extracting shared cell
formatting may become worthwhile if a third renderer or additional formatting
features create material duplication, but doing so now would be speculative.
The next stage should therefore be selected from a concrete user-facing
capability, such as renderer-specific configuration or separate file output,
rather than structural cleanup for its own sake.

## Commit message

Add minimal xtra_table HTML renderer
