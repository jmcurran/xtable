# Stage 17.7: xtra table name inclusion

## Purpose

Expose the existing renderer-independent row- and column-name inclusion state
through a small composable public API. The Stage 17.6 object already stores
`includeRowNames` and `includeColumnNames`, and both renderers already honour
those values.

## API decision

The principal functions are:

```r
include_row_names(x, include = TRUE)
include_column_names(x, include = TRUE)
```

The logical `include` argument means the same function can include or omit the
relevant names. This avoids requiring a separate operation for the underlying
state change and permits explicit forms such as:

```r
x |> include_row_names(FALSE)
x |> include_col_names(FALSE)
```

The following convenience forms are retained because they read naturally in a
pipeline and make the gallery translations easy to scan:

```r
omit_row_names(x)
omit_column_names(x)
omit_col_names(x)
```

Each omit function is only a readable wrapper for the corresponding include
function with `include = FALSE`; it does not duplicate validation or mutation
logic.

`include_col_names` is exported as the shorter alias of
`include_column_names`. `omit_col_names` provides the matching short form for
symmetry. The longer names remain available because they were part of the
agreed Stage 17.7 roadmap and are self-explanatory.

Ordinary functions are used because the operation applies only to validated
`xtra_table` objects and has no demonstrated dispatch requirement.

## Change boundary

The functions validate the input, change only the relevant logical table flag,
and return the modified copy. They add no stored state and no renderer-specific
configuration. Constructor defaults remain `TRUE` for both flags.

The established `xtable()` and `print.xtable()` APIs are untouched.

## Documentation

All new public entry points have roxygen2-compatible source documentation.
Checked-in manual pages document the include argument, the omit wrappers and
the short column aliases. `NAMESPACE` is updated deliberately rather than
regenerated globally.

## Tests

The focused tests cover all four combinations of row- and column-name
inclusion. For every combination they verify stored state and exact LaTeX and
HTML output. They also verify:

* constructor defaults;
* restoration through the default `include = TRUE` argument;
* equivalence of omit wrappers and explicit `FALSE` calls;
* short and long column-name aliases;
* idempotence;
* copy semantics; and
* validation errors.

## Gallery parity

The basic row-name suppression, column-name suppression, and combined
suppression examples are now exactly reproducible through `xtra_table`.

The row-name example with custom LaTeX alignment remains blocked by Stage
17.10. The column-name example with custom horizontal-rule positions remains
blocked by Stage 17.12. Consequently, Stage 17.7 does not claim parity for the
entire suppression section.

## Roadmap

No implementation finding requires a change to the seven-stage roadmap. The
next boundary remains Stage 17.8, rectangular source construction.

## Commit message

Add xtra table name inclusion controls
