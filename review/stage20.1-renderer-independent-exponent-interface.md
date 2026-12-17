# Stage 20.1: renderer-independent exponent interface

## Maintenance problem

The public API contained separate LaTeX and HTML setters for the shared
concept of exponent formatting, even though both renderers support the
portable `"off"` and `"UTF-8"` styles.

## Change boundary

Stage 20.1 adds `set_math_style_exponents()` for the common portable subset.
The function configures both renderer states deterministically. It does not
attempt to detect a current backend because an `xtra_table` object can be
rendered successively to LaTeX and HTML.

The existing `set_latex_math_style_exponents()` and
`set_html_math_style_exponents()` functions remain public and unchanged.
The LaTeX-specific function continues to support `"inline"` and
`"ensuremath"`.

## Preserved behaviour

- Existing public signatures and validation remain unchanged.
- Existing LaTeX and HTML output remains unchanged.
- Renderer selection remains a render-time operation.
- Backend-specific setters remain available for backend-specific behaviour.

## Tests

`tests/test.xtra_table.renderer-independent-exponents.R` verifies that:

- the shared setter stores the selected style for both renderers;
- shared LaTeX output matches the existing LaTeX setter;
- shared HTML output matches the existing HTML setter;
- rendering order does not mutate either result;
- `"off"` is applied to both renderers; and
- the existing LaTeX-only styles remain supported.
