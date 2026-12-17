# Stage 19.3: xtra_table CSS alignment

## Goal

Complete the standards-oriented HTML-cell modernisation begun in Stage 19.2 by
replacing obsolete presentational `align` attributes in
`render_html(xtra_table(...))` with CSS `text-align` declarations.

## Change boundary

Only body cells emitted by the `xtra_table` HTML renderer change:

- row-name headers now use `style="text-align: left;"`;
- ordinary cells use `style="text-align: left;"` or
  `style="text-align: right;"` according to the existing resolved alignment.

The public `set_alignment()` API, automatic alignment defaults, semantic
`scope` attributes, heading structure, escaping, formatting, classes, caption,
label, and output ordering are preserved. No stylesheet, visual redesign, or
renderer-specific HTML configuration is introduced.

The historical `print.xtable(type = "html")` renderer is unchanged and
continues to emit its exact historical output.

## Validation

Exact-output fixtures for the new renderer are updated to the CSS markup. The
HTML context characterisation suite also asserts positively that CSS alignment
is present and negatively that obsolete `align` attributes are absent from
`xtra_table` output. Historical HTML fixtures remain unchanged.

The runner executes the complete package test suite, the permanent source-tree
validation suite, and the strict no-vignettes development check before creating
and verifying the completed Stage 19.3 archive and committing only deliberate
files.
