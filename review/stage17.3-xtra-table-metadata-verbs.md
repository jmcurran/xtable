# Stage 17.3: xtra table metadata verbs

## Goal

Add the first renderer-independent configuration operations to the parallel
`xtra_table` API without introducing rendering, renderer-specific syntax, or
row- and column-name controls.

## Changes

This step adds:

* `set_caption()`, which sets or clears logical caption metadata;
* `set_label()`, which sets or clears logical label metadata;
* `.xtraValidateObject()`, an internal validator for the complete current
  `xtra_table` invariant;
* complete roxygen2-compatible source documentation and equivalent
  hand-maintained `.Rd` documentation;
* focused script-style tests;
* a Stage 17.3 structural and documentation check; and
* this review record.

The authoritative Stage 17 design is updated with the resolved function form,
input rules, renderer-independent interpretation, and validation policy.

## Function boundary

The public interface is:

```r
set_caption(x, caption)
set_label(x, label)
```

The functions are ordinary composable functions rather than S3 generics. No
class-specific dispatch requirement has yet been established, and introducing
generics at this point would add machinery without an identified use.

Both values must be either:

* a single non-missing character value; or
* `NULL`, which removes the corresponding metadata.

Empty strings are accepted as character metadata. Renderers may later decide
how such values should be represented.

## Renderer independence

Caption and label values are stored only in `x$table`. Neither function renders
text, writes output, or updates `x$renderers`.

`set_label()` deliberately does not require a LaTeX-style label prefix or an
HTML-compatible ID. A later renderer must interpret the logical label for its
own output format.

## Object validation

Each verb calls `.xtraValidateObject()` before modifying state. The helper
checks:

* the `xtra_table` class;
* the four top-level components and their names;
* data-frame source data;
* logical table fields and their current allowed values;
* the current unconfigured formatting state; and
* separate list-valued LaTeX and HTML renderer state.

The helper distinguishes an object of the wrong class from a malformed
`xtra_table` object. Its checks describe the current Stage 17.3 invariant and
must be updated deliberately when later stages add supported formatting or
renderer configuration.

## Tests and checks

The focused test checks:

* pipeline composition of both verbs;
* preservation of class, data, formatting state, and renderer state;
* copy-on-modify behaviour for the original and previously configured objects;
* replacement of existing values;
* clearing values with `NULL`;
* exact validation errors for invalid caption and label values;
* exact validation errors for wrong-class inputs; and
* rejection of a malformed `xtra_table` object.

The structural check verifies production code, exports, source documentation,
`.Rd` documentation, tests, review material, and the authoritative design
update. It also sources the implementation directly and exercises the two
verbs on a representative object.

## Behaviour deliberately unchanged

This step does not change:

* the existing `xtable` API;
* `xtra_table()` constructor defaults;
* row- or column-name inclusion;
* formatting state;
* LaTeX or HTML renderer settings;
* any print or render method; or
* output and file-writing behaviour.

## Next step

Stage 17.4 should add the first renderer-independent formatting verbs. Before
implementation it should review whether alignment, digits, display, and
missing-value handling form one coherent step or should be divided further.
The internal invariant validator must be expanded only for the formatting
states actually supported by that step.

## Commit message

Add xtra_table metadata verbs
