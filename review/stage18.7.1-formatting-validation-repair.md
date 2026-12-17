# Stage 18.7.1 formatting validation repair

## Problem

Stage 18.7 introduced compact alignment and display specifications. Its shared
expansion helper changed the exact error emitted for an invalid vector of full
format names. This broke the existing formatting characterisation test.

## Repair

`set_alignment()` and `set_display()` now distinguish established full-name
vectors from the new compact syntax before expansion. Invalid full-name vector
lengths retain the pre-Stage 18.7 error messages. Compact strings and repetition
forms continue to use the focused compact-specification diagnostics introduced
in Stage 18.7.

## Preservation

The repair does not alter valid automatic inference, scalar recycling, compact
specification expansion, renderer state, or rendered output.

## Tests

The focused repair test checks the historical full-name validation messages and
confirms that invalid compact specifications retain their new diagnostics.
