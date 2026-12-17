# Stage 19.7.8: HTML gallery source expectation repair

## Failure

The consolidated HTML gallery source audit still contained three expectations
that were not present in the current gallery:

- `data-example`;
- `longtable pagination and continuation headings`; and
- `LaTeX sanitiser overrides`.

These strings came from earlier gallery drafts rather than the source that was
actually installed and rendered.

## Repair

The audit now checks the current gallery wording. It retains coverage of the
HTML vignette format, genuine matrix example, alignment and digit controls,
automatic exponents, vertical and horizontal rules, arbitrary CSS,
HTML-sensitive mathematical operators, and documented HTML limitations.

The test now reports the exact missing strings if a future source audit fails,
rather than returning only a single aggregate logical failure.

## Change boundary

This repair changes only the behaviour-named gallery source audit and this
review record. It does not change production code, public behaviour, or
rendered output.
