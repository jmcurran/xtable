# Stage 17: `xtra_table` design specification

## Status

This document is the authoritative design specification for the parallel
`xtra_table` API proposed in Stage 17. It records the agreed direction before
production implementation begins.

The existing `xtable` class, `xtable()` constructor, `print.xtable()` method,
specialised print methods, public signatures, output, warnings, errors, and
documentation remain unchanged throughout the initial `xtra_table`
development.

## Motivation

The existing interface divides responsibility unevenly:

* `xtable()` creates a relatively modest table object containing data and a
  small set of attributes; and
* `print.xtable()` performs table configuration, cell formatting, renderer
  selection, LaTeX or HTML construction, output, and file writing.

The large `print.xtable()` interface is therefore a symptom of a deeper design
issue. Construction, configuration, rendering, and output are combined rather
than represented as separate operations.

Stage 17 explores a parallel API based on the pipeline:

```text
construct table -> configure table -> render table -> output rendered text
```

The new API is not initially a replacement for the established API. It is an
alternative implementation that can be evaluated and extended without
changing existing behaviour.

## Naming

The constructor and primary S3 class will be named:

```r
xtra_table()
class(x) = "xtra_table"
```

The name is deliberately distinct from the existing lower-case `xtable`
class. It avoids a distinction based only on capitalisation and identifies the
new object as an additional table representation within the `xtable` package.

## Design principles

### Parallel implementation

The new API must not modify the behaviour of the existing `xtable` API during
its initial development. Existing exact-output and specialised-method tests
remain the compatibility boundary for the established implementation.

### Explicit stages

The API should expose separate concepts for:

1. constructing a logical table specification;
2. configuring that specification through focused verbs;
3. rendering the specification to a target representation; and
4. printing or writing the rendered text.

### Composable verbs

Configuration functions should accept an `xtra_table` object as their first
argument and return a modified `xtra_table` object. This permits native-pipe
workflows such as:

```r
table = xtra_table(model) |>
  set_caption("Regression results") |>
  omit_rownames() |>
  format_digits(2)
```

Each verb should represent a meaningful table operation. Generic option
setters such as `set_option(x, name, value)` should not form the primary public
interface because they would merely recreate the existing flat argument list
through strings.

### Plain, inspectable objects

The first implementation should use an ordinary S3 object built from plain R
components. The object should be easy to inspect and should not depend on R6,
reference semantics, or a hidden mutable environment.

Users should configure the object through supported verbs rather than editing
its internal lists directly. The internal structure may evolve while the
parallel API is experimental.

### Valid state after each verb

Each public verb should validate its own inputs and return a valid
`xtra_table` object. Renderers should not be responsible for discovering
routine configuration errors that could have been detected when a verb was
called.

### Renderer independence where possible

Logical table properties should be represented independently of LaTeX or
HTML. Renderer-specific settings should be clearly separated so that a table
can carry configuration for more than one renderer without confusing the
logical table definition.

### Rendering without output side effects

Renderer functions should return character output without automatically
writing files or printing to the console:

```r
latex = render_latex(table)
html = render_html(table)
```

Printing and file writing should be separate convenience operations. This
makes rendering testable and avoids combining representation with output
side effects.

### No reduction by concealment

The new API is not successful merely because a top-level function has fewer
formal arguments. It should improve conceptual grouping, validation,
discoverability, extensibility, and internal structure. Moving the same
complexity into untyped nested lists is not sufficient.

## Proposed object model

The initial object should represent four categories of state:

```r
structure(
  list(
    data = data,
    table = list(...),
    format = list(...),
    renderers = list(
      latex = list(...),
      html = list(...)
    )
  ),
  class = "xtra_table"
)
```

This is a conceptual model rather than a fixed implementation contract.

### Resolved Stage 17.2 object structure

Stage 17.2 adopts the following initial structure for data-frame inputs:

