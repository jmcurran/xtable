# Stage 21.2.1: longtable above-note expectation repair

## Diagnosis

The Stage 21.2 production implementation correctly rendered both configured above-table notes before the `longtable` environment and preserved their insertion order.

The focused test incorrectly expected the first above note to be immediately adjacent to `\\begin{longtable}`. A second configured above note legitimately occurred between them, so the fixed-string assertion failed.

## Repair

The test now checks the complete ordered sequence:

1. the first above note;
2. the second marked above note; and
3. `\\begin{longtable}`.

Production code, public behaviour, documentation, and renderer output are unchanged.
