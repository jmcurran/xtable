# xtable gallery-parity roadmap: Stages 17.7–17.13

## Purpose

The endpoint of this sequence is a new vignette that runs in parallel with:

```text
vignettes/xtableGallery.Rnw
```

The parallel vignette must reproduce the original gallery examples exactly while expressing them through the new `xtra_table` API. “Exactly” means preserving the original source objects, data, captions, labels, formatting choices, structural options and resulting table output. The new vignette must not quietly simplify, substitute or omit examples merely because the current API cannot express them.

The existing `xtable()` and `print.xtable()` implementation remains unchanged throughout. It is the behavioural reference and should continue to be protected by the complete characterisation suite.

This roadmap divides gallery parity into seven conservative stages. Each stage should begin by identifying the exact original vignette examples covered by its boundary and should end by updating an example-by-example parity audit.

## Stage 17.7 — Row- and column-name inclusion

### Goal

Expose the existing renderer-independent name-inclusion state through composable public verbs:

```r
include_row_names()
omit_row_names()
include_column_names()
omit_column_names()
```

### Why this boundary comes first

The object model already stores `includeRowNames` and `includeColumnNames`, and both renderers already depend on that state. This stage therefore completes an unfinished part of the established design without adding a new abstraction.

### Gallery examples targeted

The examples under “Suppress row/column names”, to the extent that they differ only in whether row and column names are emitted.

### Explicit exclusions

Rotation, custom headings, per-row additions and renderer-specific heading commands remain outside this stage.

## Stage 17.8 — Rectangular source construction

### Goal

Extend construction beyond data frames to the simplest genuinely rectangular source classes needed by the gallery, beginning with matrices and then other rectangular classes only where a single coherent conversion rule exists.

### Likely scope

- matrices;
- simple table-like arrays where exact row and column labels can be preserved;
- time-series objects only if their gallery representation follows a straightforward rectangular conversion.

### Design requirement

Construction must preserve enough source metadata to reproduce the established `xtable()` output exactly. It must not rely on ad hoc conversions inserted only inside the vignette.

### Gallery examples targeted

- Matrix;
- Time series;
- simple contingency-table examples that are structurally rectangular.

### Explicit exclusions

Model objects, `ftable` layout, `aovlist`, and specialised multi-part representations remain outside this stage.

## Stage 17.9 — Statistical-model and specialised source adapters

### Goal

Add deliberate adapters for non-rectangular or class-specific source objects whose established `xtable()` methods produce well-defined tabular summaries.

### Likely scope

- `aov`;
- `lm`;
- `glm`;
- `anova`-style objects;
- `prcomp`;
- `aovlist` or other specialised objects only if they fit a coherent adapter model;
- flat tables where their multi-level heading structure can be represented without distorting the object model.

### Design requirement

Adapters should convert source objects into explicit logical table specifications. They should not call `xtable()` or scrape rendered output as their implementation strategy.

### Gallery examples targeted

The class-based gallery sections near the beginning of the existing vignette.

### Explicit exclusions

Renderer-specific LaTeX envelopes, sanitisation, custom rules and advanced environments remain outside this stage.

## Stage 17.10 — Renderer-specific LaTeX configuration

### Goal

Introduce a focused LaTeX renderer-configuration API for gallery examples whose differences are genuinely renderer-specific rather than properties of the logical table.

### Likely scope

- floating versus non-floating output;
- table placement;
- centring environments;
- custom alignment specifications such as vertical rules and fixed-width LaTeX columns;
- table-level commands;
- caption placement where required;
- file-independent rendering controls.

### Design requirement

LaTeX settings must live under `x$renderers$latex` and must not contaminate HTML rendering or the renderer-independent logical table state.

### Gallery examples targeted

- Adding a centering environment;
- LaTeX-specific column alignment;
- Table-level commands;
- fixed-width alignment examples not requiring advanced environments.

### Explicit exclusions

