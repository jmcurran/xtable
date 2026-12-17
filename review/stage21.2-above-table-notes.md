# Stage 21.2: above-table notes

## Change boundary

Stage 21.2 completes the initial table-note stage by allowing semantic notes to
be positioned either above or below an `xtra_table`.

The public interface now accepts:

```r
add_table_note(x, text, marker = NULL, position = c("below", "above"))
```

The default remains `"below"`, preserving Stage 21.1 behaviour.

## Rendering

LaTeX above notes are emitted immediately before the configured tabular or
longtable environment. Below notes retain their existing position after the
environment and any bottom caption or label.

HTML above notes are rendered in a structured note block before the `<table>`
element. Below notes remain after the table. Empty positional note containers
are not emitted.

## Preservation

Tables without notes retain exact existing output. Notes remain ordered within
each position, use existing renderer sanitisation and escaping, and remain
independent of cell-linked footnote semantics.

## Excluded work

This stage does not add cell references, automatic marker allocation, repeated
longtable notes, page-aware placement, or note styling controls.
