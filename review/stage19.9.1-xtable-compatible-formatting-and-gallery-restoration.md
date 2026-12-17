# Stage 19.9.1: xtable-compatible formatting and gallery restoration

This repair aligns explicit `xtra_table` formatting specifications with the historical `xtable` convention without removing the data-column-only forms already supported. When row names are displayed, alignment, display, and digit vectors may include one leading row-name-column entry. The row-name alignment is applied by both renderers; the display and digit entries act as the conventional placeholders because row names are text.

The HTML gallery now uses the full displayed-column notation, documents the compact `rlcr` and `ssfs` forms, retains the centred `Model summary` spanning heading, and restores the principal aov, lm, glm, prcomp, analysis-of-variance, and time-series examples from the original gallery.

Focused tests cover full and legacy specifications, row-name alignment, centred spanning headings, and the restored gallery source.
