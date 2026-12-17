# Stage 18.9.4: LaTeX configuration order expectation repair

## Failure

The Stage 18.9.2 repair still assumed that the rendered floating table began on the first line and ended on the final two lines. The current renderer includes additional surrounding material, so those absolute-position assertions failed even though the required LaTeX structure remained present.

## Repair

The focused LaTeX configuration test now matches the exact structural lines for:

- the table float opening;
- centring;
- the `small` environment opening;
- caption and label;
- the `small` environment closing; and
- the table float closing.

It verifies that every marker is present and that their positions are strictly ordered. It no longer assumes that the first marker is the first rendered line or that the closing markers are the final rendered lines.

## Preservation

This is a test-expectation repair only. No production code, public API, vignette source, or rendered output is changed.
