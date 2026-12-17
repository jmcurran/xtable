# Stage 23: row-name column label

## Goal

Add one optional renderer-independent display label for the heading cell above
the row-name column.

## Change boundary

Stage 23 adds `table$rowNameLabel`, configured by `set_row_name_label()`. The
underlying row names are unchanged. The stored label is emitted only when both
row names and the ordinary column-heading row are displayed.

The LaTeX renderer applies the existing column-heading sanitiser and preserves
complete inline mathematical fragments. The HTML renderer applies the existing
heading escaping. Existing alignment, column-heading rotation, grouped heading
rows, and renderer order remain unchanged.

No per-row replacement labels or broader row-name metadata are introduced.

## Focused coverage

The stage adds focused tests for constructor state, validation, default output,
exact LaTeX and HTML output, escaping, complete mathematical labels, hidden row
names, hidden column headings, rotated column headings, grouped heading rows,
and renderer-order independence.
