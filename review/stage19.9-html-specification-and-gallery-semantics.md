# Stage 19.9: HTML specification and gallery semantics

## Goal

Make the portable HTML column specification follow the displayed-table model used by `xtable`, document compact formatting specifications, and make structured spanning-heading alignment explicit.

## Changes

- HTML column specifications now require one alignment code per displayed column. When row names are included, the first code configures the row-name column.
- Vertical-rule classes and alignment from the specification are applied to row-name headings as well as data columns.
- Structured `colgroup` headings explicitly emit centred alignment.
- The HTML gallery documents `set_alignment("lcr")` and `set_display("sfs")`, and its vertical-rule example includes the row-name column.
- Focused tests cover row-name column specifications, validation text, centred spanning headings, and gallery source content.

## Preservation boundary

Historical `print.xtable()` output, LaTeX rendering, public function names, and renderer-independent formatting behaviour remain unchanged.
