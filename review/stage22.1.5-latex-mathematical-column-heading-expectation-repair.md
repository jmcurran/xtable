# Stage 22.1.5: LaTeX mathematical column-heading expectation repair

## Failure

The complete script-style test suite failed in
`tests/test.xtra_table.sanitization.R` because the historical fixture expected
the source column name `$R^2$` to be passed through ordinary LaTeX text
sanitisation.

## Diagnosis

Stage 22.1 deliberately preserves a complete `$...$` column heading as LaTeX
mathematics. The renderer therefore emits `$R^2$`, not
`$R\textasciicircum{}2$`.

The existing checks for body-text sanitisation remain unchanged. The separate
custom-sanitiser check already confirms that explicitly supplied column-name
sanitisers can preserve the same mathematical heading.

## Repair

The obsolete default-rendering expectation now checks for `$R^2$`.

No production code changed.
