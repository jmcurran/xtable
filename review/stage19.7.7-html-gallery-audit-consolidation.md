# Stage 19.7.7: HTML gallery audit consolidation

## Failure

Stage 19.7.6 updated one obsolete HTML gallery source audit, but a second audit still asserted the Stage 19.5 wording and failed after the Stage 19.7 gallery changes.

The source-tree also contained a test named after a development stage:

```text
test.xtra_table.html-gallery-stage19.6.R
```

Tests should describe the behaviour they protect rather than the stage that introduced them.

## Repair

The two overlapping gallery source audits are replaced by one descriptive test:

```text
tests/source-tree/test.xtra_table.html-gallery-source.R
```

The consolidated audit checks the current gallery contract, including the genuine matrix example, alignment and digit examples, exponent formatting, portable HTML column specifications, horizontal rules, arbitrary CSS, mathematical operators, and documented limitations.

## Change boundary

This repair changes test organisation and expectations only. It does not change production code, public behaviour, or rendered output.
