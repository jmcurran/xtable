# Stage 19.9.3 row-name-inclusive formatting characterisation repair

## Diagnosis

Stage 19.9.1 deliberately added xtable-compatible explicit formatting specifications with one leading entry for the displayed row-name column. The older Stage 18.7.1 repair test still characterised every three-entry specification for a two-column table as invalid, so it contradicted the new agreed behaviour.

## Repair

The formatting-repair test now verifies that:

- a three-entry alignment vector stores the first entry as row-name alignment and the remaining two as data-column alignment;
- a three-entry display vector treats the first entry as the row-name placeholder and stores the remaining two data-column formats;
- compact `"rrr"` has the same row-name-inclusive interpretation; and
- malformed `"r{2}"` syntax remains rejected.

The scalar-recycling production repair from Stage 19.9.2 is retained unchanged. No renderer behaviour is altered.
