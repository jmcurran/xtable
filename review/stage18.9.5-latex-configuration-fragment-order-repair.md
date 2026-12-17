# Stage 18.9.5: LaTeX configuration fragment-order repair

## Problem

The Stage 18.9.4 test still assumed that the required floating-table markers
would each occupy an exact standalone line. The current renderer may include
spacing or other content on those lines, so `match()` returned missing
positions even though the required LaTeX structure was present.

## Repair

The test now searches the complete rendered LaTeX string for each required
fragment using fixed-string matching, then verifies that every fragment exists
and that their character positions are increasing.

## Preservation

This repair changes only the characterisation test. It does not alter package
code, renderer behaviour, vignette content, or expected public output.
