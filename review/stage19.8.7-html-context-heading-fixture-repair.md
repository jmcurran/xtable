# Stage 19.8.7: HTML context heading fixture repair

## Purpose

Repair the remaining HTML context characterisation expectation affected by the
Stage 19.8 explicit column-heading alignment behaviour.

## Change

The escaped ordinary column heading now expects right alignment, matching the
resolved numeric-column alignment emitted by the renderer.

## Scope

This repair changes test expectations only. Production renderer behaviour and
public interfaces are unchanged.
