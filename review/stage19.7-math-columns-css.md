# Stage 19.7: Math-aware HTML rendering, column specifications, and CSS

## Starting point

Stage 19.6 established the HTML companion gallery and confirmed three practical needs: HTML-sensitive operators failed inside MathJax-delimited cells; users expected simple LaTeX-style alignment and vertical-rule specifications; and table appearance required a general CSS hook rather than many narrowly tailored formatting functions.

## Implemented boundary

Stage 19.7 adds three focused HTML capabilities without changing the historical renderer:

- complete dollar-delimited mathematical fragments receive narrow MathJax-aware handling, converting literal `<` and `>` to TeX operators and preserving escaped ampersands;
- `set_html_column_specification()` interprets the portable `l`, `c`, `r`, and `|` subset, mapping alignment to CSS and vertical boundaries to stable `xtra-rule-left` and `xtra-rule-right` classes;
- `set_html_css()` emits arbitrary user CSS immediately before one rendered table, allowing labels or classes to scope selectors.

Ordinary text remains HTML-escaped. Arbitrary raw HTML, general TeX parsing, and advanced LaTeX column constructs remain outside the stage.

## Gallery changes

The HTML gallery now demonstrates portable column specifications, vertical-rule CSS, removal of default header styling, normal-weight headings, alternating row colours, cell highlighting, and successful mathematical `<`, `>`, and `&` examples.

## Tests

Focused tests cover mathematical operator handling, preservation of ordinary HTML escaping, alignment and rule classes from column specifications, arbitrary CSS emission, and validation failures. Existing exact-output tests continue to protect unchanged default output.


## Runner repair

The first Stage 19.7 runner attempt exposed a compatibility defect when rendering tables without an HTML column specification. The column-class helper evaluated a missing `rightRule` value directly with `&&`. The repaired helper uses `isTRUE()` so absent configuration is treated as no right rule, while configured scalar `TRUE` values continue to emit the expected class. A focused regression assertion now covers ordinary tables without a column specification. No public API or intended renderer output changed.
