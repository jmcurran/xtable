# Stage 18.1 parallel gallery audit and specification

## Scope

This stage audits `vignettes/xtableGallery.Rnw` against the completed Stage 17
API and converts `vignettes/xtraTableGallery.Rnw` into a section-complete
skeleton. It does not implement the full vignette and does not change production
code.

The original gallery contains 64 executable or setup examples relevant to the
parallel audit. The classifications are:

- exactly reproducible: 48;
- reproducible with a deliberate parallel presentation: 11;
- specific to the historical `xtable()` or `print.xtable()` interface: 5; and
- obsolete or unsuitable: 0.

## Example-by-example audit

| ID | Original location | Example | Classification | Stage 18 treatment |
|---|---|---|---|---|
| E01 | Introduction | Package setup and first table | parallel | Use xtra_table() and render_latex(). |
| E02 | Gallery / Data frame | Data-frame source | exact | Direct xtra_table() construction. |
| E03 | Gallery / Matrix | Model-matrix source | exact | Matrix adapter and format_digits(). |
| E04 | Gallery / aov | aov model table | exact | Statistical adapter. |
| E05 | Gallery / lm | lm coefficient table | exact | Statistical adapter. |
| E06 | Gallery / lm / Anova table (one model) | One-model ANOVA | exact | anova() source adapter. |
| E07 | Gallery / lm / Anova table (two models) | Two-model ANOVA | exact | anova() source adapter. |
| E08 | Gallery / lm / Anova list | Construct aovlist example | parallel | Retain setup; render combined table with xtra_table(). |
| E09 | Gallery / lm / Anova list | Render aovlist | exact | aovlist adapter. |
| E10 | Gallery / glm | glm coefficient table | exact | Statistical adapter. |
| E11 | Gallery / glm / Analysis of deviance | Analysis-of-deviance table | exact | anova() source adapter. |
| E12 | Gallery / prcomp | Principal-components table | exact | prcomp adapter. |
| E13 | Gallery / prcomp | Principal-components summary | exact | summary.prcomp adapter. |
| E14 | Gallery / Time series | Monthly time-series table | exact | ts adapter. |
| E15 | Gallery / Flat tables | Construct flat table | parallel | Retain source construction. |
| E16 | Gallery / Flat tables | Inspect compact flat-table object | historical | Historical xtableFtable object inspection is API-specific. |
| E17 | Gallery / Flat tables | Non-compact flat table | exact | ftableMethod = "non.compact". |
| E18 | Gallery / Flat tables | Column-compact flat table | exact | ftableMethod = "col.compact". |
| E19 | Gallery / Flat tables | Compact flat table | exact | ftableMethod = "compact". |
| E20 | Gallery / Flat tables | Styled flat-table labels | parallel | Use sanitizers and structured heading treatment. |
| E21 | Automatic formatting / Suggest alignment, digits, and display | Suggested defaults | parallel | Show constructor defaults instead of mutating xtable attributes. |
| E22 | Automatic formatting / Suggest alignment, digits, and display | Apply suggested attributes | historical | xalign(), xdigits(), and xdisplay() are historical mutators. |
| E23 | Automatic formatting / Shorthand notation | auto = TRUE shorthand | historical | No parallel shorthand; explain explicit constructor defaults. |
| E24 | Automatic formatting / Shorthand notation | autoformat() shorthand | historical | No parallel mutating shorthand. |
| E25 | Automatic formatting / Math-Style Exponents | Math-style exponent modes | exact | set_latex_math_style_exponents(). |
| E26 | Sanitization | Default special-character escaping | exact | Safe sanitisation is default. |
| E27 | Sanitization | Custom sanitiser | exact | set_latex_sanitizers(). |
| E28 | Sanitization | Separate row and column-name sanitisation setup | parallel | Use separate named sanitizer arguments. |
| E29 | Sanitization | Separate row and column-name sanitisation output | exact | set_latex_sanitizers() expresses all three policies. |
| E30 | Sanitization / Markup in tables | Raw LaTeX markup in cells and headings | exact | Supply identity selectively. |
| E31 | Sanitization / Markup in tables | Literal currency text | exact | Default sanitisation preserves literal intent safely. |
| E32 | Format examples / Adding a centering environment | Centering environment | exact | set_latex_environment(). |
| E33 | Format examples / Column alignment | Basic column alignment | exact | set_latex_alignment(). |
| E34 | Format examples / Column alignment / Left aligned strings with column lines | Ruled alignment | exact | set_latex_alignment(). |
| E35 | Format examples / Column alignment / Fixed width columns | Fixed-width p columns | exact | set_latex_alignment(). |
| E36 | Format examples / Number of digits | Display and digit controls | exact | set_display() and format_digits(). |
| E37 | Format examples / Number of digits | Per-column digits | exact | format_digits() vector. |
| E38 | Format examples / Number of digits | Per-cell digit matrix | exact | format_digits() matrix. |
| E39 | Format examples / Suppress row/column names / Suppress row names | Suppress row names | exact | omit_row_names(). |
| E40 | Format examples / Suppress row/column names / Suppress row names | Suppress row names with custom alignment | exact | Combine omit_row_names() and set_latex_alignment(). |
| E41 | Format examples / Suppress row/column names / Suppress row names | Alignment-state inspection | historical | Direct align attribute mutation is historical. |
| E42 | Format examples / Suppress row/column names / Suppress column names | Suppress column names | exact | omit_col_names(). |
| E43 | Format examples / Suppress row/column names / Suppress column names | Suppress column names with rule positions | exact | Combine omit_col_names() and set_horizontal_rules(). |
| E44 | Format examples / Suppress row/column names / Suppress row and column names | Suppress both name regions | exact | Combine omission verbs. |
| E45 | Format examples / Rotate row/column names | Rotate row and column names | exact | set_name_rotation(). |
| E46 | Format examples / Horizontal lines / Line locations | Explicit horizontal-rule positions | exact | set_horizontal_rules(). |
| E47 | Format examples / Horizontal lines / Line styles | Custom line styles | parallel | Use supported standard or booktabs structural styles. |
| E48 | Format examples / Horizontal lines / Line styles | Booktabs rules | exact | style = "booktabs". |
| E49 | Format examples / Table level commands | Table size command | exact | set_latex_environment(). |
| E50 | Format examples / Table level commands | Tabular spacing command | exact | set_latex_environment(). |
| E51 | Format examples / Long tables | Basic longtable | exact | set_latex_tabular_environment("longtable"). |
| E52 | Format examples / Long tables | Longtable continuation footer | exact | set_latex_longtable_continuation(). |
| E53 | Format examples / Use of add.to.row argument | Construct Cohort table | parallel | Retain source construction. |
| E54 | Format examples / Use of add.to.row argument | Basic Cohort output | exact | Direct table adapter. |
| E55 | Format examples / Use of add.to.row argument | Structured multi-level Cohort headings | exact | Repeated add_heading_row(). |
| E56 | Format examples / Sideways tables | Sideways table | exact | set_latex_floating_environment("sidewaystable"). |
| E57 | Format examples / Rescaled tables | Scaled table | exact | set_latex_scalebox(). |
| E58 | Format examples / Aligning fixed width columns | Fixed-width alignment helper example | parallel | Represent final alignment directly; helper mutation is historical. |
| E59 | Format examples / Table width | tabularx with explicit width | exact | set_latex_tabular_environment() and set_latex_width(). |
| E60 | Format examples / Using glue to create captions | Load glue | parallel | Optional vignette dependency; retain only when available. |
| E61 | Format examples / Using glue to create captions | Computed caption | exact | set_caption() accepts computed text. |
| E62 | Suppressing printing | Suppress console output | exact | print_xtra_table(printResults = FALSE). |
| E63 | Suppressing printing | Return a Latex object | exact | as_latex(). |
| E64 | Session information | Session information | parallel | Use sessionInfo(); not a table-parity requirement. |

