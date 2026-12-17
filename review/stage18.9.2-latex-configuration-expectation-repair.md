# Stage 18.9.2: LaTeX configuration expectation repair

## Failure

The complete script-style suite stopped in
`tests/test.xtra_table.latex-configuration.R` because a single
`startsWith()` assertion encoded the opening LaTeX envelope as one contiguous
string.

## Diagnosis

This is a characterisation-test expectation repair. Stage 18.9 did not change
the LaTeX renderer or its configuration API. The focused test should verify
that the configured float, centring directive, environment, caption, and label
are present in the required order, while leaving exact representative renderer
coverage to the existing LaTeX output tests.

## Repair

The assertion now splits the rendered value into lines and verifies:

- the table float with `[ht]` is the first line;
- centring, the `small` environment, caption, and label are all present in the
  intended order; and
- the `small` environment and table float close in the intended order.

No production R code or vignette content is changed.
