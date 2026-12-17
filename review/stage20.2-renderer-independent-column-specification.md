# Stage 20.2: renderer-independent column specification

## Maintenance problem

The public API contained separate LaTeX and HTML setters for the shared
portable subset of column specifications using `l`, `c`, `r`, and vertical
rules. Users had to configure both renderers separately even when the requested
specification was valid for both.

## Change boundary

Stage 20.2 adds `set_column_specification()` for the common portable subset.
The function configures both renderer states deterministically. It delegates
HTML parsing and validation to the existing HTML setter, then stores the same
validated specification for LaTeX output.

The existing `set_latex_alignment()` and
`set_html_column_specification()` functions remain public and unchanged.
`set_latex_alignment()` continues to accept unrestricted LaTeX-only constructs
such as `X` columns.

## Preserved behaviour

- Existing public signatures and validation remain unchanged.
- Existing LaTeX and HTML output remains unchanged.
- Renderer selection remains a render-time operation.
- Backend-specific setters remain available for backend-specific behaviour.
- `set_alignment()` remains the semantic alignment interface without vertical
  rule syntax.

## Tests

`tests/test.xtra_table.renderer-independent-column-specification.R` verifies
that:

- the shared setter stores the specification for both renderers;
- shared LaTeX output matches the existing LaTeX setter;
- shared HTML output matches the existing HTML setter;
- rendering order does not mutate either result;
- `NULL` clears both renderer settings;
- row-name-inclusive specifications remain supported;
- invalid and non-portable specifications retain the HTML validation error; and
- unrestricted LaTeX-only specifications remain supported by
  `set_latex_alignment()`.
