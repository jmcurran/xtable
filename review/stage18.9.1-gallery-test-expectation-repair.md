# Stage 18.9.1: gallery test expectation repair

## Failure

The Stage 18.9 runner stopped in
`tests/test.xtra_table.gallery-presentation.R` because that earlier structural test
still required prose superseded by the Stage 18.9 public-API rewrite. The
vignette itself contained the intended default, no-argument automatic, and
compact explicit progression.

## Repair

The Stage 18.8 gallery test now recognises the Stage 18.9 wording describing the
no-argument formatting verbs and the brief historical-helper explanation. The
Stage 18.9 focused test continues to verify the exact workflow progression and
to reject the former `xalign()`, `xdigits()`, and `xdisplay()` pipeline.

This is a test-expectation repair only. It does not change production code,
renderer behaviour, or vignette output.
