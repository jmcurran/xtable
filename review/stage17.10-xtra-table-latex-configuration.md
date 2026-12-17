# Stage 17.10: xtra table LaTeX configuration

## Boundary

Stage 17.10 adds deliberate LaTeX-only configuration for floating output, floating environment and placement, nested environments, raw tabular alignment, table-level commands, and caption position. State is stored only under `x$renderers$latex`.

## API

- `set_latex_floating()`
- `set_latex_floating_environment()`
- `set_latex_placement()`
- `set_latex_environments()`
- `set_latex_alignment()`
- `set_latex_table_commands()`
- `set_latex_caption_position()`

Defaults preserve Stage 17.9 output exactly. HTML rendering is unaffected. Raw LaTeX alignment and commands are explicit renderer configuration rather than logical table state.

## Gallery parity

This stage enables the centering-environment examples, ordinary floating/non-floating control, table placement, custom LaTeX alignment including vertical rules and fixed-width columns, and simple table-level commands. It also removes the Stage 17.10 alignment blocker from statistical-source examples.

Advanced tabular environments, widths, scaling, longtable, sidewaystable, sanitisation, raw cell markup, rules and `add.to.row` remain later stages.

## Roadmap

No change to the seven-stage roadmap is required. The next boundary is Stage 17.11 sanitisation, raw markup and cell-level formatting.
