# xtable Stage 17.7 implementation context

Stage 17.7 remains on `stage-17-xtra-table-foundation` and starts from the
completed Stage 17.6 HTML-renderer archive.

The stage exposes the existing `includeRowNames` and `includeColumnNames` state
through `include_row_names(x, include = TRUE)` and
`include_column_names(x, include = TRUE)`. Readable `omit_*()` wrappers call the
corresponding include function with `FALSE`. `include_col_names` and
`omit_col_names` are exported short aliases for the column-name forms.

Every public entry point is documented with roxygen2-compatible source
comments, checked-in Rd documentation and deliberate NAMESPACE exports.
Focused tests cover stored state and exact LaTeX and HTML output for all four
name-inclusion combinations.

The basic row-name, column-name and combined-suppression gallery examples are
in scope. The custom-alignment variant remains assigned to Stage 17.10 and the
custom-horizontal-rule variant remains assigned to Stage 17.12.

The stage runner must run the complete script-style suite, the Stage 17.7
structural check and the strict no-vignettes check; require zero errors,
warnings and notes; create the numbered completed archive; commit only the
Stage 17.7 files; and never push automatically.
