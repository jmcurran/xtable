# Stage 17.13: advanced structures, output workflow and parallel gallery

## Boundary

Stage 17.13 completes the planned seven-stage gallery-parity sequence. It adds
whole-table LaTeX structures and explicit output side effects without changing
the established `xtable()` or `print.xtable()` code paths.

## Public API

- `set_latex_tabular_environment()` selects `tabular`, `longtable`, `tabularx`,
  or another deliberate tabular environment.
- `set_latex_width()` supplies the width argument used by environments such as
  `tabularx`.
- `set_latex_scalebox()` wraps the tabular output in `\\scalebox`.
- `set_latex_longtable_continuation()` emits structured continuation markers.
- `render_table()`, `print_xtra_table()` and `write_xtra_table()` separate pure
  rendering from console and file side effects.
- `as_latex()` returns rendered output with the compatibility `Latex` class.
- `xtra_table()` now accepts `ftable` sources and deliberate compact-layout
  choices.

## Gallery integration

`vignettes/xtraTableGallery.Rnw` is the parallel gallery. It follows the
original gallery's capability order and demonstrates source adapters,
formatting, sanitisation, rules, headings, longtable, sideways tables, scaling,
`tabularx`, suppressed printing, file output and `Latex` objects through the
parallel API.

The original gallery remains unchanged and continues to be the behavioural
reference.

## Preservation

Advanced settings live only under `x$renderers$latex`. HTML output is unchanged.
Output side effects are opt-in and remain outside `render_latex()` and
`render_html()`.
