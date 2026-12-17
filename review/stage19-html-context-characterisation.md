# Stage 19: HTML context characterisation

## Purpose

Stage 19 begins as an inspection and design stage. The aim is to assess the historical `print.xtable(type = "html")` renderer and the newer `xtra_table` HTML renderer before deciding whether production code should change.

A broad rewrite is not justified by the present inspection. The immediate priority is to characterise text and attribute contexts, exact-output compatibility surfaces, and table semantics.

## Starting point

The authoritative starting point is the completed Stage 18.14 branch:

```text
stage-18-parallel-xtra-table-gallery
```

The inspected archive is:

```text
xtable-stage18.14-codebase.zip
```

The archive is internally consistent with the Stage 18.14 endpoint:

- `DESCRIPTION` contains development version `1.8-9.9001`;
- `review/stage18.14-descriptive-test-and-tool-names.md` is present;
- the HTML tests and tools use descriptive permanent filenames;
- the Stage 18.14 local and remote branch tips were subsequently confirmed to match commit `64418822d4cfc788bdff2985d42516b5f93fd833`.

## Current HTML output

There are two substantially different HTML rendering paths.

### Historical `print.xtable(type = "html")`

The historical renderer remains a compact HTML4-era serializer. Characteristic output is:

```html
<table border=1>
<caption align="bottom"> Example caption </caption>
<tr> <th>  </th> <th> A </th> <th> B </th>  </tr>
  <tr> <td align="right"> r1 </td> <td align="right"> 1.20 </td> <td align="right"> 5.60 </td> </tr>
</table>
```

Its strengths are:

- stable historical behaviour;
- configurable raw table attributes;
- established sanitiser hooks;
- extensive exact-output compatibility.

Its weaknesses are:

- presentation is encoded through obsolete attributes;
- table sections are not represented;
- row names are ordinary data cells;
- labels are emitted as separate named anchors;
- attribute contexts are not safely encoded;
- caption handling differs from ordinary cell sanitisation.

### `xtra_table` `render_html()`

The newer renderer is structurally stronger. Characteristic output is:

```html
<table id="regression-results">
  <caption>Regression &amp; results</caption>
  <thead>
    <tr>
      <th></th>
      <th>term</th>
      <th>estimate</th>
    </tr>
  </thead>
  <tbody>
    ...
  </tbody>
</table>
```

It already provides:

- `<thead>` and `<tbody>`;
- an actual `<caption>`;
- a table `id`;
- deterministic escaping of text and attribute values;
- explicit heading rows;
- clean, side-effect-free rendering.

It is nevertheless still minimal. It uses obsolete `align` attributes on `<td>` elements, represents row names as `<td>` rather than row-header `<th>` elements, and does not identify column headers with `scope`.

## Problem classification

### Genuine correctness or standards problems

#### Obsolete presentational attributes

Both renderers use markup such as:

```html
<td align="right">
```

The historical renderer also emits:

```html
<table border=1>
<caption align="bottom">
```

Browsers continue to render these attributes, but they are not appropriate modern HTML5 presentation mechanisms. Presentation should ordinarily be expressed through CSS.

This is a standards problem, but not currently a practical browser-compatibility failure.

#### Unsafe historical label output

The historical renderer emits labels as separate anchors, for example:

```html
<a name=tab:example></a>
```

The label is:

- unquoted;
- not HTML-escaped;
- placed on a separate empty anchor rather than on the table;
- emitted at a caption-placement-dependent point in the output.

A label containing whitespace, quotes, `<`, `>` or `&` can therefore produce malformed or unintended markup.

The newer renderer instead places an escaped identifier on the table:

```html
<table id="...">
```

#### Historical caption handling

Ordinary cells and headings pass through the historical HTML sanitisation path, which escapes `&`, `<` and `>`. Captions do not pass through the same sanitiser before insertion.

A caption such as:

```text
Results < provisional & unchecked
```

can therefore be emitted as literal markup rather than text.

This is both a correctness and injection-risk problem when captions contain externally supplied text. It is also compatibility-sensitive because some users may intentionally place raw HTML in captions.

#### Raw `html.table.attributes`

