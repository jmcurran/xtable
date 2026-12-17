# Stage 22.1.3 constructor metadata expectation repair

## Failure

The complete test suite stopped in `tests/test.xtra_table.constructor.R` because
its exact constructor-state fixture still described the Stage 21 table metadata
list.

## Diagnosis

Stage 22.1 deliberately adds renderer-independent column display-label state as
`table$columnLabels`, initialised to `NULL`. The constructor test continued to
expect the old list ending at `notes = list()`.

This is an obsolete exact structural expectation, not a production-code defect.
A search of the complete script-style test suite found no other exact
`table$table` list fixture requiring the same update.

## Repair

The constructor fixture now includes:

```r
columnLabels = NULL
```

The complete Stage 22.1 test file also retains the two earlier corrected
expectations for LaTeX ampersand escaping and the established HTML grouped
heading attributes.

No production code or public behaviour changes in this repair.
