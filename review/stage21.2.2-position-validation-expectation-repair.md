# Stage 21.2.2: position validation expectation repair

## Problem

The Stage 21.2 focused table-note test assumed that the error emitted by
`match.arg()` for `position = NA_character_` would contain the phrase
`"must be"`. That wording is not part of the public `add_table_note()`
contract and varies across R versions.

## Repair

The test continues to verify the specific stable diagnostics for invalid
values, empty values, and vectors of length greater than one. For the
`NA_character_` case it now verifies only that an error is produced with a
non-empty message.

## Scope

This repair changes test expectations only. Production code and rendering
behaviour are unchanged.
