# Stage 17.4 review: first `xtra_table` formatting verbs

## Goal

Add the first renderer-independent formatting verbs without implementing output.

## Implemented

* `set_alignment()` stores `left`, `center`, or `right` per data column.
* `format_digits()` stores non-negative integer digits per data column.
* `set_display()` stores renderer-independent display categories per data column.
* `set_missing_value()` stores the character representation for missing data.

Single column-format values are expanded across all data columns. `NULL` clears
alignment, digits, and display instructions. Missing-value representation
remains an explicit character value.

## Preservation boundary

No existing `xtable()` or `print.xtable()` behaviour is changed. The new verbs
only modify the `format` component of `xtra_table` objects and do not render,
print, or write output.

## Tests

Focused tests cover composition, recycling, clearing, copy-on-modify behaviour,
input validation, and rejection of malformed objects. The complete established
script-style suite and strict no-vignettes check remain required.
