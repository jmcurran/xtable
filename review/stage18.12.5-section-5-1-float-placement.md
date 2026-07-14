# Stage 18.12.5: Section 5.1 float placement

## Purpose

Stage 18.12.5 makes the final local layout adjustment identified during visual
review of the parallel gallery. It changes vignette sources, installed vignette
artefacts, and focused source checks only. No production code or public API is
changed.

## Section 5.1 placement repair

The two Section 5.1 examples previously shared one Sweave chunk and were
followed by a single `\FloatBarrier`. Their order was technically correct, but
LaTeX could move both tables to a separate float page after both code examples.
This visually detached each table from the code that created it.

The examples are now separate chunks. A local `\FloatBarrier` follows the first
example before the second chunk begins, and the existing barrier remains after
the second example. This retains ordinary LaTeX floating behaviour while
requiring the first table to be placed before the second example is introduced.
It avoids the stronger `[H]` placement specifier and therefore preserves the
floating-table character of the demonstration.

## Focused validation

`tests/test.xtra_table.gallery-layout.R` and
`tools/check-stage18-12-5-gallery-layout.R` require the two distinct example
chunks and the barrier between them, retain the barrier after the second
example, and continue to protect the earlier Stage 18.12 layout repairs. The
source and installed vignette are required to remain identical.