`html.table.attributes` is deliberately concatenated directly into the opening tag. This supports longstanding uses such as:

```r
html.table.attributes =
  'class="xtable" data-role="results" style="width: 100%"'
```

It also means the value is trusted raw markup rather than a safely structured attribute interface. This is not necessarily a defect in a low-level formatting argument, but it is an explicit compatibility boundary that must be documented and preserved unless deliberately changed.

### Accessibility improvements

#### Row names as row headers

Both renderers currently represent row names as ordinary cells:

```html
<td align="left">r1</td>
```

When row names identify rows, semantically stronger markup would be:

```html
<th scope="row">r1</th>
```

#### Column header scope

The renderers use `<th>` for column headings but do not emit:

```html
scope="col"
```

Simple tables can often be inferred correctly without it, so this is an accessibility improvement rather than an immediate correctness failure.

#### Empty corner heading

When row and column names are both included, both renderers emit an empty `<th>`. Its role should be characterised before any accessibility change. A later implementation might retain it, give it clearer semantics, or suppress it depending on the resulting table grid.

#### Historical renderer lacks table sections

The historical output places heading and data rows directly under `<table>`, without `<thead>` or `<tbody>`. This is not necessarily invalid, but table sections provide clearer semantics, styling hooks and DOM structure.

### Cosmetic modernisation

The following are not compelling maintenance fixes by themselves:

- changing indentation and whitespace;
- adding default CSS classes;
- changing border appearance;
- introducing a visual theme;
- changing caption typography;
- adding responsive wrappers;
- changing default widths or padding.

These should not be mixed into a standards or accessibility stage.

### Compatibility-sensitive exact-output changes

All of the following would alter protected output:

- replacing `border=1`;
- removing `caption align=`;
- replacing `td align=` with CSS;
- adding `<thead>` and `<tbody>` to historical output;
- replacing the named anchor with `id` on `<table>`;
- escaping historical captions or labels;
- changing row-name `<td>` elements to `<th scope="row">`;
- adding `scope="col"`;
- quoting or normalising custom table attributes;
- changing whitespace or line breaks.

The existing suite deliberately treats exact whitespace, fragments, alignment strings and label placement as behaviour.

## Relationship between the renderers

The two rendering paths should not be unified during Stage 19.

`print.xtable(type = "html")` is a compatibility renderer with:

- longstanding public arguments and options;
- sanitiser functions;
- raw `html.table.attributes`;
- `only.contents`;
- comment and timestamp output;
- file writing;
- specialised print-method interactions;
- historical exact output.

`render_html(xtra_table(...))` is a newer, deliberately independent renderer with:

- validated structured state;
- deterministic complete-table fragments;
- mandatory escaping;
- no file-writing side effects;
- no renderer-specific HTML configuration yet.

Trying to share one renderer or common fragment system would either burden `xtra_table` with historical quirks or risk changing `print.xtable()` behaviour. The duplication is currently justified by the different contracts.

## Existing HTML test inventory

### `tests/test.print.xtable.characterisation.R`

Protects representative default historical HTML output, including:

- default `border=1`;
- bottom caption;
- column headings;
- row names;
- numeric alignment;
- exact spacing and line breaks.

It also exercises identity sanitiser behaviour through `only.contents`, although that case is not specifically an HTML security test.

### `tests/test.print.xtable.html-renderer.R`

Provides focused exact-output coverage for:

- custom `html.table.attributes`;
- top captions;
- mixed left, centre, right and paragraph alignment;
- omitted row names;
- zero-row tables;
- named-anchor placement;
- `only.contents`.

This is the principal protection for `.xtablePrepareHtmlRenderer()`.

### `tests/test.specialised.print.characterisation.R`

Protects the historical rejection of HTML output by specialised classes that do not support it:

- `xtableList`;
- `xtableFtable`.

The exact error messages are protected.

### `tests/test.xtra_table.html-renderer.R`

Protects exact `xtra_table` HTML output for:

- caption escaping;
- label-to-`id` conversion;
- row and column name inclusion;
- `<thead>` and `<tbody>`;
- default and configured alignment;
- integer, fixed and missing-value formatting;
- escaping through `.xtraEscapeHtml()`;
- invalid input;
- rejection of unsupported renderer-specific HTML state.