```r
list(
  data = x,
  table = list(
    caption = NULL,
    label = NULL,
    includeRowNames = TRUE,
    includeColumnNames = TRUE
  ),
  format = list(
    alignment = NULL,
    digits = NULL,
    display = NULL,
    missingValue = ""
  ),
  renderers = list(
    latex = list(),
    html = list()
  )
)
```

The object has class `xtra_table`. The constructor accepts data frames only and
preserves the source object without coercion. The `NULL` formatting fields mean
that no explicit formatting instruction has been applied; they do not yet
define renderer defaults. This structure is an initial implementation invariant,
not a promise that users should edit the nested components directly.

### Source data

`data` contains the rectangular values to be rendered. Constructor methods may
later support models and other objects by first obtaining a rectangular table
representation.

### Logical table state

The `table` component may contain properties such as:

* caption and label;
* inclusion of row and column names;
* logical row groups;
* logical horizontal rules; and
* other renderer-independent structural information.

### Resolved Stage 17.3 metadata verbs

Stage 17.3 adds two ordinary composable functions:

```r
set_caption(x, caption)
set_label(x, label)
```

Both functions require a valid `xtra_table` object, accept either a single
non-missing character value or `NULL`, and return a modified `xtra_table`
without changing the input object in place. `NULL` removes the corresponding
metadata.

Caption and label values remain renderer-independent character metadata. In
particular, `set_label()` does not impose LaTeX label syntax or an HTML ID
policy. Interpretation belongs to later renderers. These first verbs are
ordinary functions rather than S3 generics because no class-specific dispatch
requirement has yet been established.

The verbs validate the complete current object invariant before modification.
This keeps malformed state from flowing into later configuration or rendering
steps. The invariant validator is internal and must evolve deliberately as
later stages add supported formatting and renderer state.

### Resolved Stage 17.4 formatting verbs

Stage 17.4 adds `set_alignment()`, `format_digits()`, `set_display()`, and
`set_missing_value()` as ordinary composable functions. Column-level values
apply to data columns only. A single alignment, digits, or display value is
expanded across all data columns; a full vector must have exactly one value per
data column. `NULL` clears those three optional instructions.

Alignment uses the renderer-independent values `left`, `center`, and `right`.
Display uses the renderer-independent categories `string`, `integer`, `fixed`,
`exponential`, and `general`. Digits are stored as non-negative integers.
Missing-value representation is a single non-missing character value.

These verbs store validated formatting state only. They do not determine final
renderer syntax or produce output.

### Formatting state

The `format` component may contain properties such as:

* alignment;
* digits and display formats;
* missing-value representation;
* sanitisation policy; and
* cell- or column-level formatting instructions.

### Renderer state

The `renderers` component may contain independent settings for supported
renderers. LaTeX configuration may include floating behaviour, environments,
booktabs, scaling, and width. HTML configuration may include table attributes
and future HTML-specific styling.

A table may carry both LaTeX and HTML settings. A renderer should use only its
own settings plus the renderer-independent table specification.

## Constructor responsibilities

The initial `xtra_table()` constructor should:

* accept a deliberately limited source type in its first implementation;
* create a complete valid object with explicit defaults;
* preserve the source values without rendering them;
* establish dimensions, names, and default formatting state;
* reject unsupported or malformed inputs clearly; and
* avoid renderer-specific work.

Support for model classes and specialised table sources should be added only
after the base object model is stable.

## Verb families

Names below are design candidates. Individual names should be reviewed before
implementation and should not all be exported at once.

### Logical table verbs

Possible operations include:

```r
set_caption()
set_label()
include_rownames()
omit_rownames()
include_colnames()
omit_colnames()
```

### Formatting verbs

Possible operations include:

```r
set_alignment()
format_digits()
set_display()
set_missing_value()
set_sanitizer()
```

### Structural verbs

Possible operations include:

```r
add_horizontal_rule()
add_row_group()
add_row_command()
```

Low-level escape hatches such as arbitrary row commands should be deferred
until ordinary structural operations have been designed.

