# Stage 20.3.1: internal helper documentation repair

## Diagnosis

Stage 20.3 successfully consolidated renderer-independent cell formatting, but
`R CMD check` reported a documentation mismatch because
`man/xtra-table-internal.Rd` still listed the removed internal helpers:

```r
.xtraFormatLatexValue()
.xtraFormatHtmlValue()
```

The production implementation and focused tests were not implicated.

## Repair

The internal manual page now:

- removes the obsolete aliases and usage entries;
- documents `.xtraFormatCells()`; and
- documents `.xtraFormatValue()`.

No production behaviour, public interface, test expectation, renderer output,
or package namespace is changed.