### `tools/check-xtra-table-html-renderer.R`

Verifies:

- required renderer and helper definitions;
- the `render_html` export;
- presence of exact-output tests;
- the design contract;
- continued absence of printing and file-writing behaviour.

## Additional characterisation needed

### Historical renderer

1. **Special characters in all text contexts**

   Add separate exact-output cases for:

   - body cells;
   - row names;
   - column names;
   - captions;
   - labels;
   - `NA.string`.

   Include values containing `&`, `<`, `>`, double quotes, apostrophes and whitespace.

2. **Custom sanitiser behaviour**

   Capture separate `sanitize.text.function`, `sanitize.rownames.function` and `sanitize.colnames.function` cases for HTML.

3. **Caption and label combinations**

   Test:

   - caption without label;
   - label without caption;
   - top and bottom caption placement;
   - `floating = FALSE`;
   - `include.colnames = FALSE`;
   - `include.rownames = FALSE`.

4. **Raw attribute compatibility**

   Capture representative historical attributes including:

   - `class`;
   - `id`;
   - `style`;
   - `data-*`;
   - `aria-*`;
   - `width`;
   - `cellspacing`;
   - `cellpadding`.

   This records current pass-through behaviour without endorsing obsolete attributes.

5. **Row-command HTML insertion**

   Characterise `add.to.row` with HTML fragments. This is another intentional raw-markup path and could be affected by structural wrappers.

6. **Non-syntactic and duplicate headings**

   Record exact output for blank, duplicated and special-character column names.

### `xtra_table`

Add characterisation for:

1. quotes and apostrophes in table labels;
2. special characters in row names and column headings;
3. zero-row and zero-column data frames;
4. suppressed row names and suppressed column names;
5. heading rows with special characters and multiple `colspan` values;
6. rotated row and column names;
7. non-default rule positions and emitted classes;
8. logical values and non-finite numeric values;
9. the current distinction between `<th>` and `<td>` cells.

These should initially record current behaviour rather than desired HTML5 output.

## Proposed Stage 19 implementation boundary

Stage 19 should be a tests-and-design stage:

> Characterise HTML text and attribute contexts before modernisation.

The coherent boundary is:

- add focused exact-output tests for escaping and attribute handling in both HTML renderers;
- add structural characterisation for header, row-name and table-section semantics;
- document raw-markup compatibility surfaces;
- make no production rendering changes;
- use the results to decide whether a later stage should address:
  - only genuine malformed-output cases;
  - opt-in modern output;
  - `xtra_table` accessibility independently;
  - or no production change.

This is preferable to immediately removing obsolete attributes because the most important findings are compatibility-sensitive:

- historical captions and labels are insufficiently protected;
- raw HTML is supported through several public mechanisms;
- exact HTML output is deliberately tested;
- the two renderers have different contracts.

A broad renderer rewrite is not justified.

A later production stage may be very small, such as safe quoting and escaping of the historical label anchor, but that should not be approved until tests demonstrate how labels, raw HTML and sanitiser overrides currently behave.

## Behaviour and public APIs that must remain unchanged

For this Stage 19 boundary, preserve:

- the complete `print.xtable()` signature;
- `type = "html"` and its option-driven defaults;
- `html.table.attributes` as a raw compatibility surface;
- all sanitiser arguments and override behaviour;
- `only.contents`;
- file, append, comment, timestamp and `print.results` behaviour;
- caption placement;
- included and omitted row and column names;
- alignment mapping;
- `add.to.row`;
- zero-row output;
- warnings and errors;
- specialised print-method rejection of unsupported HTML;
- the `render_html()` signature and class;
- `xtra_table` validation and formatting;
- exact production HTML from both renderers;
- LaTeX output;
- S3 dispatch, `NAMESPACE` and existing `.Rd` files.

## Branch

The descriptive Stage 19 branch is:

```text
stage-19-html-context-characterisation
```

It branches from:

```text
stage-18-parallel-xtra-table-gallery
```

The branch has been created and pushed after confirming a clean Stage 18.14 working tree and matching local and remote commit hashes.
