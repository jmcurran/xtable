# Stage 19.8.8: HTML context runner package-install repair

## Diagnosis

The Stage 19.8.7 change-set contained and installed the corrected HTML heading fixture. However, the runner created an isolated temporary R library without installing the current package into it. Consequently, script-style tests loaded an older installed copy of `xtable`, producing pre-Stage-19.8 HTML.

## Repair

- Retain the corrected right-aligned escaped column-heading expectation.
- Install the current package source into the temporary R library before running script-style tests.
- Preserve production renderer behaviour.

This repair changes test expectations and runner logic only. It does not modify production R code.
