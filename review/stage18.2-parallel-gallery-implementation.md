# Stage 18.2: parallel gallery implementation

## Maintenance problem

Stage 18.1 established a complete 64-example audit and a section-preserving
vignette skeleton. The package still lacked a substantive gallery showing the
public `xtra_table` API across the full range of historical examples.

## Change boundary

Stage 18.2 replaces every placeholder in `vignettes/xtraTableGallery.Rnw` with
one of:

- an executable example using the public `xtra_table` API;
- an explicit explanation of a historical-only attribute mutation or shorthand;
  or
- a deliberate parallel presentation where the new object model differs.

The original `vignettes/xtableGallery.Rnw` remains unchanged. No production R
code, namespace entry, package metadata, or checked-in Rd file is changed.

## Result

All 64 audited examples are represented in original order. The implementation
covers rectangular and statistical sources, flat tables, formatting,
sanitisation, structural headings, long tables, sideways and scaled output,
`tabularx`, computed captions, suppressed printing, and `Latex` objects.

Five historical-only examples are explained rather than recreated:

- inspection of the intermediate `xtableFtable` representation;
- mutation through `xalign()`, `xdigits()`, and `xdisplay()`;
- the `auto = TRUE` shorthand;
- `autoformat()` mutation; and
- direct restoration of the legacy `align` attribute.

The vignette build and visual PDF review remain the Stage 18.3 boundary.

## Commit message

```text
Implement parallel xtra table gallery
```
