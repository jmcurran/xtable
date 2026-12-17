# Stage 17 gallery-parity audit

## Purpose

This audit maps examples in `vignettes/xtableGallery.Rnw` to the capabilities
of the parallel `xtra_table` API. An example is marked exactly reproducible only
when the same source object, table state and relevant renderer behaviour can be
expressed without simplifying the original example.

## Stage 17.7: row- and column-name inclusion

| Original gallery example | Stage 17.7 status | New-API expression | Remaining blocker |
|---|---|---|---|
| Basic suppression of row names | Exactly reproducible | `xtra_table(tli[1:10, ]) |> omit_row_names()` or `include_row_names(FALSE)` | None |
| Row-name suppression with custom LaTeX alignment | Partially enabled | Name suppression is expressible | Stage 17.10 renderer-specific LaTeX alignment |
| Basic suppression of column names | Exactly reproducible | `xtra_table(tli[1:10, ]) |> omit_col_names()` or `include_col_names(FALSE)` | None |
| Column-name suppression with custom `hline.after` | Partially enabled | Name suppression is expressible | Stage 17.12 rules and table structure |
| Suppression of both row and column names | Exactly reproducible | `xtra_table(tli[1:10, ]) |> omit_row_names() |> omit_col_names()` | None |

Later gallery examples that combine name suppression with `booktabs`,
`add.to.row`, fixed-width LaTeX columns or advanced environments are not Stage
17.7 parity examples. They remain assigned to the later roadmap stages that
provide those additional capabilities.

## Next boundary

Stage 17.8 should inspect rectangular source construction for matrices,
time-series objects and simple contingency tables. No source-class expansion is
included in Stage 17.7.

## Stage 17.8: rectangular source construction

| Original gallery example | Stage 17.8 status | New-API expression | Remaining blocker |
|---|---|---|---|
| Matrix design matrix | Source and table structure reproducible | `xtra_table(design.matrix) |> format_digits(0)` | None at the rectangular-source boundary |
| Univariate monthly time series | Source and period layout reproducible | `xtra_table(temp.ts) |> format_digits(0)` | None at the rectangular-source boundary |
| Two-dimensional contingency table (`Cohort`) | Basic source and table structure reproducible | `xtra_table(Cohort)` | Advanced headings still require Stage 17.12 |
| One-dimensional table | Supported by the same deliberate table adapter | `xtra_table(oneWayTable)` | None at the rectangular-source boundary |
| Flat table (`ftable`) examples | Not included | No Stage 17.8 expression | Stage 17.9 or Stage 17.12, depending on heading representation |
| Tables of more than two dimensions | Not included | Deliberately rejected | Require a specialised representation rather than rectangular coercion |

Stage 17.8 adds only source adaptation. It does not add renderer-specific
alignment, sanitisation, multi-level headings, row insertion or advanced table
environments. The matrix and time-series gallery examples are now expressible
through the same source objects and rectangular layouts. The basic `Cohort`
table is also expressible, while its later `add.to.row` heading example remains
blocked by Stage 17.12.

## Next boundary after Stage 17.8

Stage 17.9 should inspect statistical-model and specialised source adapters.
Those adapters must produce explicit logical table specifications and must not
call `xtable()` or scrape rendered output.

## Stage 17.9: statistical and specialised sources

| Original gallery example | Stage 17.9 status | Remaining blocker |
|---|---|---|
| `aov` | Source data and numeric defaults reproducible | Statistical heading sanitisation in Stage 17.11 |
| `lm` | Source data and numeric defaults reproducible | Row-name alignment in Stage 17.10 and heading sanitisation in Stage 17.11 |
| ANOVA table, one model | Source data and numeric defaults reproducible | Heading sanitisation in Stage 17.11 |
| ANOVA table, two models | Source data and numeric defaults reproducible | Heading sanitisation in Stage 17.11 |
| `aovlist` | Combined summary table reproducible | Later renderer presentation details |
| `glm` | Source data and numeric defaults reproducible | Row-name alignment and heading sanitisation |
| Analysis of deviance | Source data and numeric defaults reproducible | Heading sanitisation in Stage 17.11 |
| `prcomp` | Source data and numeric defaults reproducible | Later renderer presentation details |
| `summary(prcomp)` | Source data and numeric defaults reproducible | Later renderer presentation details |

Stage 17.9 adds source adaptation only. It does not absorb renderer-specific
LaTeX controls, sanitisation policy, raw markup, or multi-level heading
structure.

## Next boundary after Stage 17.9

Stage 17.10 should add focused renderer-specific LaTeX configuration under
`x$renderers$latex`.

## Stage 17.10: renderer-specific LaTeX configuration

