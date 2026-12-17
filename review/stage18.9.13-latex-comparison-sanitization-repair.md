# Stage 18.9.13: LaTeX comparison-character sanitization repair

## Problem

The parallel gallery showed raw `>` and `<` values as inverted punctuation under pdfLaTeX's OT1 font encoding. The `xtra_table` LaTeX sanitizer escaped the other LaTeX-sensitive characters but left these two comparison characters unchanged.

## Repair

The internal `.xtraEscapeLatex()` helper now reproduces the established `xtable` sanitizer behaviour for comparison characters:

- `>` becomes `$>$`;
- `<` becomes `$<$`.

This is a production sanitization correction rather than a vignette-only workaround.

## Tests

The focused sanitization test now verifies the safe forms in:

- column names;
- row names; and
- ordinary character cells.

Existing sanitization and renderer behaviour remains unchanged for all other characters.
