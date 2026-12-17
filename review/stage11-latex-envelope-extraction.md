# Stage 11: LaTeX envelope extraction

## Goal

Conservatively extract LaTeX table-envelope preparation from
`print.xtable()` into the internal helper `.xtablePrepareLatexEnvelope()`.

## Changes

The new helper prepares the fragments used for:

* floating table environments and placement;
* nested `latex.environments`;
* tabular environment opening and closing;
* supported and unsupported width handling;
* top-positioned `longtable` captions;
* `scalebox` wrapping;
* size-group wrapping;
* caption and short-caption construction;
* caption-width wrapping; and
* labels.

The helper also retains the existing `longtable` floating adjustment through
`.xtableAdjustLongtableFloating()`.

`print.xtable()` continues to own renderer-specific row and cell delimiters,
table-body assembly, final caption and label placement, output sanitisation,
and printing.

## Behaviour preserved

This stage intentionally preserves:

* the public `print.xtable()` signature;
* exact LaTeX and HTML output;
* warning text and warning order;
* defaults and argument handling;
* specialised print behaviour;
* S3 dispatch;
* documentation generation;
* `NAMESPACE`; and
* existing `.Rd` files.

## Tests

The existing Stage 10 LaTeX envelope tests continue to protect non-floating
output, `longtable` captions, short captions, labels, width-aware environments,
unsupported-width warnings, scaling, and nested environments.

Focused exact-output cases were added for:

* the LaTeX size-group wrapper; and
* `caption.width` parbox wrapping.

The Stage 11 runner also checks that `.xtablePrepareLatexEnvelope()` exists and
that the extracted LaTeX envelope construction is no longer present directly
inside `print.xtable()`.
