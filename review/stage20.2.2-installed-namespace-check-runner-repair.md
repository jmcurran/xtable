# Stage 20.2.2 installed namespace check runner repair

## Diagnosis

Stage 20.2.1 installed the Stage 20.2 package changes and completed the full script-style test suite, but stopped during the stage-specific structural check.

The failing check called:

```r
parseNamespaceFile("xtable", ".")
```

`parseNamespaceFile()` interprets its second argument as a package-library directory and therefore searched for `./xtable/NAMESPACE`. The runner was already executing from the `xtable` package root, so that nested path did not exist.

## Repair

The structural check now inspects the namespace of the package installed earlier in the same runner invocation:

```r
library(xtable)
exports = getNamespaceExports("xtable")
```

This verifies the effective installed export rather than depending on source-tree path interpretation.

## Scope

This repair changes runner logic and adds this repair record only. It does not change the Stage 20.2 production implementation, documentation, public behaviour, or focused tests.
