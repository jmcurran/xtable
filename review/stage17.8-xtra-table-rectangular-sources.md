# Stage 17.8: xtra table rectangular sources

## Maintenance problem

The Stage 17.7 constructor accepted only data frames, although the original
gallery begins with several sources whose established `xtable()` methods
produce ordinary rectangular tables. Matrix, time-series and simple
contingency-table examples could not therefore be expressed through the new
API without ad hoc conversion in the vignette.

## Change boundary

Stage 17.8 extends `xtra_table()` to accept:

- matrices;
- one-dimensional `table` objects;
- two-dimensional `table` objects;
- univariate `ts` objects; and
- multivariate `ts` objects.

Every supported source is converted once to the existing canonical data-frame
representation. No new stored component or renderer state is introduced.

The conversion order deliberately checks `table` and `ts` classes before the
more general matrix test because two-dimensional tables and multivariate time
series may also satisfy matrix-like predicates.

## Compatibility model

The adapters reproduce the conversions already used by:

- `xtable.matrix()`;
- `xtable.table()`; and
- `xtable.ts()`.

They do not call `xtable()` and do not inspect or scrape rendered output.
Matrices retain row and column names with `check.names = FALSE`. Tables retain
the displayed labels used by the established method. Time series retain the
established period labelling and incomplete-period padding rules.

The existing `xtable()` and `print.xtable()` implementations are unchanged.
Data-frame construction retains its previous behaviour and defaults.

## Deliberate exclusions

Stage 17.8 rejects:

- tables with more than two dimensions;
- bare arrays that are not matrices;
- `ftable` objects;
- model objects; and
- other specialised classes.

Higher-dimensional and flat tables require explicit heading structure rather
than silent flattening. Model and specialised objects remain the Stage 17.9
boundary.

## Documentation

The constructor roxygen2 documentation and `xtra_table.Rd` now describe all
supported rectangular sources and the canonical conversion. The three new
internal helpers are documented with roxygen2 and included in
`xtra-table-internal.Rd`.

## Tests

Focused tests cover:

- matrix values, dimensions, row names and column names;
- one- and two-dimensional table conversion;
- univariate quarterly time-series padding and labels;
- multivariate time-series labels and values;
- exact LaTeX and HTML output for representative adapted sources;
- rejection of higher-dimensional tables and unsupported arrays; and
- preservation of the existing data-frame constructor behaviour.

## Gallery parity

The following original examples are now expressible from the same source
objects and rectangular layouts:

- Matrix;
- Time series; and
- the basic two-dimensional `Cohort` contingency table.

The later `Cohort` example with a multi-level heading and suppressed basic
column names remains blocked by Stage 17.12. Flat-table examples remain outside
this stage because their heading topology is not an ordinary rectangular
conversion.

## Roadmap assessment

No change to the seven-stage roadmap is required. Direct inspection confirmed
that matrices, simple tables and time series form one coherent rectangular
source boundary. Stage 17.9 remains the statistical-model and specialised
source-adapter stage.

## Validation target

The Stage 17.8 runner must complete the full script-style test suite, the
focused structural check and the strict no-vignettes package check with:

```text
0 errors | 0 warnings | 0 notes
```
