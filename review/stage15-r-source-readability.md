# Stage 15: R source readability

## Goal

Improve the readability of the complete `R/` source tree through conservative
whitespace, operator spacing, control-flow spacing, and explanatory-comment
changes without altering parsed R expressions or observable behaviour.

## Step groups

1. establish the Stage 14 source baseline and equivalence checker;
2. tidy `R/print.xtable.R`;
3. tidy `R/print-helpers.R`;
4. tidy `R/print-latex.R` and `R/print-html.R`;
5. tidy `R/string.R`;
6. tidy `R/xtable.R`;
7. tidy the specialised xtable source files;
8. tidy `R/table.attributes.R`;
9. tidy the remaining small source files; and
10. review explanatory comments and run complete validation.

These are restartable runner steps within one branch and one final Stage 15
commit. They are not separate branches or stages.

## Changes

The pass normalises crowded spacing around control-flow constructs, operators,
commas, and braces, removes trailing whitespace, and reduces excessive blank
lines. It deliberately retains existing assignment style, function signatures,
expression order, local names, and historical implementation idioms.

Explanatory comments were added or clarified where code preserves behaviour
that is not obvious from syntax alone, including:

* retaining data-frame dimensions while converting logical columns;
* conventional precision selection for ANOVA columns;
* parsing braced alignment widths and ignoring vertical-rule markers as data
  columns;
* guarding conversion of scientific notation in mixed input;
* shifting HTML alignment when row names are omitted; and
* skipping LaTeX vertical-rule markers when locating data-column alignment.

## Behaviour protection

`tools/check-stage15-source-equivalence.R` compares every `R/*.R` file captured
before change-set installation with the installed version using
`parse(..., keep.source = FALSE)`. Any expression-level difference stops the
runner before tests, archive creation, staging, or commit.

The complete script-style test suite, the Stage 14 file-organisation check, and
the strict no-vignettes development check provide the remaining validation.

## Commit message

Improve R source readability without changing parsed code
