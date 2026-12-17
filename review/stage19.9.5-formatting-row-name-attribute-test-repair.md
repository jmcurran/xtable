# Stage 19.9.5 formatting row-name attribute test repair

## Diagnosis

The Stage 19.9.4 test used `unname()` when comparing data-column alignment values. `unname()` retains the custom `rowNameAlignment` attribute, so the value was not identical to a plain character vector even though the stored alignments were correct.

## Repair

The test now uses `as.vector()` to compare the underlying data-column alignment values and checks the `rowNameAlignment` attribute separately.

No production code is changed.
