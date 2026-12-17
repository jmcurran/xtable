# Stage 22.1.1 - LaTeX label test expectation repair

## Diagnosis

The Stage 22.1 focused column-label test expected two literal backslashes before an ampersand in a sanitised LaTeX heading.

The existing LaTeX sanitiser correctly renders an ampersand as `\&`, containing one literal LaTeX escape character. The production renderer therefore behaved correctly; only the new test fixture was wrong.

## Repair boundary

This repair:

- changes the focused assertion to expect the established `\&` output;
- leaves all production code unchanged;
- leaves the Stage 22.1 public interface and feature boundary unchanged; and
- adds this repair record.

## Validation requirement

The repaired runner must rerun the complete script-style test suite and the no-vignettes package check, requiring:

```text
0 errors | 0 warnings | 0 notes
```
