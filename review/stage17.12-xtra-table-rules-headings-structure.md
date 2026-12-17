# Stage 17.12: xtra table rules, headings and structure

## Audit conclusion

The gallery examples divide cleanly between logical table structure and
whole-table LaTeX environments. Stage 17.12 therefore retains the roadmap
boundary and adds only structure that both renderers can interpret.

## Public API

- `set_horizontal_rules()` stores rule boundaries and a standard or booktabs style.
- `set_name_rotation()` stores row- and column-name rotation state.
- `add_heading_row()` stores labelled heading cells with explicit column spans.

The heading API deliberately accepts labels and spans rather than raw LaTeX or
HTML commands. Repeated calls cover the simple `Cohort` grouped-heading example.

## Renderer behaviour

The LaTeX renderer maps logical positions to `\\hline`, or to `\\toprule`,
`\\midrule` and `\\bottomrule`. It renders grouped headings with
`\\multicolumn` and rotations with the `sideways` environment.

The HTML renderer emits semantic heading rows with `colspan`, rotation classes,
and row classes for non-default rule positions. Existing default HTML output is
preserved.

## Exact gallery coverage

Stage 17.12 reproduces the horizontal-line examples, booktabs rule selection,
row/column-name rotation, and the simple grouped heading previously expressed
with `add.to.row` for the `Cohort` table.

A dedicated `ftable` source adapter, advanced longtable continuation commands,
sideways/scaled/width-controlled tables, file output, console controls and the
parallel gallery vignette remain Stage 17.13 work.

## Preservation

The established `xtable()` and `print.xtable()` code paths are unchanged.
