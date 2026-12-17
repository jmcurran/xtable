# Stage 18.11: gallery explanations and verbosity

## Purpose

Stage 18.11 completes the explanatory restoration of the parallel `xtra_table`
gallery and audits corresponding examples for avoidable verbosity. It changes
vignette material and focused source checks only. No production code or public
API is changed.

## Explanatory restoration

The review of both rendered galleries identified missing or incomplete text in
Sections 4, 4.1, 5.4-5.8, and 5.10-5.14. The restored material now explains:

- default, custom, and region-specific sanitization;
- trusted LaTeX markup and independent sanitizers;
- the alignment change needed after omitting row names;
- rotation and its `rotating` package requirement;
- `booktabs` rule positions, rule weights, and LaTeX lengths;
- the purpose and renderer-specific nature of table-level commands;
- `longtable`, sideways, scaling, `array`, and `tabularx` requirements;
- the actual `glue()` caption example rather than a base-R substitute.

A `\clearpage` before Section 5 prevents floating examples from Section 5.1
from appearing visually ahead of Section 4.1.

## Verbosity audit

Each parallel example was classified against its historical counterpart.

### Equally concise

Simple constructors and direct displays in Sections 2.1, 2.3-2.7, 5.3, 5.8,
5.9, and 6 are comparable in complexity. The structured verbs add no material
ceremony beyond the operation being demonstrated.

### More verbose but appropriately explicit

The following examples are longer because previously implicit or raw renderer
state is represented explicitly:

- Section 2.8: direct `ftable` construction and formatting metadata;
- Sections 3.1-3.3: public formatting verbs instead of hidden attribute helpers;
- Section 5.1: captions, floating state, and wrapper environments are separate;
- Section 5.2: semantic and raw LaTeX alignment are intentionally distinct;
- Section 5.8: longtable continuation is structured rather than injected;
- Section 5.9: heading rows replace arbitrary `add.to.row` commands;
- Sections 5.10, 5.12, and 5.13: LaTeX environment configuration is explicit.

These examples should remain explicit because shortening them would conceal an
important API boundary.

### Unnecessarily verbose and simplified now

Single-use intermediate objects were removed where they added no explanatory
value:

- Section 5.5 now displays the rotation pipeline directly;
- Section 5.7 displays each table-command pipeline directly;
- Section 5.11 displays the scaling pipeline directly;
- Section 5.14 displays the caption pipeline directly and restores concise
  `glue()` interpolation.

Intermediate objects remain where later examples build on them or where naming
the state materially improves the explanation.

### Possible future convenience improvements

No new API is proposed by this stage. The largest unavoidable differences are
advanced LaTeX configuration and the deliberate separation of semantic table
state from renderer-specific state. Those are design consequences rather than
clear evidence that another convenience verb is needed.

## Focused validation

`tests/test.xtra_table.gallery-explanations.R` and
`tools/check-gallery-explanatory-parity.R` use short, stable concept fragments.
They check the restored explanations, package requirements, genuine `glue`
example, float barrier, and selected verbosity reductions without matching
whole paragraphs.
