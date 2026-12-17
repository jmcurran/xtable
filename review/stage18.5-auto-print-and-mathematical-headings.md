# Stage 18.5 auto-print and mathematical headings

## Audit result

The Stage 18.4 implementation already separated pure rendering from output emission through classed `xtra_table_latex` and `xtra_table_html` values. The smallest user-facing change is therefore an S3 `print.xtra_table()` facade that selects a renderer, calls `render_table()`, and delegates emission to the rendered-result print method.

The statistical source adapters preserve semantic headings such as `Pr(>F)`, `Pr(>|t|)`, and `Pr(>|z|)`. Stage 18.5 marks only those adapter-provided probability columns as mathematical. The LaTeX renderer converts the marked semantic headings to inline mathematics at rendering time. Ordinary user-supplied headings continue through safe sanitisation and are not treated as raw LaTeX.

## Completion criteria

- `print.xtra_table()` uses `getOption("xtra_table.output", "latex")` when no explicit format is supplied.
- `format = "latex"` and `format = "html"` provide explicit print-time overrides.
- Printing delegates to `render_table()` and the classed rendered-result print methods.
- The original `xtra_table` object is returned invisibly.
- Direct renderers remain side-effect free.
- Statistical probability headings render as selective LaTeX mathematics.
- Ordinary headings retain safe default sanitisation.
- Ordinary gallery examples rely on Knitr/S3 auto-printing rather than explicit `render_latex()` calls.
