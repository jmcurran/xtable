# Stage 19.2.1: HTML row-header expectation repair

## Diagnosis

Stage 19.2 correctly changed `xtra_table` row names from ordinary table cells to
semantic row headers:

```html
<th scope="row" align="left">...</th>
```

The Stage 19.1 HTML context characterisation test still expected the former
`<td align="left">...</td>` fragment for an escaped row name. Consequently, the
full permanent test suite stopped before package checking.

## Repair

Update only the stale expected fragment in
`tests/test.html-context-characterisation.R` so that it characterises the
intentional Stage 19.2 row-header semantics.

No production code, historical `xtable` HTML output, public API, formatting,
escaping, or styling is changed by this repair.

## Validation

The Stage 19.2.1 runner reruns the complete script-style package test suite and
the strict no-vignettes package check before creating the completed archive or
committing any files.
