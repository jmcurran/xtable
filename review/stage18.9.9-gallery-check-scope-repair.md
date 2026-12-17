# Stage 18.9.9 gallery check scope repair

The Stage 18.4 rendered-output placement check incorrectly prohibited every
`cat(render_latex(...))` call in the parallel gallery. The gallery intentionally
uses `cat(render_latex(flatCompactSource), sep = "\n")` in example E16 to show
LaTeX source without treating the rendered character value as an additional
knitr argument.

The check is narrowed to the Stage 18.9 automatic-formatting section, bounded by
examples E21 and E25. It continues to prohibit `cat(render_latex(...))` in that
section while explicitly confirming that the intentional E16 source-display
example remains present.

No production R code, renderer behaviour, or vignette content is changed.
