# Stage 19.7.3: complete mathematical-fragment detection repair

## Failure

The Stage 19.7 renderer continued to pass complete mathematical cells through ordinary HTML escaping. Consequently, `<`, `>`, and `&` became HTML entities before MathJax processing.

The focused end-to-end test correctly failed because `render_html()` produced `$x &lt; y$` rather than `$x \\lt{} y$`.

## Cause

The complete-fragment decision relied on a regular expression whose dollar-delimiter handling did not identify the values in the installed package. The math-aware branch was therefore never entered.

## Repair

Stage 19.7.3 replaces the delimiter regular expression with explicit string checks:

- dollar-delimited fragments must start and end with `$` and contain no additional dollar sign in the payload;
- parenthesised fragments must start with `\\(` and end with `\\)`.

The existing character-by-character conversion then preserves TeX commands and translates HTML-sensitive mathematical operators to `\\lt{}`, `\\gt{}`, and `\\&`.

Tests now cover both the internal fragment decision and the complete `render_html()` path. Ordinary non-mathematical text remains HTML-escaped.

## Change boundary

This repair changes only mathematical-fragment detection, its focused tests, runner labelling, and this review record. It does not broaden raw HTML support or alter ordinary escaping.
