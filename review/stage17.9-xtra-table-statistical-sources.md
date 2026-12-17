# Stage 17.9: xtra table statistical-source adapters

## Maintenance problem

The gallery's class-based examples could not be expressed from their original
statistical source objects through `xtra_table()`. Requiring vignette-local
coercion would hide established class-specific table semantics and would not
provide a reusable API.

## Change boundary

Stage 17.9 adds deliberate adapters for:

- `anova`, `aov`, and `summary.aov`;
- `aovlist` and `summary.aovlist`;
- `lm` and `summary.lm`;
- `glm` and `summary.glm`; and
- `prcomp` and `summary.prcomp`.

Each adapter creates an explicit canonical data frame and renderer-independent
alignment, digit, and display defaults. The implementation does not call
`xtable()` and does not inspect rendered output.

## Compatibility

The established `xtable()` and `print.xtable()` APIs are unchanged. Existing
rectangular-source construction remains unchanged. Statistical classes are
checked before the data-frame fallback because several established result
classes also inherit from `data.frame`.

## Gallery parity

The original aov, lm, one- and two-model ANOVA, aovlist, glm, analysis-of-
deviance, prcomp, and summary-prcomp sources can now be supplied directly to
`xtra_table()` with their established table data and numeric defaults.

Exact final output for coefficient and ANOVA headings remains blocked by the
sanitisation/raw-markup work in Stage 17.11. Exact row-name alignment and other
LaTeX presentation details remain part of Stage 17.10. Flat-table heading
structures remain reserved for Stage 17.12.

## Tests

Focused tests cover source conversion, class-pair equivalence, column names,
format defaults, aov-list construction, and representative LaTeX and HTML
rendering.

## Roadmap assessment

No roadmap change is required. The next boundary remains Stage 17.10,
renderer-specific LaTeX configuration.

## Validation target

The complete script-style suite, Stage 17.9 structural check, and strict
no-vignettes check must report `0 errors | 0 warnings | 0 notes`.
