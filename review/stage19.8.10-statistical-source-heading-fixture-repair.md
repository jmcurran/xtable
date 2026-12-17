# Stage 19.8.10: statistical-source heading fixture repair

## Diagnosis

The statistical-source characterisation test still expected the pre-Stage 19.8 HTML heading markup for the numeric `Estimate` column.

## Repair

The exact expected fragment now records the resolved right alignment emitted for numeric column headings:

```html
<th scope="col" style="text-align: right;">Estimate</th>
```

Production renderer code is unchanged.
