# Stage 18.9: public automatic-formatting gallery workflow

## Problem

The parallel gallery presented the historical `xalign()`, `xdigits()`, and
`xdisplay()` helpers inside the recommended automatic-formatting pipeline. That
made the public `xtra_table` API appear more complicated than intended even
though the no-argument formatting verbs already inspect the table and reproduce
that inference internally.

## Change boundary

Sections 3.1 and 3.2 of `vignettes/xtraTableGallery.Rnw` now progress from:

1. default `xtra_table(dat)` output;
2. automatic formatting through no-argument `set_alignment()`,
   `format_digits()`, and `set_display()`; to
3. a separate compact explicit specification using repetition forms.

The historical helpers are mentioned only to explain the behaviour reproduced
internally. No implementation, renderer, compact-specification, or established
LaTeX or HTML output outside this vignette section changes.

## Focused coverage

`tests/test.xtra_table.gallery-automatic-formatting.R` verifies the default, automatic, and
explicit examples in order; requires the no-argument public workflow; and
rejects the former explicit historical-helper pipeline. The stage runner builds
the parallel gallery into `inst/doc/`, verifies the installed vignette products,
and removes all temporary build directories and root-level gallery artefacts,
including `.build_libs`.
