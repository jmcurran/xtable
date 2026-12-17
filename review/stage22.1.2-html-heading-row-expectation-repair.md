# Stage 22.1.2: HTML heading-row expectation repair

## Failure

The focused Stage 22.1 column-label test expected the grouped HTML heading to contain:

```html
colspan="3">Regression results</th>
```

The established renderer includes the existing semantic and alignment attributes between the `colspan` attribute and heading text:

```html
<th scope="colgroup" colspan="3" style="text-align: center;">Regression results</th>
```

## Diagnosis

This is a new test-fixture error. The renderer output is the established Stage 19 heading-row structure and is correct.

## Repair

The focused test now checks the complete established heading-cell fragment, including:

- `scope="colgroup"`;
- `colspan="3"`; and
- `style="text-align: center;"`.

No production code or public behaviour changes in this repair.

The repair runner also removes its own generated `.stage-lib`, `xtable.html`, and `xtable.tex` artefacts before validating the failed working-tree state. This prevents a failed validation run from blocking the next repair attempt for generated files that are not package changes.
