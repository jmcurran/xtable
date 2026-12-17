# Stage 19.8: HTML heading alignment

## Problem

The HTML renderer applied resolved column alignment to body cells but omitted
alignment from ordinary column headings. Browser and vignette CSS therefore
centred headings by default, making header alignment appear inconsistent with
the associated data columns.

## Change

Ordinary HTML column headings now use the same resolved alignment vector as
their corresponding body cells. This copies the effective `xtable` behaviour:

- character columns default to left alignment;
- numeric and logical columns default to right alignment;
- `set_alignment()` overrides those defaults;
- `set_html_column_specification()` supplies its parsed `l`, `c`, and `r`
  alignment;
- the row-name heading remains left aligned; and
- structured spanning headings remain centred unless CSS overrides them.

No public argument or default table data formatting changed.

## Tests

Exact-output tests now require explicit heading alignment for default and
configured tables. Focused assertions cover left-, centre-, and right-aligned
ordinary headings and heading alignment combined with HTML vertical-rule
classes.

## Gallery

The HTML companion gallery explains that headings and body cells share the
resolved alignment. The runner regenerates and stores the HTML vignette and
extracted R source under `inst/doc`.
