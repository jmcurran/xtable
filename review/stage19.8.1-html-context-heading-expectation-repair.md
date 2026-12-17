# Stage 19.8.1: HTML context heading expectation repair

## Problem

Stage 19.8 intentionally made ordinary HTML column headings use the same resolved alignment as their body columns. The broad HTML context characterisation test still expected the pre-Stage 19.8 heading markup without `text-align` styles.

## Repair

Update the existing characterisation expectations for:

- escaped column headings;
- empty corner headings;
- zero-row character and numeric headings;
- zero-column corner headings; and
- rotated numeric column headings.

The revised fixtures match the intended Stage 19.8 output: row-name and character headings are left aligned, while numeric and logical headings are right aligned. Explicit alignment remains covered by the focused HTML renderer tests.

## Boundary

This repair changes test expectations only. It does not change production code, public APIs, or rendered behaviour.