## API conclusion

No additional public API is required for Stage 18.2. The historical-only cases
concern attribute mutation, shorthand helpers, or inspection of legacy object
classes. They should be explained rather than emulated.

Production code should change during Stage 18 only if implementing the vignette
reveals a defect in an already documented Stage 17 capability.

## Vignette structure

The parallel vignette will retain the complete original hierarchy:

1. Introduction;
2. Gallery, including all source classes;
3. Automatic formatting;
4. Sanitization;
5. Format examples;
6. Suppressing printing;
7. Acknowledgements; and
8. Session information.

The Stage 18.1 skeleton contains all 64 `STAGE18-EXAMPLE` markers in original
order. Stage 18.2 must replace each placeholder with an implemented example or
an explicit historical-interface explanation.

## LaTeX packages and build dependencies

The parallel vignette requires these LaTeX packages:

- `booktabs` for professional rules;
- `longtable` for multi-page tables;
- `rotating` for sideways tables;
- `graphicx` for scaling; and
- `tabularx` for width-controlled tables.

R dependencies are limited to the package itself and recommended/base packages
used by the original examples. `glue` should remain optional: the vignette may
run that example only when `glue` is installed, or demonstrate the same computed
caption with base R.

## Safe output examples

File-writing examples must use a temporary file created with `tempfile()` and
must remove it in the same chunk with `unlink()`. No example may write into the
package source tree. Console-suppression examples should capture returned text
without emitting it as raw LaTeX.

## Stage 18.2 completion criteria

Stage 18.2 is complete when:

- every marker has a corresponding implemented or explicitly historical example;
- original section and subsection order is preserved;
- all examples use the public `xtra_table` API;
- no new public API has been added merely for gallery mimicry;
- a coverage check verifies all 64 audit IDs; and
- the complete script-style suite and strict no-vignettes check pass.

## Stage 18.3 completion criteria

Stage 18.3 must build the vignette, inspect the PDF visually, review LaTeX logs,
remove generated files, and record the final parity assessment.
