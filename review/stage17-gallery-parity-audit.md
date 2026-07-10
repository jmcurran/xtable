# Stage 17 gallery-parity audit

## Purpose

This audit maps examples in `vignettes/xtableGallery.Rnw` to the capabilities
of the parallel `xtra_table` API. An example is marked exactly reproducible only
when the same source object, table state and relevant renderer behaviour can be
expressed without simplifying the original example.

## Stage 17.7: row- and column-name inclusion

| Original gallery example | Stage 17.7 status | New-API expression | Remaining blocker |
|---|---|---|---|
| Basic suppression of row names | Exactly reproducible | `xtra_table(tli[1:10, ]) |> omit_row_names()` or `include_row_names(FALSE)` | None |
| Row-name suppression with custom LaTeX alignment | Partially enabled | Name suppression is expressible | Stage 17.10 renderer-specific LaTeX alignment |
| Basic suppression of column names | Exactly reproducible | `xtra_table(tli[1:10, ]) |> omit_col_names()` or `include_col_names(FALSE)` | None |
| Column-name suppression with custom `hline.after` | Partially enabled | Name suppression is expressible | Stage 17.12 rules and table structure |
| Suppression of both row and column names | Exactly reproducible | `xtra_table(tli[1:10, ]) |> omit_row_names() |> omit_col_names()` | None |

Later gallery examples that combine name suppression with `booktabs`,
`add.to.row`, fixed-width LaTeX columns or advanced environments are not Stage
17.7 parity examples. They remain assigned to the later roadmap stages that
provide those additional capabilities.

## Next boundary

Stage 17.8 should inspect rectangular source construction for matrices,
time-series objects and simple contingency tables. No source-class expansion is
included in Stage 17.7.
