# Stage 17.2: base `xtra_table` constructor

## Goal

Add the first production component of the parallel API: a deliberately limited
constructor that creates a valid, inspectable `xtra_table` object from a data
frame.

## Changes

This step adds:

* `R/xtra-table.R`, containing the documented `xtra_table()` constructor;
* `man/xtra_table.Rd`, the equivalent hand-maintained documentation;
* `tests/test.xtra_table.constructor.R`, focused constructor tests;
* `tools/check-xtra-table-constructor.R`, a structural and documentation check;
* this step-specific review record; and
* the `xtra_table` export in `NAMESPACE`.

The authoritative Stage 17 design specification is also updated to record the
resolved initial object structure.

## Constructor boundary

The constructor accepts data frames only. It deliberately does not accept
matrices, tables, model objects, or existing `xtable` objects. Those source
classes should not be added until the base object and verb design have been
exercised.

The source data frame is stored without coercion. Its values, column classes,
dimensions, column names, and row names are therefore retained.

## Initial object structure

An `xtra_table` object has four top-level components:

```r
list(
  data = x,
  table = list(
    caption = NULL,
    label = NULL,
    includeRowNames = TRUE,
    includeColumnNames = TRUE
  ),
  format = list(
    alignment = NULL,
    digits = NULL,
    display = NULL,
    missingValue = ""
  ),
  renderers = list(
    latex = list(),
    html = list()
  )
)
```

The object has the S3 class `xtra_table`.

The `NULL` formatting values mean that no explicit formatting instruction has
yet been applied. They are not renderer defaults. Formatting defaults and
verbs remain the responsibility of later steps.

## Documentation

`xtra_table()` has complete roxygen2-compatible source documentation and an
equivalent `man/xtra_table.Rd` file. The package documentation system is not
regenerated in this step.

## Tests and checks

The focused constructor test checks:

* the class and top-level component names;
* the complete default object state;
* source-data values, dimensions, column names, and row names;
* copy-on-modify behaviour after the source object is changed;
* zero-row and zero-column data frames; and
* exact validation messages for unsupported source types.

The structural check verifies the production file, export, source
 documentation, `.Rd` documentation, tests, review file, and authoritative
 design update.

The runner also executes the complete existing script-style suite and strict
no-vignettes development check.

## Behaviour deliberately unchanged

This step does not change:

* the existing `xtable` class or constructor;
* any existing print method;
* LaTeX or HTML rendering;
* package options;
* specialised table methods; or
* existing documentation.

It adds no verbs, renderer, writer, or `print.xtra_table()` method.

## Unresolved questions

Stage 17.3 must determine the exact first logical-table verbs and whether they
should be ordinary functions or S3 generics. The likely initial set remains
caption, label, and row- and column-name inclusion.

## Commit message

Add the base xtra_table constructor
