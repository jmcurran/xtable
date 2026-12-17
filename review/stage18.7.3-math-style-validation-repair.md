# Stage 18.7.3: math-style validation repair

## Failure

The existing sanitization test expected an unsupported exponent style to produce an
error containing `supported style`. The Stage 18.7 implementation delegated character
validation to `match.arg()`, whose generated message did not preserve that wording.

## Repair

`set_latex_math_style_exponents()` now validates character styles explicitly against
`"off"`, `"inline"`, `"ensuremath"`, and `"UTF-8"`. Unsupported, missing, or
non-scalar character values use the same clear validation message already used for
invalid logical values.

The repair does not restore `"dollar"` as an alias. It remains rejected because the
name was unreleased and Stage 18.7 intentionally replaced it with `"inline"`.

## Focused test

`tests/test.xtra_table.math-style-validation-repair.R` verifies the exact error for
`"dollar"`, another unsupported name, a multi-value character input, and a missing
character value.
