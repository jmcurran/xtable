# Stage 18.8.1: UTF-8 gallery test repair

## Problem

Stage 18.8 revised the explanatory prose in the UTF-8 exponent example, but the earlier focused test still required the superseded sentence:

```text
because this PDF gallery is compiled with pdfLaTeX
```

The vignette now explains the same limitation across two source lines using clearer prose. The obsolete exact phrase caused the complete script-style test suite to fail before vignette rendering.

## Repair

Update `tests/test.xtra_table.gallery-utf8-latex.R` to check the revised explanation:

```text
This gallery is built
with pdfLaTeX, which cannot typeset all of those characters without additional
```

The existing checks for the UTF-8 API, escaped code-point output, and removal of the malformed executable chunk remain unchanged.

## Change boundary

This repair changes only a stale test expectation and its review note. Production code and vignette content are unchanged.
