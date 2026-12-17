# Stage 18.7.4 automatic-formatting vector-code repair

## Diagnosis

The parallel gallery's explicit historical-inference example passes the vectors returned by `xalign(..., pad = FALSE)` and `xdisplay(..., pad = FALSE)` to the new formatting verbs. The compact parser accepted scalar codes, concatenated compact strings, and repetition forms, but rejected character vectors containing one compact code per data column.

## Repair

`set_alignment()` and `set_display()` now expand vectors of compact codes as well as scalar, concatenated, and repetition specifications. This preserves the renderer-independent full-name representation stored in `xtra_table` objects.

## Focused coverage

The repair test checks the explicit historical-inference pipeline against the no-argument automatic pipeline and directly checks mixed vectors of alignment and display codes.
