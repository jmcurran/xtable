# Stage 20.4: renderer-independent alignment resolution

## Maintenance problem

The LaTeX and HTML alignment resolvers independently inferred default alignment
from source column types and independently added the optional row-name column.
This duplicated renderer-independent behaviour and risked the two renderers
drifting apart.

## Change boundary

Stage 20.4 adds `.xtraResolveAlignment()` to resolve semantic `left`, `center`,
and `right` values for every displayed column. `.xtraResolveLatexAlignment()`
now maps those shared values to `l`, `c`, and `r`.
`.xtraResolveHtmlAlignment()` uses the shared values unless an explicit HTML
column specification is present, in which case the existing renderer-specific
override remains authoritative.

## Behaviour preserved

- default character and factor columns remain left aligned;
- default numeric and logical columns remain right aligned;
- explicit semantic alignment remains unchanged;
- row-name alignment remains left by default and honours its stored override;
- raw LaTeX alignment specifications remain unchanged;
- HTML column specifications continue to override semantic alignment; and
- rendered LaTeX and HTML output remains exact.

## Tests

The focused script-style test characterises inferred alignment, explicit
alignment, row-name alignment, LaTeX code mapping, HTML specification
overrides, and representative exact rendered output. The complete existing
script-style suite and no-vignettes package check remain required.
