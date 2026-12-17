# Stage 19.2.2: source-tree validation location repair

## Diagnosis

Stage 19.2 moved two permanent repository assertions into top-level script-style
package tests:

- `tests/test.news-coverage.R`;
- `tests/test.tools-layout.R`.

Those assertions require the source repository root. During `R CMD check`, tests run
from a temporary installed-package test directory where `NEWS` and `tools/` are not
available. The resulting failures therefore reflected the validation location, not a
package defect.

## Repair

Stage 19.2.2 relocates both assertions to `tests/source-tree/` and removes their
former top-level copies. The stage runner now performs validation in this order:

1. install the package into an isolated library;
2. run the ordinary top-level script-style package tests;
3. run the permanent source-tree validation scripts explicitly from the package root;
4. run the strict no-vignettes development check.

The relocated scripts remain descriptively named permanent tests, but `R CMD check`
no longer mistakes them for installed-package tests.

## Change boundary

This repair changes only test organisation and runner logic. It does not alter the
historical HTML renderer, the `xtra_table` HTML renderer, public APIs, formatting,
escaping, or documentation.
