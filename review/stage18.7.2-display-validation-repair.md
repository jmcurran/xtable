# Stage 18.7.2: display validation repair

## Problem

Stage 18.7 added compact display specifications. An invalid ordinary display name
such as `"currency"` was consequently passed to the compact parser, changing the
released `set_display()` validation message captured by the existing formatting
tests.

## Repair

`set_display()` now distinguishes compact-looking scalar specifications from
ordinary invalid display names. Invalid names and invalid full-name vectors use
the historical validation error. Compact-looking malformed specifications still
use the focused compact-syntax diagnostics introduced in Stage 18.7.

## Boundary

This repair changes only display validation dispatch. Valid full-name display
vectors, scalar recycling, compact display strings, repetition forms, automatic
inference, stored renderer-independent state, and rendered output are unchanged.

## Focused coverage

`tests/test.xtra_table.display-validation-repair.R` checks the historical error
for an invalid scalar name and an invalid full-name vector, while retaining the
compact-parser diagnostic for a malformed compact form.