### LaTeX-specific verbs

Possible operations include:

```r
use_booktabs()
set_latex_floating()
set_latex_environment()
set_latex_placement()
set_latex_scalebox()
set_latex_width()
```

Names should make renderer specificity visible unless the operation has an
unambiguous renderer-independent meaning.

### HTML-specific verbs

Possible operations include:

```r
set_html_table_attributes()
```

Future HTML styling should prefer structured values over requiring users to
assemble raw opening-tag text, while retaining an escape hatch if necessary.

## Generic and method strategy

Public verbs should normally be S3 generics only when useful dispatch is
expected. A function should not be made generic solely for stylistic
consistency.

The primary renderer interface should be explicit:

```r
render_latex(x)
render_html(x)
```

A later general generic may be considered:

```r
render(x, renderer)
```

but should not replace clear renderer functions until it provides a concrete
benefit.

The meaning of `print.xtra_table()` must be decided separately. Two credible
options are:

1. display a concise summary of the table specification; or
2. render with an explicit or stored default renderer.

The first option is safer during early development because printing an object
would not unexpectedly emit a potentially long document fragment.

## Rendering contract

A renderer should:

* accept a valid `xtra_table` object;
* use logical, formatting, and applicable renderer-specific state;
* return a character value containing the rendered representation;
* avoid writing files;
* avoid printing unless explicitly requested by a separate output function;
* produce deterministic output for deterministic inputs; and
* report unsupported features explicitly rather than silently dropping them.

The initial renderer may support only a documented subset. Unsupported object
state should cause a clear error until the relevant feature is implemented.

## Output contract

File output should be handled separately, for example through a future
function such as:

```r
write_xtra_table(x, file, renderer = c("latex", "html"), append = FALSE)
```

The writer may call the relevant renderer and then use ordinary file-output
operations. Rendering tests should remain independent of the filesystem;
writer tests should cover replacement, appending, returned values, and error
behaviour.

## Documentation policy

Every new public or internal function introduced for the `xtra_table` API must
have complete roxygen2-compatible source documentation for future use.
Documentation should include, as applicable:

* a concise title and description;
* all parameters;
* the return value;
* object invariants or side effects;
* renderer limitations;
* examples for public functions;
* `@export` for exported functions;
* `@method` where required; and
* `@keywords internal` for internal helpers.

The package will not switch documentation systems during Stage 17. Therefore,
each new documented function must also have an equivalent hand-maintained
`.Rd` file under `man/`. The roxygen source and `.Rd` documentation must agree.
Roxygen2 must not be run merely because source documentation has been added.

Each 17.x step must add a Markdown review file under `review/` describing:

* the purpose and boundary of the step;
* files added or changed;
* design decisions made;
* tests and checks added;
* behaviour deliberately left unchanged;
* unresolved questions; and
* the commit message.

This design specification remains the Stage 17 reference document and should
be updated only when a later reviewed decision changes the agreed design.

## Testing strategy

### Existing implementation

Every 17.x step must continue to run the complete existing script-style test
suite and the strict no-vignettes development check. The parallel API must not
alter existing exact LaTeX or HTML output.

### New object tests

Future constructor and verb tests should verify:

* class and internal invariants;
* source-data preservation;
* dimensions and names;
* default state;
* copy-on-modify behaviour;
* input validation and error text;
* pipeline composition; and
* absence of unintended changes to the input object.

### Renderer tests

Renderer tests should begin with a deliberately small supported subset and
capture exact output. They should also verify explicit errors for unsupported
state.

Where the new renderer intentionally reproduces existing `xtable` output,
comparisons with the established implementation may be used as a behavioural
reference. The new API is not required to reproduce historical quirks unless
that is an explicit design decision.

### Documentation tests

Each implementation step should check that every new R function has both:

* roxygen2-compatible source documentation; and
* a corresponding `.Rd` file.

The check should validate presence and obvious agreement without generating
or rewriting documentation automatically.

