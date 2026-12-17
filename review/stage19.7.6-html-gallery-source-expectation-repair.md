# Stage 19.7.6: HTML gallery source expectation repair

## Failure

The Stage 19.6 source-tree audit still required the heading
`Confirmed escaping limitation`. Stage 19.7 deliberately replaced that audit
language with the implemented `HTML-sensitive mathematical operators` section
and added the public column-specification and CSS examples.

The gallery source was correct; the obsolete source-level expectation caused
the failure.

## Repair

The source-tree audit now checks the current cumulative gallery contract:

- a genuine matrix example;
- explicit alignment and digit formatting;
- automatic UTF-8 exponent formatting;
- portable HTML column specifications;
- horizontal-rule styling;
- arbitrary table-specific CSS; and
- the implemented MathJax-aware operator example.

No production code, public API, or rendered output changes in this repair.
