# Stage 12: HTML renderer tests

## Purpose

Stage 12 adds focused exact-output characterisation tests for the HTML-specific
renderer preparation that remains inside `print.xtable()` after the Stage 11
LaTeX envelope extraction.

This is deliberately a tests-only stage. It records the current HTML behaviour
before any later structural extraction is considered.

## Maintenance problem

The HTML branch in `print.xtable()` prepares several related renderer values:

- the opening and closing table fragments;
- custom `html.table.attributes`;
- caption and label fragments;
- row, heading, and cell delimiters;
- alignment conversion for `l`, `c`, `r`, and paragraph columns;
- alignment indexing when row names are omitted; and
- the special zero-row alignment matrix.

These values form a plausible future extraction boundary, but the previous
characterisation suite contained only a conventional default HTML table. That
coverage was not sufficient to support a conservative structural change.

## Changes

Stage 12 adds:

```text
tests/test.print.xtable.html-renderer.R
```

The new script-style tests protect exact current output for:

- custom HTML table attributes;
- top-positioned captions;
- mixed left, centre, right, and paragraph-style alignments;
- alignment indexing without row names;
- zero-row tables; and
- HTML `only.contents` output.

No production code is changed.

## Behaviour preserved

The tests capture current behaviour exactly, including whitespace, line breaks,
attribute formatting, caption and label placement, heading corner cells, cell
alignment text, zero-row output, and trailing row-command spacing.

If a newly captured expected value disagrees with current package output, the
fixture must be corrected. Production behaviour must not be changed to satisfy
a Stage 12 characterisation test.

## Scope exclusions

Stage 12 does not:

- extract the HTML renderer setup;
- modify `print.xtable()`;
- alter public APIs or S3 dispatch;
- change warnings or errors;
- modify documentation or `NAMESPACE`;
- regenerate `.Rd` files; or
- pre-approve a later HTML extraction stage.

After Stage 12, the remaining HTML branch should be reassessed. A later
extraction is justified only if it remains a coherent maintenance improvement
with a clear review boundary.
