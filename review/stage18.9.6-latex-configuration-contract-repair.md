# Stage 18.9.6: LaTeX configuration contract repair

## Diagnosis

The Stage 18.9.5 test still attempted to reconstruct exact renderer fragments. The current renderer did not contain every guessed fragment verbatim, so the characterisation test failed before the Stage 18.9 gallery validation could complete.

## Repair

The test now verifies the public configuration contract directly on the `xtra_table` object: caption, label, floating environment, placement, nested environments, and caption position. It then checks only stable rendered-output evidence that those settings are represented.

## Preservation

No production code, renderer behaviour, public API, or vignette content is changed.