## Compatibility boundary

During the parallel phase, the following must remain unchanged:

* the existing `xtable` class;
* `xtable()` and its methods;
* `print.xtable()` and its complete signature;
* specialised print methods;
* global `xtable.*` options;
* existing LaTeX and HTML output;
* existing warnings and errors; and
* existing package documentation.

The new implementation may initially support fewer features. It must not route
existing calls through incomplete new code.

## Proposed Stage 17 sequence

### 17.1: design specification

* establish this authoritative design document;
* record documentation and review-file requirements; and
* add an automated structural check for the design artefacts.

No production functions are added.

### 17.2: base constructor

* add `xtra_table()` for a deliberately limited rectangular input;
* define and validate the initial object invariants;
* add complete roxygen2 source documentation and equivalent `.Rd` files; and
* add focused constructor tests.

### 17.3: first renderer-independent verbs

* add `set_caption()` and `set_label()` as ordinary composable functions;
* accept a single non-missing character value or `NULL` for each property;
* validate the complete current `xtra_table` invariant before modification;
* document each function in source and `.Rd` form; and
* test pipeline composition, replacement, clearing, validation, and
  copy-on-modify behaviour.

### 17.4: first formatting verbs

* add a small coherent formatting set, likely alignment, digits, display, and
  missing-value handling; and
* keep renderer-specific behaviour out of this step.

### 17.5: minimal LaTeX renderer

* add `render_latex()` as an explicit side-effect-free renderer;
* render the supported logical and formatting state to deterministic LaTeX;
* return one character value without printing or writing files;
* escape ordinary LaTeX special characters;
* add exact-output tests; and
* reject non-empty renderer-specific LaTeX state explicitly.

The initial renderer always emits a complete `table` and `tabular` fragment.
Default alignment is left for non-numeric columns and right for numeric and
logical columns. Default display is string for non-numeric columns, integer for
integer columns, and fixed with two digits for other numeric columns. Explicit
formatting state overrides these defaults. Caption and label commands are
omitted when their metadata are `NULL`.

### 17.6: minimal HTML renderer

* render the same supported logical and formatting state to deterministic
  HTML;
* add exact-output tests; and
* assess whether the object model remains genuinely renderer-independent.

### Later Stage 17 work

Only after the basic model has been tested should Stage 17 consider:

* renderer-specific configuration verbs;
* file-writing helpers;
* row groups and arbitrary row insertion;
* model and specialised-source methods;
* a `print.xtra_table()` policy; and
* broader parity with the existing implementation.

The sequence may be adjusted after each reviewed step. A step should remain
small enough to understand, test, commit, and if necessary revert independently.

## Stage 17 completion criterion

Stage 17 should not be considered complete merely because a large portion of
`print.xtable()` has been copied. It should finish with a coherent, tested
parallel foundation that demonstrates:

* a useful table-specification object;
* composable configuration verbs;
* at least one explicit side-effect-free renderer;
* complete dual-form documentation; and
* no changes to the established API.

A later stage can then decide whether to extend, integrate, or stop the
parallel implementation.

### Resolved Stage 17.6 HTML renderer contract

Stage 17.6 confirms that the current logical table and formatting state can be
interpreted by a second renderer without altering the object model.
`render_html()` returns one deterministic, side-effect-free HTML `<table>`
fragment. It supports the same current renderer-independent metadata,
row/column-name inclusion, alignment, display, digits, and missing-value state
as `render_latex()`, while applying HTML escaping and HTML-specific output
syntax.

The table label is rendered as the table `id`, and the caption is rendered as a
`<caption>` element. Non-empty `x$renderers$html` state is rejected until
HTML-specific configuration has been designed. Stage 17.6 does not add a print
method, file writer, renderer generic, or renderer-specific configuration
verbs.

After two renderers, no additional structural stage is required. Shared
formatting infrastructure should be introduced only when a concrete later
feature demonstrates that the present small amount of parallel logic is a
maintenance problem.
