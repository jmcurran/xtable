# Stage 18.9.10: gallery parity check repair

## Problem

The complete isolated script-style test suite passed, but the focused Stage 18.6 gallery parity check still expected the flat compact table example to use:

```r
print(render_latex(flatCompactSource))
```

The vignette intentionally uses:

```r
cat(render_latex(flatCompactSource), sep = "\n")
```

to display the rendered LaTeX source. The focused check was therefore stale.

## Repair

The Stage 18.6 gallery parity check now verifies the current intentional `cat(render_latex(...), sep = "\n")` form.

No production code, renderer behaviour, vignette content, or public API is changed.
