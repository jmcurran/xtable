# Stage 19.7.5: HTML column attribute-order expectation repair

## Failure

The focused Stage 19.7 test expected generated column headings to place the
`class` attribute before the semantic `scope` attribute:

```html
<th class="xtra-rule-left" scope="col">
```

The renderer consistently emits the existing semantic attribute first:

```html
<th scope="col" class="xtra-rule-left">
```

Both forms are valid HTML and have identical meaning. The renderer's order is
consistent with the Stage 19 semantic-heading implementation and should remain
unchanged.

## Repair

The exact-output expectations now match the renderer's established attribute
order for column headings with left and right vertical-rule classes.

No production code, public API, or rendered behaviour changes in this repair.
