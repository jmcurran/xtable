# Stage 18.10: explanatory parity restoration

## Problem

The parallel gallery had reached broad example coverage, but several adapted
sections no longer explained the relationship between the historical raw
mechanisms and the structured `xtra_table` API. This made genuine API
differences easy to mistake for omissions and left a few historical concepts
under-demonstrated.

## Change boundary

This stage changes explanatory and generated vignette material only. It:

- restores both uncentred and centred floating-table outputs;
- identifies scalar, per-column vector, and per-cell matrix digit
  specifications explicitly;
- explains that digit specifications cover data columns rather than a
  historical row-name pseudo-column;
- distinguishes semantic alignment from raw LaTeX alignment;
- explains structured longtable continuation without claiming unrestricted
  raw-command parity;
- presents structured heading rows as the replacement for the grouped-heading
  use of `add.to.row`; and
- records why a position-zero rule is suppressed when there is no heading
  region.

No production code, public API, renderer behaviour, package metadata, or
historical vignette is changed.

## Focused coverage

`tests/test.xtra_table.gallery-explanations.R` and
`tools/check-stage18-10-explanatory-parity.R` check for the required concepts,
examples, and package-requirement boundary. They deliberately avoid complete
paragraph matching so that later editorial improvements do not require brittle
fixture updates.

## Stage 18.10 validation repairs

The implementation was validated through a sequence of focused substages:

- Stage 18.10.1 installed the current source package before vignette
  regeneration so that the gallery used the current structured API.
- Stage 18.10.2 replaced a line-wrap-sensitive prose expectation with a stable
  concept fragment.
- Stage 18.10.3 corrected the `glue` package-requirement assertion.
- Stage 18.10.4 renamed the explanatory test according to its behaviour and
  removed the obsolete stage-numbered test file.
- Stage 18.10.5 excluded the parameterised Stage 15 source-equivalence utility
  from zero-argument structural checks.
- Stage 18.10.6 removes historical stage-construction checks from the runner.
  Those checks verified earlier transitional source forms and are not permanent
  invariants of the evolved API.

The final validation boundary is the complete script-style test suite, the
focused explanatory-parity checker, and the strict no-vignettes package check.