Sanitisation/raw markup and advanced structures such as `longtable`, `sidewaystable`, `tabularx`, scaling and `add.to.row` remain outside this stage.

## Stage 17.11 — Sanitisation, raw markup and cell-level formatting

### Goal

Represent and render the sanitisation and raw-markup behaviour needed to reproduce the gallery’s sanitisation and markup examples exactly.

### Likely scope

- table-wide sanitisation policy;
- separate sanitisation control for text, row names and column names where required;
- custom sanitisation functions;
- deliberate raw LaTeX markup;
- math-style exponents;
- per-cell or per-column formatting where the existing one-value-per-column state is insufficient;
- per-cell digit matrices where required by the gallery.

### Design requirement

Raw markup must be explicit and opt-in. Ordinary character data should continue to be escaped safely by default. The design should distinguish logical content from renderer-ready raw content rather than disabling safety globally.

### Gallery examples targeted

- Automatic formatting examples that require richer digit/display state;
- Math-Style Exponents;
- Sanitization;
- Markup in tables;
- remaining exact digit-format examples.

### Explicit exclusions

Horizontal-rule topology, row insertion and advanced LaTeX environments remain outside this stage.

## Stage 17.12 — Rules, headings and table structure

### Goal

Extend the logical table model to describe structural additions that are more than ordinary cells but are not entire renderer environments.

### Likely scope

- horizontal-rule positions;
- `booktabs` rule choices;
- custom row and column heading treatment;
- rotated row or column names where this can be represented cleanly;
- structured row insertion corresponding to the simpler `add.to.row` use cases;
- multi-level heading information needed by flat tables.

### Design requirement

Represent logical structure independently where possible, with renderer-specific syntax produced only during rendering. Avoid exposing a generic string-injection mechanism as the primary API.

### Gallery examples targeted

- Rotate row/column names;
- Horizontal lines;
- structurally simple `add.to.row` examples;
- remaining flat-table heading examples.

### Explicit exclusions

Whole-table advanced environments and output side effects remain outside this stage.

## Stage 17.13 — Advanced structures, output workflow and exact parallel vignette

### Goal

Complete the remaining gallery parity, add the exact parallel vignette, and perform final integration verification.

### Likely scope

- `longtable`;
- `sidewaystable`;
- rescaled tables;
- `tabularx` and explicit table width;
- advanced `add.to.row` cases not covered earlier;
- returned rendered objects analogous to `toLatex()` where genuinely needed;
- explicit printing and file-writing convenience operations kept separate from rendering;
- suppression of console printing;
- the exact parallel gallery vignette.

### Parallel vignette requirement

The new vignette should follow the existing gallery in the same order and reproduce every example through `xtra_table`. Each example should use the same source object and should render the same table content and structure. Any deliberate difference must be documented and approved rather than silently accepted.

### Final verification

Stage 17.13 should:

- run both the original and parallel galleries;
- compare representative or complete rendered outputs where technically practical;
- run the complete script-style test suite;
- run all Stage 17 structural checks;
- run the strict package check with zero errors, warnings and notes;
- inspect the complete Stage 17 branch diff against its starting point;
- create the definitive Stage 17 archive; and
- prepare the branch for the separate finish/tag/merge workflow.

## Rules applying to all seven stages

Each stage should:

- remain on `stage-17-xtra-table-foundation`;
- preserve the existing `xtable()` and `print.xtable()` API exactly;
- add only the smallest coherent capability needed for its identified gallery examples;
- avoid speculative abstractions and broad refactoring;
- add focused exact-output tests;
- update the gallery-parity audit;
- use a restartable numbered runner;
- create an explicitly numbered completed archive;
- commit only deliberate stage files; and
- never push automatically.

The roadmap may be refined when direct inspection reveals a better boundary, but any change should be explained in the stage review and should preserve the seven-stage objective unless there is strong evidence that a different sequence is safer.
