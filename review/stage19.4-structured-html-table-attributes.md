# Stage 19.4: structured HTML table attributes

## Goal

Introduce the first renderer-specific configuration for the new `xtra_table`
HTML renderer through validated, structured attributes on the opening `<table>`
element.

## Change boundary

Stage 19.4 adds:

- `set_html_table_attributes()`;
- a named character-vector representation under
  `x$renderers$html$tableAttributes`;
- validation of unique HTML-style attribute names;
- escaping of every configured attribute value; and
- deterministic rendering after the label-derived `id`, preserving the order
  supplied by the user.

The `id` attribute is deliberately rejected by the new verb because
`set_label()` already owns the table identifier. Passing `NULL` clears all
configured HTML attributes.

The stage does not add raw opening-tag text, boolean attributes, cell-level
attributes, CSS rules, or other renderer-specific configuration. The historical
`print.xtable(type = "html")` renderer is unchanged.

## Validation

Focused tests cover:

- class, data, and ARIA attributes;
- escaping of attribute values;
- deterministic interaction with `set_label()`;
- clearing configured attributes;
- invalid, unnamed, duplicated, malformed, missing, and reserved `id`
  attributes; and
- rejection of unknown internal HTML renderer state.

Existing exact-output tests continue to protect default `xtra_table` HTML and
historical HTML output. The runner executes the complete package tests,
source-tree validation, and strict no-vignettes development check before
creating the completed archive and committing only deliberate files.
