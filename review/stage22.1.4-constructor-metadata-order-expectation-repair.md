# Stage 22.1.4 constructor metadata order expectation repair

## Failure

The Stage 22.1.3 constructor fixture included the new `columnLabels` field but
placed it at the end of the expected metadata list. The constructor stores the
field immediately after `includeColumnNames`.

Because the test uses `identical()`, list element order is part of the exact
structural expectation.

## Repair

Move `columnLabels = NULL` to its actual constructor position, immediately
after `includeColumnNames`.

## Behaviour

This repair changes only the constructor test expectation and repair workflow.
Production code and renderer behaviour are unchanged.
