# Stage 18.9.14 review

## Goal

Update the ordinary-column-heading characterisation test after the Stage 18.9.13 LaTeX sanitizer began escaping comparison characters.

## Change

The test now expects an ordinary heading containing `Pr(>F)` to render as `Pr($>$F)` in LaTeX. It also confirms that the raw unsanitized form is absent and that the heading is not converted into the package's special mathematical probability-heading form.

## Scope

This is a test-expectation repair only. The Stage 18.9.13 production sanitizer change is preserved unchanged.
