# Stage 19.7.4: HTML math escaping control-flow repair

## Failure

The Stage 19.7.3 focused test showed that complete inline mathematics was still
passed through ordinary HTML escaping:

```r
.xtraEscapeHtmlText(c("$x < y$", "A < B"))
```

returned:

```r
c("$x &lt; y$", "A &lt; B")
```

although `.xtraIsCompleteInlineMath("$x < y$")` correctly returned `TRUE`.

## Cause

The math-aware branch computed the intended value but did not return it or
place the ordinary escaping path in an `else` branch. Execution therefore
continued and the final expression always applied ordinary HTML escaping.

## Repair

`.xtraEscapeHtmlText()` now assigns either the math-aware result or the
ordinary escaped result within an explicit `if`/`else`, then returns the single
`result` value implicitly.

The public API and ordinary HTML escaping behaviour are unchanged.

## Expected behaviour

```r
.xtraEscapeHtmlText(c("$x < y$", "A < B"))
```

returns:

```r
c("$x \\lt{} y$", "A &lt; B")
```

The complete renderer path continues to verify `<`, `>`, `\\&`, and ordinary
text escaping.
