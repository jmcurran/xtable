# Stage 19.2: xtra_table HTML semantics and permanent validation

## Goal

Modernise only the HTML emitted by `render_html(xtra_table(...))` and
rationalise repository validation without changing historical
`print.xtable(type = "html")` output.

## HTML change boundary

The `xtra_table` HTML renderer now emits:

- ordinary column headings as `<th scope="col">`;
- structured spanning headings as `<th scope="colgroup" colspan="...">`;
- included row names as `<th scope="row">` rather than ordinary data cells;
- ordinary values as `<td>` cells, as before.

The existing `<thead>`, `<tbody>`, `<caption>`, table `id`, escaping,
formatting, heading order, classes, and public API are preserved. Existing
`align` attributes are retained deliberately; replacing them with CSS is a
separate visual-design decision and is not part of this stage.

The historical HTML renderer and all `print.xtable()` source files are
unchanged.

## Test updates

Exact-output fixtures are updated only where the semantic element or scope
attribute changes. Existing coverage continues to protect escaping, formatting,
name inclusion, rectangular and statistical sources, and HTML context handling.

Two permanent repository assertions are explicit tests:

- `tests/test.news-coverage.R` protects the reconstructed historical NEWS
  coverage and DESCRIPTION date agreement;
- `tests/test.tools-layout.R` protects the agreed permanent `tools/` layout.

## tools classification

### Parameterised maintenance utility

- `check-source-equivalence.R`: retained because it compares caller-selected
  source files and is useful outside one stage.

### Workflow/build helper

- `check-no-vignettes.R`: retained as the established strict package-check
  entry point.

### Permanent package test

- `check-news-coverage.R`: moved to `tests/test.news-coverage.R`.

### Obsolete historical helpers

The remaining `check-*.R` scripts are removed. They were stage-era structural,
gallery, renderer, or vignette assertions whose durable behaviour is now
covered by descriptively named scripts under `tests/`, installed artefacts, or
the ordinary package check. Retaining them as independently executable tools
would duplicate validation and encourage runners to execute an arbitrary and
ever-growing tools directory.

## Permanent validation workflow

The Stage 19.2 runner performs, in order:

1. controlled installation or confirmation of the Stage 19.2 files;
2. temporary-library package installation;
3. every script-style test under `tests/`, including the permanent NEWS and
   tools-layout assertions;
4. removal of generated top-level HTML and LaTeX files;
5. the strict no-vignettes package check, requiring exactly zero errors,
   warnings, and notes;
6. verified completed-archive replacement; and
7. controlled staging and commit of only deliberate Stage 19.2 files.

It does not execute arbitrary scripts from `tools/`.
