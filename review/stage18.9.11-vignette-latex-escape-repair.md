# Stage 18.9.11: vignette LaTeX escape repair

## Diagnosis

All script-style tests and focused Stage 18 gallery checks pass. The parallel
gallery build fails when LaTeX processes the new automatic-formatting prose
because the underscore in `\code{xtra_table}` is not escaped in the `.Rnw`
source.

## Repair

Change the prose to use `\code{xtra\_table}`, matching the established form
already used elsewhere in the same vignette.

## Preservation

This repair changes vignette source prose only. It does not change production R
code, the public API, renderer behaviour, examples, or test expectations.
