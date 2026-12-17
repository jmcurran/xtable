# Stage 19.8.4: name-inclusion fixture installation repair

## Diagnosis

The Stage 19.8.3 change-set accidentally contained the unmodified pre-19.8 exact-output fixture. Consequently, the runner installed the same stale expectations and the test continued to fail.

## Repair

Update the HTML expectations in `tests/test.xtra_table.name-inclusion.R` so ordinary column headings use the resolved column alignment introduced in Stage 19.8:

- the row-name corner heading is left aligned;
- the character heading `term` is left aligned;
- the numeric heading `estimate` is right aligned;
- cases without column headings are unchanged.

Production code and rendered behaviour are unchanged.
