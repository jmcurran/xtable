# Stage 10: LaTeX table-envelope characterisation tests

## Purpose

Stage 10 adds focused script-style characterisation tests for the remaining
LaTeX table-envelope logic in `print.xtable()`.

The envelope logic controls the material surrounding the formatted table body,
including floating and non-floating output, `longtable` captions and labels,
width-aware tabular environments, scaling, and nested LaTeX environments.
These branches were not protected by fixed exact-output assertions before this
stage.

## Changes

Stage 10 adds `tests/test.print.xtable.latex-envelope.R`, covering exact output
for:

- a non-floating ordinary `tabular`;
- a `longtable` with a top caption, short caption, and label;
- a `longtable` with a bottom caption and label;
- a width-bearing `tabularx` environment;
- a non-floating table wrapped in `scalebox`;
- multiple nested `latex.environments`; and
- the existing warning and resulting output when `width` is supplied to the
  unsupported `tabular` environment.

## Behaviour preserved

This is a test-only stage. It does not modify package R code, public APIs,
rendering defaults, warnings, documentation, `NAMESPACE`, or generated `.Rd`
files.

The new tests capture current behaviour so that a later stage can safely
consider extracting or reorganising the remaining LaTeX envelope construction.
