# Stage 9: internal helper naming

## Purpose

Stage 9 normalises the names of the internal helpers extracted during Stages
4-8. The former dot-separated names resembled S3 method names even though the
helpers are ordinary internal functions. Leading-dot camel-case names now make
the distinction clearer and follow the existing internal naming precedent set
by `.alignStringToVector()`.

## Changes

The following internal helpers were renamed without changing their parameters,
return values, control flow, warnings, errors, or output construction:

```text
.xtable.adjust.longtable.floating -> .xtableAdjustLongtableFloating
.xtable.caption                   -> .xtableCaption
.xtable.prepare.row.commands      -> .xtablePrepareRowCommands
.xtable.validate.add.to.row       -> .xtableValidateAddToRow
.xtable.validate.print.arguments  -> .xtableValidatePrintArguments
.xtable.format.table.cells        -> .xtableFormatTableCells
.xtable.assemble.table.rows       -> .xtableAssembleTableRows
.xtable.assemble.column.heading   -> .xtableAssembleColumnHeading
```

All calls in `R/print.xtable.R` were updated. No compatibility aliases were
added because inspection confirmed that the helpers are not exported through
`NAMESPACE` and are not referenced by the package test scripts.

Historical review notes retain the helper names that were correct when those
stages were completed.

## Validation

The Stage 9 runner:

- runs every script-style test in `tests/`;
- fails if an obsolete helper name remains in active `R/` or `tests/` code;
- removes generated top-level `xtable.html` and `xtable.tex` files;
- runs the no-vignettes development check; and
- accepts completion only with exactly `0 errors | 0 warnings | 0 notes`.

The existing core characterisation tests continue to protect exact
representative LaTeX and HTML output. No new test file was needed for this
naming-only refactor.
