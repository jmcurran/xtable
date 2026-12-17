# Stage 21.1.1: longtable note test expectation repair

## Diagnosis

The Stage 21.1 implementation reached the new table-note test, but the longtable
placement assertion used a regular expression containing unescaped LaTeX braces.
The TRE regular-expression engine interpreted those braces as repetition syntax and
stopped before the assertion could inspect the rendered output.

## Repair

The assertion now uses fixed-string matching for the exact fragment:

```text
\\end{longtable}
{\\footnotesize Standard errors
```

This is a test-expectation repair only. Production code, the public interface, and
rendered LaTeX and HTML behaviour are unchanged.
