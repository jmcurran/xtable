# xtable Stage 17.8 context

Stage 17.8 extends `xtra_table()` to the simplest rectangular gallery sources:
matrices, one- and two-dimensional tables, and time-series objects. The
constructor stores their canonical data-frame representation and leaves all
existing table, formatting and renderer state unchanged.

The stage deliberately excludes higher-dimensional tables, bare arrays,
`ftable` objects, model objects and renderer-specific structural features.
The focused tests cover source conversion and representative exact LaTeX and
HTML output. The gallery-parity audit records the Matrix, Time series and basic
`Cohort` examples as expressible at this boundary.
