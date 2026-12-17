# Stage 17.1: `xtra_table` design specification

## Goal

Establish the complete design specification and development rules for the
parallel `xtra_table` API before adding production functions.

## Changes

This step adds:

* `review/stage17-xtra-table-design.md`, the authoritative Stage 17 design
  specification;
* this step-specific review record; and
* `tools/check-xtra-table-design.R`, a structural check for the required design
  artefacts and major design decisions.

The design specification records:

* the separation of construction, configuration, rendering, and output;
* the `xtra_table()` constructor and `xtra_table` S3 class names;
* the proposed object categories and invariants;
* rules for composable renderer-independent and renderer-specific verbs;
* side-effect-free rendering and separate file output;
* the complete source-roxygen plus hand-maintained `.Rd` documentation policy;
* testing and compatibility boundaries; and
* the proposed sequence for subsequent 17.x commits.

## Boundary

This is a documentation-only design step. It does not add the constructor,
verbs, renderers, exports, methods, tests of production behaviour, or `.Rd`
files. Those artefacts begin in Stage 17.2.

## Behaviour preserved

No package code, public API, documentation file under `man/`, package metadata,
or existing test is changed. Existing `xtable` construction and printing
behaviour remains untouched.

## Validation

`tools/check-xtra-table-design.R` checks that both Markdown files exist and that
the authoritative specification records the agreed class name, pipeline,
documentation policy, compatibility boundary, and 17.x implementation
sequence.

The Stage 17.1 runner also executes the complete script-style test suite and
the strict no-vignettes development check.

## Unresolved questions

The following decisions are intentionally deferred:

* the exact internal list structure of the first object;
* whether each public verb should be an S3 generic;
* the final names of the first configuration verbs;
* the meaning of `print.xtra_table()`;
* how much existing output the first renderer should reproduce; and
* whether renderer configuration belongs primarily in verbs or render calls.

These questions should be resolved through small implementation steps rather
than by expanding this documentation-only commit.

## Commit message

Document the xtra_table API design
