# Stage 18.8.2: vignette-free test-path repair

## Failure

The strict no-vignettes check failed because two source-structure tests attempted to read
`vignettes/xtraTableGallery.Rnw`. The check deliberately runs against a temporary package
copy from which the `vignettes/` directory has been removed.

## Repair

The two gallery source tests now locate the vignette from the package root when it is
available. When run in the temporary vignette-free package copy, they emit a concise skip
message and complete successfully.

The runner retains its separate source-level gallery checks before the strict check. Those
checks continue to require the revised automatic-formatting prose and the corrected UTF-8
chunk structure, so the skip does not weaken Stage 18.8 validation.

## Change boundary

This repair changes test path handling only. It does not change package code, gallery
content, rendering, or released `xtable` behaviour.
