# Stage 18.7.5: UTF-8 gallery LaTeX repair

## Problem

The parallel gallery rendered the output of `set_latex_math_style_exponents("UTF-8")` directly inside a pdfLaTeX table. Superscript Unicode characters such as U+207B are not supported by the gallery's pdfLaTeX toolchain, so vignette compilation stopped before producing the PDF.

## Repair

The UTF-8 formatter and renderer-independent table object are unchanged. The gallery now captures the generated UTF-8 table source and displays it as ASCII-safe `\\uXXXX` escapes inside a verbatim block. Explanatory text makes clear that the formatter itself returns the corresponding Unicode characters for Unicode-capable output formats.

## Focused coverage

`tests/test.xtra_table.gallery-utf8-latex.R` confirms that the UTF-8 formatter remains demonstrated, that non-ASCII code points are escaped for this pdfLaTeX vignette, and that the former direct-rendering chunk is absent.
