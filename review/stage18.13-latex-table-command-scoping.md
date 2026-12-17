# Stage 18.13: local LaTeX table-command scoping

## Problem

The parallel gallery demonstrated that `set_latex_table_commands()` emitted raw
LaTeX commands without a local TeX group. A command such as
`\\setlength{\\tabcolsep}{12pt}` therefore remained active after its table and
changed the width of later tables, including the longtable example.

The historical `xtable` output scopes its table-level size command and does not
leak the changed column separation into subsequent output.

## Change

`render_latex()` now emits `\\begingroup` immediately before configured table
commands and `\\endgroup` after the complete table fragment. For floating
output, the group is closed before the floating environment is closed. This
preserves the existing command location while making its effects local to the
current table.

The existing exact-output test for a non-floating table command now includes
the group delimiters. A focused floating-table test confirms that the command
is preceded by `\\begingroup` and that `\\endgroup` appears before
`\\end{table}`.

No public function signature or renderer option changed.

## Development version and archive naming

The Stage 18.13 runner introduces development build numbering. When the source
version is `1.8-9`, the first run changes it to `1.8-9.9000`. A later run from a
version with a final dot-separated numeric component increments that component,
so failed validation attempts remain distinguishable.

After successful validation, the runner adds a concise version-numbered entry
to `NEWS`. Completed archives use the explicit stage name:
`xtable-stage18.13-codebase.zip`.

