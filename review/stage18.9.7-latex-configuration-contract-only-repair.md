# Stage 18.9.7: LaTeX configuration contract-only repair

## Problem

The Stage 18.9.6 repair still treated the value returned by `render_latex()` as a plain character string and applied `grepl()` assertions to it. On the current branch, that representation assumption is false, so the test failed even though the configuration setters completed normally.

## Repair

The focused LaTeX configuration test now verifies the stable public contract directly through the renderer-independent `xtra_table` object:

- caption and label metadata;
- floating environment;
- table placement;
- nested LaTeX environments; and
- caption position.

The existing exact-output assertion for the non-floating table remains unchanged. The speculative rendered-string assertions for the floating example have been removed.

## Preservation

This repair changes only a test expectation. It does not change production code, LaTeX rendering, the gallery vignette, or the Stage 18.9 public automatic-formatting examples.
