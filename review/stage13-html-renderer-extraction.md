# Stage 13: HTML renderer extraction

## Goal

Conservatively extract HTML renderer preparation from `print.xtable()` into the
internal helper `.xtablePrepareHtmlRenderer()`.

## Changes

The new helper prepares the HTML-specific:

* comment delimiters;
* opening and closing table fragments;
* caption and label fragments;
* row, heading, and cell delimiters; and
* cell-alignment matrix.

The alignment preparation retains the historical conversion of xtable
alignments to HTML values, including paragraph columns as left aligned. It also
retains the row-name alignment offset and the zero-row matrix special case.

The helper accepts only:

```r
x
html.table.attributes
caption.placement
include.rownames
```

The row-name offset is derived inside the helper because it is part of the HTML
alignment preparation and does not need to be exposed as a separate input.

`print.xtable()` now calls the helper in its HTML branch and assigns the
returned fragments before continuing through the unchanged heading, cell
formatting, row assembly, caption, label, and output logic.

## Behaviour preserved

This stage intentionally preserves:

* the public `print.xtable()` signature;
* exact HTML and LaTeX output;
* custom HTML table attributes;
* caption and label placement;
* left, centre, right, and paragraph-column alignment behaviour;
* included and omitted row names;
* zero-row and `only.contents` output;
* defaults, warnings, errors, and argument handling;
* specialised print behaviour and S3 dispatch;
* `NAMESPACE`; and
* existing `.Rd` files.

## Tests and validation

No tests are changed. The Stage 12 exact-output tests already protect the
extracted behaviour, while the earlier script-style suite protects broader HTML
and LaTeX output.

The Stage 13 runner:

* confirms that the completed Stage 12 branch tip is present on `origin` and is
  an ancestor of the Stage 13 branch;
* runs the complete script-style test suite, including the Stage 12 HTML
  renderer tests;
* checks that `.xtablePrepareHtmlRenderer()` exists and is called from
  `print.xtable()`;
* checks that the extracted HTML preparation is not duplicated inside
  `print.xtable()`; and
* runs the strict no-vignettes development check, requiring exactly zero
  errors, warnings, and notes.
