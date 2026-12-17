# Stage 19.8.6: rectangular-source HTML fixture repair

## Diagnosis

Stage 19.8 now emits explicit alignment styles on ordinary HTML column headings. The rectangular-source characterisation tests still expected the pre-19.8 heading markup.

## Change

Updated both exact-output HTML fixtures in `tests/test.xtra_table.rectangular-sources.R`:

- the blank row-name heading is explicitly left-aligned;
- numeric data-column headings are explicitly right-aligned.

## Scope

This repair changes test expectations only. Production renderer code and behaviour are unchanged.
