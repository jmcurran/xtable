# xtable Stage 17.7 context

Use the `xtable-stage-workflow` skill.

## Starting point

Completed branch:

```text
stage-17-xtra-table-foundation
```

Authoritative starting archive:

```text
xtable-stage-17.6-xtra-table-html-renderer-codebase.zip
```

Stage 17.6 has been completed, committed and pushed.

Validation passed with:

```text
0 errors | 0 warnings | 0 notes
```

Upload the completed Stage 17.6 archive at the beginning of the Stage 17.7 chat and treat it as the authoritative starting codebase.

All Stage 17.x work remains on:

```text
stage-17-xtra-table-foundation
```

Do not create another branch for Stage 17.7.

## Completed Stage 17 foundation

The parallel `xtra_table` API currently provides:

- `xtra_table()` for data-frame inputs;
- metadata verbs:
  - `set_caption()`;
  - `set_label()`;
- formatting verbs:
  - `set_alignment()`;
  - `format_digits()`;
  - `set_display()`;
  - `set_missing_value()`;
- side-effect-free renderers:
  - `render_latex()`;
  - `render_html()`.

The established `xtable()` and `print.xtable()` API remains unchanged and is still the behavioural reference.

## Overall gallery-parity objective

The long-term objective is to add a new vignette parallel to:

```text
vignettes/xtableGallery.Rnw
```

The new vignette must reproduce the existing gallery examples exactly, using the same source objects, data, captions, labels, formatting choices and resulting table structures. It must demonstrate the new `xtra_table` API rather than simplify, replace or omit examples for convenience.

The seven-stage roadmap for reaching this objective is supplied separately as:

```text
xtable-stage-17.7-to-17.13-gallery-parity-roadmap.md
```

Treat that roadmap as the agreed high-level sequence, but inspect the authoritative codebase and the relevant gallery examples before implementing each stage. Keep every stage conservative and reviewable.

## Stage 17.7 goal

Add explicit renderer-independent verbs for controlling whether row names and column names are included:

```r
include_row_names()
omit_row_names()
include_column_names()
omit_column_names()
```

The existing object already stores:

```r
x$table$includeRowNames
x$table$includeColumnNames
```

Stage 17.7 should expose this existing state through a small, composable public API and verify that both current renderers honour it correctly.

Before implementation:

1. inspect the Stage 17.6 constructor, validator, renderers and tests;
2. inspect every `xtableGallery.Rnw` example concerned with suppressing row or column names;
3. record the exact examples that Stage 17.7 will make reproducible through the new API;
4. confirm that no other table-state change is required for this boundary; and
5. explain why row/column-name inclusion is the best first gallery-parity step.

## Required behaviour

The new verbs should:

- require a valid `xtra_table` object;
- return a modified `xtra_table` without modifying the input in place;
- change only the relevant logical table flag;
- remain renderer-independent;
- use ordinary composable functions unless inspection identifies a genuine need for S3 dispatch;
- preserve all existing defaults;
- leave `xtable()` and `print.xtable()` completely unchanged.

The LaTeX and HTML renderers must continue to produce their current exact output by default. Focused tests should cover all four inclusion combinations:

```text
row names on,  column names on
row names off, column names on
row names on,  column names off
row names off, column names off
```

Tests should verify both stored state and exact rendered output.

## Documentation and gallery audit

Add or update the Stage 17 gallery-parity audit so that the relevant original vignette examples are mapped to their new-API equivalents. Do not add the final parallel vignette yet unless every example included in it is reproduced exactly.

The Stage 17.7 review document should state:

- which original gallery examples are now reproducible exactly;
- which remain blocked;
- the next roadmap boundary; and
- whether anything discovered during implementation requires changing the seven-stage roadmap.

## Stage runner requirements

Create a Stage 17.7 runner that:

- remains on `stage-17-xtra-table-foundation`;
- supports restarting from later numbered steps;
- avoids the previous false stop after a successful `devtools::check()`;
- runs the complete script-style test suite;
- runs a focused Stage 17.7 structural check;
- requires exactly `0 errors | 0 warnings | 0 notes`;
- creates an explicitly step-numbered completed archive, for example:

```text
xtable-stage-17.7-xtra-table-name-inclusion-codebase.zip
```

- commits only the deliberate Stage 17.7 files; and
- never pushes automatically.

## Expected deliverables

- `xtable_run_stage17.7.sh`;
- `xtable_stage17.7_changes.zip`;
- the four public name-inclusion verbs;
- focused exact-output tests for both renderers;
- manual-page and `NAMESPACE` updates required by the new exports;
- a Stage 17.7 structural check;
- an updated gallery-parity audit;
- `review/stage17.7-xtra-table-name-inclusion.md`;
- a plain-text commit message; and
- the completed Stage 17.7 codebase archive created by the runner.
