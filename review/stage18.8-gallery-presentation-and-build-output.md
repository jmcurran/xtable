# Stage 18.8: gallery presentation and build output

## Problem

The Stage 18.7.5 PDF exposed three related gallery problems:

- the UTF-8 exponent demonstration interleaved highlighted knitr source with a manually opened verbatim environment, producing malformed output on page 11;
- sections 3.1 and 3.2 described implementation mechanics rather than following the explanatory progression of the original gallery; and
- `tools::buildVignette()` was run in the package root, leaving the PDF and LaTeX intermediates there rather than placing the vignette products under `inst/doc/`.

## Change boundary

This stage changes the parallel gallery and its build workflow only.

- The automatic-formatting narrative now explains why the default table is less suitable, what the historical inference helpers improve, and how the no-argument verbs provide the concise equivalent.
- The UTF-8 example is split into an unevaluated visible code chunk and an `echo = FALSE`, `results = 'asis'` output chunk. The escaped source is therefore contained in one clean verbatim block.
- The runner builds the vignette in a temporary directory, copies the `.R`, `.Rnw`, and `.pdf` products to `inst/doc/`, removes root-level `xtraTableGallery` build debris, and verifies both placement and cleanup.

No renderer, formatting verb, sanitization behaviour, or released `xtable` output changes in Stage 18.8.

## Focused coverage

`tests/test.xtra_table.gallery-presentation.R` checks the revised explanatory progression and the split UTF-8 chunks. The runner additionally builds the PDF and verifies the three installed vignette products and the absence of root-level build artifacts.
