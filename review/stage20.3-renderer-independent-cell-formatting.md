# Stage 20.3: renderer-independent cell formatting

## Maintenance problem

The LaTeX and HTML renderer paths independently implemented the same raw cell
formatting algorithm. `.xtraFormatLatexValue()` and
`.xtraFormatHtmlValue()` were identical, while `.xtraFormatLatexCells()` and
`.xtraFormatHtmlCells()` duplicated display resolution, digits resolution,
missing-value replacement, and matrix assembly.

## Change boundary

Stage 20.3 extracts:

- `.xtraFormatValue()` for formatting one non-missing value; and
- `.xtraFormatCells()` for producing the renderer-independent raw character
  matrix.

The existing renderer-specific cell helpers remain in place, but now apply only
the transformations that genuinely differ:

- `.xtraFormatLatexCells()` applies LaTeX exponent handling and sanitisation;
- `.xtraFormatHtmlCells()` applies HTML exponent handling and escaping.

The duplicated `.xtraFormatLatexValue()` and `.xtraFormatHtmlValue()` helpers
are removed.

## Preserved behaviour

- No public function or signature changes.
- Display selection and automatic defaults remain unchanged.
- Scalar, column-specific, and matrix-valued digits remain unchanged.
- Missing-value replacement remains before renderer-specific transformation.
- Exact LaTeX and HTML rendering remains unchanged.
- LaTeX sanitisation, HTML escaping, and exponent styles remain
  renderer-specific.

## Tests

`tests/test.xtra_table.renderer-independent-cell-formatting.R` characterises:

- the shared raw matrix for string, integer, fixed, exponential, and general
  display modes;
- matrix-valued digits;
- missing-value replacement;
- the shared single-value formatter;
- preserved renderer-specific LaTeX and HTML escaping; and
- equivalent portable UTF-8 exponent output from both renderer paths.

The complete existing script-style suite continues to protect exact rendered
output.
