# Stage 14: print file reorganisation

## Goal

Reorganise the established `print.xtable()` implementation into focused source
files and normalise whitespace formatting in the retained public method without
changing logic or observable behaviour.

## Changes

The existing function definitions are grouped as follows:

* `R/print.xtable.R` contains only `print.xtable()`;
* `R/print-helpers.R` contains the eight renderer-independent preparation,
  formatting, and assembly helpers;
* `R/print-latex.R` contains `.xtablePrepareLatexEnvelope()`;
* `R/print-html.R` contains `.xtablePrepareHtmlRenderer()`; and
* `R/string.R` contains `+.string`, `print.string()`, `string()`, `as.string()`,
  and `is.string()`.

The moved function definitions retain their existing bodies and documentation.
No helper is renamed and no new implementation abstraction is introduced.

The formatting pass is restricted to `print.xtable()`. It normalises argument
indentation, spacing around control-flow constructs and operators, braces for
the previously single-line row-name condition, and wrapping of long calls. It
does not change expressions, evaluation order, local names, public arguments,
or return behaviour.

## Behaviour preserved

This stage intentionally preserves:

* the public `print.xtable()` signature and S3 dispatch;
* exact LaTeX and HTML output;
* defaults, warnings, errors, and argument evaluation order;
* specialised print methods and renderer behaviour;
* internal helper names and interfaces;
* the string class and its methods;
* `NAMESPACE`; and
* existing `.Rd` files.

## Tests and validation

No behavioural tests are added or modified. The complete existing script-style
suite, including exact LaTeX and HTML characterisation tests, protects the
reorganisation and whitespace-only cleanup.

The Stage 14 structural check verifies that each group is present in its agreed
file, every moved definition occurs exactly once under `R/`, and
`R/print.xtable.R` defines only `print.xtable()`.

The strict no-vignettes development check remains the final validation and must
report exactly zero errors, warnings, and notes.
