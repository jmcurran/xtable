# Stage 17.11 review: sanitisation, raw markup and cell formatting

## Purpose

Stage 17.11 adds the smallest coherent capability required for the gallery's
math-style exponent, sanitisation, raw-markup and per-cell digit examples.

## Public API

- `set_latex_sanitizers()` stores separate functions for ordinary text, row
  names and column names.
- Passing `identity` is the explicit opt-in mechanism for raw LaTeX markup.
- `set_latex_math_style_exponents()` supports `off`, `dollar`, `ensuremath`
  and `UTF-8` styles.
- `format_digits()` now also accepts an integer matrix matching the data.

## Design

Sanitisation remains LaTeX-specific and is stored under `x$renderers$latex`.
The default remains safe escaping. HTML output is unchanged. Per-cell digits
remain renderer-independent and are honoured by both renderers.

## Gallery parity

This stage makes the Math-Style Exponents, Sanitization, Markup in tables and
full digit-matrix examples reproducible through the new API. Examples that also
require booktabs rules remain partly blocked until Stage 17.12.

## Preservation

The established `xtable()` and `print.xtable()` APIs are unchanged. Default
LaTeX and HTML output remains unchanged.

## Next boundary

Stage 17.12 will address rules, headings and table structure, including
booktabs, rotated names and structured row insertion.