| Original gallery example | Stage 17.10 status | Remaining blocker |
|---|---|---|
| Adding a centering environment | Reproducible | None |
| Basic and ruled LaTeX column alignment | Reproducible | None |
| Fixed-width `p{}` column alignment | Reproducible | None |
| Row-name suppression with a leading vertical rule | Reproducible | None |
| Simple table-level commands | Reproducible | None |
| Statistical-source row-name alignment | Alignment blocker removed | Heading sanitisation remains Stage 17.11 |
| `tabularx`, longtable, sidewaystable, scaling and width | Not included | Stage 17.13 |

Stage 17.10 does not add sanitisation, raw cell markup, rules, headings, row insertion or advanced whole-table environments.

## Next boundary after Stage 17.10

Stage 17.11 should add explicit sanitisation, raw markup and richer cell-level formatting.

## Stage 17.11

| Original gallery area | Status after Stage 17.11 | Remaining blocker |
|---|---|---|
| Math-Style Exponents | Reproducible | None |
| General sanitisation | Reproducible | None |
| Custom text sanitiser | Reproducible | None |
| Row/column-name sanitisation | API reproducible | Booktabs styling remains Stage 17.12 |
| Raw markup in cells and names | Reproducible | None |
| Full per-cell digit matrix | Reproducible | None |

## Stage 17.12: rules, headings and table structure

| Original gallery area | Status after Stage 17.12 | Remaining blocker |
|---|---|---|
| Custom `hline.after` positions | Reproducible through `set_horizontal_rules()` | None |
| `booktabs` top, mid and bottom rules | Reproducible | LaTeX preamble still requires `booktabs` |
| Rotated row and column names | Reproducible through `set_name_rotation()` | LaTeX preamble still requires `rotating` |
| Simple grouped headings used for `Cohort` | Reproducible through repeated `add_heading_row()` calls | None |
| Basic flat-table multi-level headings | Structurally enabled when represented as rectangular data plus heading rows | A dedicated `ftable` source adapter remains outside Stage 17.12 |
| Longtable continuation commands | Not included | Stage 17.13 advanced structures |
| Arbitrary `add.to.row` command injection | Deliberately not included | Stage 17.13 only where a structured API is justified |

The seven-stage roadmap boundary remains appropriate. Stage 17.12 adds logical
structure only; whole-table environments, scaling, width, output side effects
and the exact parallel vignette remain assigned to Stage 17.13.

## Stage 17.13: advanced structures, output workflow and parallel gallery

| Original gallery area | Status after Stage 17.13 | New-API expression |
|---|---|---|
| Longtable | Reproducible | `set_latex_tabular_environment("longtable")` |
| Longtable continuation footer | Reproducible through structured state | `set_latex_longtable_continuation()` |
| Sideways table | Reproducible | `set_latex_floating_environment("sidewaystable")` |
| Rescaled table | Reproducible | `set_latex_scalebox()` |
| Tabularx and explicit width | Reproducible | `set_latex_tabular_environment("tabularx")` plus `set_latex_width()` |
| Flat-table layouts | Supported | `xtra_table(ftableObject, ftableMethod = ...)` |
| Suppressed console printing | Reproducible | `print_xtra_table(printResults = FALSE)` |
| File output | Reproducible | `write_xtra_table()` |
| `toLatex()`-style returned object | Reproducible | `as_latex()` |
| Parallel gallery | Added | `vignettes/xtraTableGallery.Rnw` |

The seven-stage roadmap is complete. The separate finish/tag/merge workflow is
not part of Stage 17.13.

## Stage 18.1: exact parallel gallery audit

The Stage 17 API remains sufficient for the full parallel vignette. Stage 18.1
classified 64 original setup or output examples and established a section-complete
`xtraTableGallery.Rnw` skeleton. No new public API is required. Historical-only
cases will be explained rather than reproduced through legacy attribute mutation.
The full implementation remains Stage 18.2, followed by build and visual validation
in Stage 18.3.


## Stage 18.2: complete parallel gallery implementation

All 64 audited examples are represented in `vignettes/xtraTableGallery.Rnw` in
the original order. Exactly reproducible examples use the public `xtra_table`
API, deliberate parallel cases explain the changed object model, and
historical-only attribute mutation is documented rather than imitated. No new
public API was required.

## Stage 18.3: build and visual validation

The final boundary is validation rather than API development. The Stage 18.3
runner builds the parallel gallery in isolation, rejects LaTeX errors and
unresolved references, exports review artefacts outside the package tree, and
requires explicit confirmation of a section-by-section PDF review before it
creates the completed archive and commit.

After successful Stage 18.3 validation, the Stage 17--18 gallery-parity sequence
is complete. Any subsequent work should use the separate finish/tag/merge
workflow rather than extend the gallery implementation sequence.

## Stage 18.4 visual-parity correction

The original gallery sets `options(xtable.floating = FALSE)` near the start of
the document, which keeps ordinary tables adjacent to their examples while
leaving explicit floating demonstrations intact. Stage 18.4 reproduces that
policy with `options(xtra_table.floating = FALSE)`, removes the unintended
introductory table, and uses classed renderer results with S3 print methods.
