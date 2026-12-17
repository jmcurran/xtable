# Stage 18.4: rendered output and gallery placement

## Problem

The Stage 18.3 side-by-side PDF review exposed two related issues.

First, `render_latex()` and `render_html()` returned ordinary character values,
so vignette examples had to use `cat(render_latex(x))` to emit raw output.
That obscured the intended distinction between rendering and printing and made
an idiomatic pipeline ending in `print()` impossible.

Second, the parallel vignette allowed ordinary table floats to move ahead of
their explanatory sections. The original gallery avoids this globally with:

```r
options(xtable.floating = FALSE)
```

and enables floating only in examples that specifically demonstrate it. The
parallel gallery had not reproduced that document-level convention. It also
emitted a table in the introductory setup example, creating an apparent
duplicate before the Gallery section.

## Change

Stage 18.4:

- gives LaTeX renderings class `xtra_table_latex`;
- gives HTML renderings class `xtra_table_html`;
- adds S3 `print()` methods that emit the rendered text without quotes,
  indices, or escaped backslashes;
- retains the rendered result as a character value and returns it invisibly
  from `print()`;
- adds the `xtra_table.floating` option, defaulting to `TRUE`, while preserving
  explicit per-object settings made by `set_latex_floating()`;
- makes the parallel vignette set `options(xtra_table.floating = FALSE)` in the
  same visible setup position as the original gallery;
- removes the unintended introductory table;
- replaces `cat(render_latex(...))` examples with pipelines ending in
  `render_latex() |> print()`; and
- rebuilds both galleries for renewed side-by-side review.

## Compatibility boundary

The default remains floating output when `xtra_table.floating` is unset, so
existing package behaviour is preserved. The option supplies a document-wide
default only. Explicit renderer configuration on an `xtra_table` object takes
precedence.

The renderer still returns a character value, now with an additional S3 class.
Code that needs an unclassed value can use `unclass()` or `as.character()`.

## Validation

The stage adds focused tests for:

- rendered-result classes;
- exact raw `print()` output;
- invisible return values;
- option-controlled floating defaults; and
- explicit per-object floating precedence.

The full script-style suite, Stage 18.2 and 18.3 checks, the Stage 18.4
structural check, the strict no-vignettes package check, and comparative builds
of both gallery PDFs must pass before completion.
