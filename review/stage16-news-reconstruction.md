# Stage 16: NEWS reconstruction

## Goal

Replace the provisional 1.8-9 NEWS entry with an accurate account of the
completed staged maintenance work.

## Changes

The 1.8-9 entry now contains one concise item for each of Stages 1-15. The
items record:

* the baseline development workflow;
* the core and specialised characterisation coverage;
* each internal `print.xtable()` extraction;
* internal helper naming;
* the LaTeX and HTML renderer tests and extractions;
* the print-source file reorganisation; and
* the parsed-expression-equivalent R source readability pass.

A final item records the behaviour-preservation boundary shared by the full
sequence. The DESCRIPTION date is updated to match the reconstructed NEWS
entry date.

## Behaviour preserved

This is a metadata-only stage. It does not change R code, tests, exports,
documentation files, public interfaces, or rendered output.

## Validation

`tools/check-stage16-news-coverage.R` verifies that the 1.8-9 entry contains a
reference to every stage from 1 through 15 and that the DESCRIPTION and NEWS
dates agree.

The runner also executes the complete script-style test suite and the strict
no-vignettes development check.

## Commit message

Reconstruct NEWS for completed modernisation stages
