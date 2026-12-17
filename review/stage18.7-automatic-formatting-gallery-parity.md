# Stage 18.7: automatic formatting and gallery parity

This stage gives `xtra_table` formatting verbs the automatic inference behaviour of `xalign()`, `xdigits()`, and `xdisplay()` when their formatting argument is omitted.

Explicit alignment and display specifications continue to be stored as renderer-independent full-name vectors. Scalars recycle intentionally; compact code strings and `*{n}{code}` repetition forms expand to the exact data-column count. The invalid `r{6}` shorthand is not accepted.

The unreleased exponent style `"dollar"` is replaced by `"inline"`. Logical `TRUE` selects inline math and `FALSE` selects no conversion. The parallel gallery now shows the default table, explicit historical inference, and the concise no-argument workflow; it also demonstrates all exponent styles. The flat-table source example uses `cat(render_latex(...))` so the generated LaTeX is displayed without passing the table object as an unintended argument.

Focused tests cover automatic inference, compact specifications, repetition syntax, exponent styles and rejection of `"dollar"`.
