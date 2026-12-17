# Stage 22.1 — renderer-independent column display labels

## Goal

Add user-facing column labels to `xtra_table` without renaming the canonical
source data or introducing renderer-specific label configuration.

## Change boundary

Stage 22.1 adds:

- `table$columnLabels`, with `NULL` retaining source names;
- `set_column_labels()` for complete unnamed and exact-name partial replacement;
- resolution of partial replacements to a complete source-order label vector;
- LaTeX and HTML heading integration;
- complete-fragment inline mathematics in `$...$` and `\\(...\\)` form;
- preservation of established statistical mathematical headings when their
  source labels remain unchanged; and
- focused state, validation, escaping, rotation, heading-row, statistical-source,
  and dual-rendering tests.

## Preserved behaviour

The stage does not change `names(x$data)`, row names, row-label behaviour,
heading-row semantics, renderer defaults, or output when no labels are set.
Column labels remain configured while the ordinary column-name row is hidden and
reappear when it is included again.

## Excluded work

This stage does not add row-name replacement, a row-name-column heading, mixed
text-and-mathematics markup, automatic labels, selector syntax, row groups, or
cell styling.
