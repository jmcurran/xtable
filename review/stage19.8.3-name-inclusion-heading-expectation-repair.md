# Stage 19.8.3: name-inclusion heading expectation repair

## Diagnosis

Stage 19.8 deliberately made ordinary HTML column headings use the same resolved alignment as their body columns. The exact-output fixtures in `tests/test.xtra_table.name-inclusion.R` still expected the pre-19.8 heading markup without explicit alignment styles.

## Repair

Update the affected HTML fixtures so that:

- the row-name corner heading is left aligned;
- the character `term` heading is left aligned; and
- the numeric `estimate` heading is right aligned.

The fixtures with omitted column names are unchanged.

## Change boundary

This repair changes test expectations only. Production code and rendered behaviour are unchanged.
